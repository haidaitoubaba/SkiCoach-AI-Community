"""Check that closing a report is reversible and cannot silently log a day."""
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import sys
import unittest

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
from report_index import DATA,ReportIndex
from season_store import SeasonStore
from track import digest


class RecentReports(unittest.TestCase):
    def setUp(self):
        tmp=TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root=Path(tmp.name)
        self.reports=self.root/'outputs'
        self.folder=self.root/'season'
        self.reports.mkdir()
        self.name='SkiCoach-20260119-213321-123abc.html'
        self.recording=dict(clip='9'*32,frames=[None]*120,method='auto',signature=[19,-11],
                      turns=[dict(number=2,a=30,b=110,p=70,side=-1,span=[78,82],
                                  state='ok',gap=0,coverage=100)])
        self.report=self.reports/self.name
        self.report.write_bytes(b'<html>'+DATA+json.dumps(self.recording).encode()+b'</script></html>')
        self.index=ReportIndex(SeasonStore(self.folder,self.reports))
        self.index.remember(self.name,digest(self.report),self.recording)
        self.receipt=self.index.root/(self.name+'.json')
        self.fields=dict(date='2026-01-18',task='medium',pitch='moderate',snow='firm',view='toward',
                         practice='new',ids=[2],confirmed=[],verified=True,revision=0)

    def fresh(self):
        return ReportIndex(SeasonStore(self.folder,self.reports))

    def test_log_only_after_explicit_save_in_new_session(self):
        self.assertEqual(set(json.loads(self.receipt.read_text())),{'name','sha256','clip','frames'})
        other=self.fresh()
        self.assertEqual(other.recent(),{'entries':[dict(name=self.name,frames=120)],'skipped':0})
        with self.assertRaises(ValueError):
            other.store.save(self.name,self.fields)
        self.assertEqual(other.reopen(self.name),self.report.read_bytes())
        self.assertFalse(self.folder.exists())
        day=other.store.save(self.name,self.fields)
        self.assertEqual(day['turns'][0]['p'],70)
        self.assertEqual(day['date'],'2026-01-18')
        after=self.fresh()
        self.assertEqual(after.recent(),{'entries':[],'skipped':0})
        self.assertEqual(after.store.listing()['days'],[day])
        self.assertEqual(after.store.replay(day['clip']),self.report.read_bytes())

    def test_comparison_has_no_save_path_and_demo_cannot_register(self):
        name='SkiCoach-20260119-222222-456def.html'
        pair=self.reports/name
        pair.write_text('<html>Side by side</html>')
        with self.assertRaises(ValueError):
            self.index.remember(name,digest(pair),dict(self.recording,synthetic=True))
        self.index.remember(name,digest(pair))
        after=self.fresh()
        self.assertEqual(after.recent()['entries'][0],dict(name=name,frames=None))
        self.assertEqual(after.reopen(name),pair.read_bytes())
        with self.assertRaises(ValueError):
            after.store.save(name,self.fields)

    def test_receipts_are_additive_and_verify_the_corresponding_report(self):
        with self.assertRaises(FileExistsError):
            self.index.remember(self.name,'c'*64)
        raw=self.report.read_bytes()
        self.report.write_bytes(raw+b'!')
        with self.assertRaises(ValueError):
            self.index.reopen(self.name)
        self.report.write_bytes(raw)
        item=json.loads(self.receipt.read_text())
        for changed in (dict(name='../example.html'),dict(frames=110),dict(clip='8'*32),
                        dict(path='bogus'),dict(frames=True)):
            self.receipt.write_text(json.dumps(dict(item,**changed)))
            with self.assertRaises(ValueError):
                self.index.reopen(self.name)
        self.assertFalse(self.index.store.active)
        self.assertFalse(self.folder.exists())

    def test_missing_links_and_malformed_receipts_are_isolated(self):
        self.receipt.with_name('SkiCoach-20260219-010203-456def.html.json').write_text('{')
        self.assertEqual(self.index.recent()['skipped'],1)
        target=self.report.rename(self.root/'moved.html')
        self.assertEqual(self.index.recent(),{'entries':[],'skipped':2})
        self.report.symlink_to(target)
        with self.assertRaises(ValueError):
            self.index.reopen(self.name)
        self.assertEqual(self.index.recent(),{'entries':[],'skipped':2})
        old=self.receipt.rename(self.root/'other')
        self.receipt.symlink_to(old)
        with self.assertRaises(ValueError):
            self.index.reopen(self.name)
        self.assertEqual(self.index.recent(),{'entries':[],'skipped':2})

    def test_reopening_bookmark_allows_a_new_selection_from_verified_evidence(self):
        first=self.fresh()
        first.reopen(self.name)
        saved=first.store.save(self.name,self.fields)
        version=first.store.listing()['revision']
        other=self.fresh()
        key=saved['clip']
        self.assertEqual(other.reopen_saved(key),self.report.read_bytes())
        next_day=dict(self.fields,date='2026-01-19',revision=version)
        new,new_version=other.store.publish('saved-'+key+'.html',next_day,correct=True)
        self.assertEqual(new,dict(saved,date='2026-01-19'))
        self.assertNotEqual(version,new_version)
        self.assertEqual(other.store.listing()['days'],[new])
        self.assertEqual(other.store.listing()['revision'],new_version)
        self.assertEqual(other.recent()['entries'],[])
        self.assertEqual(other.store.replay(key),self.report.read_bytes())
        with self.assertRaises(FileExistsError):
            first.store.publish(self.name,dict(next_day,snow='soft'),correct=True)
