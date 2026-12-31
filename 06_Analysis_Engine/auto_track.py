"""Locate a sustained skier track on snow without saved annotations."""
import math
import json
import analysis_control
import cv2 as cv
import numpy as np
from scipy.ndimage import gaussian_filter1d, median_filter
from track import save
from continuity import crossings
from picture_holds import RepeatedPictures


def candidates(frame):
    H,W = frame.shape[:2]
    scale = min(1., 960 / max(H,W))
    gray = cv.cvtColor(cv.resize(frame,None,fx=scale,fy=scale,interpolation=cv.INTER_AREA),cv.COLOR_BGR2GRAY)
    h,w = gray.shape
    snow = np.percentile(gray[::6,::6],70)
    mask = (gray < min(190, snow*.69)).astype('uint8')
    mask = cv.morphologyEx(mask,cv.MORPH_OPEN,np.ones((2,2),np.uint8))
    mask = cv.morphologyEx(mask,cv.MORPH_CLOSE,np.ones((4,3),np.uint8))
    _,_,stats,_ = cv.connectedComponentsWithStats(mask)
    found=[]
    for x,y,b,a,area in stats[1:].tolist():
        if not max(13,h*.018)<=a<=h*.92 or not .13*a<=b<=1.7*a or area<.09*b*a:
            continue
        u=x+b*.5
        v=y+a*.5
        if x<2 or y<2 or x+b>=w-2 or y+a>=h-2:
            continue
        # Prefer a well isolated silhouette near the optical centre.
        dist=math.hypot((u/w-.5)*.82,v/h-.5)
        score=2.45-4.7*dist-.8*abs(b/a-.49)+.24*min(1,a/60)
        if score>.25:
            found.append(((u-2)/scale,(v-2)/scale,a/scale,score))
    # Dark lower body against a textured background, with snow below the boots.
    dark=cv.morphologyEx((gray<min(snow*.27,54)).astype('uint8'),cv.MORPH_OPEN,np.ones((2,2),np.uint8))
    for x,y,b,a,area in cv.connectedComponentsWithStats(dark)[2][1:].tolist():
        if not 10<=a<=h*.46 or not .15*a<b<1.45*a or area<.17*b*a:continue
        u,v=x+b*.5,y+.13*a
        foot=gray[y+a+2:y+a+int(a*.45)+4,max(0,int(u-a*.5)):int(u+a*.5)]
        if not foot.size or np.mean(foot>snow*.78)<.68:continue
        dist=math.hypot((u/w-.5)*.82,v/h-.5)
        if dist<.39:found.append(((u-1)/scale,(v-1)/scale,a*1.74/scale,1.85-4.7*dist))
    return sorted(found,key=lambda k:-k[3])[:16]


def reduce_overlays(rows,height):
    """Downweight repeated clusters of small stationary shapes, such as titles.

    Do not prefer a large foreground skier on an ordinary run. This only
    ranks candidate crops. A usable pose still needs independent evidence.
    """
    flags=[]
    for i,row in enumerate(rows):
        neighbours=rows[max(0,i-5):i+6]
        fixed=[]
        for x,y,h,_ in row:
            radius=max(1.25,.065*h)
            fixed.append(h<.16*height and sum(
                any(abs(x-u)<radius and abs(y-v)<radius and abs(a-h)<.18*h
                    for u,v,a,_ in other) for other in neighbours)>=7)
        flags.append(fixed)
    if sum(sum(fixed)>=4 for fixed in flags)<max(4,.1*len(rows)):
        return rows
    result=[]
    for row,fixed in zip(rows,flags):
        grouped=sum(fixed)>1
        result.append([(x,y,h,s+2.8*min(.35,h/height)-(1.6 if grouped and still else 0.))
                       for (x,y,h,s),still in zip(row,fixed)])
    return result


def pick_frame(rows,seed):
    """Aim the search using a nearby detection, never change the user's point.

    The 10 Hz silhouette search can miss a single sample. Final verification
    uses the actual 30 Hz body at the original click, including when we bridge.
    """
    k,x,y=seed
    def close(i):
        return min((math.hypot(x-u,y-v)/h for u,v,h,_ in rows[i] if h>0),default=9.) if 0<=i<len(rows) else 9.
    if close(k)<.65:
        return k
    distance,near=min((close(i),i) for i in (k-1,k+1))
    if distance>=.36:
        raise ValueError('No clear skier. Click the torso on another frame.')
    return near


