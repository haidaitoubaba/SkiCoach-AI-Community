"""Counterexamples for identity continuity, independent of pose accuracy."""
import sys
from pathlib import Path
import unittest

import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
from continuity import crossings, restrict


class ContinuityTests(unittest.TestCase):
    @staticmethod
    def scene(other):
        frames=126
        rows=[]
        anchors=[]
        for t in range(frames):
            x=200+2*t
            # The small leg box and the duplicate dark-jacket box belong
            # to the same actor. Only the fourth candidate can cross.
            seen=[(x,220,105,2.2),(x+9,217,99,2.0),(x+63,264,29,1.3)]
            gap=other(t)
            if gap is not None:seen.append((x+gap,222,100,1.8))
            rows.append(seen)
            anchors.append([3*t,x,220,105])
        return crossings(rows,np.array(anchors,dtype=float),frames*3)

    def test_side_by_side_and_brief_objects_do_not_claim_a_crossing(self):
        self.assertEqual(self.scene(lambda t:128),[])
        self.assertEqual(self.scene(lambda t:None),[])
        self.assertEqual(self.scene(lambda t:50 if 40<t<44 else None),[])

    def test_overlap_is_ambiguous_even_if_the_path_bounces_to_the_other_person(self):
        for sign in (1,-1):
            for bounce in (False,True):
                spans=self.scene(lambda t:sign*(abs(63-t) if bounce else 63-t)*6)
                self.assertEqual(len(spans),1)
                start,end=spans[0]
                self.assertLess(start,165)
                self.assertGreater(end,219)

    def test_approach_and_partial_departure_on_either_side_of_an_occlusion(self):
        # The neighbour vanishes at 0.9 heights and reappears just over
        # one height away. Do not assume it is safe to stitch the tracks.
        def separation(t):
            if t<=35:return 90+7*(35-t)
            if t>=60:return -104-9*(t-60)
            return None
        for sequence in (separation,lambda t:separation(125-t)):
            spans=self.scene(sequence)
            self.assertEqual(len(spans),1)
            self.assertLess(spans[0][0],3*65)
            self.assertGreater(spans[0][1],3*60)
        self.assertEqual(self.scene(lambda t:separation(t) if t<40 else None),[])

    def test_click_selects_one_side_of_a_crossing(self):
        points=np.zeros((260,13,3))
        points[:,0,1]=82
        points[:,11:,1]=224
        boxes=np.tile([288,202,168],(260,1))
        raw: np.ndarray=np.ones(260,dtype=bool)
        for pick,where in [(12,range(95)),(209,range(150,260)),(None,range(150,260))]:
            keep,why=restrict(raw,points,boxes,[[95,150]],pick)
            np.testing.assert_array_equal(np.flatnonzero(keep),list(where))
            self.assertEqual(why['reason'],'crossing')
        self.assertTrue(raw.all())

    def test_jump_at_click_does_not_change_earlier_skier_silently(self):
        points=np.zeros((180,13,3))
        points[:,0,1]=82
        points[:,11:,1]=224
        for missing in (0,6,12):
            boxes=np.tile([300,200,168],(180,1))
            boxes[100:,0]+=500
            mask: np.ndarray=np.ones(180,dtype=bool)
            mask[100-missing:100]=False
            for click in [100,142,None]:
                keep,why=restrict(mask,points,boxes,[],click)
                self.assertEqual(why['reason'],'jump')
                self.assertFalse(keep[99-missing] and keep[100])
                self.assertTrue(keep[100] if click is not None else keep[0])

    def test_ordinary_motion_and_brief_failed_pose_can_recover(self):
        points=np.zeros((120,13,3))
        points[:,0,1]=82
        points[:,11:,1]=224
        boxes=np.tile([200,200,168],(120,1))
        boxes[:,0]+=np.arange(120)*6
        mask: np.ndarray=np.ones(120,dtype=bool)
        mask[42:51]=False
        keep,why=restrict(mask,points,boxes,[],55)
        self.assertIsNone(why)
        np.testing.assert_array_equal(keep,mask)


    def test_camera_cut_between_two_steady_sequences(self):
        from continuity import ContinuityCheck
        rng=np.random.default_rng(1039)
        first=rng.integers(0,255,size=(108,176,3),dtype=np.uint8)
        next_skier=rng.integers(0,255,size=first.shape,dtype=np.uint8)
        evidence=ContinuityCheck()
        for i in range(80):
            image=first if i<40 else next_skier
            evidence.add(np.roll(image,i,axis=1),i,(70+i,54,86))
        self.assertEqual(list(evidence.cuts()),[[39,40]])
        boxes=np.tile([230,165,168],(80,1))
        positions=np.zeros((80,13,3))
        mask: np.ndarray=np.ones(80,dtype=bool)
        keep,why=restrict(mask,positions,boxes,[],55,evidence.cuts())
        np.testing.assert_array_equal(np.flatnonzero(keep),np.arange(40,80))
        self.assertEqual(why['reason'],'cut')

    def test_new_picture_at_identical_coordinates_versus_a_caption(self):
        from continuity import ContinuityCheck
        rng=np.random.default_rng(1207)
        original=rng.integers(0,255,size=(112,128,3),dtype=np.uint8)
        other=rng.integers(0,255,size=original.shape,dtype=np.uint8)
        # Nearly matched colour and texture with an abrupt content change.
        edited=np.uint8(original*.46+other*.54)
        captioned=original.copy()
        captioned[25:46]=[15,16,208]
        for replacement,expected in ((edited,[[19,20]]),(captioned,[])):
            clip=ContinuityCheck()
            for i in range(40):
                clip.add(original if i<20 else replacement,i,(63,56,78))
            self.assertEqual(list(clip.cuts()),expected)

    def test_low_contrast_splice_while_subject_moves(self):
        from continuity import ContinuityCheck
        rng=np.random.default_rng(7845)
        original=rng.integers(48,200,size=(112,216,3),dtype=np.uint8)
        another=rng.integers(48,200,size=original.shape,dtype=np.uint8)
        edited=np.uint8(original*.42+another*.58)
        # Both sequences move smoothly. A moderate cross-frame change
        # across the entire skier can still be a cut, even with dull colour.
        for change,expected in [(True,[[19,20]]),(False,[])]:
            sequence=ContinuityCheck()
            for i in range(40):
                x=70+2*i+(11 if i>=20 else 0)
                subject=edited if i>=20 and change else original
                frame=np.roll(subject,x-70,axis=1)
                sequence.add(frame,i,(x,56,78))
            self.assertEqual(list(sequence.cuts()),expected)

    def test_relative_difference_does_not_bridge_a_gap_or_cover_one_band(self):
        from continuity import ContinuityCheck
        for missed,weakest,excess in [(1,28,4),(0,4,4),(0,25,16)]:
            check=ContinuityCheck()
            check.samples=[(i,i+1,.93,excess) for i in range(17)]
            check.samples[8]=(8,9+missed,.54,30)
            check.changes=[(.19,weakest)]*17
            self.assertEqual(list(check.cuts()),[])

    def test_noisy_or_repeated_images_do_not_alone_mean_a_cut(self):
        from continuity import ContinuityCheck
        rng=np.random.default_rng(4122)
        noise=ContinuityCheck()
        constant=ContinuityCheck()
        for i in range(25):
            patch=rng.integers(0,255,size=(84,84,3),dtype=np.uint8)
            noise.add(patch,i,(42,42,81))
            constant.add(np.zeros_like(patch),i,(42,42,81))
        self.assertEqual(list(noise.cuts()),[])
        self.assertEqual(list(constant.cuts()),[])

    def test_untracked_tail_is_not_presented_as_a_ten_second_turn(self):
        import turn_windows
        data=np.zeros((390,38))
        data[:,31]=19*np.cos(np.arange(390)*np.pi/165)
        data[15:129,37]=1
        segments,_=turn_windows.segments(data)
        self.assertTrue(segments)
        self.assertTrue(all(t['a']>=15 and t['b']<=129 for t in segments))
        self.assertTrue(all(not t['edges'] for t in segments))
        data[:,37]=0
        self.assertEqual(turn_windows.segments(data),([],[]))

    def test_hand_marks_cannot_reclaim_an_uncertain_interval(self):
        import json
        import tempfile
        from track import focus_info
        with tempfile.TemporaryDirectory() as folder:
            path=Path(folder)
            span=dict(start=45,end=147,a=147,b=226,selected=True,reason='crossing')
            (path/'track.json').write_text(json.dumps(dict(automatic=True,focus=span)))
            self.assertEqual(focus_info(path,'1.5 4.9'),dict(focus=span))
            for line in ('1.49 4.95','1.30 4.70','4.6 7.0'):
                with self.assertRaises(ValueError):
                    focus_info(path,line)
