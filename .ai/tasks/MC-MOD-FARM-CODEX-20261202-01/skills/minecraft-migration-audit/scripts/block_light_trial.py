import os
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    trial.PROFILES['blocklight'] = ('BlockLightProbe','block_light_audit','BLOCK_LIGHT_WORLD',[],['BLOCK_LIGHT_CYCLES'])
    with TemporaryDirectory(dir=client.parent,prefix='trial-light-result-') as directory:
        result = Path(directory)/'samples'
        os.environ['BLOCK_LIGHT_RESULT'] = str(result)
        trial.main()
        samples = [tuple(map(int,line.split())) for line in result.read_text('ascii').splitlines()]
        if len(samples) != 10 or any(len(row) != 2 or min(row) < 1 for row in samples):
            raise ValueError('Incomplete timing data')
        print('Alternating on/off observations (server ticks, microseconds):', samples)
