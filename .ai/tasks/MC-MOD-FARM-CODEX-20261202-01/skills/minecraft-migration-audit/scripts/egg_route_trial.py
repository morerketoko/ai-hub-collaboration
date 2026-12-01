"""Paired portal lure test on fresh copies of a stopped, marked TEST cohort."""
import argparse
from pathlib import Path
import queue
import shutil
import subprocess
import tempfile
import threading
import time


def trial(args, egg):
    server = args.baseline.resolve().parent
    props = (server / 'server.properties').read_text().splitlines()
    if args.baseline.name != 'world-pig-cohort-powered-v1' or 'server-ip=127.0.0.1' not in props or 'server-port=0' not in props:
        raise ValueError('Expected isolated loopback TEST with the known stopped baseline')
    with tempfile.TemporaryDirectory(dir=server, prefix='world-egg-route-test-') as tmp:
        world = Path(tmp)
        if world.resolve().parent != server:
            raise ValueError('Unsafe world path')
        shutil.copytree(args.baseline, world, dirs_exist_ok=True)
        def boot():
            child = subprocess.Popen([args.java, '-Xms512M', '-Xmx4G', '-XX:ActiveProcessorCount=4', '@libraries/net/neoforged/neoforge/21.1.267/win_args.txt', '--nogui', '--world', world.name], cwd=server, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding='utf8', errors='replace')
            output = queue.Queue()
            def drain():
                for line in child.stdout:
                    output.put(line)
            threading.Thread(target=drain, daemon=True).start()
            return child, output
        process, lines = boot()
        def send(command):
            process.stdin.write(command + '\n')
            process.stdin.flush()
        def wait(token, seconds=180):
            deadline = time.monotonic() + seconds
            while time.monotonic() < deadline:
                try:
                    line = lines.get(timeout=1)
                except queue.Empty:
                    if process.poll() is not None:
                        raise RuntimeError('Server stopped before ' + token)
                    continue
                if token in line:
                    return line.split(token)[-1].strip()
            raise TimeoutError(token)
        def here(command, dim='the_nether'):
            center = args.nether if dim == 'the_nether' else args.overworld
            send(f'execute in minecraft:{dim} positioned ' + ' '.join(map(str, center)) + ' run ' + command)
        def verify(test):
            here('execute ' + test + ' run say ROUTE_BLOCK_OK')
            wait('ROUTE_BLOCK_OK', 10)
        def exit_command(command):
            here(command, 'overworld')
        def exit_check(test):
            exit_command('execute '+test+' run say EXIT_CHECK_OK')
            wait('EXIT_CHECK_OK', 10)
        def read_bins():
            bins = []
            for side in (-1, 1):
                exit_command(f'data get block ~2 ~-27 ~{side} Items')
                bins.append(wait('following block data:', 10))
            print('exit bins', bins, flush=True)
            return bins
        def read():
            counts = {}
            for tag in ('all', 'pc_east', 'pc_gate', 'pc_exit'):
                pair = []
                extra = '' if tag == 'all' else ',tag=' + tag
                for dim in ('the_nether', 'overworld'):
                    here('execute store result score audit_count pw if entity @e[type=minecraft:zombified_piglin,distance=..48,tag=pw_new' + extra + ']', dim)
                    send('scoreboard players get audit_count pw')
                    pair.append(int(wait('audit_count has', 10).split()[0]))
                counts[tag] = pair
            return counts
        try:
            wait('Done (')
            for dim in ('the_nether', 'overworld'):
                here('forceload add ~-16 ~-16 ~16 ~16', dim)
            time.sleep(3)
            send('tick freeze')
            send('gamerule mobGriefing true')
            if getattr(args, 'collector', False):
                exit_check('if block ~ ~ ~ nether_portal if block ~1 ~ ~ nether_portal')
                for side in (-1, 1):
                    exit_command(f'fill ~-1 ~-26 ~{side} ~2 ~2 ~{side} air')
                    for wall in (-2, 3):
                        exit_command(f'fill ~{wall} ~-26 ~{side} ~{wall} ~2 ~{side} stone')
                    exit_command(f'fill ~-1 ~-26 ~{side*2} ~2 ~2 ~{side*2} stone')
                    exit_command(f'fill ~-1 ~-27 ~{side} ~1 ~-27 ~{side} hopper[facing=east]')
                    exit_command(f'setblock ~2 ~-27 ~{side} barrel')
                    exit_command(f'setblock ~2 ~-26 ~{side} hopper[facing=down]')
                    for dx in (0, 1):
                        exit_command(f'setblock ~{dx} ~-1 ~{side} oak_trapdoor[open=true,facing={"south" if side == 1 else "north"}]')
                    exit_check(f'if block ~2 ~-27 ~{side} barrel unless data block ~2 ~-27 ~{side} Items[0]')
                exit_command('fill ~-1 ~-26 ~ ~2 ~-2 ~ stone')
                exit_check('if block ~ ~ ~ nether_portal if block ~1 ~ ~ nether_portal')
                exit_command('kill @e[type=item,distance=..36]')
                exit_check('unless entity @e[type=item,distance=..36]')
                for side in (-1, 1):
                    exit_check(f'unless data block ~2 ~-27 ~{side} Items[0]')
            verify('if block ~ ~ ~ minecraft:spawner if block ~8 ~2 ~ minecraft:nether_portal')
            for dx, dy in ((2,-1),(3,0),(4,1),(5,1),(6,2),(7,2),(8,2)):
                here(f'fill ~{dx} ~{dy} ~1 ~{dx} ~{dy+2} ~1 air')
                here(f'setblock ~{dx} ~{dy-1} ~1 nether_bricks')
                verify(f'if block ~{dx} ~{dy-1} ~1 nether_bricks if block ~{dx} ~{dy} ~1 air if block ~{dx} ~{dy+2} ~1 air')
            here('fill ~8 ~2 ~-2 ~8 ~4 ~-1 air')
            here('fill ~8 ~1 ~-2 ~8 ~1 ~-1 nether_bricks')
            height = args.egg_height
            if height != 2:
                here(f'fill ~8 ~{height} ~-1 ~8 ~4 ~-1 air')
                here(f'setblock ~8 ~{height-1} ~-1 nether_bricks')
            if egg:
                here(f'setblock ~8 ~{height} ~-1 turtle_egg')
            if getattr(args, 'shield', False):
                if height != 0:
                    raise ValueError('Shield layout needs low egg height')
                for dx, dz in ((7,-1),(9,-1),(8,-2)):
                    here(f'fill ~{dx} ~ ~{dz} ~{dx} ~2 ~{dz} glass')
                here('setblock ~8 ~3 ~-1 glass')
                here('setblock ~8 ~ ~ glass')
                verify('if block ~8 ~1 ~ obsidian if block ~8 ~2 ~ nether_portal if block ~8 ~3 ~-1 glass')
            verify(f'if block ~8 ~2 ~ nether_portal if block ~8 ~{height} ~-1 ' + ('turtle_egg' if egg else 'air') + f' if block ~8 ~{height+1} ~-1 air if block ~8 ~{height+2} ~-1 air')
            before = read()
            if before != {'all':[41,0], 'pc_east':[0,0], 'pc_gate':[0,0], 'pc_exit':[0,0]}:
                raise ValueError(f'Unexpected cohort: {before}')
            send('scoreboard players set cohort_ticks pw 0')
            if args.observe:
                here(f'execute positioned ~8 ~{height} ~-1 run egg_goal_arm')
            send('scoreboard players set running pw 1')
            send('tick sprint 2400')
            wait('cohort_window_complete')
            wait('Sprint completed')
            print('egg', egg, 'final', read(), flush=True)
            if args.observe:
                send('egg_goal_report')
                print('observer', wait('EGG_GOAL', 10), flush=True)
            verify('if block ~8 ~2 ~ nether_portal')
            here(f'execute store success score egg_left pw if block ~8 ~{height} ~-1 turtle_egg')
            send('scoreboard players get egg_left pw')
            print('egg remaining', wait('egg_left has', 10), flush=True)
            if getattr(args, 'collector', False):
                read_bins()
                send('tick sprint 600')
                wait('Sprint completed')
                print('post-settle', read(), flush=True)
                saved_bins = read_bins()
                if getattr(args, 'restart', False):
                    send('save-all flush')
                    wait('Saved the game')
                    send('stop')
                    if process.wait(timeout=90) != 0:
                        raise RuntimeError('Unclean checkpoint exit')
                    process, lines = boot()
                    wait('Done (')
                    send('tick freeze')
                    if read_bins() != saved_bins:
                        raise ValueError('Runtime inventories differ after restart')
                    here(f'execute store success score egg_left pw if block ~8 ~{height} ~-1 turtle_egg')
                    send('scoreboard players get egg_left pw')
                    print('restart egg', wait('egg_left has', 10), 'inventories matched', flush=True)
                    if getattr(args, 'fresh', False):
                        here('fresh_spawner_arm')
                        wait('FRESH_SPAWNER_ARMED', 15)
                        for window in (1, 2):
                            send('tick sprint 2400')
                            wait('Sprint completed')
                            send('fresh_spawner_report')
                            print('fresh window', window, wait('FRESH_COUNTS', 10), flush=True)
                            read_bins()
                        verify('if block ~8 ~ ~-1 turtle_egg')
        finally:
            if process.poll() is None:
                send('stop')
                process.wait(timeout=90)
        if process.returncode:
            raise RuntimeError('Unclean exit')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('baseline', type=Path)
    parser.add_argument('java', type=Path)
    parser.add_argument('--egg-height', type=int, choices=(0, 2), default=2)
    parser.add_argument('--observe', action='store_true', help='Requires the optional TEST observer mod')
    parser.add_argument('--collector', action='store_true', help='Build paired drop shafts and empty collector bins only in the runtime copy')
    parser.add_argument('--shield', action='store_true', help='Enclose low lure in a glass pocket without filling its required headroom')
    parser.add_argument('--restart', action='store_true', help='Compare collector inventories after restarting the same copy')
    parser.add_argument('--fresh', action='store_true', help='Requires fresh-spawner TEST probe, shielded low egg, collector and restart')
    for dimension in ('nether', 'overworld'):
        parser.add_argument('--'+dimension, nargs=3, type=int, required=True)
    args = parser.parse_args()
    if args.fresh and not (args.restart and args.collector and args.shield and args.egg_height == 0):
        parser.error('Fresh-spawner trial requires --restart --collector --shield --egg-height 0')
    for use_egg in ((True,) if args.fresh else (False, True)):
        trial(args, use_egg)
