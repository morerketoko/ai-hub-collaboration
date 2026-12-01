import csv
import json
import sys
from collections import Counter


def summarize(stream):
    reader = csv.DictReader(stream)
    required = {'No', 'SourceJar', 'ModId', 'MigrationStatus', 'TestLevel'}
    if not required.issubset(reader.fieldnames or []):
        raise ValueError('Missing manifest fields')
    numbers = set()
    jars = set()
    statuses = Counter()
    levels = Counter()
    for row in reader:
        if not all((row.get(key) or '').strip() for key in required):
            raise ValueError(f'Empty field at line {reader.line_num}')
        if row['No'] in numbers:
            raise ValueError(f'Duplicate number at line {reader.line_num}')
        numbers.add(row['No'])
        jars.add(row['SourceJar'])
        statuses[row['MigrationStatus']] += 1
        levels[row['TestLevel']] += 1
    if not numbers:
        raise ValueError('Empty manifest')
    return dict(rows=len(numbers), unique_jars=len(jars), status=statuses, evidence=levels)


if __name__ == '__main__':
    if len(sys.argv) == 2:
        with open(sys.argv[1], encoding='utf-8-sig', newline='') as source:
            result = summarize(source)
    elif len(sys.argv) == 1:
        sys.stdin.reconfigure(encoding='utf-8-sig')
        result = summarize(sys.stdin)
    else:
        sys.exit('Usage: manifest.py [CSV]')
    print(json.dumps(result, ensure_ascii=False))
