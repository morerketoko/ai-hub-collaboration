import argparse
import json
from collections import Counter
from functools import lru_cache
from pathlib import Path

import nbtlib
from mc_blueprint import Region, World


def observe(path, box):
    xmin, ymin, zmin, xmax, ymax, zmax = box
    world = World(str(path))
    plants = {}
    counts = Counter()
    cane = 'minecraft:sugar_cane'

    @lru_cache(None)
    def entities(rx, rz):
        region = path / 'entities' / f'r.{rx}.{rz}.mca'
        return Region(region) if region.exists() else None

    for cx in range(xmin // 16 - 1, xmax // 16 + 2):
        for cz in range(zmin // 16 - 1, zmax // 16 + 2):
            if xmin // 16 <= cx <= xmax // 16 and zmin // 16 <= cz <= zmax // 16:
                blocks, _ = world.block_map(cx, cz)
                for (xpos, ypos, zpos), (name, props) in blocks.items():
                    if name == cane and xmin <= xpos <= xmax and ymin <= ypos <= ymax and zmin <= zpos <= zmax:
                        plants[xpos, ypos, zpos] = int(props['age'])
            for entry in (world.chunk(cx, cz) or {}).get('block_entities', []):
                amount = sum(item['count'] for item in entry.get('Items', []) if item['id'] == cane)
                if amount:
                    counts[entry['id']] += amount
            region = entities(cx // 32, cz // 32)
            for entry in ((region.chunk(cx, cz) or {}) if region else {}).get('Entities', []):
                if entry.get('Item', {}).get('id') == cane:
                    counts['loose'] += entry['Item']['count']
                counts['mobile_storage'] += sum(item['count'] for item in entry.get('Items', []) if item['id'] == cane)
    data = nbtlib.load(path / 'level.dat')['Data']
    return dict(standing=len(plants), bases=sum((x, y-1, z) not in plants for x,y,z in plants),
                age_sum=sum(plants.values()), counts=dict(counts), ticks=int(data['Time']),
                random_tick_speed=int(data['GameRules']['randomTickSpeed']),
                station=bool('cane_station' in data.get('Player', {}).get('Tags', [])))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Offline census of cane plots and surrounding storage; no coordinates in output')
    parser.add_argument('world', type=Path)
    parser.add_argument('stats', type=Path)
    args = parser.parse_args()
    print(json.dumps(observe(args.world, json.loads(args.stats.read_text('utf-8'))['sugarcane']['bbox'])))
