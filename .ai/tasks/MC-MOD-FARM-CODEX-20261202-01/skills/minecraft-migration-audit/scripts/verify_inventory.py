import argparse
import gzip
import io
import json
import re
import zlib
from collections import Counter
from functools import lru_cache
from pathlib import Path

import nbtlib


def canonical(value):
    if isinstance(value, dict):
        return tuple(sorted((key, canonical(tag)) for key, tag in value.items()))
    if isinstance(value, nbtlib.List):
        return ('list', value.subtype.__name__, tuple(map(canonical, value)))
    return type(value).__name__, value.snbt(compact=True)


def verify(world, candidate):
    @lru_cache(maxsize=8)
    def region(path):
        return path.read_bytes()

    @lru_cache(maxsize=32)
    def entities(dim, cx, cz):
        folder = world if dim == 'minecraft:overworld' else world / 'DIM-1'
        raw = region(folder / 'region' / f'r.{cx // 32}.{cz // 32}.mca')
        index = 4 * (cx % 32 + 32 * (cz % 32))
        start = int.from_bytes(raw[index:index+3], 'big') * 4096
        if not start:
            raise ValueError('Expected source position has no target chunk')
        size = int.from_bytes(raw[start:start+4], 'big')
        decoded = {1:gzip.decompress, 2:zlib.decompress, 3:bytes}[raw[start+4]](raw[start+5:start+4+size])
        chunk = nbtlib.File.parse(io.BytesIO(decoded))
        return {tuple(int(entry[k]) for k in 'xyz'):entry for entry in chunk['block_entities']}

    stats, missing, seen = Counter(), Counter(), set()
    for line in candidate.read_text(encoding='utf-8').splitlines():
        match = re.fullmatch(r'execute in (minecraft:overworld|minecraft:the_nether) run data merge block (-?\d+) (-?\d+) (-?\d+) (.*)', line)
        if not match:
            raise ValueError('Unexpected candidate format')
        dim = match[1]
        xyz = tuple(map(int, match.groups()[1:4]))
        if (dim, xyz) in seen:
            raise ValueError('Duplicate inventory position')
        seen.add((dim, xyz))
        source = nbtlib.parse_nbt(match[5])['Items']
        target = entities(dim, xyz[0]//16, xyz[2]//16)[xyz].get('Items', [])
        indexed = {int(item['Slot']):item for item in target}
        source_slots = {int(item['Slot']) for item in source}
        if len(indexed) != len(target) or len(source_slots) != len(source):
            raise ValueError('Duplicate slot')
        extra = len(indexed.keys() - source_slots)
        stats['extra'] += extra
        correct = 0
        for item in source:
            actual = indexed.get(int(item['Slot']))
            if actual is None:
                missing[str(item['id'])] += 1
            elif canonical(item) == canonical(actual):
                correct += 1
                stats['exact'] += 1
            else:
                for key in ('minecraft:enchantments','minecraft:stored_enchantments'):
                    components = actual.get('components', {})
                    source_component = item.get('components', {}).get(key)
                    target_component = components.get(key)
                    if isinstance(source_component, dict) and 'levels' not in source_component and isinstance(target_component, dict) and set(target_component) == {'levels'}:
                        components[key] = target_component['levels']
                if canonical(item) == canonical(actual):
                    correct += 1
                    stats['adapted'] += 1
                else:
                    stats['different'] += 1
        stats['source_slots'] += len(source)
        stats['complete_inventories'] += correct == len(source) and not extra
    if len(seen) != 94 or stats['source_slots'] != 1714:
        raise ValueError('Unexpected audit coverage')
    return dict(inventories=len(seen), counts=dict(stats), missing=dict(missing))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Offline, typed slot audit of the stopped migration TEST world')
    parser.add_argument('world', type=Path)
    parser.add_argument('candidate', type=Path)
    print(json.dumps(verify(**vars(parser.parse_args()))))
