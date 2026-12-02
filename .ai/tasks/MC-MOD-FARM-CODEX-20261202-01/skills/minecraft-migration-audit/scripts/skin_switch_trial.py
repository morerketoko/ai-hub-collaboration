import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['skinswitch'] = ('SkinSwitchProbe', 'skin_switch_audit', 'SKIN_SWITCH_WORLD', ['Quick Skin*.jar'], ['SYNTHETIC_SKIN_ROUND_TRIP'])
    trial.main()
