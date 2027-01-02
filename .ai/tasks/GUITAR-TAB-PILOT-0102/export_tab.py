"""MusicXML, per-string MIDI and aligned audition with mandatory round trip."""
import csv,json,zipfile,math
from pathlib import Path
from xml.etree import ElementTree as X
import numpy as np,soundfile as sf,mido
base=[0,64,59,55,50,45,40]
def add(e,k,v=None,**kw):
 n=X.SubElement(e,k,kw)
 if v is not None:n.text=str(v)
 return n
def pitch(e,p,pre=''):
 s='C C# D D# E F F# G G# A A# B'.split()[p%12]
 add(e,pre+'step',s[0])
 if len(s)>1:add(e,pre+'alter',1)
 add(e,pre+'octave',p//12-1)
def xml(events,path):
 root=X.Element('score-partwise',version='4.0')
 add(add(add(root,'part-list'),'score-part',id='P1'),'part-name','Guitar TAB')
 part=add(root,'part',id='P1')
 for bar in range(5):
  start=2400*bar;end=start+2400
  m=add(part,'measure',number=str(bar+1))
  if bar==0:
   a=add(m,'attributes');add(a,'divisions',600)
   time=add(a,'time');add(time,'beats',4);add(time,'beat-type',4)
   clef=add(a,'clef');add(clef,'sign','TAB');add(clef,'line',5)
   staff=add(a,'staff-details');add(staff,'staff-lines',6)
   for line,p in enumerate(base[:0:-1],1):pitch(add(staff,'staff-tuning',line=str(line)),p,'tuning-')
   direction=add(m,'direction');add(add(direction,'direction-type'),'words','Quarter = 100')
   add(direction,'sound',tempo='100')
  for s in range(1,7):
   if s>1:add(add(m,'backup'),'duration',2400)
   cursor=start
   def rest(d):
    if d:
     n=add(m,'note');add(n,'rest');add(n,'duration',d);add(n,'voice',s)
   for t,d,st,f,p in events:
    if st!=s or t>=end or t+d<=start:continue
    a=max(t,start);z=min(end,t+d);assert a>=cursor and z>a
    rest(a-cursor)
    n=add(m,'note');pitch(add(n,'pitch'),p);add(n,'duration',z-a)
    ties=['stop']*(a>t)+['start']*(z<t+d)
    for k in ties:add(n,'tie',type=k)
    add(n,'voice',s);nt=add(n,'notations')
    for k in ties:add(nt,'tied',type=k)
    tech=add(nt,'technical');add(tech,'string',s);add(tech,'fret',f)
    cursor=z
   rest(end-cursor)
 X.indent(root);X.ElementTree(root).write(path,encoding='utf-8',xml_declaration=True)
def unxml(path):
 tree=X.parse(path);result=[];pending={}
 assert tree.findtext('.//divisions')=='600' and tree.find('.//sound').get('tempo')=='100'
 for i,m in enumerate(tree.findall('part/measure')):
  cursor=2400*i
  for n in m:
   if n.tag=='backup':cursor-=int(n.findtext('duration'))
   if n.tag!='note':continue
   d=int(n.findtext('duration'));assert d>0
   if n.find('pitch') is not None:
    s=int(n.findtext('.//string'));f=int(n.findtext('.//fret'))
    p='C D EF G A B'.index(n.findtext('pitch/step'))+int(n.findtext('pitch/alter','0'))+12*(int(n.findtext('pitch/octave'))+1)
    assert p==base[s]+f
    ties={a.get('type') for a in n.findall('tie')}
    t=pending.pop((s,p)) if 'stop' in ties else cursor
    if 'start' in ties:pending[s,p]=t
    else:result.append((t,cursor+d-t,s,f,p))
   cursor+=d
  assert cursor==(i+1)*2400
 assert not pending
 return sorted(result)
def midi(events,path):
 mf=mido.MidiFile(type=1,ticks_per_beat=600)
 meta=mf.add_track();meta.append(mido.MetaMessage('set_tempo',tempo=600000));meta.append(mido.MetaMessage('end_of_track',time=12000))
 for s in range(1,7):
  track=mf.add_track();track.append(mido.Message('program_change',channel=s-1,program=24))
  last=0
  for t,d,st,f,p in events:
   if st!=s:continue
   track.append(mido.Message('note_on',note=p,velocity=82,time=t-last,channel=s-1))
   track.append(mido.Message('note_off',note=p,time=d,channel=s-1));last=t+d
 mf.save(path)
 copy=mido.MidiFile(path);assert len(copy.tracks)==7 and abs(copy.length-12)<.002
 rows=[]
 for track in copy.tracks[1:]:
  now=0;active={}
  for msg in track:
   now+=msg.time
   if msg.type=='note_on':active[msg.note]=now
   if msg.type=='note_off':
    t=active.pop(msg.note);s=msg.channel+1
    rows.append((t,now-t,s,msg.note-base[s],msg.note))
  assert not active
 assert sorted(rows)==events
def playback(events,x,sr):
 y=np.zeros_like(x)
 for t,d,s,f,p in events:
  a=round(t*sr/1000);b=round((t+d)*sr/1000)
  z=np.arange(b-a)/sr;phi=2*np.pi*440*2**((p-69)/12)*z
  y[a:b]+=(np.sin(phi)+.3*np.sin(2*phi))*np.exp(-2*z)*np.minimum(1,z*400)*np.clip((d/1000-z)*120,0,1)
 assert max(abs(y))>0
 return np.stack([x,y/max(abs(y))*.8],1)
def main():
 root=Path('deliver');root.mkdir(exist_ok=True)
 records={}
 for src in sorted(Path('input').glob('*.wav')):
  key=src.stem;folder=root/key;folder.mkdir(exist_ok=True)
  x,sr=sf.read(src);data=json.loads(Path('pred',key+'.json').read_bytes())
  assert sr==22050 and len(x)==12*sr
  with (folder/'review.csv').open('w',encoding='utf-8-sig',newline='') as stream:
   wr=csv.writer(stream);wr.writerow(['秒','小节','拍','MIDI','弦','品','疑点'])
   for n in data['flags']:wr.writerow([n['t'],int(n['t']/2.4)+1,round(1+(n['t']*1000%2400)/600,2),n['p'],n['s'],n['f'],n['why']])
  for method in 'ABC':
   events=sorted((round(e['t']*1000),round(e['d']*1000),e['s'],e['f'],e['p']) for e in data[method])
   assert events and all(0<=f<=19 and p==base[s]+f and t+d<=12000 for t,d,s,f,p in events)
   f=folder/(method+'.musicxml');xml(events,f);assert unxml(f)==events
   midi(events,folder/(method+'.mid'))
   y=playback(events,x,sr);wav=folder/(method+'.wav');sf.write(wav,y,sr)
   z,r=sf.read(wav);assert r==sr and np.array_equal(z[:,0],x) and z.shape==y.shape and np.std(z[:,1])>.001
   poly=max(sum(t<=k<t+d for t,d,*_ in events) for k,*_ in events)
   records[key+'-'+method]=dict(notes=len(events),maxPoly=poly,strings=sorted(set(n[2] for n in events)),xml=True,midi=True,stereo=True)
 Path('roundtrip.json').write_text(json.dumps(records,indent=1))
 print('Validated',len(records),'sets')
if __name__=='__main__':main()
