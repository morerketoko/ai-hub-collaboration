"""Generate private deliverables without access to labels or score calculation."""
from pathlib import Path
import json,csv
import numpy as np,soundfile as sf
from export_tab import xml,unxml,midi,playback,base
from assess import alerts,digest
def package(root):
 items={}
 for path in sorted((root/'input').glob('*.wav')):
  k=path.stem
  folder=root/'delivery'/k;folder.mkdir(exist_ok=True,parents=True)
  y=json.loads((root/'pred'/(k+'.json')).read_bytes())['notes']
  x,sr=sf.read(path)
  for m in ('A0','selected'):
   notes=y[m];events=sorted((round(n['t']*1000),round(n['d']*1000),n['s'],n['f'],n['p']) for n in notes)
   assert events and all(0<d and 0<=t<t+d<=12000 and base[s]+f==p for t,d,s,f,p in events)
   fn=folder/(m+'.musicxml')
   xml(events,fn);assert unxml(fn)==events
   midi(events,folder/(m+'.mid'))
   stereo=playback(events,x,sr);wav=folder/(m+'.wav')
   sf.write(wav,stereo,sr,subtype='PCM_16')
   copy,rate=sf.read(wav)
   assert rate==22050 and copy.shape==(264600,2) and np.array_equal(copy[:,0],x) and min(copy.std(axis=0))>.001
   poly=max(sum(t<=u<t+d for t,d,*rest in events) for u,*_ in events)
   items[k+'-'+m]=dict(notes=len(events),maxPoly=poly,ties=sum(t//2400!=(t+d-1)//2400 for t,d,*_ in events),xml=True,midi=True,stereo=True)
  reasons=dict(alerts(y['selected']))
  with (folder/'review.csv').open('w',encoding='utf-8-sig',newline='') as f:
   wr=csv.writer(f)
   wr.writerow(['秒','小节','拍','时值秒','MIDI','首选弦/品','备选2','备选3','声学分','指法相对分','是否不确定','优先级','提示'])
   for i,n in enumerate(y['selected']):
    pos=round(1000*n['t']);why=reasons.get(i,[])
    opts=[f'{s}弦{f}品' for s,f in n['top']]
    assert 1<=len(opts)<=3 and n['top'][0]==[n['s'],n['f']]
    assert all(base[s]+f==n['p'] and 0<=f<=19 for s,f in n['top'])
    wr.writerow([n['t'],pos//2400+1,round(1+pos%2400/600,3),round(n['d'],3),n['p'],*(opts+['']*(3-len(opts))),n['conf'],n['rankConfidence'],'是' if n['rankConfidence']<.54 else '否','高' if len(why)>1 or n['conf']<.46 else '中' if why else '低',' / '.join(why)])
 assert len(items)==24
 (root/'readback.json').write_bytes(json.dumps(items,indent=1).encode())
 print('sets verified',len(items),'polyphonic',sum(v['maxPoly']>1 for v in items.values()),'ties',sum(v['ties'] for v in items.values()))
if __name__=='__main__':package(Path('test'))
