"""Prepare a 30 fps working copy. Coordinates belong to this copy, never to the rotating source."""
from pathlib import Path
import json,hashlib,sys,os,zipfile
import analysis_control
from contextlib import nullcontext, ExitStack
import cv2 as cv,numpy as np,imageio_ffmpeg
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import median_filter,gaussian_filter1d
E=Path(__file__).resolve().parent
ff=imageio_ffmpeg.get_ffmpeg_exe()
def save(file,data):file.write_text(json.dumps(data,ensure_ascii=False,indent=2,allow_nan=False))
def digest(file):
 with file.open('rb') as f:
  checksum=hashlib.sha256()
  while chunk:=f.read(4*1024*1024):
   analysis_control.checkpoint()
   checksum.update(chunk)
  return checksum.hexdigest()
def scan(source,w,*,diagnostics=True,window=None):
 from source_range import validate,transcode
 window=validate(window)
 if diagnostics and window:
  raise ValueError('Excerpts are available in automatic analysis only')
 w.mkdir(parents=True,exist_ok=False)
 start,count,holds=transcode(ff,source,w,window,diagnostics)
 v=cv.VideoCapture(str(w/'Ski-Review.mp4'))
 W,H,n=[int(v.get(x)) for x in (3,4,7)]
 if window and (n<30 or not window[1]-3<=start+n<=window[1]):
  v.release()
  raise ValueError('Excerpt is outside the available video. Adjust the start and end.')
 if count is not None and n!=count:
  v.release()
  raise ValueError('Cannot match picture timestamps')
 if not n:
  v.release()
  raise ValueError('No frames')
 meta=dict(name=source.name,sha256=digest(source),width=W,height=H,n=n,fps=30)
 if window or start:meta['sourceRange']=[start,start+n]
 if holds:meta['holds']=holds
 save(w/'source.json',meta)
 print(W,H,n,flush=True)
 if not diagnostics:
  # The automatic locator checks each decoded frame on its own pass.
  v.release()
  return
 i=0;page=[]
 while True:
  ok,b=v.read()
  if not ok:break
  if i%15==0 or i==n-1:
   z=min(360/W,360/H);r=cv.resize(b,(round(W*z),round(H*z)),interpolation=cv.INTER_AREA)
   for x in range(0,W,200):cv.line(r,(round(x*z),0),(round(x*z),r.shape[0]),(215,140,70))
   for y in range(0,H,200):cv.line(r,(0,round(y*z)),(r.shape[1],round(y*z)),(215,140,70))
   cv.putText(r,str(i),(2,20),0,.6,(10,40,240),2);page.append(r)
   if len(page)==20 or i==n-1:
    sheet(w/f'scan-{i:06}.jpg',page,5);page=[]
  i+=1
 v.release()
 if i!=n:raise ValueError((i,n))
def sheet(path,imgs,cols):
 a=imgs[:]
 while len(a)%cols:a.append(np.zeros_like(a[0]))
 cv.imwrite(str(path),np.vstack([np.hstack(a[i:i+cols]) for i in range(0,len(a),cols)]))
def focus_info(w,custom=''):
 path=w/'track.json'
 if path.is_file():
  config=json.loads(path.read_text())
  if config.get('automatic') and config.get('focus'):
   focus=config['focus']
   if custom.strip():
    from turn_windows import bounds
    for a,b in bounds(custom):
     if a<focus['start'] or b>focus['end']:
      raise ValueError('手动标记超出可确认人物的区段。请重新选人或只标记同一段。 / Mark turns inside one continuous tracked section or select the skier again.')
   return {'focus':focus}
 return {}


def automatic_pose(points):
 from turn_windows import visible_endpoints
 return usable(points) & visible_endpoints(points[:,:,2]) & np.isfinite(points).all(axis=(1,2))


