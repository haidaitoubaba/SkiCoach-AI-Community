"""Prepare a 30 fps working copy. Coordinates belong to this copy, never to the rotating source."""
from pathlib import Path
import json,hashlib,subprocess,sys,os
import cv2 as cv,numpy as np,imageio_ffmpeg
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import median_filter,gaussian_filter1d
E=Path(__file__).resolve().parent
ff=imageio_ffmpeg.get_ffmpeg_exe()
def save(file,data):file.write_text(json.dumps(data,ensure_ascii=False,indent=2,allow_nan=False))
def digest(file):
 with file.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def scan(source,w):
 w.mkdir(parents=True,exist_ok=False)
 subprocess.run([ff,'-v','error','-i',str(source),'-map','0:v:0','-map','0:a:0?','-vf',"fps=30,scale=w='min(1920,iw)':h='min(1920,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2,setsar=1",'-c:v','libx264','-crf','18','-preset','veryfast','-pix_fmt','yuv420p','-g','15','-c:a','aac','-movflags','+faststart',str(w/'Ski-Review.mp4')],check=True)
 v=cv.VideoCapture(str(w/'Ski-Review.mp4'))
 W,H,n=[int(v.get(x)) for x in (3,4,7)]
 if not n:raise ValueError('No frames')
 save(w/'source.json',dict(name=source.name,sha256=digest(source),width=W,height=H,n=n,fps=30))
 print(W,H,n,flush=True)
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
 if i!=n:raise ValueError((i,n))
def sheet(path,imgs,cols):
 a=imgs[:]
 while len(a)%cols:a.append(np.zeros_like(a[0]))
 cv.imwrite(str(path),np.vstack([np.hstack(a[i:i+cols]) for i in range(0,len(a),cols)]))
def estimate(w, progress=None, retry=False):
 os.environ.setdefault('MPLCONFIGDIR',str(w/'mpl'))
 import mediapipe as mp
 V=mp.tasks.vision
 opts=V.PoseLandmarkerOptions(base_options=mp.tasks.BaseOptions(model_asset_path=str(E/'pose.task')),min_pose_detection_confidence=.25,min_pose_presence_confidence=.25)
 n=json.loads((w/'source.json').read_text())['n']
 track=json.loads((w/'track.json').read_text());a=np.array(track['anchors'],float)
 if a[0,0]!=0 or a[-1,0]!=n-1 or min(a[:,3])<=0:raise ValueError('Anchors must span all frames with positive height')
 xy=PchipInterpolator(a[:,0],a[:,1:])(np.arange(n))
 v=cv.VideoCapture(str(w/'Ski-Review.mp4'));raw=[];photos=w/'poses';photos.mkdir(exist_ok=True)
 with V.PoseLandmarker.create_from_options(opts) as detector:
  for i,(x,y,h) in enumerate(xy):
   ok,b=v.read()
   if not ok:raise ValueError(i)
   z=168/h
   r=cv.warpAffine(b,np.float32([[z,0,160-x*z],[0,z,148-y*z]]),(320,320))
   cv.imwrite(str(photos/f'{i}.jpg'),r)
   def infer(pic):
    l=detector.detect(mp.Image(image_format=mp.ImageFormat.SRGB,data=cv.cvtColor(pic,cv.COLOR_BGR2RGB))).pose_landmarks
    return np.array([[l[0][j].x*320,l[0][j].y*320,l[0][j].visibility] for j in [0,11,12,13,14,15,16,23,24,25,26,27,28]]) if l else np.zeros((13,3))
   pts=infer(r)
   if retry and not usable(pts[None])[0]:
    for scale in (1.24,.83):
     alt=infer(cv.warpAffine(b,np.float32([[z*scale,0,160-x*z*scale],[0,z*scale,148-y*z*scale]]),(320,320)))
     alt[:,:2]=(alt[:,:2]-[160,148])/scale+[160,148]
     if usable(alt[None])[0]:
      pts=alt
      break
   raw.append(pts)
   if progress and i%15==0:progress(i/n)
   if i%200==0:print(i,n,flush=True)
 np.savez(w/'raw.npz',track=xy,points=raw)
 smooth(w)
def usable(p):
 return (p[:,0,2]>.4)&(abs(p[:,0,1]-85)<60)&(abs(p[:,11:13,1].mean(1)-215)<50)&(abs(p[:,7:9,0].mean(1)-160)<65)
def smooth(w):
 f=np.load(w/'raw.npz');p=f['points'];xy=f['track']
 good=usable(p)
 for a,b in json.loads((w/'track.json').read_text()).get('exclude',[]):good[a:b]=False
 if not good.any():raise ValueError('No usable poses. Recheck subject and crop.')
 q=p[:,:,:2].copy()
 for j in range(1,13,2):
  r=q[:,j:j+2];ii=r[:,0,0]>r[:,1,0];r[ii]=r[ii,::-1]
 for v in q.reshape(len(q),-1).T:v[:]=np.interp(np.arange(len(v)),np.flatnonzero(good),v[good])
 q=gaussian_filter1d(median_filter(q,(5,1,1)),1.6,axis=0)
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
  if i%10==0 or i==len(q)-1:
   pic=cv.imread(str(w/'poses'/f'{i}.jpg'))
   for j,k in [(1,2),(1,3),(3,5),(2,4),(4,6),(1,7),(2,8),(7,8),(7,9),(9,11),(8,10),(10,12)]:
    cv.line(pic,tuple(r[j].astype(int)),tuple(r[k].astype(int)),(0,255,240) if good[i] else (0,80,240),2)
   pic=cv.resize(pic,(192,192));cv.putText(pic,str(i),(2,20),0,.55,(0,0,255),2);page.append(pic)
   if len(page)==42 or i==len(q)-1:sheet(w/f'qa-{i:06}.jpg',page,7);page=[]
 data=np.array(data).round(2)
 np.save(w/'data.npy',data)
 np.savetxt(w/'metrics.csv',np.c_[np.arange(len(data)),data[:,29:]],delimiter=',',header='frame,torso,legs,lean,shoulder,kneeL,kneeR,hipL,hipR,valid',fmt='%.2f',comments='')
 print('poses',good.sum(),'of',len(q))
if __name__=='__main__':
 cmd=sys.argv[1];w=Path(sys.argv[2]).resolve()
 if cmd=='scan':scan(Path(sys.argv[3]).resolve(),w)
 elif cmd=='estimate':estimate(w)
 elif cmd=='smooth':smooth(w)
 else:raise ValueError('Unknown tracking operation')
