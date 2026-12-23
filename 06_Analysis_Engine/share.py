"""Publish a single archived ski review. Never deploy the archive directory."""
import argparse, json, os, re, secrets, shutil, subprocess, tempfile, time, zipfile
from pathlib import Path
import cv2 as cv

E = Path(__file__).resolve().parent
ROOT = E.parent
HOST = os.environ.get('SKI_WORKERS_DOMAIN', '').lower()
DOMAIN = '.' + HOST
URL = re.compile(r'https://ski-replay-[0-9a-f]{6,16}\.[a-z0-9-]+\.workers\.dev/[0-9a-f]{40}/')


def saved(folder):
    path = folder/'Share-Link.txt'
    if path.exists():
        url = path.read_text().strip()
        if not URL.fullmatch(url):
            raise ValueError('Unexpected share address')
        return url


def qr(url):
    # Some patterns fail OpenCV detection at a particular raster size.
    # Keep the original URL and accept only an exact round trip.
    for level in (cv.QRCodeEncoder_CORRECT_LEVEL_L, cv.QRCodeEncoder_CORRECT_LEVEL_M,
                  cv.QRCodeEncoder_CORRECT_LEVEL_Q, cv.QRCodeEncoder_CORRECT_LEVEL_H):
        params = cv.QRCodeEncoder.Params()
        params.correction_level = level
        code = cv.QRCodeEncoder.create(params).encode(url)
        code = cv.copyMakeBorder(code,6,6,6,6,cv.BORDER_CONSTANT,value=255)
        for scale in (16, 8, 4):
            img = cv.resize(code,None,fx=scale,fy=scale,interpolation=cv.INTER_NEAREST)
            if cv.QRCodeDetector().detectAndDecode(img)[0] == url:
                return cv.imencode('.png',img)[1].tobytes()
    raise ValueError('QR round trip failed')


def build(folder, work, token, name):
    out = work/'public'/token
    out.mkdir(parents=True)
    with zipfile.ZipFile(folder/'Ski-Share.zip') as z:
        s = z.read('Ski-Review.html').decode()
        video = z.read('Ski-Share.mp4')
        if video != (folder/'Ski-Share.mp4').read_bytes() or video[4:8]!=b'ftyp':
            raise ValueError('Check archived MP4')
        (out/'Ski-Share.mp4').write_bytes(video)
    before, rest = s.split(',review=',1)
    review, end = json.JSONDecoder().raw_decode(rest)
    if review['id'] != folder.name:
        raise ValueError('Run ID mismatch')
    public = {k:review[k] for k in 'turns goals days focus axes joint width height'.split()}
    s = before + ',review=' + json.dumps(public,ensure_ascii=False).replace('<',r'\u003c') + rest[end:]
    focus = review['focus']
    s=s.replace('<meta charset=utf-8>','<meta charset=utf-8><meta name="robots" content="noindex,nofollow,noarchive"><meta name="referrer" content="no-referrer">')
    s=s.replace('如果看见这段提示，请先解压文件夹，再用电脑上的 Chrome 或 Edge 打开此页。手机可直接播放同目录的 Ski-Share.mp4。','正在加载互动回放 · Loading replay')
    s=s.replace('本地回放','在线回放').replace('离线逐帧回放','逐帧回放').replace('Offline','Online').replace('同目录','页面内')
    s=s.replace('</header>','''</header><div id="phone"><a href="Ski-Share.mp4" id="direct">▶ 直接看标注视频</a><span id="net" role="status"></span></div>''')
    s=s.replace('</style>','''#phone{display:flex;justify-content:space-between;align-items:center;gap:7px;flex-wrap:wrap;margin:0 0 12px}#direct{background:#0b7166;color:#fff;font-size:14px;font-weight:600;text-decoration:none;border-radius:8px;padding:8px 14px}#net{font-size:13px;color:#426172}body{overflow-wrap:anywhere}article,aside,.layout>*{min-width:0}
    </style>''')
    s=s.replace('function localize(){',"""function localize(){
     document.getElementById('direct').textContent=english?'▶ Watch annotated video':'▶ 直接看标注视频'
     """)
    pre,s=s.split('<script type="text/plain" id="payload">')
    payload,s=s.split('</script>',1)
    frames=payload.strip().splitlines()
    if len(frames)!=review['n'] or not 0<=focus<len(frames):
     raise ValueError('Invalid frames')
    for i in range(0,len(frames),30):
     (out/f'f{i//30}.json').write_text(json.dumps(frames[i:i+30],separators=(',',':')))
    s=s.replace("const frames=$('payload').textContent.trim().split('\\n'),", "const frames=[],")
    s=s.replace('function getImage(i){',"""
    const pending=new Map(),retry=new Map()
    function need(i){
     if(i<0||i>=D.length||frames[i])return
     const id=Math.floor(i/30)
     if(pending.has(id))return pending.get(id)
     if((retry.get(id)||0)>Date.now())return
     const job=fetch('f'+id+'.json').then(r=>{if(!r.ok)throw Error('frame');return r.json()}).then(chunk=>{
     chunk.forEach((str,n)=>frames[id*30+n]=str)
     if(Math.floor(frame/30)===id){$('net').textContent='';draw()}
     }).catch(()=>{retry.set(id,Date.now()+2000);if(Math.floor(frame/30)===id){$('net').textContent=english?'Slow connection · Try the video above':'连接较慢，可先看上方视频';setTimeout(()=>{if(Math.floor(frame/30)===id)draw()},2200)}}).finally(()=>pending.delete(id))
     pending.set(id,job);return job
    }
    function getImage(i){
     if(!frames[i]){need(i);return {complete:false}}
     """)
    s=s.replace('let image=getImage(frame);','''let image=getImage(frame);if(!frames[frame]&&!$('net').textContent)$('net').textContent=english?'Loading…':'载入中…';if(frames[frame])$('net').textContent='';''')
    s=s.replace('poster.src=src(Math.floor((start+stop)/2))',"""let f=Math.floor((start+stop)/2);if(frames[f])poster.src=src(f);else need(f)?.then(()=>{if(frames[f])poster.src=src(f)})""")
    s=s.replace('if(v.paused)return\n let i=baseFrame',"""if(v.paused)return
     need(frame+30);need(frame+60)
     if(!frames[frame]){baseTime=now;baseFrame=frame;audio.pause();v.waiting=true;anim=requestAnimationFrame(advance);return}
     if(v.waiting){v.waiting=false;sync()}
     let i=baseFrame""")
    seed = "frames["+str(focus)+"]="+json.dumps(frames[focus])+";need("+str(focus+1)+");need(0);init()"
    s=pre+s.replace("\ninit()</script>", "\n"+seed+"</script>")
    if any(x in s for x in ('payload','file:///','/Users/','"sha256":')) or not all(x in s for x in (seed,'function need(i)','need(frame+30)','Ski-Share.mp4')):
     raise ValueError('Unexpected public template or private metadata')
    (out/'index.html').write_text(s)
    (work/'public'/'_headers').write_text('/*\n  Referrer-Policy: no-referrer\n  X-Robots-Tag: noindex, nofollow, noarchive\n  X-Content-Type-Options: nosniff\n  X-Frame-Options: DENY\n')
    config = dict(name=name,compatibility_date='2026-01-01',workers_dev=True,
                  preview_urls=False,assets={'directory':'./public'})
    (work/'wrangler.json').write_text(json.dumps(config))
    subprocess.run(['node','--check'],input=s.split('<script>')[1].split('</script>')[0].encode(),check=True)
    return out


