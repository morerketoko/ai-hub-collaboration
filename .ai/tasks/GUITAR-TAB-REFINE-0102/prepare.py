from pathlib import Path
import hashlib,sys,json,subprocess,shutil,concurrent.futures
P=Path(sys.argv[1]).resolve()
def h(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def cp(src,dst):
 dst=Path(dst);dst.parent.mkdir(parents=True,exist_ok=True)
 if dst.exists():assert h(src)==h(dst)
 else:shutil.copyfile(src,dst)
def save(p,x):Path(p).write_bytes(json.dumps(x,sort_keys=True,indent=1).encode())
assert h(P/'sealed/seal.json')=='6c81e3d99ae9c1533b34459cac5d27a8ae0d432cce493f818f57fc58002cf77e'
old=['signals.py','score.py','predict.py','export_tab.py','metrics.json','verify.py','sources.json','requirements.lock','packages.json','sealed/seal.json','sealed/truth.json']
for f,d in json.loads((P/'sealed/seal.json').read_bytes()).items():
 assert h(P/f)==d
 if f.startswith('input/'):
  cp(P/f,'dev/'+f)
  old.extend([f,'pred/'+Path(f).stem+'.json','raw/'+Path(f).stem+'.npz'])
for i,row in enumerate(json.loads((P/'sources.json').read_bytes())):
 folder={'spotify/basic-pitch':0,'ErenReyhanlioglu/Guitar-Transcription':1,'ErenReyhanlioglu/Guitar-Transcription-Weights':2}[row['repo']]
 f=f"sources/{folder}/"+Path(row['path']).name
 assert h(P/f)==row['sha256']
 cp(P/f,f);old.append(f)
for n in ['predict.py','export_tab.py','sources.json','score.py']:cp(P/n,n)
cp(P/'sealed/truth.json','dev/labels.json')
save('prior.json',{k:h(P/k) for k in old})
repo='cwitkowitz/amt-tools';ref='7822dc253912b7d514143d91c15eaae0e3ce9d56'
def api(path,raw=False):
 return subprocess.check_output(['gh','api',f'repos/{repo}/'+path]+(['-H','Accept: application/vnd.github.raw+json'] if raw else []),timeout=50)
tree={r['path']:r for r in json.loads(api('git/trees/'+ref+'?recursive=1'))['tree']}
def pull(path):
 obj=tree[path];f=Path('sources/amt')/Path(path).name;f.parent.mkdir(exist_ok=True)
 data=f.read_bytes() if f.exists() else api('git/blobs/'+obj['sha'],True)
 assert hashlib.sha1(b'blob %d\0'%len(data)+data).hexdigest()==obj['sha']
 if path.startswith('LICENSE'):assert b'MIT License' in data
 f.write_bytes(data)
 return (f.name,h(f))
lic=pull('LICENSE.txt')
with concurrent.futures.ThreadPoolExecutor(3) as ex:
 rows=dict([lic]+list(ex.map(pull,['amt_tools/features/'+i+'.py' for i in 'common waveform stft mel hvqt vqt hcqt cqt'.split()])))
save('upstream.json',dict(repo=repo,ref=ref,sha256=rows))
print('prior',len(old),'modules',len(rows))
