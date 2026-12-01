import argparse
import json
import re
import zipfile
from functools import lru_cache
from pathlib import Path

from mc_blueprint import Region, World


def generate(backup, inventory, output):
    if output.exists() or 'datapacks' in (part.lower() for part in output.resolve().parts):
        raise ValueError('Output must be new and outside active datapacks')
    blocks, contents, pairs = {}, {}, set()
    with zipfile.ZipFile(backup) as archive:
        levels = [name for name in archive.namelist() if name.split('/')[-1] == 'level.dat']
        if len(levels) != 1:
            raise ValueError('Expected one source world')

        class ArchivedWorld(World):
            @lru_cache(maxsize=6)
            def region(self, rx, rz):
                region = Region.__new__(Region)
                region.cache = {}
                region.data = archive.read(self.region_dir.replace('\\', '/') + f'/r.{rx}.{rz}.mca')
                return region

        readers = {dim: lru_cache(maxsize=8)(ArchivedWorld(levels[0][:-9], folder).block_map)
                   for dim, folder in [('minecraft:overworld', 'overworld'), ('minecraft:the_nether', 'nether')]}

        def source(dim, x, y, z):
            cells, entities = readers[dim](x // 16, z // 16)
            return cells[(x, y, z)], entities.get((x, y, z), {})

        for line in inventory.read_text(encoding='utf-8').splitlines():
            match = re.fullmatch(r'execute in (minecraft:overworld|minecraft:the_nether) run data merge block (-?\d+) (-?\d+) (-?\d+) (\{Items:.*\})', line)
            if not match:
                raise ValueError('Unexpected inventory line')
            dim = match[1]
            x, y, z = map(int, match.groups()[1:4]); key = dim, x, y, z
            if key in contents:
                raise ValueError('Duplicate inventory')
            (block, props), entity = source(*key)
            if not entity.get('Items'):
                raise ValueError('Source inventory absent')
            blocks[key] = block, props
            contents[key] = match[5]
            side = props.get('type')
            if side not in ('left', 'right'):
                continue
            forward_x, forward_z = {'north': (0,-1), 'east': (1,0), 'south': (0,1), 'west': (-1,0)}[props['facing']]
            sign = 1 if side == 'left' else -1
            neighbor = dim, x - sign * forward_z, y, z + sign * forward_x
            (other, properties), partner = source(*neighbor)
            if other != block or properties.get('type') != {'left':'right','right':'left'}[side] or properties.get('facing') != props['facing'] or not partner:
                raise ValueError('Source pair mismatch')
            blocks[neighbor] = other, properties
            pairs.add(tuple(sorted((key, neighbor))))
        for key in blocks.keys() - contents.keys():
            if source(*key)[1].get('Items'):
                raise ValueError('Unaccounted nonempty partner')
    if len(contents) != 94:
        raise ValueError('Incomplete inventory coverage')
    placement, restore = [], []
    for key, (block, props) in sorted(blocks.items()):
        dim, x, y, z = key; position = f'{x} {y} {z}'
        state = block + ('[' + ','.join(f'{k}={v}' for k,v in sorted(props.items())) + ']' if props else '')
        placement.append(f'execute in {dim} if block {position} minecraft:air run setblock {position} {state}')
        if key in contents:
            restore.append(f'execute in {dim} if block {position} {state} run data merge block {position} {contents[key]}')
    output.mkdir()
    for name, lines in [('place_if_air',placement),('restore_if_matched',restore)]:
        (output / (name + '.mcfunction')).write_text('\n'.join(lines)+'\n', encoding='utf-8')
    return {'occupied':len(contents),'blocks':len(blocks),'pairs':len(pairs),'empty_partners':len(blocks)-len(contents)}


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    for name in ('backup','inventory','output'):
        parser.add_argument(name,type=Path)
    print(json.dumps(generate(**vars(parser.parse_args()))))
