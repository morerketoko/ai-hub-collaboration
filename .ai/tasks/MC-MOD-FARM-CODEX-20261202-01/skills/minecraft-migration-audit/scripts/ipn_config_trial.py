from pathlib import Path
import sys
import json

import client_capability_trial as trial


def saved_option(value):
    if isinstance(value, dict):
        for key, child in value.items():
            if key.replace('_', '').lower() == 'showbuttonsbothsides':
                yield child
            yield from saved_option(child)


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    config = client/'config/inventoryprofilesnext/inventoryprofiles.json'
    if config.resolve() != config:
        raise ValueError('Expected isolated config file')
    original = config.read_bytes()
    trial.PROFILES['ipnconfig'] = ('IpnConfigProbe', 'ipn_config_audit', 'IPN_TEST_WORLD', ['libIPN-*.jar','InventoryProfilesNext-*.jar'], ['IPN_CONFIG_RELOADED'])
    try:
        trial.main()
        saved = config.read_bytes()
        if saved == original or list(saved_option(json.loads(saved))) not in ([True], [False]):
            raise ValueError('Missing persisted control')
    finally:
        config.write_bytes(original)
    if config.read_bytes() != original:
        raise ValueError('Original TEST settings not restored')
    print('Persisted field verified; original settings restored byte-for-byte')
