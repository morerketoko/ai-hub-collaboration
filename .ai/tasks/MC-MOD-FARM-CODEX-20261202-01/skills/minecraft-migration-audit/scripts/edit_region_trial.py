import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['editregion'] = ('EditRegionProbe', 'edit_region_audit', 'EDIT_TEST_WORLD', ['worldedit-mod-*.jar'], ['EDIT_REGION_UNDO_REDO'])
    trial.main()
