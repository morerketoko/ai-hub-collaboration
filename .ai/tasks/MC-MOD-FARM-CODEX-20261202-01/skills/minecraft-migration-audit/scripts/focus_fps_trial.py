import json
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    trial.PROFILES['focusfps'] = ('FocusRateProbe', 'focus_rate_audit', 'FOCUS_TEST_WORLD', ['dynamic-fps-*.jar'], ['FOCUS_RATES_VERIFIED'])
    with TemporaryDirectory(dir=client.parent, prefix='trial-focus-metrics-') as temp:
        metrics = Path(temp)/'rates.json'
        os.environ['FOCUS_TEST_METRICS'] = str(metrics)
        trial.main()
        print('Rendered title frames/second:', json.loads(metrics.read_text('ascii')))
