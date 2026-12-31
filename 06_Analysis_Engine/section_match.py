"""Check local replays for overlapping edits with different in and out points.

Time and framing can suggest an alignment. Only agreement between actual
pictures at several moments can support an additional repeat warning.
No thumbnails or new identifying fields are written to the season log.
"""
import base64
from contextlib import contextmanager
import math
from pathlib import Path
from statistics import median
from tempfile import TemporaryDirectory

import cv2 as cv
import numpy as np

from replay_alignment import common_transform
from replay_media import read_report
from season_store import require


def reversals(day):
    u,p=day['signature'],day['framing']
    side=0
    previous=None
    crossing=None
    events=[]
    for i,x in enumerate(u):
        if x is None:
            continue
        if previous is not None and i-previous>3:
            side=0
        if side and previous is not None and side*u[previous]>=0 and side*x<0:
            f=u[previous]/(u[previous]-x)
            crossing=(previous+.5+f*(i-previous),side,p[previous]+f*(p[i]-p[previous]))
        if abs(x)>=5:
            if x*side<0 and crossing is not None:
                events.append(crossing)
            side=1 if x>0 else -1
            crossing=None
        previous=i
    return events


def offsets(a,b,step,extra,k):
    # Two separated direction changes suggest a time shift and mirror.
    # Also check nested trims so a replay-only warning can show its basis.
    u,v=reversals(a),reversals(b)
    if min(len(u),len(v))<2 or max(len(u),len(v))>18:
        return
    groups: dict[int,list[tuple[float,float,float]]]={1:[],-1:[]}
    limit=k*step*.40  # Compare at least 60% of the shorter recording.
    for i,s,p in u:
        for j,t,q in v:
            lag=j-i*step
            if -limit<=lag<=extra+limit and abs(p-s*t*q)<=4:
                groups[s*t].append((lag,i,j))
    for mirror,pairs in groups.items():
        # Give reflected and unreflected edits the same search budget.
        # A rhythmic run can produce many spurious offsets in either one.
        yielded: list[float]=[]
        pairs.sort()
        for i,(lag,start,end) in enumerate(pairs):
            for previous,left,right in reversed(pairs[:i]):
                if lag-previous>1.2:
                    break
                if abs(left-start)<5 or abs(right-end)<5:
                    continue
                midpoint=(previous+lag)*.5
                if all(abs(shift-midpoint)>.35 for shift in yielded):
                    yield midpoint,mirror
                    yielded.append(midpoint)
                break
            if len(yielded)>=8:break


def proposal(current,prior):
    if not current.get('framing') or not prior.get('framing'):return None
    a,b=sorted((current,prior),key=lambda d:(d['frames'],d['clip']))
    k,h=len(a['signature']),len(b['signature'])
    if min(k,h)<24 or a['frames']<.6*b['frames']:return None
    step=h*a['frames']/(k*b['frames'])
    observed=min(sum(x is not None for x in d['signature']) for d in (a,b))
    estimates=[]
    for lag,mirror in offsets(a,b,step,h-step*k,k):
        for shift in (lag,lag+.5,lag-.5):
            angles,lens=[],[]
            for i,x in enumerate(a['signature']):
                j=round((i+.5)*step+shift-.5)
                if x is None or not 0<=j<h or b['signature'][j] is None:continue
                angles.append(abs(x-mirror*b['signature'][j]))
                lens.append(abs(a['framing'][i]-mirror*b['framing'][j]))
            if len(angles)<max(14,.25*observed):continue
            dx,dt=median(angles),median(lens)
            if dx>6 or dt>4:continue
            error=dx+1.6*dt+.2*(sum(angles)+sum(lens))/len(angles)
            estimates.append((error,shift,mirror))
    if not estimates:return None
    error,lag,mirror=min(estimates)
    frames=round(lag*b['frames']/h)
    return error,frames if current is a else -frames,mirror


@contextmanager
def capture(path):
    reader=cv.VideoCapture(str(path),cv.CAP_FFMPEG,[cv.CAP_PROP_N_THREADS,1])
    try:
        require(reader.isOpened())
        yield reader
    finally:
        reader.release()


def read(cap,index):
    gap=index-round(cap.get(cv.CAP_PROP_POS_FRAMES))
    if 0<gap<12:
        for _ in range(gap):
            require(cap.grab())
    elif gap:
        require(cap.set(cv.CAP_PROP_POS_FRAMES,index))
        require(round(cap.get(cv.CAP_PROP_POS_FRAMES))==index)
    ok,image=cap.read()
    require(ok)
    return image


def reduced(image,size,flip):
    small=cv.resize(image,size,interpolation=cv.INTER_AREA)
    gray=cv.cvtColor(small,cv.COLOR_BGR2GRAY)
    return cv.flip(gray,1) if flip else gray


