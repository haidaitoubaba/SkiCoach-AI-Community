import test from 'node:test'
import assert from 'node:assert/strict'
import {batchZip} from '../src/batch-zip.js'
const frame=()=>({t:0,pts:0,lean:0,p:Array.from({length:13},(_,i)=>[
 i===0?.5:i%2?.44:.56,.08+Math.ceil(i/2)*.13,1])})
test('ZIP uses generated relative paths and stored members',async()=>{
 const archive=batchZip()
 assert.throws(()=>archive.add('../bad',''))
 archive.add('0001/angles.csv','a,b')
 const view=new DataView(await archive.file().arrayBuffer())
 assert.equal(view.getUint32(0,true),0x04034b50)
 assert.equal(view.getUint16(view.byteLength-12,true),1)
})
