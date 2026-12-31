// Edits, picks and the launcher stay on source time. The report plays
// only the kept frames. A new range does not modify either source file.
let cutting=false, invalidExcerpt=false, draft=[0,0], previewStop=null
const total=()=>Math.round(video.duration*30)
function extractDraft(){
 const [a,b]=draft,selection=target?referencePoint:point
 const hasPick=selection&&(selection[0]<a/30||selection[0]>=b/30)
 const raw=$(target?'editB':'editA').value
 const rows=raw.split(/\r?\n/).filter(row=>row.trim())
 const kept=rows.filter(row=>{
   const t=row.trim().replaceAll('，',' ').replaceAll(',',' ').split(/\s+/).map(Number)
   return t.length===2&&Number.isFinite(t[0])&&Number.isFinite(t[1])&&
     Math.round(30*t[0])>=a&&Math.round(30*t[1])<=b
 })
 return {hasPick,kept,dropped:rows.length-kept.length}
}
function showExcerpt(){
 const [a,b]=draft
 const length=ready?total():1
 const full=!a&&b===length
 const time=(frame)=>ready?seconds(frame)+tr(' 秒',' s'):'—'
 text('editorTitle',target?tr('选择示范片的一段','Choose part of the demo'):tr('选择要分析的一段','Choose part of your run'))
 text('editorHint',tr('拖动滑块，再点下方按钮设置起点和终点。','Drag the slider, then set the start and end below.'))
 text('editorTips',tr('头尾各多留一弯。原片保持完整。','Keep an extra turn at both ends. Your original is safe.'))
 text('jumpFrom',time(a))
 text('jumpUntil',time(b))
 $('jumpFrom').setAttribute('aria-label',tr('查看起点 ','Go to start ')+time(a))
 $('jumpUntil').setAttribute('aria-label',tr('查看终点 ','Go to end ')+time(b))
 $('useFull').hidden=(full&&!invalidExcerpt)||!ready
 $('cutBand').style.left=100*a/length+'%'
 $('cutBand').style.width=100*(b-a)/length+'%'
 for(const btn of $('cutPane').querySelectorAll('button'))btn.disabled=!ready
 const {hasPick,dropped}=extractDraft()
 const conflict=!!(hasPick||dropped)&&ready&&!full
 $('cutConflict').hidden=!conflict
 const notes=[]
 if(hasPick)notes.push(tr('点选的人物','skier selection'))
 if(dropped)notes.push(tr(dropped+' 行手动标记',dropped+(dropped===1?' manual entry':' manual entries')))
 text('dropLabel',tr('移除不在这段内的','Remove out-of-range ')+notes.join(tr('和',' and ')))
 text('applyMarks',full||!ready?tr('使用完整视频','Use full video'):tr('用这 '+time(b-a),'Use '+time(b-a)))
 $('applyMarks').disabled=!ready||invalidExcerpt||conflict&&!$('dropOutside').checked
}
function changeExcerpt(start,end){
 video.pause()
 if(end-start<30){
  invalidExcerpt=true
  showExcerpt()
  tell('这一段至少要有 1 秒。请把起点往前移，或把终点往后移。',
       'Keep at least one second. Move the start earlier or the end later.')
  $('editorMessage').scrollIntoView({block:'nearest'})
  return
 }
 invalidExcerpt=false
 draft=[start,end]
 $('dropOutside').checked=false
 tell()
 showExcerpt()
}
function applyExcerpt(){
 const [a,b]=draft
 const selection=a===0&&b===total()?null:draft.slice()
 if(selection){
  const {hasPick,kept,dropped}=extractDraft()
  if((hasPick||dropped)&&!$('dropOutside').checked)return false
  if(hasPick){if(target)referencePoint=null;else clearPoint()}
  if(dropped)$(target?'editB':'editA').value=kept.join('\n')
 }
 if(String(excerpts[target])!==String(selection))proposed[target]=[]
 excerpts[target]=selection
 if(!target&&Number.isFinite(v.duration)){
  previewSeek(v,point?point[0]*30:Math.floor((a+b)/2))
  sourceSlider()
 }
 return true
}
$('setFrom').onclick=()=>changeExcerpt(at(),draft[1])
$('setUntil').onclick=()=>changeExcerpt(draft[0],at())
$('jumpFrom').onclick=()=>jump(draft[0])
$('jumpUntil').onclick=()=>jump(draft[1])
$('useFull').onclick=()=>changeExcerpt(0,total())
$('dropOutside').onchange=showExcerpt
$('testExcerpt').onclick=()=>{
 if(!ready)return
 jump(draft[0])
 previewStop=draft[1]
 video.playbackRate=1
 video.play().catch(()=>{if(modal.open&&video.paused)tell('可以拖动进度条预览。','Move the slider to preview.')})
}
$('trimRun').onclick=()=>open(0,false,true)
$('trimDemo').onclick=()=>open(1,false,true)
