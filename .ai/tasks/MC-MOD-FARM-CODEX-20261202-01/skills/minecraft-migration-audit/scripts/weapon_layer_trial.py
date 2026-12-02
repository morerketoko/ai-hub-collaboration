import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['weaponlayer'] = ('WeaponLayerProbe', 'weapon_layer_audit', 'WEAPON_TEST_WORLD', ['weaponmaster_ydm-*.jar'], ['WEAPON_LAYER_ROUND_TRIP'])
    trial.EXTRA_OBSERVERS['weaponlayer'] = 'WeaponItemObserver'
    trial.main()
