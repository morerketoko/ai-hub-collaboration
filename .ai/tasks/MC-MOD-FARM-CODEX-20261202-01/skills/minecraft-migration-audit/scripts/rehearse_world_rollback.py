"""Offline TEST only: prove a locally created archive recovers a deliberately lost inventory slot."""
import argparse
import hashlib
from pathlib import Path
import re
import shutil
import tempfile
import zipfile

from merge_farm_repairs import Chunks
from verify_inventory import verify


def index(world):
    result = {}
    for path in world.rglob('*'):
        if path.is_symlink() or path.is_junction():
            raise ValueError('Unexpected link in world')
        if path.is_dir():
            digest = None
        elif path.is_file():
            with path.open('rb') as stream:
                digest = hashlib.file_digest(stream, 'sha256').hexdigest()
        else:
            raise ValueError('Unexpected world entry')
        result[path.relative_to(world).as_posix()] = digest
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('baseline', type=Path)
    parser.add_argument('inventory', type=Path)
    parser.add_argument('new_trial', type=Path)
    args = parser.parse_args()
    base, trial = args.baseline.resolve(), args.new_trial.resolve()
    if not (base.name.startswith('world-clean-') or base.name in ('world-design-pig-test-v2','world-design-combined-test-v1','world-design-combined-test-v2')) or trial.parent != base.parent or not trial.name.startswith('rollback-test-') or trial.exists():
        raise ValueError('Stopped clean TEST baseline and unused sibling rollback-test directory required')
    expected = index(base)
    good = verify(base, args.inventory)
    if 'level.dat' not in expected or good['counts']['complete_inventories']!=94 or good['missing'] or good['counts']['extra']:
        raise ValueError('Baseline is not fully reconciled')
    trial.mkdir()
    archive = trial/'world.zip'
    with zipfile.ZipFile(archive,'x',zipfile.ZIP_DEFLATED,compresslevel=1) as output:
        for name in sorted(expected):
            output.write(base/name,name)
    with zipfile.ZipFile(archive) as source, tempfile.TemporaryDirectory(dir=trial,prefix='fault-stage-') as stage:
        if source.testzip() is not None or len(source.infolist())!=len(expected) or {item.filename.rstrip('/') for item in source.infolist()} != set(expected):
            raise ValueError('Incomplete local archive')
        def restore(name):
            dest = trial/name
            dest.mkdir()
            for entry in source.infolist():
                target = (dest/entry.filename).resolve()
                if not target.is_relative_to(dest):
                    raise ValueError('Archive entry outside fresh destination')
                if entry.is_dir():
                    target.mkdir(parents=True,exist_ok=True)
                else:
                    target.parent.mkdir(parents=True,exist_ok=True)
                    with source.open(entry) as reader, target.open('xb') as writer:
                        shutil.copyfileobj(reader,writer)
            if index(dest)!=expected:
                raise ValueError('Restored tree does not match baseline')
            return dest
        damaged = restore(str(Path(stage).relative_to(trial)/'fault-copy'))
        edit = Chunks(damaged)
        for line in args.inventory.read_text('utf-8').splitlines():
            match = re.fullmatch(r'execute in (minecraft:overworld|minecraft:the_nether) run data merge block (-?\d+) (-?\d+) (-?\d+) .*',line)
            if not match:
                raise ValueError('Unexpected inventory fixture')
            pos = tuple(map(int,match.groups()[1:]))
            root = edit.root('region' if match[1]=='minecraft:overworld' else 'DIM-1/region',pos)
            entity, = [row for row in root['block_entities'] if tuple(int(row[key]) for key in 'xyz')==pos]
            if entity.get('Items'):
                lost = entity['Items'].pop(0)
                break
        else:
            raise ValueError('No nonempty test inventory')
        edit.save()
        bad = verify(damaged,args.inventory)
        if bad['counts']['complete_inventories']!=93 or bad['missing']!={str(lost['id']):1} or bad['counts']['extra'] or bad['counts'].get('different',0):
            raise ValueError('Fault did not produce the expected one-slot deficit')
        restored=restore('restored-world')
    if index(base)!=expected or verify(restored,args.inventory)!=good:
        raise ValueError('Baseline changed or recovered inventory differs')
    print('Files matched:',sum(value is not None for value in expected.values()),'directories:',sum(value is None for value in expected.values()),'inventories: 94 -> 93 -> 94; recovered slots:',good['counts']['source_slots'])


if __name__=='__main__':
    main()
