"""Reproduce the pinned three-way source comparison; never import installed code."""
import argparse
import ast
import difflib
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile


PREFIX = 'arknights-automation/skill/runtime/'
RUNTIME = 'arknights_daily_runtime_v12.py'
MANIFEST = 'SOURCE_MANIFEST.json'
ZIP_HASH = 'b97119e69136fad09c1fede118f749e9ec6f9a9e2d6df5f74f09be2cb32ec3d3'
MANIFEST_HASH = '5230a51dd53f4834975169ec117ddc5f96851861866625caafde73a1a2c3b53e'
OBSERVED = '20d6b691ffc351f3085b5e813b800b2d2ad51c256b3b3804aa1eab040beb7dd1'
EXPECTED = 'eb2322e707480d4041393460a3c6645ff1b2e7e33c4544afb601baf99cc1cdba'
BASE_HUNKS = {0, 1, 5, 6, 7, 8, 9, 10, 11, 14, 15, 16}
digest = lambda data: hashlib.sha256(data).hexdigest()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def restore(published, observed):
    def lines(blob):
        return blob.replace(b'\r\n', b'\n').replace(b'\n', b'\r\n').splitlines(True)
    old, new = lines(published), lines(observed)
    merged, index = [], 0
    for tag, left, right, first, last in difflib.SequenceMatcher(None, old, new, autojunk=False).get_opcodes():
        if tag == 'equal':
            merged.extend(old[left:right])
        else:
            merged.extend(new[first:last] if index in BASE_HUNKS else old[left:right])
            index += 1
    baseline = b''.join(merged)
    require(index == 24 and len(baseline) == 1073960 and digest(baseline) == EXPECTED, 'not identical to expected source')
    for data in (published, baseline, observed):
        ast.parse(data)
    return baseline


def dump(path, value):
    path.write_text(json.dumps(value, sort_keys=True), encoding='utf-8')


RUNNER = r'''
import json,os,runpy,sys
from pathlib import Path
root=Path.cwd(); sys.path.insert(0,str(root))
def offline(event,args):
    if event.startswith(('socket.', 'subprocess.', 'os.spawn', 'os.exec', 'ctypes.dlopen','os.startfile','os.system')):
        raise RuntimeError('offline experiment refused external capability')
sys.addaudithook(offline)
if sys.argv[1]=='check':
    sys.argv=['ark.py','check','--task','sss']; runpy.run_path('ark.py',run_name='__main__')
else:
    import receiver_setup_v1 as setup
    data,_,target=setup.profile(root=root)
    print(json.dumps(setup.preflight(data,target,probe=False,root=root)))
'''


def probe(root, phase, mode, expected):
    proc = subprocess.run([sys.executable, '-B', '-I', '-X', 'utf8', '-c', RUNNER, mode], cwd=root,
                          capture_output=True, encoding='utf-8', timeout=45)
    require(proc.returncode == expected, 'unexpected offline exit: ' + phase)
    answer = json.loads(proc.stdout)
    if expected == 2:
        require(RUNTIME in answer.get('error', '') and answer.get('game_completion_claimed') is False,
                'different reason for rejection')
    else:
        require(answer.get('game_actions') == 0, 'missing no-action evidence')
        if mode == 'preflight':
            require(answer.get('environment_probed') is False, 'unexpected environment probe')
    print(phase, mode, 'exit', proc.returncode)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for option in ('archive', 'runtime', 'scratch'):
        parser.add_argument('--' + option, required=True, type=Path)
    args = parser.parse_args()
    scratch, live = args.scratch.resolve(strict=True), args.runtime.resolve(strict=True)
    require(scratch != live and not scratch.is_relative_to(live.parent.parent), 'scratch inside deployment')
    packed = args.archive.read_bytes()
    require(digest(packed) == ZIP_HASH, 'archive not pinned release')
    names = [MANIFEST, RUNTIME, 'maa_portable_runtime_v1.py', 'daily_home_state_v1.py']
    source = {name: (live / name).read_bytes() for name in names}
    require(digest(source[MANIFEST]) == MANIFEST_HASH and digest(source[RUNTIME]) == OBSERVED, 'installed baseline changed')
    with tempfile.TemporaryDirectory(dir=scratch, prefix='ark-p0-offline-') as temp, zipfile.ZipFile(io.BytesIO(packed)) as archive:
        root = Path(temp)
        release_manifest = archive.read(PREFIX + MANIFEST)
        release_rows = {row['path']: row for row in json.loads(release_manifest)['files']}
        installed_rows = {row['path']: row for row in json.loads(source[MANIFEST])['files']}
        require(release_rows.keys() == installed_rows.keys() and len(release_rows) == 597, 'manifest shape changed')
        changed = {name for name in release_rows if release_rows[name] != installed_rows[name]}
        require(changed == set(names[1:]), 'unexpected component delta')
        for name, row in release_rows.items():
            target = (root / name).resolve()
            require(target.is_relative_to(root), 'invalid release path')
            data = archive.read(PREFIX + name)
            require(len(data) == row['bytes'] and digest(data) == row['sha256'].lower(), 'release mismatch')
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
        (root / MANIFEST).write_bytes(release_manifest)
        profile = root / 'config/receiver_profile.json'
        package = 'com.hypergryph.arknights'
        dump(profile, dict(schema_version=1, account_key='synthetic', game_package=package, python=sys.executable, mumu_root=str(root)))
        dump(root / 'config/game_runtime_target_v1.json', dict(package=package, created_timestamp='synthetic', android_version='fixture'))
        binding = dict(profile_sha256=digest(profile.read_bytes()).upper(), account_key='synthetic', managed_files={})
        def bind(manifest):
            dump(root / 'config/receiver_binding_v1.json', binding | dict(source_manifest_sha256=digest(manifest).upper()))
        bind(release_manifest)
        probe(root, 'published', 'check', 0)
        baseline = restore((root / RUNTIME).read_bytes(), source[RUNTIME])
        for name in names:
            if name not in (MANIFEST, RUNTIME):
                require(digest(source[name]) == installed_rows[name]['sha256'].lower(), 'overlay not pinned')
            (root / name).write_bytes(source[name])
        bind(source[MANIFEST])
        probe(root, 'observed', 'check', 2)
        (root / RUNTIME).write_bytes(baseline)
        probe(root, 'reconstructed', 'check', 0)
        (root / 'nx_main').mkdir()
        (root / 'nx_main/mumu-cli.exe').touch()
        probe(root, 'reconstructed', 'preflight', 0)
    require(not root.exists() and all((live / name).read_bytes() == source[name] for name in names), 'cleanup or source postcheck failed')
    print('597 verified release entries; expected bytes reproduced; source postcheck unchanged; scratch removed')


if __name__ == '__main__':
    main()
