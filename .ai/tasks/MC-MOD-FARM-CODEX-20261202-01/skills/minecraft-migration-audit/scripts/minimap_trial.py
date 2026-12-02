import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['minimap'] = ('MinimapPositionProbe', 'minimap_position_audit', 'MINIMAP_TEST_WORLD', ['xaerominimap-*.jar'], ['MINIMAP_POSITION_ROUND_TRIP'])
    trial.EXTRA_OBSERVERS['minimap'] = 'MinimapLineObserver'
    trial.main()
