import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    trial.PROFILES['sodiumframe'] = ('SodiumFrameProbe', 'sodium_frame_audit', 'SODIUM_FRAME_WORLD', [], ['SODIUM_FRAME_SAMPLE'])
    with TemporaryDirectory(dir=client.parent, prefix='trial-frame-') as temp:
        result = Path(temp)/'sample'
        os.environ['SODIUM_FRAME_RESULT'] = str(result)
        scene = None
        for run in range(2):
            trial.main()
            values = result.read_text('ascii').split()
            if len(values) != 5 or not all(value.isdecimal() for value in values[:4]):
                raise ValueError('Invalid sample')
            if scene is not None and scene != values[4]:
                raise ValueError('Scene or settings changed')
            scene = values[4]
            print('Visible min/max; frame interval median/p95 (us):', *values[:4], flush=True)
            result.unlink()
