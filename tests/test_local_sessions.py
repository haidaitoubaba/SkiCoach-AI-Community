"""Two windows must not be able to pick up one another's report by racing."""
from http.client import HTTPConnection
from pathlib import Path
from types import SimpleNamespace
from unittest import mock
import json
import sys
import tempfile
import threading
import unittest

ENGINE=Path(__file__).resolve().parents[1]/'06_Analysis_Engine'
sys.path.insert(0,str(ENGINE))
import local_app as app
from analysis_session import AnalysisSession
import track
import auto_track


class RunSessions(unittest.TestCase):
    def test_only_identical_content_and_selection_reuse_tracking(self):
        with tempfile.TemporaryDirectory() as tmp:
            left=Path(tmp)/'a.mov'
            right=Path(tmp)/'renamed.mov'
            left.write_bytes(b'first clip')
            right.write_bytes(left.read_bytes())
            def scan(path,folder,**kwargs):
                folder.mkdir()
                track.save(folder/'source.json',dict(sha256=track.digest(path),width=90,height=160,n=600))
                (folder/'poses').mkdir()
                (folder/'Ski-Review.mp4').touch()
            def estimate(folder,*args,**kwargs):
                for file in ('raw.npz','data.npy','poses/crops.zip'):
                    (folder/file).touch()
            session=AnalysisSession()
            self.addCleanup(session.close)
            stages=(2,10,20,90)
            log: list[int]=[]
            def get(file,pick=None,slot=0,window=None):
                return session.prepare(slot,file,pick,log.append,stages,window=window)[0]
            with mock.patch.object(track,'scan',side_effect=scan) as scans, \
                 mock.patch.object(auto_track,'locate') as find, \
                 mock.patch.object(track,'estimate',side_effect=estimate):
                first=get(left)
                self.assertEqual(get(right),first)
                self.assertEqual(log,[*stages,2,90])
                self.assertEqual(scans.call_count,1)
                selected=get(right,[2,.25,.57])
                self.assertFalse(first.exists())
                self.assertEqual(get(right,[2,.25,.57]),selected)
                right.write_bytes(b'other clip')
                changed=get(right,[2,.25,.57])
                self.assertFalse(selected.exists())
                second=get(left,None,1)
                self.assertTrue(changed.exists())
                with self.assertRaisesRegex(ValueError,'different clips'):
                    session.prepare(1,right,None,log.append,stages,track.digest(right))
                self.assertTrue(second.exists())
                session.drop(1)
                self.assertFalse(second.exists())
                self.assertEqual(find.call_count,4)
                part=get(right,[2,.25,.57],window=[29,629])
                self.assertFalse(changed.exists())
                self.assertEqual(get(right,[2,.25,.57],window=(29,629)),part)
                later=get(right,[2,.25,.57],window=(30,630))
                self.assertNotEqual(part,later)
                self.assertEqual(find.call_count,6)
                session.close()
                self.assertFalse(later.exists())

    def test_incomplete_pose_results_are_never_reused(self):
        with tempfile.TemporaryDirectory() as tmp:
            file=Path(tmp)/'same.mov'
            file.write_bytes(b'incomplete run')
            session=AnalysisSession()
            failed=[]
            def abort(source,folder,**kwargs):
                failed.append(folder)
                folder.mkdir()
                (folder/'raw.npz').touch()
                raise ValueError('No complete frames')
            with mock.patch.object(track,'scan',side_effect=abort):
                for i in range(2):
                    with self.assertRaisesRegex(ValueError,'complete frames'):
                        session.prepare(0,file,None,lambda n:None,(2,10,20,90))
            self.assertEqual(len(failed),2)
            self.assertFalse(any(f.exists() for f in failed))
            self.assertFalse(session.slots)

    def test_reports_survive_the_next_run_but_not_unverified_edits(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            server=app.ThreadingHTTPServer(('127.0.0.1',0),app.Handler)
            server_thread=threading.Thread(target=server.serve_forever,args=(.02,))
            server_thread.start()
            self.addCleanup(server.server_close)
            self.addCleanup(server.shutdown)

            def request(path,data=None):
                conn=HTTPConnection('127.0.0.1',server.server_port,timeout=3)
                try:
                    conn.request('POST' if data else 'GET','/'+app.token+'/'+path,data,
                                 {'Content-Type':'application/octet-stream'})
                    response=conn.getresponse()
                    return response.status,response.read()
                finally:
                    conn.close()

            def write(clip,target,progress,*args,session,windows):
                target.write_bytes(clip.read_bytes())
                progress(88)
                return dict(clip='f'*32,method='auto',frames=range(60),signature=[],turns=[])

            def submit(data):
                code,body=request('run',data)
                self.assertEqual(code,200)
                job=json.loads(body)['job']
                self.assertTrue(app.lock.acquire(timeout=5))
                app.lock.release()
                return job

            isolated=app.SeasonStore(root/'history',root)
            with mock.patch.multiple(app,OUTPUT=root,season=isolated,status={},reports={},jobs={}), \
                 mock.patch.object(app.analysis_control,'media',return_value=SimpleNamespace(returncode=0)), \
                 mock.patch.object(app.quick,'analyze',side_effect=write):
                a=submit(b'first')
                b=submit(b'second')
                self.assertNotEqual(a,b)
                first=json.loads(request('status/'+a)[1])['name']
                second=json.loads(request('status/'+b)[1])['name']
                self.assertNotEqual(first,second)
                self.assertEqual(request(first),(200,b'first'))
                self.assertEqual(request(second),(200,b'second'))
                self.assertEqual(request('status/not-a-run')[0],404)
                (root/first).write_bytes(b'changed-contents')
                code,body=request(first)
                self.assertEqual(code,404)
                self.assertNotIn(b'changed-contents',body)
                self.assertIn(b'manual.html',body)
                self.assertEqual(request('saved-'+'f'*32+'.html')[0],404)
                self.assertEqual(request(second),(200,b'second'))

    def test_stop_is_scoped_and_never_publishes_a_partial_report(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            server=app.ThreadingHTTPServer(('127.0.0.1',0),app.Handler)
            runner=threading.Thread(target=server.serve_forever,args=(.02,))
            runner.start()

            def request(path,body=b'',method='POST'):
                conn=HTTPConnection('127.0.0.1',server.server_port,timeout=3)
                try:
                    conn.request(method,'/'+app.token+'/'+path,body,{'Content-Type':'application/octet-stream'})
                    response=conn.getresponse()
                    data=response.read()
                    return response.status,json.loads(data) if response.status==200 else None
                finally:
                    conn.close()

            staged,release=threading.Event(),threading.Event()
            publishing,finish=threading.Event(),threading.Event()
            store=app.SeasonStore(root/'history',root)
            register=store.register
            def write(clip,target,progress,*args,session,windows):
                target.write_bytes(clip.read_bytes())
                progress(100)
                staged.set()
                if not release.wait(5):raise TimeoutError
                return dict(clip='a'*32,method='auto',frames=range(60),signature=[],turns=[])

            def publish(*args,**kwargs):
                publishing.set()
                if not finish.wait(5):raise TimeoutError
                return register(*args,**kwargs)

            def wait_idle():
                self.assertTrue(app.lock.acquire(timeout=5))
                app.lock.release()

            with mock.patch.multiple(app,OUTPUT=root,season=store,status={},reports={},jobs={},running={}), \
                 mock.patch.object(app.analysis_control,'media',return_value=SimpleNamespace(returncode=0)), \
                 mock.patch.object(store,'register',side_effect=publish), \
                 mock.patch.object(app.quick,'analyze',side_effect=write):
                try:
                    job=request('run',b'first')[1]['job']
                    self.assertTrue(staged.wait(3))
                    self.assertEqual(list(root.glob('*.html')),[])
                    self.assertEqual(request('cancel/not-this-job')[0],404)
                    self.assertEqual(request('cancel/'+job,b'extra')[0],400)
                    self.assertEqual(request('cancel/'+job,method='GET')[0],404)
                    self.assertEqual(request('cancel/'+job),(200,dict(stopping=True)))
                    self.assertEqual(request('cancel/'+job),(200,dict(stopping=True)))
                    release.set()
                    wait_idle()
                    self.assertEqual(request('status/'+job,method='GET')[1],dict(progress=-1,cancelled=True))
                    self.assertFalse(publishing.is_set())
                    self.assertEqual(list(root.iterdir()),[])
                    self.assertFalse(app.reports or app.running or store.active)
                    next_job=request('run',b'second')[1]['job']
                    self.assertTrue(publishing.wait(3))
                    self.assertEqual(request('cancel/'+job),(200,dict(stopping=True)))
                    self.assertEqual(request('cancel/'+next_job),(200,dict(stopping=False)))
                    finish.set()
                    wait_idle()
                    info=request('status/'+next_job,method='GET')[1]
                    self.assertEqual(info['progress'],100)
                    self.assertEqual((root/info['name']).read_bytes(),b'second')
                    self.assertEqual(request('cancel/'+next_job),(200,dict(stopping=False)))
                    self.assertEqual(request('status/'+next_job,method='GET')[1],info)
                    self.assertFalse(app.running)
                finally:
                    release.set()
                    finish.set()
                    server.shutdown()
                    server.server_close()
                    wait_idle()

    def test_stopping_a_child_reaps_it_without_interrupting_other_jobs(self):
        from analysis_control import Cancelled,Control,media,checkpoint
        control=Control()
        with tempfile.TemporaryDirectory() as tmp:
            started=threading.Event()
            children=[]
            popen=app.subprocess.Popen
            def spawn(*args,**kwargs):
                child=popen(*args,**kwargs)
                children.append(child)
                started.set()
                return child
            def stop():
                if started.wait(3):
                    control.cancel()
                    checkpoint()  # Not the worker thread.
            t=threading.Thread(target=stop)
            t.start()
            try:
                with mock.patch.object(app.subprocess,'Popen',side_effect=spawn):
                    with self.assertRaises(Cancelled),control:
                        media([sys.executable,'-c','import time;time.sleep(10)'],timeout=5)
                self.assertIsNotNone(children[0].returncode)
                checkpoint()
            finally:
                t.join(timeout=4)
