"""Pinned, non-musical sources only. Never import downloaded Python."""
import hashlib,json,subprocess,concurrent.futures as cf
from pathlib import Path
repos=[["spotify/basic-pitch","fa5997af0a8210982619003269994a1be25eddf3"],["ErenReyhanlioglu/Guitar-Transcription","ec63f36b3329020211665ae4be18a949647edf8f"],["ErenReyhanlioglu/Guitar-Transcription-Weights","a03b4470a69bffa7799b1926da8eea21b5d3c204"]]
files=[['LICENSE','basic_pitch/constants.py','basic_pitch/inference.py','basic_pitch/note_creation.py','basic_pitch/saved_models/icassp_2022/nmp.onnx'],['LICENSE','configs/cnn_mtl_config.yaml','extract_features.py','src/models/cnn_mtl.py','src/models/base_model.py'],['LICENSE','cnn_mtl_20260929_191206/fold_1/model_best.pt']]
def grab(i):
 r,s=repos[i]; root=Path('sources')/str(i);root.mkdir(exist_ok=True,parents=True)
 def api(path,raw=False):
  return subprocess.check_output(['gh','api','repos/'+r+'/'+path]+(['-H','Accept: application/vnd.github.raw+json'] if raw else []),timeout=150)
 tree={x['path']:x for x in json.loads(api('git/trees/'+s+'?recursive=1'))['tree']}
 result=[]
 for name in files[i]:
  obj=tree[name];f=root/Path(name).name
  b=f.read_bytes() if f.exists() else api('git/blobs/'+obj['sha'],True)
  assert len(b)==obj['size'] and hashlib.sha1(b'blob %d\0'%len(b)+b).hexdigest()==obj['sha']
  if name=='LICENSE':
   assert (b'Apache License' if i==0 else b'MIT License') in b
   print(i,b[:90],flush=True)
  f.write_bytes(b)
  result.append(dict(repo=r,commit=s,path=name,blob=obj['sha'],sha256=hashlib.sha256(b).hexdigest(),size=len(b)))
 return result
if __name__=='__main__':
 with cf.ThreadPoolExecutor(3) as pool:
  rows=sum(pool.map(grab,range(3)),[])
 Path('sources.json').write_text(json.dumps(rows,indent=2))
