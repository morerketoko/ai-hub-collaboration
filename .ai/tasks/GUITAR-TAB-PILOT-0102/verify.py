"""Independent checks, run after scoring. No model selection."""
from pathlib import Path
from importlib import metadata
import json,hashlib
import numpy as np
from score import match
from predict import models,forward,BASE
import torch
from torch import nn
import yaml
def independent(w):
 def load(m,prefix):
  m.load_state_dict({k[len(prefix):]:v for k,v in w.items() if k.startswith(prefix)},strict=True)
  return m.eval()
 class Block(nn.Module):
  def __init__(self,a,b):
   super().__init__()
   self.branches=nn.ModuleList()
   for kernel in [(3,3),(5,5),(1,9)]:
    layers=[]
    for i in [a,b]:layers.extend([nn.Conv2d(i,b,kernel,padding=(kernel[0]//2,kernel[1]//2)),nn.BatchNorm2d(b),nn.ReLU()])
    self.branches.append(nn.Sequential(*layers))
   self.fusion=nn.Sequential(nn.Conv2d(3*b,b,1),nn.BatchNorm2d(b),nn.ReLU())
   self.se=nn.Module()
   self.se.fc=nn.Sequential(nn.Linear(b,b//16,bias=False),nn.ReLU(),nn.Linear(b//16,b,bias=False),nn.Sigmoid())
  def forward(self,x):
   y=self.fusion(torch.cat([b(x) for b in self.branches],1))
   return nn.MaxPool2d(2)(y*self.se.fc(nn.AdaptiveAvgPool2d(1)(y).flatten(1))[:,:,None,None])
 batch={};features=[]
 torch.manual_seed(1234)
 for k,c,h in [('hcqt',6,144),('mel',1,256)]:
  batch[k]=torch.rand(3,c,h,19)
  backbone=load(nn.Sequential(Block(c,32),Block(32,64),Block(64,128)),'feature_branches.'+k+'.')
  features.append(load(nn.Linear(h*32,256),'projections.'+k+'.')(backbone(batch[k]).flatten(1)))
 z=torch.cat(features,1)
 def head(name,inp,out,hidden):
  return load(nn.Sequential(nn.Linear(inp.shape[1],hidden),nn.ReLU(),nn.Dropout(.25),nn.Linear(hidden,out)),'heads.'+name+'.')(inp)
 joint=torch.cat([z,head('multipitch',z,49,256).sigmoid(),head('hand_position',z,5,128).softmax(1),
                  head('string_activity',z,6,64).sigmoid(),head('pitch_class',z,12,128).sigmoid()],1)
 ref=head('tablature',joint,126,256).reshape(3,6,21).softmax(-1)
 return float((ref-forward(batch,w)).abs().max())
def main():
 cfg=yaml.safe_load(Path('sources/1/cnn_mtl_config.yaml').read_bytes())
 assert cfg['instrument']['silence_class']==20 and cfg['instrument']['tuning']==BASE[:0:-1]
 assert cfg['data']['framify_window_size']==19 and cfg['data']['hop_length']==512
 _,w=models()
 with torch.inference_mode():err=independent(w)
 assert err<1e-5
 q=dict(t=0,p=64,s=1,f=0)
 assert len(match([q,q],[q],'note'))==1
 assert match([q],[dict(q,t=.05,p=64.5)],'note') and not match([q],[dict(q,t=.0501)],'note')
 assert not match([q],[dict(q,s=2,f=5)],'tab')
 table=json.loads(Path('metrics.json').read_bytes())['bySample']
 changes={};tested=0
 for k,d in table.items():
  x=json.loads(Path('pred/'+k+'.json').read_bytes())
  raw=np.load('raw/'+k+'.npz',allow_pickle=False)
  y=raw['Bprob'];assert y.shape==(517,6,21) and np.allclose(y.sum(-1),1,atol=1e-5)
  assert 0<=raw['Atime'][0]<.01 and np.diff(raw['Atime']).min()>0
  for n in x['B']:
   i=round(n['t']*22050/512);s=6-n['s'];assert n['p']==BASE[6-s]+n['f'] and n['f']<20
   assert n['f'] in y[max(0,i-1):i+2,s].argmax(-1)
   tested+=1
  changes[k]=x['C']!=x['A']
  for m,r in d.items():
   assert r['missed']+r['hits']==r['ref'] and r['extra']+r['hits']==r['pred']
   assert r['noteF1']==round(2*r['hits']/(r['ref']+r['pred']),5)
 export=json.loads(Path('roundtrip.json').read_bytes())
 assert len(export)==21 and all(r['notes']==table[n[:-2]][n[-1]]['pred'] for n,r in export.items())
 assert all(export[k+'-C']['maxPoly']>1 for k in ('143e','51d8','ec12'))
 check=dict(modularVsFunctionalMaxError=err,checkedBEvents=tested,changed=changes,roundTrips=len(export),matchingEdges=True)
 Path('checks.json').write_text(json.dumps(check,indent=2))
 print(check)
if __name__=='__main__':main()