def estimate(w, progress=None, retry=False, *, diagnostics=True):
 os.environ.setdefault('MPLCONFIGDIR',str(w/'mpl'))
 import mediapipe as mp
 V=mp.tasks.vision
 opts=V.PoseLandmarkerOptions(base_options=mp.tasks.BaseOptions(model_asset_path=str(E/'pose.task')),min_pose_detection_confidence=.25,min_pose_presence_confidence=.25)
 n=json.loads((w/'source.json').read_text())['n']
 track=json.loads((w/'track.json').read_text());a=np.array(track['anchors'],float)
 if a[0,0]!=0 or a[-1,0]!=n-1 or min(a[:,3])<=0:raise ValueError('Anchors must span all frames with positive height')
 automatic=track.get('automatic',False)
 import pose_guard as guard
 from continuity import ContinuityCheck
 picture=ContinuityCheck()
 guide=guard.Guide()
 seed=track.get('seed')
 gaps=np.zeros(n,dtype=bool)
 for start,stop in track.get('proposal_gaps',[]):gaps[start:stop]=True
 excluded=np.zeros(n,dtype=bool)
 if automatic:
  for key in ('exclude','crossings'):
   for start,stop in track.get(key,[]):excluded[start:stop]=True
 xy=PchipInterpolator(a[:,0],a[:,1:])(np.arange(n))
 v=cv.VideoCapture(str(w/'Ski-Review.mp4'));raw=[];photos=w/'poses';photos.mkdir(exist_ok=True)
 # The automatic UI only needs a few side-on crops after inference.
 # Keep equivalent JPEG bytes in one temporary file instead of thousands.
 storage=nullcontext() if diagnostics else zipfile.ZipFile(photos/'crops.zip','x')
 with ExitStack() as stack:
  stack.callback(v.release)
  archive=stack.enter_context(storage)
  detector=stack.enter_context(V.PoseLandmarker.create_from_options(opts))
  def infer(pic):
   l=detector.detect(mp.Image(image_format=mp.ImageFormat.SRGB,data=cv.cvtColor(pic,cv.COLOR_BGR2RGB))).pose_landmarks
   return np.array([[l[0][j].x*320,l[0][j].y*320,l[0][j].visibility] for j in [0,11,12,13,14,15,16,23,24,25,26,27,28]]) if l else np.zeros((13,3))
  for i,anchor in enumerate(xy):
   analysis_control.checkpoint()
   ok,b=v.read()
   if not ok:raise ValueError(i)
   if (i and excluded[i-1]) or (seed and i==seed[0]):
    guide=guard.Guide()
   if excluded[i]:
    r,pts=guard.crop(b,anchor),np.zeros((13,3))
   elif automatic and retry:
    xy[i],pts,r=guard.sample(guide,b,i,anchor,gaps[i],infer,automatic_pose)
    if guide.at==i:picture.add(b,i,guard.body(pts,xy[i]))
   else:
    r=guard.crop(b,anchor)
    pts=infer(r)
    if retry and not usable(pts[None])[0]:
     for scale in (1.24,.83):
      alt=infer(guard.crop(b,anchor*[1,1,1/scale]))
      alt[:,:2]=(alt[:,:2]-[160,148])/scale+[160,148]
      if usable(alt[None])[0]:
       pts=alt
       break
   if archive is None:
    if not cv.imwrite(str(photos/f'{i}.jpg'),r):raise OSError('Could not write crop')
   else:
    ok,buf=cv.imencode('.jpg',r)
    if not ok:raise OSError('Could not encode crop')
    archive.writestr(f'{i}.jpg',buf.tobytes())
   raw.append(pts)
   if progress and i%15==0:progress(i/n)
   if i%200==0:print(i,n,flush=True)
 changes=list(picture.cuts())
 if automatic and (changes or 'changes' in track):
  track['changes']=changes
  save(w/'track.json',track)
 np.savez(w/'raw.npz',track=xy,points=raw)
 smooth(w,diagnostics=diagnostics)
def usable(p):
 return (p[:,0,2]>.4)&(abs(p[:,0,1]-85)<60)&(abs(p[:,11:13,1].mean(1)-215)<50)&(abs(p[:,7:9,0].mean(1)-160)<65)
