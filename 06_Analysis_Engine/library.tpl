// The report shelf keeps unlogged analysis separate from recorded ski days.
const library=(()=>{
 let pending=0,receipts=0,days=[],unreadable=0,recent=[],unavailable=0,failed=false
 let take=12,showReports=4,month='',type=''
 function element(tag,content,cls){
  const el=document.createElement(tag)
  if(content)el.textContent=content
  if(cls)el.className=cls
  return el
 }
 function link(text,href){
  const a=element('a',text+' ↗','plain')
  a.href=href
  a.rel='noopener noreferrer'
  a.target='_blank'
  return a
 }
 function timeOf(name){
   const m=/^SkiCoach-(\d{4})(\d\d)(\d\d)-(\d\d)(\d\d)(\d\d)-[a-f0-9]{6}\.html$/.exec(name)
   return m?m[1]+'-'+m[2]+'-'+m[3]+' '+m[4]+':'+m[5]+':'+m[6]:''
 }
 function target(name){return name+(en?'#lang=en':'')}
 function receiptList(){
   const latest=$('lastReport')
   latest.hidden=!recent.length
   if(recent.length){
     const item=recent[0],stamp=timeOf(item.name)
     latest.href=target(item.name)
     latest.textContent=(item.frames?tr('继续看上次分析','Resume last analysis'):tr('继续看上次对照','Resume comparison'))+' · '+stamp.slice(5,16)+' ↗'
   }
   const collection=$('reportShelf')
   collection.hidden=!recent.length&&!unavailable&&!failed
   if(collection.hidden)return
   text('receiptTitle',tr('未记入雪季的报告','Reports outside your season')+' · '+recent.length)
   text('receiptNote',failed?tr('暂时无法读取近期报告。重新打开「我的雪季」重试。','Reopen My season to try loading the reports again.'):
        unavailable?tr('部分报告不在原位置。请检查训练文件夹。','Some reports are missing. Check your training folder.'):
        tr('这里显示分析时间。打开单片报告后，点「记录与对比」保存。双片对照只供回看。','Times show when each report was created. Save single runs from Log & compare. Comparisons are replay only.'))
   const list=$('receiptList')
   list.replaceChildren()
   for(const item of recent.slice(0,showReports)){
     const row=element('div'),time=element('time',timeOf(item.name))
     const detail=element('span',item.frames?tr('单片 · ','Single · ')+(item.frames/30).toFixed(1)+tr(' 秒',' s'):tr('双片对照','Comparison'))
     const a=link(tr('继续查看','Continue'),target(item.name))
     a.setAttribute('aria-label',time.textContent+' '+detail.textContent+' '+a.textContent)
     row.append(time,detail,a);list.append(row)
   }
   $('moreReports').hidden=recent.length<=showReports
   text('moreReports',tr('再显示 ','Show ')+Math.max(0,Math.min(8,recent.length-showReports))+tr(' 份报告',' more reports'))
 }
 async function fetchReceipts(){
   const id=++receipts
   try{
    const answer=await fetch('recent',{cache:'no-store'})
    if(!answer.ok)throw Error()
    const {entries,skipped}=await answer.json()
    if(id!==receipts)return
    recent=entries.filter(item=>timeOf(item.name))
    unavailable=skipped
    failed=false
   }catch{
    if(id!==receipts)return
    recent=[];unavailable=0;failed=true
   }
   receiptList()
 }
 function filtered(){
  return days.filter(d=>(!month||d.date.startsWith(month))&&(!type||
    (type==='archive'?d.replayOnly:type==='retest'?d.retestOf:type==='timed'?!d.replayOnly&&d.turns.length:false)))
 }
 let selectedPractice='',revision=''
 function practiceTurn(day,m){
  if(day.drill?.startsWith('hand')){
    const counts=Season.handCounts(day),marks=new Map(day.hands)
    const attend=t=>counts.pending?!marks.has(t.num):counts.unclear?marks.get(t.num)==='unclear':marks.get(t.num)==='near'
    return day.turns.find(attend)||day.turns[0]
  }
  return Season.exampleTurn(day.turns,m.longer||day.turns[0].side)
 }
 function replayAt(day,turn){
  return 'saved-'+day.clip+'.html#frame='+turn.p+(en?'&lang=en':'')
 }
 function feedbackRow({day,exercise,prior,different}){
  const row=element('li')
  const response=practiceOptions().find(entry=>entry[0]===day.practice)[1+Number(en)]
  const head=element('div',null,'answerWhen')
  head.append(element('time',day.date),element('strong',tr('我选了「'+response+'」','I chose “'+response+'”')))
  const detail=element('div'),links=element('div',null,'answerLinks')
  function replay(record,isPrior){
    const turn=practiceTurn(record,Season.measure(record))
    const date=isPrior&&record.date!==day.date?record.date+' · ':''
    const which=isPrior?tr('上次回放','Prior replay'):tr('这次回放','This replay')
    const a=link(date+which+tr(' · 第 '+turn.num+' 弯',' · Turn '+turn.num),replayAt(record,turn))
    a.setAttribute('aria-label',day.date+' · '+response+' · '+a.textContent)
    links.append(a)
  }
  const drill=practiceWords(exercise,prior?Season.measure(prior):{},tr)[0]
  detail.append(element('h3',tr('上次练习 · ','Prior drill · ')+drill))
  if(prior)replay(prior,true)
  else detail.append(element('p',tr('上次记录已更改或缺失，只保留当时的反馈。','Prior record changed or missing. Showing your saved response.')))
  if(day.drill){
    const label=different?tr('换了练习重点 · ','Different focus · '):tr('这次保存的建议 · ','Saved this time · ')
    detail.append(element('p',label+practiceWords(day.drill,Season.measure(day),tr)[0]))
  }
  replay(day,false)
  detail.append(links)
  row.append(head,detail)
  return row
 }
 let logKey=''
 function showFeedback(rows){
  const panel=$('practiceFeedback'),list=$('responseList'),more=$('moreFeedback')
  const id=JSON.stringify([revision,month,type,en])
  if(id===logKey)return
  logKey=id
  const entries=Season.feedbackLog(days,rows)
  panel.hidden=!entries.length
  list.replaceChildren()
  if(panel.hidden){panel.open=false;return}
  text('responseSummary',tr('回顾练习与反馈 · '+entries.length+' 条',
    'Review drills & feedback · '+entries.length))
  let n=0
  function showBatch(focus){
    const first=n,end=Math.min(entries.length,n+4)
    while(n<end)list.append(feedbackRow(entries[n++]))
    if(focus){
      const item=list.children[first]
      item.tabIndex=-1
      item.focus()
    }
    more.hidden=n===entries.length
    text('moreFeedback',tr('看更早的反馈','Show earlier feedback'))
  }
  more.onclick=()=>showBatch(true)
  showBatch(false)
 }
 function practiceRows(rows){
  const panel=$('savedPractice'),menu=$('pickPractice'),body=$('practiceBody')
  const result=Season.savedPractice(rows,selectedPractice)
  panel.hidden=!result
  if(!result){selectedPractice='';historyPlot.clear();return}
  const {date,latest,chosen,same,before,active}=result
  if(!chosen)selectedPractice=''
  text('practiceWhen',date+tr(' 保存的练习',' · Saved practice'))
  $('returnLatest').hidden=!chosen||date===latest
  $('returnLatest').onclick=()=>{selectedPractice='';practiceRows(rows)}
  $('pickPracticeBox').hidden=same.length<2
  menu.replaceChildren(new Option(tr('选择想继续的练习','Choose a practice to continue'),''))
  for(const item of same){
    const [title]=practiceWords(item.drill,Season.measure(item),tr)
    const role=item.retestOf?tr('练后','After'):before.has(item.clip)?tr('练前','Before'):''
    menu.add(new Option([role,(item.frames/30).toFixed(1)+tr(' 秒',' s'),title,label(item)].filter(Boolean).join(' · '),item.clip))
  }
  menu.value=active?.clip||''
  menu.onchange=()=>{selectedPractice=menu.value;practiceRows(rows)}
  $('whichPractice').hidden=!!active
  body.hidden=!active
  if(!active||unreadable)historyPlot.clear()
  else historyPlot.load(days,active,revision)
  if(!active)return
  const m=Season.measure(active),hand=active.drill.startsWith('hand')
  const [title,action]=practiceWords(active.drill,m,tr)
  text('reminderTitle',title)
  text('reminderText',action)
  text('reminderSetup',label(active))
  const proof=practiceTurn(active,m)
  if(hand){
    const counts=Season.handCounts(active)
    const items=[tr('分开 '+counts.apart,counts.apart+' apart'),tr('贴近 '+counts.near,counts.near+' close')]
    if(counts.unclear)items.push(tr('看不清 '+counts.unclear,counts.unclear+' unclear'))
    if(counts.pending)items.push(tr('待核对 '+counts.pending,counts.pending+' to check'))
    text('reminderFacts',tr('手位自查 · ','Hand check · ')+items.join(' / '))
  }else{
    const [counts,gap]=timingSummary(m,tr)
    const why=m.unstable?tr('机位影响较大','Sensitive to tilt'):gap
    const uncertain=m.gap!==null&&!m.unstable&&!m.longer?
      tr(' · 哪侧更久尚不确定',' · No clear longer side'):''
    text('reminderFacts',counts+' · '+why+uncertain)
  }
  const stamp=(proof.p/30).toFixed(2)
  const href=replayAt(active,proof)
  text('reminderClip',tr('看第 '+proof.num+' 弯 · 回放 '+stamp+' 秒','Watch turn '+proof.num+' · Replay '+stamp+' s')+' ↗')
  $('reminderClip').href=href
  $('reminderCard').href=href+'&practice=1'
  text('reminderCard',(active.drill==='handCheck'?tr('继续手位自查','Resume hand check'):
    tr('打开当时的练习','Reopen this practice'))+' ↗')
 }
 function planButton(day,rows){
  const b=element('button',tr('看当时的练习','See saved practice'),'plain showSuggestion')
  b.type='button'
  b.setAttribute('aria-label',[day.date,label(day),(day.frames/30).toFixed(1)+' s',b.textContent].join(' '))
  b.onclick=()=>{
   selectedPractice=day.clip
   practiceRows(rows)
   $('reminderTitle').focus({preventScroll:true})
   $('savedPractice').scrollIntoView({block:'start'})
  }
  return b
 }
 function table(){
  const list=$('libraryList')
  list.replaceChildren()
  const rows=filtered()
  practiceRows(rows)
  showFeedback(rows)
  const empty=!days.length
  $('moreDays').hidden=rows.length<=take
  $('filters').hidden=days.length<8&&!type&&!month
  $('logTools').hidden=false
  $('runCount').hidden=empty
  $('another').hidden=empty&&!recent.length
  if(empty&&recent.length)return
  if(empty){
   const box=element('div',null,'empty')
   const head=element('h2',tr('还没有保存的滑行','No saved runs yet'))
   const hint=element('p',
    tr('分析一段自己的视频。打开报告，选择「记录与对比」，核对后保存到这台电脑。','Analyze one video, open its report, choose Log & compare and save on this computer.'))
   const start=element('button',tr('去分析视频','Go to video analysis'),'action')
   start.onclick=()=>tabs(false)
   box.append(head,hint,start);list.append(box)
   return
  }
  const count=new Set(rows.map(d=>d.date)).size
  const turns=rows.reduce((n,d)=>n+(d.replayOnly?0:d.turns.length),0)
  text('runCount',tr(count+' 个雪日 · '+rows.length+' 趟 · '+turns+' 个计时弯',
   count+(count===1?' day':' days')+' · '+rows.length+(rows.length===1?' run':' runs')+' · '+turns+(turns===1?' timed turn':' timed turns')))
  text('moreDays',tr('再显示 ','Show ')+Math.max(0,Math.min(12,rows.length-take))+tr(' 趟',' more runs'))
  if(!rows.length){
    const box=element('div',null,'empty')
    const clear=element('button',tr('查看全部记录','Show all runs'),'plain')
    clear.onclick=()=>{month=type='';take=12;filterLabels();table()}
    box.append(element('h2',tr('没有符合条件的记录','No runs match these filters')),clear)
    list.append(box)
  }
  for(const day of rows.slice(0,take)){
    const row=element('article'),date=element('time',day.date)
    date.dateTime=day.date
    const condition=element('span',label(day),'condition')
    const kind=day.replayOnly?tr('仅回看','Replay only'):day.retestOf?tr('同日复测','Same-day check'):''
    if(kind)condition.prepend(element('strong',kind+' · '))
    const secs=(day.frames/30).toFixed(1)+tr(' 秒',' s')
    const duration=element('span',(day.turns.length&&!day.replayOnly?day.turns.length+tr(' 弯 · ',' turns · '):'')+secs,'duration')
    const href='saved-'+day.clip+'.html#frame='+(day.turns[0]?.p??0)+(en?'&lang=en':'')
    const go=link(tr('打开回放','Open replay'),href)
    go.setAttribute('aria-label',[day.date,condition.textContent,secs,go.textContent].join(' '))
    if(day.drill)condition.append(planButton(day,rows))
    row.append(date,condition,duration,go);list.append(row)
  }
 }
 function filterLabels(){
  const options=(id,choices,value)=>{
    const el=$(id)
    el.replaceChildren(...choices.map(([v,text])=>new Option(text,v)))
    el.value=value
  }
  const months=Array.from(new Set(days.map(d=>d.date.slice(0,7))))
  if(!months.includes(month))month=''
  options('month', [['',tr('全部月份','All months')],...months.map(m=>[m,m])],month)
  options('logKind',[['',tr('全部记录','All runs')],['timed',tr('计时滑行','Timed runs')],['retest',tr('同日复测','Same-day checks')],['archive',tr('仅回看','Replay only')]],type)
  $('month').setAttribute('aria-label',tr('按月份筛选','Filter by month'))
  $('logKind').setAttribute('aria-label',tr('按记录类型筛选','Filter by type'))
 }
 async function load(resetChoice=false){
  if(resetChoice){selectedPractice='';historyPlot.clear()}
  const id=++pending
  text('historyNote',tr('正在读取本机记录…','Loading your season…'))
  try{
   const [response]=await Promise.all([fetch('season',{cache:'no-store'}),fetchReceipts()])
   if(!response.ok)throw Error()
   const season=await response.json()
   if(id!==pending)return
   days=season.days.slice().reverse()
   unreadable=season.unreadable
   revision=season.revision
   seasonBackup.state(days.length,unreadable,season.revision)
   text('historyNote',unreadable?tr('部分记录无法读取。请保留现有文件，检查备份。','Some records could not be read. Keep the files and check your backup.'):'')
   if(!days.length&&recent.length){
    $('reportShelf').open=true
    text('libraryHint',recent.some(x=>x.frames)?
      tr('还没保存过滑行。打开一份单片报告，核对后再记入雪季。','No runs logged yet. Open a single report to review and save your first run.'):
      tr('双片对照可以回看。分析一段自己的滑行，就能单独保存。','Comparisons are for replay. Analyze a single video to log a run.'))
   }else text('libraryHint',tr('这里列出你在这台电脑上保存的滑行。点击「打开回放」，重看当时的视频。','Runs you saved on this computer. Choose Open replay to revisit a video.'))
   filterLabels()
   table()
  }catch{
    if(id!==pending)return
    historyPlot.clear()
    logKey=''
    $('practiceFeedback').hidden=true
    seasonBackup.state(days.length,true,'')
    text('historyNote',tr('请保持 SkiCoach 打开，再重试一次。','Keep the launcher open and try again.'))
  }
 }
 $('moreDays').onclick=()=>{take+=12;table()}
 $('moreReports').onclick=()=>{showReports+=8;receiptList()}
 $('month').onchange=()=>{month=$('month').value;take=12;table()}
 $('logKind').onchange=()=>{type=$('logKind').value;take=12;table()}
 $('backupSeason').onclick=async()=>{
   const backup=$('backupSeason')
   backup.disabled=true
   try{
    const response=await fetch('season',{cache:'no-store'})
    if(!response.ok)throw Error()
    const {schema,days:all,unreadable:bad}=await response.json()
    if(bad||!all.length)throw Error()
    const blob=new Blob([JSON.stringify({schema,days:all})],{type:'application/json'})
    if(blob.size>4*1024*1024)throw Error()
    const a=element('a')
    a.href=URL.createObjectURL(blob)
    a.download='SkiCoach-Season-'+all.at(-1).date+'-'+all.length+'.json'
    document.body.append(a);a.click();a.remove()
    setTimeout(()=>URL.revokeObjectURL(a.href),30000)
    seasonBackup.status(tr('已请求导出 '+all.length+' 趟记录。可在「记录与对比」里导入 JSON。','Export requested for '+all.length+' runs. Import this JSON in Log & compare.'))
   }catch{ seasonBackup.status(tr('无法导出完整记录，请检查训练文件夹。','Could not export the complete history. Check your training folder.')) }
   finally{backup.disabled=!!unreadable}
 }
 window.addEventListener('focus',()=>{if($('library').hidden){if(!file)fetchReceipts()}else load()})
 return {load,fetchReceipts,receiptList,reloaded(){
   month=type='';take=12
   return load(true)
 }}
})()
function showLibrary(resetChoice=false){return library.load(resetChoice)}
