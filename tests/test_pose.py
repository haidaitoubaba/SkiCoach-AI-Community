import sys
from pathlib import Path
import unittest

import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
from pose_compare import compare_path, evaluate, metrics, smooth, summarize, track, validate_cache
from pose_follow import update


class PoseChecks(unittest.TestCase):
    def setUp(self):
        self.boxes=np.array([[[0,158,285,319,.95],[112,60,204,228,.81]]])
        self.points=np.zeros((1,2,13,3))
        self.points[0,0]=[145,228,.9]
        self.points[0,1]=[160,140,.9]
        self.points[0,1,11:]=[170,212,.9]
        self.d=np.zeros((1,38))
        self.d[:,3:29]=self.points[0,1,:,:2].ravel()
        self.d[:,37]=1

    def test_select_seeded_skier_and_mask_foreground(self):
        _,overlap,ids=track(self.boxes,self.points)
        self.assertEqual(ids[0],1)
        self.assertTrue(overlap[0,11])
        self.assertFalse(overlap[0,7])
        result=evaluate(self.d,self.boxes,self.points)
        self.assertEqual(summarize(self.d,result)['onlyOld'],1)
        self.assertFalse(result[2][0,11])

    def test_near_tie_withheld(self):
        self.boxes[0,0]=self.boxes[0,1]
        self.points[0,0]=self.points[0,1]
        self.assertEqual(track(self.boxes,self.points)[2][0],-1)

    def test_no_verified_points_without_archive(self):
        self.d[0,37]=0
        self.boxes[0,0]=0
        result=evaluate(self.d,self.boxes,self.points)
        self.assertTrue(result[1].all())
        self.assertFalse(result[2].any())
        self.assertEqual(summarize(self.d,result)['onlyNew'],1)

    def test_disagreement_and_mask_propagation(self):
        self.boxes[0,0]=0
        self.d[0,13]+=12
        new,valid,agree,*_=evaluate(self.d,self.boxes,self.points)
        self.assertFalse(agree[0,5])
        valid[0,11]=False
        m=metrics(self.d[0],new[0],valid[0],1,True,None)
        self.assertIsNone(m[1])
        self.assertIsNone(m[8])
        self.assertIsNotNone(m[0])

    def test_smoothing_preserves_separated_segments(self):
        p=np.array([0.,0.,99.,10.,10.]).reshape(5,1,1)
        valid=p[:,:,0]!=99
        np.testing.assert_allclose(smooth(p,valid),p)

    def test_follow_missing_and_center_distance(self):
        center,speed,scale,ok=update(np.array([10,10]),np.ones(2),100,[],[])
        self.assertFalse(ok)
        np.testing.assert_allclose(center,[11,11])
        self.d[0,:3]=[8,7,100]
        self.assertEqual(compare_path(self.d,np.array([[11,11,100,0]]))['median'],5)

    def test_external_input_contract(self):
        validate_cache(1, self.boxes, self.points)
        with self.assertRaises(ValueError):
            validate_cache(2, self.boxes, self.points)
        with self.assertRaises(ValueError):
            validate_cache(1, self.boxes, self.points[:, :, :12])
        self.points[0, 0, 0, 2] = 1.1
        with self.assertRaises(ValueError):
            validate_cache(1, self.boxes, self.points)
