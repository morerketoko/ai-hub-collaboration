"""Compare the source roof enclosure and optionally restore missing blocks to a fresh TEST."""
import argparse
from collections import Counter
from functools import lru_cache
import json
from pathlib import Path
import shutil
import zipfile

from mc_blueprint import Region, World
from merge_farm_repairs import Chunks, replace_air


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ('source', 'base', 'stats'):
        parser.add_argument(field, type=Path)
    parser.add_argument('--destination', type=Path)
    args = parser.parse_args()
    base = args.base.resolve()
    xmin, ymin, zmin, xmax, ymax, zmax = json.loads(args.stats.read_text('utf-8'))['piglin']['bbox']
    source, target = World('.', 'nether'), World(str(base), 'nether')
    expected, changes, previous = {}, {}, {}
    with zipfile.ZipFile(args.source) as archive:
        @lru_cache(None)
        def region(rx, rz):
            suffix = f'DIM-1/region/r.{rx}.{rz}.mca'
            name, = [item for item in archive.namelist() if item == suffix or item.endswith('/' + suffix)]
            result = Region.__new__(Region)
            result.data, result.cache = archive.read(name), {}
            return result
        source.region = region
        for cx in range((xmin-8)//16, (xmax+8)//16+1):
            for cz in range((zmin-8)//16, (zmax+8)//16+1):
                original, _ = source.block_map(cx, cz)
                current, entities = target.block_map(cx, cz)
                for pos, state in original.items():
                    xpos, ypos, zpos = pos
                    if not (xmin-8 <= xpos <= xmax+8 and ymin-1 <= ypos <= ymax+8 and zmin-8 <= zpos <= zmax+8):
                        continue
                    if state[0] not in {'minecraft:nether_bricks','minecraft:nether_brick_fence','minecraft:cherry_stairs'}:
                        continue
                    expected[pos] = state
                    if current.get(pos) == state:
                        continue
                    before = current.get(pos, ('minecraft:air', {}))[0]
                    foundation = ypos == ymin-1 and before == 'minecraft:bedrock' and state[0] == 'minecraft:nether_bricks'
                    if (before != 'minecraft:air' and not foundation) or pos in entities:
                        raise ValueError('Refusing to replace occupied or mismatched position')
                    changes[pos] = state
                    previous[pos] = before
    print('Source structural sample:',len(expected),'missing:',dict(Counter(state[0] for state in changes.values())))
    if not args.destination:
        return
    dest = args.destination.resolve()
    if dest.exists() or dest.parent != base.parent or not dest.name.startswith('world-pig-enclosure-test-') or not changes:
        raise ValueError('Expected new sibling TEST and nonempty change set')
    shutil.copytree(base, dest)
    editor = Chunks(dest)
    for pos, (name, props) in changes.items():
        replace_air(editor.root('DIM-1/region', pos), pos, name, props, expected_old=previous[pos])
    editor.save()
    saved = World(str(dest), 'nether')
    read = lru_cache(None)(saved.block_map)
    if not all(read(pos[0]//16, pos[2]//16)[0].get(pos) == state for pos, state in expected.items()):
        raise ValueError('Saved structure differs from source')
    print('Readback:',len(expected),'source states matched')


if __name__ == '__main__':
    main()
