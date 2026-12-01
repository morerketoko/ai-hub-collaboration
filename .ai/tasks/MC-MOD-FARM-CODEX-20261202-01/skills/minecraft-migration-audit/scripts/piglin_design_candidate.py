"""Build the tested design as a separate, stopped TEST, never an in-place repair."""
import argparse
from collections import Counter
from functools import lru_cache
from itertools import product
from pathlib import Path
import shutil
import tempfile

import nbtlib as nbt
from mc_blueprint import World
from merge_farm_repairs import Chunks, replace_air


def layout():
    nether, surface = {}, {}
    def fill(plan, start, end, name, **properties):
        for pos in product(*(range(left, right+1) for left, right in zip(start, end))):
            plan[pos] = ('minecraft:'+name, properties)
    for dx, dy in ((2,-1),(3,0),(4,1),(5,1),(6,2),(7,2),(8,2)):
        fill(nether,(dx,dy,1),(dx,dy+2,1),'air'); nether[dx,dy-1,1]=('minecraft:nether_bricks',{})
    fill(nether,(8,2,-2),(8,4,-1),'air'); fill(nether,(8,1,-2),(8,1,-1),'nether_bricks')
    fill(nether,(8,0,-1),(8,4,-1),'air'); nether[8,-1,-1]=('minecraft:nether_bricks',{})
    nether[8,0,-1]=('minecraft:turtle_egg',{'eggs':'1','hatch':'0'})
    for dx,dz in ((7,-1),(9,-1),(8,-2)):
        fill(nether,(dx,0,dz),(dx,2,dz),'glass')
    nether[8,3,-1]=nether[8,0,0]=('minecraft:glass',{})
    for side in (-1,1):
        fill(surface,(-1,-26,side),(2,2,side),'air')
        for wall in (-2,3): fill(surface,(wall,-26,side),(wall,2,side),'stone')
        fill(surface,(-1,-26,side*2),(2,2,side*2),'stone')
        fill(surface,(-1,-27,side),(1,-27,side),'hopper',facing='east',enabled='true')
        surface[2,-27,side]=('minecraft:barrel',{'facing':'north','open':'false'})
        surface[2,-26,side]=('minecraft:hopper',{'facing':'down','enabled':'true'})
        for dx in (0,1): surface[dx,-1,side]=('minecraft:oak_trapdoor',{'facing':'south' if side==1 else 'north','half':'bottom','open':'true','powered':'false','waterlogged':'false'})
    fill(surface,(-1,-26,0),(2,-2,0),'stone')
    return nether,surface


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('base',type=Path);parser.add_argument('--destination',type=Path)
    for dim in ('nether','overworld'):parser.add_argument('--'+dim,nargs=3,type=int,required=True)
    args=parser.parse_args();base=args.base.resolve();dest=args.destination.resolve() if args.destination else None
    if base.name!='world-clean-fence-test-v1' or (dest and (dest.parent!=base.parent or dest.exists() or not dest.name.startswith('world-design-pig-test-'))):raise ValueError('Expected stopped baseline and unused sibling TEST')
    edits=[];planned=[];air=('minecraft:air',{})
    for folder,origin,plan in zip(('DIM-1',''),(args.nether,args.overworld),layout()):
        reader=lru_cache(None)(World(str(base/folder)).block_map)
        def state(pos):return reader(pos[0]//16,pos[2]//16)[0].get(pos,air)
        if state(tuple(origin))[0]!=('minecraft:spawner' if folder else 'minecraft:nether_portal'):raise ValueError('Wrong anchor')
        for offset,new in plan.items():
            pos=tuple(left+right for left,right in zip(origin,offset));old=state(pos)
            if pos in reader(pos[0]//16,pos[2]//16)[1] or old[0] in ('minecraft:obsidian','minecraft:nether_portal','minecraft:spawner'):raise ValueError('Protected design overlap: '+old[0])
            planned.append((folder,pos,new))
            if old!=new:edits.append((folder,pos,old,new))
    print('Checked:',len(planned),'changes:',len(edits),'replaced:',dict(Counter(old[0] for _,_,old,_ in edits)))
    if not dest:return
    known={'air','nether_bricks','oak_door','stone','dirt','stone_bricks','copper_ore','diorite','granite','grass_block','birch_fence_gate','birch_fence','lantern','andesite'}
    if len(planned)!=734 or len(edits)!=388 or any(old[0] not in {'minecraft:'+name for name in known} for _,_,old,_ in edits):raise ValueError('Baseline differs from reviewed footprint')
    with tempfile.TemporaryDirectory(dir=base.parent,prefix='design-build-stage-') as stage:
        scratch=Path(stage).resolve()/'world'
        if scratch.parent.parent!=base.parent:raise ValueError('Unexpected staging location')
        build(base,scratch,planned,edits,air)
        if dest.exists() or dest.parent!=base.parent:raise ValueError('Destination changed')
        scratch.rename(dest)


def build(base,dest,planned,edits,air):
    shutil.copytree(base,dest);chunks=Chunks(dest)
    for folder,pos,old,(block,props) in edits:
        root=chunks.root(folder+'/region' if folder else 'region',pos);replace_air(root,pos,block,props,expected_old=old[0])
        if block in ('minecraft:barrel','minecraft:hopper'):
            entity=nbt.Compound({key:nbt.Int(val) for key,val in zip('xyz',pos)});entity['id']=nbt.String(block);entity['Items']=nbt.List[nbt.Compound]()
            if block=='minecraft:hopper':entity['TransferCooldown']=nbt.Int(0)
            if not root['block_entities']:root['block_entities']=nbt.List[nbt.Compound]()
            root['block_entities'].append(entity)
    chunks.save();readers={folder:lru_cache(None)(World(str(dest/folder)).block_map) for folder in ('DIM-1','')}
    for folder,pos,expected in planned:
        blocks,entities=readers[folder](pos[0]//16,pos[2]//16)
        if blocks.get(pos,air)!=expected:raise ValueError('Design readback failed')
        if expected[0] in ('minecraft:hopper','minecraft:barrel') and (entities[pos]['id']!=expected[0] or entities[pos]['Items']):raise ValueError('Collector readback failed')
    print('Verified layout:',len(planned))


if __name__=='__main__':main()
