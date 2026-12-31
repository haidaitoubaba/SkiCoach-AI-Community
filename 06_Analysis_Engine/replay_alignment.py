"""Estimate one small reframing for an edited replay, never a moving target.

Only background features contribute. The same transform must apply to every
moment, including the early and late control pictures. Originals are untouched.
"""
import cv2 as cv
import numpy as np


def background_motion(first,second,box):
    height,width=first.shape
    # Stay clear of frame borders, the skier and both ski poles.
    mask=np.zeros_like(first)
    mask[9:-9,9:-9]=255
    x,y,size=box
    u,v=round(width*x),round(height*y)
    extent=round(height*size*.88)
    cv.rectangle(mask,(u-extent,v-extent),(u+extent,v+extent),0,-1)
    points=cv.goodFeaturesToTrack(first,124,.012,7,mask=mask)
    if points is None or len(points)<12:
        return None
    # Verify the reverse correspondence before estimating a shared crop.
    moved,ok,_=cv.calcOpticalFlowPyrLK(first,second,points,None,winSize=(19,19),maxLevel=3)
    back,returned,_=cv.calcOpticalFlowPyrLK(second,first,moved,None,winSize=(19,19),maxLevel=3)
    valid=(ok[:,0]>0)&(returned[:,0]>0)&(np.linalg.norm(points-back,axis=2)[:,0]<1.1)
    if valid.sum()<10:
        return None
    matrix,votes=cv.estimateAffinePartial2D(points[valid],moved[valid],
                                           ransacReprojThreshold=1.4,maxIters=200)
    if matrix is None or votes.sum()<max(9,.52*valid.sum()):
        return None
    centre=np.array([(width-1)/2,(height-1)/2])
    dx,dy=(matrix[:,:2]@centre+matrix[:,2]-centre)/max(width,height)
    return np.array([matrix[0,0],matrix[1,0],dx,dy])


def common_transform(frames,scores):
    """Require repeated evidence for scale and rotation. Suppress unstable pans."""
    transforms=[]
    for (_,box,picture,others),(_,values) in zip(frames,scores):
        best=max(range(-6,7),key=lambda i:(values[i],-abs(i)))
        motion=background_motion(picture,others[best],box)
        if motion is not None and np.all(np.isfinite(motion)):
            transforms.append(motion)
    if len(transforms)<3:
        return None
    fitted=np.asarray(transforms)
    centre=np.median(fitted,axis=0)
    stable=np.max(abs(fitted[:,:2]-centre[:2]),axis=1)<.013
    if stable.sum()<max(3,len(fitted)*.5):
        return None
    fitted=fitted[stable]
    fit=np.median(fitted,axis=0)
    # A fractional timing shift in a panning shot can move the background
    # differently every time. In that case test a centred crop only.
    same=np.max(abs(fitted[:,2:]-fit[2:]),axis=1)<.006
    if same.sum()<max(3,len(fitted)*.5):
        fit[2:]=0
    else:
        fit[2:]=np.median(fitted[same,2:],axis=0)
    fit[2:][abs(fit[2:])<.002]=0
    difference=abs(fit-[1,0,0,0])
    if difference.max()<.002 or np.any(difference>[.10,.058,.038,.038]):
        return None
    s,r,dx,dy=fit
    height,width=frames[0][2].shape
    centre=np.array([(width-1)/2,(height-1)/2])
    linear=np.array([[s,-r],[r,s]])
    return np.c_[linear,centre-linear@centre+np.array([dx,dy])*max(width,height)]
