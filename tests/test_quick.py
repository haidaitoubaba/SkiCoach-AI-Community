"""Deterministic regression tests for the local assistant-free flow."""
from pathlib import Path
import sys
import unittest

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import auto_track
import quick


class QuickAnalysis(unittest.TestCase):
    def test_no_automatic_rating_for_low_coverage(self):
        with self.assertRaises(ValueError):
            quick.measure(np.zeros((90,38)), np.ones((90,13)))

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
