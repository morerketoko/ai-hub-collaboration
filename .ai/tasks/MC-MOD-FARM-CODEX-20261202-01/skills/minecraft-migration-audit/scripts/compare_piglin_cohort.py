"""Compare marked TEST cohort identities and movement without printing private positions."""
import argparse
from collections import Counter
from functools import lru_cache
from math import dist, floor
from pathlib import Path

import nbtlib
from mc_blueprint import Region


def collect(world, centers):
    found = {}
    for folder, center in zip(('DIM-1/entities', 'entities'), centers):
        @lru_cache(None)
        def region(rx, rz):
            path = world/folder/f'r.{rx}.{rz}.mca'
            return Region(path) if path.is_file() else None
        x, _, z = center
        for cx in range((x-40)//16,(x+40)//16+1):
            for cz in range((z-40)//16,(z+40)//16+1):
                data = region(cx>>5,cz>>5)
                for ent in ((data.chunk(cx,cz) or {}).get('Entities',[]) if data else []):
                    if 'pw_new' not in ent.get('Tags',[]) or ent['id'] != 'minecraft:zombified_piglin':
                        continue
                    key = tuple(ent['UUID'])
                    if key in found:
                        raise ValueError('Duplicate marked entity')
                    found[key] = folder, ent
    return found


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('baseline','closed','opened'):
        parser.add_argument(name,type=Path)
    for name in ('nether','overworld'):
        parser.add_argument('--'+name,nargs=3,type=int,required=True)
    args = parser.parse_args()
    centers = args.nether,args.overworld
    base = collect(args.baseline,centers)
    for label,world in [('closed',args.closed),('open',args.opened)]:
        scores = {str(r['Name']):int(r['Score']) for r in nbtlib.load(world/'data/scoreboard.dat')['data']['PlayerScores'] if r['Objective']=='pw'}
        group = collect(world,centers)
        if not base or scores.get('initial') != len(base) or scores.get('cohort_ticks') != 2400 or group.keys() != base.keys():
            raise ValueError('Incomplete trace or changed cohort')
        moved = sum(dim != base[key][0] or dist(ent['Pos'],base[key][1]['Pos'])>1 for key,(dim,ent) in group.items())
        tags = Counter(tag for _,ent in group.values() for tag in ent['Tags'] if tag.startswith('pc_'))
        heights = Counter(floor(ent['Pos'][1])-args.nether[1] for dim,ent in group.values() if dim=='DIM-1/entities')
        print(label,'same identities',len(group),'moved over 1 block',moved,'events',dict(tags),'nether feet relative heights',dict(heights))
