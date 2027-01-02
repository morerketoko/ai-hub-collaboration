"""Audio inference only. No access to labels, filename metadata or category as input."""
import json,time,sys,math
from pathlib import Path
import numpy as np,soundfile as sf,librosa
from scipy.signal import find_peaks
from predict import basic,models,free
from reference import load
R=22050
TUNING=(0,64,59,55,50,45,40)
def official(x,net,ref):
 size=43844;stride=size-30*256
 y=np.pad(x,(3840,size))
 windows=np.stack([y[i:i+size] for i in range(0,len(x),stride)])[:,:,None]
 F,O,C=[ref.unwrap_output(v,len(x),30,stride) for v in net.run(
  ['StatefulPartitionedCall:'+k for k in '120'],{'serving_default_input_2:0':windows})]
 times=ref.model_frames_to_time(len(F))
 notes=ref.output_to_notes_polyphonic(F.copy(),O.copy(),.5,.3,11,True,None,None,True,11)
 bends=ref.get_pitch_bends(C,notes)
 out=[]
 for i,j,p,v,pb in bends:
  if 40<=p<=83 and times[i]<len(x)/R:
   out.append(note(times[i],min(times[j],len(x)/R),p,v))
 return out,F,O,times,bends
def note(t,z,p,v):
 return dict(t=round(float(t),3),d=round(float(z),3)-round(float(t),3),p=int(p),conf=round(float(v),4))
def choices(p,tuning,capo):
 return [(s,p-a-capo) for s,a in enumerate(tuning) if s and 0<=p-a-capo<=19-capo]
def greedy(events):
 ans=[];pos=4
 for e in sorted(events,key=lambda e:(e['t'],e['p'])):
  opts=[(abs(f-pos)+.14*f if f else 1.25,s,f) for s,f in choices(e['p'],TUNING,0) if free(e,ans,s)]
  if opts:
   _,s,f=min(opts);ans.append(dict(e,s=s,f=f));pos=f or pos
 return ans
def acoustic(x):
 # Local rises and positive spectral flux support genuine attacks in polyphony.
 spec=abs(librosa.stft(x,n_fft=1024,hop_length=110,win_length=660))
 flux=np.maximum(0,np.diff(spec,axis=1,prepend=spec[:,:1])).sum(axis=0)
 peaks=find_peaks(flux,distance=14,prominence=np.max(flux)*.065)[0]
 strikes=peaks*110/R
 def support(t,p):
  i=max(0,int((t+.006)*R));v=x[i:i+1910]
  if len(v)<150:return 0
  m=abs(np.fft.rfft(v*np.hanning(len(v)),8192));k=round(440*2**((p-69)/12)*8192/R)
  return float(m[max(k-4,0):k+5].max()/(m.max()+1e-6))
 return strikes,support
def enhanced(x,F,O,times,mode):
 strikes,support=acoustic(x);cand=[]
 for p in range(40,84):
  v=F[:,p-21];o=O[:,p-21]
  idx=np.flatnonzero(v>=.18)
  for seg in np.split(idx,np.flatnonzero(np.diff(idx)>4)+1):
   if not seg.size:continue
   i,j=seg[0],min(seg[-1]+1,len(v)-1)
   if j<=i or v[i:j].max()<.36:continue
   peaks=find_peaks(o,height=.45,distance=7)[0]
   splits=[i]+[a for a in peaks if a-i>=6 and j-a>=5 and np.any(abs(strikes-times[a])<.039)]+[j]
   for a,b in zip(splits,splits[1:]):
    if b-a<5 or max(v[a:b])<.36:continue
    near=strikes[abs(strikes-times[a])<.041]
    t=near[np.argmin(abs(near-times[a]))] if len(near) else times[a]
    n=note(t,times[b],p,np.mean(v[a:b]))
    if n['d']>=.045:cand.append(n)
 ans=[]
 for n in sorted(cand,key=lambda a:(a['t'],a['p'])):
  t=n['t'];p=n['p']
  attack=np.any(abs(strikes-t)<.041)
  if mode!='noHarm':
   # Keep simultaneous fundamentals; only reject weak acoustic evidence.
   ratio=support(t,p)
   if ratio<.085 and n['conf']<.64:continue
   if ratio<.21 and any(abs(q['t']-t)<.043 and p-q['p'] in (12,19,24,28) for q in cand):continue
  if mode!='noJoin' and not attack:
   matches=[q for q in ans if -.11<=t-q['t']-q['d']<=.105 and t-q['t']>.058 and abs(q['p']-p)<=4]
   if matches:
    prev=matches[-1];prev['d']=round(max(prev['d'],t+n['d']-prev['t']),3)
    continue
  ans.append(n.copy())
 for e in ans:e['d']=round(e['d'],3)
 return ans
