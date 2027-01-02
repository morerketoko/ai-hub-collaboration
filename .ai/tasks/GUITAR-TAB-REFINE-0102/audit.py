"""Non-label integrity and regression tests. Does not re-score test predictions."""
from pathlib import Path
import json,sys,hashlib
from score import match
from export_tab import xml,unxml
import tempfile
def read(p):return json.loads(Path(p).read_bytes())
def main(old):
 check=read('prior.json')
 for f,v in check.items():assert hashlib.sha256((old/f).read_bytes()).hexdigest()==v
 n=dict(t=0,p=64,s=1,f=0)
 assert match([n],[dict(n,t=.05,p=64.5)],'note')
 assert not match([n],[dict(n,t=.05001)],'note')
 assert len(match([n,n],[n],'note'))==1
 assert not match([n],[dict(n,s=2,f=5)],'tab')
 for f in Path('dev/pred').glob('*.json'):
  a=read(f)['notes']['A0'];b=read(old/'pred'/f.name)['A']
  fields=lambda notes:[tuple(r[k] for k in ('p','t','d','s','f','conf')) for r in notes]
  assert fields(a)==fields(b)
 with tempfile.TemporaryDirectory(dir='.') as d:
  f=Path(d)/'fixture.musicxml'
  event=[(2210,560,6,0,40),(2340,230,1,0,64)]
  xml(event,f);assert unxml(f)==event
 print('old artifacts stable',len(check),'A0 dev exact; edge and tie checks PASS')
if __name__=='__main__':main(Path(sys.argv[1]))
