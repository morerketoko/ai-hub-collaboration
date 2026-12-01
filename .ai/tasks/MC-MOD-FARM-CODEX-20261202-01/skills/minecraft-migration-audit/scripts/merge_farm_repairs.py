"""Merge the verified repairs into a fresh, stopped sibling TEST world."""
import argparse
import io
import json
import shutil
import zlib
from collections import Counter
from pathlib import Path

import nbtlib as nbt
from flock_candidate import unpack
from mc_blueprint import World


class Chunks:
    def __init__(self, world):
        self.world = world
        self.regions = {}
        self.roots = {}

    def root(self, folder, pos, create_version=None):
        xpos, _, zpos = pos
        path = self.world / folder / f'r.{xpos//512}.{zpos//512}.mca'
        slot = (xpos//16 % 32) + 32 * (zpos//16 % 32)
        if path not in self.regions:
            self.regions[path] = bytearray(path.read_bytes() if path.exists() else bytes(8192))
        key = (path, slot)
        if key not in self.roots:
            root = unpack(self.regions[path], slot)
            if root is None:
                if create_version is None:
                    raise ValueError('Missing required chunk')
                root = nbt.File({'DataVersion':create_version, 'Sections':nbt.Compound()})
            self.roots[key] = root
        return self.roots[key]

    def save(self):
        for (path, slot), root in self.roots.items():
            data = self.regions[path]
            assert len(data) % 4096 == 0
            buf = io.BytesIO()
            root.write(buf)
            payload = b'\x02' + zlib.compress(buf.getvalue())
            record = len(payload).to_bytes(4,'big') + payload
            sectors = (len(record)+4095)//4096
            data[slot*4:slot*4+4] = (len(data)//4096).to_bytes(3,'big') + bytes([sectors])
            data.extend(record.ljust(sectors*4096,b'\0'))
        for path, data in self.regions.items():
            path.write_bytes(data)


def replace_air(root, pos, name, props, *, expected_old='minecraft:air'):
    xpos,ypos,zpos = pos
    section, = [part for part in root['sections'] if int(part['Y']) == ypos//16]
    states = section['block_states']
    palette = states['palette']
    bits = max(4,(len(palette)-1).bit_length())
    per = 64//bits
    packed = states.get('data')
    values = [((int(packed[index//per]) >> (bits*(index%per))) & ((1<<bits)-1)) if packed is not None else 0 for index in range(4096)]
    index = ((ypos%16)*16+zpos%16)*16+xpos%16
    if palette[values[index]]['Name'] != expected_old:
        raise ValueError('Unexpected existing block; refusing overwrite')
    entry = nbt.Compound({'Name':nbt.String(name)})
    if props:
        entry['Properties'] = nbt.Compound({key:nbt.String(val) for key,val in props.items()})
    if entry not in palette:
        palette.append(entry)
    values[index] = palette.index(entry)
    bits = max(4,(len(palette)-1).bit_length())
    per = 64//bits
    words = [0]*((4096+per-1)//per)
    for index,val in enumerate(values):
        words[index//per] |= val << (bits*(index%per))
    states['data'] = nbt.LongArray([val if val<2**63 else val-2**64 for val in words])
    root['isLightOn'] = nbt.Byte(0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ('base','donor','stats','dest'):
        parser.add_argument(field,type=Path)
    args = parser.parse_args()
    base,donor,dest = (path.resolve() for path in (args.base,args.donor,args.dest))
    if dest.exists() or not dest.name.startswith('world-combined-test-') or not base.parent == donor.parent == dest.parent:
        raise ValueError('New sibling TEST required')
    sizes = json.loads(args.stats.read_text('utf-8'))
    output, reference = Chunks(base), Chunks(donor)
    repairs = Counter()
    for farm in ('bonefarm','piglin'):
        dim = 'nether' if farm == 'piglin' else 'overworld'
        region = 'DIM-1/region' if farm == 'piglin' else 'region'
        before, after = (World(str(path),dim) for path in (base,donor))
        xmin,ymin,zmin,xmax,ymax,zmax = sizes[farm]['bbox']
        for cx in range((xmin-1)//16,(xmax+1)//16+1):
            for cz in range((zmin-1)//16,(zmax+1)//16+1):
                left, _ = before.block_map(cx,cz)
                right, _ = after.block_map(cx,cz)
                for pos,(name,props) in right.items():
                    xpos,ypos,zpos = pos
                    if not (xmin-1<=xpos<=xmax+1 and ymin-1<=ypos<=ymax+1 and zmin-1<=zpos<=zmax+1):
                        continue
                    if name=='minecraft:crafter' and farm=='bonefarm':
                        crafter, = [ent for ent in output.root(region,pos)['block_entities'] if tuple(int(ent[key]) for key in 'xyz')==pos and ent['id']==name]
                        if len(crafter.get('Items',[])) or list(crafter.get('disabled_slots',[])) not in ([],list(range(1,9))):
                            raise ValueError('Unexpected crafter; refusing to replace configuration')
                        crafter['disabled_slots'] = nbt.IntArray(range(1,9))
                        repairs['crafter'] += 1
                    if name == left.get(pos,('minecraft:air',{}))[0]:
                        continue
                    allowed = ('minecraft:nether_portal',) if farm=='piglin' else ('minecraft:stone','minecraft:redstone_wire')
                    if name not in allowed:
                        raise ValueError('Unexpected donor difference')
                    replace_air(output.root(region,pos),pos,name,props)
                    repairs[name] += 1
                    if name=='minecraft:nether_portal':
                        other = reference.root('DIM-1/poi',pos)
                        key = str(ypos//16)
                        rec, = [row for row in other['Sections'][key]['Records'] if tuple(row['pos'])==pos and row['type']==name]
                        sections = output.root('DIM-1/poi',pos,other['DataVersion'])['Sections']
                        if key not in sections:
                            sections[key] = nbt.Compound({'Valid':nbt.Byte(0),'Records':nbt.List[nbt.Compound]()})
                        records = sections[key]['Records']
                        if not records:
                            records = sections[key]['Records'] = nbt.List[nbt.Compound]()
                        assert not any(tuple(row['pos'])==pos for row in records)
                        records.append(rec)
                        repairs['portal_poi'] += 1
    assert repairs == {'crafter':1,'minecraft:stone':3,'minecraft:redstone_wire':1,'minecraft:nether_portal':6,'portal_poi':6}
    shutil.copytree(base,dest)
    output.regions = {dest/path.relative_to(base):data for path,data in output.regions.items()}
    output.roots = {(dest/path.relative_to(base),slot):root for (path,slot),root in output.roots.items()}
    output.save()
    print(dict(repairs))


if __name__ == '__main__':
    main()
