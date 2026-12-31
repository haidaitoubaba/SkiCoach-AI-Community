"""A silent, local phone replay. Both turns run at the same fixed half speed."""
from contextlib import ExitStack
from datetime import date
from functools import lru_cache
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import cv2 as cv
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter1d

import track
from replay_media import read_report
from season_archive import TIMED
from season_store import KEY, REPORT, require

WIDTH,HEIGHT=720,1280
MARGIN=24
PAPER='#f3f7f6'
INK='#102f35'
TEAL='#0a635f'
ORANGE='#c63b13'
FONT=Path('/System/Library/Fonts')


def load(store,name):
    if name=='sample.html':
        import sample_run
        return sample_run.report()
    if name.startswith('saved-') and name.endswith('.html'):
        return store.replay(name[6:-5])
    require(REPORT.fullmatch(name))
    with store.lock:
        sha=store.active[name]['sha256']
    return store.verified_report(name,sha)


def example(turns,side):
    """Same choice as Season.exampleTurn. Never choose by apparent improvement."""
    group=[t for t in turns if t['side']==side]
    if not group:
        return None
    total=sum(t['b']-t['a'] for t in group)
    return min(group,key=lambda t:(abs((t['b']-t['a'])*len(group)-total),t['gap'],-t['coverage'],t['a']))


def pick(info,ids,side=0):
    require(isinstance(ids,list) and 1<=len(ids)<=500 and all(type(i) is int for i in ids))
    selected=[t for t in info['turns'] if t['number'] in ids and t['state'] in TIMED]
    require([t['number'] for t in selected]==sorted(ids))
    choices=[example(selected,s) for s in ([side] if side else [-1,1])]
    return [t for t in choices if t]


def position(current,turn,shape):
    # Smooth only the viewing window. Never invent body coordinates or
    # elapsed time. A gap retains the recorded picture without a skeleton.
    clip=current['frames'][turn['a']:turn['b']]
    ids=[i for i,f in enumerate(clip) if f[3] is not None and f[2]>0]
    require(ids)
    y,x=shape[:2]
    axis=np.arange(len(clip))
    raw=np.array([clip[i][:3] for i in ids],dtype=float)
    raw*=np.array([x/current['width'],y/current['height'],y/current['height']])
    path=np.stack([np.interp(axis,ids,column) for column in raw.T])
    path[:2]=gaussian_filter1d(path[:2],2.2,axis=1,mode='nearest')
    path[2]=gaussian_filter1d(path[2],8,mode='nearest')
    return path.T


def crop(frame,center,w,h):
    x,y,body=map(float,center)
    require(body>0)
    scale=min(h/(1.65*body),w/(1.85*body))
    def shift(c,window,size):
        diff=window-size*scale
        return float(np.clip(window/2-c*scale,min(0,diff),max(0,diff)))
    matrix=np.float32([[scale,0,shift(x,w,frame.shape[1])],[0,scale,shift(y,h,frame.shape[0])]])
    view=cv.warpAffine(frame,matrix,(w,h),flags=cv.INTER_LINEAR,borderValue=(47,41,14))
    return cv.cvtColor(view,cv.COLOR_BGR2RGB)


def source_frame(info,t,i):
    return info.get('sourceRange',[0])[0]+t['a']+min(i,t['b']-t['a']-1)


def timestamp(index):
    return f'{index//1800:02d}:{(index%1800)/30:05.2f}'


@lru_cache(maxsize=30)
def font(size,en=False,bold=False):
    if en:
        return ImageFont.truetype(str(FONT/'Avenir Next.ttc'),size,index=0 if bold else 5)
    return ImageFont.truetype(str(FONT/('STHeiti Medium.ttc' if bold else 'STHeiti Light.ttc')),size,index=1)


def wrap(message,face,width,en):
    words=message.split() if en else list(message)
    space=' ' if en else ''
    lines=[]
    current=''
    for word in words:
        proposed=current+space+word if current else word
        if current and face.getlength(proposed)>width and word not in '。，、！？：；）”':
            lines.append(current)
            current=word.lstrip()
        else:
            current=proposed
    if current:lines.append(current)
    return lines


