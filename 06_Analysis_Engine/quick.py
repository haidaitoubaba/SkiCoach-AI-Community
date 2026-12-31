"""Offline single-video analysis. No credentials, old reviews or cloud inference."""
import base64
import json
import hashlib
from pathlib import Path
import analysis_control
import tempfile

import cv2 as cv
import numpy as np
import turn_windows

from analysis_session import AnalysisSession
import track


def measure(d, visibility, custom=''):
    valid = turn_windows.visible_lean(d, visibility)
    if valid.sum() < 30:
        raise ValueError('可用姿态不足一秒，请换用清晰近景 / Too few reliable poses. Try a closer view.')
    turns, audit = turn_windows.segments(d, custom, visible=valid)
    if custom.strip() and any(not r['number'] for r in audit):
        bad = ', '.join(str(i+1) for i, r in enumerate(audit) if not r['number'])
        raise ValueError(f'请复核边界或缺失帧，行号 / Check interval or missing frames on lines {bad}')
    turn_windows.timing_ranges(d,valid,turns,manual=bool(custom.strip()))
    return valid, turns


def evidence(meta, data, reliable):
    """Portable duplicate check. No filenames or raw pose arrays in the journal."""
    key = hashlib.sha256(('ski-season-1/' + meta['sha256']).encode()).hexdigest()[:32]
    count=min(120,max(1,len(data)//8))
    # Equal time bins prevent a long rounding drift on short phone edits.
    edges=np.rint(np.linspace(0,len(data),count+1)).astype(int)
    signature: list[int | None]=[]
    framing: list[int | None]=[]
    width=meta.get('width')
    for a,b in zip(edges,edges[1:]):
        ok=reliable[a:b]
        if not len(ok) or ok.mean()<.5:
            signature.append(None)
            framing.append(None)
            continue
        samples=data[a:b][ok]
        signature.append(round(float(np.median(samples[:,31]))))
        if width:
            # Quantized horizontal midpoint in percent, no images or joint coordinates.
            x=round(float(np.median(samples[:,0]))*100/width)-50
            framing.append(max(-50,min(50,x)))
    result=dict(clip=key,signature=signature)
    if width:
        result['framing']=framing
    return result


def turn_previews(data,video):
    """Pick a visible frame near each peak for the private report only."""
    selected={}
    frames=data.get('frames',[])
    for t in data.get('turns',[]):
        if not t['edges']:
            continue
        p=t['p']
        window=range(max(t['a'],p-6),min(t['b'],p+7))
        index=min((i for i in window if frames[i][3] is not None),key=lambda i:abs(i-p),default=None)
        if index is not None:
            selected[index]=t['number']
    if not selected:
        return {}
    caps=cv.VideoCapture(str(video))
    result={}
    try:
        for i in range(max(selected)+1):
            if not caps.grab():break
            if i not in selected:continue
            ok,image=caps.retrieve()
            if not ok:continue
            height,width=image.shape[:2]
            u,v,h=frames[i][:3]
            x=round(u*width/data['width'])
            y=round(v*height/data['height'])
            size=max(1,round(1.85*h*height/data['height']))
            sy=min(size,height)
            sx=min(round(sy*1.24),width)
            x=min(max(x-sx//2,0),width-sx)
            y=min(max(y-sy//2,0),height-sy)
            picture=image[y:y+sy,x:x+sx]
            scale=min(354/sx,285/sy)
            thumb=cv.resize(picture,(max(1,round(sx*scale)),max(1,round(sy*scale))),
                            interpolation=cv.INTER_AREA if scale<1 else cv.INTER_LINEAR)
            ok,buf=cv.imencode('.jpg',thumb,[cv.IMWRITE_JPEG_QUALITY,81])
            if ok:
                result[selected[i]]=dict(frame=i,image=base64.b64encode(buf).decode())
    finally:
        caps.release()
    return result


def replay_html(data, video_bytes):
    """Only render with this installation’s templates."""
    import experience
    template = experience.load('quick')
    for name in ('review_style','review_player','season','season_rules','season_ui','practice','practice_copy','pocket','hand_review','level'):
        template = template.replace('<!--'+name+'-->', (track.E/(name+'.tpl')).read_text())
    template = experience.assemble(template,'replay')
    payload = json.dumps(data,ensure_ascii=False,separators=(',',':'),allow_nan=False)
    return template.replace('__VIDEO__',base64.b64encode(video_bytes).decode()).replace(
        '__DATA__',payload.replace('<', r'\u003c'))


def render(data, video, out):
    text = replay_html(dict(data,previews=turn_previews(data,video)),video.read_bytes())
    with out.open('x',encoding='utf8') as f:
        f.write(text)


def report(w,out,progress=print,custom=''):
    meta=json.loads((w/'source.json').read_text())
    d=np.load(w/'data.npy')
    vis=np.load(w/'raw.npz')['points'][:,:,2]
    section=track.focus_info(w,custom)
    ok,turns=measure(d,vis,custom)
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
              valid=int(ok.sum()),drills=drills,readings=readings,
              method='manual' if custom.strip() else 'auto', **evidence(meta,d,ok),**section)
    for key in ('sourceRange','holds'):
        if key in meta:
            data[key]=meta[key]
    progress(92)
    video=w/'mobile.mp4'
    if not video.exists():
        # Stage privately. A stopped encoder must never become a cache hit.
        with tempfile.TemporaryDirectory(dir=w) as staging:
            created=Path(staging)/video.name
            analysis_control.media([track.ff,'-v','error','-i',str(w/'Ski-Review.mp4'),'-an','-vf',
                            "scale=w='min(1280,iw)':h='min(1280,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2",
                            '-preset','veryfast','-crf','20','-g','15','-c:v','libx264','-movflags','+faststart',str(created)],check=True)
            created.rename(video)
    render(data,video,out)
    return data


def analyze(source,out,progress=print,point=None,reference=None,edits=None,reference_point=None,*,session=None,windows=(None,None)):
    """Window, skier pick and manual times use the original recording clock."""
    import source_range
    windows=source_range.pair(windows,reference is not None)
    # Use source time until the actual first picture is known.
    edits=edits or ('','')
    runs=session if session is not None else AnalysisSession()
    try:
        if reference is not None:
            import reference_compare
            return reference_compare.generate(source,reference,out,runs,progress,point,edits,reference_point,windows=windows)
        runs.drop(1)
        w,meta=runs.prepare(0,source,point,progress,(2,10,20,90),window=windows[0])
        _,custom=source_range.local(None,edits[0],meta.get('sourceRange'))
        data=report(w,out,progress,custom)
        progress(100)
        return data
    finally:
        if session is None:
            runs.close()
