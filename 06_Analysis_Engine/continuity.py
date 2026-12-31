"""Avoid combining two people into one sequence of timed turns."""
from math import hypot, sqrt
from statistics import median
import cv2 as cv
import numpy as np


def nearby(rows, boxes):
    """Sightings relative to the tracked silhouette, in body heights."""
    for candidates, (u,v,a) in zip(rows,boxes):
        pair=[]
        for x,y,h,_ in candidates:
            scale=sqrt(a*h)
            dx,dy=(x-u)/scale,(y-v)/scale
            # Suppress alternate boxes on the same person and tiny noise.
            if .52<=h/a<=1.92 and abs(dy)<.87 and .42<abs(dx)<=2.65:
                pair.append((dx,dy))
        yield pair


def approaching(frames, radius=1.08):
    """Look for a sustained neighbouring silhouette moving towards the track."""
    for index,seen in enumerate(frames):
        if index<7 or not seen:
            continue
        for side in (1,-1):
            near=[(x*side,y) for x,y in seen if .42<x*side<1.10]
            if not near:
                continue
            a,b=min(near,key=lambda p:abs(p[1]))
            early,recent=[],[]
            matches=0
            # Work backwards from the encounter for up to 1.8 s at 10 Hz.
            for j in range(index,max(-1,index-18),-1):
                candidates=[(x*side,y) for x,y in frames[j] if x*side>.4]
                if not candidates:
                    continue
                u,v=min(candidates,key=lambda p:hypot(p[0]-a,p[1]-b))
                if hypot(u-a,v-b)>=.50:
                    continue
                a,b=u,v
                matches+=1
                if j>index-5:recent.append(u)
                elif j<=index-6:early.append(u)
            if matches<8 or len(recent)<3 or len(early)<4:
                continue
            if median(recent)<radius and median(early)-median(recent)>.24:
                yield index
                break


def crossings(rows, anchors, length):
    """Mask the uncertain interval. Do not infer identity through a crossing."""
    times: np.ndarray=np.arange(len(rows))*3
    path=np.column_stack([np.interp(times,anchors[:,0],col) for col in anchors.T[1:]])
    frames=list(nearby(rows,path))
    entries=list(approaching(frames))
    exits=sorted(len(frames)-1-i for i in approaching(frames[::-1]))
    # One track may disappear just before the silhouettes meet. A measured
    # approach on one side of the gap can corroborate a less complete one
    # on the other. Do not loosen both sides of the same encounter.
    if entries and not exits:
        exits=sorted(len(frames)-1-i for i in approaching(frames[::-1],1.3))
    elif exits and not entries:
        entries=list(approaching(frames,1.3))
    windows: list[list[int]]=[]
    for entry in entries:
        for leave in exits:
            if leave-entry<4:continue
            if leave-entry>47:break
            start,stop=max(0,3*(entry-4)),min(length,3*(leave+5))
            if windows and windows[-1][1]>=start:
                windows[-1][1]=max(stop,windows[-1][1])
            else:
                windows.append([start,stop])
    return windows


def jumps(indices, points, boxes):
    """A sudden switch can happen even with a short time gap, e.g. at a click."""
    raw=points[indices]
    boots=raw[:,11:13,:2].mean(axis=1)
    head=raw[:,0,:2]
    scale=boxes[indices,2]/168
    centre=boxes[indices,:2]+((head+boots)*.5-[160,148])*scale[:,None]
    h=np.maximum(1,np.linalg.norm(head-boots,axis=1)*scale*1.16)
    travel=np.linalg.norm(np.diff(centre,axis=0),axis=1)/np.minimum(h[1:],h[:-1])
    dt=np.diff(indices)
    return (dt<=13)&(travel>.55+.10*dt)


