<style>
#levelCheck{border:0;color:var(--ink);background:white;border-radius:16px;width:min(980px,95vw);max-width:100%;max-height:95dvh;padding:0;overscroll-behavior:contain}
#levelCheck::backdrop{background:rgba(5,28,32,.68)}
#levelCheck .level-top{padding:12px 20px;border-bottom:1px solid var(--line)}
#levelCheck .level-top h2{font-size:21px}
#levelCheck .level-body{display:grid;grid-template-columns:minmax(0,1.34fr) minmax(0,1fr)}
#levelPhoto{background:var(--deep);padding:0 12px 8px;min-width:0}
#levelPhoto>div:first-child{height:clamp(240px,61dvh,580px);display:grid;place-items:center;min-width:0}
#levelSurface{cursor:crosshair;max-height:100%;max-width:100%;display:block;touch-action:manipulation;outline-offset:2px}
#levelPhoto .row{color:white;gap:12px;padding-top:6px}
#levelSeek{width:100%;min-width:0;flex:1;accent-color:#9ee4d3;min-height:40px}
#levelStamp{color:white;white-space:nowrap;font-size:14px;font-family:var(--digits)}
#levelSteps{padding:22px}
#levelSteps h3{font-size:20px;line-height:1.45;margin:0 0 12px}
#levelSteps p{font-size:15px;line-height:1.65;margin:12px 0}
#levelResult{margin-top:10px;padding:14px;background:#ecf5f2;border-radius:9px}
#tiltWarning{margin:14px 0 5px;padding:12px 16px 6px;border-radius:7px}
#tiltWarning,#levelResult[data-warn=true]{background:#fff0df;color:#863915}
#levelSteps .action{margin-top:6px}
#levelSteps .link,#levelCheck #levelBack{font-size:15px;padding:9px 0;min-height:42px}
#levelNote{line-height:1.65}
#levelSteps .level-shortcuts{display:none}
#levelCheck:has(#levelSurface:focus-visible) .level-shortcuts{display:block}
#levelBack{flex-shrink:0}
#nextRun [data-level],#runForm [data-level],button[data-level]{font-size:14px;font-weight:600;padding:3px 0;min-height:35px}
@media(max-width:720px){
 #levelCheck{width:96vw;max-height:96dvh}
 #levelCheck .level-body{display:block}
 #levelCheck .level-top{padding:6px 14px}
 #levelCheck .level-top h2{font-size:18px}
 #levelSteps{padding:14px}
 #levelSteps h3{font-size:18px}
 #levelSteps p{margin:7px 0;font-size:14px}
 #levelPhoto>div:first-child{height:clamp(190px,40dvh,390px)}
}
</style>
<dialog id="levelCheck" aria-labelledby="levelTitle" aria-describedby="levelHow">
 <div class="row level-top"><h2 id="levelTitle"></h2><button type="button" class="link" id="levelBack" autofocus></button></div>
 <div class="level-body">
  <div id="levelPhoto">
   <div><canvas tabindex="0" id="levelSurface" aria-describedby="levelHow levelKeys"></canvas></div>
   <div class="row"><input id="levelSeek" min="0" step="1" type="range"><output id="levelStamp" for="levelSeek"></output></div>
  </div>
  <div id="levelSteps">
   <h3 id="levelTask"></h3>
   <p id="levelHow"></p>
   <div id="levelResult" role="status"></div>
   <button id="levelReset" type="button" class="link"></button>
   <small class="level-shortcuts" id="levelKeys"></small>
   <p id="levelNote"></p>
   <div class="controls">
    <button id="levelDone" class="action" type="button"></button>
    <button id="levelArchive" class="link" type="button"></button>
   </div>
  </div>
 </div>