def verify(url, out):
    def fetch(address,*args):
        return subprocess.check_output(['curl','-q','-sS','--max-time','60',*args,address])
    if fetch(url.split(DOMAIN)[0]+DOMAIN+'/', '-o','/dev/null','-w','%{http_code}') != b'404':
        raise ValueError('Unexpected root page')
    last = max(out.glob('f*.json'),key=lambda p:int(p.stem[1:]))
    for file in ['index.html','f0.json',last.name,'Ski-Share.mp4']:
        if fetch(url+('' if file=='index.html' else file),'-f') != (out/file).read_bytes():
            raise ValueError('Remote mismatch: '+file)


def run(action,tag):
    if not re.fullmatch(r'\d{4}-\d{2}-\d{2}(-[A-Za-z0-9_-]+)?',tag):
        raise ValueError('Invalid run ID')
    folder = ROOT/'05_Sharing'/tag
    url = saved(folder)
    if url:
        print(url, folder/'Share-QR.png',sep='\n')
        if not (folder/'Share-QR.png').exists():
            (folder/'Share-QR.png').write_bytes(qr(url))
        return
    if action=='link':
        raise SystemExit('No verified URL for this run')
    if not (ROOT/'04_Progress_History'/tag/'review.json').is_file():
        raise ValueError('Archive this run first')
    state = folder/'.worker.json'
    if state.exists():
        name, token = json.loads(state.read_text())
        if not re.fullmatch('ski-replay-[a-f0-9]{16}',name) or not re.fullmatch('[a-f0-9]{40}',token):
            raise ValueError('Invalid deployment record')
    else:
        name, token = 'ski-replay-'+secrets.token_hex(8), secrets.token_hex(20)
    if action=='prepare':
        domain='.example.workers.dev'
    elif re.fullmatch(r'[a-z0-9-]+\.workers\.dev', HOST):
        domain=DOMAIN
    else:
        raise SystemExit('Set SKI_WORKERS_DOMAIN to your own <subdomain>.workers.dev')
    url = 'https://'+name+domain+'/'+token+'/'
    png = qr(url)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        out = build(folder,work,token,name)
        if action=='prepare':
            print('Local build and QR OK',len(list(out.iterdir())))
            return
        if not state.exists():
            cli = shutil.which('wrangler')
            if not cli:
                raise SystemExit('Wrangler unavailable')
            with state.open('x') as f:
                json.dump([name,token],f)
            subprocess.run([cli,'deploy','--config','wrangler.json'],cwd=work,check=True,
                           env=dict(os.environ,WRANGLER_SEND_METRICS='false',WRANGLER_LOG_PATH=str(work/'logs')))
        for delay in [0,4,10]:
            time.sleep(delay)
            try:
                verify(url,out)
                break
            except (ValueError,subprocess.CalledProcessError):
                if delay==10:
                    raise
    (folder/'Share-QR.png').write_bytes(png)
    (folder/'Share-Link.txt').write_text(url+'\n')
    print(url,folder/'Share-QR.png',sep='\n')
    from coach import dashboard
    dashboard()


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('action',choices=['link','prepare','publish'])
    parser.add_argument('id')
    args=parser.parse_args()
    run(args.action,args.id)
