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

    @unittest.skipUnless(shutil.which('node'), 'Browser calculations require Node')
    def test_candidate_selection_and_missing_comparison_evidence(self):
        page = (Path(__file__).resolve().parents[1]/'06_Analysis_Engine'/'cycles.tpl').read_text()
        js=page[page.index('const replayOnly='):page.index('function automaticOptions(')]
        js+=page[page.index('function median('):page.index('function bend(')]
        js+=page[page.index('function pairedBalance('):page.index('function releaseOverview(')]
        js+=page[page.index('function pairedCue('):page.index('function autoObservation(')]
        subprocess.run(['node'],input=js+"""
const assert=require('node:assert/strict')
const run={autoComparison:true},tr=(zh,en)=>en
const make=(run,v)=>({run,peak:10,n:60,edges:[0,20],side:1,coverage:100,
 metrics:Array.from({length:20},()=>({19:v,25:null}))})
const a=make(0,8),b=make(1,2),c={...b,candidate:true}
const list=[a,c,b]
b.n=130
assert.equal(bestReference(a,1),b)
assert.equal(replayOnly(a,c),true)
assert.match(pairedCue(a,c,0,19),/Replay only/)
assert.match(pairedCue(a,{...b,side:-1},0,19),/Replay only/)
b.metrics.forEach(row=>row[25]=13)
assert.doesNotMatch(pairedCue(a,b,0,19),/13.0/)
for(const row of a.metrics.slice(0,7))row[19]=null
assert.match(pairedCue(a,b,0,19),/Too few/)
""", text=True, check=True)
