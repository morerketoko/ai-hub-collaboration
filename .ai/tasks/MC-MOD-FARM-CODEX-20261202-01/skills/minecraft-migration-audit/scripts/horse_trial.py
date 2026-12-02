import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['horse'] = ('HorseInteractionProbe', 'horse_interaction_audit', 'HORSE_TEST_WORLD', ['icys-better-horses-*.jar'], ['HORSE_TAMING_CONTROLS_VERIFIED'])
    trial.main()
