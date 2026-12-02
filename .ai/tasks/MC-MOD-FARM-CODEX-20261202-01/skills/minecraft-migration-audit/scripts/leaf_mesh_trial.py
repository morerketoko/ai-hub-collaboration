import client_capability_trial as trial


if __name__ == '__main__':
    trial.PROFILES['leafmesh'] = ('LeafMeshProbe', 'leaf_mesh_audit', 'LEAF_TEST_WORLD', ['moreculling-*.jar', 'cloth-config-*.jar'], ['LEAF_MESH_6_4_6'])
    trial.main()
