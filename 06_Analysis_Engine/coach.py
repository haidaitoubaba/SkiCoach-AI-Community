"""Local ski review, with human-reviewed phase and coaching annotations."""
from pathlib import Path
import json, re, sys, html, shutil, zipfile, tempfile, base64, os, subprocess, datetime, io, csv
from track import E,ff,digest,save,cv,np
from PIL import Image, ImageDraw,ImageFont
ROOT=E.parent
H=ROOT/'04_Progress_History'
A=ROOT/'02_Video_Analysis'
BONES=[[1,2],[1,3],[3,5],[2,4],[4,6],[1,7],[2,8],[7,8],[7,9],[9,11],[8,10],[10,12]]
SKILLS=[['动态平衡','Balance'],['转向控制','Steering'],['立刃','Edging'],['压力管理','Pressure management'],['动作协调','Coordination'],['上下身分离','Separation'],['弯型一致性','Turn consistency'],['点杖','Pole timing'],['小回转','Short turns'],['蘑菇雪道','Bumps']]
def read(path):return json.loads(path.read_text())
def js(obj):return json.dumps(obj,ensure_ascii=False,separators=(',',':'),allow_nan=False).replace('<',r'\u003c')
def b64(b):return base64.b64encode(b).decode()
def esc(x):return html.escape(str(x))
def pair(x):return isinstance(x,list) and len(x)==2 and all(isinstance(v,str) and v.strip() and '<' not in v and '>' not in v for v in x)
def check(r):
 n=r['n'];assert r['fps']==30
 assert re.fullmatch(r'\d{4}-\d{2}-\d{2}(-[A-Za-z0-9_-]+)?',r['id']) and r['id'][:10]==r['date']
 datetime.date.fromisoformat(r['date'])
 assert 0<=r['focus']<n and r['turns'][0]['starts'][0]==0
 def span(x):return len(x)==2 and 0<=x[0]<x[1]<=n
 for k in ['terrain','task','view','summary','level','priority','previous']:assert pair(r[k]),k
 for i,t in enumerate(r['turns']):
  a=t['starts'];end=r['turns'][i+1]['starts'][0] if i+1<len(r['turns']) else n
  assert sorted(set(a))==a and a[-1]<end and 1<=len(a)<=5 and a[0]<=t['peak']<end and t['side'] in (-1,1)
  if 'fixes' in t:assert len(t['fixes'])==len(a) and all(map(pair,t['fixes']))
  assert len(t['notes'])==len(a) and all(map(pair,t['notes'])) and pair(t['pole_note'])
  assert t['pole'] is None or span(t['pole'])
 assert len(r['levels'])==4 and all(map(pair,r['levels']))
 assert len(r['l3'])==4 and all(x in [0,1,2] for x in r['l3'])
 assert len(r['scores'])==len(r['rating_frames'])==len(r['targets'])==10 and all(map(pair,r['targets']))
 for score,f in zip(r['scores'],r['rating_frames']):
  assert (score is None and f is None) or (score in [1,2,3,4,5] and f is not None and 0<=f<n)
 assert all(span(x) for x in r['joint'])
 assert all(len(a) in (1,5) and 0<=a[0]<n for a in r['axes'])
 ind=[a[0] for a in r['axes']];assert ind==sorted(set(ind))
 assert len(r['days'])==6
 for o in r['days']:
  assert span(o['range']) and pair(o['cue'])
  if 'exercise' not in o:o['exercise']=read(E/'drills.json')[o['drill']]
  e=o['exercise']
  assert re.fullmatch('[a-zA-Z0-9_-]{11}',e['video']) and (not e['extra'] or e['extra'].startswith('https://'))
 r.setdefault('goals',read(E/'goals.json'))
 assert len(r['goals'])==5 and all(pair(a) and pair(b) for a,b in r['goals'])
