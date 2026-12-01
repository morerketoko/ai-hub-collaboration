"""Create a new offline TEST copy; never edit an existing destination."""
import argparse
import copy
import gzip
import io
import json
import math
import shutil
import zipfile
import zlib
from collections import Counter, defaultdict
from pathlib import Path

import nbtlib as nbt


def unpack(data, slot):
    entry = data[slot * 4:slot * 4 + 4]
    start = int.from_bytes(entry[:3], 'big') * 4096
    if not start:
        return None
    size = int.from_bytes(data[start:start + 4], 'big')
    if data[start + 4] != 2 or size < 2 or size + 4 > entry[3] * 4096:
        raise ValueError('Unsupported or invalid region entry')
    return nbt.File.parse(io.BytesIO(zlib.decompress(data[start + 5:start + 4 + size])))


def uid(entity):
    return tuple(map(int, entity['UUID']))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('source_zip', 'stats', 'baseline', 'new_copy'):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    baseline, dest = args.baseline.resolve(), args.new_copy.resolve()
    if dest.exists() or dest.parent != baseline.parent or not dest.name.startswith('world-flock-test-'):
        raise ValueError('New sibling TEST destination required')
    xmin, ymin, zmin, xmax, ymax, zmax = json.loads(args.stats.read_text('utf-8'))['chickens']['bbox']
    groups = defaultdict(dict)
    birds = {}
    with zipfile.ZipFile(args.source_zip) as archive:
        levels = [name for name in archive.namelist() if name.split('/')[-1] == 'level.dat']
        if len(levels) != 1:
            raise ValueError('Ambiguous source world settings')
        source_level = nbt.File.parse(io.BytesIO(gzip.decompress(archive.read(levels[0]))))
        source_cramming = int(source_level['Data']['game_rules']['minecraft:max_entity_cramming'])
        for rx in range(xmin // 512, xmax // 512 + 1):
            for rz in range(zmin // 512, zmax // 512 + 1):
                name = f'r.{rx}.{rz}.mca'
                hits = [item for item in archive.namelist() if item.endswith('/entities/' + name) and not any(part in item.split('/') for part in ('DIM-1', 'DIM1', 'dimensions'))]
                if len(hits) != 1:
                    raise ValueError('Ambiguous source entity region')
                data = archive.read(hits[0])
                for slot in range(1024):
                    root = unpack(data, slot)
                    for entity in root['Entities'] if root else ():
                        if entity['id'] != 'minecraft:chicken':
                            continue
                        xpos, ypos, zpos = map(math.floor, entity['Pos'])
                        if not (xmin <= xpos <= xmax and ymin <= ypos <= ymax and zmin <= zpos <= zmax):
                            continue
                        key = uid(entity)
                        if key in birds or tuple(root['Position']) != (xpos // 16, zpos // 16):
                            raise ValueError('Duplicate or misplaced source entity')
                        birds[key] = entity
                        groups[name].setdefault(slot, []).append(entity)
    counts = Counter(str(entity['variant']) for entity in birds.values())
    if counts != {'minecraft:temperate': 542, 'minecraft:warm': 189}:
        raise ValueError('Unexpected source flock')
    for region in baseline.rglob('entities/r.*.*.mca'):
        data = region.read_bytes()
        for slot in range(1024):
            root = unpack(data, slot)
            if root and any(uid(entity) in birds for entity in root['Entities']):
                raise ValueError('Existing source UUID in baseline')
    target_version = nbt.load(baseline / 'level.dat')['Data']['DataVersion']
    shutil.copytree(baseline, dest)
    target_level = nbt.load(dest / 'level.dat')
    target_level['Data']['GameRules']['maxEntityCramming'] = nbt.String(str(source_cramming))
    target_level.save()
    if int(nbt.load(dest / 'level.dat')['Data']['GameRules']['maxEntityCramming']) != source_cramming:
        raise ValueError('Cramming rule readback mismatch')
    for name, slots in groups.items():
        region = dest / 'entities' / name
        data = bytearray(region.read_bytes())
        if len(data) % 4096:
            raise ValueError('Unaligned destination region')
        for slot, entities in slots.items():
            root = unpack(data, slot)
            if root is None:
                xpos, _, zpos = map(math.floor, entities[0]['Pos'])
                root = nbt.File({'DataVersion': nbt.Int(target_version),
                                 'Position': nbt.IntArray([xpos // 16, zpos // 16]),
                                 'Entities': nbt.List[nbt.Compound]()})
            for source in entities:
                converted = copy.deepcopy(source)
                if 'fall_distance' in converted:
                    converted['FallDistance'] = nbt.Float(converted['fall_distance'])
                root['Entities'].append(converted)
            buf = io.BytesIO()
            root.write(buf)
            payload = b'\x02' + zlib.compress(buf.getvalue())
            record = len(payload).to_bytes(4, 'big') + payload
            sectors = (len(record) + 4095) // 4096
            data[slot*4:slot*4+4] = (len(data)//4096).to_bytes(3, 'big') + bytes([sectors])
            data.extend(record.ljust(sectors*4096, b'\0'))
        region.write_bytes(data)
        saved = region.read_bytes()
        for slot, entities in slots.items():
            actual = {uid(entity): entity for entity in unpack(saved, slot)['Entities']}
            for source in entities:
                restored = actual[uid(source)]
                if any(restored[key].snbt() != value.snbt() for key, value in source.items()):
                    raise ValueError('Source field readback mismatch')
    print('Offline field readback:', len(birds), dict(counts))


if __name__ == '__main__':
    main()
