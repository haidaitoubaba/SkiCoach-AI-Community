"""Predicted crops never produce measurements by themselves."""
import sys
from pathlib import Path
import unittest
import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
from pose_guard import Guide, crop


class Obs(unittest.TestCase):
    def setUp(self):
        self.image: np.ndarray=np.full((320,320,3),60,dtype=np.uint8)
        self.pose=np.ones((13,3))
        self.pose[:,:2]=[160,148]
        self.pose[0,1]=76
        self.pose[11:,1]=220
        self.box=np.array([300.,250.,168.])
        self.shape=(480,640,3)
        self.guide=Guide()

    def observe(self,t,box=None,colour=60):
        return self.guide.observe(t,self.box if box is None else box,self.pose,
                                  np.full_like(self.image,colour),self.shape)

    def test_occlusion_has_no_standalone_measurements(self):
        self.assertEqual(list(self.guide.proposals(0,self.box,True)),[])
        self.assertTrue(self.observe(0))
        self.assertTrue(self.observe(1,self.box+[10,0,0]))
        self.assertGreater(self.guide.predict(2)[0],310)
        self.assertEqual(self.guide.at,1)
        self.assertIsNone(self.guide.predict(16))
        self.assertEqual(list(self.guide.proposals(16,self.box,True)),[])

    def test_ignore_spectator_and_overlaid_text(self):
        self.assertTrue(self.observe(0))
        title=self.box+[120,70,-100]
        proposal=next(self.guide.proposals(1,title,False))
        self.assertLess(np.linalg.norm(proposal-self.box),2)
        self.assertFalse(self.observe(1,self.box+[150,0,0]))
        self.assertFalse(self.observe(2,self.box,215))
        self.assertEqual(self.guide.at,0)
        self.assertTrue(self.observe(3,self.box+[17,3,1]))

    def test_full_body_must_fit_inside_real_frame(self):
        self.assertFalse(self.observe(0,self.box-[0,220,0]))
        self.assertFalse(self.observe(0,self.box+[0,216,0]))
        self.assertFalse(self.observe(0,self.box+[345,0,0]))
        self.assertIsNone(self.guide.predict(1))

    def test_crop_does_not_move_the_aim(self):
        b=np.array([160.,148.,168.])
        before=b.copy()
        self.image[100:130,80:180]=140
        np.testing.assert_array_equal(self.image,crop(self.image,b))
        np.testing.assert_array_equal(b,before)

    def test_no_detector_success_means_no_measurement_in_a_search_gap(self):
        from pose_guard import sample
        from track import automatic_pose
        self.assertTrue(self.observe(0))
        frame: np.ndarray=np.full(self.shape,60,dtype=np.uint8)
        _,pts,_=sample(self.guide,frame,1,self.box,True,
                       lambda img:np.zeros((13,3)),automatic_pose)
        self.assertFalse(pts.any())
        self.assertEqual(self.guide.at,0)
        _,pts,_=sample(self.guide,frame,2,self.box,True,
                       lambda img:self.pose.copy(),automatic_pose)
        self.assertEqual(self.guide.at,2)
        np.testing.assert_array_equal(pts,self.pose)

    def test_dropped_tail_bursts_and_interrupted_real_sequence(self):
        from pose_guard import supported
        mask: np.ndarray=np.zeros(80,dtype=bool)
        mask[[0,3,4,7,25,26,28,64,79]]=True
        np.testing.assert_array_equal(np.flatnonzero(supported(mask)),[0,3,4,7])
        self.assertEqual(mask.sum(),9)
        self.assertFalse(supported(~np.ones(9,bool)).any())

    def test_short_orphan_is_rejected_without_cutting_a_nearby_recovery(self):
        from pose_guard import supported
        mask: np.ndarray=np.zeros(180,bool)
        mask[1:52]=True
        mask[64:71]=True
        mask[121:129]=True
        filtered=supported(mask)
        self.assertTrue(filtered[64:71].all())
        self.assertFalse(filtered[121:129].any())
        self.assertEqual(mask.sum(),66)

    def test_click_does_not_follow_a_different_skier_after_gap(self):
        from pose_guard import selected
        mask: np.ndarray=np.ones(60,bool)
        mask[13:28]=False
        mask[37:41]=False
        poses=np.tile(self.pose,(60,1,1))
        boxes=np.tile(self.box,(60,1))
        boxes[:13,0]=80
        keep=selected(mask,poses,boxes,[30,300,250])
        self.assertFalse(keep[:28].any())
        np.testing.assert_array_equal(keep[28:],mask[28:])
        for seed in ([8,300,250],[20,300,250],[30,45,77],[30,390,250]):
            with self.assertRaisesRegex(ValueError,'Click'):
                selected(mask,poses,boxes,seed)

    def test_smoothing_is_invariant_to_crop_changes(self):
        import track, tempfile, json
        import cv2 as cv
        with tempfile.TemporaryDirectory() as temp:
            root=Path(temp)
            (root/'poses').mkdir()
            (root/'track.json').write_text(json.dumps(dict(automatic=True,proposal_gaps=[])))
            (root/'source.json').write_text('{"width":640,"height":480}')
            for j in [0,10,20,30,39]:
                cv.imwrite(str(root/'poses'/f'{j}.jpg'),self.image)
            world=self.pose[:,:2]+[140,102]
            world[1:3]=[[261,196],[303,199]]
            world[7:9]=[[280,245],[316,247]]
            world[11:]=[[301,322],[335,322]]
            boxes=np.tile(self.box,(40,1))
            boxes[::2]+=[9,-8,25]
            poses=np.tile(self.pose,(40,1,1))
            poses[:,:,:2]=(world-boxes[:,None,:2])*168/boxes[:,None,2:]+[160,148]
            np.savez(root/'raw.npz',track=boxes,points=poses)
            track.smooth(root)
            d=np.load(root/'data.npy')
            self.assertTrue(d[:,37].all())
            real=(d[:,3:29].reshape(-1,13,2)-[160,148])*boxes[:,None,2:]/168+boxes[:,None,:2]
            np.testing.assert_allclose(real,np.broadcast_to(world,real.shape),atol=.01)
