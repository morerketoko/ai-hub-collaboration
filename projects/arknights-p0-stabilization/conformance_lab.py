"""Replay pinned controller boundaries, not controllers, with fake I/O only."""
import argparse
import ast
from contextlib import closing
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from types import SimpleNamespace
import unittest

from lease import Denied, acquire, connect, device_key, provision


DEVICE = 'synthetic-conformance'
STATE = 'a' * 64
ROLES = ('receiver', 'cli', 'companion')
PINS = {
    'receiver_session_v1.py': '0d22c747da2a57bbae98d0ee0900061c4f6e122fb0bc4083a73b70f28e9e0986',
    'fight-once.ps1': '32147d8e803af8ee6e906615bce282ae3f078bc421b998df542e2eaaf88e1c69',
    'runner.py': '55fc6670cf6b01b065d24ceeac1cb89b7159883ad26791ca7c72cf90b30fb5dd',
    'cli.py': '2eed04e34e3caf3fffc39a46d955ed9ddc640c2df25d3b31219968d6023eeec0',
}


def pinned(path):
    data = path.read_bytes()
    if hashlib.sha256(data).hexdigest() != PINS[path.name]:
        raise ValueError('source pin mismatch: ' + path.name)
    return data.decode('utf-8-sig')


def replay_function(source, function, lines, bindings):
    tree = ast.parse(source)
    original, = [node for node in ast.walk(tree) if isinstance(node, ast.FunctionDef) and node.name == function]
    nodes = [next(node for node in ast.walk(original) if isinstance(node, ast.stmt) and node.lineno == line) for line in lines]
    wrapper = ast.parse('def replay(): pass')
    wrapper.body[0].body = nodes
    space = {'__builtins__': {'ValueError': ValueError}, **bindings}
    exec(compile(ast.fix_missing_locations(wrapper), '<pinned-statements>', 'exec'), space)
    space['replay']()


class Boundary:
    def __init__(self, runtime, skill, companion):
        self.receiver = pinned(runtime / 'receiver_session_v1.py')
        self.wrapper = pinned(skill / 'fight-once.ps1').splitlines()
        self.worker = pinned(companion / 'maa_agent' / 'runner.py')
        self.companion_cli = pinned(companion / 'maa_agent' / 'cli.py')
        self.shell = shutil.which('pwsh')
        if not self.shell:
            raise RuntimeError('pwsh required')

    def run(self, role, send, *, local_clear=True, preview=False, escape=False):
        if role == 'receiver':
            replay_function(self.receiver, 'perform', (83, 98), dict(
                clock=lambda: 0, owner=SimpleNamespace(deadline=1, owns=lambda: True),
                app=SimpleNamespace(_maa_task_queue_running=lambda: not local_clear),
                session=SimpleNamespace(execute=lambda *args: send()),
                task='fixture', inputs={}, context={}, prior={}))
        elif role == 'cli':
            statements = self.wrapper
            script = '\n'.join(["$ErrorActionPreference='Stop'", "$Stage='LAB-1'; $Device='synthetic-conformance'",
                '$Execute=$' + ('false' if preview else 'true'), statements[6], statements[7], statements[8],
                "$LASTEXITCODE=0; $online=@(" + ("$Device" if local_clear else "'other'") + ')', statements[11],
                "function Request-Fixture { 'DISPATCH' }", statements[13].replace('& \"$root\\maa.exe\"', 'Request-Fixture'), statements[14]])
            if '$root' in script or '&' in script or 'maa.exe' in script:
                raise ValueError('unexpected native command in fixture')
            result = subprocess.run([self.shell, '-NoLogo', '-NoProfile', '-NonInteractive', '-Command', script],
                                    capture_output=True, timeout=10)
            if result.returncode:
                if not local_clear and b'Expected exactly one matching online device' in result.stderr:
                    raise ValueError('wrapper local preflight rejected')
                raise RuntimeError('unexpected PowerShell fixture failure')
            if preview and result.stdout.startswith(b'PREVIEW:'):
                return
            if result.stdout.strip() != b'DISPATCH':
                raise ValueError('unexpected wrapper boundary')
            send()
        elif role == 'companion' and not escape:
            folder = SimpleNamespace()
            class Folder:
                def __truediv__(self, field):
                    if field != 'cancel':
                        raise ValueError('unexpected fixture access')
                    return folder
            folder.exists = lambda: not local_clear
            replay_function(self.worker, 'worker', (127, 130), dict(folder=Folder(), result={},
                execute=lambda *args: send() or {}, settings=None, request={'task': 'fixture', 'timeout': 1}))
        elif role == 'companion' and escape:
            replay_function(self.companion_cli, 'main', (122,), dict(vision=None, exit_battle=lambda vision: send()))
        else:
            raise ValueError('unknown fixture role')


