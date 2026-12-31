"""Conservative projected geometry for comparisons without a human review."""
import json
import zipfile
from pathlib import Path
from tempfile import TemporaryDirectory
from contextlib import nullcontext

import cv2
import numpy as np
from scipy.ndimage import median_filter

import camera
import trajectory


def intervals(mask, start, minimum=4):
    changes = np.flatnonzero(np.diff(np.r_[0, mask, 0])).reshape(-1,2)
    return [[int(a+start),int(b+start)] for a,b in changes if b-a>=minimum]


def ski_line(image, ankles):
    """Look for long edges near both boots. Never use a default horizontal line."""
    x,y=ankles.mean(axis=0)
    region=image[max(0,int(y)-12):int(y)+40]
    if not region.size:
        return None
    edges=cv2.Canny(cv2.GaussianBlur(region,(3,3),0),35,100)
    lines=cv2.HoughLinesP(edges,1,np.pi/180,18,minLineLength=32,maxLineGap=10)
    slopes=[]
    if lines is not None:
        for u,v,s,w in lines.reshape(-1,4).tolist():
            if s-u<30 or abs(w-v)>.4*(s-u) or u>x+28 or s<x-28:
                continue
            slope=(w-v)/(s-u)
            if 8 <= v+slope*(x-u) <= 44:
                slopes.append(slope)
    if not slopes or np.std(slopes)>.13:
        return None
    return float(np.median(slopes))


