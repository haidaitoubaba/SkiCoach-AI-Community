"""Round-trip records including linked retests and guard publication on failure."""
import io
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch
import zipfile

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
from quick import replay_html
from report_index import ReportIndex
from season_archive import checksum, encoded
from season_store import SeasonStore
from season_transfer import Conflict, Transfer
from turn_windows import phases


class ReplayBackup(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)
        self.source=self.store('from')
        self.target=self.store('to')
        self.transfer=Transfer()
        self.addCleanup(self.transfer.close)

    def store(self,folder):
        base=self.root/folder
        return SeasonStore(base/'days',base/'reports')

    def add(self,store,key='c',before='',archive=False,**updates):
        turns=[]
        for i in range(4):
            a=i*60
            turns.append(dict(number=i+1,a=a,b=a+60,p=a+30,side=1 if i%2 else -1,full=True,
                         edges=phases(a,a+60,a+30),angle=20.5,state='ok',gap=0,gaps=[],
                         coverage=100,span=[54,66]))
        # Small numeric fixtures exercise the data contract. The browser
        # tests use a separately encoded, playable phone video.
        data=dict(clip=key*32,width=640,height=360,method='auto',signature=[1,2],framing=[-2,3],
                  readings=[None]*240,frames=[[160,160,100,[20,90,90,90,90],[[1,2]]*13]]*240,
                  valid=240,previews={},turns=turns,sourceRange=[60,300],
                  focus=dict(start=0,end=240,a=0,b=0,selected=True,reason='crossing'),
                  drills=[{'name':'External drill'}])
        name='SkiCoach-20250101-120001-'+key*6+'.html'
        store.reports.mkdir(exist_ok=True,parents=True)
        (store.reports/name).write_text(replay_html(data,b'\x00\x00\x00\x18ftypisom'+key.encode()))
        store.register(name,data)
        vals=dict(date='2025-01-01',verified=True,ids=[1,2,3,4],confirmed=[],snow='firm',
                  task='medium',pitch='gentle',view='toward',practice='new',revision=store.listing()['revision'])
        if before:
            vals.update(retestOf=before*32,practice='tried')
        if archive:
            vals.update(replayOnly=True,verified=False,ids=[])
        else:
            vals.update(drill='handCheck',hands=[[1,'apart']])
        vals.update(updates)
        return store.save(name,vals)

    def backup(self):
        t=self.transfer
        summary=t.export(self.source,self.source.listing()['revision'])
        f=io.BytesIO()
        sizes: list[int]=[]
        t.send(summary['ticket'],f,sizes.append)
        self.assertEqual(sizes,[len(f.getvalue())])
        return f.getvalue()

    def inspect(self,value):
        return self.transfer.inspect(self.target,io.BytesIO(value),len(value))

    def test_rebuild_two_linked_runs_in_reverse_file_order_and_replay_only(self):
        first=self.add(self.source,'c')
        after=self.add(self.source,'a',before='c')
        archive=self.add(self.source,'b',archive=True)
        backup=self.backup()
        with zipfile.ZipFile(io.BytesIO(backup)) as z:
            self.assertTrue(all(s.endswith(('.mp4','.json')) for s in z.namelist()))
            self.assertNotIn(b'External drill',z.read('a'*32+'.json'))
        summary=self.inspect(backup)
        self.assertEqual((summary['add'],summary['kept'],summary['dates']),(3,0,1))
        self.assertEqual(self.target.listing()['days'],[])
        self.transfer.apply(self.target,summary['ticket'])
        self.assertEqual(self.target.listing()['days'],[after,archive,first])
        index=ReportIndex(self.target)
        html=index.reopen_saved('a'*32)
        self.assertIn(b'data:video/mp4;base64,',html)
        self.assertNotIn(b'External drill',html)
        self.assertEqual(len(self.target.active),1)
        dup=self.inspect(backup)
        self.assertEqual((dup['kept'],dup['add']),(3,0))

    def test_preserve_local_edit_and_reject_changed_link(self):
        self.add(self.source)
        old=self.add(self.target,practice='hard')
        self.add(self.source,'b',before='c')
        backup=self.backup()
        info=self.inspect(backup)
        self.assertEqual((info['kept'],info['changed'],info['add']),(1,1,1))
        self.transfer.apply(self.target,info['ticket'])
        self.assertEqual(self.target._read('c'*32)['day'],old)
        self.target=self.store('other')
        self.add(self.target,snow='soft')
        with self.assertRaises(Conflict):
            self.inspect(backup)
        self.assertEqual(len(self.target.listing()['days']),1)

    def test_cancel_stale_revision_and_interruption_leave_no_partial_history(self):
        self.add(self.source)
        self.add(self.source,'b',before='c')
        backup=self.backup()
        t=self.transfer
        summary=self.inspect(backup)
        t.close()
        with self.assertRaises(ValueError):
            t.apply(self.target,summary['ticket'])
        self.assertFalse(self.target.folder.exists())
        summary=self.inspect(backup)
        old=self.add(self.target,'d')
        with self.assertRaises(FileExistsError):
            t.apply(self.target,summary['ticket'])
        summary=self.inspect(backup)
        link=os.link
        def fail(src,dest):
            if dest.name=='b'*32+'.json':
                raise OSError('Disk full')
            link(src,dest)
        with patch('season_transfer.os.link',side_effect=fail),self.assertRaises(OSError):
            t.apply(self.target,summary['ticket'])
        self.assertEqual(self.target.listing()['days'],[old])
        self.assertEqual(len(list(self.target.reports.iterdir())),1)
        self.assertEqual(t.apply(self.target,summary['ticket']),{'added':2,'repaired':0})

    def test_corruption_or_substituted_measurements_do_not_create_a_run(self):
        self.add(self.source)
        backup=self.backup()
        with zipfile.ZipFile(io.BytesIO(backup)) as z:
            files={name:z.read(name) for name in z.namelist()}
        key='c'*32
        for bad in ('video','log','number','markup','extra','previews','missing','hold'):
            changed=files.copy()
            meta=json.loads(files[key+'.json'])
            listing=json.loads(files['season.json'])
            item=listing['runs'][0]
            if bad=='video':
                changed[key+'.mp4']+=b'!'
            if bad=='log':
                item['day']['practice']='hard'
            if bad=='number':
                item['day']['turns'][1]['p']+=1
                item['log']=checksum(encoded(item['day']))
            if bad=='markup':
                meta['drills']=[{'name':'external'}]
            if bad=='extra':
                changed['unexpected.html']=b'<h1>Unrelated file</h1>'
            if bad=='previews':
                meta['previews']={'1':dict(frame=31,image='not a jpg')}
            if bad=='hold':
                meta['holds']=[[82,93]]
            if bad=='missing':
                meta['frames'][111][3:]=[None,None]
                meta['valid']-=1
            changed[key+'.json']=encoded(meta)
            item['measurements']=checksum(changed[key+'.json'])
            changed['season.json']=encoded(listing)
            f=io.BytesIO()
            with zipfile.ZipFile(f,'w') as dest:
                for name,data in changed.items():
                    dest.writestr(name,data)
            with self.subTest(bad=bad),self.assertRaises(ValueError):
                self.inspect(f.getvalue())
        self.assertEqual(self.target.listing()['days'],[])

    def test_missing_video_recovery_keeps_the_local_correction_and_original_file(self):
        self.add(self.source)
        backup=self.backup()
        old=self.add(self.target,practice='hard')
        key=old['clip']
        report=self.target.reports/self.target._read(key)['name']
        original=report.read_bytes()
        for missing in (False,True):
            if missing:
                report.unlink()
            else:
                report.write_bytes(b'Unexpected edit')
            summary=self.inspect(backup)
            self.assertEqual((summary['repair'],summary['add'],summary['changed']),(1,0,1))
            if not missing:
                # Don't relink after somebody already recovered the video.
                report.write_bytes(original)
                with self.assertRaises(FileExistsError):
                    self.transfer.apply(self.target,summary['ticket'])
        self.assertEqual(self.transfer.apply(self.target,summary['ticket']),{'added':0,'repaired':1})
        self.assertFalse(report.exists())
        self.assertEqual(self.target._read(key)['day'],old)
        self.assertIn(b'data:video/mp4;base64',self.target.replay(key))
        self.assertEqual(len(list((self.target.folder/'.versions').glob('*.json'))),1)

    def test_unrelated_edit_does_not_get_replaced_during_repair(self):
        self.add(self.source)
        self.add(self.target)
        original=next(self.target.reports.glob('*.html'))
        original.write_bytes(b'Local edit')
        info=self.inspect(self.backup())
        self.transfer.apply(self.target,info['ticket'])
        self.assertEqual(original.read_bytes(),b'Local edit')
        self.assertIn(b'data:video/mp4;base64',self.target.replay('c'*32))

    def test_incomplete_or_changed_local_replay_stops_export(self):
        self.add(self.source)
        html=next(self.source.reports.glob('*.html'))
        html.write_bytes(html.read_bytes()+b'edit')
        with self.assertRaises(ValueError):
            self.backup()
        self.assertFalse(self.transfer.ticket)
