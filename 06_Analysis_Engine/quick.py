"""Offline single-video analysis. No credentials, old reviews or cloud inference."""
import base64
import json
from pathlib import Path
import subprocess
import tempfile

import numpy as np
from scipy.ndimage import gaussian_filter1d
from scipy.signal import find_peaks

import auto_track
import track


def measure(d, visibility):
    valid = (d[:,37]>0) & (visibility[:,7:9].mean(1)>.4) & (visibility[:,11:13].mean(1)>.38)
    if valid.sum()<30:
        raise ValueError('Too few reliable poses. Try a closer view.')
    # A weighted filter prevents missing frames from becoming evidence.
    weight = gaussian_filter1d(valid.astype(float),8)
    lean = gaussian_filter1d(d[:,31]*valid,8)/np.maximum(weight,1e-6)
    peaks=[]
    for sign in (1,-1):
        for i in find_peaks(np.r_[0.,sign*lean,0.], height=10, prominence=6, distance=15)[0]-1:
            if weight[i]>.55 and np.sum(sign*lean[max(0,i-12):i+13]>8)>=10:peaks.append(int(i))
    ordered: list[int]=[]
    for i in sorted(peaks):
        if ordered and lean[i]*lean[ordered[-1]]>0:
            if abs(lean[i])>abs(lean[ordered[-1]]):ordered[-1]=i
        else:ordered.append(i)
    edges=[0]
    for a,b in zip(ordered,ordered[1:]):
        edges.append(a+int(np.argmin(abs(lean[a:b]))))
    edges.append(len(d))
    turns=[]
    for k,i in enumerate(ordered):
        a,b=edges[k:k+2]
        ids: np.ndarray = np.flatnonzero(valid[a:b])+a
        if not ids.size:continue
        peak=int(ids[np.argmin(abs(ids-i))])
        full=bool(k and k<len(ordered)-1 and len(ids)>.7*(b-a) and
                  min(weight[a],weight[b-1])>.35 and weight[a:b].min()>.1)
        turns.append(dict(a=a,b=b,p=peak,side=int(np.sign(lean[i])),angle=round(abs(float(lean[i])),1),
                          full=full,coverage=round(100*len(ids)/(b-a))))
    return valid,turns


def report(w,out,progress=print):
    meta=json.loads((w/'source.json').read_text())
    d=np.load(w/'data.npy')
    vis=np.load(w/'raw.npz')['points'][:,:,2]
    ok,turns=measure(d,vis)
    from automatic_views import single_readings
    readings=single_readings(turns,d,vis,ok,w/"poses")
    frames=[]
    for i,row in enumerate(d):
        x,y,h=row[:3]
        pts=row[3:29].reshape(13,2)
        # Visibility is tracked per pair because track.smooth uses screen ordering.
        quality: np.ndarray = np.repeat(vis[i,1:].reshape(6,2).min(1),2)
        show=np.r_[vis[i,0],quality]>.35
        angles=[round(row[31]),*[round(row[j]) if show[7:13].all() and (j<35 or show[1:3].all()) else None for j in range(33,37)]]
        frames.append([round(x),round(y),round(h),angles if ok[i] else None,
                       [list(map(int,p)) if good else None for p,good in zip(pts,show)] if ok[i] else None])
    drills=json.loads((track.E/'drills.json').read_text())
    data=dict(width=meta['width'],height=meta['height'],frames=frames,turns=turns,
              valid=int(ok.sum()),drills=drills,readings=readings)
    progress(92)
    video=w/'mobile.mp4'
    subprocess.run([track.ff,'-v','error','-i',str(w/'Ski-Review.mp4'),'-an','-vf',
                    "scale=w='min(1280,iw)':h='min(1280,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2",
                    '-preset','veryfast','-crf','20','-g','15','-c:v','libx264','-movflags','+faststart',str(video)],check=True)
    text=(track.E/'quick.tpl').read_text().replace('__DATA__',json.dumps(data,ensure_ascii=False,
            separators=(',',':'),allow_nan=False).replace('<','\\u003c')).replace('__VIDEO__',base64.b64encode(video.read_bytes()).decode())
    with out.open('x',encoding='utf8') as f:f.write(text)
    return data


def analyze(source,out,progress=print,point=None,reference=None,edits=None):
    with tempfile.TemporaryDirectory(prefix='ski-') as temp:
        w=Path(temp)/'review'
        if reference is not None:
            import reference_compare
            return reference_compare.generate(source,reference,out,w,progress,point,edits)
        progress(2)
        track.scan(source,w)
        meta=json.loads((w/'source.json').read_text())
        progress(10)
        seed=None
        if point:
            t,x,y=point
            seed=(min((meta['n']-1)//3,round(t*10)),x*meta['width'],y*meta['height'])
        auto_track.locate(w,seed)
        progress(20)
        track.estimate(w,lambda t:progress(20+int(70*t)),retry=True)
        data=report(w,out,progress)
        progress(100)
        return data
