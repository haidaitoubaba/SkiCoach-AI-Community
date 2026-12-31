<style>
#videoEditor{position:fixed;border:0;padding:0;border-radius:14px;color:var(--ink);background:white;width:min(970px,96vw);max-width:100%;max-height:min(95dvh,950px);overscroll-behavior:contain}
#videoEditor::backdrop{background:rgb(4 27 32/.68)}
body:has(#videoEditor[open]){overflow:hidden}
#videoEditor header,#videoEditor footer{padding:16px 24px;display:flex;align-items:center;justify-content:space-between;gap:12px}
#videoEditor header{border-bottom:1px solid var(--rule)}
#videoEditor footer{border-top:1px solid var(--rule)}
#videoEditor h2{font-size:21px}
#videoEditor button{font-weight:610;min-height:42px}
#videoEditor button:disabled{cursor:default}
#videoEditor .plain{font-size:14px;white-space:normal;min-width:44px;justify-content:center}
#videoEditor .action{font-size:16px;min-height:48px;padding:9px 17px}
#editorGrid{display:grid;grid-template-columns:minmax(0,1.1fr) minmax(0,1fr);min-height:0}
#editorPlayer{background:var(--deep);padding:0 16px 12px;color:white;min-width:0}
#editorPicture{height:clamp(220px,51vh,565px);position:relative}
#editorVideo{display:block;object-fit:contain;width:100%;height:100%}
#videoEditor.selecting #editorVideo{cursor:crosshair}
#editorTime{font-size:14px;display:block;text-align:center;font-variant-numeric:tabular-nums}
#editorSeek{width:100%;accent-color:var(--marker);height:34px;cursor:pointer;margin:0;display:block}
#editorTransport{display:grid;gap:8px;grid-template-columns:1fr 1.18fr 1fr}
#editorTransport button{font-size:14px;background:#224349;border:1px solid #426368;border-radius:6px}
#editorTransport button:enabled:hover{background:#386067}
#editorTools{min-width:0;padding:18px 24px;display:flex;flex-direction:column;justify-content:center;gap:12px}
#editorHint{font-size:16px}
#editorTips,#editorChanges{font-size:14px;color:var(--muted)}
#editorMessage{font-size:15px;color:var(--hot-hover)}
#editorChanges{display:flex;align-items:center;gap:3px 17px;flex-wrap:wrap}
#editorList{max-height:clamp(140px,30vh,366px);overflow:auto;scrollbar-gutter:stable}
#editorList>div{display:grid;grid-template-columns:1fr 1.4fr 1.4fr 1fr;align-items:center;gap:6px;padding:4px 0;border-top:1px solid var(--rule);font-size:14px;text-align:center;line-height:1.25}
#editorList>div:first-child{font-size:13px;color:var(--muted);padding:6px 0;position:sticky;top:0;background:white}
#editorList button[data-pin]{border-radius:4px;background:var(--light);color:var(--pine);font-variant-numeric:tabular-nums}
#editorList button[data-pin]:hover{background:var(--ice)}
#editorList button[data-pin][aria-pressed="true"]{background:var(--pine);color:white}
#editorList button[data-remove]{color:var(--muted);font-size:14px;text-decoration:underline}
#videoEditor #applyMarks{padding:9px 20px;min-height:46px;border-radius:6px;background:var(--pine);color:white}
#videoEditor #applyMarks:not(:disabled):hover{background:var(--deep)}
#videoEditor #editHelp{max-width:52%;text-align:left}
#videoEditor .sc-context{padding:5px 0}
#cutPane{display:grid;gap:10px}
#cutPane>div{display:flex;align-items:center;gap:8px;justify-content:space-between}
#cutPane button{font-size:14px;line-height:1.3}
#cutPane button[data-assign]{flex:1;background:var(--light);color:var(--pine);padding:10px 12px;border:1px solid #c8dcdb;border-radius:6px}
#cutPane button[data-assign]:hover{background:#d1ebe6}
#cutPane button[data-clock]{font-variant-numeric:tabular-nums;min-width:100px;text-decoration:underline;text-underline-offset:4px}
#cutConflict{font-size:14px;display:flex;align-items:center;gap:8px}
#cutConflict input{accent-color:var(--pine);width:18px;height:18px;flex-shrink:0}
#cutTrack{position:relative;height:5px;margin:0 7px 10px;background:#4b6267;border-radius:4px;overflow:hidden}
#cutBand{position:absolute;inset:0 auto 0 0;background:#8de3ca}
#editorTime{padding-top:4px}
#videoEditor.cutting #editorTools{justify-content:flex-start;gap:10px}
#videoEditor.cutting #editorMessage{margin:0}
#videoEditor.cutting footer{flex-wrap:wrap}
#videoEditor.cutting #cutConflict{width:100%;line-height:1.45}
#videoEditor.cutting #cutConflict input{margin:0}
#videoEditor.cutting #cutConflict:not([hidden]) ~ #editHelp{max-width:42%}
#videoEditor.cutting #applyMarks{margin-left:auto}
#videoEditor.cutting footer{gap:8px}
@media(min-width:741px) and (max-height:680px){
 #videoEditor header,#videoEditor footer{padding:6px 24px}
 #editorPicture{height:46vh}
 #editorTools{gap:6px;padding:10px 20px}
 #editorList{max-height:26vh}
}
@media(max-width:740px){
 #videoEditor{width:100%;max-height:100dvh;border-radius:0;margin:auto}
 #editorGrid{display:block}
 #editorPicture{height:clamp(145px,32dvh,360px)}
 #editorTools{gap:9px;padding:14px 16px}
 #videoEditor header,#videoEditor footer{padding:8px 16px}
 #videoEditor header{position:sticky;top:0;background:white;z-index:2}
 #videoEditor footer{z-index:2}
 #videoEditor{scroll-padding-block:64px 70px}
 #videoEditor h2{font-size:18px}
 #videoEditor footer{position:sticky;bottom:0;background:white;padding-bottom:max(8px,env(safe-area-inset-bottom))}
 #editorList{max-height:160px;scroll-padding-top:32px}
 #editorTools p,#videoEditor #applyMarks{font-size:15px}
 #editorTransport button{font-size:13px}
 #videoEditor #applyMarks{padding:8px 11px}
 #editorList>div{gap:4px}
 #editorChanges{gap:5px 13px}
}
@media(max-width:740px){
 #videoEditor.cutting{max-height:100dvh}
 #videoEditor.cutting[open]{display:grid;grid-template-rows:auto minmax(0,1fr) auto;overflow:hidden}
 #videoEditor.cutting #editorGrid{overflow-y:auto}
 #videoEditor.cutting footer{position:static;gap:6px}
 #videoEditor.cutting header,#videoEditor.cutting footer{padding-block:6px}
 #videoEditor.cutting #editorTools{padding:10px 16px;gap:6px}
 #videoEditor.cutting #editorHint{font-size:15px}
 #videoEditor.cutting #editorPicture{height:clamp(135px,calc(100dvh - 470px),38dvh)}
 #videoEditor.cutting #cutPane{gap:5px}
 #videoEditor.cutting #editorTips{font-size:13px}
 #videoEditor.cutting #editorTransport button{min-height:38px}
 #videoEditor.cutting #editorPlayer{padding-bottom:8px}
 #videoEditor.cutting #cutTrack{margin-bottom:7px}
 #videoEditor.cutting #editorTime{padding:0}
}
@media(max-width:740px) and (max-height:720px){
 #videoEditor.cutting #editorTips{display:none}
 #videoEditor.cutting #editorTools{gap:4px;padding-block:7px}
 #videoEditor.cutting #editorHint{font-size:14px}
}
</style>
<dialog id="videoEditor" aria-labelledby="editorTitle" aria-describedby="editorHint">
 <header><h2 id="editorTitle"></h2><button class="plain" id="cancelMarks" data-en="Cancel">取消</button></header>
 <div id="editorGrid">
  <div id="editorPlayer">
   <div id="editorPicture">
    <video id="editorVideo" playsinline muted preload="auto"></video>
    <span id="editorDot" hidden></span>
   </div>
   <output id="editorTime"></output>
   <input id="editorSeek" type="range" min="0" value="0" step="1" disabled>
   <div id="cutTrack" hidden aria-hidden="true"><div id="cutBand"></div></div>
   <div id="editorTransport">
    <button id="editorBack" data-en="−0.03 s">退 0.03 秒</button>
    <button id="editorPlay"></button>
    <button id="editorForward" data-en="+0.03 s">进 0.03 秒</button>
   </div>
  </div>
  <div id="editorTools">
   <p id="editorHint"></p>
   <p id="editorTips"></p>
   <div id="editorMessage" role="status"></div>
   <div id="cutPane" hidden>
    <div><button data-assign id="setFrom" data-en="Start here">从这里开始</button>
     <button data-clock class="plain" id="jumpFrom"></button></div>
    <div><button data-assign id="setUntil" data-en="End here">到这里结束</button>
     <button data-clock class="plain" id="jumpUntil"></button></div>
    <div><button class="plain" id="testExcerpt" data-en="Preview selection">播放选中片段</button>
     <button class="plain" id="useFull" data-en="Reset to full video">恢复完整视频</button></div>
   </div>
   <button class="action" id="markTurn"></button>
   <div id="editorList" hidden></div>
   <div id="editorChanges">
    <button class="plain" id="undoMark" data-en="Undo">撤销</button>
    <button class="plain" id="resetMarks" data-en="Clear marks">清除标记</button>
    <button class="plain" id="cancelPin" data-en="Stop editing point" hidden>不改这个点</button>
    <button class="plain" id="cancelRef" data-en="Clear skier selection" hidden>清除选人</button>
   </div>
  </div>
 </div>
 <footer>
  <label id="cutConflict" hidden><input type="checkbox" id="dropOutside"><span id="dropLabel"></span></label>
  <button class="sc-context" id="editHelp" data-guide="edit" data-en="How do I mark a turn?">怎样标出一个弯？</button>
  <button id="applyMarks"></button>
 </footer>
</dialog>
<script>
(()=>{
 const modal=$('videoEditor'), video=$('editorVideo'), slider=$('editorSeek'), list=$('editorList')
 const at=()=>previewFrame(video)
 const seconds=f=>(f/30).toFixed(2)
 const last=()=>ranges.length?ranges[ranges.length-1][1]:start
 const tell=(a='',b='')=>{text('editorMessage',tr(a,b));$('editorMessage').hidden=!a}
 let target=0, ranges=[], start=null, pin=null, undo=[], selecting=false, pick=null, ready=false, suggested=false
 <!--excerpt-code-->
 function time(){
  if(!ready)return
  const stop=previewStop??Number(slider.max)
  if(!video.paused&&video.currentTime*30>=stop){
   video.pause();previewStop=null
   video.currentTime=stop/30
  }
  const frame=at()
  slider.value=frame
  $('editorTime').value=seconds(frame)+' / '+seconds(Number(slider.max))+tr(' 秒',' s')
  slider.setAttribute('aria-valuetext',$('editorTime').value)
  if(selecting)drawPick(video,$('editorDot'),pick)
 }
 function jump(t){
  if(!ready)return
  video.pause()
  previewStop=null
  previewSeek(video,Math.max(Number(slider.min),Math.min(Number(slider.max),t)))
  time()
 }
 function history(){
  undo.push({ranges:ranges.map(row=>[...row]),start,suggested})
  if(undo.length>160)undo.shift()
  suggested=false
 }
 function createRow(data){
  const box=document.createElement('div')
  for(const value of data){
   if(typeof value==='string'){
    const span=document.createElement('span')
    span.textContent=value
    box.append(span)
   }else box.append(value)
  }
  list.append(box)
 }
 function timeline(){
  list.replaceChildren()
  list.hidden=selecting||!ranges.length
  if(list.hidden)return
  createRow([tr('弯次','Turn'),tr('开始 (秒)','Start (s)'),tr('结束 (秒)','End (s)'),''])
  for(const [i,row] of ranges.entries()){
   const pins=row.map((frame,j)=>{
    const btn=document.createElement('button')
    btn.textContent=seconds(frame);btn.dataset.pin=frame
    const part=j?tr('结束','End'):tr('开始','Start')
    btn.setAttribute('aria-label',tr('第 '+(i+1)+' 弯','Turn '+(i+1))+' '+part+' '+seconds(frame)+tr(' 秒',' s'))
    btn.setAttribute('aria-pressed',String(pin===frame))
    btn.onclick=()=>{
     pin=frame
     jump(frame)
     tell();show(false)
     if(innerWidth<=740)modal.scrollTop=0
     list.querySelectorAll('[data-pin]').forEach(k=>k.setAttribute('aria-pressed',String(Number(k.dataset.pin)===pin)))
    }
    return btn
   })
   const remove=document.createElement('button')
   remove.dataset.remove=i
   remove.textContent=tr('移除','Remove')
   remove.setAttribute('aria-label',tr('移除第 '+(i+1)+' 弯','Remove turn '+(i+1)))
   remove.onclick=()=>{
    history();pin=null;start=null;ranges.splice(i,1);tell();show()
   }
   createRow([String(i+1),...pins,remove])
  }
 }
 function show(redraw=true){
  const n=ranges.length, t=last(), moving=pin!==null
  $('editorSeek').disabled=$('editorPlay').disabled=$('editorBack').disabled=$('editorForward').disabled=!ready
  $('cutPane').hidden=$('cutTrack').hidden=!cutting
  $('editorChanges').hidden=cutting
  if(!cutting)$('cutConflict').hidden=true
  if(cutting){
   $('markTurn').hidden=list.hidden=true
   showExcerpt()
   return
  }
  $('undoMark').hidden=$('resetMarks').hidden=selecting
  $('undoMark').disabled=!undo.length
  $('resetMarks').disabled=t===null
  $('cancelPin').hidden=!moving
  $('cancelRef').hidden=!selecting||!pick
  $('markTurn').hidden=selecting
  $('markTurn').disabled=!ready
  $('applyMarks').disabled=!ready||(!selecting&&(moving||(!n&&start!==null)))
  if(selecting){
   text('editorHint',pick?tr('已记住 '+pick[0].toFixed(2)+' 秒的示范者。','Skier selected at '+pick[0].toFixed(2)+' s.'):
     tr('多人同框时，暂停并点一下示范者的躯干。','If several people are visible, pause and click the demo skier’s torso.'))
   text('editorTips',tr('拖动滑块保留点选。只拍到一人时，保持自动即可。','Scrubbing keeps your selection. Leave it on automatic for one skier.'))
   text('applyMarks',pick?tr('选这个人','Use this skier'):tr('自动选人','Track automatically'))
  }else{
   let hint=t===null?tr('拖到第一个换向点。滑雪者在这里结束上一弯，转向另一边。','Scrub to the first direction change, where the skier finishes one turn and starts the next.'):
     tr('从 '+seconds(t)+' 秒开始。拖到下次换向，标记第 '+(n+1)+' 弯的结束。','Start at '+seconds(t)+' s. Scrub to the next direction change to finish turn '+(n+1)+'.')
   if(n)hint=tr((suggested?'已带入上次的转弯。':'')+'点时间调整起点或终点。要继续标弯，拖到下一次换向。',
     (suggested?'Last turns loaded. ':'')+'Choose a time to adjust it, or scrub to the next direction change to add a turn.')
   if(moving)hint=tr('正在调整 '+seconds(pin)+' 秒处的换向点。拖到正确画面，再点下方按钮。','Editing the point at '+seconds(pin)+' s. Scrub to the right frame, then update the point.')
   text('editorHint',hint)
   text('editorTips',moving?tr('两个弯共用的点会一起移动。','This moves both ends if the point is shared.'):
     tr('每弯至少 1 秒。只分析标出的弯，清空后恢复自动。','At least 1 s per turn. Only marked turns are used. Clear all for automatic detection.'))
   text('markTurn',moving?tr('移到当前画面','Move to this frame'):t===null?tr('标记开始','Mark start'):
     tr('标记第 '+(n+1)+' 弯结束','Mark end of turn '+(n+1)))
   text('applyMarks',n?tr('采用 '+n+' 个弯','Use '+n+(n===1?' turn':' turns')):tr('恢复自动','Use automatic'))
  }
  if(redraw)timeline()
 }
 function clampError(next){
  let end=Number(slider.min)
  for(const [a,b] of next){
   if(a<end||b-a<30||b>Number(slider.max))return true
   end=b
  }
  return false
 }
 $('markTurn').onclick=()=>{
  if(!ready||selecting)return
  video.pause()
  const frame=at(), t=last()
  if(pin===null&&t===null){
   if(frame>Number(slider.max)-30)return tell('离片尾不足 1 秒，请往前拖。','Less than 1 s left. Scrub back.')
   history();start=frame
  }else{
   const next=pin===null?[...ranges,[t,frame]]:ranges.map(row=>row.map(f=>f===pin?frame:f))
   if(clampError(next))return tell('每个弯至少要有 1 秒，顺序不能重叠。请调整位置。','Allow at least 1 s for each turn. Move the point without overlapping the next turn.')
   if(serialize(next).length>3000)return tell('弯数太多，建议分成更短的视频。','Too many marks. Use a shorter clip.')
   history();ranges=next;pin=null;start=null
  }
  tell();show()
  if(t===null||frame===last())list.scrollTop=list.scrollHeight
  if(innerWidth<=740)modal.scrollTop=0
 }
 $('undoMark').onclick=()=>{
  if(!undo.length)return
  const item=undo.pop()
  ranges=item.ranges;start=item.start;suggested=item.suggested;pin=null;tell();show()
 }
 $('resetMarks').onclick=()=>{history();ranges=[];start=pin=null;tell();show()}
 $('cancelPin').onclick=()=>{pin=null;tell();show()}
 $('cancelRef').onclick=()=>{pick=null;tell();time();show()}
 $('cancelMarks').onclick=()=>modal.close()
 const serialize=rows=>rows.map(row=>row.map(seconds).join(' ')).join('\n')
 $('applyMarks').onclick=()=>{
  if(!ready)return
  if(cutting){if(!applyExcerpt())return}
  else if(selecting)referencePoint=pick
  else{
   $(target?'editB':'editA').value=serialize(ranges)
   if(!ranges.length)proposed[target]=[]
  }
  modal.close();notify();render()
  if(cutting&&!target){
   $('slide').focus({preventScroll:true})
   if(innerWidth<760)$('chosen').scrollIntoView({block:'start'})
  }
 }
 slider.oninput=()=>jump(Number(slider.value))
 $('editorBack').onclick=()=>jump(at()-1)
 $('editorForward').onclick=()=>jump(at()+1)
 function playLabel(){
  text('editorPlay',video.paused?tr('半速播放','Play ½×'):tr('暂停','Pause'))
 }
 video.ontimeupdate=video.onseeked=time
 video.onpause=video.onplay=playLabel
 video.onclick=e=>{
  video.pause()
  if(!selecting||!ready||video.seeking)return
  const next=pickAt(video,e)
  if(!next)return tell('请点画面里的示范者。','Click a skier inside the image.')
  pick=next;tell();time();show()
 }
 const editorStill=pausedFrame(video,at=>window.skiCoachStill?.(target?demo:file,at))
 magnifier(video,()=>ready&&selecting,editorStill)
 new ResizeObserver(time).observe($('editorPicture'))
 $('editorPlay').onclick=()=>{
  if(!video.paused)return video.pause()
  previewStop=null
  if(at()>=Number(slider.max))jump(Number(slider.min))
  video.playbackRate=.5
  video.play().catch(()=>{if(modal.open&&video.paused)tell('播放失败。可以拖动进度条。','Playback failed. Try the slider.')})
 }
 video.onloadedmetadata=()=>{
  if(!modal.open||!Number.isFinite(video.duration))return
  const selected=excerpts[target]||[0,total()]
  slider.min=cutting?0:selected[0]
  slider.max=cutting?total():selected[1]
  ready=total()>0
  if(cutting){
   draft=selected.slice()
   show()
   jump(draft[0])
   return
  }
  if(!selecting&&clampError(ranges)){
   ranges=[];tell('原来的区间超出片长或有重叠。可重新标记，取消则保留原输入。','Invalid intervals. Mark new turns, or cancel to keep the original input.')
  }
  jump(selecting?(pick?Math.round(pick[0]*30):Math.round((selected[0]+selected[1])/2)):(ranges[0]?.[0]??selected[0]))
  show()
 }
 video.onerror=()=>{
  if(!modal.open)return
  ready=false;show()
  tell('浏览器无法预览这个文件。请取消，试用自动分析。','Preview unavailable. Cancel and try automatic analysis.')
 }
 modal.onclose=()=>{
  ready=false;video.pause()
  URL.revokeObjectURL(video.src);video.removeAttribute('src');video.load()
 }
 function open(which,select=false,trim=false){
  if(busy||!file||(which&&!demo)||modal.open)return
  target=which;selecting=select;ready=false;cutting=trim;previewStop=null
  draft=[0,0];invalidExcerpt=false
  $('dropOutside').checked=false
  modal.classList.toggle('cutting',trim)
  start=pin=null;ranges=[];undo=[];pick=select?referencePoint:null
  modal.classList.toggle('selecting',select)
  text('editorTitle',select?tr('选中示范者','Choose demo skier'):which?tr('标出示范片的转弯','Mark demo turns'):tr('标出我的转弯','Mark my turns'))
  $('editHelp').hidden=select
  $('editHelp').dataset.guide=trim?'excerpt':'edit'
  text('editHelp',trim?tr('怎样选一段？','Choosing a section'):tr('怎样标出一个弯？','How do I mark a turn?'))
  slider.setAttribute('aria-label',tr('拖到要看的画面','Find a frame'))
  $('editorDot').hidden=true
  text('editorTime','—')
  tell()
  const input=$(which?'editB':'editA').value.trim()
  suggested=!select&&!trim&&!input&&!!proposed[which].length
  if(!select&&!trim&&input){
   const rows=input.split(/\r?\n/).filter(r=>r.trim()).map(r=>r.trim().split(/[，,\s]+/).map(t=>Math.round(30*Number(t))))
   if(rows.every(row=>row.length===2&&row.every(Number.isFinite)))ranges=rows
   else tell('原来的输入有误。可以重新标记，取消则保留原输入。','Invalid times. Mark new turns or cancel to keep the original input.')
  }
  if(suggested)ranges=proposed[which].map(row=>[...row])
  playLabel();show()
  modal.showModal()
  modal.scrollTop=$('editorGrid').scrollTop=0
  video.src=URL.createObjectURL(which?demo:file)
 }
 $('editRun').onclick=()=>open(0)
 $('editDemo').onclick=()=>open(1)
 $('pickRef').onclick=()=>open(1,true)
})()
</script>