def regions(image,box,inner=False):
    """Sample the exact same rectangle in both aligned pictures."""
    h,w=image.shape
    x,y,s=box
    dx=s*h*.72/w
    u,v=max(0,round(w*(x-dx))),min(w,round(w*(x+dx)))
    p,q=max(0,round(h*(y-s*.88))),min(h,round(h*(y+s*.88)))
    if q-p<16 or v-u<12:return None
    # Reframed copies may be missing the extreme borders.
    scene=image[h//12:-h//12,w//12:-w//12] if inner else image
    return (cv.resize(scene,(112,72),interpolation=cv.INTER_AREA),
            cv.resize(image[p:q,u:v],(44,54),interpolation=cv.INTER_AREA))


def similarity(a,b):
    if a is None or b is None:return -1.
    def correlation(p,q):
        x=p.astype('float32')-float(p.mean())
        y=q.astype('float32')-float(q.mean())
        # Flat snow or an almost empty view cannot establish a match.
        den=max(25.,math.sqrt(float(np.mean(x*x))*float(np.mean(y*y))))
        return float(np.mean(x*y))/den
    return min(correlation(x,y) for x,y in zip(a,b))


def score_pictures(frames,matrix=None):
    scores=[]
    for t,box,picture,views in frames:
        anchor=regions(picture,box,matrix is not None)
        row={}
        for j,other in views.items():
            if matrix is not None:
                other=cv.warpAffine(other,matrix,other.shape[::-1],flags=cv.INTER_LINEAR|cv.WARP_INVERSE_MAP)
            row[j]=similarity(anchor,regions(other,box,matrix is not None))
        scores.append((t,row))
    return scores


def best_clock(samples,offset):
    # Select a single offset across the whole replay. One frame of rounding
    # either way is allowed for frame-rate conversion. Check the frames
    # 0.4 s away as controls for static scenes and slow-moving graphics.
    def evidence(centre):
        for t,choices in samples:
            shift=max(range(centre-1,centre+2),key=lambda s:(choices[s],-abs(s-centre)))
            score=choices[shift]
            yield (t,t+offset+shift,score,score-max(choices[-12],choices[12]))
    # Identical neighboring pictures are common in 24/25 fps media.
    # Prefer the common lag over an arbitrary earlier tied frame.
    def quality(centre):
        return (sum(s[2] for s in evidence(centre)),
                sum(scores[centre] for _,scores in samples),-abs(centre))
    return list(evidence(max(range(-5,6),key=quality)))


def matched(points):
    if len(points)!=7:return []
    support=[(i,j) for i,j,score,_ in points if score>=.91]
    if len(support)<5 or median(p[2] for p in points)<.95 or median(p[3] for p in points)<.035:
        return []
    return support


def inspect(first,second,a,b,offset,mirror,notes=None):
    active=[i for i,f in enumerate(a['frames']) if f[3] and
            14<=i+offset<len(b['frames'])-14 and b['frames'][i+offset][3]]
    if len(active)<60:return []
    # Keep only compact grayscale pictures for optional background fitting.
    # The seven windows take at most 25 MiB even for 4K originals.
    w,h=a['width'],a['height']
    scale=min(1.,480/max(w,h))
    size=max(1,round(w*scale)),max(1,round(h*scale))
    frames=[]
    for n in range(7):
        t=active[round((len(active)-1)*(n+.5)/7)]
        x,y,s=a['frames'][t][:3]
        box=x/w,y/h,s/h
        picture=reduced(read(first,t),size,False)
        views={j:reduced(read(second,t+offset+j),size,mirror<0) for j in (-12,*range(-6,7),12)}
        frames.append((t,box,picture,views))
    scores=score_pictures(frames)
    points=best_clock(scores,offset)
    if matched(points):return points
    matrix=common_transform(frames,scores)
    if matrix is not None:
        aligned=best_clock(score_pictures(frames,matrix),offset)
        if matched(aligned):
            if notes is not None:notes['reframed']=True
            return aligned
    return points


def thumbnail(cap,t):
    frame=read(cap,t)
    h,w=frame.shape[:2]
    ratio=min(360/w,240/h,1.)
    small=cv.resize(frame,(round(w*ratio),round(h*ratio)),interpolation=cv.INTER_AREA)
    ok,buffer=cv.imencode('.jpg',small,[cv.IMWRITE_JPEG_QUALITY,83])
    require(ok)
    return base64.b64encode(buffer).decode('ascii')


def compare(current,previous,offset,mirror):
    a,first_path=current
    b,second_path=previous
    with capture(first_path) as first,capture(second_path) as second:
        notes: dict[str,bool]={}
        points=inspect(first,second,a,b,offset,mirror,notes)
        hits=matched(points)
        # Frame-rate conversion sometimes repeats frames. Use the other
        # file as the reference if the first direction missed a match.
        if not hits:
            reverse=inspect(second,first,b,a,-offset,mirror,notes)
            hits=[(j,i) for i,j in matched(reverse)]
        if not hits:return None
        pairs=[]
        for i,j in (hits[0],hits[len(hits)//2],hits[-1]):
            pairs.append(dict(frame=i,earlier=j,image=thumbnail(first,i),oldImage=thumbnail(second,j)))
        return dict(clip=b['clip'],mirrored=mirror<0,support=len(hits),pairs=pairs,**notes)


def find(store,info,days):
    candidates=[]
    for day in days:
        if day['clip']==info['clip'] or day.get('replayOnly'):continue
        fit=proposal(info,day)
        if fit:candidates.append((*fit,day['clip']))
    if not candidates:return None
    # Bound the work even for hundreds of very similar practice runs.
    with TemporaryDirectory(prefix='ski-check-') as tmp:
        folder=Path(tmp)
        current=read_report(store.verified_report(info['name'],info['sha256']),folder,'current.mp4')
        require(current[0]['clip']==info['clip'])
        for _,offset,mirror,key in sorted(candidates)[:2]:
            try:
                previous=read_report(store.replay(key),folder,'earlier.mp4')
                require(previous[0]['clip']==key)
                result=compare(current,previous,offset,mirror)
                if result:return result
            except (ValueError,OSError,KeyError,IndexError,TypeError,cv.error):
                # A missing earlier replay is not proof of repetition.
                continue
    return None
