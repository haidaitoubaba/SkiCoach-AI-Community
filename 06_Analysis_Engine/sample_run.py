"""Local onboarding example. Never reads, writes or registers a personal run."""
from pathlib import Path
import hashlib
import json
import tempfile
import threading

import cv2 as cv
import numpy as np
import pose_compare

ENGINE=Path(__file__).resolve().parent
BONES = [(0,1),(0,2),(1,2),(1,3),(2,4),(3,5),(4,6),(1,7),(2,8),(7,8),
         (7,9),(8,10),(9,11),(10,12)]


def season_example(root, output):
    """Three simulated snow days. No camera, model weights or archived records."""
    import quick
    import track
    import subprocess

    def sample(durations, date):
        values = []
        for j, frames in enumerate(durations):
            lean = np.sin(np.arange(frames)*np.pi/frames)*(-1)**j
            for s in lean:
                p = np.array([[160+29*s,67],[137+24*s,99],[183+24*s,99],
                              [121+19*s,122],[199+19*s,122],[102+12*s,143],[218+12*s,143],
                              [146+9*s,152],[174+9*s,152],[144-8*s,188],[176-8*s,188],
                              [139-21*s,223],[181-21*s,223]])
                values.append([270-126*s,320,260,*p.ravel(),*pose_compare.angles(p),1])
        data = np.array(values)
        valid, turns = quick.measure(data,np.ones((len(data),13)))
        key = hashlib.sha256(data.tobytes()).hexdigest()
        evidence = quick.evidence({'sha256':key},data,valid)
        day = dict(**evidence, date=date, frames=len(data), method='auto', practice='tried',
                   pitch='gentle', snow='groomed', task='medium', view='toward',
                   turns=[dict(num=t['number'],a=t['a'],b=t['b'],p=t['p'],side=t['side'],
                               gap=0,coverage=100,reviewed=False,span=t['span']) for t in turns if t['full']])
        return day, data, turns

    first = sample([75,109,201,111,199,110,200,75],'2025-01-04')[0]
    first['practice'] = 'new'
    first['drill'] = 'balance'
    second = sample([81,148,159,151,157,150,158,80],'2025-01-11')[0]
    second['drill'] = 'retain'
    second['feedbackFor'] = [first['clip'],first['drill']]
    now,data,turns = sample([72,154,152,155,153,154,152,77],'2025-01-18')
    video=root/'synthetic.mp4'
    frames=[]
    with subprocess.Popen([track.ff,'-v','error','-f','rawvideo','-pix_fmt','bgr24','-s','540x640',
                           '-r','30','-i','-','-an','-c:v','libx264','-pix_fmt','yuv420p',
                           '-g','15','-preset','veryfast',str(video)],stdin=subprocess.PIPE) as proc:
        if proc.stdin is None:
            raise RuntimeError('Video encoder unavailable')
        for i,row in enumerate(data):
            x,y,h = row[:3]
            pts=row[3:29].reshape(13,2)
            im: np.ndarray = np.full((640,540,3),(243,240,222),np.uint8)
            for k in range(0,680,55):
                yy=(k-i*2)%680
                cv.line(im,(0,yy),(540,yy-35),(232,228,206),2,cv.LINE_AA)
            for xx in (50,490):
                for yy in range(-90,740,128):
                    start=(yy-i*2)%768-64
                    cv.line(im,(xx,start),(xx,start+52),(138,105,63),4,cv.LINE_AA)
                    cv.rectangle(im,(xx,start),(xx+18,start+14),(45,123,215),-1)
            q=np.rint((pts-[160,148])*h/168+[x,y]).astype(np.int32)
            for foot in q[11:]:
                delta=np.array([round(-20*np.cos(i*np.pi/154)),36])
                cv.line(im,foot-delta,foot+delta,(35,108,222),9,cv.LINE_AA)
            for a,b in BONES:
                cv.line(im,q[a],q[b],(81,57,18),15,cv.LINE_AA)
            cv.circle(im,q[0],21,(78,55,19),-1,cv.LINE_AA)
            proc.stdin.write(im.tobytes())
            angles=[round(row[j]) for j in (31,33,34,35,36)]
            frames.append([round(x),round(y),round(h),angles,np.rint(pts).astype(int).tolist()])
        proc.stdin.close()
        if proc.wait():
            raise RuntimeError('Could not encode demo')
    payload=dict(width=540,height=640,frames=frames,turns=turns,valid=len(data),
                 readings=[None]*len(data),drills=json.loads((ENGINE/'drills.json').read_text()),
                 method='auto',clip=now['clip'],signature=now['signature'],
                 synthetic=dict(date=now['date'],days=[first,second]))
    quick.render(payload,video,output)


_lock=threading.Lock()
_page: bytes | None=None


def report():
    """Render once per launcher. No permanent sample folder or network."""
    global _page
    with _lock:
        if _page is None:
            with tempfile.TemporaryDirectory(prefix='ski-sample-') as tmp:
                root=Path(tmp)
                target=root/'sample.html'
                season_example(root,target)
                _page=target.read_bytes()
        return _page
