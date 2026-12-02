import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['handbook'] = ('StableHandbookProbe', 'stable_handbook_audit', 'HANDBOOK_TEST_WORLD', ['modonomicon-*.jar'], ['HANDBOOK_ENTRY_ROUND_TRIP'])
    trial.main()
