import hashlib
import json
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import client_capability_trial as trial


def run_abba(pattern, profile, definition, metric_label):
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    mods = client/'mods'
    jar, = mods.glob(pattern)
    parked = jar.with_suffix('.jar.trial-disabled')
    if mods.resolve() != mods or jar.resolve() != jar or parked.exists() or parked.is_symlink():
        raise ValueError('Unexpected mod path')
    digest = hashlib.sha256(jar.read_bytes()).digest()
    trial.PROFILES[profile] = definition
    with TemporaryDirectory(dir=client.parent, prefix='trial-frame-metrics-') as temp:
        rows = []
        try:
            for order, enabled in enumerate((True, False, False, True)):
                if enabled and parked.exists(): parked.rename(jar)
                if not enabled and jar.exists(): jar.rename(parked)
                output = Path(temp)/f'{order}.json'
                os.environ.update(IMMEDIATE_ENABLED=str(enabled).lower(), IMMEDIATE_METRICS=str(output))
                trial.main()
                row = json.loads(output.read_text('ascii'))
                if rows and row[:3] != rows[0][:3]: raise ValueError('Output or frame size differs')
                rows.append(row)
                print('enabled', enabled, metric_label, row[3:], flush=True)
        finally:
            if parked.exists() and not jar.exists(): parked.rename(jar)
        if hashlib.sha256(jar.read_bytes()).digest() != digest or parked.exists(): raise ValueError('TEST mod not restored')


if __name__ == '__main__':
    run_abba('ImmediatelyFast-*.jar', 'immediate', ('ImmediateFrameProbe', 'immediate_frame_audit', 'IMMEDIATE_WORLD', [], ['GUI_FRAME_SERIES_VERIFIED']), 'frame median/p95 ms; draw median ms')
