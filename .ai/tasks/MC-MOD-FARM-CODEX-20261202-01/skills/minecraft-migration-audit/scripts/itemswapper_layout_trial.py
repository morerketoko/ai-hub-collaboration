import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile


if __name__ == '__main__':
    bundle, intermediary, libraries, java, test = map(Path, sys.argv[1:])
    if test.resolve().name != 'codex-mod-farm-20261202-test' or bundle.name != 'itemswapper-fabric-0.10.1-mc1.21.11.jar':
        raise ValueError('Dedicated TEST and pinned source required')
    with TemporaryDirectory(dir=test, prefix='trial-itemswapper-') as temp:
        directory = Path(temp).resolve()
        paths = [bundle,intermediary]
        with ZipFile(bundle) as archive:
            for name in archive.namelist():
                if name.startswith('META-INF/jars/') and name.endswith('.jar'):
                    dest = directory/Path(name).name
                    dest.write_bytes(archive.read(name)); paths.append(dest)
        cp = os.pathsep.join(path.resolve().as_posix() for path in [*paths,*libraries.rglob('*.jar')])
        source = Path(__file__).resolve().parents[1]/'probe/ItemSwapperLayoutTrial.java'
        args = directory/'java.args'
        args.write_text(f'-cp "{cp}"\n"{source.as_posix()}"\n','utf-8')
        subprocess.run([java,'@'+str(args)],cwd=directory,check=True)
