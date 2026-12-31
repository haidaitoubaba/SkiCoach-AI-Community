"""Generate an offline synthetic two-turn report. No personal files or network access."""
import argparse
import hashlib
import json
import sys
import tempfile
from pathlib import Path

import cv2 as cv
import numpy as np

ENGINE = Path(__file__).resolve().parents[1] / '06_Analysis_Engine'
sys.path.insert(0, str(ENGINE))
import camera
import cycles
import pose_compare
import trajectory
from sample_run import season_example

N = 120
TAG = '2000-01-01'
BONES = [(0,1),(0,2),(1,2),(1,3),(2,4),(3,5),(4,6),(1,7),(2,8),(7,8),
         (7,9),(8,10),(9,11),(10,12)]


def make(root, output):
    folder = root/'04_Progress_History'/TAG
    folder.mkdir(parents=True)
    video = root/'02_Video_Analysis'/TAG/'Ski-Review.mp4'
    video.parent.mkdir(parents=True)
    writer = cv.VideoWriter(str(video), cv.VideoWriter.fourcc(*'mp4v'), 30, (540,780))
    if not writer.isOpened():
        raise RuntimeError('OpenCV requires MP4 support')
    bg: np.ndarray = np.full((780,540,3), (244,239,224), np.uint8)
    rng = np.random.default_rng(140)
    for x,y in rng.integers([0,0],[540,780],size=(2000,2)):
        cv.circle(bg,(int(x),int(y)),1,(213,205,179),-1)
    for x in (60,480):
        for y in range(20,780,84):
            cv.line(bg,(x,y),(x,y+35),(131,91,43),3)
            cv.rectangle(bg,(x,y),(x+17,y+10),(43,123,215),-1)
    cv.putText(bg,'SYNTHETIC   /   01 + 02',(110,42),cv.FONT_HERSHEY_SIMPLEX,.7,(111,84,44),2)
    data, estimates = [], []
    try:
        for i in range(N):
            s=np.sin(i*np.pi/60)
            x,y=270-124*s,154+3.9*i
            p=np.array([[160+24*s,67],[137+19*s,99],[183+19*s,99],
                        [121+15*s,122],[199+15*s,122],[102+10*s,143],[218+10*s,143],
                        [146+9*s,152],[174+9*s,152],[144-8*s,188],[176-8*s,188],
                        [139-17*s,223],[181-17*s,223]])
            data.append([x,y,168,*p.ravel(),*pose_compare.angles(p),1])
            other=p+rng.normal(0,0.65,p.shape)
            if 100<=i<111:
                other[11,0]-=20  # deliberate disagreement for the review UI
            estimates.append(np.c_[other,np.full(13,.96)])
            im=bg.copy()
            q=np.rint(p+[x-160,y-148]).astype(np.int32)
            for foot in q[11:]:
                delta=np.array([round(-17*np.cos(i*np.pi/60)),23])
                cv.line(im,foot-delta,foot+delta,(35,108,222),6,cv.LINE_AA)
            for a,b in BONES:
                cv.line(im,q[a],q[b],(81,57,18),10,cv.LINE_AA)
            for pt in q[1:]:
                cv.circle(im,pt,5,(138,133,10),-1,cv.LINE_AA)
            cv.circle(im,q[0],14,(78,55,19),-1,cv.LINE_AA)
            writer.write(im)
    finally:
        writer.release()
    d=np.array(data)
    source=folder/'data.npy'
    np.save(source,d)
    goals=json.loads((ENGINE/'goals.json').read_text())
    turns=[dict(starts=list(range(k,k+60,12)),side=sign,peak=k+30,complete=True,
                pole=None,pole_note=None,notes=[g[0] for g in goals]) for k,sign in [(0,1),(60,-1)]]
    review=dict(id=TAG,width=540,height=780,n=N,fps=30,focus=30,axes=[],joint=[],
                goals=goals,turns=turns,task=['合成演示','Synthetic demo'],view=['固定机位','Fixed camera'])
    (folder/'review.json').write_text(json.dumps(review))
    cache=root/'sample.npz'
    np.savez(cache,digest=hashlib.sha256(source.read_bytes()).hexdigest(),
             boxes=np.tile([82,60,238,232,.98],(N,1,1)),poses=np.array(estimates)[:,None])
    run=pose_compare.build(root,TAG,cache)
    motion=root/'motion'
    camera.estimate(video,d,motion)
    run['route']=trajectory.analyze(run,d,motion,video)
    if not all(t['stats'] for t in run['route']['turns']) or run['turns'][1]['state'][45]!='review':
        raise RuntimeError('Expected two reversals and the deliberate ankle discrepancy')
    cycles.render([run],output)
    if output.read_text().count('id="modelControls"') != 1:
        raise RuntimeError('The pose comparison needs one model controls container')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    parser.add_argument('--season', action='store_true', help='Simulate three training days')
    args=parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        (season_example if args.season else make)(Path(tmp),args.output)
