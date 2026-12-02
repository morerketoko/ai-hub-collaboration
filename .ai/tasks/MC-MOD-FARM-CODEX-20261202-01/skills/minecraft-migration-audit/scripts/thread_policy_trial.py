import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    source = Path(sys.argv.pop()).resolve()
    if source.name != 'threadtweak-fabric-0.1.8+mc1.21.11.jar':
        raise ValueError('Unexpected source bundle')
    probe = Path(__file__).resolve().parents[1]/'probe/ThreadPolicyDefaults.java'
    trial.PROFILES['threadpolicy'] = ('ThreadPolicyProbe','thread_policy_audit','THREAD_POLICY_WORLD',[],['THREAD_POLICY_SAMPLED'])
    with TemporaryDirectory(dir=client.parent, prefix='trial-policy-') as temp:
        defaults = subprocess.check_output([Path(sys.argv[4]).with_name('java.exe'),'-cp',source,probe],cwd=temp,text=True).split()
        if defaults != ['5','5','1','1','1']:
            raise ValueError('Unexpected source defaults')
        result = Path(temp)/'priorities'
        os.environ['THREAD_POLICY_RESULT'] = str(result)
        trial.main()
        values = list(map(int,result.read_text('ascii').split()))
        if len(values) != 4 or not all(1 <= value <= 10 for value in values):
            raise ValueError('Invalid sample')
        print('Source game/server/background/IO/bootstrap defaults:',*defaults)
        print('TEST game/server/background/IO:',*values)
