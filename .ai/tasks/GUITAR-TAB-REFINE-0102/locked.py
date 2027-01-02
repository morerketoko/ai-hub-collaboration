"""Freeze before inference. No scoring or label reads here."""
import json,hashlib,sys
from pathlib import Path
from engine import enrich,models,load,sf,time
from predict import special
from refine import evaluate_audio
def hashfile(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
sources='predict.py score.py export_tab.py holdout.py engine.py reference.py refine.py assess.py locked.py sources.json upstream.json test/seal.json'.split()
def freeze():
 manifest={k:hashfile(k) for k in sources}
 assert not Path('test/pred').exists()
 with open('freeze.json','xb') as f:f.write(json.dumps(manifest,indent=1).encode())
 print('frozen',hashfile('freeze.json'))
def predict():
 for k,h in json.loads(Path('freeze.json').read_bytes()).items():assert hashfile(k)==h
 root=Path('test');out=root/'pred';out.mkdir()
 net,w=models();ref=load()
 for i,f in enumerate(sorted((root/'input').glob('*.wav'))):
  t=time.perf_counter()
  x,sr=sf.read(f,dtype='float32');assert len(x)==264600 and sr==22050
  result=evaluate_audio(x,net,ref)
  b,prob=special(x,w)
  result['notes']['B0']=b
  result['allSeconds']=time.perf_counter()-t
  (out/(f.stem+'.json')).write_bytes(json.dumps(result,allow_nan=False).encode())
  print('processed',i+1,flush=True)
if __name__=='__main__':{'freeze':freeze,'predict':predict}[sys.argv[1]]()
