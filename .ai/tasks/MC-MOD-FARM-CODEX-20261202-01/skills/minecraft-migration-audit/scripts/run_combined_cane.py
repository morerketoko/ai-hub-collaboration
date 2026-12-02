import argparse
from collections import Counter
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import threading
import zipfile

from mc_blueprint import World
from observe_cane import observe


def census(path, stats, inlet, protected=None):
    world = World(str(path))
    xpos, ypos, zpos = inlet
    def entity(pos):
        return world.block_map(pos[0] // 16, pos[2] // 16)[1][pos]
    original = entity((xpos, ypos, zpos - 1))['Items']
    barrel = entity((xpos + 1, ypos - 1, zpos))['Items']
    assert len(original) == 108 and (original == protected if protected is not None else not barrel)
    cane = observe(path, stats['sugarcane']['bbox'])
    xmin, ymin, zmin, xmax, ymax, zmax = stats['chickens']['bbox']
    eggs = Counter()
    boxes = 0
    for cx in range(xmin // 16, xmax // 16 + 1):
        for cz in range(zmin // 16, zmax // 16 + 1):
            for (xpos, ypos, zpos), record in world.block_map(cx, cz)[1].items():
                if xmin <= xpos <= xmax and ymin <= ypos <= ymax and zmin <= zpos <= zmax and 'chest' in record['id']:
                    boxes += 1
                    for item in record.get('Items', []):
                        if 'egg' in item['id']:
                            eggs[item['id']] += item['count']
    print('cane', cane, 'total', cane['standing'] + sum(cane['counts'].values()), 'chicken area chests', boxes, dict(eggs), flush=True)
    return original


def window(java, client, world, inlet):
    env = dict(os.environ, CANE_TRIAL_WORLD=str(world), CANE_TRIAL_INPUT=','.join(map(str, inlet)), CANE_TRIAL_PREPARE='0')
    markers = {'CANE_CLIENT_TRIAL_READY', 'CANE_CLIENT_TRIAL_WINDOW_COMPLETE', 'All dimensions are saved'}
    seen = set()
    proc = subprocess.Popen([java, '@test-launch.args'], cwd=client, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding='utf8', errors='replace')
    def drain():
        for line in proc.stdout:
            seen.update(key for key in markers if key in line)
    thread = threading.Thread(target=drain, daemon=True)
    thread.start()
    try:
        code = proc.wait(480)
    finally:
        if proc.poll() is None:
            proc.terminate()
            proc.wait(40)
    thread.join(10)
    if code or markers != seen:
        raise RuntimeError('Client window or world save incomplete')


def main():
    parser = argparse.ArgumentParser()
    for key in ('restored', 'client', 'stats', 'libraries', 'javac', 'java'):
        parser.add_argument(key, type=Path)
    parser.add_argument('--inlet', type=int, nargs=3, required=True)
    args = parser.parse_args()
    client = args.client.resolve()
    if client.name != 'client-integrated-v1' or args.restored.resolve() != client.parent / 'server-source-iron/rollback-test-combined-v2/restored-world':
        raise ValueError('Expected dedicated TEST client and v2 restoration')
    stats = json.loads(args.stats.read_text('utf8'))
    with tempfile.TemporaryDirectory(dir=client.parent, prefix='trial-compile-') as temp, tempfile.TemporaryDirectory(dir=client/'saves', prefix='trial-cane-') as saved:
        build, world = Path(temp), Path(saved)
        shutil.copytree(args.restored, world, dirs_exist_ok=True)
        original = census(world, stats, args.inlet)
        first = args.libraries / 'net/neoforged/neoforge/21.1.267/neoforge-21.1.267-client.jar'
        classpath = os.pathsep.join(path.as_posix() for path in [first, *args.libraries.rglob('*.jar')])
        source = Path(__file__).parent / 'cane_trial/CaneClientTrial.java'
        argfile = build / 'compile.args'
        argfile.write_text(f'-proc:none\n-encoding UTF-8\n-classpath "{classpath}"\n-d "{build.as_posix()}"\n"{source.as_posix()}"\n', encoding='utf8')
        subprocess.run([args.javac, '@' + str(argfile)], check=True)
        target = client / 'mods/cane-client-local-trial.jar'
        with target.open('xb') as handle:
            try:
                with zipfile.ZipFile(handle, 'w') as jar:
                    entry = 'audit/probe/CaneClientTrial.class'
                    jar.write(build/entry, entry)
                    jar.writestr('META-INF/neoforge.mods.toml', 'modLoader="javafml"\nloaderVersion="[4,)"\nlicense="All Rights Reserved"\n[[mods]]\nmodId="cane_client_trial"\nversion="1.0"\ndisplayName="Local cane trial"\n')
                handle.close()
                for cycle in (1, 2):
                    window(args.java, client, world, args.inlet)
                    print('Saved window', cycle)
                    census(world, stats, args.inlet, original)
            finally:
                handle.close()
                target.unlink()
    assert not world.exists() and not build.exists() and not target.exists()
    print('Temporary world, compiler output and probe removed')


if __name__ == '__main__':
    main()
