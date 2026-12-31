"""Paired clip paths must apply identical visibility and timing rules."""
from pathlib import Path
import sys
import unittest
import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import quick
import turn_windows as tw


def run_data(period=90, count=6):
    d = np.ones((period*count,38))
    d[:,31] = 25*np.sin(np.arange(len(d))*np.pi/period)
    return d, np.ones((len(d),13))


class Evidence(unittest.TestCase):
    def test_visibility_display_never_rounds_up_to_the_timing_threshold(self):
        lean=25*np.sin(np.linspace(.1,3,86))
        mask: np.ndarray=np.ones(86,dtype=bool)
        mask[10:75:8]=False
        turn=tw.inspect_range(lean,lean,mask,0,len(lean),'ok')
        self.assertEqual(turn['state'],'candidate')
        self.assertEqual(turn['coverage'],89)

    def test_unseen_ankle_not_rescued_by_other_ankle(self):
        d,v = run_data()
        v[120:134,11] = 0
        valid,turns = quick.measure(d,v)
        self.assertFalse(valid[120:134].any())
        self.assertFalse(any(t['full'] and t['a']<=125<t['b'] for t in turns))
        self.assertFalse(any(e[0]<=125<e[-1] for e,p,s in tw.candidates(d,visible=valid)[0]))

    def test_both_sides_of_hidden_reversal_are_not_timed(self):
        d,v = run_data()
        v[174:186,11:] = 0
        valid,turns = quick.measure(d,v)
        self.assertEqual([t['side'] for t in turns if t['full']],[-1,1])
        self.assertTrue(all(t['a']>=269 for t in turns if t['full']))
        self.assertTrue(all(edges[0]>=269 for edges,_,_ in tw.candidates(d,visible=valid)[0]))

    def test_small_interior_dropout_is_for_review_only(self):
        d,v = run_data()
        v[120:129,11:] = 0
        valid,turns = quick.measure(d,v)
        t = next(t for t in turns if t['a']<=125<t['b'])
        self.assertFalse(t['full'])
        self.assertEqual((t['state'],t['gap']),('candidate',9))
        self.assertEqual(t['gaps'],[[120,129]])
        self.assertTrue(valid[t['p']])
        self.assertIn((t['edges'],t['p'],t['side']),tw.candidates(d,visible=valid)[0])

    def test_missing_values_cannot_poison_or_create_nearby_measurements(self):
        d,v = run_data()
        v[133:139,11:] = 0
        baseline = quick.measure(d,v)[1]
        for x in (np.nan,np.inf,-500,127):
            d[133:139,31] = x
            self.assertEqual(quick.measure(d,v)[1],baseline)
        self.assertTrue(all(not 133<=t['p']<139 for t in baseline))

    def test_full_windows_agree_for_mirror_noise_and_gaps(self):
        rng = np.random.default_rng(239)
        for period in (39,60,95,130,181):
            d,v = run_data(period)
            d[:,31] += rng.normal(0,2,len(d))
            for gap in (0,3,8,15,28):
                start = round(period*1.3)
                v[:] = 1
                v[start:start+gap,11:] = 0
                ok,turns = quick.measure(d,v)
                self.assertGreaterEqual(sum(t['full'] for t in turns),2)
                windows,rows = tw.candidates(d,visible=ok)
                legal = [w for w,r in zip(windows,[r for r in rows if r['number']]) if r['state']=='ok']
                self.assertEqual([(t['edges'],t['p'],t['side']) for t in turns if t['full']],legal)
                flipped = d.copy()
                flipped[:,31] *= -1
                mirrored = quick.measure(flipped,v)[1]
                self.assertEqual([(t['a'],t['b'],t['side'],t['p'],t['state']) for t in turns],
                                 [(t['a'],t['b'],-t['side'],t['p'],t['state']) for t in mirrored])
                for edges,p,s in windows:
                    self.assertTrue(ok[p] and edges[2]<=p<edges[3])
                    self.assertGreater(min(np.diff(edges)),0)

    def test_three_frame_spikes_do_not_create_turns(self):
        d,v = run_data()
        d[:,31] = 0
        for i in range(1,6):
            d[i*90:i*90+3,31] = (-1)**i*55
        self.assertEqual(tw.candidates(d)[0],[])
        self.assertEqual(quick.measure(d,v)[1],[])

    def test_negative_fractions_and_absurd_times(self):
        for bad in ['-0.001 2','0 1e308','nan 2','0 1.1\n1.09 3']:
            with self.assertRaises(ValueError):
                tw.bounds(bad)