def feasible(n,s,f,active,span):
 if any(v['s']==s for v in active):return False
 frets=[v['f'] for v in active if v['f']]+([f] if f else [])
 return len(set(frets))<=4 and (not frets or max(frets)-min(frets)<=span)
def cost(n,s,f,prev):
 c=.055*f+(.0 if f else -.48)
 if prev:
  gap=n['t']-prev['t'];sim=gap<.04
  c+=(.20 if sim else .43)*abs(f-prev['f']) if f and prev['f'] else 0
  if gap<.45 and not sim and abs(n['p']-prev['p'])<=4 and s!=prev['s']:c+=.95
  if gap<.2 and abs(n['p']-prev['p'])<=3 and s==prev['s']:c-=.28
 return c
def beam(events,width=48,tuning=TUNING,capo=0,span=4):
 order=sorted(events,key=lambda n:(n['t'],n['p']))
 paths=[(0,[],[])]
 for n in order:
  pool=[]
  for sc,h,a in paths:
   active=[v for v in a if v['t']+v['d']>n['t']+.0001]
   for s,f in choices(n['p'],tuning,capo):
    if not feasible(n,s,f,active,span):continue
    v=dict(n,s=s,f=f)
    pool.append((sc+cost(n,s,f,h[-1] if h else None),h+[v],active+[v]))
   pool.append((sc+9+4*n['conf']+3*(n['p']<52),h,active))
  paths=sorted(pool,key=lambda r:r[0])[:width]
 ans=paths[0][1]
 for i,n in enumerate(ans):
  # Rank alternative substitutions for this fixed event, holding the rest of the path constant.
  overlaps=[q for q in ans if q is not n and min(q['t']+q['d'],n['t']+n['d'])>max(q['t'],n['t'])+.0001]
  opts=[]
  for s,f in choices(n['p'],tuning,capo):
   if s==n['s'] or feasible(n,s,f,overlaps,span):
    c=cost(n,s,f,ans[i-1] if i else None)
    if i+1<len(ans):c+=cost(ans[i+1],ans[i+1]['s'],ans[i+1]['f'],dict(n,s=s,f=f))
    opts.append((s!=n['s'],c,s,f))
  opts.sort()
  n['top']=[[s,f] for _,_,s,f in opts[:3]]
  n['rankConfidence']=round(1/sum(math.exp(opts[0][1]-o[1]) for o in opts),3)
 return ans
def enrich(notes,x):
 for n in notes:
  n.setdefault('top',[[n['s'],n['f']]])
  if n['d']<.19:continue
  a=int(n['t']*R);y=x[a:a+int(n['d']*R)]
  st=abs(librosa.stft(y,n_fft=2048,hop_length=220,win_length=1240))
  ps=librosa.hz_to_midi(np.arange(1,1025)*R/2048)
  idx=np.where((ps>=n['p']-1.4)&(ps<=n['p']+4.3))[0]+1
  k=idx[st[idx].argmax(axis=0)];i=np.arange(len(k));u,v,w=[np.log(st[k+off,i]+1e-8) for off in (-1,0,1)]
  contour=librosa.hz_to_midi((k+np.clip((u-w)*.5/(u-2*v+w+1e-8),-.5,.5))*R/2048)
  n['curve']=contour.round(3).tolist()
  if len(contour)<32:continue
  y=contour[3:-3]-n['p'];delta=np.median(y[-7:])-np.median(y[:5])
  if delta>1.15:n['tech']='slide' if delta>2.52 else 'bend'
  elif np.std(y)>.145 and len(find_peaks(y,prominence=.28,distance=10)[0])>=2:n['tech']='vibrato'
 return notes
def predict(x,net,ref):
 t=time.perf_counter()
 a,_,_,raw=basic(x,net)
 a1,f,o,ts,bends=official(x,net,ref)
 sets={'A0':a,'Official':greedy(a1),'BeamOnly':beam([note(i,min(j,12),p,v) for i,j,p,v in raw])}
 candidates={}
 for k in ('full','noHarm','noJoin'):
  ev=enhanced(x,f,o,ts,k)
  candidates[k]=ev
  sets[k]=beam(ev)
  if k=='full':sets['Greedy']=greedy(ev)
 for v in sets.values():enrich(v,x)
 return dict(notes=sets,candidates=candidates,seconds=time.perf_counter()-t)
def run(folder):
 root=Path(folder);dest=root/'pred';dest.mkdir(exist_ok=True)
 net,_=models();ref=load()
 for p in sorted((root/'input').glob('*.wav')):
  x,sr=sf.read(p,dtype='float32');assert sr==R and len(x)==12*R
  result=predict(x,net,ref)
  (dest/(p.stem+'.json')).write_text(json.dumps(result))
 print('inference complete',folder)
if __name__=='__main__':run(sys.argv[1])
