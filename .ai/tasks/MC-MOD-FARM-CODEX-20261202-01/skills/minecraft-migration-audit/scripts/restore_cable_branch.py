"""Restore a bounded source cable branch ending at an existing diamond chest."""
import argparse
import shutil
import zipfile
from collections import Counter, deque
from functools import lru_cache
from pathlib import Path

import nbtlib as nbt
from mc_blueprint import Region, World
from merge_farm_repairs import Chunks, replace_air


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ('source','base','dest'):
        parser.add_argument(field,type=Path)
    parser.add_argument('start',nargs=3,type=int)
    parser.add_argument('previous',nargs=3,type=int)
    args = parser.parse_args()
    base,dest = args.base.resolve(),args.dest.resolve()
    if dest.exists() or dest.parent != base.parent or not dest.name.startswith('world-cable-test-'):
        raise ValueError('New sibling TEST required')
    source,target = World('.'),World(str(base))
    archive = zipfile.ZipFile(args.source)
    directions = {'up':(0,1,0),'down':(0,-1,0),'south':(0,0,1),'north':(0,0,-1),'east':(1,0,0),'west':(-1,0,0)}
    @lru_cache(None)
    def region(rx,rz):
        suffix = f'/region/r.{rx}.{rz}.mca'
        entry, = [name for name in archive.namelist() if name.endswith(suffix) and not {'DIM-1','DIM1','dimensions'}.intersection(name.split('/'))]
        result = Region.__new__(Region)
        result.data,result.cache = archive.read(entry),{}
        return result
    source.region = region
    for world in (source,target):
        world.block_map = lru_cache(None)(world.block_map)
    def at(world,pos):
        blocks,entities = world.block_map(pos[0]//16,pos[2]//16)
        return *blocks.get(pos,('minecraft:air',{})), entities.get(pos)
    def neighbor(pos,delta):
        return tuple(a+b for a,b in zip(pos,delta))
    cable,connector = 'toms_storage:inventory_cable','toms_storage:inventory_cable_connector'
    queue,seen,changes = deque([tuple(args.start)]),{tuple(args.previous)},{}
    edits = Chunks(base)
    if at(source,tuple(args.previous))[0] != cable or at(target,tuple(args.previous))[0] != cable:
        raise ValueError('Missing boundary cable')
    while queue:
        pos = queue.popleft()
        if pos in seen:
            continue
        if len(seen)>23:
            raise ValueError('Unexpected branch length')
        seen.add(pos)
        name,props,source_entity = at(source,pos)
        old,_,target_entity = at(target,pos)
        if old not in {'minecraft:'+kind for kind in ('air','dirt','snow','grass_block')} or target_entity:
            raise ValueError('Occupied route')
        root = edits.root('region',pos)
        if name == cable and not source_entity:
            queue.extend(neighbor(pos,delta) for key,delta in directions.items() if props.get(key)=='true')
        elif name == connector and source_entity and source_entity['id']=='toms_storage:inv_cable_connector':
            endpoint = neighbor(pos,directions[props['facing']])
            if any(at(world,endpoint)[0]!='ironchest:diamond_chest' for world in (source,target)):
                raise ValueError('Endpoint chest missing')
            if source_entity.keys()-{'id','x','y','z','keepPacked','components'} or source_entity.get('components') or source_entity.get('keepPacked'):
                raise ValueError('Connector has additional configuration')
            root['block_entities'].append(nbt.Compound({'id':nbt.String(source_entity['id']), **{key:nbt.Int(val) for key,val in zip('xyz',pos)},'keepPacked':nbt.Byte(0)}))
        else:
            raise ValueError('Unexpected branch node')
        replace_air(root,pos,name,props,expected_old=old)
        changes[pos] = (name,props)
    if Counter(name for name,_ in changes.values()) != {cable:22,connector:1}:
        raise ValueError('Unexpected branch topology')
    prev = tuple(args.previous)
    old,_,_ = at(target,prev)
    name,props,_ = at(source,prev)
    replace_air(edits.root('region',prev),prev,name,props,expected_old=old)
    changes[prev] = (name,props)
    archive.close()
    shutil.copytree(base,dest)
    edits.regions = {dest/path.relative_to(base):data for path,data in edits.regions.items()}
    edits.roots = {(dest/path.relative_to(base),slot):root for (path,slot),root in edits.roots.items()}
    edits.save()
    result = World(str(dest))
    result.block_map = lru_cache(None)(result.block_map)
    for pos,(name,props) in changes.items():
        actual,state,entity = at(result,pos)
        if actual!=name or state!=props or (name==connector and (not entity or entity['id']!='toms_storage:inv_cable_connector')):
            raise ValueError('Branch readback mismatch')
    print('Verified 22 cable segments, endpoint connector and boundary state')


if __name__ == '__main__':
    main()