def classify(t, data, vis, photos):
    a,b=t['edges'][0],t['edges'][-1]
    p=data[a:b,3:29].reshape(-1,13,2)
    valid=data[a:b,37].astype(bool)
    confidence=vis[a:b]
    # Screen ordering can change. Require both endpoints in each anatomical pair.
    lower=(confidence[:,7:13].min(axis=1)>.35)&valid
    upper=(confidence[:,1:3].min(axis=1)>.45)&valid
    widths=median_filter(np.linalg.norm(p[:,2]-p[:,1],axis=1),7)
    hips=median_filter(np.linalg.norm(p[:,8]-p[:,7],axis=1),7)
    usable=lower&upper
    front: np.ndarray = np.zeros(len(p),bool)
    profile=front.copy()
    if usable.sum()>=12:
        wide=np.percentile(widths[usable],90)
        broad=np.percentile(hips[usable],90)
        # A compact crop is normalized to a 168-pixel skier. Reject unchanging
        # profiles and mixed views rather than interpreting every frame.
        varied=wide-np.percentile(widths[usable],10)>7
        if varied and wide>=28 and broad>=13:
            front=usable&(widths>=max(27,.79*wide))&(hips>=.68*broad)
            profile=usable&(widths<=.75*wide)&(widths>=9)
    start=t['edges'][1]-a
    stop=t['edges'][3]-a
    front[:max(0,start-10)]=False
    front[stop:]=False
    profile[:stop]=False
    # Estimate the outgoing direction independently from the skier's forward
    # lean and the visible ski segment. Sign is withheld if cues disagree.
    head=median_filter(p[:,0,0]-p[:,7:9,0].mean(axis=1),7)
    knee=median_filter(p[:,9:11,0].mean(axis=1)-p[:,11:,0].mean(axis=1),7)
    side=t['side']
    profile &= (head*side>8)&(knee*side>2)
    t['sideFrames']=intervals(profile,a)
    t['frontFrames']=intervals(front,a)
    t['front']=([t['frontFrames'][0][0],t['frontFrames'][-1][1]] if t['frontFrames'] else None)
    t['forward']=side if t['sideFrames'] else None
    t['skiShots']=[[(x+y)//2] for x,y in zip(t['edges'],t['edges'][1:])]
    slopes=np.full(len(p),np.nan)
    packed=photos/'crops.zip'
    storage=zipfile.ZipFile(packed,'r') if t['sideFrames'] and packed.exists() else nullcontext()
    with storage as archive:
        for x,y in t['sideFrames']:
            for n in range(x,y):
                if archive is None:
                    img=cv2.imread(str(photos/f'{n}.jpg'),cv2.IMREAD_GRAYSCALE)
                else:
                    raw: np.ndarray = np.frombuffer(archive.read(f'{n}.jpg'),dtype=np.uint8)
                    img=cv2.imdecode(raw,cv2.IMREAD_GRAYSCALE)
                if img is not None:
                    slopes[n-a]=ski_line(img,p[n-a,11:])
            for n in range(x,y):
                i=n-a
                recent=slopes[max(x-a,i-3):min(y-a,i+4)]
                known=recent[np.isfinite(recent)]
                if len(known)<3 or np.ptp(known)>.23:
                    continue
                slope=float(np.median(known))
                cx,cy=p[i,11:].mean(axis=0)/2
                t['axes'][i]=[cx-32,cy+5-32*slope,cx+32,cy+5+32*slope]
    for i,pose in enumerate(t['poses']):
        if pose is None:
            continue
        if not upper[i]:
            t['metrics'][i][3:5]=[None,None]
        if not lower[i] or not upper[i]:
            t['poses'][i]=None
            t['metrics'][i]=[None]*11
        elif min(confidence[i,5:7])<.35:
            t['metrics'][i][4]=None


def motion(run, data, folder):
    """Skip unstable turns, withhold missing samples, and omit full scene images."""
    target=folder/'motion'
    video=folder/'Ski-Review.mp4'
    if not target.exists():
        with TemporaryDirectory(dir=folder) as temp:
            staged=Path(temp)/'motion'
            camera.estimate(video,data,staged,keep_scene=False)
            staged.rename(target)
    meta=json.loads((target/'motion.json').read_text())
    if meta.get('source')!=camera.signature(video,data):
        raise ValueError('Camera data no longer matches the clip.')
    inverse=np.linalg.inv(np.array([u+[[0,0,1]] for u in meta['T']]))
    feet=trajectory.project(data[:,25:29].reshape(-1,2,2).mean(1),data,meta['scale'],inverse)
    feet[data[:,37]==0]=np.nan
    for t in run['turns']:
        a,b=t['edges'][0],t['edges'][-1]
        if any(a<=i<b for i in meta['cuts']):
            continue
        points=feet[a:b].copy()
        # Use the ankle validity mask, independent of knee visibility.
        xy=trajectory.filtered(points)
        h=np.median(data[a:b,2])*meta['scale']
        spec=trajectory.describe(xy,h)
        if spec:
            t['trace']=dict(index=spec['index'],window=spec['window'],xy=trajectory.pack(xy-xy[0]))


def summaries(person, reference=None):
    """Start on a clear matching view. A larger measured gap is not better evidence."""
    turns=person['turns']
    clean_sides={t['side'] for t in (reference or {}).get('turns',[]) if not t.get('candidate')}

    def quality(t):
        longest=max((y-x for x,y in t['frontFrames']),default=0)
        return (not t.get('candidate'),t['side'] in clean_sides,longest>=5,
                t.get('coverage',0),longest)
    focus=max(turns,key=quality)
    person['autoComparison']=True
    def jump(t):
        x,y=max(t['frontFrames'],key=lambda r:r[1]-r[0],default=(t['peak'],t['peak']))
        n=t['number']
        return dict(turn=n,frame=(x+y)//2,label=[f'第 {n} 弯',f'Turn {n}'])
    for key,title,note in [
        ('balanceReview',['前后位置','Fore–aft'],['沿靴下可见线段估计方向，不能推断足底压力。','Boot-area line estimates only. Foot pressure is unknown.']),
        ('separationReview',['肩髋配合','Shoulder and hip coordination'],['只比较画面侧倾，不推算水平旋转。','Projected tilt only. Axial rotation is unknown.']),
        ('coordination',['双腿协调','Leg coordination'],['观察膝踝宽度变化，板头位置需慢放确认。','Review knee and ankle spacing. Inspect tips in replay.']),
        ('support',['外腿支撑线索','Outside support cues'],['比较外内腿投影长短差，不能换算为承重。','Compare projected reach. Load is unknown.']),
        ('edging',['两条小腿是否一起倾向新弯？','Do both shins tip together?'],['选弯和阶段查看配对差异。虚线是画面竖直方向，实际雪板刃角和换刃瞬间不可测。','Select a turn and phase. Dashed lines show screen vertical. Actual edge angle and change time are unknown.'])]:
        person[key]=dict(**jump(focus),title=title,note=note,jumps=[jump(t) for t in turns])


def single_readings(turns, data, vis, valid, photos):
    """Per-frame measurements on the original player's own complete windows."""
    from cycles import measure
    result: list = [None]*len(data)
    for turn in turns:
        if not turn['edges']:
            continue
        a,b,side=(turn[key] for key in ('a','b','side'))
        edges=turn['edges']
        rows=data[a:b].copy()
        rows[:,37]=valid[a:b]
        t=dict(edges=edges,side=side,poses=[r[3:29].tolist() if r[37] else None for r in rows],
               metrics=[measure(r,side,False,None) for r in rows],axes=[None]*(b-a))
        classify(t,data,vis,photos)
        for i,pose in enumerate(t['poses']):
            if pose is None:
                continue
            p=np.array(pose,dtype=float).reshape(13,2)
            hip,knee,ankle=(p[j:j+2] for j in (7,9,11))
            length=np.mean(np.linalg.norm(hip-knee,axis=1)+np.linalg.norm(knee-ankle,axis=1))
            if length<25:
                continue
            delta=hip.mean(0)-ankle.mean(0)
            height=round(-100*delta[1]/length,1)
            outer=inner=reach=offset=roll=None
            if any(x<=i+a<y for x,y in t['frontFrames']):
                dx,dy=(knee-ankle).T
                if (max(dy)<-5 and ankle[1,0]-ankle[0,0]>.1*length and
                        knee[1,0]-knee[0,0]>.045*length):
                    outer,inner=np.round(side*np.degrees(np.arctan2(dx,-dy))[::side],1).tolist()
                    spans=np.linalg.norm(hip-ankle,axis=1)[::side]
                    if min(spans)>.45*length:
                        reach=round(200*(spans[0]-spans[1])/sum(spans),1)
                if t['metrics'][i][3] is not None and hip[1,0]-hip[0,0]>5:
                    roll=round(t['metrics'][i][3]-side*np.degrees(np.arctan2(*(hip[1]-hip[0])[::-1])),1)
            axis=t['axes'][i]
            if axis:
                vec=np.subtract(axis[2:],axis[:2])
                offset=round(100*side*(delta@vec)/np.linalg.norm(vec)/length,1)
            result[a+i]=[height,outer,inner,reach,offset,roll]
    return result
