"""Synthetic shin geometry and approved-view masking."""
import shutil
import subprocess
import unittest
from pathlib import Path


class Coordination(unittest.TestCase):
    @unittest.skipUnless(shutil.which('node'), 'Browser calculations require Node')
    def test_gaps(self):
        src = (Path(__file__).resolve().parents[1]/'06_Analysis_Engine'/'cycles.tpl').read_text()
        js = src[src.index('function points('):src.index('// Retain only')]
        js += src[src.index('function flexGeometry('):src.index('function bend(')]
        js += src[src.index('function shinGeometry('):src.index('function drawCoordination(')]
        subprocess.run(['node'], input=js + """
const assert=require('node:assert/strict')
const p=Array.from({length:13},()=>[160,100])
p[7]=[140,100];p[8]=[180,100]
p[9]=[150,140];p[10]=[170,140];p[11]=[140,180];p[12]=[180,180]
const s=shinGeometry(p)
assert.equal(s.knees,20);assert.equal(s.ankles,40)
assert(Math.abs(s.inward-2*Math.atan(.25)*180/Math.PI)<1e-6)
const rotated=p.map(([x,y])=>[x*.8-y*.6,x*.6+y*.8])
assert(Math.abs(shinGeometry(rotated).ankles-40)<1e-6)
assert(Math.abs(shinGeometry(rotated).inward-s.inward)<1e-6)
const t={metrics:[[]],poses:[p.flat()],side:1,edges:[42],front:[42,43]}
coordinationValues(t,0)
assert(Math.abs(t.metrics[0][20]/t.metrics[0][21]-2)<1e-6)
t.front=[41,42];coordinationValues(t,0)
assert.equal(t.metrics[0][19],null)
p[9]=[140,140];p[10]=[180,140]
assert.equal(shinGeometry(p).inward,0)
""", text=True, check=True)
