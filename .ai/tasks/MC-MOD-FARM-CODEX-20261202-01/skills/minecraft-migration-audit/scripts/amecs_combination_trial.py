import io
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile


if __name__ == '__main__':
    bundle, intermediary, libs, java, test = map(Path, sys.argv[1:])
    if test.resolve().name != 'codex-mod-farm-20261202-test':
        raise ValueError('Dedicated TEST required')
    data = bundle.read_bytes()
    for prefix in ('amecs-api-legacy-1.8.2+', 'amecs-key-modifiers-1.0.2+'):
        with ZipFile(io.BytesIO(data)) as archive:
            member, = [name for name in archive.namelist() if name.startswith('META-INF/jars/'+prefix) and name.endswith('.jar')]
            data = archive.read(member)
    with TemporaryDirectory(dir=test, prefix='trial-amecs-') as temporary:
        temp = Path(temporary).resolve()
        mod = temp/'mod.jar'
        mod.write_bytes(data)
        source = Path(__file__).resolve().parents[1]/'probe/AmecsCombinationTrial.java'
        classpath = os.pathsep.join(path.resolve().as_posix() for path in [mod, intermediary, *libs.rglob('*.jar')])
        args = temp/'java.args'
        args.write_text(f'-cp "{classpath}"\n"{source.as_posix()}"\n', 'utf-8')
        subprocess.run([java, '@'+str(args)],cwd=temp,check=True)