def canvas(en,headline,action,pair,simulated):
    image=Image.new('RGB',(WIDTH,HEIGHT),PAPER)
    draw=ImageDraw.Draw(image)
    draw.rectangle((0,0,WIDTH,81),fill=INK)
    draw.polygon([(25,56),(45,24),(54,24),(34,56)],fill='white')
    draw.polygon([(39,56),(57,28),(62,36),(49,56)],fill='#bce9e5')
    draw.polygon([(55,56),(64,42),(73,56)],fill='#ff774d')
    draw.text((84,42),'SkiCoach',font=font(32,True,True),anchor='lm',fill='white')
    if simulated:
        label='Example' if en else '示例回放'
    elif pair:
        label='Two runs' if en else '同侧对照'
    else:
        label='One run' if en else '本次回放'
    draw.text((688,42),label+'    ·    0.5×',font=font(26,en,True),anchor='rm',fill='#cbf5ef')
    draw.rectangle((0,939,WIDTH,HEIGHT),fill='white')
    draw.rectangle((MARGIN,972,MARGIN+7,997),fill=ORANGE)
    draw.text((44,986),'NEXT RUN' if en else '下一趟练习',font=font(23,en,True),anchor='lm',fill=ORANGE)
    max_width=WIDTH-2*MARGIN-10
    for size in range(37,24,-1):
        face=font(size,en,True)
        if face.getlength(headline)<=max_width:break
    require(face.getlength(headline)<=max_width)
    draw.text((MARGIN,1041),headline,font=face,anchor='lm',fill=INK)
    for size in range(29,19,-1):
        face=font(size,en)
        lines=wrap(action,face,max_width,en)
        step=round(size*1.44)
        if len(lines)*step<=171:break
    require(0<len(lines)*step<=171)
    for i,line in enumerate(lines):
        require(face.getlength(line)<WIDTH-2*MARGIN+18)
        draw.text((MARGIN,1095+i*step),line,font=face,anchor='lm',fill=INK)
    return image


class Lane:
    def __init__(self,info,path,t,en,slot,total,stack):
        self.info,self.t,self.en=info,t,en
        self.count=t['b']-t['a']
        require(30<=self.count<=900)
        self.top=95+slot*417
        self.height=331 if total==2 else 748
        self.width=WIDTH-2*MARGIN
        self.cap=cv.VideoCapture(str(path))
        stack.callback(self.cap.release)
        require(self.cap.isOpened())
        if t['a']:
            require(self.cap.set(cv.CAP_PROP_POS_FRAMES,t['a']))
            require(round(self.cap.get(cv.CAP_PROP_POS_FRAMES))==t['a'])
        self.picture=None
        self.trajectory=None

    def label(self,base,role):
        draw=ImageDraw.Draw(base)
        t=self.t
        name=('Left lean' if t['side']==-1 else 'Right lean') if self.en else (
            '画面左倾' if t['side']==-1 else '画面右倾')
        number=f"Turn {t['number']}" if self.en else f"第 {t['number']} 弯"
        phrase=' · '.join(p for p in (role,name,number) if p)
        for size in range(25,17,-1):
            face=font(size,self.en,True)
            if face.getlength(phrase)<=self.width-134:break
        require(face.getlength(phrase)<=self.width-134)
        draw.text((MARGIN,self.top+26),phrase,fill=INK,font=face,anchor='lm')
        value=f'{self.count/30:.2f}'+(' s' if self.en else ' 秒')
        draw.text((WIDTH-MARGIN,self.top+26),value,fill=TEAL,font=font(27,self.en,True),anchor='rm')

    def paint(self,current,i):
        if i<self.count:
            ok,frame=self.cap.read()
            require(ok)
            if self.trajectory is None:
                self.trajectory=position(self.info,self.t,frame.shape)
            pixels=crop(frame,self.trajectory[i],self.width,self.height)
            self.picture=Image.fromarray(pixels)
        assert self.picture is not None
        y=self.top+52
        current.paste(self.picture,(MARGIN,y))
        draw=ImageDraw.Draw(current)
        low=y+self.height
        draw.rectangle((MARGIN,low,MARGIN+self.width-1,low+6),fill='#c0dbda')
        draw.rectangle((MARGIN,low,MARGIN+round(self.width*min(i+1,self.count)/self.count)-1,low+6),fill=TEAL)
        at=source_frame(self.info,self.t,i)
        stamp=('Source  ' if self.en else '原片  ')+timestamp(at)
        badge(draw,stamp,self.en,MARGIN+12,low-33,INK)
        if i>=self.count:
            badge(draw,'Held at end' if self.en else '弯尾定格',self.en,WIDTH-MARGIN-12,low-33,ORANGE,True)


