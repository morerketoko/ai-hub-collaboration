import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['mirror'] = ('MirrorBuildProbe', 'mirror_build_audit', 'MIRROR_TEST_WORLD', ['effortlessbuilding-*.jar'], ['MIRROR_OFF_ON_VERIFIED'])
    trial.main()
