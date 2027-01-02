"""Postprocessing candidate derived from the pilot set only."""
from engine import *
def track(x,raw,variant):
 attacks,support=acoustic(x)
 pool=sorted([note(t,min(end,12),p,v) for t,end,p,v in raw],key=lambda n:(n['t'],n['p']))
 notes=[]
 def power(p,t):
  y=x[max(0,round((t-.034)*R)):max(0,round((t+.034)*R))]
  if len(y)<220:return 0.
  return abs(np.dot(y*np.hanning(len(y)),np.exp(2j*np.pi*440*2**((p-69)/12)/R*np.arange(len(y)))))/len(y)
 for n in pool:
  t=n['t'];p=n['p'];end=t+n['d']
  near=attacks[abs(attacks-t)<.042]
  pos=min(near,key=lambda z:abs(z-t)) if len(near) else t
  before=power(p,pos-.05);after=power(p,pos+.043)
  # A spectral rise or a gap supports a re-pick; a broadband rise alone may be another voice.
  prev=next((q for q in reversed(notes) if q['p']==p),None)
  lead=x[max(0,int((pos-.05)*R)):max(0,int(pos*R))]
  gap=len(lead)>=110 and np.convolve(abs(lead),np.ones(110)/110,'valid').min()<.006
  if gap and len(near):
   for last in notes:
    if last['t']+.06<pos and last['t']+last['d']>pos:last['d']=round(float(pos)-last['t'],3)
  if variant!='noRepeat' and prev and not gap and t-prev['t']-prev['d']<.21 and after<before*1.6:
   prev['d']=round(max(prev['d'],end-prev['t']),3);continue
  if variant!='noFilter':
   lower=[q for q in pool if p-q['p'] in (12,19,24,28,31,36) and abs(q['t']-t)<.045]
   if lower and (n['d']<.21 or support(t,p)<.25) and any(q['d']>=n['d']*.85 for q in lower):continue
   if support(t,p)<.075 and after<.01 and n['conf']<.54:continue
  if variant!='noLegato' and not len(near):
   close=[q for q in notes if 0<abs(q['p']-p)<=4 and -.14<t-q['t']-q['d']<.07 and t-q['t']>.065]
   if close and support(t,p)>.54 and min((abs(t-u) for u in attacks),default=10)>.065:
    q=close[-1];q['d']=round(max(q['d'],end-q['t']),3);continue
  n=note(pos,end,p,n['conf'])
  if n['d']>.03:notes.append(n)
 for n in notes:
  i=round((n['t']+n['d'])*R);left=max(0,i-int(.09*R))
  env=np.convolve(np.abs(x[left:i]),np.ones(100)/100,'same')
  live=np.flatnonzero(env>.008)
  if live.size and i-left-live[-1]>120:
   n['d']=round(max(.03,(left+live[-1])/R-n['t']),3)
 return notes
def evaluate_audio(x,net,ref):
 result=predict(x,net,ref)
 a,act,ts,raw=basic(x,net)
 for k in ['selected','noFilter','noRepeat','noLegato']:
  ev=track(x,raw,k)
  result['candidates'][k]=ev
  result['notes'][k]=enrich(beam(ev),x)
  if k=='selected':
   result['notes']['noBeam']=enrich(greedy(ev),x)
 return result
def runall(folder):
 root=Path(folder);dest=root/'pred';dest.mkdir(exist_ok=True)
 net,_=models();ref=load()
 for p in sorted((root/'input').glob('*.wav')):
  t=time.perf_counter();x,sr=sf.read(p,dtype='float32')
  assert sr==R and len(x)==12*R
  result=evaluate_audio(x,net,ref)
  result['allSeconds']=time.perf_counter()-t
  (dest/(p.stem+'.json')).write_text(json.dumps(result,allow_nan=False))
 print('inference complete',folder)
if __name__=='__main__':runall(sys.argv[1])
