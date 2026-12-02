import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    trial.PROFILES['imefocus'] = ('ImeFocusProbe', 'ime_focus_audit', 'IME_TEST_WORLD', [], ['IME_CONTEXT_ROUND_TRIP'])
    with TemporaryDirectory(dir=client.parent, prefix='trial-ime-result-') as temp:
        result = Path(temp)/'mode'
        os.environ['IME_TEST_RESULT'] = str(result)
        trial.main()
        value = result.read_text('ascii')
        if value not in ('Chinese layout', 'Other layout'): raise ValueError('Invalid status')
        print(value)
