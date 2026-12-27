"""Estimate a common image coordinate system from background features."""
import argparse
import base64
import hashlib
import json
from pathlib import Path

import cv2 as cv
import numpy as np

def optical_flow(a, b, points):
    return cv.calcOpticalFlowPyrLK(
        a, b, points, None, winSize=(23,23), maxLevel=3,
        criteria=(cv.TERM_CRITERIA_EPS | cv.TERM_CRITERIA_COUNT,25,.01))


def match(src, dst):
    a, mask = src
    b, target = dst
    # Spread features beyond the high-contrast trees, including snow texture.
    points=[]
    for y in range(0,len(a),160):
        block=cv.goodFeaturesToTrack(a[y:y+160],100,.006,9,mask=mask[y:y+160],blockSize=5)
        if block is not None:
            block[:,:,1]+=y
            points.append(block)
    if not points:
        return None
    p=np.vstack(points).reshape(-1,2)
    q,ok,_=optical_flow(a,b,p)
    back,valid,_=optical_flow(b,a,q)
    keep=(ok[:,0]>0)&(valid[:,0]>0)&(np.linalg.norm(back-p,axis=1)<1.1)
    x,y=np.rint(q).astype(int).T
    keep &= (x>=0)&(x<b.shape[1])&(y>=0)&(y<len(b))
    keep[keep] &= target[y[keep],x[keep]]>0
    return fit(p[keep],q[keep],a.shape)


def fit(p,q,shape):
    if len(p)<16:
        return None
    train=np.arange(len(p))%5!=0
    mat,flag=cv.estimateAffinePartial2D(p[train],q[train],method=cv.RANSAC,
                                       ransacReprojThreshold=1.6,maxIters=1000)
    if mat is None:
        return None
    errors=np.linalg.norm(p@mat[:,:2].T+mat[:,2]-q,axis=1)
    inliers=(errors<1.6)&train
    count=int(inliers.sum())
    if count<12:
        return None
    span=np.ptp(p[inliers],axis=0)/np.array(shape[::-1])
    ratio=count/train.sum()
    test=np.median(errors[~train])
    if ratio<.38 or span[0]<.22 or test>2.5 or not .72<np.linalg.det(mat[:,:2])<1.4:
        return None
    high=count>=45 and ratio>=.7 and span[0]>.55 and span[1]>.26 and test<.85
    return np.vstack([mat,[0,0,1]]),[int(high)+1,count,round(float(ratio),3),round(float(test),3)]


def signature(video,data):
    with video.open('rb') as f:
        return [hashlib.file_digest(f,'sha256').hexdigest(),hashlib.sha256(data.tobytes()).hexdigest()]


def estimate(video,data,folder,keep_scene=True):
    if (folder/'motion.json').exists():
        raise FileExistsError(folder/'motion.json')
    folder.mkdir(parents=True,exist_ok=True)
    cap=cv.VideoCapture(str(video))
    width,height,fps,n=[cap.get(i) for i in (3,4,5,7)]
    if n!=len(data) or abs(fps-30)>.01 or width<=0:
        raise ValueError('Archive mismatch')
    scale=540/width
    size=(540,round(height*scale))
    clahe=cv.createCLAHE(3.0,(9,16))
    transforms=[];quality=[];cuts=[];checks=[]
    current=np.eye(3)
    keyframe=0
    key=prev=anchor=None
    keyT=anchorT=current
    try:
        with (folder/'frames.txt').open('x') as stream:
            for i,(x,y,h) in enumerate(data[:,:3]*scale):
                ok,raw=cap.read()
                if not ok:
                    raise ValueError(i)
                pic=cv.resize(raw,size,interpolation=cv.INTER_AREA)
                if keep_scene:
                    small=cv.resize(pic,(360,round(size[1]*2/3)),interpolation=cv.INTER_AREA)
                    ok,buf=cv.imencode('.webp',small,[cv.IMWRITE_WEBP_QUALITY,64])
                    if not ok:
                        raise ValueError('Cannot encode frame')
                    stream.write(base64.b64encode(buf).decode()+'\n')
                gray=clahe.apply(cv.cvtColor(pic,cv.COLOR_BGR2GRAY))
                mask=np.full(gray.shape,255,np.uint8)
                cv.circle(mask,(round(x),round(y)),round(h*.94+7),0,-1)
                pair=(gray,mask)
                result=None
                if i:
                    result=match(key,pair)
                    ref=keyT
                    if result is None and i-keyframe>1:
                        result=match(prev,pair)
                        ref=current
                if result is not None:
                    local,info=result
                    current=local@ref
                else:
                    if i:
                        cuts.append(i)
                    current=np.eye(3)
                    info=[0,0,0,0]
                if i%5==0 or result is None:
                    key,keyT,keyframe=pair,current,i
                if i%30==0:
                    if i:
                        check=match(anchor,pair)
                        if check is not None:
                            pt=np.array([x,y,1])
                            discrepancy=np.linalg.norm((current@np.linalg.inv(anchorT)-check[0])@np.linalg.inv(check[0])@pt)
                            checks.append([i,round(float(discrepancy),3)])
                    anchor,anchorT=pair,current
                prev=pair
                transforms.append(current[:2].round(7).tolist())
                quality.append(info)
                if i%200==0:
                    print(i,len(cuts),flush=True)
    finally:
        cap.release()
    (folder/'motion.json').write_text(json.dumps(dict(size=size,scale=scale,T=transforms,
        quality=quality,cuts=cuts,checks=checks,source=signature(video,data))))


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('video',type=Path)
    p.add_argument('data',type=Path)
    p.add_argument('folder',type=Path)
    args=p.parse_args()
    estimate(args.video,np.load(args.data,allow_pickle=False),args.folder)
