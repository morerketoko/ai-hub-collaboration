import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['zoom'] = ('ZoomViewProbe', 'zoom_view_audit', 'ZOOM_TEST_WORLD', ['justzoom_*.jar'], ['ZOOM_VIEW_RESTORED'])
    trial.main()
