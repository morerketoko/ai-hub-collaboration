"""Fixed metrics and review policy; test labels opened only by the one-shot scorer."""
from pathlib import Path
import sys,json,hashlib,numpy as np
from scipy.optimize import linear_sum_assignment
from score import match,ratio
def digest(f):return hashlib.sha256(Path(f).read_bytes()).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def alerts(y):
 out=[]
 for j,q in enumerate(y):
  causes=[]
  if q['conf']<.46:causes.append('low acoustic score')
  if q.get('rankConfidence',1)<.54:causes.append('multiple positions')
  if q.get('tech'):causes.append(q['tech'])
  if q['d']>1.3:causes.append('sustain')
  if j and q['t']-y[j-1]['t']<.22 and abs(q['f']-y[j-1]['f'])>4:causes.append('shift')
  if causes:out.append((j,causes))
 return out
def f1(n,a,b):return ratio(2*n,a+b)
def evaluate(x,y):
 a=len(x);b=len(y);pairs=match(x,y,'note');tab=match(x,y,'tab')
 left={i for i,j in pairs};right={j for i,j in pairs}
 missing=[n for i,n in enumerate(x) if i not in left]
 extra={j for j in range(b) if j not in right}
 wrong={j for i,j in pairs if x[i]['s']!=y[j]['s']}
 n=len(pairs);r=dict(ref=a,pred=b,hits=n,strictHits=len(tab),precision=ratio(n,b),recall=ratio(n,a),
  F1=f1(n,a,b),strictF1=f1(len(tab),a,b),miss=a-n,extra=b-n,otherString=len(wrong),
  MAEms=ratio(1000*sum(abs(x[i]['d']-y[j]['d']) for i,j in pairs),n))
 tol=lambda p,q:abs(p['t']-q['t'])<=.05000001 and abs(p['p']-q['p'])<=.5
 def best(rule):
  if not b:return 0
  m=np.array([[int(tol(p,q) and rule(p,q)) for q in y] for p in x])
  return int(m[linear_sum_assignment(-m)].sum())
 r['offsetF1']=f1(best(lambda p,q:abs(p['t']+p['d']-q['t']-q['d'])<=max(.05,.2*p['d'])),a,b)
 r['top3Hits']=best(lambda p,q:[p['s'],p['f']] in q.get('top',[[q['s'],q['f']]]))
 r['top3Recall']=ratio(r['top3Hits'],a)
 r['uncertain']=sum(q.get('rankConfidence',1)<.54 for q in y)
 for key,rule in [('bass',lambda p:p['p']<52),('mid',lambda p:52<=p['p']<64),
                  ('long',lambda p:p['d']>=.75),('short',lambda p:p['d']<.25),
                  ('poly',lambda p:any(z is not p and min(z['t']+z['d'],p['t']+p['d'])>max(z['t'],p['t'])+.01 for z in x)),
                  ('unison',lambda p:any(z is not p and z['p']==p['p'] and abs(z['t']-p['t'])<.005 for z in x))]:
  r[key+'Ref']=sum(rule(p) for p in x);r[key+'Miss']=sum(rule(p) for p in missing)
 r['bassExtra']=sum(y[j]['p']<52 for j in extra)
 r['midExtra']=sum(52<=y[j]['p']<64 for j in extra)
 spans=[];conflicts=0;bad=0
 for q in y:
  active=[z for z in y if z['t']<=q['t']<z['t']+z['d']-.00001]
  f=[z['f'] for z in active if z['f']]
  spans.append(max(f)-min(f) if f else 0)
  conflicts+=int(len({z['s'] for z in active})!=len(active))
  bad+=int(len(set(f))>4 or spans[-1]>4)
 r.update(conflictFrames=conflicts,spanViolations=bad,maxSpan=max(spans,default=0),legal=sum(q['p']==[0,64,59,55,50,45,40][q['s']]+q['f'] and 0<=q['f']<=19 for q in y))
 for tech in ['bend','slide','vibrato']:
  k=sum(p['tech']==tech for p in x);v=sum(p.get('tech')==tech for p in y)
  hit=sum(x[i]['tech']==tech and y[j].get('tech')==tech for i,j in pairs)
  r.update({tech+'Ref':k,tech+'Pred':v,tech+'Hit':hit,tech+'F1':f1(hit,k,v)})
 cents=[]
 for i,j in pairs:
  p,q=x[i],y[j]
  if p['tech']=='plain' or 'curve' not in q:continue
  t=p['t']+np.arange(len(p['pitch10ms']))*.01
  u=q['t']+np.arange(len(q['curve']))*220/22050
  use=(t>=u[0])&(t<=u[-1])
  cents.extend(100*np.abs(np.array(p['pitch10ms'])[use]-np.interp(t[use],u,q['curve'])))
 r['curveFrames']=len(cents);r['curveMAEcents']=ratio(float(sum(cents)),len(cents))
 flagged={i for i,c in alerts(y)};matched=len(flagged&(extra|wrong))
 r.update(flags=len(flagged),falseAlerts=len(flagged)-matched,errors=len(extra|wrong)+len(missing),flagHits=matched)
 r['coverage']=ratio(matched,r['errors'])
 return r
def main(root):
 test=root=='test'
 if test:
  for fn,h in {**read('freeze.json'),**read('test/seal.json')}.items():assert digest(fn)==h,fn
  with open('test/scoring.started','x') as fp:fp.write(digest('freeze.json'))
 cases=read(root+('/sealed/labels.json' if test else '/labels.json'))
 table={};summary={}
 for k,sample in cases.items():
  result=read(root+'/pred/'+k+'.json');x=sample['events']
  rows={}
  for method,y in result['notes'].items():
   r=evaluate(x,y)
   if method=='B0':
    for name in ['bend','slide','vibrato']:
     for attr in ('F1','Hit','Pred'):r[name+attr]=None
   if method=='selected':
    assert not r['spanViolations'] and not r['conflictFrames'] and r['legal']==len(y)
   rows[method]=r
   summary.setdefault(sample['group'],{}).setdefault(method,[]).append(r)
  table[k]=dict(group=sample['group'],tone=sample['tone'],difficulty=sample.get('difficulty'),methods=rows,
   seconds=result['allSeconds'],discarded=len(result['candidates']['selected'])-len(result['notes']['selected']))
 for g,group in summary.items():
  for m,rows in group.items():
   a={k:[r[k] for r in rows if r[k]!=None] for k in rows[0]}
   group[m]=dict(samples=len(rows),means={k:ratio(sum(v),len(v)) for k,v in a.items()},
    totals={k:sum(v) for k,v in a.items() if v and all(type(i) is int for i in v)})
   if m in ['A0','Official','selected']:print(g,m,[group[m]['means'][key] for key in ['F1','strictF1','top3Recall','MAEms']])
 Path(root+'/metrics.json').write_bytes(json.dumps(dict(groups=summary,bySample=table),indent=1,allow_nan=False).encode())
if __name__=='__main__':main(sys.argv[1])
