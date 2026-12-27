"""Offline fore-aft checks with synthetic points and reviewed axes."""
import shutil
import subprocess
import unittest
from pathlib import Path


class Balance(unittest.TestCase):
    @unittest.skipUnless(shutil.which('node'), 'Browser calculations require Node')
    def test_direction_scale_and_windows(self):
        src = (Path(__file__).resolve().parents[1]/'06_Analysis_Engine'/'cycles.tpl').read_text()
        js = src[src.index('function points('):src.index('// Retain only')]
        js += src[src.index('function median('):src.index('function bend(')]
        js += src[src.index('function skiVector('):src.index('function drawBalance(')]
        js += src[src.index('function pairedBalance('):src.index('function releaseOverview(')]
        subprocess.run(['node'], input=js + """
const assert=require('node:assert/strict')
const p=Array.from({length:13},()=>[160,110])
for(let j=0;j<2;j++){
 const u=130+40*j
 p[7+j]=[u,120];p[9+j]=[u+24,152];p[11+j]=[u+48,184]
}
const t={poses:[p.flat()],edges:[10,30],forward:1,side:-1,sideFrames:[[10,20]],metrics:[[]],axes:[[0,0,40,0]]}
balanceValues(t,0)
assert(Math.abs(t.metrics[0][15]+60)<1e-6)
t.forward=-1
balanceValues(t,0)
assert(Math.abs(t.metrics[0][16]-30)<1e-6)
t.axes=[];t.slopeKeys=[[10,0],[18,1]]
assert(Math.abs(skiVector(t,4)[1]+1/Math.sqrt(5))<1e-8)
assert.equal(skiVector(t,9),null)
assert.equal(skiVector(t,10),null)
delete t.forward
balanceValues(t,0)
assert.equal(t.metrics[0][15],null)
t.metrics=Array.from({length:20},(_,i)=>[i<10?i:null])
const b={...t,metrics:Array.from({length:20},(_,i)=>[i>=5?i:null])}
assert.equal(pairedBalance(t,b,0,0).med(0,0),7)
b.metrics[5][0]=null
assert.equal(pairedBalance(t,b,0,0).med(0,0),null)
""", text=True, check=True)
