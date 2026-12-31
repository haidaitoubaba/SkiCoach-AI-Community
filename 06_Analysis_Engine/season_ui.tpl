const seasonUI = (() => {
  const empty=()=>({schema:Season.schema,days:[]})
  let book=empty(),connected=false,blocked=false,saved=false
  let tilted=null,openingTurn=null
  let entered=false, backTo=null, checking=null, localCopy=null, pendingSave=false, loading=false
  let chosenBefore='',offeredDrill='',question=null,answerFor=null
  const sameAnswer=(a,b)=>(a?.[0]||null)===(b?.[0]||null)&&(a?.[1]||null)===(b?.[1]||null)
  function clearAnswer(){
    $('practice').value='new'
    answerFor=null
  }
  let revision='',savedHere=false,previousCopy=null,footage=null,loadingHint
  const dismissed=new Set()
  const reportName=location.pathname.split('/').at(-1)
  const onMac=!d.synthetic && location.protocol==='http:' && location.hostname==='127.0.0.1' &&
    /^\/[A-Za-z0-9_-]{32}\/(SkiCoach-\d{8}-\d{6}-[a-f0-9]{6}|saved-[a-f0-9]{32})\.html$/.test(location.pathname)
  const writable=onMac && reportName.startsWith('SkiCoach-')
  let resumePractice=onMac&&!writable&&params.get('practice')==='1'
  const chosen=new Set(full), confirmed=new Set()
  const pocket=buildPhoneReplay(reportName,onMac)
  const handView=buildHandReview(refresh,t=>playEvidence(t,true))
  const noTiming=!full.length&&!ts.some(t=>t.state==='candidate')
  if(noTiming)$('justReplay').checked=true
  const today=()=>{
    const date=new Date()
    return [date.getFullYear(),date.getMonth()+1,date.getDate()].map(x=>String(x).padStart(2,'0')).join('-')
  }
  const options={
    task:[['弯有多大','Turn size'],['medium','中弯','Medium'],['long','大弯','Long'],['short','小弯','Short']],
    pitch:[['雪道坡度','Pitch'],['gentle','缓坡','Gentle'],['moderate','中坡','Moderate'],['steep','陡坡','Steep']],
    snow:[['雪面','Snow'],['groomed','压雪','Groomed'],['firm','硬雪','Firm'],['soft','软雪','Soft'],['mixed','混合','Mixed']],
    view:[['从哪里拍','Camera view'],['toward','正面迎来','Toward'],['away','背向滑远','Away'],['side','侧面','Side'],['tracking','镜头跟着人转','Following']],
    practice:practiceOptions()
  }
  const reason=t=>pair({
    ok:['自动可计时','Timed'],manual:['手动边界','Edited'],candidate:['缺口待核对','Review gap'],
    partial:['片段不完整','Cut off'],short:['不足一秒','Under 1 s'],missing:['缺失过多','Too many gaps'],
    uncertain:['换向不清','Unclear switch'],mixed:['方向或时机不稳','Unstable arc']
  }[t.state])
  const stateLabel=key=>pair({
    angle:['机位可能影响计时，先不比较','Camera-sensitive boundaries. Change withheld'],
    archive:['这趟只留回放','Keep this replay only'],
    baseline:['第一次记录，留作下次对比的基线','Start with this run as a baseline'],
    verify:['先核对两次录像','Check both recordings'],
    duplicate:['这两段像是同一趟滑行','These clips look like the same run'],
    different:['没有更早的同条件记录','No earlier matching day'],
    pace:['节奏相差过大，暂不对比','Pace changed too much to compare'],
    reshoot:['还缺可比较的弯','More comparable turns needed'],
    smaller:['这次左右用时差较小','Smaller timing gap this time'],
    larger:['这次左右用时差较大','Larger timing gap this time'],
    repeated:['连续两次，左右用时都更接近','Two runs with a smaller timing gap'],
    unclear:['尚不能确认用时差发生变化','A change is not yet clear']
  }[key])
  const cueText=(key,m)=>practiceWords(key,m,L)
  const pc=x=>x==null?'—':x.toFixed(1)+'%'
  const seconds=x=>x==null?'—':sec(x/30)
  const sideSummary=m=>timingSummary(m,L).join(' · ')
  function go(i,turn){
    showVideo()
    backTo=turn||null
    $('returnControls').hidden=!backTo
    if(backTo)txt('backEvidence',L('返回核对'+id(turn),'Back to '+id(turn)+' review'))
    jump(i)
    if(innerWidth<=830)stage.scrollIntoView({block:'start'})
  }
  let fromPractice=null
  function backLabel(){
    return fromPractice?.page==='season'?L('返回用时对比','Back to timing comparison'):L('返回下一趟练习','Back to next run')
  }
  function finishPractice(){
    if(!fromPractice)return
    v.pause()
    previewStop=null
    $('speed').value=fromPractice.speed
    v.playbackRate=Number(fromPractice.speed)
    lock=fromPractice.lock;setOn('loop',!!lock)
    $('returnControls').hidden=true
    fromPractice=null
  }
  function playEvidence(t,returnAfter){
    if(checking)cancelGap()
    if(fromPractice)finishPractice()
    if(returnAfter)fromPractice={page:returnAfter==='season'?'season':'plan',speed:$('speed').value,lock}
    lock=null;setOn('loop',false)
    go(t.a)
    $('speed').value='.5'
    v.playbackRate=.5
    previewStop=t.b
    if(returnAfter){
      $('returnControls').hidden=false
      txt('backEvidence',backLabel())
    }
    play()
  }
  function button(parent,label,fn){
    const b=document.createElement('button')
    b.textContent=label
    b.onclick=fn
    parent.append(b)
    return b
  }
  function cancelGap(){
    if(!checking)return
    v.pause();previewStop=null
    const prior=checking.prior
    setOn('zoom',prior.zoom)
    v.playbackRate=Number(prior.rate)
    $('speed').value=prior.rate
    $('gapReview').hidden=true
    $('nextRun').hidden=false
    checking=null;gapBox=null
    $('review').classList.remove('checking')
    txt('fromStart',startLabel())
    draw(frame())
  }
  const manyGaps=t=>t.gaps.length>1
  const missingTime=t=>seconds(t.gaps.reduce((sum,[a,b])=>sum+b-a,0))
  function gapLabels(){
    if(!checking)return
    const {t,a,b}=checking
    txt('fromStart',gapBox.enlarge?L('看全景','Full view'):L('局部放大','Zoom in'))
    const many=manyGaps(t)
    txt('gapLabel',id(t)+' · '+((many?t.a:a)/30).toFixed(2)+'–'+seconds(many?t.b:b))
    txt('gapQuestion',L('同一个人完成了这个弯吗？','One complete turn by the same skier?'))
    txt('gapPrompt',many?L(t.gaps.length+' 处看不清，共 '+missingTime(t)+'。看整弯慢放，拿不准就跳过。',
      t.gaps.length+' gaps, '+missingTime(t)+' in total. Watch the whole turn. Skip if unsure.'):includesHold(a,b)?
      L('这里的画面几乎不动。请核对前后画面，拿不准就跳过。','The picture barely changes here. Check before and after. Skip if unsure.'):
      L('有 '+seconds(b-a)+' 看不清关节。看慢放，确认动作连续。','No pose for '+seconds(b-a)+'. Check the slow replay for cuts.'))
    txt('repeatGap',L('重新慢放','Replay slowly'))
    txt('gapBefore',many?L('看最长缺口前','Before longest gap'):L('看缺口前','Before gap'))
    txt('gapAfter',many?L('看最长缺口后','After longest gap'):L('看缺口后','After gap'))
    txt('gapYes',L('确认完整，计入','Include this turn'))
    txt('gapNo',L('看不清，跳过','Unsure · skip'))
    txt('closeGap',L('返回','Back'))
    txt('gapNote',t.span?L('只计时，不补缺失的角度。','Timing only. Missing angles stay blank.'):
      L('这个弯受镜头倾斜影响。计入后不能判断跨日变化。','This turn is sensitive to camera tilt. Including it rules out a trend.'))
  }
  // There may be only one tracked section and no identity break, yet
  // several seconds of the clip have no measurements at either end.
  // Describe the visible evidence without changing any turn boundaries.
  function readingLimits(){
    const start=f.findIndex(frame=>frame[3]!=null)
    if(start<0)return null
    let end=n
    while(end>start&&!f[end-1][3])end--
    if(Math.max(start,n-end)<30)return null
    const edge=start>n-end?start:end
    return {start,end,a:edge,b:edge,reason:'edge'}
  }
  const limits=d.focus||readingLimits()
  function showLimits(){
    const x=limits
    $('limitedEvidence').hidden=!x
    if(!x)return
    const start=seconds(x.start),end=seconds(x.end)
    const reason={
      crossing:['画面里可能有两个人靠得太近，交叉前后跟踪可能换人。','Two people may have passed close enough to confuse tracking.'],
      jump:['跟踪框突然跳到了另一个位置。','The tracked position jumped.'],
      gap:['人物一度看不清，无法确认是同一位滑雪者。','The skier went out of view long enough to lose the track.'],
      cut:['画面突然变化，可能有剪辑或换人。','The picture changed abruptly, possibly from an edit or a different skier.']
    }
    const behind=d.holds?.find(([a,b])=>a===x.end||b===x.start||a<=x.a&&x.a<b)
    const [where,until]=behind||[x.a,x.b]
    txt('inspectBreak',L('看 '+seconds(where)+' 附近的画面','See what happened at '+seconds(where)))
    txt('reselectHelp',L('如何改选人物？','How can I select another skier?'))
    if(x.reason==='edge'){
      const head=x.start>=30,tail=n-x.end>=30
      txt('whichSection',head&&tail?L('开头和结尾只能回放','Replay only at both ends'):
        tail?L('最后 '+seconds(n-x.end)+' 只能回放','Replay only for the last '+seconds(n-x.end)):
          L('开头 '+start+' 只能回放','Replay only for the first '+start))
      txt('breakReason',(behind?L('有一段画面几乎不动。','The picture barely changes for a while. '):'')+
        L('姿态读数只来自 '+start+' 到 '+end+' 之间的画面。','Pose readings come only from '+start+' through '+end+'.'))
    }else{
      txt('whichSection',L('只分析 '+start+' 到 '+end,'Analyzed only '+start+' to '+end))
      const why=behind?L('有一段画面几乎不动，无法确认前后是同一个人。','A nearly still section makes it hard to confirm the same skier.'):pair(reason[x.reason])
      txt('breakReason',why+L('其余部分只保留回放。',' The remaining footage is available for replay only.'))
    }
    $('inspectBreak').onclick=()=>{
      showVideo()
      lock=null;setOn('loop',false);setOn('zoom',false)
      v.playbackRate=.5
      $('speed').value='.5'
      jump(Math.max(0,where-36))
      previewStop=Math.min(n-1,Math.max(where+42,Math.min(until+24,where+165)))
      play()
    }
  }
  function loopGap(){
    if(!checking)return
    showVideo()
    lock=null;setOn('loop',false);setOn('zoom',false)
    v.playbackRate=.5
    $('speed').value='.5'
    jump(gapBox.start)
    previewStop=gapBox.stop
    play()
  }
  // Both routes edit the same evidence. Reconfirm only when the actual
  // selection changed. Never discard the skier's date or conditions.
  function chooseTurn(t,include){
    const changed=chosen.has(t)!==include
    if(include)chosen.add(t)
    else chosen.delete(t)
    if(!t.full){
      if(include){confirmed.add(t);dismissed.delete(t)}
      else{confirmed.delete(t);dismissed.add(t)}
    }
    if(changed){
      $('identity').checked=false
      invalidate()
    }else refresh()
  }
  function decideGap(yes){
    if(!checking||pendingSave)return
    const t=checking.t
    cancelGap()
    chooseTurn(t,yes)
    evidence()
    txt('playerMessage',yes?L(id(t)+' 已作为人工核对的弯计入。',id(t)+' included as reviewed.'):
      L(id(t)+' 未计入。之后可以从「核对弯次」再看。',id(t)+' skipped. Revisit it under Inspect turns.'))
  }
  function checkGap(t){
    const [a,b]=t.gaps.find(([x,y])=>y-x===t.gap)
    checking={t,a,b,prior:{zoom:on('zoom'),rate:$('speed').value}}
    // An unchanging viewport for this replay, fitted around observed poses.
    // No joint, angle or person box is inferred in a missing frame.
    // Showing only the longest gap can hide several other interruptions.
    const many=manyGaps(t)
    const start=many?t.a:Math.max(0,a-25),stop=many?t.b-1:Math.min(n-1,b+25)
    const visible=f.slice(start,stop+1).filter(row=>row[3])
    const limits=j=>[Math.min(...visible.map(r=>r[j]-r[2]*1.15)),Math.max(...visible.map(r=>r[j]+r[2]*1.15))]
    const [x,k]=limits(0),[y,l]=limits(1)
    gapBox={start,stop,gap:a,many,x:(k+x)/2,y:(l+y)/2,width:k-x,height:l-y,enlarge:!!visible.length}
    $('review').classList.add('checking')
    $('gapReview').hidden=false
    $('nextRun').hidden=true
    $('returnControls').hidden=true
    gapLabels()
    $('gapBefore').onclick=()=>{showVideo();jump(a-1)}
    $('gapAfter').onclick=()=>{showVideo();jump(b)}
    loopGap()
  }
  $('gapYes').onclick=()=>decideGap(true)
  $('gapNo').onclick=()=>decideGap(false)
  $('closeGap').onclick=cancelGap
  $('repeatGap').onclick=loopGap
  function openReview(turn){
    if(page!=='review')switchTab('review')
    cancelGap()
    v.pause()
    $('windowCheck').open=true
    $('returnControls').hidden=true
    const index=ts.indexOf(turn)
    const box=index<0?$('windowCheck'):$('windowChecks').children[index]
    box.scrollIntoView({block:index<0?'start':'center'})
  }
  function warnTilt(result){
    // The reference is local to this view. Never edit an existing log,
    // infer the slope from a tree, or rotate the measured skeleton.
    if(saved||pendingSave||d.synthetic)return
    tilted=result
    $('identity').checked=false
    invalidate()
  }
  function undoTilt(){
    tilted=null
    invalidate()
  }
  $('clearTilt').onclick=undoTilt
  function clearThird(){
    $('thirdDay').open=false
    $('thirdConfirm').checked=false
    $('thirdConfirm').removeAttribute('data-clip')
  }
  function invalidate(){
    clearThird()
    $('comparable').checked=false
    txt('journalNotice','')
    refresh()
  }
  function evidence(){
    const list=$('windowChecks')
    list.replaceChildren()
    for(const t of ts){
      const box=document.createElement('div'), heading=document.createElement('b')
      heading.textContent=id(t)+' · '+reason(t)
      if(!t.full)heading.className='warn'
      box.append(heading)
      const span=document.createElement('small')
      span.textContent=seconds(t.a)+' – '+seconds(t.b)+' · '+L('可读画面 ','Readable frames ')+t.coverage+'% · '+L('最长缺口 ','Longest gap ')+seconds(t.gap)
      if(t.edges&&d.method==='auto')span.textContent+=t.span?
        L(' · 镜头略歪时的用时范围 ',' · Turn time with a slight camera tilt ')+seconds(t.span[0])+'–'+seconds(t.span[1]):
        L(' · 机位敏感，暂停跨日判断',' · Tilt-sensitive, no trend')
      box.append(span)
      const why={
        candidate:manyGaps(t)?[t.gaps.length+' 处看不清，共 '+missingTime(t)+'。慢放整弯，确认中途没换人、画面没跳过。',
          t.gaps.length+' gaps, '+missingTime(t)+' in total. Watch the full replay for cuts or a switch of skier.']:['中间有画面看不清。先看缺口前后，确认是同一个完整的弯。','Check both sides of the gap. Include this turn only if it is complete.'],
        missing:['没有足够的连续画面，保留回放。','Too many missing frames for timing. Replay is available.'],
        partial:['只能看清这个弯的一部分，无法判断整弯用时。','Only part of this turn is visible. Full timing is unavailable.'],
        short:['可见区间短于一秒。请核对起止位置。','The visible interval is under one second. Check the boundaries.'],
        mixed:['中途改变了方向，或身体最斜时太靠近这段的开头或结尾。','The skier changes direction mid-turn or leans most near the start or end.'],
        uncertain:['转向前后证据不足，暂不计时。','The reversal lacks clear evidence on both sides. Timing is withheld.']
      }[t.state]
      if(includesHold(t.a,t.b)){
        const time=seconds(heldFrames.indexOf(1,t.a))
        const note=document.createElement('p')
        note.className='helper'
        note.textContent=L('回放到 '+time+' 时，画面几乎不动。这段没有新的姿态读数。',
          'At '+time+' in the replay the picture barely changes. No new pose readings here.')
        box.append(note)
      }
      if(why){
        const expl=document.createElement('p')
        expl.className='helper'
        expl.textContent=pair(why)
        box.append(expl)
      }
      const nav=document.createElement('div')
      nav.className='controls'
      for(const [label,i] of [[L('起点','Start'),t.a],[L('侧倾最大时','Greatest lean'),t.p],[L('终点','End'),t.b-1]]){
        button(nav,label,()=>go(i,t))
      }
      if(t.state==='candidate')button(nav,L('慢放核对'+id(t),'Check '+id(t)+' slowly'),()=>checkGap(t))
      if(t.gap){
        const [a,b]=t.gaps.find(([x,y])=>y-x===t.gap)
        button(nav,(manyGaps(t)?L('最长缺口前 ','Before longest gap · '):L('缺口前 ','Before gap · '))+seconds(Math.max(0,a-1)),()=>go(Math.max(0,a-1),t))
        button(nav,(manyGaps(t)?L('最长缺口后 ','After longest gap · '):L('缺口后 ','After gap · '))+seconds(Math.min(n-1,b)),()=>go(Math.min(n-1,b),t))
      }
      box.append(nav)
      if(t.full||t.state==='candidate'){
        const label=document.createElement('label'),input=document.createElement('input')
        input.type='checkbox'
        input.checked=chosen.has(t)
        input.onchange=()=>chooseTurn(t,input.checked)
        label.className='check'
        label.append(input,document.createTextNode(t.full?L('纳入本次训练记录','Use in this training record'):
          manyGaps(t)?L('我已核对整个弯，确认是同一人连续完成。把它加入本次记录。','I checked the full replay. Include this complete turn by the same skier.'):
          L('我已看过缺口前后，确认是同一个人的完整弯。把它加入本次记录。','I checked the gap, skier and boundaries. Include as reviewed timing only.')))
        box.append(label)
      }
      list.append(box)
    }
    $('bounds').value=ts.filter(t=>t.edges).map(t=>[t.a,t.b].map(x=>sourceSeconds(x).toFixed(3)).join(' ')).join('\n')
  }
  function entry(forReplay=false){
    const turns=ts.filter(t=>chosen.has(t)).map(t=>({
      num:t.number,a:t.a,b:t.b,p:t.p,side:t.side,gap:t.gap,coverage:t.coverage,reviewed:confirmed.has(t),span:t.span
    }))
    const replay=forReplay||$('justReplay').checked
    const fields=Object.fromEntries(Object.keys(options).map(k=>[k,$(k).value||(replay?'unknown':'')]))
    if(replay)fields.practice=localCopy?.replayOnly?localCopy.practice:'new'
    else if(answerFor&&fields.practice!=='new')fields.feedbackFor=answerFor
    return handView.attach({clip:d.clip,frames:n,signature:d.signature,...(d.framing?{framing:d.framing}:{}),date:$('runDate').value,method:d.method,turns,...fields,...(replay?{replayOnly:true}:{})})
  }
  function changedGoal(day){
    return !!(day.hands&&localCopy?.hands&&offeredDrill&&
      offeredDrill.startsWith('hand')!==!!localCopy.drill?.startsWith('hand'))
  }
  function recordForSave(){
    const day=entry()
    if(day.replayOnly||overlappingRun()||historyWithoutCurrent().days.some(row=>!row.replayOnly&&row.clip!==day.clip&&Season.similar(row,day))){
      return entry(true)
    }
    if(chosenBefore){
      if(!$('comparable').checked)throw Error('Check the before run')
      day.retestOf=chosenBefore
    }
    // A reopened backup should retain the suggestion the skier actually saw,
    // even when newer history would lead to different advice today.
    const unchanged=localCopy&&sameAnswer(day.feedbackFor,localCopy.feedbackFor)&&!changedGoal(day)&&JSON.stringify(localCopy.hands)===JSON.stringify(day.hands)&&['date','task','pitch','snow','view','practice','retestOf'].every(k=>day[k]===localCopy[k])&&
      day.turns.map(t=>t.num).join(',')===localCopy.turns.map(t=>t.num).join(',')&&!localCopy.replayOnly
    const suggestion=unchanged?localCopy.drill:offeredDrill
    if(Season.drills.includes(suggestion))day.drill=suggestion
    return day
  }
  function changes(current,original){
    if(!original)return []
    const fields=[]
    const was=original.date,now=current.date
    if(was!==now)fields.push(was+' → '+(now||L('待填写','Date needed')))
    for(const [k,labels] of Object.entries(options)){
      if(current[k]===original[k])continue
      const value=x=>labels.find(row=>row[0]===x)?.[en?2:1]||L('未记录','Unsure')
      fields.push(value(original[k])+' → '+value(current[k]))
    }
    if(current.practice===original.practice&&!sameAnswer(current.feedbackFor,original.feedbackFor))
      fields.push(L('更改上次练习','Changed prior drill'))
    const selection=row=>row.turns.map(t=>t.num).join(', ')||L('无','none')
    if(selection(current)!==selection(original))
      fields.push(L('选弯 ','Turns ')+selection(original)+' → '+selection(current))
    if(JSON.stringify(current.hands)!==JSON.stringify(original.hands))
      fields.push(current.hands?L('修改手位标记','Hand checks changed'):L('移除手位标记','Remove hand checks'))
    if(current.retestOf!==original.retestOf)
      fields.push(!current.retestOf?L('取消同日对照','Remove same-day comparison'):
        L('更改练习前录像','Change the before run'))
    if(!!current.replayOnly!==!!original.replayOnly)
      fields.push(current.replayOnly?L('改为仅回看','Switch to replay only'):L('纳入计时','Include timing'))
    return fields
  }
  function resetToSaved(row){
    if(!restore(row))return
    $('comparable').checked=!!row.retestOf
    txt('journalNotice','')
    refresh()
  }
  function chooseBefore(history,current,ready){
    const select=$('beforeRun')
    const matches=ready&&!current.replayOnly?Season.sameDate(history.days,current):[]
    if(!matches.some(row=>row.clip===chosenBefore)){
      if(chosenBefore)$('comparable').checked=false
      if(chosenBefore){clearAnswer();current.practice='new';delete current.feedbackFor}
      chosenBefore=''
    }
    $('retestBox').hidden=!matches.length
    if(!matches.length){select.replaceChildren();return}
    txt('beforeLabel',L('今天练过了？选择练习前的那一趟','Practiced today? Choose the run from before your drill'))
    txt('beforeNote',chosenBefore?
     L('只看这两趟的即时变化。雪季趋势每天仍只计一趟。','Compare just these two runs. The season chart still uses one run per date.'):
     L('可选。只有你知道拍摄先后，请按录像核对。','Optional. Check the videos to confirm which came first.'))
    select.replaceChildren(new Option(L('不选，只看不同雪日','Skip and compare different days'),''))
    for(const [i,day] of matches.entries()){
      const label=L('录像 ','Clip ')+(i+1)+' · '+seconds(day.frames)+' · '+day.turns.length+L(' 弯',' turns')
      select.append(new Option(label,day.clip))
    }
    select.value=chosenBefore
    select.disabled=loading||pendingSave
    if(chosenBefore)current.retestOf=chosenBefore
  }
  function previousPractice(result,enabled,current){
    const prior=result.previous||result.toCheck
    const text=$('suggested'),link=$('beforeVideo')
    const show=enabled&&!!prior
    const linked=show&&result.state!=='pace'&&Season.topic(prior.drill)
    question=linked?[prior.clip,prior.drill]:null
    const historical=localCopy&&!changes(current,localCopy).length
    const different=answerFor&&!sameAnswer(question,answerFor)
    if(different&&!historical){
      clearAnswer()
      return true
    }
    $('practiceChoice').hidden=!linked||!!different
    $('previousAdvice').hidden=!show
    link.hidden=!show||!connected
    if(!show)return false
    if(connected){
      link.href='saved-'+prior.clip+'.html#frame=0'+(en?'&lang=en':'')
      link.textContent=result.retest?L('看练习前录像 ↗','Replay before drill ↗'):L('看上次录像 ↗','Replay prior run ↗')
    }
    const what=prior.drill?cueText(prior.drill,Season.measure(prior))[0]:''
    const when=result.retest?L('练习前','Before'):prior.date
    if(linked)txt('practiceLabel',linked==='hands'?L('上次的手位练习做得怎样？','How did the hand drill go?'):
      L('上次的节奏练习做得怎样？','How did the rhythm drill go?'))
    text.textContent=what?when+L(' 的建议 · ',' · Suggested · ')+what:
     when+' · '+seconds(prior.frames)+' · '+prior.turns.length+L(' 个计时弯',' timed turns')
  }
  // A verified bookmark represents the saved event, not an additional day.
  function historyWithoutCurrent(){
    return !localCopy?book:{schema:book.schema,days:book.days.filter(day=>day.clip!==d.clip)}
  }
  function restore(row){
    tilted=null
    if(!row||row.frames!==n||row.method!==d.method)return false
    const match=row.turns.map(t=>ts.find(x=>x.number===t.num && x.a===t.a && x.b===t.b && x.p===t.p &&
      x.side===t.side && (x.full||x.state==='candidate') && (x.state==='candidate')===t.reviewed))
    if(match.some(t=>!t))return false
    chosen.clear();confirmed.clear();dismissed.clear()
    for(const t of match){
      chosen.add(t)
      if(t.state==='candidate')confirmed.add(t)
    }
    for(const key of Object.keys(options))$(key).value=row[key]==='unknown'?'':row[key]
    $('justReplay').checked=!!row.replayOnly
    $('runDate').value=row.date
    $('identity').checked=!row.replayOnly
    localCopy=row
    answerFor=row.feedbackFor||null
    handView.restore(row)
    chosenBefore=row.retestOf||''
    evidence()
    return true
  }
  function overlappingRun(){
    return connected&&footage&&book.days.find(row=>row.clip===footage.clip&&!row.replayOnly)
  }
  let visibleMoment=0,shownProof=null,proofLanguage
  function overlapPictures(match){
    const panel=$('repeatEvidence')
    panel.hidden=!match
    if(!match){
      panel.open=false
      shownProof=null
      for(const image of panel.querySelectorAll('img'))image.removeAttribute('src')
      return
    }
    if(shownProof===footage&&proofLanguage===en)return
    if(shownProof!==footage)visibleMoment=0
    shownProof=footage
    proofLanguage=en
    txt('repeatTitle',L('查看两段录像的重叠画面','Check matching moments'))
    txt('repeatWhy',L('和 '+match.date+' 的录像核对了 7 处，'+footage.support+' 处画面相似。'+
      (footage.mirrored?'两段左右相反。':'')+(footage.reframed?'核对时已对齐背景，下面保留原画面。':'')+'选一处，点画面看回放。',
      footage.support+' of 7 moments look alike in the replay from '+match.date+'. '+
      (footage.mirrored?'One video is mirrored. ':'')+(footage.reframed?'We aligned the backgrounds for this check. The pictures below are unchanged. ':'')+'Pick a moment and select a picture to play its video.'))
    const nav=$('repeatTimes'),here=$('repeatThis'),there=$('repeatPrior')
    function choose(i){
      visibleMoment=i
      const item=footage.pairs[i]
      Array.from(nav.children).forEach((btn,k)=>btn.setAttribute('aria-pressed',String(i===k)))
      for(const [node,data,text] of [
          [here,item.image,L('本次 ','This run ')+seconds(item.frame)],
          [there,item.oldImage,L('已保存 ','Saved ')+seconds(item.earlier)+' ↗']]){
        node.querySelector('img').src='data:image/jpeg;base64,'+data
        node.querySelector('span').textContent=text
      }
      here.onclick=()=>{showVideo();jump(item.frame)}
      there.href='saved-'+match.clip+'.html#frame='+item.earlier+(en?'&lang=en':'')
    }
    nav.replaceChildren(...footage.pairs.map((_,i)=>{
      const button=document.createElement('button')
      button.textContent=L('第 '+(i+1)+' 处','Point '+(i+1))
      button.onclick=()=>choose(i)
      return button
    }))
    choose(visibleMoment)
  }
  function setLoading(value){
    loading=value
    for(const id of ['loadMac','loadBook','clearBook','tryDemo'])$(id).disabled=value||pendingSave
    $('sessionResult').setAttribute('aria-busy',String(loading||pendingSave))
    // Keep an in-flight write from replacing newer form edits.
    for(const el of document.querySelectorAll('.dateEntry,#sessionFields,#windowChecks,#gapChoices,#identity,#comparable,#thirdDay'))el.inert=pendingSave
    $('bookStatus').setAttribute('role','status')
    if(value)txt('bookStatus',L('正在核对雪季记录…','Checking the season log…'))
    else txt('bookStatus',book.days.length?L('已载入 ','Loaded ')+book.days.length+L(' 条记录。',' records.'):'')
    refresh()
  }
  function formatSetup(day,feedback=false){
    const keys=['task','pitch','snow','view']
    if(feedback)keys.push('practice')
    return keys.map(key=>options[key].find(row=>row[0]===day[key])?.[1+Number(en)]).filter(Boolean).join(' · ')
  }
  function timeline(){
    $('timelineBox').hidden=$('clearBook').hidden=$('comparableCheck').hidden=!book.days.length
    txt('bookStatus',book.days.length?L('已读入 ','Loaded ')+book.days.length+L(' 条记录。',' records.'):'')
    const list=$('timeline')
    list.replaceChildren()
    for(const day of [...book.days].sort((a,b)=>b.date.localeCompare(a.date))){
      const article=document.createElement('article'),time=document.createElement('time'),line=document.createElement('div')
      time.textContent=day.date+(day.clip===d.clip?L(' · 本次',' · This run'):'')
      line.className='line'
      line.append(time)
      const values=[formatSetup(day,true)].filter(Boolean)
      if(day.replayOnly)values.unshift(L('仅回看','Replay only'))
      line.append(document.createTextNode(values.join(' · ')+' · '+(day.method==='manual'?L('手调','Edited'):L('自动','Auto'))))
      article.append(line)
      if(day.retestOf){
        const from=book.days.find(row=>row.clip===day.retestOf)
        if(from){
          const info=document.createElement('small')
          info.textContent=L('同日复测 · 练习前录像长 ','Same-day retest · Earlier clip length ')+seconds(from.frames)
          article.append(info)
        }
      }
      if(day.hands){
        const marks=document.createElement('small')
        marks.textContent=handCountText(day)
        article.append(marks)
      }
      if(day.feedbackFor){
        const response=document.createElement('small')
        const source=book.days.find(item=>item.clip===day.feedbackFor[0])
        const action=cueText(day.feedbackFor[1],source?Season.measure(source):{})[0]
        const reply=options.practice.find(row=>row[0]===day.practice)?.[1+Number(en)]
        response.textContent=L('上次练习 · ','Previous drill · ')+action+' · '+reply
        article.append(response)
      }
      if(day.drill){
        const task=document.createElement('small')
        task.textContent=L('当次建议 · ','Suggested drill · ')+cueText(day.drill,Season.measure(day))[0]
        article.append(task)
      }
      if(!day.replayOnly)article.append(document.createTextNode(sideSummary(Season.measure(day))))
      const clips=document.createElement('small')
      clips.textContent=day.turns.map(t=>L('第 '+t.num+' 弯','Turn '+t.num)+(t.reviewed?'*':'')+' '+(t.a/30).toFixed(2)+'–'+seconds(t.b)).join(' · ')
      if(connected){
        clips.replaceChildren()
        if(!day.turns.length){
          const all=document.createElement('a')
          all.href='saved-'+day.clip+'.html#frame=0'+(en?'&lang=en':'')
          all.target='_blank';all.rel='noopener noreferrer'
          all.textContent=L('看整段录像 ↗','Watch full video ↗')
          clips.append(all)
        }
        for(const t of day.turns){
          const link=document.createElement('a')
          link.href='saved-'+day.clip+'.html#frame='+t.p+(en?'&lang=en':'')
          link.rel='noopener noreferrer'
          link.target='_blank'
          link.textContent=L('第 '+t.num+' 弯','Turn '+t.num)+(t.reviewed?'*':'')+' · '+seconds(t.p)+' ↗'
          clips.append(link)
        }
      }
      article.append(clips)
      list.append(article)
    }
  }
  function spreadReview(enabled){
    const root=$('spreadTurns')
    root.replaceChildren()
    if(enabled){
      for(const sign of [-1,1]){
        const group=ts.filter(t=>t.side===sign&&chosen.has(t)).sort((a,b)=>dur(a)-dur(b)||a.a-b.a)
        if(group.length<2||dur(group[0])===dur(group.at(-1)))continue
        const side=sign===-1?L('左倾','Left'):L('右倾','Right')
        for(const [t,word] of [[group[0],L('最短','shortest')],[group.at(-1),L('最长','longest')]]){
          const caption=side+L('',' ')+word+' · '+id(t)+' · '+sec(dur(t))
          button(root,caption,()=>playEvidence(t,'season'))
        }
      }
    }
    $('spreadReview').hidden=!root.childElementCount
    txt('spreadInstruction',L('同一侧的弯也有快慢。点开半速回放，核对起止点和滑过的坡段。','Turns on one side can vary. Replay at half speed to check the boundaries and the section of slope.'))
  }
  function showThird(result,enabled){
    const day=enabled&&result.third
    $('thirdDay').hidden=!day
    if(!day){clearThird();return}
    const date=day.date,box=$('thirdConfirm'),link=$('thirdVideo')
    if(box.dataset.clip!==day.clip)clearThird()
    box.dataset.clip=day.clip
    txt('thirdTitle',L('再核对 '+date+'，看两次变化是否一致','Include '+date+' to check for a pattern'))
    txt('thirdHint',d.synthetic?L('这是虚构的第三份记录。可模拟核对，看看哪些结论会改变。','This is a simulated record. Try confirming it to see what changes.'):
      connected?L('先看这趟，再和刚才两趟核对。不确定就只看两趟。','Review this earlier run alongside the other two. If unsure, leave it out.'):
        L('记录文件没有视频。请找出当天的原片，不确定就只看两趟。','This log has no video. Find the original recording or stay with the two-run comparison.'))
    link.hidden=!connected||!!d.synthetic
    if(!link.hidden){
      link.href='saved-'+day.clip+'.html#frame=0'+(en?'&lang=en':'')
      link.textContent=L('回看 '+date+' 的录像 ↗','Replay '+date+' ↗')
    }else link.removeAttribute('href')
    txt('thirdCheckText',d.synthetic?L('模拟已核对这三趟','Simulate checking all three runs'):
      L('我看过三段原速录像。是同一人的三趟滑行，坡段、弯形和机位可比。','I checked all three at original speed. Same skier, different runs, comparable slope sections, turns and views.'))
    const m=Season.measure(day)
    const range=L('这一天的用时差范围为 ','Gap range on that day: ')+pc(m.low)+'–'+pc(m.high)
    const verdict=result.state==='repeated'?L('两次都比这天小。','Both gaps are smaller than on this day.'):
      L('还不能说两次都比这天小。','The evidence does not show two smaller gaps.')
    txt('thirdResult',result.threeChecked?range+' · '+verdict:'')
  }
  function showComparisons(result,enabled){
    showThird(result,enabled)
    const {now:m,state,before,series,previous,earlier,retest,excluded={}}=result
    const chart=$('chartRows')
    chart.replaceChildren()
    $('dayChart').hidden=true
    txt('sensitivity','')
    txt('selectionNote','')
    txt('change','')
    if(!enabled)return
    const reasons={
      archive:['只留回放','Replay only'],today:['同一天','Same day'],future:['日期较晚','Later date'],
      task:['弯的大小不同','Different turn sizes'],pitch:['坡度不同','Different pitch'],snow:['雪面不同','Different snow'],
      view:['拍摄方向不同','Different view'],method:['标弯方式不同','Different timing method'],
      angle:['轻微倾斜就会影响计时','Unstable timings'],count:['两侧可用弯不够','Too few turns'],
      extra:['该日另有复测或更完整的录像','A retest or fuller run represents that date'],
      pace:['速度节奏不同，停止向前比较','Pace changed, series stops here']
    }
    const omitted=Object.entries(excluded).map(([key,n])=>pair(reasons[key])+' × '+n)
    if(omitted.length)txt('selectionNote',L('未计入的录像 · ','Recordings left out · ')+omitted.join(' / '))
    let summary=''
    if(state==='different'&&omitted.length){
      summary=L('之前的录像暂时不能对比。','Earlier runs do not match. ')+omitted.slice(0,2).join(' / ')
    }else if(state==='verify'){
      summary=retest?L('请核对录像顺序。先确认哪一趟拍在练习前，再比较这两趟。','Check which run was filmed before practice, then confirm the order to compare.'):
        L('最近一次条件相同的记录是 '+result.toCheck.date+'。核对两趟录像后，再勾选可比。','The latest match is '+result.toCheck.date+'. Check both runs before comparing.')
    }else if(state==='pace'){
      summary=L((retest?'练习前':previous.date)+' 平均每弯 '+seconds(before.pace)+'，本次 '+seconds(m.pace)+'。相差超过 20%，先分开看。',
        'Mean turn time was '+seconds(before.pace)+(retest?' before practice':' on '+previous.date)+' and '+seconds(m.pace)+' now. The change exceeds 20%.')
    }else if(series){
      $('dayChart').hidden=false
      const shown=series.slice(0,6).reverse()
      const peak=Math.max(1,...shown.map(day=>Season.measure(day).gap))
      txt('chartTitle',retest?L('同日复测 · 左右平均用时差','Same-day check · Gap between side means'):L('条件相符的 '+shown.length+' 天 · 左右平均用时差','Gap between side means · '+shown.length+' days with matching settings'))
      for(const day of shown){
        const gap=Season.measure(day).gap
        const row=document.createElement('div'),bar=document.createElement('span'),mark=document.createElement('b')
        const date=document.createElement('time'),label=document.createElement('output')
        date.dateTime=day.date
        date.textContent=retest?(day===previous?L('练习前','Before'):L('本次','This run')):day.date
        bar.className='range';bar.setAttribute('aria-hidden','true')
        mark.style.width=100*gap/peak+'%'
        mark.hidden=gap===0
        bar.append(mark);label.textContent=pc(gap)
        row.append(date,bar,label);chart.append(row)
      }
      if(state==='repeated'){
        summary=L('最近两次的差值都比 '+earlier.date+' 小。','Both recent gaps are smaller than on '+earlier.date+'.')
        if(m.high>=before.low)summary+=L('这两次之间的变化还不明确。',' The difference between the two recent runs is unclear.')
      }else if(state==='unclear'){
        summary=L('换几个弯或微调起止时间，结果可能不同。换一天再拍一次。','Changing the selection or timing could change the result. Try another day.')
      }else{
        const amount=Math.abs(m.gap-before.gap).toFixed(1)
        summary=retest?
          L('与练习前相比，左右平均用时差'+(state==='smaller'?'缩小':'增大')+amount+' 个百分点。只反映今天这两趟，换一天再验证。',
          'The gap is '+amount+' percentage points '+(state==='smaller'?'smaller':'larger')+' than before practice. This covers just two runs. Check again on a different day.'):
          L('比 '+previous.date+(state==='smaller'?' 缩小 ':' 增大 ')+amount+' 个百分点。只说明左右用时的变化。',
          'The gap is '+amount+' percentage points '+(state==='smaller'?'smaller':'larger')+' than on '+previous.date+'. This only describes timing.')
      }
    }else if(state==='baseline'){
      summary=L('练后在相同条件下再拍。当天可选练习前录像，隔天可以看趋势。','Film again under similar conditions. Choose the before run today or compare different days later.')
    }
    if(result.thirdPace&&series?.length>2)
      summary+=L('更早的录像与上次节奏相差超过 20%，只比较最近两趟。',' The earlier recording differs in pace by over 20% from the prior run. Only the latest pair is compared.')
    if(Number.isFinite(m.low)){
      const range=sample=>pc(sample.low)+'–'+pc(sample.high)
      txt('sensitivity',L('考虑选弯与计时差异，左右用时差的范围 · ','Gap range with selection and timing changes · ')+
        (series?(retest?L('练习前','Before'):previous.date)+'  '+range(before)+' / ':'')+L('本次 ','This run ')+range(m))
    }
    txt('change',summary)
  }
  function refresh(){
    showLimits()
    let current=entry(), ready=Season.record(current,today())
    const verified=$('identity').checked
    const history=historyWithoutCurrent()
    chooseBefore(history,current,ready)
    const overlap=overlappingRun()
    const result=overlap?{now:Season.measure(current),state:'duplicate',cue:'distinct',match:overlap}:
      Season.assess(history.days,current,verified&&$('comparable').checked,
        $('thirdConfirm').checked?$('thirdConfirm').dataset.clip:null)
    overlapPictures(overlap)
    const retesting=!!result.retest
    const awaitingOrder=retesting&&!$('comparable').checked
    if(previousPractice(result,ready&&!current.replayOnly,current))return refresh()
    txt('comparableText',retesting?
      L('我确认选中的录像拍在练习前，本次拍在练习后。同一个人、不同趟，场地、拍摄方向和速度可比。','The selected run came before practice and this one after. Same skier, separate runs, comparable terrain, camera direction and speed.'):
      L('同一人、不同趟。两段拍到了相近坡段，弯形、机位和片速可比。','Same skier, different runs. The slope sections, turns, camera views and playback speeds are comparable.'))
    const m=result.now, duplicate=result.state==='duplicate'
    const similar=duplicate&&result.match?.clip!==current.clip
    if(similar){
      current=entry(true)
      ready=Season.record(current,today())
    }
    const archive=!!current.replayOnly
    const tiltHold=tilted&&!archive&&!saved
    const replayOnly=archive
    const earlier=Season.previousSetup(history.days,current,today())
    $('sessionFields').hidden=archive
    if(duplicate){$('retestBox').hidden=true;chosenBefore=''}
    // Editing a reference day must not orphan an already logged comparison.
    const detached=localCopy&&history.days.some(day=>day.retestOf===current.clip)&&
      !Season.validLinks([...history.days,current])
    $('archiveChoice').hidden=similar||noTiming
    txt('conditionsHeading',similar?L('这两段像是同一趟滑行','These clips look like the same run'):
      noTiming?L('留下录像，方便下次回看','Keep this video for later'):
      L('这趟在哪种条件下拍的？','How was this run filmed?'))
    txt('seasonGuide',similar?L('和 '+result.match.date+' 的录像相似。填日期就能保留回放，这趟不计入进度。',
      'Similar to '+result.match.date+'. Enter the date to save for replay only. This run stays out of comparisons.'):
      noTiming?L('没有可计时的完整弯。填拍摄日期即可保留这趟。','No complete timed turns. Enter the recording date to keep this replay.'):
      connected?L('按拍摄当天的情况填写。记不清也可以只存回放。','Use conditions from that day. If unsure, save for replay only.'):
      L('第一次用，直接填下面的拍摄条件。已有记录时，先导入上次导出的文件。','Use the actual recording conditions. For later runs, load your latest season file first.'))
    $('useLastBox').hidden=archive||!earlier||!!localCopy||!!d.synthetic
    if(earlier){
      txt('useLast',L('沿用 '+earlier.date+' 的拍摄条件','Reuse settings from '+earlier.date))
      txt('lastSettings',formatSetup(earlier))
      $('useLast').onclick=()=>{
        for(const key of ['task','pitch','snow','view'])$(key).value=earlier[key]
        invalidate()
        txt('journalNotice',L('已填入上次的拍摄条件。请改动有变化的选项。','Previous conditions filled in. Update anything that changed.'))
      }
    }
    const pending=ts.filter(t=>t.state==='candidate'&&!chosen.has(t))
    const excluded=full.filter(t=>!chosen.has(t))
    // Preserve the drill that the user actually saved. Recomputing it
    // from a later archive can silently replace it with a request to verify.
    const savedCue=localCopy?.drill&&verified&&!archive&&!duplicate&&
      !changes(current,localCopy).length?localCopy.drill:''
    const k=savedCue&&!savedCue.startsWith('hand')?savedCue:duplicate?'distinct':archive?'reshoot':!verified&&ts.length?'review':
      !ready?Season.assess([],current,false).cue:result.cue
    offeredDrill=verified&&ready&&!archive&&!duplicate?k:''
    const hands=handView.present(ts.filter(t=>chosen.has(t)),current,result,
      verified&&!archive&&!duplicate,loading||pendingSave,savedCue)
    if(hands)offeredDrill=hands.cue
    const [title,action]=hands?[hands.title,hands.action]:cueText(k,m)
    const response=question&&sameAnswer(question,answerFor)&&current.practice!=='new'&&
      verified&&!archive&&!duplicate&&Season.topic(question[1])
    const otherGoal=response&&(response==='hands')!==!!hands
    $('followDrill').hidden=!otherGoal||loading||pendingSave
    if(otherGoal){
      txt('followDrill',response==='hands'?L('继续核对这趟的双手位置','Continue the hand check'):
        L('继续看这趟的转弯节奏','Continue the rhythm check'))
      $('followDrill').onclick=()=>{
        switchTab('plan')
        const target=$(response==='hands'?'goalHands':'goalTiming')
        target.click()
        target.focus({preventScroll:true})
      }
    }
    const unchecked=pending.filter(t=>!dismissed.has(t))
    // When a side is short, check that side first. Never ask again after
    // the skier has skipped it, or treat a review as automatic consent.
    const usefulGap=Season.reviewGap(unchecked,m)
    // Keep a path to review when no complete turn has been selected.
    const firstGap=usefulGap||(!current.turns.length?unchecked[0]:null)
    const offerGap=usefulGap&&k==='reshoot'&&verified&&!hands&&!saved&&!archive&&!duplicate&&!loading&&!pendingSave
    const complete=current.turns.length
    const sample=d.synthetic&&!book.days.length
    const waiting=!verified&&(complete>0||!!firstGap)&&!archive
    $('nextRun').classList.toggle('first-look',(waiting||noTiming)&&!tiltHold)
    const proof=d.focus?L('我确认这段拍的是本人，原速、镜头基本水平，弯的起止清楚。','I checked my turns in this section. Clear boundaries, normal speed and a level camera.'):
      L('我确认跟对了人，录像是原速、镜头基本水平，所选弯的起止清楚。','I checked the skier and turn boundaries. The video is at normal speed with a level camera.')
    txt('identityText',proof)
    const tiltNotice=tiltHold?L('你在 '+seconds(tilted.frame)+' 标的参照偏了约 '+tilted.angle+'°，超出 3° 检查范围。选「只存回放」保留录像。',
      'Your reference at '+seconds(tilted.frame)+' is about '+tilted.angle+'° from vertical, outside the 3° check. Keep a replay only.'):''
    const tiltTitle=L('先确认镜头是否水平','Check the camera tilt first')
    const undoMark=L('点错了，撤销参照','Wrong reference? Undo mark')
    $('tiltWarning').hidden=!tiltHold
    txt('tiltAlert',tiltNotice)
    txt('clearTilt',undoMark)
    $('identity').closest('label').hidden=!!tiltHold||archive
    $('verifyTitle').hidden=!!tiltHold||archive
    $('goEvidence').hidden=!!tiltHold||archive
    txt('checkHereLabel',proof)
    $('checkHere').checked=verified
    $('tryDemo').hidden=!sample
    if(d.synthetic){
      txt('seasonGuide',sample?L('没有自己的视频？加载两条演示记录，跟着第三次滑行试一遍。','Load two sample logs to compare three simulated runs.'):L('你在看一份示例。修改雪面、坡度或上次的练习，看看建议会怎样变。','You are viewing an example. Change the conditions or previous practice to try a different recommendation.'))
      $('useToday').hidden=true
    }
    $('quickCheck').hidden=!!tiltHold||!!sample||archive||!complete||(!verified&&!!firstGap)
    $('nextRun').querySelector('[data-level]').hidden=$('quickCheck').hidden||verified
    $('checkTiltForLog').hidden=archive||!!d.synthetic||!!tiltHold
    $('checkHere').disabled=$('justReplay').disabled=$('useLast').disabled=loading||pendingSave
    if(noTiming||similar)$('justReplay').disabled=true
    const gapPrompt=firstGap && !verified&&!archive
    openingTurn=gapPrompt?firstGap:null
    txt('nextTag',waiting||noTiming?L('先看这里','Start here'):L('下一趟','Next run'))
    txt('evidenceCount',L('已选 '+complete+' / '+ts.length+' 段',complete+' of '+ts.length+' selected'))
    const range=limits?(limits.start/30).toFixed(2)+'–'+seconds(limits.end):''
    const scope=!range?'':d.focus?L('仅分析 '+range+'。','Only '+range+' used. '):
      L('读数在 '+range+'内。','Readings within '+range+'. ')
    if(d.focus&&!sample&&(waiting||noTiming))txt('whichSection',L('为什么只分析这一段？','Why only this section?'))
    const split=gapPrompt&&manyGaps(firstGap)
    const stopped=gapPrompt&&includesHold(firstGap.a,firstGap.b)
    txt('objective',noTiming?L('这段没有可计时的完整弯','No complete turns to time'):
      gapPrompt&&!complete?L('先看这个弯是否完整','Check for a complete turn'):
      waiting?L(complete+' 个弯可以计时',complete+(complete===1?' turn is timed':' turns are timed')):title)
    txt('nextInstruction',noTiming&&limits?
     scope+L('请补拍连续的完整弯。','Film a continuous set of turns.'):
     sample?L('试试对比三次滑行，看看下次练习怎么变。','Compare three runs and see how the next drill changes.'):
     split?scope+L(id(firstGap)+' 有 '+firstGap.gaps.length+' 处看不清。先看完整弯。',id(firstGap)+' has '+firstGap.gaps.length+' gaps. Check the full turn.'):
     stopped?scope+L('画面几乎不动。拿不准就跳过。','Nearly still. Skip if unsure.'):
     gapPrompt?scope+L(id(firstGap)+' 有 '+sec(firstGap.gap/30)+' 看不清。慢放确认，拿不准就跳过。',id(firstGap)+' is unclear for '+sec(firstGap.gap/30)+'. Replay it slowly. Skip if unsure.'):
     waiting&&range?scope+L('请核对人物和转弯。','Check the skier and turns.'):
     waiting?L('点「'+startLabel()+'」核对人物和转弯。勾选后就能看练习。','Use “'+startLabel()+'” to check tracking and turns. Confirm below for a drill.'):action)
    const examples=$('examples')
    examples.replaceChildren()
    const clips=practiceClips(chosen)
    for(const [i,t] of ts.entries()){
      const status=$('turns').children[i]?.querySelector('em')
      if(!status)continue
      if(confirmed.has(t))status.textContent=L('已确认','Reviewed')
      else if(dismissed.has(t))status.textContent=L('已跳过','Skipped')
      else if(!chosen.has(t)&&t.full)status.textContent=L('已排除','Excluded')
      else if(t.full)status.textContent=t.side<0?L('画面左倾','Lean left'):L('画面右倾','Lean right')
      else status.textContent=reason(t)
    }
    if(!waiting)for(const t of clips)if(t){
      button(examples,id(t)+' · '+replayTime(t),()=>playEvidence(t,false))
    }
    txt('criterion',sample||waiting||noTiming?'':pending.length?L(pending.map(id).join('、')+' 暂未计时。','Excluded until checked: '+pending.map(id).join(', ')):
      L('下次沿用相同弯形和机位，每侧至少保留两个完整弯。','Retest with two or more turns per side, the same task and camera.'))
    txt('reviewQuality',gapPrompt?L('核对'+id(firstGap),'Check '+id(firstGap)):L('核对弯次','Inspect turns'))
    txt('goSeason',noTiming?L('看下次怎么拍','See filming tips'):sample?L('对比三次滑行','Compare three runs'):k==='verify'?L('先核对两趟录像','Check both runs'):verified?(['reshoot','level','distinct'].includes(k)?L('看下次怎么拍','See filming tips'):L('看下一趟练习','See next run')):L('记录这趟','Log this run'))
    $('goSeason').onclick=()=>{
      if(sample){switchTab('season');$('tryDemo').click()}
      else switchTab(noTiming||(verified&&k!=='verify')?'plan':'season')
    }
    $('reviewQuality').onclick=()=>gapPrompt?checkGap(firstGap):openReview()
    const checkFirst=(gapPrompt||waiting&&!sample)&&!tiltHold
    const primary=$(checkFirst?'reviewQuality':'goSeason')
    const secondary=$(checkFirst?'goSeason':'reviewQuality')
    primary.className='action'
    secondary.className='link'
    if(primary.nextElementSibling!==secondary)secondary.before(primary)
    $('goSeason').hidden=false
    $('reviewQuality').hidden=noTiming||!ts.length
    $('comparableCheck').hidden=!history.days.length||duplicate||!ready||!verified||archive||
      !['verify','pace','smaller','larger','repeated','unclear'].includes(result.state)
    if(tiltHold){
      txt('objective',tiltTitle)
      txt('nextInstruction',tiltNotice)
      txt('criterion','')
      txt('goSeason',L('改为只存回放','Use replay only'))
      $('goSeason').className='action'
      $('goSeason').onclick=()=>{
        if($('justReplay').disabled)return
        $('justReplay').click()
        switchTab('season')
        $('runDate').focus()
      }
      txt('reviewQuality',undoMark)
      $('reviewQuality').className='link'
      $('reviewQuality').onclick=undoTilt
    }
    const bars=$('sideBars')
    bars.replaceChildren()
    const maximum=Math.max(m.left.mean,m.right.mean,1)
    for(const [name,side] of [[L('画面左倾','Lean left'),m.left],[L('画面右倾','Lean right'),m.right]]){
      const row=document.createElement('div'), counts=document.createElement('span')
      const track=document.createElement('div'),mark=document.createElement('b'),value=document.createElement('output')
      counts.textContent=name+' × '+side.n
      track.className='barTrack'
      mark.style.width=100*(side.mean||0)/maximum+'%'
      track.append(mark)
      value.textContent=side.mean===null?L('缺 '+(2-side.n)+' 弯','Need '+(2-side.n)):seconds(side.mean)
      row.append(counts,track,value);bars.append(row)
    }
    const recalled=savedCue&&offeredDrill===savedCue
    txt('planLabel',recalled?L('当时保存的建议 · ','Saved suggestion · ')+localCopy.date:L('这次只做一件事','One thing to try'))
    if(!recalled&&response&&!otherGoal&&result.previous&&result.state!=='pace'){
      const answer=options.practice.find(row=>row[0]===current.practice)?.[1+Number(en)]
      txt('planLabel',L('上次的练习 · ','Previous drill · ')+answer)
    }
    txt('planObjective',offerGap?timingSummary(m,L)[1]:title)
    txt('planText',offerGap&&manyGaps(usefulGap)?L(id(usefulGap)+' 有 '+usefulGap.gaps.length+' 处看不清。先看完整弯，拿不准就跳过。',
      id(usefulGap)+' has '+usefulGap.gaps.length+' gaps. Replay the entire turn. Skip if unsure.'):offerGap?L(id(usefulGap)+' 有 '+seconds(usefulGap.gap)+' 看不清。先慢放核对。只要不确定就跳过，下次重新拍。',
      id(usefulGap)+' has a '+seconds(usefulGap.gap)+' gap. Watch it slowly. If unsure, skip it and film another run.'):action)
    txt('planWhy',archive?stateLabel('archive'):duplicate?stateLabel('duplicate'):!complete?L('目前没有选中的完整弯。','No complete turn is selected.'):
        (verified?'':L('待核对 · ','Not yet verified · '))+(offerGap?timingSummary(m,L)[0]:sideSummary(m)))
    txt('planCaution',!verified||archive||duplicate||m.gap===null||m.longer||hands?'':m.unstable?
        L('镜头角度稍变，计时就可能不稳。先核对机位。','The timing is sensitive to camera tilt. Check the camera angle first.'):
        L('换一个弯或稍调起止位置，就可能分不清哪侧更久。先按平常节奏滑。','A different turn or a small change to its boundaries could change which side is longer. Keep your usual rhythm.'))
    txt('planSourceTitle',L('看这次的录像','Check this recording'))
    showPracticeClips(clips,t=>playEvidence(t,true))
    txt('planEvidenceNote',!clips.length?'':m.gap===null?L('点画面半速回放。左右按画面里的身体倾向分。','Select a frame for half speed. Left and right follow the lean on screen.'):L('点画面半速回放。每侧选出用时最接近该侧平均值的一弯。','Select a frame for a half-speed replay. Each example is closest to its side’s mean duration.'))
    const needsVideo=hands?hands.shot:['reshoot','level','distinct'].includes(k)
    const inspectRhythm=k==='checkRhythm'&&!hands
    const inspectPair=inspectRhythm||hands?.cue==='handInspect'
    const reviewFirst=inspectPair||offerGap
    const needsReview=k==='review'&&ts.length
    const baseline=result.state==='baseline'||!ready
    txt('testHead',needsReview?L('看完怎么做','After watching'):L('下次怎么检查','How to check next time'))
    txt('planTest',needsReview?L('有误的弯，在「核对弯次」中取消勾选。其余的弯核对无误后，勾选回放页的确认框。','Uncheck any errors under Inspect turns. When the remaining turns look right, tick the confirmation on Replay.'):
        needsVideo?L('同一个人、同样机位、原速新录像。左右方向至少各有两个完整弯。','Use a new run at normal speed with the same skier and camera. Keep at least two turns each way.'):
        k==='verify'?L('回到本次记录，核对两次录像的拍摄条件。条件不同，分开记录。','Review the two recordings in the run log. Keep different conditions separate.'):
        baseline?L('练后用相同机位再拍一趟。左右至少各留两个完整弯。记录时选中练习前的录像，再看左右用时差有没有变化。','Film another run from the same angle with two turns each way. For a same-day check, select the earlier recording in the run log. Compare the timing gaps.'):
        L('下次在同一段坡上拍同样的弯。每侧至少保留两个完整弯，再看两侧平均用时差的变化。','Repeat this task on the same pitch. Keep at least two turns each way and check the gap between their mean durations.'))
    if(hands)txt('planTest',hands.test)
    if(reviewFirst&&!recalled)txt('planLabel',L('先核对证据','Check the evidence'))
    if(inspectPair){
      txt('planTest',inspectRhythm?
        L('如果两次录像的弯形和机位相近，再换一天复拍。看同一侧是否仍然用时更长。','If the turns and viewpoints match, film again on a different day. Check whether the same side still takes longer.'):
        L('下次按原来的方向拍清双手，选相同数量的左右弯，再看定格画面。','Film both hands from the same direction on another run. Compare frames with the same number of turns on each side.'))
    }
    txt('planAction',needsVideo?L('看怎样拍摄','Filming tips'):L('查看本次记录','Review run log'))
    if(needsVideo){
      $('planAction').dataset.guide='film'
      $('planAction').onclick=null
    }else{
      delete $('planAction').dataset.guide
      $('planAction').onclick=()=>switchTab('season')
    }
    // If a skier opens Next run first, take them straight to the missing
    // evidence. Never send a skipped turn back through the same prompt.
    if(needsReview){
      const next=$('planAction')
      delete next.dataset.guide
      if(sample){
        txt('planObjective',L('看看练习后有什么变化','See what changed after practice'))
        txt('planText',L('加载前两次示例，和眼前这趟对比。示例不会进入你的雪季记录。','Load two earlier examples to compare with this run. Your season stays separate.'))
        txt('testHead',L('试试看','Try this'))
        txt('planTest',L('换一个上次练习的感受，再回来看看建议怎么变。','Change the feedback on the last drill, then return here to see the next suggestion.'))
        txt('planAction',L('对比三次滑行','Compare three runs'))
        next.onclick=()=>$('goSeason').click()
      }else if(gapPrompt){
        txt('planObjective',L('先看看'+id(firstGap)+'是否完整','Check whether '+id(firstGap)+' is complete'))
        txt('planText',split?L(firstGap.gaps.length+' 处看不清，共 '+missingTime(firstGap)+'。慢放整个弯，看动作是否连续。',
          firstGap.gaps.length+' gaps, '+missingTime(firstGap)+' in total. Watch the full turn for breaks.'):stopped?L('有一段画面几乎不动。慢放看看前后是不是同一个人在转弯。','The picture barely moves. Check that the same skier continues the turn.'):
          L('有 '+seconds(firstGap.gap)+' 看不清。慢放看看前后是不是同一个人在转同一个弯。','There is a '+seconds(firstGap.gap)+' gap. Watch both sides for one complete turn by the same skier.'))
        txt('planTest',L('只有确认完整才计入。拿不准就点「看不清，跳过」，其余弯不受影响。','Include it only if the turn is complete. Choose “Unsure · skip” to leave it out and keep the other turns.'))
        txt('planAction',L('慢放核对'+id(firstGap),'Check '+id(firstGap)+' in slow motion'))
        next.onclick=()=>checkGap(firstGap)
      }else if(complete){
        txt('planAction',startLabel())
        next.onclick=()=>fullReplay()
      }else{
        txt('planObjective',L('还没有选中完整弯','No complete turns selected'))
        txt('planText',L('可以重新选择看得清楚的弯。','Select a complete turn you can see clearly.'))
        txt('planTest',L('都看不清就换一段录像，或在「记录与对比」只存回放。','If none are clear, try a different recording or keep a replay only under Log & compare.'))
        txt('planAction',L('核对弯次','Inspect turns'))
        next.onclick=()=>openReview()
      }
    }
    const conditions=ready?[current.date,archive?'':formatSetup(current)].filter(Boolean).join(' · '):''
    if(hands){
      if(!hands.complete)txt('planAction',L('回到记录页','Back to run log'))
      offerPracticeCard({...hands,test:$('planTest').textContent,meta:conditions,date:ready?current.date:''},hands.complete)
    }else offerPracticeCard({title,action,clips,meta:conditions,date:ready?current.date:'',
      evidence:archive?[stateLabel('archive')]:duplicate?[stateLabel('duplicate')]:!complete?[L('没有选中的完整弯','No complete turn selected')]:timingSummary(m,L),
      test:$('planTest').textContent,shot:needsVideo},!needsReview&&k!=='verify'&&(needsVideo||verified))
    const canReplay=verified&&complete&&!archive&&!duplicate&&k!=='verify'&&(!hands||hands.complete)&&!loading&&!pendingSave
    const compare=ready&&connected&&!blocked&&revision&&result.series&&$('comparable').checked
    pocket.offer(canReplay?{current,title,action,clips,revision,date:ready?current.date:'',previous:compare?result.previous:null}:null)
    // Offer playback before explaining what to do after watching.
    // Move the actual controls so reading and keyboard order agree.
    const beforeActions=$(needsReview&&!tiltHold?'planText':'planTest')
    if(beforeActions.nextElementSibling!==$('cardActions'))beforeActions.after($('cardActions'))
    const nextAction=$('planAction'),card=$('saveCard'),oldHand=$('priorHandFrame')
    oldHand.hidden=true
    oldHand.removeAttribute('href')
    nextAction.hidden=false
    card.className=reviewFirst?'link':'action'
    if(reviewFirst){
      // Lead with the evidence the instruction asks the skier to check.
      if(nextAction.previousElementSibling===card)nextAction.after(card)
      nextAction.className='action'
      txt('cardNote',L('练习卡可离线查看，卡片中不含视频。','The practice card works offline and contains no video.'))
      if(offerGap){
        delete nextAction.dataset.guide
        txt('planAction',L('慢放核对'+id(usefulGap),'Check '+id(usefulGap)+' in slow motion'))
        nextAction.onclick=()=>checkGap(usefulGap)
        txt('cardNote',L('拿不准时可以跳过，保存拍摄卡留作下次参考。','You can skip this turn and save the filming card for next time.'))
      }else if(inspectRhythm&&!$('phoneCompare').hidden){
        txt('planAction',m.longer===1?L('同步回看两趟的右倾弯','Replay both right leans'):
          m.longer===-1?L('同步回看两趟的左倾弯','Replay both left leans'):
          L('同步回看两次滑行','Replay the two runs together'))
        nextAction.onclick=()=>pocket.compare(m.longer)
        $('phoneReplay').hidden=true
      }else if(!inspectRhythm&&connected&&hands.earlier){
        const prior=hands.earlier,side=hands.clips[0]?.side
        const marked=new Map(prior.hands)
        const matching=prior.turns.filter(t=>t.side===side)
        const example=matching.find(t=>marked.get(t.num)==='near')||matching[0]||prior.turns[0]
        oldHand.href='saved-'+prior.clip+'.html#frame='+example.p+(en?'&lang=en':'')
        txt('priorHandFrame',L('看上次第 '+example.num+' 弯的手位 ↗','Check hands in prior turn '+example.num+' ↗'))
        oldHand.hidden=false
        nextAction.hidden=true
      }
    }else if(card.previousElementSibling===nextAction)nextAction.before(card)
    txt('resultTitle',archive&&!duplicate?stateLabel('archive'):duplicate?(similar?stateLabel('duplicate'):L('这段视频已在记录中','This video is already in your log')):!verified?L('先核对视频证据','Check the video first'):
      !ready?L('填写拍摄日期和条件','Enter date and conditions'):(retesting?L('同日复测 · ','Same-day check · '):'')+stateLabel(result.state))
    if(verified&&ready&&result.earlier){
      const baseDate=result.earlier.date
      txt('resultTitle',L('两次用时差都比 '+baseDate+' 小','Both gaps are smaller than on '+baseDate))
    }
    if(tiltHold){
      txt('resultTitle',tiltTitle)
      txt('planObjective',tiltTitle)
      txt('planText',tiltNotice)
      txt('planTest',L('下次保持镜头水平，固定机位再拍。','Next time keep the camera level and use a fixed viewpoint.'))
      txt('planAction',L('查看参照和回放选项','Review tilt and replay options'))
      nextAction.onclick=()=>switchTab('review')
    }
    $('sideBars').hidden=archive
    txt('daySummary',archive?L('保留视频和时间点。这趟不影响后续建议。','Keep the video and timestamps out of future comparisons.'):timingSummary(m,L)[1])
    showComparisons(result,ready&&verified&&!archive)
    spreadReview(verified&&!archive&&!duplicate)
    txt('assignment',title+' · '+action)
    txt('measureNote',L('每侧至少两个弯。人工确认 ','At least two turns per side. Reviewed ')+confirmed.size+L(' 个，手动排除 ',' · Manually excluded ')+excluded.length+
      L(' 个。仅比较用时，不能说明练习造成了变化。',' · Timing alone cannot establish a training effect.'))
    $('loadMac').hidden=!onMac
    const canCorrect=!!(connected&&localCopy&&revision&&(!writable||savedHere))
    const edits=changes(current,localCopy)
    if(changedGoal(current))edits.push(offeredDrill.startsWith('hand')?
      L('练习改为双手位置','Switch to hand position'):L('练习改为转弯节奏','Switch to timing'))
    const editing=canCorrect&&edits.length>0
    $('correctionNote').hidden=$('updateMac').hidden=$('cancelUpdate').hidden=!editing
    if(editing)txt('correctionNote',L('尚未保存 · ','Unsaved changes · ')+edits.join(' / '))
    $('undoUpdate').hidden=!canCorrect||!previousCopy||editing
    $('undoUpdate').disabled=$('cancelUpdate').disabled=pendingSave||blocked||loading
    $('openOriginal').hidden=!connected||!saved||canCorrect
    $('openOriginal').href='saved-'+d.clip+'.html#frame=0'+(en?'&lang=en':'')
    txt('openOriginal',L('打开已保存的原记录','Open the saved run'))
    $('saveMac').hidden=!writable||!connected||editing
    const allow=!detached&&!loading&&!pendingSave&&ready&&(verified||archive)&&(!duplicate||similar)&&history.days.length<366
    $('updateMac').disabled=!editing||blocked||pendingSave||!allow||awaitingOrder
    txt('updateMac',pendingSave?L('正在更新…','Updating…'):L('更新这趟记录','Update this run'))
    txt('cancelUpdate',L('放弃修改','Discard changes'))
    txt('undoUpdate',L('撤销刚才的更新','Undo last update'))
    $('saveMac').disabled=saved||blocked||pendingSave||!allow||awaitingOrder
    txt('saveMac',saved?L('已在本机保存','Saved locally'):pendingSave?L('正在保存…','Saving…'):
        replayOnly?L('仅保存回放','Save for replay only'):L('保存到本机','Save on this Mac'))
    $('saveBook').disabled=!allow||awaitingOrder
    txt('saveBook',replayOnly?L('导出记录，标为仅回看','Export as replay only'):L('导出雪季记录','Export season log'))
    $('saveBook').className=editing||writable&&connected&&!saved&&!blocked?'':'action'
    $('loadMac').className=!connected&&!book.days.length?'action':''
    const matchNote=overlap?L('录像有重叠。只留回放，另拍一趟再比较。','Overlapping footage. Keep this replay and film a new run to compare.'):similar?L('与 '+result.match.date+' 的录像相似。保留回放时，这一趟不参与进度比较。','Similar to '+result.match.date+'. Saving keeps this replay out of progress comparisons.'):
      L('这段原片已经保存。请用另一趟滑行。','This original is already saved. Choose a new run.')
    const confirm=$('showBefore')
    confirm.hidden=!awaitingOrder
    const field=$('comparableCheck').hidden?'beforeRun':'comparable'
    txt('showBefore',field==='comparable'?L('去核对这两趟','Check these two runs'):L('查看练习前的录像选择','Review the before run'))
    confirm.onclick=()=>{
      const node=$(field)
      const section=node.closest('details')
      if(section)section.open=true
      node.focus({preventScroll:true})
      node.scrollIntoView({block:'center'})
    }
    txt('saveHint',awaitingOrder?L('请核对两趟录像的先后和拍摄条件。也可取消练习前录像的选择。','Confirm the recording order and conditions or clear the before run.'):
      !current.turns.length&&!archive?L('至少选一个有证据的弯。','Select a supported turn.'):
      !Season.dateOK(current.date,today())?L('选择录像实际拍摄的日期。','Choose the recording date.'):
      !ready?L('填好拍摄条件。不确定时，可以只存回放。','Fill in conditions, or keep just a replay if unsure.'):
      !verified&&!archive?L('请先核对人物和每个弯的起止时间。','Check the skier and boundaries first.'):
      detached?L('另一趟用这段录像做练习前对照。请恢复原日期、条件和选弯，或重新载入本机记录。','A later run uses this one for a same-day check. Restore the date, settings and turns or reload local records.'):
      awaitingOrder?L('请核对拍摄顺序并勾选确认。也可以取消选择练习前录像。','Confirm the order of the two runs, or clear the before run.'):
      duplicate?matchNote:history.days.length>=366?L('本档已满。请保留原档并另开新档。','Log full. Keep the file and start a fresh log.'):
      editing?L('更新只修改这一趟，保留原视频。导出只会下载副本。','Updating changes this run and keeps the video. Export downloads a copy only.'):
      canCorrect?L('已保存。填错了？改好日期、条件或选弯后，点「更新这趟记录」。','Saved. To correct a date, setting or turn, edit it, then choose Update this run.'):
      localCopy?L('已在本机保存。打开原记录可修改，导出仅下载副本。','Saved. Open the original to edit it. Export downloads a copy only.'):
      writable&&connected&&!blocked?L('本机保存后可从「我的雪季」回看。导出文件可用于备份。','Reopen from My season after saving. Export a copy for backup.'):
      L('将下载包含本次在内的 ','Download ')+(history.days.length+1)+L(' 条记录。',' records including this run.'))
    $('goEvidence').disabled=!ts.length
    $('reviewQuality').disabled=!ts.length
  }
  async function connectMac(){
    const showPlan=resumePractice
    resumePractice=false
    if(pendingSave||loading)return
    setLoading(true)
    loadingHint=setTimeout(()=>{
      txt('checkingRecord',L('正在本机核对之前的录像，可以继续看回放。','Checking earlier videos on this Mac. You can keep watching.'))
      $('checkingRecord').hidden=false
    },450)
    try{
      const response=await fetch('season-for/'+reportName,{cache:'no-store'})
      if(!response.ok)throw Error()
      const {schema,days,unreadable,revision:stamp,overlap}=await response.json()
      const candidate={schema,days}
      if(!await Season.validate(candidate,today()))throw Error()
      book=candidate
      revision=stamp||''
      footage=overlap||null
      previousCopy=null
      connected=true
      blocked=unreadable>0
      const self=book.days.find(row=>row.clip===d.clip)
      saved=!!self
      localCopy=null
      chosenBefore=''
      if(saved)restore(self)
      $('timelineBox').open=saved
      timeline()
      invalidate()
      if(localCopy?.retestOf&&chosenBefore===localCopy.retestOf){
        $('comparable').checked=true
        refresh()
      }
      if(showPlan&&localCopy?.drill&&page==='review'&&v.paused&&document.activeElement===document.body)
        switchTab('plan')
      if(blocked)txt('journalNotice',L('部分本机记录无法读取，已暂停写入。','Unreadable records found. Local writes paused.'))
      else if(localCopy)txt('journalNotice',L('已恢复 '+self.date+' 的条件和选弯。','Restored the selected turns and settings from '+self.date+'.'))
      else if(!days.length)txt('journalNotice',L('本机还没有雪季记录。核对后可保存第一趟。','No local records yet. Review the clip and save your first run.'))
    }catch{
      txt('journalNotice',L('未载入本机记录。请检查启动窗口，或使用离线 JSON。','Local history unavailable. Check the launcher or use offline JSON.'))
    }finally{
      clearTimeout(loadingHint)
      $('checkingRecord').hidden=true
      setLoading(false)
    }
  }

  async function saveMac(correct=false,undo=false){
    if(!connected||saved!==correct||blocked||loading||pendingSave)return
    if(correct&&(!localCopy||!revision||writable&&!savedHere))return
    if(!undo&&chosenBefore&&!$('comparable').checked)return
    const day=undo?previousCopy:recordForSave()
    if(!day||!Season.record(day,today())||!undo&&!$('identity').checked&&!day.replayOnly)return
    if(!correct&&book.days.some(row=>row.clip===day.clip))return
    const keepComparison=!undo&&$('comparable').checked
    const fields={date:day.date,ids:day.turns.map(t=>t.num),
      confirmed:day.turns.filter(t=>t.reviewed).map(t=>t.num),
      verified:undo?!day.replayOnly:$('identity').checked,revision:revision||book.days.length}
    if(day.replayOnly)fields.replayOnly=true
    for(const key of Object.keys(options))fields[key]=day[key]
    if(!day.replayOnly){
      if(day.hands)fields.hands=day.hands
      if(day.feedbackFor)fields.feedbackFor=day.feedbackFor
      if(day.drill)fields.drill=day.drill
      if(day.retestOf)fields.retestOf=day.retestOf
    }
    pendingSave=true
    setLoading(false)
    try{
      const response=await fetch((correct?'correct/':'season/')+reportName,{
        method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(fields)
      })
      if(response.status===409){
        pendingSave=false
        await connectMac()
        txt('journalNotice',L('已有类似视频或另一窗口改动过记录。未写入，请核对最新记录。','The history changed or a similar video already exists. Nothing written. Check the latest log.'))
        return
      }
      if(!response.ok)throw Error()
      const result=await response.json()
      if(!Season.record(result,today())||result.clip!==day.clip||changes(result,day).length||
        result.drill!==day.drill||result.retestOf!==day.retestOf)throw Error()
      book=Season.append(book,result,today(),localCopy)
      revision=response.headers.get('X-Season-Revision')||''
      previousCopy=correct&&!undo?localCopy:null
      saved=savedHere=true
      resetToSaved(result)
      if(keepComparison&&!result.replayOnly)$('comparable').checked=true
      timeline()
      txt('journalNotice',undo?L('已撤销更新，恢复了上一版记录。','Update undone. Previous record restored.'):
        correct?L('这趟记录已更新，雪季总趟数保持不变。','Run updated. The total number of runs is unchanged.'):
        L('已保存到本机。下次从启动页「我的雪季」打开。','Saved on this Mac. Reopen from My season in the launcher.'))
    }catch{
      blocked=true
      refresh()
      txt('journalNotice',L('保存结果未确认。请重新载入本机记录核对，也可导出 JSON。','Save not confirmed. Reload local records to verify, or export JSON.'))
    }finally{pendingSave=false;setLoading(false)}
  }
  $('loadMac').onclick=connectMac
  $('saveMac').onclick=()=>saveMac()
  $('updateMac').onclick=()=>saveMac(true)
  $('undoUpdate').onclick=()=>saveMac(true,true)
  $('cancelUpdate').onclick=()=>resetToSaved(localCopy)
  $('goEvidence').onclick=()=>openReview()
  $('useToday').onclick=()=>{$('runDate').value=today();invalidate()}
  $('checkHere').onchange=()=>{$('identity').checked=$('checkHere').checked;invalidate()}
  $('justReplay').onchange=()=>{
    $('identity').checked=false
    invalidate()
  }
  $('backEvidence').onclick=()=>{
    if(!fromPractice)return openReview(backTo)
    const dest=fromPractice.page
    switchTab(dest)
    if(dest==='season'){
      $('measureMethod').open=true
      $('measureMethod').scrollIntoView({block:'start'})
      $('measureMethod').querySelector('summary').focus({preventScroll:true})
    }
  }
  $('bounds').onclick=()=>$('bounds').select()
  for(const key of ['runDate','identity',...Object.keys(options)])$(key).onchange=invalidate
  $('practice').onchange=()=>{
    answerFor=$('practice').value==='new'?null:question
    txt('journalNotice','')
    refresh()
  }
  $('comparable').onchange=()=>{clearThird();refresh()}
  $('thirdConfirm').onchange=refresh
  $('beforeRun').onchange=()=>{
    chosenBefore=$('beforeRun').value
    clearAnswer()
    invalidate()
  }
  $('loadBook').onclick=()=>$('journalFile').click()
  $('journalFile').onchange=async e=>{
    const file=e.target.files[0]
    if(!file)return
    e.target.value=''
    if(loading||pendingSave)return
    setLoading(true)
    try{
      if(file.size>4*1024*1024)throw Error()
      const candidate=JSON.parse(await file.text())
      if(!await Season.validate(candidate,today()))throw Error()
      connected=saved=blocked=false;footage=localCopy=previousCopy=null;chosenBefore=revision='';clearAnswer()
      book=candidate
      $('timelineBox').open=true
      timeline()
      invalidate()
    }catch{
      txt('journalNotice',L('未载入。请选择本功能导出的雪季 JSON。旧版单日摘要请在双片报告中查看。原记录未变。','Not loaded. Choose a season JSON from this tool. Open legacy day summaries in a comparison report. Your current records are unchanged.'))
    }finally{setLoading(false)}
  }
  $('clearBook').onclick=()=>{
    connected=saved=blocked=false;footage=localCopy=previousCopy=null;chosenBefore=revision='';clearAnswer()
    book=empty()
    timeline()
    invalidate()
  }
  $('saveBook').onclick=()=>{
    try{
      const day=recordForSave()
      if(!$('identity').checked&&!day.replayOnly)throw Error()
      const updated=Season.append(book,day,today(),localCopy)
      const blob=new Blob([JSON.stringify(updated)],{type:'application/json'})
      if(blob.size>4*1024*1024)throw Error()
      const a=document.createElement('a')
      a.href=URL.createObjectURL(blob)
      a.download=(d.synthetic?'SkiCoach-Demo-':'SkiCoach-Season-')+day.date+'-'+updated.days.length+'.json'
      document.body.append(a)
      a.click()
      a.remove()
      setTimeout(()=>URL.revokeObjectURL(a.href),30000)
      txt('journalNotice',L('已请求下载。保留最新 JSON 和本次 HTML，下次在新报告中载入这份 JSON。','Download requested. Keep this HTML and the newest JSON. Load that JSON in your next report.'))
    }catch{txt('journalNotice',L('无法导出。检查日期、条件和重复记录。','Could not export. Check dates, conditions and duplicate records.'))}
  }
  function language(){
    if(fromPractice)txt('backEvidence',backLabel())
    for(const [key,rows] of Object.entries(options)){
      const value=$(key).value
      txt(key+'Label',pair(rows[0]))
      const items=rows.slice(1).map(([id,a,b])=>new Option(L(a,b),id))
      if(key!=='practice')items.unshift(new Option(L('请选择','Choose'), ''))
      $(key).replaceChildren(...items)
      $(key).value=value||(key==='practice'?'new':'')
    }
    $('runDate').max=today()
    for(const [key,zh,english] of [
      ['goSeason','记录与对比','Log & compare'],['reviewQuality','核对弯次','Inspect turns'],
      ['evidenceHead','核对弯次，选择哪些弯计时','Inspect turns and choose which count'],
      ['evidenceHelp','点「起点」「侧倾最大时」或「终点」回看。取消勾选跟错人或起止时间有误的弯。选择仅影响本次训练记录。','Select Start, Greatest lean or End to check a frame. Uncheck incorrect tracks and boundaries. Changes affect only this training record.'],
      ['boundsLabel','查看转弯起止时间（原片秒数）','Turn start and end times in the original (s)'],
      ['boundsHelp','回到启动页，可以直接在视频上调整起止位置。也能复制这组时间粘贴到「输入或粘贴起止秒数」。','Use the launcher to mark turns directly on screen, or copy this list into Enter or paste times in seconds.'],
      ['useToday','填入今天','Use today'],
      ['archiveText','条件记不清或镜头倾斜时，只存回放','Unsure of conditions or a tilted camera? Keep a replay only'],
      ['journalTitle','记录与对比','Log & compare'],
      ['dateLabel','拍摄日期','Recording date'],['loadBook','导入雪季记录','Import season'],['clearBook','取消本次导入','Unload records'],
      ['identityText','我看过这些弯，确认是同一人、原速录像，起点和终点清楚。','I checked the same skier in selected turns and any loaded history, clear boundaries and original speed.'],
      ['comparableText','同一人、不同趟。两段拍到了相近坡段，弯形、机位和片速可比。','Same skier, different runs. The slope sections, turns, camera views and playback speeds are comparable.'],
      ['saveBook','导出更新的雪季记录','Export updated season'],['goEvidence','回看并修正','Inspect evidence'],
      ['timelineTitle','历史记录与视频时间点','History and video timestamps'],
      ['methodTitle','这些数字能说明什么？','How to read these numbers'],
      ['methodBody','用时差为两侧平均时长之差的绝对值除以较短一侧的均值。按画面倾向分组。只比较任务、坡度、雪面、机位和标弯方式相同的记录。跨日趋势每天只选一趟。先排除已配对的练习前录像，再优先选可用弯多的一趟。同日复测只比较你指定的练习前录像和本次。两侧均时的平均值相差超过 20% 时暂停对比。自动弯把投影侧倾分别偏移 ±1°、±2°、±3° 后重算。原弯无法配对时暂停跨日判断。平均值按原时间计算。检查结果是否稳定时，自动弯时长多留 1 帧误差，手动弯的起止点各允许偏差 0.2 秒。每侧尝试去掉一个弯。范围也涵盖该侧选中弯的最短、最长用时。这不能当作置信区间。星号表示人工确认了有缺口的弯，未补测缺失画面。','Gap = absolute difference in side means divided by the shorter mean. Sides follow screen lean. Match task, pitch, snow, camera and timing method. For a trend, set aside paired before runs. Choose the run with the most timed turns left per date. A same-day check uses only your chosen before run and this one. A change over 20% in the average of the two means blocks comparison. Recompute automatic turns at ±1°, ±2° and ±3° of projected lean. Unmatched turns block change claims. Means use the selected frames. Test automatic durations with one extra frame of error and edited endpoints with ±0.2 seconds each. Leave one turn out on each side. Also include the shortest and longest selected times on that side. This is not a confidence interval. Stars in history indicate reviewed gaps. Missing frames stay unmeasured.'],
      ['privacy','记录含日期、条件、自评、弯次、片段标识，自选的手位标记及简化的侧倾和横向位置序列。也会保留建议和同日对照的编号。不含影像和姓名。','The log includes dates, conditions, feedback, timing, hand checks, clip and drill references and coarse lean and position traces. It contains no video or names.']
    ])txt(key,L(zh,english))
    if(onMac){
      txt('seasonGuide',L('这里会读取本机的雪季记录。填好这次的条件，核对后再保存。','Your local season loads here. Fill in the conditions, then review and save.'))
      txt('loadMac',L('载入本机记录','Load from Mac'))
    }
    if(d.synthetic){
      txt('local',L('合成示例 · 非真实训练','Synthetic demo · Not a real run'))
      txt('seasonGuide',L('以下是虚构的训练记录。点「加载前两次示例记录」可查看第三次训练后建议如何变化。示例和真实雪季文件相互隔离。','These are simulated records. Load two earlier examples to see how feedback changes. Demo logs stay separate from real ones.'))
      $('tryDemo').hidden=!!book.days.length
      txt('tryDemo',L('加载前两次示例记录','Load two earlier examples'))
      $('tryDemo').onclick=()=>{
        clearThird()
        book={schema:Season.schema,days:d.synthetic.days}
        $('justReplay').checked=false
        $('runDate').value=d.synthetic.date
        for(const key of Object.keys(options))$(key).value=d.synthetic.days[1][key]
        answerFor=[d.synthetic.days[1].clip,d.synthetic.days[1].drill]
        $('identity').checked=$('comparable').checked=true
        $('timelineBox').open=true
        timeline()
        refresh()
      }
    }
    gapLabels()
    evidence()
    timeline()
    refresh()
  }
  function enter(){
    if(entered)return
    entered=true
    if(onMac&&!connected&&!book.days.length)connectMac()
  }
  if(onMac&&!writable)queueMicrotask(enter)
  return {language,reason,enter,cancelGap,finishPractice,warnTilt,opening:()=>openingTurn,canArchive:()=>!saved&&!d.synthetic&&!$('justReplay').checked&&!$('justReplay').disabled}
})()
