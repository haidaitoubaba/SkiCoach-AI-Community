"""Opt-in local persistence binds immutable records to a generated report."""
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
from season_store import SeasonStore


class LocalSeason(unittest.TestCase):
    def setUp(self):
        tmp=TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)
        self.reports=self.root/'reports'
        self.folder=self.root/'records'
        self.reports.mkdir()
        self.library=SeasonStore(self.folder,self.reports)
        self.name='SkiCoach-20261219-105400-abc123.html'
        self.report=self.reports/self.name
        self.report.write_text('offline replay')
        self.info=dict(clip='a'*32,signature=[-16,23],frames=[None]*300,method='auto',
                       turns=[dict(number=2,a=60,b=150,p=110,side=1,span=[85,95],state='ok',gap=0,coverage=100),
                              dict(number=3,a=150,b=240,p=204,side=-1,span=[86,97],state='candidate',gap=9,coverage=90),
                              dict(number=4,a=240,b=300,p=265,side=1,state='partial',gap=0,coverage=100)])
        self.library.register(self.name,self.info)
        self.fields=dict(date='2025-02-05',task='medium',pitch='gentle',snow='firm',view='toward',
                         practice='new',ids=[2],confirmed=[],verified=True,revision=0)

    def test_replay_without_confirmed_turns_never_becomes_a_measured_day(self):
        fields=dict(self.fields,ids=[],task='unknown',pitch='unknown',view='unknown',
                    snow='unknown',verified=False)
        for invalid in (fields,dict(fields,ids=[2],verified=True),
                        dict(fields,replayOnly=True,snow='nonsense'),
                        dict(fields,replayOnly=True,practice='unknown')):
            with self.assertRaises(ValueError):
                self.library.save(self.name,invalid)
        row=self.library.save(self.name,dict(fields,replayOnly=True))
        self.assertTrue(row['replayOnly'])
        self.assertEqual(row['turns'],[])
        self.assertEqual(self.library.listing()['days'],[row])
        self.assertEqual(self.library.replay(row['clip']),(self.reports/self.name).read_bytes())

    def test_same_day_order_is_explicit_and_linked_to_supported_runs(self):
        turns=[dict(number=i+1,a=i*70,b=(i+1)*70,p=i*70+35,side=(-1)**i,span=[68,72],
                    state='ok',gap=0,coverage=100) for i in range(4)]
        self.library.register(self.name,dict(self.info,turns=turns))
        fields=dict(self.fields,ids=[1,2,3,4],drill='repeat')
        for bad in (dict(fields,retestOf='d'*32),dict(fields,retestOf=self.info['clip']),
                    dict(fields,drill='score'),dict(fields,replayOnly=True)):
            with self.assertRaises(ValueError):
                self.library.save(self.name,bad)
        before=self.library.save(self.name,fields)
        self.assertEqual(before['drill'],'repeat')
        second='SkiCoach-20261219-130100-456def.html'
        (self.reports/second).write_text('another independent report')
        self.library.register(second,dict(self.info,turns=turns,clip='b'*32))
        linked=dict(fields,revision=1,practice='tried',retestOf=before['clip'],drill='balance',
                    feedbackFor=[before['clip'],'repeat'])
        for changed in (dict(ids=[1,2]),dict(date='2025-02-06'),dict(pitch='steep'),dict(view='away'),
                        dict(feedbackFor=['d'*32,'repeat']),dict(feedbackFor=[before['clip'],'balance']),
                        dict(feedbackFor=[before['clip'],'checkRhythm']),dict(feedbackFor=[before['clip']]),dict(practice='new')):
            with self.assertRaises(ValueError):
                self.library.save(second,dict(linked,**changed))
        actual=self.library.save(second,linked)
        self.assertEqual(actual['retestOf'],before['clip'])
        self.assertEqual(actual['feedbackFor'],[before['clip'],'repeat'])
        snapshot=self.library.listing()['revision']
        with self.assertRaises(ValueError):
            self.library.publish(self.name,dict(fields,pitch='steep',revision=snapshot),correct=True)
        self.assertEqual(snapshot,self.library.listing()['revision'])
        recovered=SeasonStore(self.folder,self.reports)
        self.assertCountEqual(recovered.listing()['days'],[before,actual])
        # Even a locally edited cycle must not enter a timing comparison.
        source=self.folder/(before['clip']+'.json')
        row=json.loads(source.read_text())
        row['day']['retestOf']=actual['clip']
        source.write_text(json.dumps(row))
        self.assertEqual(recovered.listing()['unreadable'],2)
        self.assertFalse(recovered.listing()['days'])

    def test_no_write_until_explicit_save_and_reopen(self):
        self.assertFalse(self.folder.exists())
        self.assertEqual(self.library.listing()['days'],[])
        self.assertFalse(self.folder.exists())
        day=self.library.save(self.name,self.fields)
        self.assertEqual([r['num'] for r in day['turns']],[2])
        self.assertEqual(day['turns'][0]['p'],110)
        self.assertNotIn(self.name,json.dumps(day))
        other=SeasonStore(self.folder,self.reports)
        self.assertEqual(other.listing()['days'],[day])
        self.assertEqual(other.replay(self.info['clip']),b'offline replay')
        self.report.write_text('edited after saving')
        with self.assertRaises(ValueError):
            other.replay(self.info['clip'])
        self.assertEqual(other.listing()['days'],[day])

    def test_candidates_are_opt_in_and_missing_intervals_cannot_be_promoted(self):
        cases: list[dict] = [dict(ids=[2,3]),dict(ids=[2,4]),dict(ids=[3],confirmed=[2]),dict(verified=False),
                        dict(ids=[2,2]),dict(ids=['2']),dict(ids=[2.0]),dict(confirmed=None),
                        dict(date='2025-02-30'),dict(date='2999-02-01'),dict(pitch='unknown'),
                        dict(view='side',frames=2),dict(practice=['new']),dict(ids=[])]
        for changes in cases:
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                self.library.save(self.name,{**self.fields,**changes})
        day=self.library.save(self.name,{**self.fields,'ids':[2,3],'confirmed':[3]})
        self.assertEqual([r['reviewed'] for r in day['turns']],[False,True])

    def test_parallel_save_and_reencoding_never_overwrite(self):
        first=self.library.save(self.name,self.fields)
        with self.assertRaises(FileExistsError):
            self.library.save(self.name,{**self.fields,'date':'2025-03-02','revision':1})
        second=self.name.replace('abc123','000999')
        (self.reports/second).write_text('another replay')
        self.library.register(second,{**self.info,'clip':'b'*32})
        with self.assertRaises(FileExistsError):
            self.library.save(second,self.fields)
        self.assertEqual(self.library.listing()['days'],[first])

    def test_similar_clip_can_only_be_archived_for_replay(self):
        import math
        signature=[round(23*math.sin(i*.23)) for i in range(36)]
        framing=[round(18*math.cos(i*.17)) for i in range(36)]
        a=dict(self.info,signature=signature,framing=framing)
        self.library.register(self.name,a)
        self.library.save(self.name,self.fields)
        second=self.name.replace('abc123','000999')
        (self.reports/second).write_text('other')
        b=dict(a,clip='b'*32,signature=[-x-3 for x in signature],framing=[-x for x in framing])
        self.library.register(second,b)
        fields=dict(self.fields,revision=1,date='2025-02-06')
        with self.assertRaises(FileExistsError):
            self.library.save(second,fields)
        row=self.library.save(second,dict(fields,replayOnly=True))
        self.assertTrue(row['replayOnly'])
        self.assertEqual(self.library.replay(row['clip']),b'other')
        self.assertEqual(self.library.listing()['days'][-1],row)
        with self.assertRaises(FileExistsError):
            self.library.save(second,dict(fields,replayOnly=True,revision=2))

    def test_overlap_guard_binds_to_snapshot_rechecks_changes_and_keeps_images_ephemeral(self):
        first=self.library.save(self.name,self.fields)
        second=self.name.replace('abc123','aaa999')
        (self.reports/second).write_text('second cut')
        info=dict(self.info,clip='b'*32,framing=[8,1])
        self.library.register(second,info)
        evidence=dict(clip=first['clip'],support=7,mirrored=True,pairs=[dict(image='pixels')])
        with patch('section_match.find',return_value=evidence) as search:
            history=self.library.for_report(second)
            self.assertEqual(history['overlap'],evidence)
            fields=dict(self.fields,revision=history['revision'])
            with self.assertRaises(FileExistsError):
                self.library.save(second,fields)
            self.assertEqual(search.call_count,1)
            row=self.library.save(second,dict(fields,replayOnly=True))
            self.assertTrue(row['replayOnly'])
            latest=self.library.listing()
            self.assertNotIn('overlap',latest)
            self.assertNotIn('pixels',json.dumps(latest))
            name='saved-'+row['clip']+'.html'
            with self.assertRaises(FileExistsError):
                self.library.publish(name,dict(fields,revision=latest['revision']),correct=True)
            self.assertEqual(search.call_count,2)
            self.assertEqual(self.library.for_report(name)['overlap'],evidence)
            with self.assertRaises(ValueError):
                self.library.for_report('../'+second)

    def test_reject_unbound_names_and_bad_metadata(self):
        for name in ('../other.html','unknown.html','x.mov',self.name+'1'):
            with self.assertRaises(ValueError):
                self.library.save(name,self.fields)
            with self.assertRaises(ValueError):
                self.library.replay(name)
        with self.assertRaises(ValueError):
            self.library.register(self.name,dict(self.info,synthetic=True))
        self.assertFalse(self.folder.exists())

    def test_changed_replay_cannot_be_saved_as_confirmed_evidence(self):
        (self.reports/self.name).write_text('changed document')
        with self.assertRaises(ValueError):
            self.library.save(self.name,self.fields)
        self.assertEqual(self.library.listing()['days'],[])

    def test_two_launchers_sharing_a_log_cannot_both_publish_the_same_revision(self):
        from concurrent.futures import ThreadPoolExecutor
        from threading import Barrier
        barrier=Barrier(2)
        second=SeasonStore(self.folder,self.reports)
        name=self.name.replace('abc123','000999')
        (self.reports/name).write_text('second document')
        second.register(name,dict(self.info,clip='c'*32))
        def save(store,report):
            barrier.wait(timeout=5)
            try:
                store.save(report,self.fields)
                return True
            except FileExistsError:
                return False
        with ThreadPoolExecutor(max_workers=2) as pool:
            one=pool.submit(save,self.library,self.name)
            other=pool.submit(save,second,name)
            self.assertEqual(int(one.result())+int(other.result()),1)
        self.assertEqual(len(self.library.listing()['days']),1)

    def test_interrupted_write_leaves_no_partial_record(self):
        with patch('season_store.os.link',side_effect=OSError('disk full')):
            with self.assertRaises(OSError):
                self.library.save(self.name,self.fields)
        self.assertEqual(list(self.folder.iterdir()),[])
        self.assertEqual(self.library.listing()['days'],[])

    def test_corrupt_record_keeps_other_days_visible_and_blocks_writes(self):
        self.library.save(self.name,self.fields)
        path=self.folder/('c'*32+'.json')
        path.write_text('{')
        state=self.library.listing()
        self.assertEqual((len(state['days']),state['unreadable']),(1,1))
        with self.assertRaises(ValueError):
            self.library.save(self.name,{**self.fields,'revision':1})
        self.assertEqual(path.read_text(),'{')

    def test_versioned_update_preserves_first_copy_and_supports_undo(self):
        before=self.library.save(self.name,self.fields)
        revision=self.library.listing()['revision']
        revised=dict(self.fields,revision=revision,ids=[2,3],confirmed=[3],snow='groomed')
        with self.assertRaises(ValueError):
            self.library.publish(self.name,dict(revised,confirmed=[]),correct=True)
        with self.assertRaises(ValueError):
            self.library.publish(self.name,dict(revised,ids=[2,3,4]),correct=True)
        wrong='SkiCoach-20261219-123004-999abc.html'
        (self.reports/wrong).write_text('unrelated report for the same source')
        self.library.register(wrong,self.info)
        with self.assertRaises(ValueError):
            self.library.publish(wrong,revised,correct=True)
        new,token=self.library.publish(self.name,revised,correct=True)
        self.assertEqual([t['num'] for t in new['turns']],[2,3])
        self.assertEqual(new['snow'],'groomed')
        self.assertEqual(self.library.listing()['days'],[new])
        with self.assertRaises(FileExistsError):
            self.library.publish(self.name,dict(revised,pitch='steep'),correct=True)
        with self.assertRaises(ValueError):
            self.library.publish(self.name,dict(revised,revision=1),correct=True)
        prior,token2=self.library.publish(self.name,dict(self.fields,revision=token),correct=True)
        self.assertEqual(before,prior)
        self.assertEqual(revision,token2)
        # Switching between these two versions again need not duplicate the files.
        self.library.publish(self.name,revised,correct=True)
        copies=[json.loads(p.read_text())['day'] for p in (self.folder/'.versions').glob('*.json')]
        self.assertCountEqual(copies,[new,before])
        self.assertEqual(self.library.listing()['days'],[new])

    def test_adjusting_conditions_cannot_overwrite_a_different_windows_edit(self):
        self.library.save(self.name,self.fields)
        current=self.library.listing()['revision']
        other=SeasonStore(self.folder,self.reports)
        second='SkiCoach-20261219-124544-998abc.html'
        (self.reports/second).write_text('another clip')
        other.register(second,dict(self.info,clip='b'*32))
        change=dict(self.fields,revision=current,date='2025-02-08')
        self.library.publish(self.name,change,correct=True)
        for stale in (1,current):
            with self.assertRaises(FileExistsError):
                other.save(second,dict(self.fields,revision=stale))
        self.assertEqual(len(self.library.listing()['days']),1)
        other.save(second,dict(self.fields,revision=other.listing()['revision']))
        self.assertEqual(len(self.library.listing()['days']),2)

    def test_failed_correction_keeps_saved_run_and_verified_video(self):
        before=self.library.save(self.name,self.fields)
        revision=self.library.listing()['revision']
        update=dict(self.fields,date='2025-02-21',revision=revision)
        for operation in ['os.link','os.replace']:
            with patch('season_store.'+operation,side_effect=OSError('disk full')):
                with self.assertRaises(OSError):
                    self.library.publish(self.name,update,correct=True)
            self.assertEqual(self.library.listing()['days'],[before])
            self.assertEqual(self.library.listing()['revision'],revision)
        self.report.write_text('changed after launch')
        with self.assertRaises(ValueError):
            self.library.publish(self.name,update,correct=True)
        self.assertEqual(self.library.listing()['days'],[before])

    def test_hand_marks_are_bound_to_the_saved_turn_selection(self):
        fields=dict(self.fields,drill='handCheck')
        for wrong in ([],[[1,'apart']],[[3,'near']],[[2,'score']],[[2,'near'],[2,'near']],
                      [[2,'apart','wrong']],[[True,'unclear']]):
            with self.assertRaises(ValueError):
                self.library.save(self.name,dict(fields,hands=wrong))
        with self.assertRaises(ValueError):
            self.library.save(self.name,fields)
        with self.assertRaises(ValueError):
            self.library.save(self.name,dict(self.fields,hands=[[2,'unclear']],replayOnly=True))
        saved=self.library.save(self.name,dict(fields,hands=[[2,'near']]))
        self.assertEqual(saved['hands'],[[2,'near']])
        state=self.library.listing()
        self.assertEqual(state['days'],[saved])
        changed=dict(fields,revision=state['revision'],hands=[[2,'unclear']],drill='handFilm')
        day,_=self.library.publish(self.name,changed,correct=True)
        self.assertEqual(day['hands'],[[2,'unclear']])
        self.assertEqual(day['turns'],saved['turns'])
