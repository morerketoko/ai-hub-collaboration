import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import client_capability_trial as trial
from mc_blueprint import Region, World


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    source = client.parent/'server-source-iron/rollback-test-combined-v2/restored-world/region'
    region = next(value for value in range(80,120) if not (source/f'r.{value}.{value}.mca').exists())
    os.environ['CHUNK_BATCH_REGION'] = str(region)
    trial.PROFILES['chunkbatch'] = ('ChunkBatchProbe','chunk_batch_audit','CHUNK_BATCH_WORLD',[],['CHUNK_BATCH_FULL'])
    reference = []
    for run in range(2):
        with TemporaryDirectory(dir=client.parent,prefix='trial-chunk-result-') as temp:
            output = Path(temp)
            os.environ['CHUNK_BATCH_OUT'] = str(output)
            trial.main()
            reader = World('.', 'overworld')
            snapshot = Region(str(output/'sample.mca'))
            reader.region = lambda rx, rz: snapshot if (rx,rz) == (region,region) else None
            equal = 0
            for index in range(4):
                coords = (region*32+16+index%2,region*32+16+index//2)
                chunk = reader.chunk(*coords)
                if not chunk or chunk.get('Status') != 'minecraft:full' or (int(chunk['xPos']),int(chunk['zPos'])) != coords:
                    raise ValueError('Invalid persisted chunk')
                blocks = reader.block_map(*coords)[0]
                if not blocks:
                    raise ValueError('Empty decoded terrain')
                if run == 0: reference.append(blocks)
                elif blocks == reference[index]: equal += 1
            print('Batch latency (ms):',int((output/'ms').read_text('ascii')),flush=True)
            if run: print('Equal decoded block maps:',equal,'/ 4',flush=True)
