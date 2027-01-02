"""Inference only. Reads fixed model artifacts, anonymous PCM and standard tuning."""
import numpy as np,torch,onnxruntime as ort,librosa,soundfile as sf
import torch.nn.functional as F
from scipy.signal import find_peaks
from pathlib import Path
import hashlib,zipfile,json,time,itertools
MANIFEST='bb35ad5194d8a97e9d5f5f1b336ef3ec3230284190636508ce00eb5bc21715bb'
R=22050
BASE=[0,64,59,55,50,45,40]
def models():
 manifest=Path('sources.json').read_bytes().replace(b'\r\n',b'\n')
 assert hashlib.sha256(manifest).hexdigest()==MANIFEST
 for r in json.loads(manifest):
  d={'spotify/basic-pitch':0,'ErenReyhanlioglu/Guitar-Transcription':1,'ErenReyhanlioglu/Guitar-Transcription-Weights':2}[r['repo']]
  path=Path('sources')/str(d)/Path(r['path']).name
  assert hashlib.sha256(path.read_bytes()).hexdigest()==r['sha256']
 torch.set_num_threads(4)
 p='sources/2/model_best.pt'
 with zipfile.ZipFile(p) as z:
  assert sum(x.file_size for x in z.filelist)<30000000 and len(z.filelist)<400
 assert not torch.serialization.get_unsafe_globals_in_checkpoint(p)
 w=torch.load(p,map_location='cpu',weights_only=True)
 assert len(w)==330 and all(isinstance(v,torch.Tensor) and v.device.type=='cpu' and torch.isfinite(v).all() for v in w.values())
 options=ort.SessionOptions();options.intra_op_num_threads=4
 return ort.InferenceSession('sources/0/nmp.onnx',options,providers=['CPUExecutionProvider']),w

def event(t,end,s,f,conf):
 t=int(round(t*1000));end=min(12000,int(round(end*1000)))
 return dict(t=t/1000,d=(end-t)/1000,s=int(s),f=int(f),p=int(BASE[s]+f),conf=round(float(conf),4))
def free(n,others,s):
 return not any(o['s']==s and min(o['t']+o['d'],n['t']+n['d'])-max(o['t'],n['t'])>.0001 for o in others)
