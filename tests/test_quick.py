"""Deterministic regression tests for the local assistant-free flow."""
from pathlib import Path
import sys
import unittest

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import auto_track
import quick


class QuickAnalysis(unittest.TestCase):
    def test_normalized_picks_use_each_clip_dimensions_and_stop_at_last_frame(self):
        a=dict(width=1080,height=1920,n=1131)
        b=dict(width=1920,height=1080,n=602)
        self.assertEqual(auto_track.selection([18.8,.5,.5],a),(188,540,960))
        self.assertEqual(auto_track.selection([20.07,.5,.5],b),(200,960,540))
        self.assertIsNone(auto_track.selection(None,a))
        invalid: object
        for invalid in ([float('nan'),.5,.5],[1,True,0],[1,.5,1.01],[-1,0,0],[25,0,0],[1,2],{}):
            with self.assertRaises(ValueError):
                auto_track.selection(invalid,b)

    def test_no_automatic_rating_for_low_coverage(self):
        with self.assertRaises(ValueError):
            quick.measure(np.zeros((90,38)), np.ones((90,13)))

    def test_proposal_may_miss_one_tick_but_not_shift_a_pick_to_another_run(self):
        rows=[[(100+2*i,80,60,2.)] for i in range(41)]
        rows[20]=[(180,100,15,2.)]
        seed=(20,140,80)
        route=auto_track.path(rows,seed)
        self.assertGreater(len(route),36)
        self.assertNotIn(20,route[:,0])
        self.assertIn(auto_track.pick_frame(rows,seed),(19,21))
        rows[19]=rows[21]=[]
        with self.assertRaisesRegex(ValueError,'skier'):
            auto_track.path(rows,seed)

    def test_repeated_title_candidates_cannot_pull_the_path_away_from_the_skier(self):
        people=[[(115+i*3,110,62,1.7),(385,240,95,.4)] for i in range(80)]
        self.assertEqual(auto_track.reduce_overlays(people,400),people)
        rows=[[*r,*[(140+j*24,190,24,2.2) for j in range(5)]] for r in people]
        self.assertEqual(auto_track.path(rows)[38,3],24)
        ranked=auto_track.reduce_overlays(rows,400)
        self.assertEqual(auto_track.path(ranked)[38,3],62)
        self.assertEqual(auto_track.path(ranked,(38,385,240))[38,3],95)
        # Four isolated rows of stationary spectators should not bias a
        # whole clip. The original people remain in the same order.
        brief=rows[:4]+people[4:]
        self.assertEqual(auto_track.reduce_overlays(brief,400),brief)

    def test_preview_picks_a_visible_frame_inside_the_selected_turn(self):
        import base64
        import tempfile
        import cv2 as cv
        from unittest.mock import patch
        sample: dict=dict(width=200,height=120,frames=[[110,60,30,None]]*60,
                    turns=[dict(a=0,b=30,p=24,edges=True,number=1),
                           dict(a=30,b=60,p=32,edges=True,number=2)])
        sample['frames'][27]=[110,60,30,[30]]
        sample['frames'][28]=[110,60,30,[25]]
        # The second gap has no usable frame. It must not borrow turn one.
        video_frames: np.ndarray=np.zeros((120,200,3),dtype=np.uint8)
        video_frames[36:84,82:138,1]=225
        with tempfile.TemporaryDirectory() as tmp,patch.object(cv,'VideoCapture') as capture:
            movie=capture.return_value
            movie.retrieve.return_value=(True,video_frames)
            previews=quick.turn_previews(sample,Path(tmp)/'unused.mp4')
            self.assertEqual(list(previews),[1])
            self.assertEqual(previews[1]['frame'],27)
            pic=cv.imdecode(np.frombuffer(base64.b64decode(previews[1]['image']),np.uint8),1)
            assert pic is not None
            self.assertGreater(pic[:,:,1].mean(),110)
            self.assertLess(pic[:,:,0].mean(),10)
            movie.release.assert_called_once()

    def test_straight_clip(self):
        _, turns = quick.measure(np.ones((150,38)), np.ones((150,13)))
        self.assertEqual(turns, [])

    def test_boundaries_and_missing_poses(self):
        data = np.ones((360,38))
        data[:,31] = 24 * np.sin(np.arange(360)*np.pi/90)
        vis = np.ones((360,13))
        ok, turns = quick.measure(data,vis)
        self.assertTrue(ok.all())
        self.assertEqual([t['side'] for t in turns],[1,-1,1,-1])
        self.assertEqual([t['full'] for t in turns],[False,True,True,False])
        self.assertTrue(all(abs(t['a']-90*i)<=1 for i,t in enumerate(turns)))
        vis[120:160,11:13]=0
        ok, turns=quick.measure(data,vis)
        self.assertFalse(ok[130])
        self.assertFalse(any(t['full'] and t['a']<=130<t['b'] for t in turns))

    def test_select_another_skier(self):
        rows=[[(100+i,100,45,2),(240+i,120,46,1)] for i in range(30)]
        self.assertEqual(auto_track.path(rows)[15,1],115)
        self.assertEqual(auto_track.path(rows,(15,255,120))[15,1],255)
        with self.assertRaises(ValueError):
            auto_track.path(rows,(10,900,900))

    def test_snow_and_blank_frame(self):
        scene: np.ndarray = np.full((480,320,3),218,np.uint8)
        self.assertEqual(auto_track.candidates(scene),[])
        scene[210:270,149:171]=15
        x,y,h,_=auto_track.candidates(scene)[0]
        self.assertLess(abs(x-160)+abs(y-240)+abs(h-60),8)
