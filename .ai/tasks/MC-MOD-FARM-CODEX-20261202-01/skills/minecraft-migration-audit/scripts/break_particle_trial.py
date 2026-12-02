from pathlib import Path
import sys

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    config = client/'config/sodium-extra-options.json'
    original = config.read_bytes()
    trial.PROFILES['breakfx'] = ('BreakParticleProbe', 'break_particle_audit', 'BREAKFX_WORLD', ['sodium-extra-*.jar'], ['BREAK_PARTICLES_64_0_64'])
    trial.main()
    if config.read_bytes() != original:
        raise ValueError('Unexpected change to TEST options')
