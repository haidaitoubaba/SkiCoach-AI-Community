"""A proposed clock offset is never proof that two videos overlap."""
import math
from pathlib import Path
import sys
import unittest

import cv2 as cv
import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import section_match as match
from replay_alignment import background_motion,common_transform


def sample(start,sign=1):
    t=range(start,start+92)
    return dict(clip=str(start),frames=920,
                signature=[round(sign*(23*math.sin(i*.237)+6*math.cos(i*.44))) for i in t],
                framing=[round(sign*21*math.cos(i*.155)) for i in t])


class Pictures:
    """Stand in for a decoder. Same snow, skyline, path and size across trials."""
    def __init__(self,start,mirror=False,other=False):
        self.start,self.mirror,self.other=start,mirror,other
        self.pos=0

    def get(self,prop):
        assert prop==cv.CAP_PROP_POS_FRAMES
        return self.pos

    def set(self,prop,index):
        assert prop==cv.CAP_PROP_POS_FRAMES
        self.pos=index
        return True

    def grab(self):
        self.pos+=1
        return True

    def read(self):
        time=self.pos+self.start
        self.grab()
        frame: np.ndarray=np.full((96,140,3),230,dtype=np.uint8)
        frame[:24]=100
        x=70+round(15*math.cos(time*.09))
        offset=5 if self.other else 0
        frame[40:79,x+offset-5:x+offset+5]=40
        frame[44:50,x-10:x+10]=60
        frame[36:40,x-3:x+3]=20
        return True,cv.flip(frame,1) if self.mirror else frame


class PartialClipTests(unittest.TestCase):
    def test_recovers_signed_lag_in_both_directions_including_mirrors(self):
        for sign in (1,-1):
            a,b=sample(0),sample(8,sign)
            self.assertEqual(match.proposal(a,b),(0,-80,sign))
            self.assertEqual(match.proposal(b,a),(0,80,sign))
            b.pop('framing')
            self.assertIsNone(match.proposal(a,b))

    def test_uninformative_or_missing_pictures_cannot_prove_a_match(self):
        blank: np.ndarray=np.full((64,96),240,dtype=np.uint8)
        photo=match.regions(blank,(.5,.5,.35))
        self.assertLess(match.similarity(photo,photo),.91)
        self.assertIsNone(match.regions(blank,(.5,.5,.02)))
        self.assertFalse(match.matched([(i,i,.99,.01) for i in range(7)]))
        self.assertFalse(match.matched([(i,i,.99,.42) for i in range(4)]))
        self.assertFalse(match.matched([(i,i,.92,.42) for i in range(7)]))

    def test_correspondences_need_both_scene_and_skier(self):
        data=dict(frames=[[70,57,41,[1]]]*320,width=140,height=96)
        same=match.inspect(Pictures(0),Pictures(41,True),data,data,-37,-1)
        hits=match.matched(same)
        self.assertGreaterEqual(len(hits),5)
        self.assertTrue(all(abs(j-i+41)<=1 for i,j in hits))
        different=match.inspect(Pictures(0),Pictures(41,True,True),data,data,-37,-1)
        self.assertFalse(match.matched(different))
        shifted=match.inspect(Pictures(0),Pictures(41,True),data,data,-20,-1)
        self.assertFalse(match.matched(shifted))

    def test_a_crop_must_be_fixed_across_the_replay_and_use_background(self):
        # All trackable features in this first pair belong to the skier.
        rng=np.random.default_rng(5123)
        empty: np.ndarray=np.full((180,320),228,np.uint8)
        empty[72:108,138:182]=rng.integers(0,250,(36,44),dtype=np.uint8)
        box=(.5,.5,.23)
        self.assertIsNone(background_motion(empty,empty,box))

        def sequence(scales):
            samples=[]
            rows=[]
            for i,scale in enumerate(scales):
                image: np.ndarray=np.full((180,320),232,np.uint8)
                for _ in range(140):
                    x,y=int(rng.integers(5,310)),int(rng.integers(6,175))
                    cv.circle(image,(x,y),2,int(rng.integers(20,180)),-1)
                transform=cv.getRotationMatrix2D((159.5,89.5),1.05,scale)
                other=cv.warpAffine(image,transform,(320,180),borderMode=cv.BORDER_REPLICATE)
                # Opposite movement at the centre must not move the crop.
                other[72:108,138:182]=empty[72:108,138:182]
                samples.append((i,box,image,{0:other}))
                rows.append((i,{j:1.0-abs(j)/10 for j in range(-6,7)}))
            return common_transform(samples,rows)

        expected=cv.getRotationMatrix2D((159.5,89.5),1.05,1.032)
        recovered=sequence([1.032]*7)
        self.assertIsNotNone(recovered)
        for point in ((20,30,1),(160,90,1),(300,160,1)):
            self.assertLess(float(np.linalg.norm((recovered-expected)@point)),.8)
        self.assertIsNone(sequence([.94,.96,.98,1.,1.02,1.04,1.06]))

    def test_rejects_inconsistent_individual_alignments(self):
        # Shift enough intervals in different directions that no one
        # clock can account for five of the seven checked pictures.
        class Jitter(Pictures):
            def read(self):
                pos=self.pos
                self.start=40+(-5,0,5)[(pos//39)%3]
                return super().read()
        data=dict(frames=[[70,57,41,[1]]]*320,width=140,height=96)
        points=match.inspect(Pictures(0),Jitter(40),data,data,-40,1)
        self.assertFalse(match.matched(points))