</dialog>
<script>
;(function cameraCheck(){
 const sheet=$('levelCheck'),canvas=$('levelSurface'),slider=$('levelSeek')
 const ctx=canvas.getContext('2d'),photo=document.createElement('canvas'),brush=photo.getContext('2d')
 let initial=0,oldLock=null,late=0,marks=[],pointer=null,ready=false,archive=false,warning=null
 const message=(key,zh,english)=>txt(key,L(zh,english))
 const labels=()=>{
  message('levelTitle','检查镜头是否歪斜','Check the camera tilt')
  message('levelBack','返回','Back')
  message('levelHow','找画面中部一根确定竖直的直杆，依次点它的底端和顶端。用进度条换画面。','Choose a known upright pole near the middle of the picture. Mark its bottom and top. Use the slider to change frames.')
  message('levelKeys','方向键移动，按 Shift 加快，回车标点。','Use arrow keys to move, Shift for larger steps, Enter to mark.')
  message('levelNote','坡面和树干不能当作竖直参照。找不到参照或镜头晃动时，可以只保留回放。','Slopes and trees are unreliable guides. If there is no clear reference or the camera rolls, keep a replay only.')
  message('levelDone',page==='review'?'回到回放':'回到记录',page==='review'?'Back to replay':'Back to log')
  message('levelArchive','改为只存回放','Use replay only')
  message('levelReset','重新标记','Start over')
  $('levelArchive').hidden=!seasonUI.canArchive()
  canvas.setAttribute('aria-label',L('标出竖直参照物两端','Mark both ends of an upright object'))
  slider.setAttribute('aria-label',L('选择检查镜头的画面','Choose a frame for the tilt check'))
 }
 function verdict(){
  let note,warn=false
  warning=null
  if(!ready)note=L('正在取画面…','Loading the frame…')
  else if(!marks.length)note=L('先点直杆的底端。','Select the bottom of the pole.')
  else if(marks.length===1)note=L('再点同一根杆的顶端。','Now select the top of the same pole.')
  else{
   const [a,b]=marks,dy=a.y-b.y,dx=Math.abs(a.x-b.x)
   if(dy<Math.max(.1*canvas.height,45*canvas.height/canvas.clientHeight)){
    note=L('两点太近或顺序反了。请从下往上，尽量选相距较远的两点。','Too close or reversed. Start at the bottom and choose two points farther apart.')
   }else{
    const angle=Math.atan2(dx,dy)*180/Math.PI
    // Allow two screen pixels of pointing uncertainty at each endpoint.
    const spread=Math.atan2(4*canvas.width/canvas.clientWidth,dy)*180/Math.PI
    warn=angle+spread>3
    if(angle-spread>3)warning={frame:Number(slider.value),angle:angle.toFixed(1)}
    const what=angle-spread>3?L('超过 3° 检查范围。建议只存回放。','Outside the 3° check. Keep this as a replay.'):
      warn?L('点选误差可能改变判断。换更长的参照或只存回放。','Pointing error may change the result. Use a longer pole or keep a replay.'):
      L('这根杆接近画面竖线。请再看其他时刻。','This pole is close to vertical on screen. Check other frames too.')
    note=L('这两点偏离竖线约 ','Line tilt about ')+angle.toFixed(1)+L('°。 ','°. ')+what
   }
  }
  $('levelHow').hidden=marks.length===2
  $('levelDone').hidden=marks.length!==2
  const preferArchive=warn&&!$('levelArchive').hidden
  $('levelArchive').className=preferArchive?'action':'link'
  $('levelDone').className=preferArchive?'link':'action'
  $('levelDone').style.order=preferArchive?'1':''
  $('levelResult').dataset.warn=String(warn)
  txt('levelResult',note)
  $('levelReset').hidden=!marks.length
  message('levelTask',marks.length===2?'只检查这一帧，不会修正视频':'看看画面里有没有直杆',
          marks.length===2?'One frame only. Video unchanged.':'Look for an upright pole')
 }
 function draw(){
  if(!sheet.open||!ready)return
  const w=canvas.width,h=canvas.height,r=w/Math.max(1,canvas.clientWidth)
  ctx.drawImage(photo,0,0)
  const line=(a,b,color,size,dash=[])=>{
   ctx.beginPath();ctx.setLineDash(dash)
   ctx.strokeStyle=color;ctx.lineWidth=size*r;ctx.moveTo(a.x,a.y);ctx.lineTo(b.x,b.y);ctx.stroke()
  }
  if(marks.length){
   const start=marks[0],end={x:start.x,y:0}
   line(start,end,'#0a3035',3.5)
   line(start,end,'#fff',1.5)
   for(const side of [-1,1]){
    const edge={x:start.x+side*start.y*Math.tan(3*Math.PI/180),y:0}
    line(start,edge,'#11333b',2,[4*r,4*r])
   }
   if(marks.length===2)line(start,marks[1],'#ef4c16',2.5)
  }
  for(const p of marks){
   ctx.setLineDash([]);ctx.beginPath();ctx.arc(p.x,p.y,5*r,0,Math.PI*2)
   ctx.fillStyle='#b6350a';ctx.fill();ctx.lineWidth=2*r;ctx.strokeStyle='white';ctx.stroke()
  }
  if(pointer){
   for(const color of ['#142936','white']){
    const size=color==='white'?1.5:3.5
    line({x:pointer.x-10*r,y:pointer.y},{x:pointer.x+10*r,y:pointer.y},color,size)
    line({x:pointer.x,y:pointer.y-10*r},{x:pointer.x,y:pointer.y+10*r},color,size)
   }
  }
 }
 function paint(){
  if(!sheet.open||v.seeking||v.readyState<2)return
  brush.drawImage(v,0,0,photo.width,photo.height)
  ready=true
  txt('levelStamp',sec(frame()/30))
  verdict();draw()
 }
 function decoded(){
  if(!sheet.open)return
  clearTimeout(late)
  paint();late=setTimeout(paint,220)
 }
 function fit(){
  if(!sheet.open)return
  const box=canvas.parentElement
  const scale=Math.min(box.clientWidth/canvas.width,box.clientHeight/canvas.height)
  canvas.style.width=canvas.width*scale+'px';canvas.style.height=canvas.height*scale+'px'
  verdict();draw()
 }
 function clear(){
  pointer=null;marks=[];verdict();draw()
 }
 function place(p){
  if(!ready)return
  if(marks.length===2)marks=[]
  marks.push(p)
  pointer=null;verdict();draw()
 }
 function open(){
  initial=frame();oldLock=lock;v.pause();archive=false;ready=false
  canvas.width=photo.width=d.width;canvas.height=photo.height=d.height
  marks=[];pointer=null
  slider.max=n-1;slider.value=initial
  labels();sheet.showModal();fit();decoded()
 }
 for(const button of document.querySelectorAll('[data-level]'))button.onclick=open
 new ResizeObserver(fit).observe(canvas.parentElement)
 for(const event of ['seeked','loadeddata','canplay'])v.addEventListener(event,decoded)
 canvas.onclick=e=>{
  const box=canvas.getBoundingClientRect()
  place({x:(e.clientX-box.left)*canvas.width/box.width,y:(e.clientY-box.top)*canvas.height/box.height})
 }
 canvas.onkeydown=e=>{
  if(!ready||!['Enter',' ','ArrowLeft','ArrowRight','ArrowUp','ArrowDown'].includes(e.key))return
  e.preventDefault()
  pointer??={x:marks[0]?.x??canvas.width/2,y:canvas.height*(marks.length===1 ? .23 : .77)}
  if(e.key==='Enter'||e.key===' ')return place(pointer)
  const step=(e.shiftKey?10:1)*canvas.width/canvas.clientWidth
  pointer.x=Math.max(0,Math.min(canvas.width,pointer.x+step*((e.key==='ArrowRight')-(e.key==='ArrowLeft'))))
  pointer.y=Math.max(0,Math.min(canvas.height,pointer.y+step*((e.key==='ArrowDown')-(e.key==='ArrowUp'))))
  draw()
 }
 slider.oninput=()=>{
  ready=false;clear();ctx.clearRect(0,0,canvas.width,canvas.height)
  v.currentTime=(Number(slider.value)+.05)/30
  if(!v.seeking)decoded()
 }
 $('levelReset').onclick=clear
 $('levelBack').onclick=$('levelDone').onclick=()=>sheet.close()
 $('levelArchive').onclick=()=>{archive=true;sheet.close()}
 sheet.onclose=()=>{
  clearTimeout(late)
  if(warning)seasonUI.warnTilt(warning)
  lock=oldLock
  if(frame()!==initial||v.seeking)jump(initial)
  canvas.width=photo.width=1;canvas.height=photo.height=1
  if(archive&&!$('justReplay').disabled&&!$('justReplay').checked){
   $('justReplay').click()
   switchTab('season')
   $('runDate').focus()
  }
 }
})()
</script>
