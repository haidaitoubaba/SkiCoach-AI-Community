import { test } from 'node:test'
import assert from 'node:assert/strict'
import { followTrack } from '../src/follow.js'

function fixture() {
  const records = Array.from({length:31},(_,i)=>({
    t:i/10, lean:10,
    p:Array.from({length:13},(_,j)=>[0.15+i*0.02,j>10?0.8:0.2+i%2*0.04,1])
  }))
  return {records, width:1000, height:500, fps:10}
}
test('Follow advances at intermediate video times, damps zoom and is seek independent',()=>{
  const report=fixture(), before=structuredClone(report)
  const at=followTrack(report)
  const first=at(1.4,14), between=at(1.45), last=at(1.5,15)
  assert.ok(first.frame.origin[0]<between.frame.origin[0] && between.frame.origin[0]<last.frame.origin[0])
  assert.ok(Math.abs(first.frame.size-last.frame.size)<2)
  assert.ok(Math.abs(between.row.p[1][0]-0.44)<1e-6)
  assert.deepEqual(at(1.4,14),first)
  assert.deepEqual(report,before)
})
test('Brief pose loss keeps framing, but never manufactures joints. Long gaps return to full view.',()=>{
  const report=fixture()
  report.records[10].p=null
  const at=followTrack(report)
  assert.equal(at(1,10).frame.strength,1)
  assert.equal(at(1,10).row.p,null)
  for(const row of report.records.slice(4,27)) row.p=null
  assert.equal(followTrack(report)(1.5,15).frame,null)
})
