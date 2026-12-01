"""Restore only source-confirmed stone missing around the skeleton spawner."""
import argparse
import json
import shutil
import zipfile
from collections import Counter
from functools import lru_cache
from pathlib import Path

from mc_blueprint import Region, World
from merge_farm_repairs import Chunks, replace_air


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ('source','base','stats','destination'):
        parser.add_argument(field,type=Path)
    args = parser.parse_args()
    base,dest = args.base.resolve(),args.destination.resolve()
    if dest.exists() or dest.parent != base.parent or not dest.name.startswith('world-shell-test-'):
        raise ValueError('Fresh sibling test world required')
    target, original = World(str(base)),World('.')
    target.block_map = lru_cache(None)(target.block_map)
    x,y,z,upper_x,upper_y,upper_z = json.loads(args.stats.read_text('utf-8'))['bonefarm']['bbox']
    centers = []
    for cx in range(x//16,upper_x//16+1):
        for cz in range(z//16,upper_z//16+1):
            for pos,entry in target.block_map(cx,cz)[1].items():
                if x<=pos[0]<=upper_x and y<=pos[1]<=upper_y and z<=pos[2]<=upper_z and entry.get('SpawnData',{}).get('entity',{}).get('id')=='minecraft:skeleton':
                    centers.append(pos)
    (sx,sy,sz), = centers
    positions = []
    with zipfile.ZipFile(args.source) as archive:
        @lru_cache(None)
        def region(rx,rz):
            suffix = f'/region/r.{rx}.{rz}.mca'
            name, = [n for n in archive.namelist() if n.endswith(suffix) and not {'DIM-1','DIM1','dimensions'}.intersection(n.split('/'))]
            result = Region.__new__(Region)
            result.data,result.cache = archive.read(name),{}
            return result
        original.region = region
        original.block_map = lru_cache(None)(original.block_map)
        for xpos in range(sx-3,sx+4):
            for zpos in range(sz-3,sz+4):
                for ypos in range(sy-2,sy+3):
                    pos = xpos,ypos,zpos
                    before,after = [ww.block_map(xpos//16,zpos//16)[0].get(pos,('minecraft:air',{}))[0] for ww in (target,original)]
                    if before == after:
                        continue
                    if (before,after) != ('minecraft:air','minecraft:stone') or pos in target.block_map(xpos//16,zpos//16)[1]:
                        raise ValueError('Unexpected block mismatch')
                    positions.append(pos)
    if Counter(pos[1]-sy for pos in positions) != {-2:22,-1:40,0:24,1:24,2:49}:
        raise ValueError('Unexpected shell profile')
    shutil.copytree(base,dest)
    edit = Chunks(dest)
    for pos in positions:
        replace_air(edit.root('region',pos),pos,'minecraft:stone',{})
    edit.save()
    saved = World(str(dest))
    saved.block_map = lru_cache(None)(saved.block_map)
    if not all(saved.block_map(pos[0]//16,pos[2]//16)[0].get(pos)==('minecraft:stone',{}) for pos in positions):
        raise ValueError('Readback mismatch')
    print('Verified source-matched stones:',len(positions))


if __name__ == '__main__':
    main()
