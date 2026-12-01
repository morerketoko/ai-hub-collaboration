import argparse
import gzip
import io
import re
import zipfile
import zlib
from collections import Counter
from functools import lru_cache
from pathlib import Path

import nbtlib


def binary(tag):
    stream = io.BytesIO()
    tag.write(stream)
    return stream.getvalue()


def generate(backup, commands, output):
    if output.exists() or 'datapacks' in (part.lower() for part in output.resolve().parts):
        raise ValueError('Use a new output outside active datapacks')
    result, snippets, seen = Counter(), [], set()
    with zipfile.ZipFile(backup) as archive:
        levels = [name for name in archive.namelist() if name.split('/')[-1] == 'level.dat']
        if len(levels) != 1:
            raise ValueError('Ambiguous backup world')
        prefix = levels[0][:-len('level.dat')]

        @lru_cache(maxsize=8)
        def region(path):
            return archive.read(prefix + path)

        @lru_cache(maxsize=32)
        def entities(dimension, chunk_x, chunk_z):
            folder = 'DIM-1/' if dimension == 'minecraft:the_nether' else ''
            raw = region(f'{folder}region/r.{chunk_x // 32}.{chunk_z // 32}.mca')
            index = ((chunk_x % 32) + (chunk_z % 32) * 32) * 4
            offset = int.from_bytes(raw[index:index + 3], 'big') * 4096
            if not offset:
                raise ValueError('Missing source chunk')
            length = int.from_bytes(raw[offset:offset + 4], 'big')
            payload = raw[offset + 5:offset + 4 + length]
            codec = raw[offset + 4]
            decoded = {1: gzip.decompress, 2: zlib.decompress, 3: bytes}[codec](payload)
            chunk = nbtlib.File.parse(io.BytesIO(decoded))
            return {tuple(int(entity[axis]) for axis in 'xyz'): entity for entity in chunk['block_entities']}

        for line in commands.read_text(encoding='utf-8-sig').splitlines():
            if not line.strip() or line.lstrip().startswith('#'):
                continue
            match = re.fullmatch(r'(?:execute in (minecraft:the_nether|minecraft:overworld) run )?data merge block (-?\d+) (-?\d+) (-?\d+) \{Items:.*\}', line)
            if not match:
                raise ValueError('Unexpected source command form')
            dimension = match[1] or 'minecraft:overworld'
            coords = tuple(map(int, match.groups()[1:]))
            if (dimension, coords) in seen:
                raise ValueError('Duplicate target')
            seen.add((dimension, coords))
            source = entities(dimension, coords[0] // 16, coords[2] // 16)[coords]['Items']
            payload = nbtlib.Compound({'Items': source})
            text = payload.snbt(compact=True)
            if len(text.splitlines()) != 1 or binary(nbtlib.parse_nbt(text)) != binary(payload):
                raise ValueError('Typed NBT round trip failed')
            snippets.append(f'execute in {dimension} run data merge block {coords[0]} {coords[1]} {coords[2]} {text}')
            result['containers'] += 1
            result['slots'] += len(source)
            result['component_slots'] += sum(bool(item.get('components')) for item in source)
    if result['containers'] != 94:
        raise ValueError('Incomplete inventory coverage')
    with output.open('x', encoding='utf-8', newline='\n') as handle:
        handle.write('\n'.join(snippets) + '\n')
    return dict(result)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Create a private, inactive typed inventory candidate (not a version converter).')
    for argument in ('backup', 'commands', 'output'):
        parser.add_argument(argument, type=Path)
    print(generate(**vars(parser.parse_args())))
