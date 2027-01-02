"""Execute only selected upstream definitions from audited, byte-pinned sources."""
import numpy as np,librosa,scipy,scipy.signal,torch,ast,logging,hashlib,json,yaml
from pathlib import Path
from types import SimpleNamespace
from abc import abstractmethod
from librosa.filters import window_bandwidth,wavelet_lengths
from librosa.core.constantq import __early_downsample_count as early_downsample_count
from librosa.util import frame
import torch.nn as nn
from predict import models,forward,features
from typing import Optional,List,Tuple
tools=SimpleNamespace(FLOAT32=np.float32)
logger=logging.getLogger('reference')
def checked(f,h):
 b=Path(f).read_bytes()
 if hashlib.sha256(b).hexdigest()!=h:raise RuntimeError('unverified source')
 return b
def load():
 u=json.loads(checked('upstream.json','9d2712981a884722ee16c728c51c437adec2c327e064e96b6317c357bb69dda7'))
 p={'sources/0/constants.py': '4dab8b61240dbf3320bc4983b9a215d93254df84caf19adef3859d1390189181', 'sources/0/inference.py': 'b85aeaa13d421861378d8bd5e841d9087cecd3dc4bfd15abc1f40c1ea2b8abc9', 'sources/0/note_creation.py': '83346193f834edfc37aeadbed91a4092b574727dd2b4535e03e5ad89d2e89506', 'sources/1/base_model.py': 'c1b02583410eb8bdf0a9c3f1924f2c8511ecd6891960539355a572d21b474b68', 'sources/1/cnn_mtl.py': '5eecdffd0b3bd07a9632fa284a2c2766771119a54d9e351596a13cee6ed7e955', 'sources/1/extract_features.py': '7f0593fa897084877cbc0b8b839615864cdba577d7f5d70a9c581dbf7d4066ac'}
 names={'output_to_notes_polyphonic','constrain_frequency','get_infered_onsets','model_frames_to_time','unwrap_output','get_pitch_bends','midi_pitch_to_contour_bin'}
 scope=globals().copy()
 scope.update(AUDIO_SAMPLE_RATE=22050,ANNOTATIONS_N_SEMITONES=88,ANNOTATIONS_BASE_FREQUENCY=27.5,AUDIO_N_SAMPLES=43844,ANNOT_N_FRAMES=172,CONTOURS_BINS_PER_SEMITONE=3,FFT_HOP=256,N_FREQ_BINS_CONTOURS=264,MIDI_OFFSET=21,MAX_FREQ_IDX=87,MAGIC_ALIGNMENT_OFFSET=.0018,AUDIO_WINDOW_LENGTH=2,ANNOTATIONS_FPS=86)
 for path in ['0/note_creation','0/inference','1/base_model','1/cnn_mtl']+['amt/'+n for n in 'common waveform stft mel vqt hvqt hcqt'.split()]:
  f='sources/'+path+'.py'
  src=checked(f,u['sha256'][Path(f).name] if path.startswith('amt/') else p[f])
  tree=ast.parse(src)
  tree.body=[n for n in tree.body if isinstance(n,ast.ClassDef) and not path.startswith('0/') or isinstance(n,ast.FunctionDef) and n.name in names]
  for n in ast.walk(tree):
   if isinstance(n,(ast.Import,ast.ImportFrom)) or isinstance(n,ast.Name) and n.id in ['eval','exec','open','os','subprocess','__import__']:raise ValueError('unexpected operation')
  exec(compile(tree,f,'exec',flags=16777216),scope)
 return SimpleNamespace(**{k:scope[k] for k in names|{'cnn_mtl','HCQT','MelSpec'}})
def diagnostic():
 ref=load();_,w=models()
 cfg=yaml.safe_load(Path('sources/1/cnn_mtl_config.yaml').read_bytes())
 net=ref.cnn_mtl(cfg);net.load_state_dict(w,strict=True);net.eval()
 mel=ref.MelSpec(sample_rate=22050,hop_length=512,n_mels=256,n_fft=2048,decibels=True)
 hc=ref.HCQT(sample_rate=22050,hop_length=512,bins_per_octave=36,n_bins=144,harmonics=[.5,1,2,3,4,5],fmin=librosa.note_to_hz('E2'),decibels=True)
 result={}
 t=np.arange(44100)/22050
 for label,x in [('noise',np.random.default_rng(88).normal(0,.04,len(t))),('open',np.sin(2*np.pi*82.40689*t)*np.exp(-t*2))]:
  x=x.astype('float32')
  ours=features(x);actual={};metrics={}
  for k,v in [('hcqt',hc.process_audio(x)),('mel',mel.process_audio(x))]:
   # Upstream framify convention: zero pad 9 frames on each side.
   actual[k]=torch.tensor(np.lib.stride_tricks.sliding_window_view(np.pad(v,((0,0),(0,0),(9,9))),19,axis=2).transpose(2,0,1,3).copy(),dtype=torch.float32)
   metrics[k]=float(abs(actual[k]-ours[k]).max())
  with torch.inference_mode():
   a=net(actual)['tab_logits'].reshape(-1,6,21).softmax(-1)
   b=forward(ours,w)
   same=forward(actual,w)
  metrics.update(frames=len(a),disagree=int((a.argmax(2)!=b.argmax(2)).sum()),maxDelta=float(abs(a-b).max()),sameInputDelta=float(abs(a-same).max()),silence=int((a.argmax(-1)==20).sum()),openLowE=int((a[:,0].argmax(-1)==0).sum()))
  result[label]=metrics
 print(result)
 Path('diagnostic.json').write_text(json.dumps(result,indent=1))
if __name__=='__main__':diagnostic()
