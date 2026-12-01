"""Migrate the source farm cohort into a fresh sibling TEST; audit by identity after restarts."""
import argparse
from collections import Counter
from copy import deepcopy
import json
from math import floor
from pathlib import Path
import shutil
import zipfile

import nbtlib as nbt
from flock_candidate import unpack, uid
from merge_farm_repairs import Chunks


def roots(data):
    for slot in range(1024):
        if any(data[slot*4:slot*4+3]):
            yield unpack(data,slot)


def read_source(archive_path, box):
    result = {}
    with zipfile.ZipFile(archive_path) as archive:
        prefix, = [name[:-9] for name in archive.namelist() if name.endswith('level.dat')]
        for rx in range(box[0]//512,box[3]//512+1):
            for rz in range(box[2]//512,box[5]//512+1):
                data = archive.read(prefix+f'DIM-1/entities/r.{rx}.{rz}.mca')
                for root in roots(data):
                    for ent in root['Entities']:
                        pos = tuple(map(floor,ent['Pos']))
                        if ent['id'] != 'minecraft:zombified_piglin' or not all(lo<=val<=hi for lo,val,hi in zip(box[:3],pos,box[3:])):
                            continue
                        if uid(ent) in result or tuple(root['Position']) != (pos[0]//16,pos[2]//16):
                            raise ValueError('Duplicate or misplaced source entity')
                        result[uid(ent)] = ent
    if len(result)!=33:
        raise ValueError('Unexpected source cohort size')
    return result


def convert(source):
    ent = deepcopy(source)
    equipment = ent.pop('equipment')
    if set(equipment)!={'mainhand'} or int(ent.pop('anger_end_time'))!=-1 or ent.pop('puzzleslib:spawn_type')!='SPAWNER' or 'drop_chances' in ent:
        raise ValueError('Unsupported equipment, anger, drop policy or provenance')
    ent['HandItems'] = nbt.List[nbt.Compound]([equipment['mainhand'],nbt.Compound()])
    ent['AngerTime'] = nbt.Int(0)
    ent['FallDistance'] = nbt.Float(ent.pop('fall_distance'))
    ent['neoforge:spawn_type'] = nbt.String('SPAWNER')
    for attr in ent['attributes']:
        name = str(attr['id']).removeprefix('minecraft:')
        if name not in {'spawn_reinforcements','attack_damage','follow_range','knockback_resistance','movement_speed'}:
            raise ValueError('Unmapped source attribute')
        attr['id'] = nbt.String(('minecraft:zombie.' if name=='spawn_reinforcements' else 'minecraft:generic.') + name)
    return ent


def find(world, wanted):
    found = {}
    for region in world.rglob('entities/r.*.*.mca'):
        for root in roots(region.read_bytes()):
            for ent in root['Entities']:
                key = uid(ent)
                if key in wanted:
                    if key in found:
                        raise ValueError('Duplicate migrated identity')
                    found[key] = ent
    return found


def verify(world, expected, static):
    actual = find(world,expected)
    if actual.keys()!=expected.keys():
        raise ValueError(f'Identity count {len(actual)}/{len(expected)}')
    errors, weapons = Counter(),Counter()
    for key,src in expected.items():
        ent = actual[key]
        for field in ('id','HandItems','neoforge:spawn_type','IsBaby','LeftHanded','Health','PersistenceRequired'):
            if ent.get(field,0)!=src.get(field,0):
                errors[field]+=1
        target_attrs = {a['id']:a for a in ent['attributes']}
        for attr in src['attributes']:
            if target_attrs.get(attr['id'])!=attr:
                errors[str(attr['id'])]+=1
        if static and ent!=src:
            errors['static full NBT']+=1
        weapons[str(ent.get('HandItems',[{}])[0].get('id','empty'))]+=1
    print('Identities:',len(actual),'young:',sum(int(e.get('IsBaby',0)) for e in actual.values()),'weapons:',dict(weapons),'differences:',dict(errors))
    if errors:
        raise ValueError('Entity verification mismatch')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    for field in ('source','stats','world'):
        parser.add_argument(field,type=Path)
    parser.add_argument('--destination',type=Path)
    args=parser.parse_args()
    expected={key:convert(value) for key,value in read_source(args.source,json.loads(args.stats.read_text('utf-8'))['piglin']['bbox']).items()}
    world=args.world.resolve()
    if args.destination:
        dest=args.destination.resolve()
        if dest.exists() or dest.parent!=world.parent or not dest.name.startswith('world-pig-cohort-candidate-') or find(world,expected):
            raise ValueError('Expected a fresh sibling TEST and no source identity in baseline')
        version=nbt.load(world/'level.dat')['Data']['DataVersion']
        shutil.copytree(world,dest)
        edit=Chunks(dest)
        for ent in expected.values():
            pos=tuple(map(floor,ent['Pos']))
            root=edit.root('DIM-1/entities',pos,version)
            if 'Entities' not in root:
                if 'Position' in root or set(root)!={'DataVersion','Sections'}:
                    raise ValueError('Unexpected entity chunk format')
                del root['Sections']
                root['Position']=nbt.IntArray([pos[0]//16,pos[2]//16])
                root['Entities']=nbt.List[nbt.Compound]()
            if tuple(root['Position'])!=(pos[0]//16,pos[2]//16):
                raise ValueError('Wrong entity chunk position')
            root['Entities'].append(ent)
        edit.save()
        world=dest
    verify(world,expected,bool(args.destination))