def path(rows,seed=None):
    # Dynamic programming over short gaps. One optional click constrains the path.
    aim=pick_frame(rows,seed) if seed else None
    scores: dict[tuple[int,int],float]={}
    prev={}
    for k,boxes in enumerate(rows):
        for j,(x,y,h,s) in enumerate(boxes):
            best,link=0.,None
            if seed and k==aim and math.hypot(seed[1]-x,seed[2]-y)<(.65 if aim==seed[0] else .36)*h:
                s+=10000-100*math.hypot(seed[1]-x,seed[2]-y)/h
            for l in range(max(0,k-10),k):
                dt=k-l
                for m,(u,v,a,_) in enumerate(rows[l]):
                    dist=math.hypot(x-u,y-v)/max(a,h)
                    diff=abs(math.log(h/a))
                    if dist>min(1.8,.62*dt+.18) or diff>.44+.065*dt:
                        continue
                    val=scores[l,m]-.75*dist-1.35*diff-.65*(dt-1)
                    if val>best:
                        best,link=val,(l,m)
            scores[k,j]=best+s
            prev[k,j]=link
    if not scores or (seed and max(scores.values())<9000):
        raise ValueError('No clear skier. Try a closer clip or select the skier on another frame.')
    key: tuple[int,int] | None=max(scores,key=lambda t:scores[t])
    chosen=[]
    while key is not None:
        k,j=key
        chosen.append([k,*rows[k][j][:3]])
        key=prev[key]
    return np.array(chosen[::-1])


def selection(point,meta):
    """Transform the preview pick to the nearest 10 Hz proposal frame."""
    if point is None:
        return None
    if not isinstance(point,(list,tuple)) or len(point)!=3 or not all(
            type(v) in (int,float) and 0<=v<=86400 for v in point):
        raise ValueError('Invalid skier position')
    t,x,y=point
    if t>meta['n']/30+.1 or x>1 or y>1:
        raise ValueError('Skier outside the clip')
    if any(a<=round(t*30)<b for a,b in meta.get('holds',())):
        raise ValueError('Skier selected in a held picture')
    return min((meta['n']-1)//3,round(t*10)),x*meta['width'],y*meta['height']


def locate(w,seed=None,*,point=None):
    meta=json.loads((w/'source.json').read_text())
    holds=meta.get('holds',[])
    pictures=RepeatedPictures()
    v=cv.VideoCapture(str(w/'Ski-Review.mp4'))
    n=int(v.get(7))
    height=int(v.get(cv.CAP_PROP_FRAME_HEIGHT))
    held: np.ndarray=np.zeros(n,dtype=bool)
    for a,b in holds:
        held[a:b]=True
    rows=[]
    try:
        for i in range(n):
            analysis_control.checkpoint()
            ok,image=v.read()
            if not ok:raise ValueError('Incomplete video')
            pictures.add(i,image)
            if i%3==0:rows.append([] if held[i] else candidates(image))
    finally:
        v.release()
    if pictures.spans:
        holds=pictures.merge(held)
        meta['holds']=holds
        save(w/'source.json',meta)
        for k in np.flatnonzero(held[::3]):
            rows[k]=[]
    # Check the actual click before rounding it to the proposal grid.
    if point is not None:
        seed=selection(point,meta)
    if seed and held[seed[0]*3]:
        raise ValueError('Skier selected in a held picture')
    rows=reduce_overlays(rows,height)
    a=path(rows,seed)
    if len(a)<8:raise ValueError('Not enough consecutive skier frames')
    frames=a[:,0].astype(int)*3
    danger=crossings(rows,np.c_[frames,a[:,1:]],n)
    if seed and any(left<=seed[0]*3<right for left,right in danger):
        raise ValueError('两人靠得太近。请在分开后的画面点选躯干 / Select the torso in a frame where people are apart.')
    a[:,3]=gaussian_filter1d(median_filter(a[:,3],5),1)
    anchors=np.c_[frames,a[:,1:]]
    if frames[0]: anchors=np.vstack([[0,*anchors[0,1:]],anchors])
    if frames[-1]<n-1:anchors=np.vstack([anchors,[n-1,*anchors[-1,1:]]])
    gaps=[[int(x+2),int(y-1)] for x,y in zip(frames,frames[1:]) if y-x>9]
    if frames[0]:gaps.append([0,int(frames[0])])
    if frames[-1]<n-3:gaps.append([int(frames[-1]+1),n])
    # A coarse search gap may be recovered by a fresh visible pose.
    # Explicit exclusions always win, even when a guide has a prediction.
    config: dict = dict(anchors=anchors.tolist(),exclude=holds,proposal_gaps=gaps,automatic=True)
    if danger:config['crossings']=danger
    if seed:
        config['seed']=[int(seed[0]*3),float(seed[1]),float(seed[2])]
    save(w/'track.json',config)
    return frames
