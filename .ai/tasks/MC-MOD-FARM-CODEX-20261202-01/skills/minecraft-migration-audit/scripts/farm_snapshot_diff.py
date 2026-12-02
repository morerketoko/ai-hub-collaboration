"""Read-only source ZIP vs stopped TEST audit. Outputs counts, not locations."""
import argparse
import json
import re
from collections import Counter
from functools import lru_cache
from itertools import product
from pathlib import Path
from zipfile import ZipFile

from mc_blueprint import Region, World


def compare(archive, prefix, farm, bounds, blueprint, restored):
    dimension = 'nether' if farm == 'piglin' else 'overworld'
    folder = 'DIM-1/region' if dimension == 'nether' else 'region'
    source = World('.', dimension)
    target = World(str(restored), dimension)

    @lru_cache(None)
    def region(rx, rz):
        reader = Region.__new__(Region)
        reader.data = archive.read(f'{prefix}{folder}/r.{rx}.{rz}.mca')
        reader.cache = {}
        return reader

    source.region = region
    @lru_cache(None)
    def maps(cx, cz):
        for reader in (source, target):
            if not reader.chunk(cx, cz):
                raise ValueError(f'{farm}: unreadable chunk')
        return source.block_map(cx, cz)[0], target.block_map(cx, cz)[0]

    positions = set()
    for line in blueprint.read_text('utf-8-sig').splitlines():
        if line.startswith('setblock '):
            match = re.match(r'setblock (-?\d+) (-?\d+) (-?\d+) ', line)
            if not match:
                raise ValueError('Unsupported blueprint position')
            positions.add(tuple(map(int, match.groups())))
    air = ('minecraft:air', {})
    air_ids = {air[0], 'minecraft:cave_air', 'minecraft:void_air'}
    counts = {'bbox': Counter(), 'plan': Counter(), 'plan_differences': Counter()}
    for pos in product(*(range(low, high + 1) for low, high in zip(bounds[:3], bounds[3:], strict=True))):
        before, after = (blocks.get(pos, air) for blocks in maps(pos[0]//16, pos[2]//16))
        if before == after:
            label = 'equal_air' if before[0] in air_ids else 'equal_solid'
        elif before[0] == after[0]:
            label = 'properties'
        elif before[0] in air_ids:
            label = 'air_variant' if after[0] in air_ids else 'added'
        else:
            label = 'missing' if after[0] in air_ids else 'replaced'
        counts['bbox'][label] += 1
        if pos in positions:
            counts['plan'][label] += 1
            if before != after:
                fields = sorted(key for key in before[1].keys() | after[1].keys()
                                if before[1].get(key) != after[1].get(key))
                counts['plan_differences'][f'{before[0]} -> {after[0]} ({",".join(fields)})'] += 1
    if not positions or counts['plan'].total() != len(positions):
        raise ValueError(f'{farm}: invalid blueprint coverage')
    return counts


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ('archive', 'blueprints', 'restored'):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    stats = json.loads((args.blueprints/'stats.json').read_text('utf-8-sig'))
    with ZipFile(args.archive) as archive:
        prefix, = [name[:-9] for name in archive.namelist() if name.split('/')[-1] == 'level.dat']
        for farm in ('bonefarm', 'chickens', 'sugarcane', 'piglin'):
            print(farm, json.dumps(compare(archive, prefix, farm, stats[farm]['bbox'],
                  args.blueprints/farm/'build.mcfunction', args.restored), sort_keys=True))