class Contract(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        provision(self.root, DEVICE, readback_key=os.urandom(32))
        self.effects = []

    def attempt(self, role, op, *, observe=True, admitted=True, digest=STATE, during=None, **local):
        with acquire(self.root, DEVICE, role, op, clear=True, ttl=60, duration=90) as owner:
            def send():
                owner.reserve(op, STATE, digest, admitted=admitted, clear=True)
                self.effects.append((role, op))
                if during:
                    during()
                if observe:
                    owner.settle(op, 'synthetic-observation')
            self.boundary.run(role, send, **local)

    def test_all_directed_holder_contender_pairs_and_handover(self):
        for holder in ROLES:
            def contend():
                for contender in ROLES:
                    with self.subTest(holder=holder, contender=contender), self.assertRaises(Denied):
                        self.attempt(contender, 'second-' + contender)
                    child = subprocess.run([sys.executable, '-B', '-c',
                        "import sys\nfrom lease import acquire,Denied\ntry:\n with acquire(sys.argv[1],sys.argv[2],sys.argv[3],'peer',clear=True): pass\nexcept Denied as error:\n print(str(error))",
                        str(self.root), DEVICE, contender], cwd=Path(__file__).resolve().parent,
                        capture_output=True, text=True, timeout=10, check=True)
                    self.assertEqual(child.stdout.strip(), 'guard busy or unavailable')
            self.attempt(holder, 'first-' + holder, during=contend)
        self.assertEqual(self.effects, [(role, 'first-' + role) for role in ROLES])
        with closing(connect(self.root, device_key(DEVICE))) as db:
            self.assertEqual(db.execute('SELECT count(*) FROM ops WHERE result IS NOT NULL').fetchone(), (3,))

    def test_no_policy_state_replay_or_recovery_bypass(self):
        for role in ROLES:
            for options in ({'admitted': False}, {'digest': 'b' * 64}):
                with self.subTest(role=role, options=options), self.assertRaises(Denied):
                    self.attempt(role, 'same', **options)
        self.attempt('receiver', 'same')
        for role in ROLES:
            with self.subTest(role=role), self.assertRaises(Denied):
                self.attempt(role, 'same')
        with self.assertRaises(Denied):
            self.attempt('companion', 'exit', escape=True, admitted=False)
        self.assertEqual(self.effects, [('receiver', 'same')])

    def test_original_local_gates_and_preview(self):
        for role in ('receiver', 'cli'):
            with self.subTest(role=role), self.assertRaises(ValueError):
                self.attempt(role, 'local', local_clear=False)
        self.attempt('companion', 'cancelled', local_clear=False)
        self.attempt('cli', 'preview', preview=True)
        self.assertEqual(self.effects, [])
        with closing(connect(self.root, device_key(DEVICE))) as db:
            self.assertEqual(db.execute('SELECT count(*) FROM ops').fetchone(), (0,))

    def unsettled(self, first):
        self.attempt(first, 'in-flight', observe=False)
        for role in ROLES:
            with self.subTest(role=role), self.assertRaises(Denied):
                self.attempt(role, 'new')
        with self.assertRaises(Denied):
            self.attempt('companion', 'cancel-followed-by-exit', escape=True)
        self.assertEqual(self.effects, [(first, 'in-flight')])

    def test_receiver_without_observation_blocks_every_surface(self):
        self.unsettled('receiver')

    def test_wrapper_without_observation_blocks_every_surface(self):
        self.unsettled('cli')

    def test_worker_without_observation_blocks_every_surface(self):
        self.unsettled('companion')

    def test_explicit_exit_is_a_new_intent_not_a_release(self):
        self.attempt('companion', 'separate-exit', escape=True)
        self.assertEqual(self.effects, [('companion', 'separate-exit')])
        with closing(connect(self.root, device_key(DEVICE))) as db:
            self.assertEqual(db.execute('SELECT op,result FROM ops').fetchall(), [('separate-exit', 'synthetic-observation')])


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    for name in ('runtime', 'skill', 'companion'):
        parser.add_argument('--' + name, required=True, type=Path)
    args = parser.parse_args()
    Contract.boundary = Boundary(args.runtime, args.skill, args.companion)
    unittest.main(argv=['conformance_lab'], verbosity=2)
