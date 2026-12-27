"""Test the projected roll sign and masks without private footage."""
import shutil
import subprocess
import unittest
from pathlib import Path


class Separation(unittest.TestCase):
    @unittest.skipUnless(shutil.which('node'), 'Browser calculations require Node')
    def test_roll_sign_and_masking(self):
        src = (Path(__file__).resolve().parents[1]/'06_Analysis_Engine'/'cycles.tpl').read_text()
        js = src[src.index('function shoulderPelvis('):src.index('function drawSeparation(')]
        subprocess.run(['node'], input=js + """
const assert=require('node:assert/strict')
const pose=Array(26).fill(0)
pose[16]=20
pose[17]=10
const t={side:1,edges:[200],poses:[pose],metrics:[[0,0,0,30]]}
const gap=shoulderPelvis(t,0)
assert(Math.abs(gap-(30-Math.atan(0.5)*180/Math.PI))<1e-6)
t.side=-1;pose[17]=-10
assert.equal(shoulderPelvis(t,0),gap)
t.sideFrames=[[200,210]]
assert.equal(shoulderPelvis(t,0),null)
t.sideFrames=[[190,200]]
assert.equal(shoulderPelvis(t,0),gap)
pose[16]=7
assert.equal(shoulderPelvis(t,0),null)
pose[16]=20;t.metrics[0][3]=null
assert.equal(shoulderPelvis(t,0),null)
""", text=True, check=True)
