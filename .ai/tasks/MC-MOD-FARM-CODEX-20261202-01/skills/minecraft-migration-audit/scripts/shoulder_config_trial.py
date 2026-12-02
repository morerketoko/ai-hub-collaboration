import os
from pathlib import Path
import sys
import tomllib

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    config = client/'config/shouldersurfing-client.toml'
    backup = config.with_suffix('.toml.audit-original')
    original = config.read_bytes()
    def centered(data):
        return tomllib.loads(data.decode('utf-8-sig'))['audio']['center_player_sounds']
    baseline = centered(original)
    if backup.exists() or type(baseline) is not bool:
        raise ValueError('Preflight failed')
    config.rename(backup)
    try:
        config.write_bytes(original)
        for step in ('write','read'):
            os.environ['SHOULDER_CONFIG_STEP'] = step
            os.environ['SHOULDER_CONFIG_BASE'] = str(baseline).lower()
            trial.PROFILES['shouldercfg'] = ('ShoulderConfigProbe','shoulder_config_audit','SHOULDER_CONFIG_WORLD',['*houlder*urfing*.jar'],['SHOULDER_CONFIG_'+step.upper()])
            trial.main()
            if centered(config.read_bytes()) is not (not baseline):
                raise AssertionError('Saved setting differs')
    finally:
        backup.replace(config)
        if config.read_bytes() != original:
            raise AssertionError('Original configuration not restored')
    print('Independent TOML readback and byte-exact TEST configuration restoration passed')
