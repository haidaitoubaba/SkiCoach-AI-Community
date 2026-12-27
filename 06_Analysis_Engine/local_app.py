"""Single-user loopback UI. Receive only local video bytes, never arbitrary paths."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import datetime
import json
import os
import secrets
from typing import Any
import subprocess
import tempfile
import threading
import traceback
import webbrowser

import quick
from track import E, ff

OUTPUT = E.parent / '02_Video_Analysis' / 'Auto'
lock = threading.Lock()
status: dict[str,Any] = dict(progress=0)
token = secrets.token_urlsafe(24)


def update(value):
    global status
    status = dict(progress=value)


def process(folder, source, point, reference=None, edits=None):
    global status
    try:
        # Accept regular camera containers only. Disallow playlist protocols.
        for clip in ([source,reference] if reference else [source]):
            test=subprocess.run([ff,'-v','info','-protocol_whitelist','file','-format_whitelist',
                                 'mov,matroska,webm,avi','-i',str(clip),'-frames:v','1','-f','null','-'],
                                capture_output=True,timeout=45)
            if test.returncode:raise ValueError('Unsupported clip')
        OUTPUT.mkdir(parents=True,exist_ok=True)
        name=datetime.datetime.now().strftime('SkiCoach-%Y%m%d-%H%M%S-')+secrets.token_hex(3)+'.html'
        target=OUTPUT/name
        quick.analyze(source,target,lambda n:update(min(99,n)),point,reference,edits)
        status=dict(progress=100,name=name)
    except Exception as ex:
        traceback.print_exc()
        status=dict(progress=-1,error=str(ex) if isinstance(ex,ValueError) else 'Check the clip and available disk space.')
    finally:
        folder.cleanup()
        lock.release()


class Handler(BaseHTTPRequestHandler):
    server: ThreadingHTTPServer
    def log_message(self,*args):pass

    def route(self):
        origin='http://127.0.0.1:'+str(self.server.server_port)
        if self.headers.get('Host')!=origin[7:] or self.headers.get('Origin',origin)!=origin:
            return ''
        return self.path[len(token)+1:] if self.path.startswith('/'+token+'/') else ''

    def reply(self,kind,data):
        self.send_response(200)
        self.send_header('Content-Type',kind)
        self.send_header('Cache-Control','no-store')
        self.send_header('Referrer-Policy','no-referrer')
        self.send_header('X-Frame-Options','DENY')
        self.send_header('Content-Length',str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        r=self.route()
        if r=='/':return self.reply('text/html; charset=utf-8',(E/'launch.tpl').read_bytes())
        if r=='/status':return self.reply('application/json',json.dumps(status).encode())
        name=status.get('name')
        if name and r=='/'+name:return self.reply('text/html; charset=utf-8',(OUTPUT/name).read_bytes())
        self.send_error(404)

    def do_POST(self):
        if self.route()!='/run' or self.headers.get('Content-Type')!='application/octet-stream':
            return self.send_error(403)
        try:
            length=int(self.headers['Content-Length'])
            split=int(self.headers.get('X-Source-Bytes',length))
            edits=json.loads(self.headers.get('X-Turns','["",""]'))
            if not isinstance(edits,list) or len(edits)!=2:raise ValueError
            from turn_windows import bounds
            for text in edits:bounds(text)
            point=json.loads(self.headers.get('X-Point','null'))
            if point is not None:
                t,x,y=point
                if not (0<=t<86400 and 0<=x<=1 and 0<=y<=1):raise ValueError
        except (ValueError,TypeError,KeyError):
            return self.send_error(400)
        if not (0<split<=1024**3 and 0<=length-split<=1024**3):return self.send_error(413)
        if not lock.acquire(False):return self.send_error(409)
        try:
            folder=tempfile.TemporaryDirectory(prefix='ski-input-')
            file=Path(folder.name)/'clip.mov'
            reference=Path(folder.name)/'reference.mov' if length>split else None
            for path,count in ((file,split),(reference,length-split)):
                if path is None:continue
                with path.open('wb') as f:
                    while count:
                        chunk=self.rfile.read(min(count,1024*1024))
                        if not chunk:raise IOError('Interrupted')
                        f.write(chunk)
                        count-=len(chunk)
            update(1)
            threading.Thread(target=process,args=(folder,file,point,reference,edits)).start()
        except Exception:
            lock.release()
            raise
        self.reply('application/json',b'{}')


if __name__=='__main__':
    with ThreadingHTTPServer(('127.0.0.1',0),Handler) as server:
        url=f'http://127.0.0.1:{server.server_port}/{token}/'
        print('Ski Coach 2.1   •   Ctrl+C to stop\n'+url,flush=True)
        if not os.environ.get('SKI_NO_BROWSER'):webbrowser.open(url)
        try:server.serve_forever()
        except KeyboardInterrupt:pass
