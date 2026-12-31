"""Exercise automatic windows and view masking without private data."""
from pathlib import Path
import sys
import unittest
import zipfile
from tempfile import TemporaryDirectory

import cv2

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import automatic_views as views
import turn_windows as windows


class AutomaticReview(unittest.TestCase):
    def setUp(self):
        self.data=np.zeros((390,38))
        self.data[:,31]=28*np.sin((np.arange(390)-15)*np.pi/120)
        self.data[:,37]=1

    def test_comparison_opens_on_evidence_not_extreme_movement(self):
        def turn(n,side=1,quality=100,gap=False):
            return dict(number=n,side=side,coverage=quality,candidate=gap,frontFrames=[[n*10,n*10+6]],peak=n*10)
        mine: dict=dict(turns=[turn(1,gap=True),turn(2,-1),turn(3,quality=92),turn(4,quality=97)])
        other=dict(turns=[turn(1),turn(2,-1,gap=True)])
        views.summaries(mine,other)
        self.assertEqual(mine['edging']['turn'],4)
        self.assertEqual(mine['support']['frame'],43)
        self.assertEqual(len(mine['balanceReview']['jumps']),4)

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

    def test_packed_and_individual_crops_preserve_the_same_ski_line(self):
        # Change shoulder width to present the side view in the last 30 frames.
        points=np.full((120,13,2),160.)
        points[:,1,0]=145
        points[:,2,0]=177
        points[70:,2,0]=160
        points[:,0,0]=180
        points[:,7,0]=149
        points[:,8,0]=170
        points[:,9:11,0]=166
        points[:,11:13,1]=200
        self.data[:120,3:29]=points.reshape(120,-1)
        def observed(folder):
            turn: dict=dict(edges=[0,15,30,90,110,120],side=1,poses=[[1]*26 for _ in range(120)],
                       metrics=[[1]*11 for _ in range(120)],axes=[None]*120)
            views.classify(turn,self.data,np.ones((390,13)),folder)
            return turn['axes']
        with TemporaryDirectory() as tmp:
            path=Path(tmp)
            patch: np.ndarray = np.full((320,320,3),220,np.uint8)
            patch[210:214,60:235]=0
            for i in range(90,120):
                cv2.imwrite(str(path/f'{i}.jpg'),patch)
            individual=observed(path)
            self.assertIsNotNone(individual[100])
            with zipfile.ZipFile(path/'crops.zip','x') as archive:
                for i in range(90,120):
                    archive.writestr(f'{i}.jpg',cv2.imencode('.jpg',patch)[1].tobytes())
            self.assertEqual(individual,observed(path))

    def test_axis_requires_line(self):
        boots=np.array([[130,200],[170,200]])
        patch: np.ndarray = np.full((320,320),220,np.uint8)
        self.assertIsNone(views.ski_line(patch,boots))
        patch[210:214,60:235]=0
        self.assertAlmostEqual(views.ski_line(patch,boots),0,places=2)

    def test_intervals_never_bridge(self):
        self.assertEqual(views.intervals([1]*7+[0]+[1]*5,20),[[20,27],[28,33]])