def report(w,r,d,frames,audio,thumbs,lite):
 words=read(E/'words.json');n=len(d);valid=int(sum(d[:,37]));tag=r['id']
 words[0]=['双板复盘 · '+tag,'Ski review · '+tag]
 words[4]=[tag+' / 30 fps / 本地回放',tag+' / 30 fps / Offline']
 words[30]=['按画面倾向分段，点击进入代表帧。','Turns follow screen lean. Select a representative frame.']
 words[88]=[f'{n} 帧中有 {valid} 帧采用模型估计。其余帧隐藏骨架和身体角度，曲线可能包含插值。',f'{valid} of {n} frames use estimated poses. Other frames hide body angles and skeletons. The curve may include interpolation.']
 words[92]=['空格播放，方向键逐帧，Shift 加方向键移动一秒。','Space toggles playback. Arrows step one frame. Shift with arrows skips one second.']
 if lite:words[14]=['打开标注 MP4 ↗','Open annotated MP4 ↗']
 pairs=[]
 def bi(x):
  pairs.append(x);return esc(x[0])
 h='<h2>'+bi(['我的水平判断','Skill assessment'])+'</h2><div class="cue"><b>'+bi(r['level'])+'</b>'+bi(r['summary'])+'</div>'
 h+='<p>'+bi([' · '.join(r[k][j] for k in ['task','terrain','view']) for j in range(2)])+'</p><div class="rating">'
 for i,row in enumerate(r['levels'],1):h+=f'<div><strong>CSIA Level {i}</strong><span style="grid-column:2/-1">'+bi(row)+f'</span></div>'
 h+='</div><h3>'+bi(['技术星级与下一步','Skill ratings and next steps'])+'</h3><p>'+bi(r['priority'])+'</p><table class="skillGrid"><tbody>'
 for k,(score,frame,target) in enumerate(zip(r['scores'],r['rating_frames'],r['targets'])):
  stars='★'*score+'☆'*(5-score) if score else bi(['未评估','Unrated'])
  btn=f'<button data-f="{frame}">{frame/30:.2f} s</button>' if score else ''
  h+='<tr><th>'+bi(SKILLS[k])+'</th><td class="stars">'+stars+'</td><td>'+bi(target)+'</td><td>'+btn+'</td></tr>'
 h+='</tbody></table><p>'+bi(['上次目标复查 · '+r['previous'][0],'Previous goals · '+r['previous'][1]])+'</p>'
 h+='<p class="muted">'+bi(['仅评片中滑行，星级是训练参考，未测试的任务不计分。','Coaching estimates for this clip only. Unseen tasks are unrated.'])+'</p>'
 h+=' '.join(f'<a target="_blank" rel="noopener" href="https://csia.snowpro.com/ServicesServlet/telechargement/document/{f}.pdf">CSIA L{i} ↗</a>' for i,f in enumerate(['L1CG-EN','L2SCG-EN','L3CG-EN','L4CG-EN-25'],1))
 text=(E/'report.tpl').read_text()
 if lite:text=text.replace('Ski-Review.mp4','Ski-Share.mp4').replace('下方原片','下方标注版').replace('单独播放高清 MP4 ↗',words[14][0])
 if not audio:text=text.replace('id="sound"','id="sound" hidden')
 values=dict(poster=thumbs[r['turns'].index(min(r['turns'],key=lambda t:abs(t['peak']-r['focus'])))],assessment=h,focus=r['focus'],max=n-1,frames='\n'.join(frames),audio=audio,words=js(words),data=js(d.tolist()),thumbs=js(thumbs),review=js({k:r[k] for k in "id turns goals days focus axes joint width height n".split()} if lite else r),pairs=js(pairs))
 for i in [0,4,30,88,92]:values['w'+str(i)]=words[i][0]
 return re.sub(r'@@(\w+)@@',lambda m:str(values[m[1]]),text)
def tiles(w,d):
 v=cv.VideoCapture(str(w/'Ski-Review.mp4'))
 for x,y,h in d[:,:3]:
  ok,pic=v.read();assert ok
  z=480/(3.3*h)
  crop=cv.warpAffine(pic,np.float32([[z,0,240-x*z],[0,z,240-y*z]]),(480,480),borderValue=(39,29,10))
  yield np.hstack([cv.resize(pic,(270,480),interpolation=cv.INTER_AREA),crop])
