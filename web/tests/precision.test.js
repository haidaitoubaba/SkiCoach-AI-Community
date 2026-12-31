import test from 'node:test'
import assert from 'node:assert/strict'
import {sampleRate} from '../src/sampling.js'
import {anchorAt} from '../src/anchors.js'
import {applyFit,compose,consensus,register} from '../src/registration.js'

test('fine sampling follows 24/25 fps and preserves high-rate and legacy grids',()=>{
  assert.deepEqual([23.976,25,29.97,30,60,undefined].map(f=>sampleRate(30,f)),[24,25,30,30,30,30])
  assert.equal(sampleRate(10,60),10)
  assert.throws(()=>sampleRate(100,60))
})
test('manual tracking stays local to chosen moments',()=>{
  const a=[{x:.2,y:.4,t:2,size:.2},{x:.6,y:.2,t:3,size:.4}]
  assert.deepEqual(anchorAt(a,2.5,100,100).box.map(Math.round),[40,30,30])
  assert.equal(anchorAt(a,4,100,100),null)
})
test('camera registration validates rotation, scale and translation on held out points',()=>{
  const m=[1.02,.04,-3,4]
  const pts=Array.from({length:50},(_,i)=>{
    const p=[i%10*17,Math.floor(i/10)*20]
    return [...p,...applyFit(m,p)]
  })
  pts[1][2]+=100
  const model=consensus(pts).model
  assert.ok(Math.max(...model.map((n,j)=>Math.abs(n-m[j])))<1e-6)
  const p=[34,211]
  assert.deepEqual(applyFit(compose(m,m),p).map(Math.round),applyFit(m,applyFit(m,p)).map(Math.round))
  for(let i=0;i<50;i+=5)pts[i][3]+=8
  assert.equal(consensus(pts),null)
  const a=new Uint8Array(160*120),b=a.slice()
  let seed=1
  for(let i=0;i<a.length;i++){seed=seed*16807%2147483647;a[i]=seed%256;b[i+3]=a[i]}
  assert.equal(Math.round(register(a,b,160,120,null).model[2]),-3)
  assert.equal(register(b.fill(0),b,160,120,null),null)
})
