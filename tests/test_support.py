"""Outside reach depends on turn direction and reviewed views."""
import shutil
import subprocess
import unittest
from pathlib import Path


class Support(unittest.TestCase):
    @unittest.skipUnless(shutil.which('node'), 'Browser calculations require Node')
    def test_reach(self):
        src = (Path(__file__).resolve().parents[1]/'06_Analysis_Engine'/'cycles.tpl').read_text()
        js = src[src.index('function points('):src.index('// Retain only')]
        js += src[src.index('function flexGeometry('):src.index('function bend(')]
        js += src[src.index('function legReach('):src.index('function drawReach(')]
        subprocess.run(['node'], input=js + """
const assert=require('node:assert/strict')
const p=Array.from({length:13},()=>[160,100])
p[7]=[140,100];p[8]=[180,100];p[9]=[140,150];p[10]=[180,140]
p[11]=[140,200];p[12]=[180,180]
const t={poses:[null,p.flat()],metrics:[[],Array(20).fill(0)],side:1,
         edges:[41,42,50,61,70,90],front:[42,60]}
const v=legReach(t,1)
assert(Math.abs(v-200/9)<1e-6)
assert.equal(legReach({...t,side:-1},1),-v)
assert(Math.abs(legReach({...t,poses:[null,p.flat().map(x=>x*2)]},1)-v)<1e-9)
assert.equal(legReach({...t,front:[40,42]},1),null)
assert.equal(legReach({...t,edges:[41,43,50,61,70,90]},1),null)
assert.equal(legReach({...t,side:0},1),null)
t.metrics[1][19]=null
assert.equal(legReach(t,1),null)
""", text=True, check=True)
