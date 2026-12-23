"""Background-stabilized image trajectories. No metric snow-plane calibration."""
import argparse
import json
from pathlib import Path

import numpy as np
from scipy.ndimage import gaussian_filter1d

from camera import signature
import cycles
import pose_compare


def filtered(p, sigma=4):
    """Smooth each uninterrupted interval separately, keeping missing frames empty."""
    result=p.copy()
    valid=np.isfinite(p).all(axis=1)
    edges=np.flatnonzero(np.diff(np.r_[False,valid,False]))
    for a,b in edges.reshape(-1,2):
        result[a:b]=gaussian_filter1d(p[a:b],sigma,axis=0,mode='nearest')
    return result


def project(points, data, scale, inverse):
    xy=(points-[160,148])*data[:,2:3]/168+data[:,:2]
    return np.einsum('ijk,ik->ij',inverse,np.c_[xy*scale,np.ones(len(data))])[:,:2]


def heading(p, center, sign, k=6):
    """Direction from image-down, mirrored to put outgoing motion on the right."""
    values: list[float | None]=[None]*len(p)
    for j in range(k,len(p)-k):
        if not np.isfinite(p[j-k:j+k+1]).all():
            continue
        dx,dy=p[j+k]-p[j-k]
        if dy>0:
            values[j]=round(float(np.degrees(np.arctan2(-sign*dx,dy))),1)
    def inside(j):
        v=values[j]
        return v is not None and abs(v)<=45
    if not inside(center):
        return values,None
    a=b=center
    while a>0 and inside(a-1):
        a-=1
    while b+1<len(values) and inside(b+1):
        b+=1
    left=values[a-1] if a else None
    right=values[b+1] if b+1<len(values) else None
    if left is None or right is None or left>=-45 or right<=45:
        return values,None
    return values,[a,b]


def describe(p, height):
    """Find a dominant interior lateral excursion, regardless of annotated side."""
    x=p[:,0]
    valid=np.isfinite(x)
    if len(x)<12 or valid.mean()<.8 or not valid[0] or not valid[-1]:
        return None
    width=np.nanmax(x)-np.nanmin(x)
    if width<.25*height:
        return None
    residual=x-np.linspace(x[0],x[-1],len(x))
    sign=1 if residual[np.nanargmax(abs(residual))]>0 else -1
    i=int(np.nanargmax(x*sign))
    if min(i,len(x)-1-i)<.10*len(x) or min((x[i]-x[0])*sign,(x[i]-x[-1])*sign)<.1*width:
        return None
    # A gap near the extremum could hide the true reversal.
    r=max(2,round(len(x)*.08))
    if not valid[i-r:i+r+1].all():
        return None
    near=(x[i]-x)*sign<=.02*width
    a=b=i
    while a>0 and near[a-1]:
        a-=1
    while b<len(x)-1 and near[b+1]:
        b+=1
    if a==0 or b>=len(x)-1 or not valid[a-1:b+2].all():
        return None
    angles,window=heading(p,i,sign)
    return dict(index=i,angles=angles,window=window,zone=[a,b],pct=round(100*i/len(x),1),width=round(float(width/height),2),
                shape=[round(float((u-x[i])*sign/(-width)*100),2) if np.isfinite(u) else None
                       for u in x])


def pack(points):
    return [p.round(3).tolist() if np.isfinite(p).all() else None for p in points]


def analyze(run,data,cache,video):
    camera=json.loads((cache/'motion.json').read_text())
    if camera.pop('source',None) != signature(video,data):
        raise ValueError('Camera cache belongs to another archive')
    n=len(data)
    if len(camera['T'])!=n or camera['cuts']:
        raise ValueError('No continuous registration. Split the clip at camera cuts.')
    t=np.array([a+[[0,0,1]] for a in camera['T']])
    inverse=np.linalg.inv(t)
    scale=camera['scale']
    turns=sorted(run['turns']+run['extra'],key=lambda t:t['number'])
    new=np.array([p if p else [None]*26 for item in turns for p in item['secondary']],float).reshape(n,13,2)
    old=data[:,3:29].reshape(n,13,2).copy()
    old[data[:,37]==0]=np.nan
    def center(poses,j):
        return project(poses[:,j:j+2].mean(axis=1),data,scale,inverse)
    feet=center(new,11)
    hips=center(new,7)
    ankle=filtered(feet)
    hip=filtered(hips)
    baseline=filtered(center(old,11))
    height=data[:,2]*scale/np.linalg.norm(t[:,:2,0],axis=1)
    results=[]
    for item in turns:
        a,b=item['edges'][0],item['edges'][-1]
        complete='peak' in item
        valid=np.isfinite(ankle[a:b,0])
        h=np.median(height[a:b])
        result=dict(start=a,end=b,side=item['side'],number=item['number'],complete=complete,
                    missing=int((~valid).sum()),edges=item['edges'],peak=item.get('peak'))
        if complete:
            s=describe(ankle[a:b],h)
            ref=describe(baseline[a:b],h)
            result.update(stats=s,old=ref and ref['pct'])
            if s:
                result['sensitivity']=[v and v['pct'] for v in
                    [describe(filtered(feet,k)[a:b],h) for k in (2,8)]]
        results.append(result)
    scene=(cache/'frames.txt').read_text().splitlines()
    if len(scene)!=n:
        raise ValueError('Expected a full frame stream')
    return dict(**camera,feet=pack(ankle),hip=pack(hip),raw=pack(feet),scene=scene,turns=results)


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('id')
    p.add_argument('--root',type=Path,default=cycles.ENGINE.parent)
    for key in ['cache','motion','output','labels','follow']:
        p.add_argument('--'+key,type=Path,required=key in ['cache','motion','output'])
    args=p.parse_args()
    run=pose_compare.build(args.root,args.id,args.cache,args.labels,args.follow)
    data=np.load(args.root/'04_Progress_History'/args.id/'data.npy',allow_pickle=False)
    run['route']=analyze(run,data,args.motion,args.root/'02_Video_Analysis'/args.id/'Ski-Review.mp4')
    cycles.render([run],args.output)
