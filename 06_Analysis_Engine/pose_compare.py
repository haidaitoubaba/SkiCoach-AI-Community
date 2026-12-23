"""Compare archive landmarks and an independent pose pass in the same tracked crop."""
import argparse
import re
import hashlib
import json
from pathlib import Path

import numpy as np
from scipy.ndimage import gaussian_filter1d, median_filter

import cycles

HEIGHT = 168
TOLERANCE = 0.06
MIN_CONF = .55
CORE = [1,2,7,8,11,12]


def track(boxes, poses):
    """Choose the person nearest the seed and recent hip motion. Flag overlapping boxes."""
    n = len(boxes)
    selected = np.zeros((n,13,3))
    ids = np.full(n,-1)
    overlap: np.ndarray = np.zeros((n,13),bool)
    prediction = np.array([160.,148.])
    for i, candidates in enumerate(boxes):
        costs = []
        for j,(x,y,u,v,confidence) in enumerate(candidates):
            if confidence < .30 or not 90 < v-y < 250:
                continue
            hip = poses[i,j,7:9,:2].mean(axis=0)
            center = np.array([(x+u)/2,(v+y)/2])
            if np.linalg.norm(hip-[160,148])>62 or np.linalg.norm(center-[160,148])>65:
                continue
            cost = (np.linalg.norm(hip-prediction) + .6*np.linalg.norm(center-[160,148])
                    + .22*abs(v-y-HEIGHT) + 20*(1-confidence))
            costs.append((cost,j,hip))
        costs.sort(key=lambda c:c[0])
        if not costs or (len(costs)>1 and costs[1][0]-costs[0][0]<10):
            prediction = np.array([160.,148.])
            continue
        _,j,hip = costs[0]
        prediction = hip*.8+prediction*.2
        ids[i] = j
        selected[i] = poses[i,j]
        for k,(x,y,u,v,confidence) in enumerate(candidates):
            if k==j or confidence<.3:
                continue
            xx,yy = selected[i,:,:2].T
            overlap[i] |= (xx>=x)&(xx<=u)&(yy>=y)&(yy<=v)
    # The original archive stores pairs in screen order, not anatomical order.
    for j in range(1,13,2):
        swap = selected[:,j,0] > selected[:,j+1,0]
        for arr in (selected,overlap):
            arr[swap,j:j+2] = arr[swap,j:j+2][:,::-1]
    return selected, overlap, ids


def smooth(points, valid):
    """Match the archived filter without smoothing through rejected observations."""
    out = points.copy()
    for j in range(points.shape[1]):
        cuts = np.flatnonzero(np.diff(np.r_[False, valid[:,j], False]))
        for a,b in cuts.reshape(-1,2):
            block = median_filter(points[a:b,j],(5,1))
            out[a:b,j] = gaussian_filter1d(block,1.6,axis=0)
    return out


def angles(p):
    def angle(x,y,z):
        a,b = x-y,z-y
        return np.degrees(np.arccos(np.clip(a@b/(np.linalg.norm(a)*np.linalg.norm(b)+1e-6),-1,1)))
    def tilt(v):
        return np.degrees(np.arctan2(v[0],-v[1]))
    a,b,c = [p[j:j+2].mean(axis=0) for j in [1,7,11]]
    return [tilt(a-b),tilt(b-c),tilt(a-c),tilt([p[2,1]-p[1,1],p[1,0]-p[2,0]]),
            *[angle(p[j],p[j+2],p[j+4]) for j in (7,8)],
            *[angle(p[j],p[j+6],p[j+8]) for j in (1,2)]]


def evaluate(d, boxes, poses):
    raw, blocked, ids = track(boxes,poses)
    xy = raw[:,:,:2]
    valid = (raw[:,:,2]>=MIN_CONF)&~blocked&(xy>0).all(2)&(xy<320).all(2)
    # Reject isolated high-velocity spikes when the adjacent frames agree.
    speed = np.linalg.norm(np.diff(xy,axis=0),axis=2)
    spike = ((speed[:-1]>HEIGHT*.14)&(speed[1:]>HEIGHT*.14)
             &(np.linalg.norm(xy[:-2]-xy[2:],axis=2)<HEIGHT*.1)&valid[:-2]&valid[2:])
    valid[1:-1] &= ~spike
    new = smooth(xy,valid)
    old = d[:,3:29].reshape(-1,13,2)
    distance = np.linalg.norm(old-new,axis=2)/HEIGHT
    agree = valid & (distance<=TOLERANCE) & (d[:,37:38]>0)
    return new, valid, agree, distance, raw[:,:,2], blocked, ids, spike


def summarize(d, results):
    new,valid,agree,dist,conf,blocked,ids,spike = results
    baseline = d[:,37].astype(bool)
    usable = valid[:,CORE].all(1)
    both = baseline & usable
    matched = agree[:,CORE].all(1)
    diffs = np.array([angles(p)[:2] for p in new[both]]) if both.any() else None
    return dict(total=len(d), old=int(baseline.sum()), new=int(usable.sum()),
                onlyOld=int((baseline&~usable).sum()), onlyNew=int((~baseline&usable).sum()),
                paired=int(both.sum()), matched=int(matched.sum()),
                overlap=int(blocked[:,1:].any(1).sum()), secondary=int((ids>0).sum()),
                median=np.round(np.median(abs(d[both,29:31]-diffs),axis=0),2).tolist() if both.any() else [])


