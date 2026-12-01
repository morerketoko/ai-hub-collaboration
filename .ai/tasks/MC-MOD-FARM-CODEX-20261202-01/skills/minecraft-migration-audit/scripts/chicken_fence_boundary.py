"""Restore the confirmed cherry fence extension and its immediate source neighbors in a new TEST."""
import argparse
from collections import Counter
from functools import lru_cache
from pathlib import Path
import re
import shutil
import zipfile

from mc_blueprint import World, Region
from merge_farm_repairs import Chunks, replace_air


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for field in ('archive','blueprint','world'):
        parser.add_argument(field,type=Path)
    parser.add_argument('--destination',type=Path)
    args=parser.parse_args()
    world=args.world.resolve()
    source,target=World('.'),World(str(world))
    plan={tuple(map(int,m.groups())) for line in args.blueprint.read_text('utf-8-sig').splitlines() if (m:=re.match(r'setblock (-?\d+) (-?\d+) (-?\d+) ',line))}
    if len(plan)!=186:raise ValueError('Unexpected blueprint coverage')
    air=('minecraft:air',{})
    fence='minecraft:cherry_fence'
    dirs=((-1,0),(1,0),(0,-1),(0,1))
    def read(reader,pos):
        return reader.block_map(pos[0]//16,pos[2]//16)[0].get(pos,air)
    with zipfile.ZipFile(args.archive) as archive:
        prefix,=[name[:-9] for name in archive.namelist() if name.endswith('level.dat')]
        @lru_cache(None)
        def region(rx,rz):
            result=Region.__new__(Region);result.data=archive.read(prefix+f'region/r.{rx}.{rz}.mca');result.cache={};return result
        source.region=region
        for reader in (source,target):reader.block_map=lru_cache(None)(reader.block_map)
        xmin=min(pos[0] for pos in plan);anchors=[p for p in plan if p[0]==xmin and read(source,p)[0]==fence and read(source,(xmin-1,p[1],p[2]))[0]==fence];anchor,=anchors
        pending=[(xmin-1,anchor[1],anchor[2])];extension=set()
        while pending:
            pos=pending.pop();x,y,z=pos
            if pos in plan or pos in extension or read(source,pos)[0]!=fence:continue
            if max(abs(x-anchor[0]),abs(z-anchor[2]))>16:raise ValueError('Fence extends beyond guard')
            extension.add(pos);pending.extend((x+dx,y,z+dz) for dx,dz in dirs)
        if len(extension)!=7:raise ValueError('Unexpected fence length')
        area=extension|{anchor}|{(x+dx,y,z+dz) for x,y,z in extension for dx,dz in dirs}|{(x,y+dy,z) for x,y,z in extension for dy in (-1,1)}
        expected={p:read(source,p) for p in area}
        before={p:read(target,p) for p in area}
        changes={p for p in area if before[p]!=expected[p]}
        allowed={'minecraft:air','minecraft:cherry_fence','minecraft:grass_block','minecraft:dirt','minecraft:torch'}
        for p in changes:
            if expected[p][0] not in allowed or before[p][0] not in {'minecraft:air','minecraft:stone','minecraft:copper_ore',fence} or any(p in reader.block_map(p[0]//16,p[2]//16)[1] for reader in (source,target)):
                raise ValueError('Unexpected occupied position or state')
        print('Area:',len(area),'matching:',len(area)-len(changes),'outside fences matching:',sum(before[p]==expected[p] for p in extension),'anchor:',before[anchor]==expected[anchor],'blueprint source states:',sum(read(target,p)==read(source,p) for p in plan),'/',len(plan))
        if not args.destination:return
        dest=args.destination.resolve()
        if dest.exists() or dest.parent!=world.parent or not dest.name.startswith('world-clean-fence-test-') or not changes:raise ValueError('Expected a fresh sibling TEST')
        shutil.copytree(world,dest);edit=Chunks(dest)
        for p in sorted(changes):replace_air(edit.root('region',p),p,*expected[p],expected_old=before[p][0])
        edit.save();saved=World(str(dest));saved.block_map=lru_cache(None)(saved.block_map)
        if any(read(saved,p)!=expected[p] for p in area):raise ValueError('Source-state readback mismatch')
        print('Changed:',dict(Counter(expected[p][0] for p in changes)),'verified:',len(area),'blueprint source states:',sum(read(saved,p)==read(source,p) for p in plan))


if __name__=='__main__':
    main()
