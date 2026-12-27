"""Exercise automatic windows and view masking without private data."""
from pathlib import Path
import sys
import unittest

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import automatic_views as views
import turn_windows as windows


class AutomaticReview(unittest.TestCase):
    def setUp(self):
        self.data=np.zeros((390,38))
        self.data[:,31]=28*np.sin((np.arange(390)-15)*np.pi/120)
        self.data[:,37]=1

    def test_dropouts(self):
        self.data[92:101,37]=0
        turns,records=windows.candidates(self.data)
        self.assertEqual(len(turns),3)
        self.assertEqual(records[0]['state'],'candidate')
        self.assertEqual(records[0]['gap'],9)
        self.data[80:110,37]=0
        turns,records=windows.candidates(self.data)
        self.assertEqual(len(turns),2)
        self.assertEqual(records[0]['state'],'missing')

    def test_manual(self):
        turns,_=windows.candidates(self.data,'0.6 4.433\n4.7 8')
        self.assertEqual([(t[0][0],t[0][-1]) for t in turns],[(18,133),(141,240)])
        for bad in ['0 4\n3 5','0 nan','1 20','-1 3','3 3.5','6 1','4']:
            with self.assertRaises(ValueError):
                windows.candidates(self.data,bad)

    def test_low_visibility(self):
        vis=np.ones((390,13))
        vis[60:69,10]=0
        t: dict=dict(edges=[0,15,30,90,110,120],side=1,poses=[[1]*26 for _ in range(120)],
               metrics=[[1]*11 for _ in range(120)],axes=[None]*120)
        views.classify(t,self.data,vis,Path('.'))
        self.assertIsNone(t['front'])
        self.assertFalse(t['sideFrames'])
        self.assertIsNone(t['poses'][65])
        self.assertTrue(all(x is None for x in t['metrics'][65]))

    def test_axis_requires_line(self):
        boots=np.array([[130,200],[170,200]])
        patch: np.ndarray = np.full((320,320),220,np.uint8)
        self.assertIsNone(views.ski_line(patch,boots))
        patch[210:214,60:235]=0
        self.assertAlmostEqual(views.ski_line(patch,boots),0,places=2)

    def test_intervals_never_bridge(self):
        self.assertEqual(views.intervals([1]*7+[0]+[1]*5,20),[[20,27],[28,33]])
