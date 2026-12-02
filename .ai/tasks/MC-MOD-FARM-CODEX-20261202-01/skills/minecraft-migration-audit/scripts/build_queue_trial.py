import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


if __name__ == '__main__':
    bundle, intermediary, libraries, java, test = map(Path, sys.argv[1:])
    if bundle.name != 'minecraft-ai-build-assistant-1.0.1.jar' or test.resolve().name != 'codex-mod-farm-20261202-test':
        raise ValueError('Pinned source and dedicated TEST required')
    with TemporaryDirectory(dir=test,prefix='trial-build-queue-') as temp:
        directory = Path(temp).resolve()
        deps = [bundle,intermediary,*libraries.rglob('*.jar')]
        cp = os.pathsep.join(path.resolve().as_posix() for path in deps)
        source = Path(__file__).resolve().parents[1]/'probe/BuildQueueTrial.java'
        args = directory/'java.args'
        args.write_text(f'-cp "{cp}"\n"{source.as_posix()}"\n','utf-8')
        env = {key:os.environ[key] for key in ('SystemRoot','WINDIR') if key in os.environ}
        env.update(TMP=temp,TEMP=temp)
        subprocess.run([java,'-Duser.home='+temp,'@'+str(args)],cwd=directory,env=env,check=True,timeout=45)
