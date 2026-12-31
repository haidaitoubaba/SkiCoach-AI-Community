import test from 'node:test'
import assert from 'node:assert/strict'
import {attachClip} from '../src/clip-loop.js'

function fixture(t,id='g72aUOzbwo8',userAgent='',initial=true){
 t.mock.timers.enable({apis:['setTimeout','setInterval']})
 const commands=[],button={},status={},loop={getAttribute:()=> 'true'}
 const origin='https://www.youtube-nocookie.com'
 const frame={src:origin+'/embed/g72aUOzbwo8',contentWindow:{postMessage:msg=>commands.push(JSON.parse(msg))}}
 let listener
 globalThis.window={navigator:{userAgent},addEventListener:(_,f)=>listener=f,removeEventListener:()=>listener=null}
 const stop=attachClip(frame,{id,start:52,end:59},{querySelector:k=>({'[data-toggle]':button,'[data-loop]':loop,small:status})[k]},x=>x)
 t.after(()=>{stop();delete globalThis.window})
 function tick(playerState,currentTime){
  listener({source:frame.contentWindow,origin,data:{event:'infoDelivery',info:{playerState,currentTime}}})
 }
 if(initial)tick(1,58.91)
 if(id==='g72aUOzbwo8')assert.deepEqual(commands.at(-1),{event:'command',func:'seekTo',args:[52,true]})
 return {tick,button,commands,stop,deny:()=>listener({source:frame.contentWindow,origin,data:{event:'onAutoplayBlocked'}})}
}
test('loop reuses media and accepts a real return to the selected range',t=>{
 const {tick,commands}=fixture(t)
 tick(3,52)
 tick(1,52.1)
 t.mock.timers.tick(4000)
 assert.equal(commands.some(c=>c.func==='loadVideoById'),false)
 tick(1,58.95)
 assert.equal(commands.filter(c=>c.func==='seekTo').length,2)
})
test('stalled seek gets a bounded retry and user pause cancels recovery',t=>{
 const {button,commands}=fixture(t)
 t.mock.timers.tick(3501)
 assert.deepEqual(commands.at(-1).args,[{videoId:'g72aUOzbwo8',startSeconds:52,endSeconds:59}])
 button.onclick()
 const n=commands.length
 t.mock.timers.tick(16000)
 assert.equal(commands.length,n)
 assert.equal(commands.at(-1).func,'pauseVideo')
})
test('closing a clip during rewind cannot restart playback',t=>{
 const {commands,stop}=fixture(t)
 const n=commands.length
 stop()
 t.mock.timers.tick(20000)
 assert.equal(commands.length,n)
})
test('short turn keeps both boundaries on repeated YouTube loops',t=>{
 const {commands,tick}=fixture(t,'NWMVF0KQz2k')
 tick(1,52.15)
 tick(1,58.95)
 assert.deepEqual(commands.filter(c=>c.func==='loadVideoById').map(c=>c.args[0]),
   Array(2).fill({videoId:'NWMVF0KQz2k',startSeconds:52,endSeconds:59}))
})
test('iPhone reuses buffered short turns, without the ordinary stall timeout interrupting recovery',t=>{
 const {commands,tick}=fixture(t,'NWMVF0KQz2k','iPhone AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1')
 assert.equal(commands.at(-1).func,'seekTo')
 tick(3,52)
 t.mock.method(performance,'now',()=>100000000)
 t.mock.timers.tick(7000)
 assert.equal(commands.at(-1).func,'loadVideoById')
 tick(1,52.1)
 t.mock.timers.tick(11000)
 assert.ok(!commands.some(c=>c.func==='pauseVideo'))
})
test('Braquage on desktop reloads both limits and pause stays paused',t=>{
 const {commands,tick,button}=fixture(t,'ylu4kEyr60k','Chrome/142')
 tick(1,52.1)
 tick(1,58.93)
 assert.deepEqual(commands.filter(c=>c.func==='loadVideoById').map(c=>c.args[0]),
  Array(2).fill({videoId:'ylu4kEyr60k',startSeconds:52,endSeconds:59}))
 button.onclick()
 t.mock.timers.tick(20000)
 assert.equal(commands.at(-1).func,'pauseVideo')
})
for(const action of ['buffer','pause','deny','stop','play'])test('initial buffer retry respects '+action,t=>{
 const {tick,commands,stop,deny}=fixture(t,'ylu4kEyr60k','',false)
 tick(3,52)
 if(action==='pause')tick(2,52)
 if(action==='deny')deny()
 if(action==='stop')stop()
 if(action==='play')tick(1,52.1)
 t.mock.timers.tick(7100)
 if(action==='buffer')tick(3,52)
 t.mock.timers.tick(7200)
 assert.equal(commands.filter(c=>c.func==='loadVideoById').length,action==='buffer'?1:0)
})

test('WebKit Braquage uses a buffered seek ahead of the native end, with bounded recovery',t=>{
 const {commands,tick}=fixture(t,'ylu4kEyr60k','iPhone AppleWebKit/605.1.15')
 tick(1,52.2)
 tick(1,58.7)
 assert.equal(commands.filter(c=>c.func==='seekTo').length,2)
 t.mock.timers.tick(3600)
 assert.deepEqual(commands.at(-1).args,[{videoId:'ylu4kEyr60k',startSeconds:52,endSeconds:59}])
})
