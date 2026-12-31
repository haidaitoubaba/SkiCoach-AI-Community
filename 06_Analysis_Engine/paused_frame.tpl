// Some WebKit surfaces omit a hardware video layer while it is paused.
// Present the same decoded frame in the plane used for selection and zoom.
function pausedFrame(video,requestStill){
 const canvas=document.createElement('canvas')
 const brush=canvas.getContext('2d')
 if(!brush)return
 canvas.className='pause-frame'
 canvas.setAttribute('aria-hidden','true')
 let pending=0,late=0,still=null
 const hide=()=>{
  clearTimeout(late)
  if(pending)video.cancelVideoFrameCallback?.(pending)
  pending=0
  still=null
  canvas.hidden=true
 }
 hide()
 video.after(canvas)
 const paint=source=>{
  const scale=Math.min(1,1440/Math.max(video.videoWidth,video.videoHeight))
  const w=Math.max(1,Math.round(video.videoWidth*scale)), h=Math.max(1,Math.round(video.videoHeight*scale))
  if(w!==canvas.width||h!==canvas.height){canvas.width=w;canvas.height=h}
  try{
   // A seek can report readyState 4 while drawImage still writes no
   // pixels. Never leave the previous time (or previous skier) on top.
   brush.clearRect(0,0,w,h)
   brush.drawImage(source,0,0,w,h)
   canvas.hidden=false
  }catch{hide()}
 }
 const show=()=>{
  if(!video.paused||video.seeking||video.readyState<2||!video.videoWidth||!video.videoHeight)return hide()
  // A host can decode a selected camera file even when the web view
  // suspends video presentation. Ignore a reply after switching sources,
  // starting playback, or making a newer seek (including back to this time).
  if(requestStill){
   const at=video.currentTime,src=video.src
   if(still&&still.at===at&&still.src===src)return
   let image
   try{image=requestStill(at)}catch{}
   if(image){
    const ticket=still={at,src}
    canvas.hidden=true
    Promise.resolve(image).catch(()=>null).then(frame=>{
     if(ticket!==still||!video.paused||video.seeking||video.src!==src||video.currentTime!==at)return
     if(!frame)still=null
     paint(frame||video)
    })
    return
   }
  }
  still=null
  paint(video)
 }
 const refresh=(defer=false)=>{
  if(!video.paused)return hide()
  // A seek can complete before WebKit has presented the decoded frame.
  // Use the compositor callback and one bounded fallback for background tabs.
  if(pending)video.cancelVideoFrameCallback?.(pending)
  pending=video.requestVideoFrameCallback?.(()=>{pending=0;show()})||0
  clearTimeout(late)
  late=setTimeout(show,220)
  if(!defer)show()
 }
 for(const event of ['loadeddata','seeked','pause','canplay','canplaythrough'])video.addEventListener(event,()=>refresh())
 for(const event of ['play','seeking','emptied','error'])video.addEventListener(event,hide)
 // WebKit may suspend presentation while a window is covered. Wait
 // for the compositor after it returns before showing a paused image.
 document.addEventListener('visibilitychange',()=>{
  hide()
  if(!document.hidden&&video.readyState>=2)refresh(true)
 })
 return canvas
}
