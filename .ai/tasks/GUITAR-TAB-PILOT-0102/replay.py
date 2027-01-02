"""Usage: python -B replay.py in a fresh directory containing the audited scripts and lock.
Requires Python 3.12, uv, GitHub CLI with read access. Never install globally.
"""
from pathlib import Path
import os,subprocess,sys,hashlib
root=Path(__file__).resolve().parent
os.chdir(root)
if sys.version_info[:2]!=(3,12):raise SystemExit('Use Python 3.12')
if any(Path(f).exists() for f in ('sealed','input','mix','pred','raw','deliver','.venv','sources')):
 raise SystemExit('Use a clean copy to protect earlier results')
os.environ.update(UV_CACHE_DIR=str(root/'.uv-cache'),NUMBA_CACHE_DIR=str(root/'.jit'),
                  TEMP=str(root),TMP=str(root),PYTHONUTF8='1')
def call(*args):
 subprocess.run(args,check=True)
call(sys.executable,'-m','venv','--without-pip','.venv')
py='.venv/Scripts/python.exe' if os.name=='nt' else '.venv/bin/python'
call('uv','pip','sync','--python',py,'--only-binary',':all:','--no-config','--index-url','https://pypi.org/simple','--require-hashes','requirements.lock')
for f in ['fetch','signals','predict','score','export_tab','verify']:
 call(py,'-B',f+'.py')
