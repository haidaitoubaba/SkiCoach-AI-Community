import test from 'node:test'
import assert from 'node:assert/strict'
import {bestMatch, mapping, turnClock, markedTurns, onset, sessionDay, isDay} from '../src/pair-analysis.js'
import {commonPhase, stages} from '../src/kinematics.js'

const t={start:0,end:2,a:0,b:60,peak:28,side:-1,span:[2,2],duration:2,coverage:100}
const alt={...t,start:2,end:3.5,a:60,b:100,peak:82,duration:1.5}
test('same file excludes overlap, opposite side and less reliable alternatives',()=>{
  assert.equal(bestMatch(t,[t,{...alt,span:null},{...alt,side:1},alt],true),alt)
  assert.equal(bestMatch(t,[t,{...alt,side:1}],true),undefined)
})
test('two unequal turns keep monotonic reversible clocks and exclusive ends',()=>{
  for(const phased of [true,false]){
    const clock=turnClock([t,alt],phased)
    for(const turn of [t,alt]){
      const m=mapping(turn,phased)
      assert.equal(m.index(1),turn.b-1)
      for(let i=turn.a;i<turn.b;i++){
        const p=m.progress(i)
        assert.equal(m.index(p),i)
        assert.ok(Math.abs(clock.progress(clock.seconds(p))-p)<1e-6)
      }
    }
  }
})
test('manual ranges preserve visibility and reject overlaps',()=>{
  const r={start:0,end:3,fps:10,records:Array.from({length:30},(_,i)=>({p:[],lean:20-Math.abs(i-7)}))}
  assert.ok(markedTurns('0 1.5',r)[0].span)
  assert.throws(()=>markedTurns('0 1.5\n1 3',r),/ranges/)
  r.records.fill({},1,10)
  assert.throws(()=>markedTurns('0 1.5',r),/visibility/)
})
test('twenty paired positions cannot turn repeats into independent samples',()=>{
  const rows=Array.from({length:100},(_,k)=>({k}))
  const check=u=>commonPhase(u,u,rows,rows,stages[2],'k',true)
  assert.equal(check(t).total,20)
  assert.equal(check(t).delta,0)
  assert.equal(check({...t,b:10,peak:5}).enough,false)
})
test('threshold resets on gaps and days do not summarize a single turn',()=>{
  const rows=[25,26,null,30,30,31].map(x=>({x}))
  assert.deepEqual(onset({...t,b:6},rows,'x',25),{index:3,bound:true,pct:50})
  const d=sessionDay('2026-02-28',[t],Array(60).fill({}),new Map())
  assert.ok(isDay(d))
  assert.equal(d.sides[0][0].v,null)
  assert.ok(!isDay({...d,date:'2026-02-30'}))
})

