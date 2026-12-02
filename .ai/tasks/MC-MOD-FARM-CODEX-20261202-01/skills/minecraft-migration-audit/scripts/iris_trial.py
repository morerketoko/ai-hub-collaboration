from pathlib import Path
import sys
from zipfile import ZipFile

import client_capability_trial as trial


if __name__ == '__main__':
    client = Path(sys.argv[2]).resolve()
    if (client.parent.name, client.name) != ('codex-mod-farm-20261202-test', 'client-integrated-v1'):
        raise ValueError('Dedicated TEST client required')
    config = client/'config/iris.properties'
    pack = client/'shaderpacks/trial-iris-marker.zip'
    if config.resolve() != config or pack.parent.resolve() != pack.parent or pack.with_suffix('.zip.txt').exists():
        raise ValueError('Unexpected path or existing marker settings')
    original = config.read_bytes()
    trial.PROFILES['iris'] = ('IrisMarkerProbe', 'iris_marker_audit', 'IRIS_TEST_WORLD', ['iris-*.jar'], ['IRIS_PIXELS_OFF_ON_OFF'])
    with pack.open('xb') as handle:
        try:
            with ZipFile(handle, 'w') as archive:
                archive.writestr('shaders/final.vsh', '#version 120\nvoid main() { gl_Position = ftransform(); }\n')
                archive.writestr('shaders/final.fsh', '#version 120\nvoid main() { gl_FragColor = vec4(1.,0.,1.,1.); }\n')
            handle.close()
            trial.main()
        finally:
            handle.close()
            config.write_bytes(original)
            pack.unlink()
            pack.with_suffix('.zip.txt').unlink(missing_ok=True)
    if config.read_bytes() != original:
        raise ValueError('TEST settings not restored')
    print('Original Iris settings restored byte-for-byte; synthetic pack removed')
