"""Plan or verify a small source-derived portal apron; never emit block-entity data."""
import argparse
from collections import Counter
from functools import lru_cache
from pathlib import Path
import zipfile

from mc_blueprint import Region, World


def audit(source, target, anchor, *, verify=False):
    original = World('.')
    current = World(str(target))
    air = ('minecraft:air', {})
    terrain = {'minecraft:stone', 'minecraft:coal_ore', 'minecraft:dirt'}
    with zipfile.ZipFile(source) as archive:
        prefix, = [name[:-9] for name in archive.namelist() if name.endswith('level.dat')]
        @lru_cache(None)
        def region(rx, rz):
            result = Region.__new__(Region)
            result.data = archive.read(prefix + f'region/r.{rx}.{rz}.mca')
            result.cache = {}
            return result
        original.region = region
        reads = [lru_cache(None)(world.block_map) for world in (original, current)]
        xpos, ypos, zpos = anchor
        plan, mismatches, doors = [], Counter(), []
        for y in range(ypos-3, ypos+5):
            for x in range(xpos-3, xpos+4):
                for z in range(zpos-3, zpos+3):
                    pos = (x,y,z)
                    pair = [read(x//16,z//16) for read in reads]
                    if any(pos in entities for _, entities in pair):
                        raise ValueError('Occupied block entity in edit bounds')
                    (name, props), before = [blocks.get(pos,air) for blocks,_ in pair]
                    if name == 'minecraft:nether_portal':
                        doors.append(pos)
                    if (name,props) == before:
                        continue
                    mismatches[name] += 1
                    if verify:
                        continue
                    if before[0] not in terrain:
                        raise ValueError('Unexpected non-terrain block')
                    state = name + ('['+','.join(f'{k}={v}' for k,v in sorted(props.items()))+']' if props else '')
                    if name != 'minecraft:nether_portal':
                        plan.append(f'setblock {x} {y} {z} {state}')
                    else:
                        plan.append(f'setblock {x} {y} {z} minecraft:air')
        if len(doors) != 6 or anchor not in doors:
            raise ValueError('Expected six source portal blocks, including ignition point')
        if not verify:
            plan.append('setblock %s %s %s minecraft:fire' % anchor)
        return plan, mismatches


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('target', type=Path)
    parser.add_argument('anchor', type=int, nargs=3)
    parser.add_argument('--verify', action='store_true')
    args = parser.parse_args()
    plan, counts = audit(args.source, args.target, tuple(args.anchor), verify=args.verify)
    if args.verify:
        print('Mismatched source states:', dict(counts))
        raise SystemExit(bool(counts))
    print('\n'.join(plan))