def to_webp(img,q):return b64(cv.imencode('.webp',img,[cv.IMWRITE_WEBP_QUALITY,q])[1])
def annotate(tile,row,t,phase,k):
 im=cv.resize(tile[100:380,300:720],(720,480));front=im.copy()
 if row[37]:
  p=(row[3:29].reshape(13,2)-[160,148])*480/(3.3*168)*720/420+[360,240]
  q=p.copy();direction=t['side'];inside=2 if direction>0 else 1
  amount=min(1,abs(row[31])/22)
  q[1:7,0]-=direction*amount*10
  q[inside:7:2,1]-=np.array([10,15,25])*amount
  q[5:7,1]-=9
  if phase in (1,2):q[inside+8,1]-=8*amount
  else:q[:9,1]+=10;q[11-inside,0]+=direction*12
  for a,color in [(q,(22,140,255)),(p,(255,244,91))]:
   for f,g in BONES:cv.line(im,tuple(a[f].astype(int)),tuple(a[g].astype(int)),color,4,cv.LINE_AA)
   for xy in a[1:]:cv.circle(im,tuple(xy.astype(int)),4,color,-1)
 canvas=Image.new('RGB',(720,1280),'#102733')
 for pic,y in [(front,80),(im,630)]:canvas.paste(Image.fromarray(pic[:,:,::-1]),(0,y))
 dr=ImageDraw.Draw(canvas)
 def label(y,txt,color='#7df2c8'):
  font=ImageFont.truetype(os.environ.get('SKI_FONT','/System/Library/Fonts/STHeiti Medium.ttc'),30)
  for j in range(0,min(len(txt),42),21):dr.text((25,y+j//21*40),txt[j:j+21],font=font,fill=color)
 label(20,f"第 {k+1} 弯   ·   "+['过渡','入弯','弯中','收弯','释放'][phase])
 label(575,'青色 · 姿态估计    橙色 · 练习虚影' if row[37] else '此帧隐藏姿态估计')
 label(1130,t['cue'],'white')
 if row[37]:label(1220,f'投影角   躯干 {row[29]:.0f}°    下肢 {row[30]:.0f}°')
 return canvas.tobytes()
def render(w,r,d):
 check(r);assert len(d)==r['n'] and d.shape[1]==38
 v=w/'Ski-Review.mp4'
 audio=subprocess.run([ff,'-v','error','-i',str(v),'-vn','-b:a','80k','-f','mp3','-'],capture_output=True)
 share=w/'Ski-Share.mp4'
 proc=subprocess.Popen([ff,'-v','error','-f','rawvideo','-pix_fmt','rgb24','-s','720x1280','-r','30','-i','-','-an','-c:v','libx264','-pix_fmt','yuv420p','-preset','veryfast','-crf','22','-movflags','+faststart','-y',str(share)],stdin=subprocess.PIPE)
 assert proc.stdin is not None
 full=[];lite=[];thumbs=[];k=0;turns=r['turns']
 try:
  for i,pic in enumerate(tiles(w,d)):
   if k+1<len(turns) and i>=turns[k+1]['starts'][0]:k+=1
   t=turns[k];phase=sum(f<=i for f in t['starts'])-1
   if i==t['peak']:thumbs.append(b64(cv.imencode('.jpg',pic[96:384,366:654])[1]))
   full.append(to_webp(pic,85));lite.append(to_webp(pic,42))
   proc.stdin.write(annotate(pic,d[i],dict(t,cue=r['goals'][phase][0][0]),phase,k))
 finally:proc.stdin.close();rc=proc.wait()
 assert not rc and len(thumbs)==len(turns)
 (w/'Ski-Review.html').write_text(report(w,r,d,full,b64(audio.stdout),thumbs,False))
 with zipfile.ZipFile(w/'Ski-Share.zip','w',zipfile.ZIP_DEFLATED) as z:
  z.write(share,share.name);z.writestr('Ski-Review.html',report(w,r,d,lite,b64(audio.stdout),thumbs,True))
  z.writestr('ReadMe.txt','解压后打开 HTML 或直接看 MP4。 Extract the folder and open Ski-Review.html. Choose English at the top.')
def catalog():
 return sorted([read(x) for x in H.glob('*/review.json')],key=lambda x:(x['date'],x['id']))
def timing(r):
 groups: dict[int,list[float]]={1:[],-1:[]}
 for i,t in enumerate(r['turns']):
  end=r['turns'][i+1]['starts'][0] if i+1<len(r['turns']) else r['n']
  if t['complete']:groups[t['side']].append((end-t['starts'][0])/30)
 a,b=[np.mean(g) if g else None for g in groups.values()]
 gap=round((max(a,b)/min(a,b)-1)*100,1) if a is not None and b is not None and min(map(len,groups.values()))>=2 else None
 return [round(float(v),2) if v is not None else None for v in [a,b,gap]]
def plan(r):
 lines=['# '+r['id']+' · 六个雪日 / Six days on snow',' / '.join(r['priority']),'每次 90 分钟，热身 15、专项 30、融入正常弯 20、连滑 15、回看 10。','90 min per day · Warm up 15, drills 30, normal turns 20, linked turns 15, review 10.']
 for i,o in enumerate(r['days'],1):
  e=o['exercise'];a,b=o['range']
  lines.extend([f'## {i} · '+ ' / '.join(e['name']),f'{a/30:.2f}–{b/30:.2f} s · '+' / '.join(e['volume']),' / '.join(o['cue'])])
  lines.extend(str(j)+'. '+' / '.join(pair) for j,pair in enumerate(e['steps'],1))
  lines+=['- [ ] '+' / '.join(e['pass']),' / '.join(e['error']),'[示范视频 / Demo](https://www.youtube.com/watch?v='+e['video']+')']
 return '\n\n'.join(lines)+'\n'
def archive(folder,r,d,source,root=ROOT):
 check(r);tag=r['id'];assert len(d)==r['n'] and digest(source)==r['sha256']
 if any(v['sha256']==r['sha256'] for v in catalog()):raise ValueError('Already recorded. No new ski day.')
 history=root/'04_Progress_History'/tag;reportdir=root/'02_Video_Analysis'/tag
 share=root/'05_Sharing'/tag;original=root/'01_Original_Videos'/tag;md=root/'03_Training_Plans'/(tag+'.md')
 paths=[original,reportdir,share,md,history]
 for path in paths:
  if path.exists():raise FileExistsError(path)
 htmlfile=(folder/'Ski-Review.html').read_text()
 frames=htmlfile.split('id="payload">')[1].split('</script>')[0].strip().splitlines()
 assert len(frames)==len(d)
 assert json.JSONDecoder().raw_decode(htmlfile.split('const D=')[1])[0]==d.tolist()
 with zipfile.ZipFile(folder/'Ski-Share.zip') as z:assert z.testzip() is None
 for name in ['Ski-Review.mp4','Ski-Share.mp4']:
  subprocess.run([ff,'-v','error','-xerror','-i',str(folder/name),'-f','null','-'],check=True)
 with tempfile.TemporaryDirectory(dir=root) as tmp:
  tm=Path(tmp)
  for x in ['original','analysis','share','history']:(tm/x).mkdir()
  shutil.copy2(source,tm/'original'/source.name)
  for x in ['Ski-Review.html','Ski-Review.mp4','Ski-Share.mp4','Ski-Share.zip']:
   shutil.copy2(folder/x,tm/('analysis' if 'Review' in x else 'share')/x)
  h=tm/'history';np.save(h/'data.npy',d)
  if (folder/'track.json').exists():shutil.copy2(folder/'track.json',h/'track.json')
  r['timing']=timing(r);r['valid']=int(d[:,37].sum())
  save(h/'review.json',r)
  with (h/'angles.csv').open('w') as f:
   out=csv.writer(f);out.writerow(['frame','seconds','valid','torso','legs','lean','shoulders','knee_screen_L','knee_screen_R','hip_screen_L','hip_screen_R'])
   for i,row in enumerate(d):
    vals=list(row[29:37])
    if abs(vals[3])>=45 or abs(row[7]-row[5])<=15:vals[3]=None
    if not any(a<=i<b for a,b in r['joint']):vals[4:]=[None]*4
    out.writerow([i,round(i/30,4),int(row[37]),*(vals if row[37] else [None]*8)])
  for i,t in enumerate(frames):
   if i%64==0:atlas=Image.new('RGB',(8*240,8*240))
   img=Image.open(io.BytesIO(base64.b64decode(t))).crop((390,120,630,360))
   atlas.paste(img,(i%8*240,(i//8%8)*240))
   if i%64==63 or i==len(frames)-1:atlas.save(h/f'{i//64}.webp',quality=78,method=1)
  (h/'poses.js').write_text('window.skiPoses['+js(tag)+']='+js(d[:,3:].tolist())+';')
  (tm/'plan.md').write_text(plan(r))
  for x,dest in zip(['original','analysis','share','plan.md','history'],paths):(tm/x).rename(dest)
def dashboard():
 from share import saved
 records=catalog()
 if not records:raise SystemExit("Archive a reviewed run before building the dashboard.")
 for item in records:
  item.pop('axes',None);item.pop('goals',None)
  folder=ROOT/'05_Sharing'/item['id']
  item['shareUrl']=saved(folder)
  item['hasQR']=(folder/'Share-QR.png').is_file()
 page=(E/'dashboard.tpl').read_text().replace('@@sessions@@',js(records)).replace('@@skills@@',js(SKILLS)).replace('@@bones@@',js(BONES))
 filename=ROOT/'00_Training_Dashboard.html'
 if filename.exists() and 'ski-history-v1' not in filename.read_text():raise FileExistsError(filename)
 with tempfile.NamedTemporaryFile('w',delete=False,dir=ROOT) as f:f.write(page)
 Path(f.name).replace(filename)
 with (H/'progress.csv').open('w',encoding='utf-8-sig') as stream:
  out=csv.writer(stream);out.writerow(['id','task','condition_group','right_s','left_s','gap_pct',*[v[1] for v in SKILLS]])
  for r in records:out.writerow([r['id'],r['task'][1],r['group'],*r['timing'],*r['scores']])
def pending():
 known={r['sha256'] for r in catalog()}
 for folder in [ROOT,ROOT/'01_Original_Videos']:
  for f in sorted(folder.iterdir()):
   if f.suffix.lower() in {'.mov','.mp4','.m4v','.avi','.mkv','.webm'} and f.name not in ['Ski-Share.mp4','Ski-Review.mp4'] and f.is_file():
    h=digest(f)
    if h not in known:print(f);known.add(h)
if __name__=='__main__':
 op=sys.argv[1]
 if op=='draft':
  w=Path(sys.argv[2])
  skeleton=dict(id='',date='',date_basis='',task=['',''],terrain=['',''],view=['',''],group='',level=['',''],priority=['',''],previous=['',''],summary=['',''],scores=[None]*10,rating_frames=[None]*10,targets=[['',''] for _ in SKILLS],l3=[0]*4,levels=[['',''] for _ in range(4)],joint=[],axes=[],focus=0,turns=[],days=[dict(drill=i,range=[],cue=['','']) for i in range(6)])
  with (w/'review.json').open('x') as f:json.dump(skeleton,f,ensure_ascii=False,indent=2)
 elif op=='pending':pending()
 elif op=='dashboard':dashboard()
 elif op in ['render','archive']:
  w=Path(sys.argv[2]);r=read(w/'review.json')|read(w/'source.json');d=np.load(w/'data.npy')
  if op=='render':
   check(r);render(w,r,d);save(w/'rendered.json',r)
  else:
   check(r);assert read(w/'rendered.json')==r
   archive(w,r,d,Path(sys.argv[3]));dashboard()
 else:raise ValueError('pending, render WORK, archive WORK SOURCE, dashboard')
