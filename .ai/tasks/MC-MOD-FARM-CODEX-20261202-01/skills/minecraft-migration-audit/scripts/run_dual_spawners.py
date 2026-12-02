import argparse
import os
from pathlib import Path
import queue
import shutil
import subprocess
import tempfile
import threading
import time
import zipfile
from collections import Counter

from mc_blueprint import World


def inventory(world, bone, portal):
    reader = World(str(world))
    bx, by, bz = bone
    px, py, pz = portal
    groups = []
    for pos, kind in [((bx+3, by-5, bz), 'ironchest:diamond_chest'), ((bx+1, by-5, bz-1), 'minecraft:barrel'), ((px+2, py-27, pz-1), 'minecraft:barrel'), ((px+2, py-27, pz+1), 'minecraft:barrel')]:
        record = reader.block_map(pos[0]//16, pos[2]//16)[1][pos]
        assert record['id'] == kind
        counts = Counter()
        for item in record['Items']:
            counts[item['id']] += item['count']
        groups.append(counts)
    collected = groups[2] + groups[3]
    return groups[0]['minecraft:bone_meal'], groups[1]['minecraft:arrow'], collected['minecraft:gold_nugget'], collected['minecraft:rotten_flesh']


def window(args, world):
    process = subprocess.Popen([args.java, '-Xms512M', '-Xmx4G', '-XX:ActiveProcessorCount=4', '@libraries/net/neoforged/neoforge/21.1.267/win_args.txt', '--nogui', '--world', world.name], cwd=args.server, stdin=-1, stdout=-1, stderr=-2, text=True, encoding='utf8', errors='replace')
    lines = queue.Queue()
    def drain():
        for line in process.stdout:
            lines.put(line)
    threading.Thread(target=drain, daemon=True).start()
    def send(command):
        process.stdin.write(command+'\n')
        process.stdin.flush()
    def wait(key, seconds=180):
        deadline = time.monotonic()+seconds
        while time.monotonic() < deadline:
            try:
                line = lines.get(timeout=1)
            except queue.Empty:
                if process.poll() is not None:
                    raise RuntimeError('Test server exited before marker: '+key)
                continue
            if key in line:
                return line.partition(key)[2].strip()
        raise RuntimeError('Missing marker: '+key)
    try:
        wait('Done (')
        for command in ('tick freeze', 'difficulty normal', 'gamerule doDaylightCycle false', 'time set midnight', 'gamerule doMobSpawning false', 'gamerule mobGriefing true'):
            send(command)
        for dim, (xpos, ypos, zpos) in [('overworld', args.bone), ('overworld', args.portal), ('the_nether', args.pig)]:
            send(f'execute in minecraft:{dim} run forceload add {xpos-16} {zpos-16} {xpos+16} {zpos+16}')
        time.sleep(3)
        for dim, pos, command, marker in [('overworld', args.bone, 'bone_spawn_arm', 'BONE_ARMED'), ('the_nether', args.pig, 'fresh_spawner_arm', 'FRESH_SPAWNER_ARMED')]:
            coords = ' '.join(map(str, pos))
            send(f'execute in minecraft:{dim} positioned {coords} run {command}')
            wait(marker)
        send('tick unfreeze')
        send('tick sprint 4800')
        wait('Sprint completed', 420)
        send('tick freeze')
        for command, marker in [('bone_spawn_report','BONE_TRACE '), ('fresh_spawner_report','FRESH_COUNTS ')]:
            send(command)
            print(marker+wait(marker), flush=True)
        send('save-all flush')
        wait('Saved the game')
        send('stop')
        assert process.wait(90) == 0
    finally:
        if process.poll() is None:
            send('stop')
            process.wait(90)


def main():
    parser = argparse.ArgumentParser()
    for key in ('server', 'javac', 'java'):
        parser.add_argument(key, type=Path)
    for key in ('bone', 'pig', 'portal'):
        parser.add_argument('--'+key, type=int, nargs=3, required=True)
    args = parser.parse_args()
    server = args.server.resolve()
    assert (server.parent.name, server.name) == ('codex-mod-farm-20261202-test', 'server-source-iron')
    props = (server/'server.properties').read_text('utf8').splitlines()
    assert 'server-ip=127.0.0.1' in props and 'server-port=0' in props
    base = server/'rollback-test-combined-v2/restored-world'
    with tempfile.TemporaryDirectory(dir=server, prefix='trial-dual-') as stage, tempfile.TemporaryDirectory(dir=server, prefix='trial-build-') as compiled:
        world, build = Path(stage), Path(compiled)
        shutil.copytree(base, world, dirs_exist_ok=True)
        initial = inventory(world, args.bone, args.portal)
        print('Baseline:', initial, flush=True)
        assert initial == (1838, 0, 0, 0)
        lib = server/'libraries'
        front = lib/'net/neoforged/neoforge/21.1.267/neoforge-21.1.267-server.jar'
        classpath = os.pathsep.join(path.as_posix() for path in [front, *lib.rglob('*.jar')])
        specs = [('BoneSpawnerProbe', 'bone_spawn_audit'), ('FreshSpawnerProbe', 'fresh_spawner_audit')]
        sources = [Path(__file__).resolve().parents[1]/'probe'/(name+'.java') for name, mod in specs]
        argfile = build/'compile.args'
        argfile.write_text(f'-proc:none\n-encoding UTF-8\n-classpath "{classpath}"\n-d "{build.as_posix()}"\n'+'\n'.join('"'+path.as_posix()+'"' for path in sources), 'utf8')
        subprocess.run([args.javac, '@'+str(argfile)], check=True)
        target = server/'mods/dual-spawner-local-test.jar'
        with target.open('xb') as handle:
            try:
                with zipfile.ZipFile(handle, 'w') as jar:
                    metadata = 'modLoader="javafml"\nloaderVersion="[4,)"\nlicense="All Rights Reserved"\n'
                    for name, mod in specs:
                        entry = 'audit/probe/'+name+'.class'
                        jar.write(build/entry, entry)
                        metadata += f'[[mods]]\nmodId="{mod}"\nversion="1.0"\ndisplayName="{name}"\n'
                    jar.writestr('META-INF/neoforge.mods.toml', metadata)
                handle.close()
                for cycle in (1, 2):
                    window(args, world)
                    print('Saved window', cycle, inventory(world, args.bone, args.portal), flush=True)
            finally:
                handle.close()
                target.unlink()
        assert inventory(base, args.bone, args.portal) == initial
    assert not world.exists() and not build.exists() and not target.exists()
    print('Temporary world, build and probe removed')


if __name__ == '__main__':
    main()