def restrict(mask, points, boxes, crossing, picked=None, edits=()):
    """Keep one connected section. A chosen skier anchors it, otherwise use
    the most sustained section and let the viewer check who was followed.
    """
    if crossing:
        mask=mask.copy()
        for a,b in crossing:mask[a:b]=False
    indices=np.flatnonzero(mask)
    if not len(indices):return mask,None
    cuts=jumps(indices,points,boxes)
    lost=np.diff(indices)>13 if picked is not None else np.zeros_like(cuts)
    split=(cuts|lost)
    for before,after in edits:
        j=int(np.searchsorted(indices,after))-1
        if 0<=j<len(split) and indices[j]<=before:
            split[j]=True
    for a,b in crossing:
        split|=(indices[:-1]<a)&(indices[1:]>=b)
    parts=np.split(indices,np.flatnonzero(split)+1)
    group=(next(segment for segment in parts if picked in segment)
           if picked is not None else max(parts,key=len))
    if len(group)==len(indices) and not crossing:
        return mask,None
    keep=np.zeros_like(mask)
    keep[group]=True
    start,end=int(group[0]),int(group[-1]+1)
    if crossing:
        a,b=min(crossing,key=lambda r:min(abs(start-r[1]),abs(end-r[0])))
        reason='crossing'
    else:
        j=int(min(np.flatnonzero(split),key=lambda pos:min(abs(start-indices[pos+1]),abs(end-1-indices[pos]))))
        reason='jump' if cuts[j] else 'gap' if lost[j] else 'cut'
        a,b=int(indices[j]+1),int(indices[j+1])
    return keep,dict(start=start,end=end,a=a,b=b,reason=reason,selected=picked is not None)


class ContinuityCheck:
    """Detect abrupt picture changes at a similar position. Keep one small
    patch in memory and a list of scores, never an identity or face model.
    """
    def __init__(self):
        self.template=None
        self.previous=None
        self.scale=1.
        self.samples: list[tuple[int,int,float,float]]=[]
        self.changes: list[tuple[float,float]]=[]
        self.centre=(0.,0.)

    @staticmethod
    def patch(frame, centre, size, scale):
        x,y=centre[:2]
        matrix=np.float32([[scale,0,size/2-x*scale],[0,scale,size/2-y*scale]])
        return cv.warpAffine(frame,matrix,(size,size))

    def add(self, frame, index, centre):
        # Match both images at the previous scale. A bad pose estimate
        # changing the next crop height must not look like a video cut.
        if self.template is not None and self.previous is not None:
            view=self.patch(frame,centre,94,self.scale)
            scores=cv.matchTemplate(view,self.template,cv.TM_CCOEFF_NORMED)
            _,match,_,(x,y)=cv.minMaxLoc(scores)
            delta=cv.absdiff(view[y:y+52,x:x+42],self.template)
            # A passing subtitle can cover one horizontal band while the
            # rest of the body stays visible. Test all four bands at a common
            # alignment, without retaining the images.
            bands=delta.reshape(4,-1).mean(axis=1)
            distance=hypot(centre[0]-self.centre[0],centre[1]-self.centre[1])*self.scale/78
            self.samples.append((self.previous,index,match,float(bands.mean())))
            self.changes.append((distance,float(bands.min())))
        self.centre=centre[:2]
        self.scale=78/max(18,centre[2])
        self.template=self.patch(frame,centre,64,self.scale)[6:58,11:53].copy()
        self.previous=index

    def cuts(self):
        # A sharp change between two steady stretches is stronger evidence
        # than low correlation throughout noisy footage. Scores are local
        # heuristics. They cannot certify continuity or name the subject.
        matches=[sample[2] for sample in self.samples]
        for i in range(6,len(matches)-6):
            before,after,match,delta=self.samples[i]
            if match>=.70 or delta<18:continue
            left,right=matches[i-6:i],matches[i+1:i+7]
            local=min(median(left),median(right))
            if local<.87:continue
            strong=match<.60 and delta>=35 and local-match>.30
            if strong and after-before>13:
                yield [int(before),int(after)]
                continue
            # Consecutive poor matches are common under moving text or
            # blur. An isolated discontinuity has stable frames on both sides.
            if min(*left,*right)<.80:continue
            distance,weakest=self.changes[i]
            if weakest<.45*delta:continue
            # A low-contrast cut can miss the absolute colour threshold.
            # On consecutive frames only, even the least changed band must
            # change twice as much as any nearby whole patch. This avoids
            # treating a passing caption or a long gap as a moving splice.
            abrupt=False
            if after==before+1 and local-match>.30:
                neighbours=self.samples[i-6:i]+self.samples[i+1:i+7]
                abrupt=weakest>2*max(item[3] for item in neighbours)
            if strong or abrupt or (distance<.10 and local-match>.22):
                yield [int(before),int(after)]