def basic(x,net):
 # Spotify ONNX windows with a 15-frame guard on each edge.
 hop=43844-30*256
 y=np.pad(x,(15*256,43844))
 inp=np.stack([y[i:i+43844] for i in range(0,len(x),hop)])[:,:,None]
 out=net.run(['StatefulPartitionedCall:1','StatefulPartitionedCall:2'],{'serving_default_input_2:0':inp})
 act,on=[v[:,15:-15,:].reshape(-1,88) for v in out]
 timebase=np.arange(len(act))*256/R-(np.arange(len(act))//142)*(172*256-43844)/R
 # Independent decoder: threshold, bridge brief dropouts, split repeated attacks.
 notes=[]
 for p in range(40,84):
  f=act[:,p-21];o=on[:,p-21]
  peaks=find_peaks(o,height=.5,distance=6)[0]
  idx=np.flatnonzero(f>=.3)
  for seg in np.split(idx,np.flatnonzero(np.diff(idx)>5)+1):
   if not len(seg):continue
   a,b=seg[0],min(seg[-1]+1,len(f)-1)
   onset=peaks[(peaks>=a-4)&(peaks<=a+3)]
   if len(onset):a=onset[0]
   cuts=[a]+[v for v in peaks if a+6<v<b-5]+[b]
   for i,j in zip(cuts,cuts[1:]):
    if j-i>=8 and timebase[i]<11.97:
     notes.append((timebase[i],timebase[j],p,float(f[i:j].mean())))
 ans=[];position=4
 for t,end,p,confidence in sorted(notes):
  options=[]
  for s in range(1,7):
   f=p-BASE[s]
   if not 0<=f<=19:continue
   n=event(t,end,s,f,confidence)
   if free(n,ans,s):options.append((abs(f-position)+.14*f if f else 1.25,s,n))
  if options:
   n=min(options)[2];ans.append(n)
   if n['f']:position=n['f']
 return ans,act,timebase,notes

def features(x):
 # Each harmonic is independently mapped from [-80,0] dB to [0,1].
 hc=[]
 for h in (.5,1,2,3,4,5):
  v=abs(librosa.cqt(x,sr=R,hop_length=512,fmin=librosa.midi_to_hz(40)*h,n_bins=144,bins_per_octave=36))
  hc.append(1+librosa.amplitude_to_db(v,ref=np.max)/80)
 mel=librosa.feature.melspectrogram(y=x,sr=R,hop_length=512,n_fft=2048,n_mels=256,htk=False)
 m=1+librosa.power_to_db(mel,ref=np.max)/80
 return {k:F.pad(torch.tensor(np.array(v),dtype=torch.float32),(9,9)).unfold(2,19,1).permute(2,0,1,3)
         for k,v in [('hcqt',hc),('mel',[m])]}
def forward(batch,w):
 def lin(x,k):return F.linear(x,w[k+'.weight'],w.get(k+'.bias'))
 def layer(x,k,i):
  a=k+str(i);b=k+str(i+1)
  z=F.conv2d(x,w[a+'.weight'],w[a+'.bias'],padding='same')
  return F.relu(F.batch_norm(z,w[b+'.running_mean'],w[b+'.running_var'],w[b+'.weight'],w[b+'.bias']))
 embeds=[]
 for key,x in batch.items():
  for i in range(3):
   k=f'feature_branches.{key}.{i}.'
   paths=[]
   for j in range(3):
    a=k+f'branches.{j}.'
    paths.append(layer(layer(x,a,0),a,3))
   x=layer(torch.cat(paths,1),k+'fusion.',0)
   scale=lin(F.relu(lin(x.mean((2,3)),k+'se.fc.0')),k+'se.fc.2').sigmoid()
   x=F.max_pool2d(x*scale[:,:,None,None],2)
  embeds.append(lin(x.flatten(1),'projections.'+key))
 z=torch.cat(embeds,1)
 def head(inp,k):return lin(F.relu(lin(inp,'heads.'+k+'.0')),'heads.'+k+'.3')
 aux=[z]
 for k in ['multipitch','hand_position','string_activity','pitch_class']:
  h=head(z,k);aux.append(h.softmax(1) if k=='hand_position' else h.sigmoid())
 return head(torch.cat(aux,1),'tablature').view(-1,6,21).softmax(2)
def special(x,w):
 data=features(x);total=len(data['hcqt'])
 with torch.inference_mode():
  prob=torch.cat([forward({k:v[i:i+24] for k,v in data.items()},w) for i in range(0,total,24)]).numpy()
 assert prob.shape==(len(x)//512+1,6,21) and np.isfinite(prob).all()
 lab=prob.argmax(-1);ans=[]
 for row in range(6):
  z=lab[:,row].copy()
  for j in range(1,len(z)-1):
   if z[j-1]==z[j+1]:z[j]=z[j-1]
  cuts=np.r_[0,np.flatnonzero(np.diff(z))+1,len(z)]
  for i,j in zip(cuts,cuts[1:]):
   f=z[i]
   if f!=20 and j-i>=3:
    ans.append(event(i*512/R,j*512/R,6-row,f,prob[i:j,row,f].mean()))
 return sorted(ans,key=lambda n:n['t']),prob

def reconcile(a,b,act,ts):
 # Keep timing from A; never add a pitch without acoustic evidence from both models.
 ans=[n.copy() for n in a];unused=set(range(len(b)));flags=[]
 def warn(n,label):flags.append(dict(t=n['t'],p=n['p'],s=n['s'],f=n['f'],why=label))
 for n in ans:
  options=[(abs(n['t']-b[i]['t']),i) for i in unused if n['p']==b[i]['p'] and abs(n['t']-b[i]['t'])<=.08]
  if not options:warn(n,'A only');continue
  _,i=min(options);unused.remove(i);o=b[i]
  if n['s']!=o['s']:
   warn(n,'string disagreement, B='+str((o['s'],o['f'])))
   other=[v for v in ans if v is not n]
   if o['conf']>=.70 and free(n,other,o['s']):n.update(s=o['s'],f=o['f'])
  if abs(n['d']-o['d'])>.16:warn(n,'sustain mismatch')
 for i in sorted(unused):
  n=b[i];t=n['t'];p=n['p']
  seen=any(o['p']==p and o['t']-.08<=t<o['t']+o['d']+.04 for o in ans)
  energy=act[(ts>=t-.035)&(ts<t+.09),p-21]
  ok=not seen and n['conf']>=.65 and len(energy) and energy.max()>=.19 and free(n,ans,n['s'])
  warn(n,'B with A support' if ok else 'B only or occupied')
  if ok:ans.append(n.copy())
 ans.sort(key=lambda n:n['t'])
 for a0,b0 in zip(ans,ans[1:]):
  if b0['t']-a0['t']<.30 and min(a0['f'],b0['f']) and abs(a0['f']-b0['f'])>4:warn(b0,'position jump')
 return ans,sorted(flags,key=lambda v:v['t'])
def run():
 net,w=models()
 for folder in ('raw','pred'):Path(folder).mkdir(exist_ok=True)
 # Warm up once with a non-musical noise signal.
 noise=np.random.default_rng(1).normal(0,.01,R*2).astype('float32')
 basic(noise,net);special(noise,w)
 mix,sr=sf.read('mix/stereo.wav',dtype='float32')
 assert sr==R
 for f in sorted(Path('input').glob('*.wav'))+['direct','separated']:
  if isinstance(f,str):k=f;x=mix[:,0] if k=='direct' else mix[:,0]-mix[:,1]
  else:k=f.stem;x,sr=sf.read(f,dtype='float32')
  assert sr==R and x.shape==(12*R,)
  st=time.perf_counter();a,act,ts,notes=basic(x,net);ta=time.perf_counter()
  b,prob=special(x,w);tb=time.perf_counter()
  c,flags=reconcile(a,b,act,ts);tc=time.perf_counter()
  np.savez_compressed('raw/'+k+'.npz',Aframes=act,Atime=ts,Aevents=np.array(notes),Bprob=prob)
  result=dict(A=a,B=b,C=c,flags=flags,seconds=dict(A=ta-st,B=tb-ta,C=tc-st),fusionSeconds=tc-tb)
  Path('pred/'+k+'.json').write_text(json.dumps(result))
  print(k,len(a),len(b),len(c),round(tc-st,2),flush=True)
if __name__=='__main__':run()