def badge(draw,label,en,x,y,bg,right=False):
    face=font(22,en,True)
    width=int(face.getlength(label))+24
    if right:x-=width
    draw.rounded_rectangle((x,y-20,x+width,y+20),radius=6,fill=bg)
    draw.text((x+12,y+1),label,anchor='lm',font=face,fill='white')


def encode(folder,sources,options):
    require(1<=len(sources)<=2)
    lang=options['english']
    paired=bool(options.get('previous'))
    base=canvas(lang,options['title'],options['action'],paired,options['name']=='sample.html')
    with ExitStack() as stack:
        lanes=[Lane(info,video,t,lang,i,len(sources),stack) for i,(info,video,t) in enumerate(sources)]
        for i,lane in enumerate(lanes):
            role=(('Before','Now') if lang else ('上次','本次'))[i] if paired else ''
            if paired:
                role+=' '+(options['earlierDate'] if not i else options['date'])
            elif options.get('date') and options['name']!='sample.html':
                role=options['date']
            lane.label(base,role)
        movie=folder/'turns.mp4'
        # Each input frame appears once. 15 fps from a 30 fps source is
        # exactly half speed. The shorter lane holds its last real frame.
        with subprocess.Popen([track.ff,'-v','error','-nostdin','-f','rawvideo','-pix_fmt','rgb24',
              '-s',f'{WIDTH}x{HEIGHT}','-r','15','-i','-','-an','-c:v','libx264','-threads','2',
              '-pix_fmt','yuv420p','-crf','20','-preset','veryfast','-movflags','+faststart',
              str(movie)],stdin=subprocess.PIPE) as writer:
            assert writer.stdin is not None
            for i in range(max(lane.count for lane in lanes)+15):
                frame=base.copy()
                for lane in lanes:
                    lane.paint(frame,i)
                writer.stdin.write(frame.tobytes())
            writer.stdin.close()
            require(writer.wait(timeout=25)==0)
        return movie.read_bytes()


def create(store,options):
    require(isinstance(options,dict) and set(options)-{'date'}=={
        'name','ids','clip','english','title','action','side','previous','revision'})
    name=options['name']
    require(isinstance(name,str) and type(options['english']) is bool)
    for key,limit in [('title',70),('action',240)]:
        value=options[key]
        require(isinstance(value,str) and 0<len(value)<=limit and value.isprintable())
    side=options['side']
    require(type(side) is int and side in (-1,0,1))
    recorded=options.get('date','')
    require(isinstance(recorded,str) and (not recorded or (
        len(recorded)==10 and date.fromisoformat(recorded).isoformat()==recorded)))
    with TemporaryDirectory(prefix='ski-phone-') as tmp:
        folder=Path(tmp)
        info,path=read_report(load(store,name),folder,'current.mp4')
        require(info['clip']==options['clip'])
        selected=pick(info,options['ids'],side)
        sources=[(info,path,t) for t in selected]
        if side:
            key=options['previous']
            require(name!='sample.html' and selected and isinstance(key,str) and KEY.fullmatch(key))
            history=store.listing()
            if history['revision']!=options['revision'] or history['unreadable']:
                raise FileExistsError('Reload the season to verify this pair')
            prior=next((d for d in history['days'] if d['clip']==key),None)
            require(prior and not prior.get('replayOnly') and key!=info['clip'] and prior['method']==info['method'])
            old,video=read_report(store.replay(key),folder,'earlier.mp4')
            assert prior is not None
            chosen=pick(old,[r['num'] for r in prior['turns']],side)
            require(chosen and old['clip']==key)
            require(recorded and recorded>=prior['date'])
            options=dict(options,earlierDate=prior['date'])
            sources.insert(0,(old,video,chosen[0]))
        else:
            require(options['previous'] is None)
        movie=encode(folder,sources,options)
        if side and store.listing()['revision']!=options['revision']:
            raise FileExistsError('Season changed during encoding')
        return movie
