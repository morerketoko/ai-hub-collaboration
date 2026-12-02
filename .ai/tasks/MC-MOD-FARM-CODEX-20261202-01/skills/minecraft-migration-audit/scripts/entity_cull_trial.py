import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['entitycull'] = ('EntityOcclusionProbe', 'entity_occlusion_audit', 'CULL_TEST_WORLD', ['entityculling-*.jar'], ['COW_VISIBLE_HIDDEN_VISIBLE'])
    trial.main()
