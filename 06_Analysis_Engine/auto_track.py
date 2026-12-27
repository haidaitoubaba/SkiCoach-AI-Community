"""Locate a sustained skier track on snow without saved annotations."""
import math
import cv2 as cv
import numpy as np
from scipy.ndimage import gaussian_filter1d, median_filter
from track import save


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


def path(rows,seed=None):
    # Dynamic programming over short gaps. One optional click constrains the path.
    scores: dict[tuple[int,int],float]={}
    prev={}
    for k,boxes in enumerate(rows):
        for j,(x,y,h,s) in enumerate(boxes):
            best,link=0.,None
            if seed and k==seed[0] and math.hypot(seed[1]-x,seed[2]-y)<.65*h:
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


def locate(w,seed=None):
    v=cv.VideoCapture(str(w/'Ski-Review.mp4'))
    n=int(v.get(7))
    rows=[]
    for i in range(n):
        if not v.grab():raise ValueError('Incomplete video')
        if i%3==0:rows.append(candidates(v.retrieve()[1]))
    v.release()
    a=path(rows,seed)
    if len(a)<8:raise ValueError('Not enough consecutive skier frames')
    frames=a[:,0].astype(int)*3
    a[:,3]=gaussian_filter1d(median_filter(a[:,3],5),1)
    anchors=np.c_[frames,a[:,1:]]
    if frames[0]: anchors=np.vstack([[0,*anchors[0,1:]],anchors])
    if frames[-1]<n-1:anchors=np.vstack([anchors,[n-1,*anchors[-1,1:]]])
    gaps=[[int(x+2),int(y-1)] for x,y in zip(frames,frames[1:]) if y-x>9]
    if frames[0]:gaps.append([0,int(frames[0])])
    if frames[-1]<n-3:gaps.append([int(frames[-1]+1),n])
    save(w/'track.json',dict(anchors=anchors.tolist(),exclude=gaps))
    return frames
