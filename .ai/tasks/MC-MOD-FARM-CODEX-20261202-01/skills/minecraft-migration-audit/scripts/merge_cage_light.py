"""Transfer engine-generated lighting and heightmaps only across identical cage terrain."""
import argparse
from copy import deepcopy
import json
from pathlib import Path
import shutil
import zipfile

from mc_blueprint import Region, World
from merge_farm_repairs import Chunks


def sections(chunk):
    return {int(section['Y']):section for section in chunk['sections']}


def lighting(chunk):
    return {y:tuple(part.get(key) for key in ('SkyLight','BlockLight')) for y,part in sections(chunk).items()}


def sample(world, center):
    sx,sy,sz=center
    values=[]
    for x in range(sx-2,sx+3):
        for z in range(sz-2,sz+3):
            part=sections(world.chunk(x//16,z//16))[sy//16]
            data=part.get('BlockLight')
            index=((sy%16)*16+z%16)*16+x%16
            values.append((data[index//2] >> (4*(index%2))) & 15 if data is not None else 0)
    return values


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for field in ('source','stats','baseline','reference','destination'):
        parser.add_argument(field,type=Path)
    args=parser.parse_args()
    base,ref,dest=[p.resolve() for p in (args.baseline,args.reference,args.destination)]
    if dest.exists() or dest.parent!=base.parent or ref.parent!=base.parent or not dest.name.startswith('world-clean-light-test-') or ref==base:
        raise ValueError('Expected fresh sibling TEST and separate stopped reference')
    target,engine=World(str(base)),World(str(ref))
    box=json.loads(args.stats.read_text('utf-8'))['bonefarm']['bbox']
    centers=[pos for cx in range(box[0]//16,box[3]//16+1) for cz in range(box[2]//16,box[5]//16+1) for pos,be in target.block_map(cx,cz)[1].items() if all(lo<=v<=hi for lo,v,hi in zip(box[:3],pos,box[3:])) and be.get('SpawnData',{}).get('entity',{}).get('id')=='minecraft:skeleton']
    center,=centers
    sx,_,sz=center
    core={(x//16,z//16) for x in range(sx-3,sx+4) for z in range(sz-3,sz+4)}
    halo={(cx+dx,cz+dz) for cx,cz in core for dx in (-1,0,1) for dz in (-1,0,1)}
    for cx,cz in halo:
        left,right=[world.chunk(cx,cz) for world in (target,engine)]
        if not left or not right or left['DataVersion']!=right['DataVersion'] or left['Status']!=right['Status'] or right.get('isLightOn')!=1:
            raise ValueError('Missing chunk or unverified reference lighting')
        if target.block_map(cx,cz)[0]!=engine.block_map(cx,cz)[0] or sections(left).keys()!=sections(right).keys():
            raise ValueError('Block or section mismatch in validation halo')
        if (cx,cz) not in core and lighting(left)!=lighting(right):
            raise ValueError('Lighting difference extends beyond repair boundary')
    with zipfile.ZipFile(args.source) as archive:
        prefix,=[name[:-9] for name in archive.namelist() if name.endswith('level.dat')]
        source=World('.')
        for rx,rz in {(cx>>5,cz>>5) for cx,cz in core}:
            region=Region.__new__(Region);region.cache={};region.data=archive.read(prefix+f'region/r.{rx}.{rz}.mca');source.regions[rx,rz]=region
        wanted=sample(source,center)
    if sample(engine,center)!=wanted:
        raise ValueError('Engine reference does not match source cage sample')
    shutil.copytree(base,dest)
    editor,reference=Chunks(dest),Chunks(ref)
    for cx,cz in core:
        pos=cx*16,0,cz*16
        current,other=[obj.root('region',pos) for obj in (editor,reference)]
        current['Heightmaps']=deepcopy(other['Heightmaps'])
        current['isLightOn']=deepcopy(other['isLightOn'])
        for y,section in sections(current).items():
            for key in ('SkyLight','BlockLight'):
                if key in sections(other)[y]:section[key]=deepcopy(sections(other)[y][key])
                else:section.pop(key,None)
    editor.save()
    saved=World(str(dest))
    for cx,cz in core:
        result=saved.chunk(cx,cz);original=target.chunk(cx,cz);reference_chunk=engine.chunk(cx,cz)
        if lighting(result)!=lighting(reference_chunk) or result['Heightmaps']!=reference_chunk['Heightmaps'] or result.get('isLightOn')!=1:
            raise ValueError('Cache readback mismatch')
        def remaining(chunk):
            data={k:v for k,v in chunk.items() if k not in ('sections','Heightmaps','isLightOn')}
            data['sections']=[{k:v for k,v in part.items() if k not in ('SkyLight','BlockLight')} for part in chunk['sections']]
            return data
        if remaining(result)!=remaining(original):raise ValueError('Non-cache data changed')
    if sample(saved,center)!=wanted:raise ValueError('Source readback mismatch')
    print('Checked terrain chunks:',len(halo),'cache-only chunks:',len(core),'source center sample:',len(wanted),'dark samples:',wanted.count(0))


if __name__=='__main__':
    main()
