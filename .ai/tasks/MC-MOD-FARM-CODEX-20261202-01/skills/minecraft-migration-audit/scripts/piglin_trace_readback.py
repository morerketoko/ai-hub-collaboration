"""Read a stopped TEST's passive tracing counters and aggregate marked entities near each gate."""
import argparse
from collections import Counter
from functools import lru_cache
from math import floor
from pathlib import Path

import nbtlib
from mc_blueprint import Region, World


def survivors(world, dimension, center, radius):
    terrain = World(str(world), dimension)
    blocks = lru_cache(None)(terrain.block_map)
    folder = Path(terrain.region_dir).parent / 'entities'
    @lru_cache(None)
    def region(rx, rz):
        path = folder / f'r.{rx}.{rz}.mca'
        return Region(path) if path.is_file() else None
    x, y, z = center
    counts, floors, health = Counter(), Counter(), Counter()
    for cx in range((x-radius)//16, (x+radius)//16+1):
        for cz in range((z-radius)//16, (z+radius)//16+1):
            data = region(cx>>5, cz>>5)
            for entity in ((data.chunk(cx,cz) or {}).get('Entities', []) if data else []):
                if entity.get('id') != 'minecraft:zombified_piglin':
                    continue
                ex,ey,ez = entity['Pos']
                if (ex-x)**2+(ey-y)**2+(ez-z)**2 > radius**2:
                    continue
                tags = set(entity.get('Tags', []))
                category = 'observed' if 'pw_new' in tags else ('preexisting' if 'pw_old' in tags else 'untracked')
                counts[category] += 1
                if category == 'observed':
                    foot = floor(ex),floor(ey-0.01),floor(ez)
                    floors[blocks(foot[0]//16,foot[2]//16)[0].get(foot,('air', {}))[0]] += 1
                    health[float(entity.get('Health',0))] += 1
    return dict(counts),dict(floors),dict(health)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('world', type=Path)
    parser.add_argument('--nether', nargs=3, type=int, required=True)
    parser.add_argument('--overworld', nargs=3, type=int, required=True)
    args = parser.parse_args()
    scores = nbtlib.load(args.world/'data/scoreboard.dat')['data']['PlayerScores']
    measured = {str(row['Name']):int(row['Score']) for row in scores if row['Objective']=='pw'}
    if 'ticks' not in measured:
        raise ValueError('No persisted trace ticks')
    print('Counters:',{key:measured.get(key,0) for key in ('ticks','near','seen','gate','exit')})
    for dimension in ('nether','overworld'):
        print(dimension,survivors(args.world,dimension,getattr(args,dimension),40))
