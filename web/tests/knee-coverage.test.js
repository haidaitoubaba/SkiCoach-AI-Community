import test from 'node:test'
import assert from 'node:assert/strict'
import {kneeCoverage,coverageText,coverageHTML} from '../src/knee-coverage.js'
const ok = {kneeL:125,kneeR:152}
const rows = (n,m) => Array.from({length:m},(_,i)=>i<n?ok:{kneeL:120})
test('fixed denominator and exact thresholds including values just below',()=>{
  for(const [n,band] of [[0,'limited'],[499,'limited'],[500,'partial'],[749,'partial'],[750,'normal'],[899,'normal'],[900,'full'],[1000,'full']]){
    const c=kneeCoverage(rows(n,1000))
    assert.equal(c.band,band)
    assert.equal(c.percent,Math.floor(n/10))
    assert.match(coverageText(c,zh=>zh),/双膝可测率/)
    assert.match(coverageText(c,(_,en)=>en),/Both knees measurable/)
  }
  assert.equal(kneeCoverage([]),null)
  assert.equal(coverageHTML(null,zh=>zh),'')
  assert.equal(kneeCoverage([null,ok,{kneeL:0,kneeR:NaN},{kneeL:null,kneeR:110}]).count,1)
})
test('whole run cannot hide a missing peak or a lost phase in a selected turn',()=>{
  const f=rows(120,120),t={a:10,b:111,peak:60}
  f[60]=null
  assert.equal(kneeCoverage(f).band,'full')
  assert.deepEqual(kneeCoverage(f,t).gaps,[2])
  f.fill(null,23,48)
  assert.deepEqual(kneeCoverage(f,t).gaps,[1,2])
  assert.equal(kneeCoverage(f,t).total,101)
})