def smooth(w,*,diagnostics=True):
 f=np.load(w/'raw.npz');p=f['points'];xy=f['track']
 config=json.loads((w/'track.json').read_text())
 # Evidence rejected on either endpoint must not influence the smoothing
 # of neighbouring lean values. Preserve the reviewed archive workflow.
 good=automatic_pose(p) if config.get('automatic') else usable(p)
 for a,b in config.get('exclude',[]):good[a:b]=False
 guided='proposal_gaps' in config and config.get('automatic')
 if guided:
  import pose_guard as guard
  meta=json.loads((w/'source.json').read_text())
  good &= guard.in_frame(p[:,:,:2],xy,meta['width'],meta['height'])
  from continuity import restrict
  crossing=config.get('crossings',[])
  for a,b in crossing:good[a:b]=False
  good=guard.supported(good)
  first=guard.chosen_frame(good,p,xy,config['seed']) if config.get('seed') is not None else None
  good,focus=restrict(good,p,xy,crossing,first,config.get("changes",()))
  if focus or 'focus' in config:
   if focus:config['focus']=focus
   else:config.pop('focus')
   save(w/'track.json',config)
 if not good.any():raise ValueError('未识别到连续的全身画面，请换个角度或重新选人 / No usable poses. Recheck subject and crop.')
 q=p[:,:,:2].copy()
 for j in range(1,13,2):
  r=q[:,j:j+2];ii=r[:,0,0]>r[:,1,0];r[ii]=r[ii,::-1]
 if guided:
  # Smooth body-relative vectors in frame pixels. Changing crop origins
  # and zoom must not drag an overlay or bend an otherwise stable pose.
  centre=q[:,[1,2,7,8,11,12]].mean(axis=1,keepdims=True)
  centre[~good]=[160,148]
  scale=xy[:,None,2:]/168
  q=(q-centre)*scale
 for v in q.reshape(len(q),-1).T:v[:]=np.interp(np.arange(len(v)),np.flatnonzero(good),v[good])
 q=gaussian_filter1d(median_filter(q,(5,1,1)),1.6,axis=0)
 if guided:
  q=q/scale+centre
  good &= guard.in_frame(q,xy,meta['width'],meta['height'])
  good=guard.supported(good)
  if not good.any():raise ValueError('画面裁切过多 / Too much of the body is out of frame.')
 def angle(a,b,c):
  x,y=a-b,c-b
  return np.degrees(np.arccos(np.clip(x@y/(np.linalg.norm(x)*np.linalg.norm(y)+1e-6),-1,1)))
 def tilt(v):return np.degrees(np.arctan2(v[0],-v[1]))
 data=[];page=[]
 for i,r in enumerate(q):
  a,b,d=[r[j:j+2].mean(0) for j in [1,7,11]]
  m=[tilt(a-b),tilt(b-d),tilt(a-d),tilt([r[2,1]-r[1,1],r[1,0]-r[2,0]])]
  m+=[angle(r[j],r[j+2],r[j+4]) for j in (7,8)]+[angle(r[j],r[j+6],r[j+8]) for j in (1,2)]
  data.append([*xy[i],*r.flatten(),*m,int(good[i])])
  if diagnostics and (i%10==0 or i==len(q)-1):
   pic=cv.imread(str(w/'poses'/f'{i}.jpg'))
   for j,k in [(1,2),(1,3),(3,5),(2,4),(4,6),(1,7),(2,8),(7,8),(7,9),(9,11),(8,10),(10,12)]:
    cv.line(pic,tuple(r[j].astype(int)),tuple(r[k].astype(int)),(0,255,240) if good[i] else (0,80,240),2)
   pic=cv.resize(pic,(192,192));cv.putText(pic,str(i),(2,20),0,.55,(0,0,255),2);page.append(pic)
   if len(page)==42 or i==len(q)-1:sheet(w/f'qa-{i:06}.jpg',page,7);page=[]
 data=np.array(data).round(2)
 np.save(w/'data.npy',data)
 if diagnostics:np.savetxt(w/'metrics.csv',np.c_[np.arange(len(data)),data[:,29:]],delimiter=',',header='frame,torso,legs,lean,shoulder,kneeL,kneeR,hipL,hipR,valid',fmt='%.2f',comments='')
 print('poses',good.sum(),'of',len(q))
if __name__=='__main__':
 cmd=sys.argv[1];w=Path(sys.argv[2]).resolve()
 if cmd=='scan':scan(Path(sys.argv[3]).resolve(),w)
 elif cmd=='estimate':estimate(w)
 elif cmd=='smooth':smooth(w)
 else:raise ValueError('Unknown tracking operation')
