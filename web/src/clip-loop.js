// Keep third-party players isolated from the app. Only exchange transport
// commands with the selected frame, never the local file, profile or results.
export function attachClip(frame,clip,controls,T,follower){
 const vimeo=clip.platform==='Vimeo',origin=new URL(frame.src).origin
 let start=Math.ceil(clip.start),end=Math.floor(clip.end)
 const button=controls.querySelector('[data-toggle]'),loop=controls.querySelector('[data-loop]'),status=controls.querySelector('small')
 let active=true,ready=false,running=false,finished=false,blocked=false,rewinding=false,initialized=false
 let initialWait,firstPlay=true,initialRetried=false
 let retryAt=null,buffering=false,subscribed=false
 let lastMove=performance.now(),observed=false,seconds=start,rate=1,alarm,guard
 const send=(method,...args)=>{
  if(!active)return
  const message=vimeo?{method,value:args[0]}:JSON.stringify({event:'command',func:method,args})
  frame.contentWindow?.postMessage(message,origin)
 }
 const toggle=play=>send(vimeo?(play?'play':'pause'):(play?'playVideo':'pauseVideo'))
 const seek=()=>send(vimeo?'setCurrentTime':'seekTo',start,true)
 const reuseBraquage=clip.id==='ylu4kEyr60k'&&/AppleWebKit/.test(window.navigator?.userAgent||'')&&!/(?:Chrome|Chromium)\//.test(window.navigator.userAgent)
 const render=()=>{
  button.textContent=running?T('暂停','Pause'):finished?T('重新播放','Replay'):T('播放','Play')
  loop.textContent=loop.getAttribute('aria-pressed')==='true'?T('退出循环','Stop looping'):T('循环本段','Loop clip')
 }
 function playing(on){
  buffering=false
  if(on&&!running)lastMove=performance.now()
  running=on
  if(!on){clearTimeout(alarm);follower?.sync(seconds,false,rate)}
  if(on){
   firstPlay=false;clearTimeout(initialWait)
   blocked=false;finished=false
   clearTimeout(warning)
   status.textContent=''
  }
  render()
 }
 function unavailable(){
  status.textContent=T('播放未开始或已中断。请点播放器内的播放键，或点「原片」链接。外部播放需手动暂停。','Tap play in the player or use the original video link. External links require manual pausing.')
 }
 function boundary(){
  if(!running||rewinding||!active||blocked)return
  if(loop.getAttribute('aria-pressed')==='false'){
   finished=true;playing(false);toggle(false);return
  }
  rewinding=true
  // The short-turn stream can fail on a second seek without endSeconds.
  // For the short BASI clip, keep the buffered media to avoid WebKit stalls.
  const reload=()=>send('loadVideoById',{videoId:clip.id,startSeconds:start,endSeconds:end})
  const applePlayer=/AppleWebKit/.test(window.navigator?.userAgent||'')&&
    !/(?:Chrome|Chromium)\//.test(window.navigator.userAgent)
  const bounded=!vimeo&&!applePlayer&&['ylu4kEyr60k','NWMVF0KQz2k'].includes(clip.id)
  if(bounded)reload()
  else seek()
  clearTimeout(guard)
  const failed=()=>{
   if(!active||blocked||!rewinding)return
   rewinding=false;playing(false);toggle(false);unavailable()
  }
  guard=setTimeout(()=>{
   if(!active||blocked||!rewinding)return
   if(vimeo||bounded)return failed()
   reload()
   guard=setTimeout(failed,12000)
  },vimeo?6500:bounded?15000:3500)
 }
 function progress(t){
  if(!Number.isFinite(t))return
  if(Math.abs(t-seconds)>.003)lastMove=performance.now()
  if(retryAt!==null&&t>retryAt+.35)retryAt=null
  seconds=t;observed=true
  if(rewinding){
   if(buffering||t>start+Math.min(1.5,(end-start)/2)||t<start-.6)return
   rewinding=false;clearTimeout(guard)
  }
  clearTimeout(alarm)
  follower?.sync(t,running&&!blocked&&!buffering,rate)
  if(!running||blocked||buffering)return
  if(t<start-.6){if(!vimeo&&t<.01)return;seek();return}
  const left=(end-t)/rate
  const margin=Math.min(vimeo||reuseBraquage ? .35 : .15,(end-start)*.14)
  if(left<=margin)boundary()
  else if(left<2)alarm=setTimeout(boundary,(left-margin)*1000)
 }
 function listen(){
  if(vimeo)send('ping')
  else frame.contentWindow?.postMessage(JSON.stringify({event:'listening',id:'official'}),origin)
 }
 function message(e){
  if(!active||e.source!==frame.contentWindow||e.origin!==origin)return
  let d=e.data
  if(typeof d==='string'){try{d=JSON.parse(d)}catch{return}}
  if(!d)return
  if(d.event==='error'||d.event==='onError'||d.event==='onAutoplayBlocked'){firstPlay=false;clearTimeout(initialWait);unavailable();return}
  if(vimeo){
   if(!ready&&(d.event==='ready'||d.method==='ping')){
    ready=true
    for(const name of ['play','pause','timeupdate','seeked','playbackratechange','error'])send('addEventListener',name)
    seek()
   }
   if(!initialized&&d.method==='setCurrentTime'&&Math.abs(d.value-start)<1){
    initialized=true;if(!blocked)toggle(true)
   }
   if(d.event==='play')playing(true)
   if(d.event==='pause')playing(false)
   if(d.event==='playbackratechange')rate=d.data.playbackRate||1
   if(['seeked','timeupdate'].includes(d.event))progress(d.data?.seconds)
  }else{
   if(d.event==='onReady'||d.event==='initialDelivery'||d.event==='infoDelivery')ready=true
   if(ready&&!subscribed){
    subscribed=true
    for(const name of ['onError','onAutoplayBlocked','onStateChange'])send('addEventListener',name)
   }
   const state=d.event==='onStateChange'?d.info:d.info?.playerState
   // A player can acknowledge the start position but never leave buffering.
   // Only retry that initial load once. Never override a pause or autoplay denial.
   if(state===2){firstPlay=false;clearTimeout(initialWait)}
   if(state===3&&firstPlay&&!initialRetried&&clip.id==='ylu4kEyr60k'){
    initialRetried=true
    initialWait=setTimeout(()=>{
     if(!active||!firstPlay||running||blocked)return
     status.textContent=T('正在重新加载这一段…','Reloading this clip…')
     send('loadVideoById',{videoId:clip.id,startSeconds:start,endSeconds:end})
    },6500)
   }
   if(state===3&&running){
    buffering=true;clearTimeout(alarm);follower?.sync(seconds,false,rate)
   }
   if(state===1)playing(true)
   if(state===2&&!rewinding){clearTimeout(warning);playing(false)}
   if(state===0&&running&&!blocked&&!rewinding)boundary()
   if(d.info?.playbackRate)rate=d.info.playbackRate
   if(d.event==='infoDelivery')progress(d.info?.currentTime)
  }
 }
 button.onclick=()=>{
  blocked=running
  if(running){rewinding=false;clearTimeout(guard);playing(false);toggle(false)}
  else {if(finished||seconds>=end-.2||seconds<start-.4)seek();toggle(true)}
 }
 loop.onclick=()=>{loop.setAttribute('aria-pressed',String(loop.getAttribute('aria-pressed')!=='true'));render()}
 const watchdog=setInterval(()=>{
  if(!vimeo&&running&&!blocked&&!rewinding&&observed&&retryAt===null&&performance.now()-lastMove>3000){
   retryAt=Math.max(start,Math.min(seconds,end-.1));lastMove=performance.now()
   send('seekTo',retryAt,true)
   status.textContent=T('缓冲中，正在重试原位置…','Buffering. Retrying at the same position…')
  }else if(running&&!rewinding&&performance.now()-lastMove>5500){
   playing(false);toggle(false);unavailable()
  }
 },1000)
 const warning=setTimeout(()=>{clearInterval(probe);unavailable()},15000)
 const probe=setInterval(()=>{if(!ready)listen();else clearInterval(probe)},400)
 follower?.bind({
  time:()=>observed&&seconds>=clip.start&&seconds<=clip.end?seconds:null,
  range(marks){
   clearTimeout(alarm);clearTimeout(guard);rewinding=false
   start=marks?.[0]??clip.start;end=marks?.[2]??clip.end
   if(marks){
    blocked=false;finished=false;loop.setAttribute('aria-pressed','true')
    seek();toggle(true);render()
   }
  }
 })
 frame.onload=listen
 window.addEventListener('message',message)
 render()
 return ()=>{
  follower?.unlink();active=false;frame.onload=null
  for(const timer of [alarm,guard,warning,probe,watchdog,initialWait])clearTimeout(timer)
  window.removeEventListener('message',message)
 }
}
