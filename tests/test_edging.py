"""Regression checks for paired timing, camera paths and day summaries."""
import shutil
import subprocess
import sys
import unittest
from pathlib import Path

ENGINE = Path(__file__).resolve().parents[1] / '06_Analysis_Engine'
sys.path.insert(0, str(ENGINE))
from reviewed_edges import attach_edges


class Edging(unittest.TestCase):
    def test_alignment(self):
        turn: dict = dict(number=2, edges=[1, 2, 3, 4, 5, 6], front=[2, 4], frames=[0]*5, side=1)
        person = dict(turns=[turn], support=dict(turn=2))
        demo = dict(turns=[turn.copy()])
        route: dict = dict(turns=[dict(number=2, edges=[0, 2, 3, 4, 5, 6],
                                 stats=dict(index=2, window=[2, 3]))],
                     feet=[[1, 1], [3, 3], None, [7, 8], [10, 10], [12, 12], [13, 13]])
        notes = [[['a', 'b'], ['c', 'd']]]
        with self.assertRaises(ValueError):
            attach_edges(person, demo, dict(frame=3), notes, route)
        self.assertNotIn('trace', turn)
        route['turns'][0]['edges'] = turn['edges']
        attach_edges(person, demo, dict(frame=3), notes, route)
        self.assertEqual(turn['trace']['xy'], [[0, 0], None, [4, 5], [7, 7], [9, 9]])
        self.assertNotIn('trace', demo['turns'][0])

    @unittest.skipUnless(shutil.which('node'), 'Browser calculations require Node')
    def test_timing(self):
        src = (ENGINE/'cycles.tpl').read_text()
        js = src[src.index('function points('):src.index('// Retain only')]
        js += src[src.index('function median('):src.index('// Uniform zoom')]
        js += src[src.index('function edgeValues('):src.index('function drawEdge(')]
        js += src[src.index('function daySummary('):src.index('function daysSetup(')]
        subprocess.run(['node'], input=js + """
const assert=require('node:assert/strict')
const p=Array(26).fill(100)
p[18]=140;p[19]=60;p[20]=180;p[21]=60;p[22]=100;p[24]=180
const t={side:1,poses:[p],metrics:[Array(20).fill(0)],n:5,edges:[0,1,2,3,4,5]}
edgeValues(t,0)
assert(Math.abs(t.metrics[0][24]-45)<1e-9)
assert.equal(t.metrics[0][25],0)
t.side=-1;edgeValues(t,0)
assert(Math.abs(t.metrics[0][25]+45)<1e-9)
t.metrics[0][19]=null;edgeValues(t,0)
assert.equal(t.metrics[0][23],null)
t.metrics=[30,30,null,12,25,26,27].map(x=>[x])
assert.equal(onset(t,0,25).i,4)
assert.equal(onset(t,0,25).bound,false)
assert.equal(onset(t,0,28),null)
t.metrics[3]=[28]
assert(onset(t,0,25).bound)
const day={schema:'ski-day-1',date:'2024-03-01',sides:daySummary([t,t])}
assert(validDay(day))
assert.equal(day.sides[1][0].v,null)
assert.equal(day.sides[0][0].n,2)
assert(!validDay({...day,date:'2026-02-30'}))
""", text=True, check=True)
