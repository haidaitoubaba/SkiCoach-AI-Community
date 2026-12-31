import test from 'node:test'
import assert from 'node:assert/strict'
import { suggestedView, suggestedLine, resolveRun } from '../src/auto-run.js'
import { coach, makeDay, stamp, measure, limit } from '../src/coaching.js'
import { check, validDay } from '../src/book.js'
import { manualTurns } from '../src/evidence.js'

const auto = { view:'unknown', line:'unknown', level:'general', pitch:'gentle', camera:'steady', snow:'groomed' }
function pose(sign, confidence = 1) {
  const p = Array.from({ length: 13 }, () => [0.5, 0.5, confidence])
  p[0][1] = 0.2
  p[11][1] = p[12][1] = 0.8
  p[1][0] += 0.12 * sign
  p[2][0] -= 0.12 * sign
  p[7][0] += 0.08 * sign
  p[8][0] -= 0.08 * sign
  return { p }
}
const frames = (...signs) => ({
  width: 640, height: 960, records: signs.flatMap(s => Array(15).fill(pose(s)))
})
const turns = (...times) => times.map((t, i) => ({
  start: 0, end: t, state: 'timed', span: [t - .1, t + .1], side: i % 2 ? -1 : 1
}))
test('view needs consistent visible shoulder and hip order over time', () => {
  assert.equal(suggestedView(frames(1)), 'front')
  assert.equal(suggestedView(frames(-1)), 'back')
  for (const sample of [frames(-1,1), frames(1,0), {...frames(1,1),records:[...frames(1).records,...Array(15).fill({})]}, frames(0), frames(), frames(1,0,0),
    {...frames(), records:Array(25).fill(pose(1,0.25))}, {...frames(1), width:10}])
    assert.equal(suggestedView(sample),'unknown')
})
test('cadence suggests only stable, two-sided turns and abstains near boundaries', () => {
  assert.equal(suggestedLine(turns(1,1.2,1.05)), 'short')
  assert.equal(suggestedLine(turns(2.1,2,2.2)), 'medium')
  assert.equal(suggestedLine(turns(4,4.1,4.3)), 'open')
  assert.equal(suggestedLine(turns(1,4,2)), 'mixed')
  for(const sample of [turns(1,1),turns(1.4,1.4,1.4),turns(1,1,1).map(t=>({...t,side:-1})),
    turns(1,1,1).map(t=>({...t,span:null})),turns(1,1,1).map(t=>({...t,state:'check'}))])
    assert.equal(suggestedLine(sample),'unknown')
})
test('automatic analysis never assigns a skill grade and respects corrections and interruptions', () => {
  const report={...frames(1),turns:turns(1,1,1)}
  assert.deepEqual(resolveRun(auto,report),{...auto,view:'front',line:'short',estimated:['view','line']})
  assert.deepEqual(resolveRun(auto,report,true),auto)
  assert.deepEqual(resolveRun({...auto,view:'unclear',line:'unclear'},report),auto)
  const input={...auto,level:'wedge',view:'back',line:'mixed'}
  assert.deepEqual(resolveRun(input,report),input)
})
function record(profile) {
  const day=makeDay({profile,id:'a'.repeat(64),date:'2025-01-01',manual:true,
    report:{start:0,end:9,fps:10,records:[],readings:0},turns:manualTurns([0,2,4,6,8],-1),changes:{}})
  return stamp(day,coach(day,[]))
}
test('uncertain camera and size cannot create a numeric retest, records still round trip',()=>{
  const day=record(auto)
  assert.equal(measure(day).gap,null)
  assert.equal(limit(day),'direction')
  assert.equal(limit(record({...auto,view:'front'})),'size')
  const book={schema:'skicoach-local-3',days:[day]}
  assert.deepEqual(check(JSON.parse(JSON.stringify(book))),book)
  assert.equal(validDay({...day,estimated:['view']}),false)
  assert.equal(validDay({...day,view:'front',estimated:['level']}),false)
})
