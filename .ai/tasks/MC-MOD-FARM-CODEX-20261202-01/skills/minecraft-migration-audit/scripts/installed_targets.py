import argparse
import csv
import io
import json
import re
import sys
import tomllib
import zipfile
from pathlib import Path


def collect(folder):
    ids = set()
    partial = []
    jars = sorted(folder.glob('*.jar'))
    if not jars:
        raise ValueError('No JARs in selected mod directory')

    def inspect(archive, depth=0):
        if depth > 5:
            raise ValueError('Unexpected jar nesting')
        names = set(archive.namelist())
        if 'fabric.mod.json' in names:
            fabric = json.loads(archive.read('fabric.mod.json'))
            ids.add(fabric['id'])
            for nested in fabric.get('jars', []):
                with zipfile.ZipFile(io.BytesIO(archive.read(nested['file']))) as inner:
                    inspect(inner, depth+1)
        for descriptor in ('META-INF/neoforge.mods.toml', 'META-INF/mods.toml'):
            if descriptor in names:
                text = archive.read(descriptor).decode('utf-8-sig')
                try:
                    metadata = tomllib.loads(text)
                    ids.update(row['modId'] for row in metadata.get('mods', []))
                except tomllib.TOMLDecodeError:
                    sections = re.findall(r'(?ms)^\s*\[\[mods\]\][^\n]*\n(.*?)(?=^\s*\[|\Z)', text)
                    parsed = [match[1] for section in sections if (match := re.search(r'(?m)^\s*modId\s*=\s*"([a-z0-9_]+)"', section))]
                    ids.update(parsed)
                    partial.append(len(parsed))
        if 'META-INF/jarjar/metadata.json' in names:
            for nested in json.loads(archive.read('META-INF/jarjar/metadata.json'))['jars']:
                with zipfile.ZipFile(io.BytesIO(archive.read(nested['path']))) as inner:
                    inspect(inner, depth+1)

    for jar in jars:
        with zipfile.ZipFile(jar) as archive:
            inspect(archive)
    return ids, len(jars), partial


def main():
    parser = argparse.ArgumentParser(description='Check installed Forge-family declared IDs, not runtime compatibility.')
    parser.add_argument('mods', type=Path)
    args = parser.parse_args()
    ids, count, partial = collect(args.mods)
    sys.stdin.reconfigure(encoding='utf-8-sig')
    rows = list(csv.DictReader(sys.stdin))
    if not rows or any('TargetModId' not in row for row in rows):
        raise ValueError('Expected source migration manifest on stdin')
    mapped = [(row['ModId'], set(row['TargetModId'].split(';'))) for row in rows if row['TargetModId']]
    missing = {source: sorted(targets-ids) for source, targets in mapped if targets-ids}
    print(json.dumps(dict(jars=count, rows=len(rows), mapped=len(mapped), present=len(mapped)-len(missing), fallback_descriptors=len(partial), fallback_unresolved=partial.count(0), missing=missing), ensure_ascii=False))


if __name__ == '__main__':
    main()
