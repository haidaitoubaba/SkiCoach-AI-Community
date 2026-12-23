import sys
import unittest
from pathlib import Path
import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import cycles


class Cycles(unittest.TestCase):
    def test_filter_keeps_true_end_before_incomplete_turn(self):
        def turn(start,complete):
            return dict(starts=list(range(start,start+5)),peak=start+2,
                        complete=complete,pole=None,notes=[],side=1)
        items = cycles.turns(dict(n=25,turns=[turn(0,False),turn(8,True),turn(17,False)]))
        self.assertEqual(items[0]['edges'],[8,9,10,11,12,17])
        self.assertEqual(items[0]['number'],2)
        self.assertIsNone(cycles.summary(items)['gap'])

    def test_unrounded_timing(self):
        def item(side,n):
            return dict(side=side,edges=[0,4,10,19,24,n])
        stats = cycles.summary([item(1,30),item(-1,32),item(1,30),item(-1,40)])
        self.assertAlmostEqual(stats['gap'],20)
        self.assertEqual(stats['groups'][0]['cv'],0)
        self.assertAlmostEqual(stats['groups'][1]['phase'][-1],.4)

    def test_mask_and_mirror(self):
        d=np.zeros(38)
        self.assertEqual(cycles.measure(d,1,True,[0,0,1,1]),[None]*11)
        d[37]=1
        d[29:37]=[15,25,22,30,125,140,130,150]
        vals=cycles.measure(d,-1,False,None)
        self.assertEqual(vals[:4],[-15,-25,-10,None])
        self.assertEqual(vals[6:],[None]*5)
        self.assertEqual(cycles.measure(d,1,True,None)[7:],[140,125,150,130])

    def test_no_axis_across_break(self):
        axes=cycles.ski_axes([[0,1,2,3,4],[2,3,4,5,6],[3],[5,1,2,3,4]])
        self.assertEqual(axes[1],[2,3,4,5])
        self.assertNotIn(4,axes)
