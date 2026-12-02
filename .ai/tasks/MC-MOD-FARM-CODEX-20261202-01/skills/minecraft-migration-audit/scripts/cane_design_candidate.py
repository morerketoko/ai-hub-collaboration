import argparse
import shutil
import tempfile
from pathlib import Path

import nbtlib as nbt
from mc_blueprint import World
from merge_farm_repairs import Chunks, replace_air


def build(baseline, destination, inlet):
    baseline, destination = baseline.resolve(), destination.resolve()
    if baseline.name != 'world-design-combined-test-v1' or destination != baseline.with_name('world-design-combined-test-v2') or destination.exists():
        raise ValueError('Stopped v1 and fresh sibling v2 required')
    xpos, ypos, zpos = inlet
    lower = (xpos, ypos - 1, zpos)
    barrel = (xpos + 1, ypos - 1, zpos)
    chest = (xpos, ypos, zpos - 1)
    if len({(pos[0] // 16, pos[2] // 16) for pos in (inlet, lower, barrel, chest)}) != 1:
        raise ValueError('Expected single-chunk outlet')
    chunk = (xpos // 16, zpos // 16)
    blocks, entities = World(str(baseline)).block_map(*chunk)
    if blocks[inlet] != ('minecraft:hopper', {'enabled': 'true', 'facing': 'north'}) or blocks[chest][0] != 'ironchest:diamond_chest' or len(entities[chest]['Items']) != 108:
        raise ValueError('Unexpected feeding hopper or protected chest')
    with tempfile.TemporaryDirectory(dir=baseline.parent, prefix='cane-build-') as stage:
        world = Path(stage) / 'world'
        shutil.copytree(baseline, world)
        edit = Chunks(world)
        additions = [(lower, 'minecraft:hopper', {'enabled': 'true', 'facing': 'east'}), (barrel, 'minecraft:barrel', {'facing': 'north', 'open': 'false'})]
        for pos, name, properties in additions:
            if pos in entities or blocks.get(pos, ('minecraft:air', {}))[0] != 'minecraft:air':
                raise ValueError('Outlet footprint not empty')
            root = edit.root('region', pos)
            replace_air(root, pos, name, properties)
            record = nbt.Compound({key: nbt.Int(value) for key, value in zip('xyz', pos)})
            record.update({'id': nbt.String(name), 'Items': nbt.List[nbt.Compound]()})
            if pos == lower:
                record['TransferCooldown'] = nbt.Int(0)
            root['block_entities'].append(record)
        edit.save()
        result, stored = World(str(world)).block_map(*chunk)
        for pos, name, properties in additions:
            if result.pop(pos) != (name, properties) or stored[pos]['id'] != name or stored.pop(pos)['Items']:
                raise ValueError('New outlet did not read back empty and correctly oriented')
            blocks.pop(pos, None)
        if result != blocks or stored != entities:
            raise ValueError('Original chunk contents changed')
        world.rename(destination)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('baseline', type=Path)
    parser.add_argument('destination', type=Path)
    parser.add_argument('--inlet', type=int, nargs=3, required=True)
    args = parser.parse_args()
    build(args.baseline, args.destination, tuple(args.inlet))
    print('Two empty additions; original chunk blocks and block entities unchanged')
