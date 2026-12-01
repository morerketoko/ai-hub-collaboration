"""Add an empty bone sorter and controller to a fresh combined design TEST."""
import argparse
from pathlib import Path
import shutil
import tempfile
import uuid

import nbtlib as nbt
from mc_blueprint import World
from merge_farm_repairs import Chunks, replace_air


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('baseline',type=Path);parser.add_argument('destination',type=Path)
    parser.add_argument('--crafter',type=int,nargs=3,required=True)
    args=parser.parse_args();base=args.baseline.resolve();dest=args.destination.resolve()
    if base.name!='world-design-pig-test-v2' or dest.exists() or dest.parent!=base.parent or not dest.name.startswith('world-design-combined-test-'):raise ValueError('Expected stopped pig design and fresh sibling TEST')
    x,y,z=args.crafter;crafter=(x,y,z);barrel=(x,y,z-1);reader=World(str(base))
    def read(pos):
        blocks,entities=reader.block_map(pos[0]//16,pos[2]//16)
        return blocks.get(pos,('minecraft:air',{}))[0],entities.get(pos)
    if read(crafter)[0]!='minecraft:crafter' or list(read(crafter)[1]['disabled_slots'])!=list(range(1,9)) or read(barrel)!=('minecraft:air',None) or read((x,y+1,z))!=('minecraft:air',None) or read((x+1,y,z))[0]!='minecraft:hopper' or read((x+2,y,z))[0]!='ironchest:diamond_chest':raise ValueError('Unexpected routing footprint')
    pack=Path(__file__).resolve().parents[1]/'bone-control'
    with tempfile.TemporaryDirectory(dir=base.parent,prefix='bone-design-build-') as tmp:
        world=Path(tmp).resolve()/'world'
        if world.parent.parent!=base.parent:raise ValueError('Unexpected staging path')
        shutil.copytree(base,world);shutil.copytree(pack,world/'datapacks/bone-control')
        data=nbt.load(world/'level.dat');enabled=data['Data']['DataPacks']['Enabled'];label='file/bone-control'
        if label in enabled or label in data['Data']['DataPacks']['Disabled']:raise ValueError('Unexpected datapack declaration')
        enabled.append(nbt.String(label));data.save();edit=Chunks(world);root=edit.root('region',barrel)
        replace_air(root,barrel,'minecraft:barrel',{'facing':'north','open':'false'})
        if not root['block_entities']:root['block_entities']=nbt.List[nbt.Compound]()
        root['block_entities'].append(nbt.Compound({'id':nbt.String('minecraft:barrel'),'x':nbt.Int(x),'y':nbt.Int(y),'z':nbt.Int(z-1),'Items':nbt.List[nbt.Compound]()}))
        entities=edit.root('entities',crafter,data['Data']['DataVersion']);chunk=(x//16,z//16)
        if 'Entities' not in entities:
            if set(entities)!={'DataVersion','Sections'}:raise ValueError('Unexpected entity chunk')
            del entities['Sections'];entities['Position']=nbt.IntArray(chunk);entities['Entities']=nbt.List[nbt.Compound]()
        if tuple(entities['Position'])!=chunk or any('farm_test_bone' in entity.get('Tags',[]) for entity in entities['Entities']):raise ValueError('Unexpected marker or chunk')
        token=uuid.uuid4().bytes
        marker=nbt.Compound({'id':nbt.String('minecraft:marker'),'UUID':nbt.IntArray([int.from_bytes(token[i:i+4],'big',signed=True) for i in range(0,16,4)]),'Pos':nbt.List[nbt.Double]([x+0.5,float(y),z+0.5]),'Tags':nbt.List[nbt.String](['farm_test_bone']),'data':nbt.Compound()})
        entities['Entities'].append(marker);edit.save();reader=World(str(world))
        if read(barrel)[0]!='minecraft:barrel' or read(barrel)[1]['Items'] or dest.exists():raise ValueError('Invalid output')
        world.rename(dest)
    print('Installed empty buffer, fresh controller marker and audited datapack')


if __name__=='__main__':main()
