// A viewer can record one observable feature at a fixed frame. No automatic
// hand-height label, inference about pole use, or grade of skiing technique.
function handCountText(day){
 const m=Season.handCounts(day)
 const part=(n,zh,english)=>L(zh+' '+n,n+' '+english)
 const counts=[part(m.apart,'分开','apart'),part(m.near,'贴近','close')]
 if(m.unclear)counts.push(part(m.unclear,'看不清','unclear'))
 if(m.pending)counts.push(part(m.pending,'待核对','unchecked'))
 return L('手位自查 · ','Hand check · ')+counts.join(' / ')
}
function buildHandReview(refresh,replay){
 const answers=new Map()
 let wanted=false,active=0,undo=null
 const labels=()=>({
   apart:L('分开','Apart'),near:L('贴近','Close'),unclear:L('看不清','Unclear')
 })
 const enabled=()=>!$('goals').hidden
 const select=flag=>{wanted=flag;refresh()}
 $('goalTiming').onclick=()=>select(false)
 $('goalHands').onclick=()=>select(true)
 function restore(day){
   answers.clear()
   for(const [key,value] of day?.hands||[])answers.set(key,value)
   active=0;undo=null
   wanted=!!day?.drill?.startsWith('hand')
 }
 function attach(day){
   // Filtering by selected turns prevents a deselected observation from
   // leaking into a replacement record.
   const marks=day.turns.filter(t=>answers.has(t.num)).map(t=>[t.num,answers.get(t.num)])
   if(!day.replayOnly&&marks.length)day.hands=marks
   return day
 }
 function present(turns,day,result,ok,locked,saved){
   const visible=ok&&turns.length>0&&turns.every(t=>d.previews?.[t.number]?.frame===t.p)
   const engaged=wanted&&visible
   const tools=$('goals'),panel=$('handPanel')
   tools.hidden=!visible
   tools.inert=panel.inert=locked
   txt('goalLabel',L('这趟想看什么？','What do you want to check?'))
   txt('goalTiming',L('转弯节奏','Turn timing'))
   txt('goalHands',L('双手位置','Hand position'))
   txt('helpHands',L('如何看手位？','How to check hands'))
   $('goalTiming').setAttribute('aria-pressed',String(!engaged))
   $('goalHands').setAttribute('aria-pressed',String(engaged))
   panel.hidden=$('handObservations').hidden=!engaged
   document.querySelector('.planSource').hidden=engaged
   $('savedHands').hidden=!day.hands||!ok
   if(day.hands)txt('savedHands',handCountText(day))
   if(!engaged)return null
   const review=Season.handReview(day,result)
   if(!review)return null
   if(saved?.startsWith("hand"))review.cue=saved
   const m=review.now
   const turn=turns.find(t=>t.number===active)||turns.find(t=>!answers.has(t.number))||turns[0]
   active=turn.number
   const label=labels(),view=d.previews[turn.number],stamp=d.sourceRange?
     L('选段 '+sec(view.frame/30)+' · 原片 '+sec(sourceSeconds(view.frame)),
       'Section '+sec(view.frame/30)+' · Source '+sec(sourceSeconds(view.frame))):sec(view.frame/30)
   txt('handQuestion',L('手套和外套之间有空隙吗？','Space between gloves and jacket?'))
   txt('handProgress',L('已看 ','Checked ')+(m.total-m.pending)+' / '+m.total)
   txt('handRule',L('两边都有空隙选「分开」。能看清有一侧贴着外套选「贴近」。被挡住时选「看不清」。',
     'Choose Apart for space on both sides. Choose Close if a visible glove touches the jacket outline. Choose Unclear for an obstructed view.'))
   const photo=$('handPhoto')
   const setImageState=state=>{
     if(photo.dataset.turn!==String(turn.number))return
     photo.dataset.status=state
     const missing=state==='missing'
     photo.style.visibility=state==='shown'?'visible':'hidden'
     for(const btn of $('handButtons').children){
       // Preserve keyboard focus while the next frame is decoded.
       btn.setAttribute('aria-disabled',String(state==='waiting'||missing&&btn.id!=='handUnclear'))
     }
     txt('handTime',missing?L('定格无法显示，半速看第 '+turn.number+' 弯','Frame unavailable. Replay turn '+turn.number+' at ½ speed'):
       L('第 '+turn.number+' 弯 · 定格 '+stamp+' · 半速回放','Turn '+turn.number+' · Still at '+stamp+' · Replay at ½ speed'))
   }
   photo.alt=id(turn)+' · '+stamp
   if(photo.dataset.turn!==String(turn.number)){
     photo.dataset.turn=String(turn.number)
     setImageState('waiting')
     photo.onload=()=>requestAnimationFrame(()=>setImageState('shown'))
     photo.onerror=()=>setImageState('missing')
     photo.src='data:image/jpeg;base64,'+view.image
   }else setImageState(photo.dataset.status)
   $('handClip').onclick=()=>replay(turn)
   const buttons=['apart','near','unclear']
   for(const [i,key] of ['handApart','handNear','handUnclear'].entries()){
     const value=buttons[i]
     txt(key,label[value])
     $(key).setAttribute('aria-pressed',String(answers.get(turn.number)===value))
     $(key).onkeydown=e=>{if(e.repeat&&(e.key==='Enter'||e.key===' '))e.preventDefault()}
     $(key).onclick=event=>{
       if(!enabled()||locked||!wanted||active!==turn.number||event.detail>1||
          $(key).getAttribute('aria-disabled')==='true')return
       undo={num:turn.number,was:answers.get(turn.number)}
       answers.set(turn.number,value)
       active=turns.find(t=>!answers.has(t.number))?.number||turn.number
       refresh()
       // Keep the next picture and all three choices visible on narrow screens.
       if(innerWidth<=830)$('handButtons').scrollIntoView({block:'nearest'})
     }
   }
   const list=$('handTurns')
   list.setAttribute('aria-label',L('选择要复核的手位画面','Choose a hand check to review'))
   list.replaceChildren()
   for(const t of turns){
     const b=document.createElement('button'),note=document.createElement('small')
     b.textContent=id(t)
     note.textContent=label[answers.get(t.number)]||L('待核对','Unchecked')
     b.append(note)
     b.setAttribute('aria-current',String(t.number===active))
     b.onclick=()=>{
       active=t.number;refresh()
       $('handTurns').querySelector('[aria-current=true]').focus({preventScroll:true})
     }
     list.append(b)
   }
   const selected=list.querySelector('[aria-current=true]')
   list.scrollLeft=selected.offsetLeft-(list.clientWidth-selected.offsetWidth)/2
   const marker=undo&&turns.some(t=>t.number===undo.num)?undo:null
   const explanation=marker?L('第 '+marker.num+' 弯已标为','Turn '+marker.num+' marked ')+label[answers.get(marker.num)]+L('。','. '):''
   txt('handStatus',explanation+(m.pending?
       L('现在看第 '+turn.number+' 弯。选择后自动换到下一张。','Now checking turn '+turn.number+'. Each answer opens the next frame.'):
       L('已看完全部画面。点弯号可以改。','All frames checked. Select a turn to revise it.')))
   $('backHand').hidden=!marker
   txt('backHand',L('撤销刚才的选择','Undo last answer'))
   $('backHand').onclick=()=>{
     if(!marker)return
     active=marker.num
     if(marker.was)answers.set(active,marker.was);else answers.delete(active)
     undo=null;refresh()
   }
   $('handResult').hidden=!!m.pending
   txt('handResult',L('看下一趟建议 →','See next run →'))
   $('handResult').onclick=()=>{
     $('planObjective').tabIndex=-1
     $('planObjective').focus({preventScroll:true})
     document.querySelector('.planMain').scrollIntoView({block:'start'})
   }
   txt('handSummary',handCountText(day))
   const earlier=review.prior
   const pair=earlier?L('上次分开 '+review.before.apart+' / '+m.total+' 张，本次 '+m.apart+' / '+m.total+' 张。',
     'Apart in '+review.before.apart+' of '+m.total+' frames before and '+m.apart+' of '+m.total+' now.'):''
   txt('handPrior',pair)
   txt('handCompare',!pair&&day.hands&&!m.pending&&!m.unclear?
     L('只看本次。要比较手位，请在记录里核对两趟。须同一正面或背面机位，左右各至少两弯，每侧选弯数相同，所有画面都看得清。',
       'This run only. To compare, confirm two comparable runs. Match the front or rear view and turn count on each side, at least two each. All frames must be clear.'):'')
   txt('handConfidence',L('每弯只看身体侧倾最大时的一帧。画面空隙受机位影响，不能衡量动作好坏。','One frame per turn at peak lean. A gap on screen depends on the camera and cannot rate technique.'))
   const [title,action]=handCaption(review.cue,L)
   const shot=review.cue==='handFilm'
   const test=L('原速拍一段新滑行。用相同机位，左右各保留至少两个弯，再逐张核对手位。','Film a new run at normal speed from the same view. Keep at least two turns each way and check those frames again.')
   const clips=turns.filter(t=>answers.get(t.number)==='near').slice(0,2)
   if(!clips.length)clips.push(turns[0])
   const checks=clips.map(t=>label[answers.get(t.number)])
   return {title,action,test,shot,clips,checks,earlier,complete:!m.pending,cue:day.hands?review.cue:'',
     evidence:[handCountText(day),pair].filter(Boolean)}
 }
 return {attach,restore,present}
}
