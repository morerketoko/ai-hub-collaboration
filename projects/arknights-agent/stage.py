import argparse
import hashlib
import json
import sys
from pathlib import Path

from analyze import brief, draft_plan
from ingest import DATA, load_inputs, normalize, require, serialize


def read_fixture(lock):
    raw = (DATA / 'normal-1-7.json').read_bytes()
    normalized = raw.replace(b'\r\n',b'\n')
    require(hashlib.sha256(normalized).hexdigest() == (DATA/'fixture.sha256').read_text().strip(), 'fixture checksum mismatch')
    doc = json.loads(raw)
    expected = dict(repository=lock['repository'],commit=lock['commit'],selector=lock['selector'],
                    blobs={key:desc[2] for key,desc in lock['sources'].items()})
    require(doc['schema']==1 and doc['provenance']==expected,'fixture origin mismatch')
    return doc


def main():
    parser = argparse.ArgumentParser(description='Offline stage brief; rebuild mode checks a public pinned source slice.')
    group = parser.add_mutually_exclusive_group()
    group.add_argument('--raw',type=Path,help='directory containing stage.json, enemies.json and index.json')
    group.add_argument('--fetch',action='store_true',help='explicitly fetch the three pinned public blobs into memory')
    parser.add_argument('--plan-json',action='store_true',help='print a non-executable role/trigger proposal')
    args = parser.parse_args()
    lock = json.loads((DATA/'source-lock.json').read_bytes())
    bundle = read_fixture(lock)
    if args.raw is not None or args.fetch:
        rebuilt = normalize(lock,**load_inputs(lock,args.raw))
        require(serialize(rebuilt)==serialize(bundle),'regeneration differs from checked-in slice')
        print('REPRODUCED: three verified input blobs; normalized dataset matches.',file=sys.stderr)
    print(json.dumps(draft_plan(bundle),ensure_ascii=False,indent=2) if args.plan_json else brief(bundle))


if __name__=='__main__':
    main()
