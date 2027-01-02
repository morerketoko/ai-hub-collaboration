"""Synthetic exercises only. Run in an empty test directory before prediction."""
import numpy as np, soundfile as sf,hashlib,json
from pathlib import Path
R=22050
opens=[0,64,59,55,50,45,40]
def h(f):return hashlib.sha256(Path(f).read_bytes()).hexdigest()
def synth(ev,g,mode,drive):
 x=np.zeros(12*R)
 for n in ev:
  s=n['s'];d=n['d'];p=n['p'];t=np.arange(round(d*R))/R;u=t/d
  steps={'plain':0*t,'bend':2*np.clip((u-.17)*2.4,0,1),'slide':3*np.clip((u-.08)*1.4,0,1),
         'vibrato':.41*np.minimum(u*6,1)*np.sin(2*np.pi*g.uniform(4.4,6.1)*t)}[n['tech']]
  n['pitch10ms']=(p+np.interp(np.arange(0,d,.01),t,steps)).round(4).tolist()
  freq=440*2**((p+steps-69)/12)
  if mode=='harmonic':
   phase=2*np.pi*np.cumsum(freq)/R;z=0;pick=g.uniform(.13,.29)
   for k in range(1,19):
    if k*freq.max()>10000:break
    z+=np.sin(phase*k*np.sqrt(1+2e-6*s*k*k))*np.sin(np.pi*pick*k)*np.exp(-t*(1.3+.4*k))/k**.84
  else:
   # Plucked delay line, averaged reflections. Resample phase for pitch motion.
   period=round(R/freq[0]+.5);delay=period-.5
   line=g.normal(size=period);line-=line.mean()
   line=np.convolve(line,np.ones(3)/3,'same')
   count=np.cumsum(freq*delay/R)
   buf=np.zeros(int(count[-1])+period+3);buf[:period]=line
   for j in range(period,len(buf)):buf[j]=.499*(buf[j-period]+buf[j-period+1])
   z=np.interp(count,np.arange(len(buf)),buf)*np.exp(-1.4*t)
  z/=max(abs(z));z+=g.normal(0,.027,len(t))*np.exp(-180*t)
  z*=np.minimum(1,t/.002)*np.clip((d-t)/.022,0,1)
  a=round(n['t']*R);x[a:a+len(t)]+=z*g.uniform(.64,1)
 if drive:x=np.tanh(x*3)
 return .79*x/max(abs(x))
def main():
 root=Path('test');root.mkdir()
 (root/'input').mkdir();(root/'sealed').mkdir()
 cases={}
 for j in range(12):
  seed=710383+7919*j;g=np.random.default_rng(seed)
  code=hashlib.sha256(str(seed).encode()).hexdigest()[:8]
  solo=j<6;mode=['harmonic','delay'][j%2];drive=solo and j in (1,2,5)
  ev=[]
  def add(t,d,s,f,a='plain'):
   ev.append(dict(t=round(t,3),d=round(d,3),p=int(opens[s]+f),s=int(s),f=int(f),tech=a))
  for b in range(5):
   t=.12+2.4*b+g.uniform(0,.045)
   if solo:
    st=int(g.integers(1,4));pos=int(g.integers(2,10));num=[5,6,7][j%3]
    for i in range(num):
     add(t+i*.98/num,.98/num*g.uniform(.70,.96),st,pos+int(g.integers(4)))
    add(t+1.07,g.uniform(.83,1.08),st,pos,('bend','slide','vibrato','plain')[(j+b)%4])
   else:
    add(t,g.uniform(1.81,2.12),int(g.choice([5,6])),int(g.choice([0,2,3])))
    if j%3==0:
     for q in range(5):add(t+.42*q,g.uniform(.28,.39),q%2+1,int(g.integers(4)))
    elif j%3==1:
     for q,s in enumerate([4,3,2,1]):add(t+.28*(q+1),1.8-q*.28,s,int(g.choice([0,2,3])))
    else:
     # Alternate unison and re-articulation tests at random string pairs.
     s=int(g.choice([1,2]));f=opens[s]-opens[s+1]
     add(t+.09,.35,s,0);add(t+.51,.38,s+1,f)
     add(t+1.04,.44,s,0);add(t+1.04,.94,s+1,f);add(t+1.55,.43,s,0)
  x=synth(ev,g,mode,drive)
  sf.write(root/'input'/(code+'.wav'),x,R,subtype='PCM_16')
  cases[code]=dict(group='solo' if solo else 'finger',tone=mode+('-drive' if drive else '-clean'),
   difficulty=(['5 attacks','6 attacks','7 attacks'] if solo else ['parallel','arpeggio','unison-repeat'])[j%3],
   seed=seed,events=ev)
 assert len(cases)==12
 dev={h(f) for f in Path('dev/input').glob('*.wav')}
 assert len(dev)==7 and not dev.intersection({h(f) for f in (root/'input').glob('*.wav')})
 truth=root/'sealed/labels.json';truth.write_bytes(json.dumps(cases,sort_keys=True).encode())
 files=list((root/'input').glob('*.wav'))+[truth,Path('holdout.py')]
 (root/'seal.json').write_bytes(json.dumps({f.as_posix():h(f) for f in sorted(files)},indent=1).encode())
 print('sealed',len(cases),h(root/'seal.json'))
if __name__=='__main__':main()
