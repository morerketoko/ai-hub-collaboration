import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['menu'] = ('ModMenuProbe', 'mod_menu_audit', 'MENU_TEST_WORLD', [], ['MOD_MENU_CONFIGURATION_OPENED'])
    trial.main()
