"""Use an empty local copy of the refined task scripts. Argument is the accepted local pilot folder."""
from pathlib import Path
import os,sys,subprocess,hashlib,json
def main():
 old=Path(sys.argv[1]).resolve()
 root=Path(__file__).resolve().parent
 if old==root or old in root.parents:raise SystemExit('Use a separate directory')
 os.chdir(root)
 if any(Path(k).exists() for k in ('sources','dev','test','prior.json','sources.json')):raise SystemExit('Need fresh directory, no overwrite')
 py=old/'.venv/Scripts/python.exe'
 os.environ.update(NUMBA_CACHE_DIR=str(root/'.jit'),TEMP=str(root),TMP=str(root),PYTHONDONTWRITEBYTECODE='1',PYTHONUTF8='1')
 def run(name,*args):
  subprocess.run([py,'-B',name+'.py',*args],check=True)
 run('prepare',old)
 run('reference')
 run('holdout')
 run('refine','dev')
 run('assess','dev')
 run('audit',old)
 run('locked','freeze')
 run('locked','predict')
 run('assess','test')
 run('deliver')
 run('audit',old)
if __name__=='__main__':main()
