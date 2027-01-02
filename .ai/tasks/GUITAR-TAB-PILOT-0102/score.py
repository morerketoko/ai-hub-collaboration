"""Run only after all predictions are closed. Scores use seconds and MIDI semitones."""
from pathlib import Path
import numpy as np,json,hashlib
from scipy.optimize import linear_sum_assignment
def match(x,y,kind):
 a=np.full((len(x),len(y)),1e5)
 for i,n in enumerate(x):
  for j,p in enumerate(y):
   dt=abs(n['t']-p['t'])
   ok=(n['s'],n['f'])==(p['s'],p['f']) if kind=='tab' else abs(n['p']-p['p'])<=.5
   if ok and dt<=.05000001:a[i,j]=dt+(.000001 if n.get('s')!=p.get('s') else 0)
 return [(int(i),int(j)) for i,j in zip(*linear_sum_assignment(a)) if a[i,j]<1]
def ratio(n,d):return round(n/d,5) if d else None
def evaluate(x,y,flags):
 pairs=match(x,y,'note');tab=match(x,y,'tab')
 left={i for i,j in pairs};right={j for i,j in pairs}
 missing=[n for i,n in enumerate(x) if i not in left]
 extra=[n for i,n in enumerate(y) if i not in right]
 alt=[y[j] for i,j in pairs if x[i]['s']!=y[j]['s']]
 errors=missing+extra+alt;covered=len(match(errors,flags,'note'))
 conflicts=sum(a['s']==b['s'] and min(a['t']+a['d'],b['t']+b['d'])>max(a['t'],b['t'])+.0001 for i,a in enumerate(y) for b in y[:i])
 r=dict(ref=len(x),pred=len(y),hits=len(pairs),tabHits=len(tab),noteF1=ratio(2*len(pairs),len(x)+len(y)),tabF1=ratio(2*len(tab),len(x)+len(y)),
     missed=len(missing),extra=len(extra),otherString=len(alt),conflicts=conflicts,
     durationMAEms=ratio(sum(abs(x[i]['d']-y[j]['d'])*1000 for i,j in pairs),len(pairs)),
     bassRef=sum(n['p']<52 for n in x),bassMiss=sum(n['p']<52 for n in missing),
     errors=len(errors),covered=covered,flags=len(flags),falseAlerts=len(flags)-covered,coverage=ratio(covered,len(errors)))
 for tech in ('bend','slide','vibrato'):
  idx=[i for i,n in enumerate(x) if n['tech']==tech]
  r[tech+'Count']=len(idx);r[tech+'OnsetHits']=len(set(idx)&left)
 return r
def main():
 seal=json.loads(Path('sealed/seal.json').read_bytes())
 for p,h in seal.items():assert hashlib.sha256(Path(p).read_bytes()).hexdigest()==h
 truth=json.loads(Path('sealed/truth.json').read_bytes())
 table={};group={}
 for path in sorted(Path('pred').glob('*.json')):
  k=path.stem;d=json.loads(path.read_bytes());tr=truth.get(k,truth['71cf'])
  if k not in truth:assert k in ('direct','separated')
  table[k]={}
  for method in 'ABC':
   r=evaluate(tr['events'],d[method],d['flags'] if method=='C' else [])
   if method!='C':
    for col in ('covered','flags','falseAlerts','coverage'):r.pop(col)
   r.update(seconds=d['seconds'][method])
   table[k][method]=r
   if k in truth:group.setdefault(tr['group'],{}).setdefault(method,[]).append(r)
 assert set(table)==set(truth)|{'direct','separated'}
 summary={}
 for g,alg in group.items():
  summary[g]={}
  for m,rows in alg.items():
   vals={key:[r[key] for r in rows if r[key]!=None] for key in rows[0]}
   summary[g][m]=dict(samples=len(rows),means={k:ratio(sum(v),len(v)) for k,v in vals.items()},totals={k:sum(v) for k,v in vals.items() if k not in ('noteF1','tabF1','coverage','durationMAEms')})
 metrics=dict(groups=summary,bySample=table,classes={k:[x['group'],x['tone']] for k,x in truth.items()},techniqueLabels=None,continuousPitchScore=None,humanReviewSeconds=None)
 Path('metrics.json').write_text(json.dumps(metrics,indent=1))
 for g,al in summary.items():
  for m,r in al.items():print(g,m,r['means']['noteF1'],r['means']['tabF1'])
if __name__=='__main__':main()
