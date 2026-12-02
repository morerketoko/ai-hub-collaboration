import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['travelpack'] = ('TravelPackProbe', 'travel_pack_audit', 'PACK_TEST_WORLD', ['travelersbackpack-*.jar', 'curios-*.jar'], ['PACK_RESTART_VERIFIED'])
    trial.main()
