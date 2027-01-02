"""Private, deterministic non-song signal generator. Never imported by inference."""
from pathlib import Path
import json,hashlib
import numpy as np
import soundfile as sf
R=22050
BASE=[0,64,59,55,50,45,40]
def render(events,seed,dist=False):
 rng=np.random.default_rng(seed);x=np.zeros(12*R)
 for n in events:
  i=round(n['t']*R);t=np.arange(round(n['d']*R))/R
  z=t/n['d'];s=n['s'];m=n['p']
  curve={'plain':0,'bend':2*np.clip((z-.18)*2,0,1),'slide':3*np.clip((z-.1)*1.6,0,1),
         'vibrato':.37*np.sin(2*np.pi*5.4*t)*np.minimum(1,z*4)}[n['tech']]+np.zeros_like(t)
  n['pitch10ms']=(m+np.interp(np.arange(0,n['d'],.01),t,curve)).round(4).tolist()
  phase=np.cumsum(440*2**((m+curve-69)/12))*2*np.pi/R
  pick=rng.uniform(.12,.26);y=np.zeros_like(t)
  for h in range(1,16):
   if h*440*2**((m+3-69)/12)>10000:break
   y+=np.sin(np.pi*h*pick)*np.sin(phase*h*np.sqrt(1+1e-5*h*h))*np.exp(-t*(1.65+.52*h))/h**.83
  y+=.043*rng.normal(size=len(t))*np.exp(-t*160)
  y*=np.minimum(t/.003,1)*np.clip((n['d']-t)/.026,0,1)
  x[i:i+len(y)]+=y*(.8 if s>3 else 1)
 if dist:x=np.tanh(4.8*x)
 return x/np.max(abs(x))*.76
def make():
 for folder in ['input','sealed','mix']:Path(folder).mkdir(exist_ok=True)
 truth={};ids=['71cf','92ed','37b2','a896','51d8','ec12','143e']
 for j,k in enumerate(ids):
  seed=[31,31,33,34,42,43,44][j];g=np.random.default_rng(seed);ev=[]
  def add(t,d,s,f,a='plain'):
   ev.append(dict(t=round(t,4),d=round(d,4),s=int(s),f=int(f),p=int(BASE[s]+f),tech=a))
  if j<4:
   for b in range(5):
    start=.15+2.4*b
    s=int(g.integers(1,4));f=int(g.integers(2,8))
    for q in range(6):add(start+q*.15,.129,s,f+int(g.integers(0,4)))
    add(start+1.05,1.02,s,f,['bend','slide','vibrato'][(b+seed)%3])
  else:
   for b in range(5):
    t=.15+b*2.4
    low=int(g.choice([5,6]))
    add(t,2.11,low,int(g.choice([0,2,3])))
    if j==4:
     for q in range(4):add(t+q*.54,.47,1+(q%2),int(g.integers(0,4)))
    if j==5:
     for q,s in enumerate([4,3,2,1]):add(t+.3*(q+1),1.82-.3*q,s,int(g.choice([0,2,3])))
    if j==6:
     # identical pitch on alternate strings, followed by simultaneous unison
     add(t+.12,.41,2,5);add(t+.63,.41,1,0)
     add(t+1.2,.86,1,0);add(t+1.2,.86,2,5)
  x=render(ev,seed,j in (1,3))
  sf.write('input/'+k+'.wav',x,R,subtype='PCM_16')
  truth[k]=dict(group='solo' if j<4 else 'finger',tone='drive' if j in (1,3) else 'clean',events=ev)
  if j==0:target=x
  if j==5:back=x*.73
 sf.write('mix/stereo.wav',np.stack([target+back,back],1)*.52,R,subtype='PCM_16')
 Path('sealed/truth.json').write_text(json.dumps(truth,sort_keys=True))
 files=['signals.py','score.py','sealed/truth.json','mix/stereo.wav']+['input/'+i+'.wav' for i in ids]
 Path('sealed/seal.json').write_text(json.dumps({f:hashlib.sha256(Path(f).read_bytes()).hexdigest() for f in files},indent=1))
if __name__=='__main__':make()