def display_pose(p,mask):
    return [round(float(x),2) if ok else None for row,ok in zip(p,mask) for x in row]


def metrics(d, p, mask, side, joint, axis):
    row = np.r_[d[:3],p.ravel(),angles(p),1]
    vals = cycles.measure(row,side,joint,axis)
    needs = [[1,2,7,8],[7,8,11,12],CORE,[1,2],[1,2,5,6],[11,12],[]]
    order = (1,0) if side==1 else (0,1)
    needs += [[x+k for x in triple] for triple in [(7,9,11),(1,7,9)] for k in order]
    return [v if mask[req].all() else None for v,req in zip(vals,needs)]


def sample_check(path, d, new, valid):
    """Approximate screen-order wrist/ankle labels on unannotated 320px crops."""
    labels = json.loads(path.read_text())
    error: list[list[list[float]]] = [[],[]]
    frames = set()
    for key, marks in labels.items():
        i = int(key)
        if not 0 <= i < len(d) or len(marks)!=4:
            raise ValueError('Expected four marks per sampled frame')
        for k, mark in zip([5,6,11,12],marks):
            if mark is None or not valid[i,k] or not d[i,37]:
                continue
            frames.add(i)
            old = d[i,3:29].reshape(13,2)
            error[int(k>6)].append([np.linalg.norm(p[k]-mark) for p in (old,new[i])])
    if not all(error):
        raise ValueError('Need paired samples for both wrists and ankles')
    return dict(frames=len(frames), sampled=len(labels), groups=[
        dict(n=len(g),median=np.median(g,axis=0).round(2).tolist()) for g in error])


def compare_path(data, path):
    if path.shape != (len(data),4) or not np.isfinite(path).all():
        raise ValueError('Invalid auto-follow track')
    offset = (path[:,:2]-data[:,:2])/data[:,2:3]
    delta = np.linalg.norm(offset,axis=1)*100
    return dict(detected=int(path[:,3].sum()), median=round(float(np.median(delta)),1),
                p95=round(float(np.percentile(delta,95)),1), worst=int(delta.argmax()),
                path=np.c_[offset,path[:,2]/data[:,2],path[:,3],delta].round(4).tolist())


def validate_cache(n, boxes, poses):
    if (boxes.ndim != 3 or boxes.shape[0] != n or not boxes.shape[1]
            or boxes.shape[2] != 5 or poses.shape != (*boxes.shape[:2],13,3)):
        raise ValueError('Expected boxes [N,K,5] and poses [N,K,13,3]')
    for array in (boxes, poses):
        if array.dtype.kind not in 'fiu' or not np.isfinite(array).all():
            raise ValueError('Expected finite numeric detections')
        if ((array[..., -1] < 0) | (array[..., -1] > 1)).any():
            raise ValueError('Expected scores in [0,1]')


def build(root, tag, cache, labels=None, follow=None):
    if not re.fullmatch(r'\d{4}-\d{2}-\d{2}(-[A-Za-z0-9_-]+)?',tag):
        raise ValueError('Invalid run ID')
    folder = root/'04_Progress_History'/tag
    source = folder/'data.npy'
    d = np.load(source,allow_pickle=False)
    with np.load(cache,allow_pickle=False) as f:
        if str(f['digest']) != hashlib.sha256(source.read_bytes()).hexdigest():
            raise ValueError('Pose cache does not match archive')
        boxes, poses = f['boxes'], f['poses']
        validate_cache(len(d), boxes, poses)
        results = evaluate(d, boxes.astype(float), poses.astype(float))
    new,valid,agree,dist,conf,blocked,ids,spike = results
    r = json.loads((folder/'review.json').read_text())
    run = cycles.load_run(root,tag,include_partial=True)
    run['audit'] = summarize(d,results)
    if follow:
        run['follow'] = compare_path(d,np.load(follow,allow_pickle=False))
    if labels:
        run['audit']['check'] = sample_check(labels,d,new,valid)
    print(run['audit'])
    for t in run['turns']+run['extra']:
        for key in ('secondary','checked','yMetrics','cMetrics','quality','state'):
            t[key] = []
        for j,i in enumerate(range(t['edges'][0],t['edges'][-1])):
            baseline = bool(d[i,37])
            use = valid[i,CORE].all()
            match = agree[i,CORE].all()
            state = ('blocked' if blocked[i,1:].any() else
                     'agree' if match else 'review' if use and baseline else
                     'new' if use else 'old' if baseline else 'missing')
            t['state'].append(state)
            t['quality'].append([[round(float(conf[i,k]),2),
                                  round(float(dist[i,k]*100),1) if baseline and valid[i,k] else None,
                                  int(blocked[i,k])] for k in range(13)])
            # Checked view retains original estimates only where independently supported.
            old = d[i,3:29].reshape(13,2)
            joint = any(a<=i<b for a,b in r['joint'])
            for key,points,mask,field in [('secondary',new[i],valid[i],'yMetrics'),
                                          ('checked',old,agree[i],'cMetrics')]:
                t[key].append(display_pose(points,mask) if mask[1:].any() else None)
                t[field].append(metrics(d[i],points,mask,t['side'],joint,t['axes'][j]))
    return run


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('id')
    parser.add_argument('--root', type=Path, default=cycles.ENGINE.parent)
    parser.add_argument('--cache', type=Path, required=True)
    parser.add_argument('--labels',type=Path)
    parser.add_argument('--follow',type=Path)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    cycles.render([build(args.root,args.id,args.cache,args.labels,args.follow)],args.output)
