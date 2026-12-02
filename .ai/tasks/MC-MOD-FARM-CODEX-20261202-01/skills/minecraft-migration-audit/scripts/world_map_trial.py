from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1') or (client/'mods').resolve() != client/'mods':
        raise ValueError('Dedicated TEST mods required')
    archive, = (client/'mods').glob('xaeroworldmap-*.jar')
    with TemporaryDirectory(dir=client/'mods', prefix='trial-compile-') as temp:
        library = Path(temp)/'compiler-library.bin'
        with ZipFile(archive) as packed:
            entry, = [name for name in packed.namelist() if name.startswith('META-INF/jarjar/xaerolib-') and name.endswith('.jar')]
            library.write_bytes(packed.read(entry))
        trial.PROFILES['worldmap'] = ('WorldMapExploreProbe', 'world_map_explore_audit', 'MAP_TEST_WORLD', [archive.name, library.relative_to(client/'mods').as_posix()], ['WORLD_MAP_NEW_TERRAIN'])
        trial.main()
