import test from 'node:test'
import assert from 'node:assert/strict'
import {assess,emptyFocus,validFocus,previousGoal,compareGoal} from '../src/focus.js'
import {sampleRate} from '../src/sampling.js'
const day=(gap=.5,flags=3)=>({
  date:'2026-12-01',id:'a',method:'auto',model:'full',fps:30,view:'front',camera:'fixed',line:'medium',level:'parallel',snow:'packed',pitch:'green',readings:90,total:100,
  turns:Array.from({length:6},(_,i)=>({number:i+1,side:i%2?1:-1,start:3*i,end:3*i+1+(i%2?gap:0),span:[.8,1.7]})),
  focus:{...emptyFocus(),key:'tempo',phases:Array.from({length:6},(_,i)=>[i+1,flags>=2&&i%2?15:1,flags>=3&&i<2?20:0])}
})
for(let n=0;n<=3;n++)test('independent findings '+n,()=>{
 const d=day(n?.5:0,n)
 assert.equal(assess(d).findings.length,n)
 assert.ok(validFocus(d.focus,d))
})
test('remove turn without erasing denominator or original',()=>{
 const d=day();d.focus.skip=[1]
 const a=assess(d)
 assert.equal(a.findings.length,0)
 assert.deepEqual([a.stats.width.count,a.stats.width.n,a.stats.width.total],[1,5,6])
 assert.equal(d.turns.length,6)
})
test('insufficient angle data preserves timing only',()=>{
 for(const prop of [{view:'unknown'},{camera:'moving'},{level:'wedge'},{level:'general'}])
 assert.deepEqual(assess({...day(),...prop}).findings.map(s=>s.key),['tempo'])
 for(const terrain of ['bumps','varied'])assert.equal(assess(day(),{...day().focus,terrain}).findings.length,0)
})
test('import rejects invalid focus or private fields',()=>{
 const d=day()
 for(const x of [{phases:[[1,Infinity,null]]},{skip:[1,1]},{skip:[7]},{video:'private'},{responses:['later',null,5]}])
 assert.equal(validFocus({...d.focus,...x},d),false)
})
test('no false progress with lost frames, excluded turns, different settings or no agreement',()=>{
 const a=day(),b={...day(.05),id:'b'}
 const check=patch=>compareGoal({...b,...patch},a,patch.focus||b.focus,true).state
 assert.equal(check({}),'repeat')
 assert.equal(check({readings:89}),'missing')
 assert.equal(check({focus:{...b.focus,skip:[2]}}),'missing')
 for(const patch of [{view:'back'},{fps:60},{model:'heavy'},{line:'short'}])assert.equal(check(patch),'unmatched')
 assert.equal(compareGoal(b,a,b.focus).state,'unmatched')
 assert.equal(check(dayPatch(.5)),'steady')
 assert.equal(check(dayPatch(1)),'worse')
 function dayPatch(n){return {turns:day(n).turns}}
 a.focus.responses[0]='hard';assert.equal(check({}),'review')
 assert.equal(check(dayPatch(.5)),'easier')
 a.focus.responses[0]='better';assert.equal(check(dayPatch(1)),'review')
 assert.equal(check({}),'checkAgain')
 b.against='a';b.focus.responses[0]='better'
 assert.equal(compareGoal({...b,id:'c'},b,b.focus,true,[a,b]).state,'maintain')
 assert.equal(previousGoal(b,[{...b,id:'c'},b,a]),a)
})
test('timestamp rate selection distinguishes unsupported, NTSC, PAL and high-rate input',()=>{
 for(const [raw,want] of [[60,60],[59.94,60],[50,50],[30,30],[29.97,30],[25,25],[23.976,24],[undefined,30]])assert.equal(sampleRate(60,raw),want)
 assert.throws(()=>sampleRate(120,60))
})
import {drillChoice} from '../src/focus.js'
test('confirm prerequisites before suggesting drills and reduce load on hard feedback',()=>{
 const d=day(),f=d.focus
 const pick=k=>drillChoice(d,f,k).choice+1
 assert.equal(pick('balance'),0)
 assert.equal(pick('width'),0)
 f.slide=f.balance=true
 assert.equal(pick('balance'),1)
 assert.equal(pick('width'),4)
 f.responses[1]=f.responses[2]='hard'
 assert.equal(pick('balance'),0)
 assert.equal(pick('width'),0)
 d.level='wedge'
 assert.equal(pick('tempo'),8)
 f.partner=true
 assert.equal(pick('tempo'),7)
 d.level='expert';d.line='short';f.responses[0]='same'
 assert.equal(pick('tempo'),8)
 f.poleReady=true
 assert.equal(pick('tempo'),9)
 assert.ok(validFocus(f,d))
})
test('a resolved goal remains linked without inventing a finding on the next run',()=>{
 const a=day(),b={...day(.05,0),id:'b',against:'a'},c={...day(.05,0),id:'c',against:'b'}
 a.focus.responses[0]='better';b.focus.key=c.focus.key=null
 assert.equal(previousGoal(c,[c,b,a]),b)
 assert.equal(compareGoal(c,b,c.focus,true,[c,b,a]).state,'maintain')
})
