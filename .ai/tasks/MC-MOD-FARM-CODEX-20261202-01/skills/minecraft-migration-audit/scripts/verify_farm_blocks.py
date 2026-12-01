import argparse
import json
import re
from collections import Counter
from functools import lru_cache
from pathlib import Path

from mc_blueprint import World


def compare(world, functions):
    counts = {'bonefarm': 105, 'chickens': 194, 'sugarcane': 7775, 'piglin': 420}
    result = {}
    for farm, expected in counts.items():
        reader = World(str(world), 'nether' if farm == 'piglin' else 'overworld')
        read = lru_cache(maxsize=8)(reader.block_map)
        seen = {}
        totals = Counter()
        mismatches = Counter()
        for line in (functions / (farm + '.mcfunction')).read_text(encoding='utf-8-sig').splitlines():
            if not line.startswith('setblock '):
                continue
            match = re.fullmatch(r'setblock (-?\d+) (-?\d+) (-?\d+) ([\w:]+)(?:\[([^\]]+)\])?', line)
            if not match:
                raise ValueError('Unrecognized placement instruction')
            xyz = tuple(int(match[i]) for i in (1, 2, 3))
            if xyz in seen and seen[xyz] != line:
                raise ValueError('Conflicting instructions within one blueprint')
            seen[xyz] = line
            totals['instructions'] += 1
            expected_id = match[4]
            expected_state = dict(pair.split('=', 1) for pair in (match[5] or '').split(',') if pair)
            blocks, _ = read(xyz[0] // 16, xyz[2] // 16)
            actual_id, state = blocks.get(xyz, ('minecraft:air', {}))
            totals['id'] += actual_id == expected_id
            exact = actual_id == expected_id and all(state.get(key) == value for key, value in expected_state.items())
            totals['state'] += exact
            if not exact:
                mismatches[expected_id] += 1
        if totals['instructions'] != expected:
            raise ValueError(f'Incomplete blueprint coverage for {farm}')
        result[farm] = dict(expected=expected, unique_positions=len(seen), **totals, mismatches=dict(mismatches))
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Check the four farm placement lists against a stopped TEST world; no yield claim.')
    parser.add_argument('world', type=Path)
    parser.add_argument('functions', type=Path)
    print(json.dumps(compare(**vars(parser.parse_args()))))
