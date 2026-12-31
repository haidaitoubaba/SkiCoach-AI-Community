// The global Help button follows the visible task. Dedicated links keep
// their own destinations, including links inside the timing editor.
function helpHere(target){
 const fallback=target.dataset.guide
 if(!target.closest('.sc-tools'))return fallback
 const get=id=>document.getElementById(id)
 const visible=id=>!!get(id)?.getClientRects().length
 if(visible('library')){
   const replies=visible('practiceFeedback')&&get('practiceFeedback').open
   if(replies&&(!visible('seasonHistory')||!get('seasonHistory').open||get('seasonHistory').getBoundingClientRect().bottom<0))return 'resume-practice'
   if(visible('seasonHistory')&&get('seasonHistory').open)return 'progress'
   return visible('savedPractice')?'resume-practice':'save'
 }
 if(visible('analysis')){
   if(visible('fixHint'))return get('fixHint').dataset.guide
   if(visible('stopRun'))return 'repair'
   if(visible('report'))return 'resume'
   if(visible('corrections')&&get('corrections').open)return 'edit'
   if(visible('refLine'))return 'compare'
   if(visible('selected'))return 'import'
 }
 if(visible('plan'))return visible('handPanel')?'hands':'practice'
 if(visible('season')){
   if(visible('tiltWarning'))return 'tilt'
   if(visible('beforeRun')&&get('beforeRun').value)return 'retest'
   return visible('dayChart')?'progress':'save'
 }
 return fallback
}
// Help can take a reader to a control on this page. Only navigate and
// expand existing panels. Never choose a file, check a box or write a log.
function offerHelpLink(key){
 const link=action('locate')
 link.hidden=true
 link.onclick=null
 if(standalone||document.querySelector('dialog[open]:not(#scGuide)'))return
 const get=id=>document.getElementById(id)
 const hasVideo=get('selected')&&!get('selected').hidden
 const picker=['tabStart','chooseFile','去选择视频','Find video selection']
 const history=['tabHistory','libraryTop','打开我的雪季','Open My season']
 const setup=hasVideo?['tabStart','chosenTitle','回到视频分析','Go to video analysis']:picker
 const check=['tabReview','evidenceHead','去核对弯次','Inspect recorded turns']
 const log=['tabSeason','conditionsHeading','去记录与对比','Go to Log & compare']
 const routes=get('tabStart')?{
   start:setup,film:setup,setup:setup,import:hasVideo?['tabStart','personTitle','查看怎样选人','Find skier selection']:picker,
   excerpt:hasVideo?['tabStart','trimRun','去选择分析范围','Find section selection']:picker,
   edit:hasVideo?['tabStart','editRun','去调整转弯时间','Find turn editing']:picker,
   compare:hasVideo?['tabStart','addRef','去添加示范片','Find demo selection']:picker,
   repair:['tabStart','stopRun','找到停止分析按钮','Find the stop button'],
   resume:history,restore:history,'resume-practice':history,progress:history,portable:history,save:history,correct:history,duplicate:history
 }:get('tabReview')?{
   start:['tabReview','fromStart','去从头回看','Find playback from the start'],
   replay:['tabReview','speed','去调整播放速度','Find playback speed'],
   missing:check,edit:check,measures:['tabReview','anglesTitle','打开本帧数据','Open frame details'],
   hands:['tabPlan','goalHands','查看双手位置入口','Find hand checks'],
   practice:['tabPlan','planObjective','查看下一趟练习','View next run'],
   timing:['tabSeason','methodTitle','查看本次计时依据','View timing details'],
   correct:log,save:log,duplicate:log,portable:['tabSeason','loadBook','去导入记录','Find import'],
   retest:log,progress:['tabSeason','resultTitle','查看本次对比','Go to comparison result']
 }:{}
 if(!routes[key])return
 const [tab,focus,zh,english]=routes[key]
 const target=get(focus)
 if(!get(tab)||!target||target.disabled)return
 for(let parent=target;parent;parent=parent.parentElement){
   if(parent.hidden&&!['analysis','library','review','season','plan'].includes(parent.id))return
 }
 link.hidden=false
 link.textContent=copy(zh,english)+' →'
 link.onclick=()=>{
   if(target.hidden||target.disabled){link.hidden=true;return}
   root.close()
   get(tab).click()
   for(let parent=target;parent;parent=parent.parentElement){
     if(parent.tagName==='DETAILS')parent.open=true
   }
   if(!target.getClientRects().length)return
   if(target.tabIndex<0)target.tabIndex=-1
   target.focus({preventScroll:true})
   target.scrollIntoView({block:'center'})
   target.classList.add('sc-located')
   target.addEventListener('blur',()=>target.classList.remove('sc-located'),{once:true})
 }
}
