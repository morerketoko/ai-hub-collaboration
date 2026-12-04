import os
from pathlib import Path
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from contextlib import closing
from unittest.mock import patch

from lease import Denied, acquire, connect, device_key, provision, recover


DEVICE = 'synthetic-one'
STATE = 'a' * 64


def reserve(owner, op='op-1', observed=STATE, admitted=True):
    owner.reserve(op, STATE, observed, admitted=admitted, clear=True)


def worker(root, mode):
    with acquire(root, DEVICE, 'cli', 'child', clear=True) as owner:
        if mode == 'pending':
            reserve(owner)
        print(owner.token, flush=True)
        if mode == 'wait':
            input()
        else:
            os._exit(17)


class LeaseLab(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        provision(self.root, DEVICE, readback_key=os.urandom(32))

    def owner(self, **kwargs):
        return acquire(self.root, DEVICE, 'receiver', 'trial', clear=True, **kwargs)

    def crash(self, mode):
        child = subprocess.run([sys.executable, '-B', __file__, mode, str(self.root)],
                               capture_output=True, text=True, timeout=12)
        self.assertEqual(child.returncode, 17, child.stderr)
        return child.stdout.strip()

    def recover(self, token, **kwargs):
        evidence = dict(manual_clear=True, queue_idle=True, evidence='synthetic-independent-observation')
        recover(self.root, DEVICE, token, **(evidence | kwargs))

    def test_other_process_same_and_different_device(self):
        with subprocess.Popen([sys.executable, '-B', __file__, 'wait', str(self.root)],
                              stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as child:
            try:
                self.assertEqual(len(child.stdout.readline().strip()), 32)
                with self.assertRaises(Denied), self.owner():
                    self.fail('duplicate owner')
                provision(self.root, 'synthetic-two')
                with acquire(self.root, 'synthetic-two', 'receiver', 'other', clear=True):
                    pass
            finally:
                child.communicate('\n', timeout=6)
        self.assertEqual(child.returncode, 0)
        with self.owner():
            pass

    def test_dotnet_file_share_none_interoperability(self):
        shell = shutil.which('pwsh') or shutil.which('powershell')
        self.assertIsNotNone(shell)
        command = "try { $f=[IO.File]::Open($env:P0_TEST_GUARD,'Open','ReadWrite','None'); $f.Dispose(); exit 0 } catch [IO.IOException] { if (($_.Exception.HResult -band 65535) -eq 32) {exit 23}; exit 24 }"
        args = [shell, '-NoProfile', '-NonInteractive', '-Command', command]
        env = os.environ | {'P0_TEST_GUARD': str(self.root / (device_key(DEVICE) + '.guard'))}
        with self.owner():
            self.assertEqual(subprocess.run(args, env=env, timeout=12).returncode, 23)
        self.assertEqual(subprocess.run(args, env=env, timeout=12).returncode, 0)

    def test_exception_cleanup(self):
        with self.assertRaisesRegex(ValueError, 'synthetic'), self.owner():
            raise ValueError('synthetic')
        with self.owner():
            pass

    def test_expiry_renew_deadline(self):
        now = [0]
        with self.owner(ttl=2, duration=3, clock=lambda: now[0]) as owner:
            now[0] = 1.5
            owner.renew(clear=True)
            now[0] = 3
            with self.assertRaises(Denied):
                owner.renew(clear=True)
            with self.assertRaises(Denied), self.owner():
                pass
        now[0] = 0
        with self.owner(ttl=1, duration=3, clock=lambda: now[0]) as owner:
            now[0] = 1
            with self.assertRaises(Denied):
                reserve(owner)

    def test_manual_cancel_and_unknown_occupation(self):
        for observed in (False, None):
            with self.assertRaises(Denied), acquire(self.root, DEVICE, 'cli', 'other', clear=observed):
                pass
        with self.owner() as owner:
            with self.assertRaises(Denied):
                owner.renew(clear=None)
            with self.assertRaises(Denied):
                reserve(owner)
        with self.owner() as owner:
            owner.cancel()
            with self.assertRaises(Denied):
                reserve(owner)

    def test_partial_or_missing_storage_is_not_recreated(self):
        with self.assertRaises(sqlite3.OperationalError), acquire(self.root, 'synthetic-unknown', 'cli', 'other', clear=True):
            pass
        with self.assertRaises(FileExistsError):
            provision(self.root, DEVICE)
        with self.assertRaises(Denied):
            device_key('../unstable')

    def test_crash_never_auto_recovers(self):
        token = self.crash('empty')
        with self.assertRaises(Denied), self.owner():
            pass
        for override in ({'queue_idle':None}, {'manual_clear':False}, {'evidence':''}):
            with self.assertRaises(Denied):
                self.recover(token, **override)
        with self.assertRaises(Denied):
            self.recover('stale-token')
        with patch('lease.identity', side_effect=Denied('unknown')), self.assertRaises(Denied):
            self.recover(token)
        with closing(connect(self.root, device_key(DEVICE))) as db:
            birth = db.execute('SELECT birth FROM owner').fetchone()[0]
        with patch('lease.identity', return_value=birth), self.assertRaises(Denied):
            self.recover(token)
        self.recover(token)
        with self.owner() as new:
            self.assertNotEqual(new.token, token)

    def test_unknown_effect_quarantined_after_crash(self):
        token = self.crash('pending')
        with self.assertRaisesRegex(Denied, 'quarantine'):
            self.recover(token)
        with self.assertRaises(Denied), self.owner():
            pass

    def test_policy_state_replay_and_readback(self):
        with self.owner() as owner:
            for observed, admitted in ((STATE, False), ('b' * 64, True)):
                with self.assertRaises(Denied):
                    reserve(owner, observed=observed, admitted=admitted)
            reserve(owner)
            with self.assertRaises(Denied):
                reserve(owner, 'other-target')
            owner.settle('op-1', 'independent-fake-readback')
            owner.settle('op-1', 'independent-fake-readback')
        with self.owner() as owner:
            with self.assertRaises(Denied):
                reserve(owner)
            self.assertEqual(owner.db.execute("SELECT count(*) FROM events WHERE kind='settle'").fetchone(), (1,))

    def test_conflicting_readback_holds_device(self):
        with self.owner() as owner:
            reserve(owner)
            owner.settle('op-1', 'first')
            with self.assertRaisesRegex(Denied, 'quarantine'):
                owner.settle('op-1', 'conflict')
            with self.assertRaises(Denied):
                reserve(owner, 'other')
        with self.assertRaises(Denied), self.owner():
            pass


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] in ('wait', 'empty', 'pending'):
        worker(sys.argv[2], sys.argv[1])
    else:
        unittest.main()
