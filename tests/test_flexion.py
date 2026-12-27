"""Geometry checks for the offline report, with no user media."""
import shutil
import subprocess
import unittest
from pathlib import Path


class Flexion(unittest.TestCase):
    @unittest.skipUnless(shutil.which('node'), 'Requires Node for browser geometry')
    def test_projected_height_and_joint_masks(self):
        src = (Path(__file__).resolve().parents[1]/'06_Analysis_Engine'/'cycles.tpl').read_text()
        geometry = src[src.index('function points('):src.index('// Retain only')]
        geometry += src[src.index('const flexIds='):src.index('function drawFlex(')]
        subprocess.run(['node'], check=True, input=geometry + """
const assert=require('node:assert/strict')
const close=(v,w)=>assert(Math.abs(v-w)<1e-6)
function sample(x,y,review=true,side=1){
 const pose=Array.from({length:13},()=>[160,110])
 for(let j=0;j<2;j++){
  const u=130+40*j
  pose[7+j]=[u,120];pose[9+j]=[u+x,120+y];pose[11+j]=[u+2*x,120+2*y]
 }
 const t={poses:[pose.flat()],side,edges:[0],metrics:[[]],sideFrames:review?[[0,1]]:[]}
 flexValues(t,0)
 return t
}
const upright=sample(0,40),lean=sample(24,32)
close(upright.metrics[0][6],100)
close(lean.metrics[0][6],80)
close(lean.metrics[0][14],100)
close(lean.metrics[0][7],180)
assert.equal(sample(0,40,false).metrics[0][7],null)
upright.poses[0][22]=90
flexValues(upright,0)
close(upright.metrics[0][8],135)
close(upright.metrics[0][11],-45)
upright.side=-1
flexValues(upright,0)
close(upright.metrics[0][7],135)
upright.poses[0]=null
flexValues(upright,0)
for(const m of flexIds)assert.equal(upright.metrics[0][m],null)
""", text=True)
