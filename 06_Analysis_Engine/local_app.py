"""Single-user loopback UI. Receive only local video bytes, never arbitrary paths."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import atexit
import datetime
import errno
import zipfile
import json
import os
import secrets
from typing import Any
import subprocess
import tempfile
import threading
import traceback
import webbrowser

import cv2 as cv

import quick
import analysis_control
import experience
import source_range
from analysis_session import AnalysisSession
from season_store import SeasonStore
from season_transfer import Transfer, Conflict
from season_archive import MAX_PACK
from report_index import ReportIndex
from track import E, ff, digest

OUTPUT = E.parent / '02_Video_Analysis' / 'Auto'
season = SeasonStore(E.parent/'04_Progress_History'/'Season',OUTPUT)
lock = threading.Lock()
current = AnalysisSession()
atexit.register(current.close)
transfer=Transfer()
atexit.register(transfer.close)
status: dict[str,Any] = dict(progress=0)
# Keep results available when another window starts a run. The server is
# single-user and these small references live only for this process.
jobs: dict[str,dict[str,Any]] = {}
running: dict[str,analysis_control.Control] = {}
job_state = threading.RLock()
reports: dict[str,str] = {}
token = secrets.token_urlsafe(24)


def update(job, value, **fields):
    global status
    with job_state:
        status = jobs[job] = dict(progress=value,**fields)


def build(job, control, source, point, reference, edits, reference_point, windows):
    def progress(n):
        analysis_control.checkpoint()
        update(job,min(99,n))

    # Accept regular camera containers only. Disallow playlist protocols.
    for clip in ([source,reference] if reference else [source]):
        test=analysis_control.media([ff,'-v','error','-protocol_whitelist','file','-format_whitelist',
                                    'mov,matroska,webm,avi','-i',str(clip),'-frames:v','1','-f','null','-'],
                                    quiet=True,timeout=45)
        if test.returncode:raise ValueError('Unsupported clip')
    OUTPUT.mkdir(parents=True,exist_ok=True)
    name=datetime.datetime.now().strftime('SkiCoach-%Y%m%d-%H%M%S-')+secrets.token_hex(3)+'.html'
    target=OUTPUT/name
    with tempfile.TemporaryDirectory(dir=OUTPUT,prefix='.ski-') as staging:
        pending=Path(staging)/name
        result=quick.analyze(source,pending,progress,point,reference,edits,reference_point,session=current,windows=windows)
        if reference is None:
            ranges=[[[t['a'],t['b']] for t in result['turns'] if t['edges']],[]]
            actual=(result.get('sourceRange'),None)
        else:
            ranges=result['ranges']
            actual=result['sourceRanges']
        ranges=source_range.original(ranges,actual)
        checksum=digest(pending)
        control.seal()
        if target.exists():raise FileExistsError
        pending.rename(target)
    if reference is None:
        season.register(name,result,verified=checksum)
    reports[name]=checksum
    try:
        ReportIndex(season).remember(name,checksum,result if reference is None else None)
        indexed=True
    except (OSError,ValueError):
        # A complete HTML report still opens even if its receipt failed.
        indexed=False
    return dict(progress=100,name=name,ranges=ranges,indexed=indexed)


def process(job, folder, *args):
    outcome: dict[str,Any] = dict(progress=-1,error='Check the clip and available disk space.')
    try:
        control=running[job]
        with control:
            outcome=build(job,control,*args)
    except analysis_control.Cancelled:
        outcome=dict(progress=-1,cancelled=True)
    except Exception as ex:
        traceback.print_exc()
        if isinstance(ex,ValueError):
            outcome['error']=str(ex)
    finally:
        try:
            folder.cleanup()
        finally:
            with job_state:
                running.pop(job,None)
                lock.release()
                update(job,outcome.pop('progress'),**outcome)


class Handler(BaseHTTPRequestHandler):
    server: ThreadingHTTPServer
    def log_message(self,*args):pass

    def route(self):
        origin='http://127.0.0.1:'+str(self.server.server_port)
        if self.headers.get('Host')!=origin[7:] or self.headers.get('Origin',origin)!=origin:
            return ''
        return self.path[len(token)+1:] if self.path.startswith('/'+token+'/') else ''

    def reply(self,kind,data,code=200,*,revision=None):
        self.send_response(code)
        self.send_header('Content-Type',kind)
        if revision:
            self.send_header('X-Season-Revision',revision)
        self.send_header('Cache-Control','no-store')
        self.send_header('Referrer-Policy','no-referrer')
        self.send_header('X-Frame-Options','DENY')
        self.send_header('Content-Length',str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def backup_header(self,length):
        self.send_response(200)
        self.send_header('Content-Type','application/zip')
        self.send_header('Content-Disposition','attachment; filename="SkiCoach-Replays.zip"')
        self.send_header('Content-Length',str(length))
        self.send_header('Cache-Control','no-store')
        self.send_header('X-Content-Type-Options','nosniff')
        self.end_headers()

    def archive_request(self,route):
        def result(code,value):
            self.reply('application/json',json.dumps(value).encode(),code)
        if not transfer.lock.acquire(False):
            return result(409,dict(error='busy'))
        try:
            if self.command=='GET':
                key=route[len('/archive/download/'):]
                if not transfer.ticket or key!=transfer.ticket or transfer.archive is None:
                    return self.send_error(404)
                transfer.send(key,self.wfile,self.backup_header)
                return
            length=int(self.headers.get('Content-Length','0'))
            if route=='/archive/inspect':
                if self.headers.get('Content-Type')!='application/zip':
                    return self.send_error(403)
                if not 0<length<=MAX_PACK:
                    return result(413,dict(error='limit'))
                reply=transfer.inspect(season,self.rfile,length)
            else:
                if self.headers.get('Content-Type')!='application/json' or not 0<length<=256:
                    return self.send_error(403)
                body=json.loads(self.rfile.read(length))
                if route=='/archive/prepare':
                    reply=transfer.export(season,body['revision'])
                else:
                    if not transfer.ticket or body.get('ticket')!=transfer.ticket:
                        return result(409,dict(error='stale'))
                    if route=='/archive/add':
                        reply=transfer.apply(season,body['ticket'])
                    elif route=='/archive/discard':
                        transfer.close()
                        reply={}
                    else:
                        return self.send_error(404)
            return result(200,reply)
        except Conflict:
            transfer.close()
            return result(409,dict(error='conflict'))
        except FileExistsError:
            transfer.close()
            return result(409,dict(error='stale'))
        except (OSError,ValueError,TypeError,KeyError,IndexError,AttributeError,OverflowError,
                RecursionError,RuntimeError,zipfile.BadZipFile) as exc:
            transfer.close()
            if self.command=='GET':
                self.close_connection=True
                return
            error='space' if isinstance(exc,OSError) and exc.errno==errno.ENOSPC else 'invalid'
            return result(400,dict(error=error))
        finally:
            transfer.lock.release()

    def do_GET(self):
        r=self.route()
        if r=='/':return self.reply('text/html; charset=utf-8',experience.launcher().encode())
        if r in ('/manual.html','/manual-en.html'):
            return self.reply('text/html; charset=utf-8',experience.manual('en' if '-en.' in r else 'zh-CN').encode())
        if r=='/sample.html':
            import sample_run
            try:
                page=sample_run.report()
            except (OSError,RuntimeError,subprocess.SubprocessError):
                return self.reply('text/html; charset=utf-8',experience.unavailable(True).encode(),503)
            return self.reply('text/html; charset=utf-8',page)
        if r=='/status':return self.reply('application/json',json.dumps(status).encode())
        if r.startswith('/status/'):
            with job_state:
                value=jobs.get(r[8:])
            if value is None:return self.send_error(404)
            return self.reply('application/json',json.dumps(value).encode())
        if r=='/archive/progress':
            return self.reply('application/json',json.dumps(transfer.progress).encode())
        if r.startswith('/archive/download/'):
            return self.archive_request(r)
        if r=='/recent':
            try:
                return self.reply('application/json',json.dumps(ReportIndex(season).recent()).encode())
            except (OSError,ValueError):
                return self.send_error(503)
        if r.startswith('/season-for/'):
            try:
                history=season.for_report(r[len('/season-for/'):])
            except (KeyError,OSError,TypeError,ValueError,RecursionError,cv.error):
                return self.send_error(404)
            return self.reply('application/json',json.dumps(history).encode())
        if r=='/season':
            return self.reply('application/json',json.dumps(season.listing()).encode())
        if r.endswith('.html'):
            try:
                if r.startswith('/saved-'):
                    data=ReportIndex(season).reopen_saved(r[7:-5])
                elif r[1:] in reports:
                    data=season.verified_report(r[1:],reports[r[1:]])
                else:
                    data=ReportIndex(season).reopen(r[1:])
            except (KeyError,OSError,TypeError,ValueError,RecursionError):
                return self.reply('text/html; charset=utf-8',experience.unavailable().encode(),404)
            return self.reply('text/html; charset=utf-8',data)
        self.send_error(404)

    def phone_replay(self):
        if self.headers.get('Content-Type')!='application/json':
            return self.send_error(403)
        if not lock.acquire(False):
            return self.send_error(409)
        try:
            import pocket_video
            length=int(self.headers.get('Content-Length','0'))
            if not 0<length<=8192:return self.send_error(413)
            payload=json.loads(self.rfile.read(length))
            data=pocket_video.create(season,payload)
        except FileExistsError:
            return self.send_error(412)
        except (KeyError,TypeError,IndexError,ValueError,RecursionError):
            return self.send_error(400)
        except (OSError,RuntimeError,subprocess.SubprocessError,cv.error):
            return self.send_error(503)
        finally:
            lock.release()
        return self.reply('video/mp4',data)

    def do_POST(self):
        r=self.route()
        if r.startswith('/cancel/'):
            if self.headers.get('Content-Length','0')!='0':
                return self.send_error(400)
            job=r[len('/cancel/'):]
            with job_state:
                if job not in jobs:return self.send_error(404)
                active=running.get(job)
                accepted=active.cancel() if active else bool(jobs[job].get('cancelled'))
            return self.reply('application/json',json.dumps(dict(stopping=accepted)).encode())
        if r=='/phone-replay':return self.phone_replay()
        if r in ('/archive/prepare','/archive/inspect','/archive/discard','/archive/add'):
            return self.archive_request(r)
        if r.startswith(('/season/','/correct/')):
            if self.headers.get('Content-Type')!='application/json':
                return self.send_error(403)
            try:
                length=int(self.headers['Content-Length'])
                if not 0<length<=16384:
                    return self.send_error(413)
                body=json.loads(self.rfile.read(length))
                _,action,name=r.split('/',2)
                day,revision=season.publish(name,body,correct=action=='correct')
            except FileExistsError:
                return self.send_error(409)
            except (ValueError,TypeError,KeyError,RecursionError):
                return self.send_error(400)
            except OSError:
                return self.send_error(500)
            return self.reply('application/json',json.dumps(day).encode(),revision=revision)
        if r!='/run' or self.headers.get('Content-Type')!='application/octet-stream':
            return self.send_error(403)
        try:
            length=int(self.headers['Content-Length'])
            split=int(self.headers.get('X-Source-Bytes',length))
            windows=source_range.pair(json.loads(self.headers.get('X-Analysis-Ranges','[null,null]')),length>split)
            edits=json.loads(self.headers.get('X-Turns','["",""]'))
            if not isinstance(edits,list) or len(edits)!=2:raise ValueError
            from turn_windows import bounds
            for text in edits:bounds(text)
            point=json.loads(self.headers.get('X-Point','null'))
            reference_point=json.loads(self.headers.get('X-Reference-Point','null'))
            if split==length and (reference_point is not None or edits[1].strip()):
                raise ValueError
            for pick in (point,reference_point):
                if pick is None:continue
                if not isinstance(pick,list) or len(pick)!=3 or not all(type(v) in (int,float) for v in pick):
                    raise ValueError
                t,x,y=pick
                if not (0<=t<86400 and 0<=x<=1 and 0<=y<=1):raise ValueError
        except (ValueError,TypeError,KeyError,RecursionError):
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
            job=secrets.token_hex(12)
            with job_state:
                running[job]=analysis_control.Control()
                update(job,1)
            threading.Thread(target=process,args=(job,folder,file,point,reference,edits,reference_point,windows)).start()
        except Exception:
            if 'job' in locals():
                with job_state:
                    running.pop(job,None)
                    update(job,-1,error='Could not start analysis.')
            lock.release()
            if 'folder' in locals():folder.cleanup()
            raise
        self.reply('application/json',json.dumps({'job':job}).encode())


if __name__=='__main__':
    with ThreadingHTTPServer(('127.0.0.1',0),Handler) as server:
        url=f'http://127.0.0.1:{server.server_port}/{token}/'
        print('SkiCoach 3.4   •   Ctrl+C to stop\n'+url,flush=True)
        if not os.environ.get('SKI_NO_BROWSER'):webbrowser.open(url)
        try:server.serve_forever()
        except KeyboardInterrupt:pass