class Preprocessing(unittest.TestCase):
    def test_unreliable_foot_cannot_shift_adjacent_lean(self):
        from tempfile import TemporaryDirectory
        import cv2 as cv
        import track
        with TemporaryDirectory() as folder:
            path = Path(folder)
            (path/'poses').mkdir()
            (path/'track.json').write_text('{"automatic":true,"exclude":[[2,4]]}')
            for i in [0,10,20,30,39]:
                cv.imwrite(str(path/'poses'/f'{i}.jpg'),np.zeros((320,320,3),np.uint8))
            p = np.ones((40,13,3))
            p[:,:,:2] = [160,140]
            p[:,0,1] = 85
            p[:,1:3,1] = 100
            p[:,11:,1] = 215
            p[15:21,11,2] = .01
            p[15:21,11,0] = 20
            np.savez(path/'raw.npz', track=np.tile([90,160,150],(40,1)), points=p)
            track.smooth(path)
            data = np.load(path/'data.npy')
            self.assertTrue((data[15:21,37]==0).all())
            self.assertTrue((data[2:4,37]==0).all())
            self.assertEqual(data[:,37].sum(),32)
            np.testing.assert_allclose(data[:,31],0,atol=.01)

class ComparisonSummary(unittest.TestCase):
    def test_candidate_never_counts_as_independent_day_evidence(self):
        import shutil, subprocess
        if not shutil.which('node'):
            self.skipTest('Node needed to run offline report rules')
        tpl = (Path(__file__).resolve().parents[1]/'06_Analysis_Engine/cycles.tpl').read_text()
        methods = tpl[tpl.index('function daySummary('):tpl.index('function daysSetup(')]
        subprocess.run(['node'], input=methods+"""
const assert=require('node:assert/strict')
const median=a=>a[0]
const t={side:-1,n:60,metrics:[],edges:[0,10,20,30,40,60]}
const day=daySummary([t,{...t,candidate:true}])
assert.deepEqual(day[0][0],{n:1,v:null})
""", text=True,check=True)

class Sensitivity(unittest.TestCase):
    def test_same_motion_at_different_verticals(self):
        d,v=run_data()
        keep=d.copy()
        rows=quick.measure(d,v)[1]
        np.testing.assert_array_equal(d,keep)
        for t in rows:
            if t['full']:
                self.assertLess(t['span'][0],t['b']-t['a'])
                self.assertGreater(t['span'][1],t['b']-t['a'])
            else:
                self.assertIsNone(t['span'])
        manual=quick.measure(d,v,'3 6')[1][0]
        self.assertEqual(manual['span'],[90,90])

    def test_disappearing_arc_has_no_change_estimate(self):
        d,v=run_data()
        d[:,31]*=.55
        rows=quick.measure(d,v)[1]
        self.assertEqual(sum(t['full'] for t in rows),4)
        self.assertTrue(all(t['span'] is None for t in rows))

class BoundarySupport(unittest.TestCase):
    def test_initial_or_terminal_tilt_cannot_supply_a_missing_previous_turn(self):
        d,v=run_data(period=205)
        d[:,31]*=.7
        for offset in (-3.,3.):
            shifted=d.copy()
            shifted[:,31]+=offset
            for recording in (shifted,shifted[::-1].copy()):
                ok,turns=quick.measure(recording,v)
                full=[t for t in turns if t['full']]
                self.assertEqual(len(full),4)
                self.assertGreater(full[0]['a'],160)
                self.assertLess(full[-1]['b'],len(d)-160)
                other,_=tw.candidates(recording,visible=ok)
                self.assertEqual([t['edges'] for t in full],[e for e,p,s in other])
