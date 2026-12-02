import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['claim'] = ('ClaimAccessProbe', 'claim_access_audit', 'CLAIM_TEST_WORLD', ['open-parties-and-claims-*.jar'], ['CLAIM_ACCESS_CROSSOVER'])
    trial.main()
