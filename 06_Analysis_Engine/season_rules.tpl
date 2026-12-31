// Portable records contain evidence, never a cached diagnosis or score.
function buildSeason(schema){
  const validated=new WeakMap()
  // An optional practice code describes the suggestion shown when saving.
  // It never substitutes for a measurement or for the skier's feedback.
  const timing=['balance','change','simplify','repeat','retain','natural']
  const hands=['handReach','handShort','handRepeat','handChange','handNatural']
  const drills=[...timing,...hands,'reshoot','level','match','checkRhythm','handCheck','handFilm','handInspect']
  function topic(drill){
    return timing.includes(drill)?'timing':hands.includes(drill)?'hands':null
  }
  function feedback(day,previous,goal){
    // A skier's answer describes one specific suggestion. A later edit
    // or a new comparison must never transfer it to a different exercise.
    const binding=day.feedbackFor
    if(topic(previous?.drill)!==goal||binding&&
        (binding[0]!==previous.clip||binding[1]!==previous.drill))return 'new'
    return day.practice
  }
  const choices = {
    task:['medium','long','short'], pitch:['gentle','moderate','steep'],
    snow:['groomed','firm','soft','mixed'], view:['toward','away','side','tracking'],
    method:['auto','manual'], practice:['new','tried','skipped','hard']
  }
  const exact = (obj,keys) => !!obj && typeof obj==='object' && !Array.isArray(obj)
    && Object.keys(obj).length===keys.length && keys.every(k=>Object.hasOwn(obj,k))
  const integer = (x,min,max) => Number.isSafeInteger(x) && x>=min && x<=max
  const dateOK = (date,today) => typeof date==='string' && /^\d{4}-\d\d-\d\d$/.test(date)
    && date>='1900-01-01' && date<=today && Number.isFinite(Date.parse(date))
    && new Date(date).toISOString().slice(0,10)===date

  function record(day,today) {
    if(!exact(day,['clip','date','frames','turns','signature',...(day?.framing!==undefined?['framing']:[]),...(day?.replayOnly===true?['replayOnly']:[]),
       ...(day?.feedbackFor!==undefined?['feedbackFor']:[]),...(day?.hands!==undefined?['hands']:[]),...(day?.drill!==undefined?['drill']:[]),...(day?.retestOf!==undefined?['retestOf']:[]),...Object.keys(choices)]) ||
       (day.drill!==undefined&&(day.replayOnly||!drills.includes(day.drill))) ||
       (day.retestOf!==undefined&&(day.replayOnly||typeof day.retestOf!=='string'||
           !/^[a-f0-9]{32}$/.test(day.retestOf)||day.retestOf===day.clip)) ||
       typeof day.clip!=='string' || !/^[a-f0-9]{32}$/.test(day.clip) ||
       !dateOK(day.date,today) || !integer(day.frames,30,2592000) ||
       !Object.entries(choices).every(([k,options])=>options.includes(day[k])||
          (day.replayOnly===true&&['task','pitch','snow','view'].includes(k)&&day[k]==='unknown')) ||
       !Array.isArray(day.signature) || day.signature.length>120 ||
       !day.signature.every(x=>x===null || integer(x,-180,180)) ||
       (day.framing!==undefined&&(!Array.isArray(day.framing)||day.framing.length!==day.signature.length||
          !day.framing.every((y,i)=>day.signature[i]===null?y===null:integer(y,-50,50)))) ||
       !Array.isArray(day.turns) || (!day.turns.length && !day.replayOnly) || day.turns.length>500) return false
    let last=0, number=0
    for(const t of day.turns) {
      if(!exact(t,['num','a','b','p','side','gap','coverage','reviewed','span']) ||
         !integer(t.num,number+1,day.frames) || !integer(t.a,last,day.frames-30) ||
         !integer(t.b,t.a+30,day.frames) || !integer(t.p,t.a+6,t.b-6) ||
         ![-1,1].includes(t.side) || !integer(t.coverage,80,100) ||
         !integer(t.gap,0,Math.min(15,(t.b-t.a)*.15)) ||
         typeof t.reviewed!=='boolean' || (!t.reviewed && (t.gap>=4 || t.coverage<90))) return false
      const length=t.b-t.a
      if(t.span!==null && (!Array.isArray(t.span) || t.span.length!==2 ||
         !integer(t.span[0],30,length) || !integer(t.span[1],length,day.frames)))return false
      if(t.coverage>Math.round(100*(length-t.gap)/length) || (!t.gap && t.coverage!==100))return false
      last=t.b
      number=t.num
    }
    if(day.hands!==undefined){
      if(day.replayOnly||!Array.isArray(day.hands)||!day.hands.length||day.hands.length>day.turns.length)return false
      const selected=new Set(day.turns.map(t=>t.num))
      let prior=0
      for(const mark of day.hands){
        if(!Array.isArray(mark)||mark.length!==2||!selected.has(mark[0])||mark[0]<=prior||
           !['apart','near','unclear'].includes(mark[1]))return false
        prior=mark[0]
      }
    }
    if(day.feedbackFor!==undefined){
      if(day.replayOnly||day.practice==='new'||!Array.isArray(day.feedbackFor)||day.feedbackFor.length!==2)return false
      const [clip,drill]=day.feedbackFor
      if(!topic(drill)||typeof clip!=='string'||!/^[a-f0-9]{32}$/.test(clip)||
         clip===day.clip||day.retestOf&&day.retestOf!==clip)return false
    }
    return !day.drill?.startsWith('hand')||!!day.hands
  }

  // Same test as repeat_clip.py. A similar recording is not a confirmed identity.
  function similar(a,b) {
    if(a.clip===b.clip)return true
    if(a.frames>b.frames||(a.frames===b.frames&&a.clip>b.clip))[a,b]=[b,a]
    const u=a.signature,v=b.signature,p=a.framing,q=b.framing,k=u.length,h=v.length
    if(Math.min(k,h)<20)return false
    if(!p||!q){
      if(Math.abs(a.frames-b.frames)>3 || k!==h)return false
      let n=0,sx=0,sy=0,normal=0,flipped=0
      for(let i=0;i<k;i++){
        const x=u[i],y=v[i]
        if(x==null||y==null)continue
        n++;sx+=Math.abs(x);sy+=Math.abs(y)
        normal+=Math.abs(x-y);flipped+=Math.abs(x+y)
      }
      return n>=Math.max(20,k*.5)&&Math.min(sx,sy)>=8*n&&Math.min(normal,flipped)<=2*n
    }
    const count=Math.min(u.filter(Number.isFinite).length,v.filter(Number.isFinite).length)
    const minimum=Math.max(20,Math.ceil(.60*count),Math.ceil(k*.25))
    if(count<minimum)return false
    const aligned=(step,lag)=>{
      let n=0,close=0,flipped=0,sx=0,sy=0,xx=0,yy=0,xy=0,sp=0,sq=0,pp=0,qq=0,pq=0
      for(let i=0;i<k;i++){
        const x=u[i],t=p[i]
        if(x===null)continue
        const loc=Math.min(h-1,Math.max(0,(i+.5)*step+lag-.5))
        let j=Math.floor(loc),y,z
        const frac=loc-j
        if(frac>1e-7&&v[j]!=null&&v[j+1]!=null){
          y=v[j]+frac*(v[j+1]-v[j])
          z=q[j]+frac*(q[j+1]-q[j])
        }else{
          if(frac>=.5)j++
          if(v[j]===null)continue
          y=v[j];z=q[j]
        }
        n++
        sx+=x;sy+=y;xx+=x*x;yy+=y*y;xy+=x*y
        sp+=t;sq+=z;pp+=t*t;qq+=z*z;pq+=t*z
        close+=Number(Math.abs(t-z)<=1);flipped+=Number(Math.abs(t+z)<=1)
        if(n===8||n===18){
          const error=(xx+yy)*n-sx*sx-sy*sy-2*Math.abs(xy*n-sx*sy)
          if(error>k*n*3.5**2)return false
        }
      }
      if(n<minimum)return false
      const xvar=xx*n-sx*sx,yvar=yy*n-sy*sy,cross=xy*n-sx*sy
      const sign=cross>=0?1:-1
      if(Math.min(xvar,yvar)<36*n*n || cross*cross<.935*xvar*yvar ||
          Math.abs(sx-sign*sy)>8*n||xvar+yvar-2*Math.abs(cross)>3.5**2*n*n)return false
      const pv=Math.max(0,pp*n-sp*sp),qv=Math.max(0,qq*n-sq*sq)
      const diff=Math.abs(Math.sqrt(pv)-Math.sqrt(qv))
      const error=pv+qv-2*sign*(pq*n-sp*sq)-Math.min(diff,.22*Math.sqrt(Math.min(pv,qv)))**2
      return Math.abs(sp-sign*sq)<=13*n && (error<=1.5**2*n*n||(sign===1?close:flipped)>=.85*n)
    }
    if(aligned(h/k,0))return true
    const extra=h*(1-a.frames/b.frames)
    if(extra<.5||extra>.40*h)return false
    const steps=Math.ceil(3*extra)
    for(let j=0;j<=steps;j++)if(aligned((h-extra)/k,extra*j/steps))return true
    return false
  }

  function conflicts(old,day){
    return old.clip===day.clip||(!old.replayOnly&&!day.replayOnly&&similar(old,day))
  }

  function validShape(book) {
    return exact(book,['schema','days']) && book.schema===schema &&
      Array.isArray(book.days) && book.days.length<=366
  }
  function checkRow(days,i,today) {
    const day=days[i]
    if(!record(day,today))return false
    for(let j=0;j<i;j++)if(conflicts(days[j],day))return false
    return true
  }
  function check(book,today) {
    if(!validShape(book))return false
    if(validated.get(book)<=today)return true
    return book.days.every((_,i)=>checkRow(book.days,i,today))&&validLinks(book.days)
  }
  function seal(book,today) {
    // Only an immutable, already checked snapshot may skip a second quadratic scan.
    for(const day of book.days){
      if(Object.isFrozen(day))continue
      for(const t of day.turns){
        if(t.span)Object.freeze(t.span)
        Object.freeze(t)
      }
      if(day.feedbackFor)Object.freeze(day.feedbackFor)
      if(day.hands){
        day.hands.forEach(mark=>Object.freeze(mark))
        Object.freeze(day.hands)
      }
      Object.freeze(day.turns)
      Object.freeze(day.signature)
      if(day.framing)Object.freeze(day.framing)
      Object.freeze(day)
    }
    Object.freeze(book.days)
    Object.freeze(book)
    validated.set(book,today)
    return book
  }
  async function validate(book,today) {
    if(!validShape(book))return false
    let ok=null
    if(book.days.length<28)ok=check(book,today)
    else if(typeof Worker!=='undefined'){
      let worker,url
      try{
        const source=buildSeason.toString()+
          ';self.onmessage=({data:{book,today,schema}})=>self.postMessage(buildSeason(schema).check(book,today))'
        url=URL.createObjectURL(new Blob([source],{type:'application/javascript'}))
        worker=new Worker(url)
        ok=await new Promise((resolve,reject)=>{
          worker.onmessage=e=>resolve(e.data===true)
          worker.onerror=e=>{e.preventDefault();reject(Error('Worker unavailable'))}
          worker.onmessageerror=reject
          worker.postMessage({book,today,schema})
        })
      }catch{ok=null}
      finally{worker?.terminate();if(url)URL.revokeObjectURL(url)}
    }
    if(ok===null){
      // Some browsers prohibit blob workers on local files. Yield between batches.
      let start=performance.now()
      ok=true
      for(let i=0;i<book.days.length;i++){
        if(!checkRow(book.days,i,today)){ok=false;break}
        if(performance.now()-start>8){
          await new Promise(resolve=>setTimeout(resolve,0))
          start=performance.now()
        }
      }
    }
    if(ok&&!validLinks(book.days))return false
    if(ok)seal(book,today)
    return ok
  }
  function append(book,current,today,replace=null) {
    if(!check(book,today)||!record(current,today))throw Error('Invalid season record')
    const days=replace?.clip===current.clip?book.days.filter(d=>d!==replace):book.days
    if(days.length>=366||days.some(d=>conflicts(d,current)))throw Error('Invalid or repeated record')
    const updated={schema:book.schema,days:[...days,current].sort((a,b)=>a.date.localeCompare(b.date))}
    if(!validLinks(updated.days))throw Error('Invalid retest link')
    return validated.has(book)?seal(updated,today):updated
  }

  const gap = (x,y) => Math.abs(x-y)*100/Math.min(x,y)
  function measure(day) {
    // Stress each turn with alternate verticals. Include a leave-one-out
    // check on each side. This envelope is not a confidence interval.
    function side(sign) {
      const group=day.turns.filter(t=>t.side===sign)
      const durations=group.map(t=>t.b-t.a)
      const n=group.length, total=durations.reduce((s,x)=>s+x,0)
      if(n<2) return {n,mean:null}
      const mean=total/n
      if(group.some(t=>!t.span))return {n,mean,unstable:true}
      const bound=(i,drop)=>{
        // The reported mean uses the selected frames. Only the uncertainty
        // envelope changes. Two hand marks can each move by six frames
        // (0.20 s). Automatic intervals get one frame for rounding.
        const tolerance=day.method==='manual'?12:1
        const values=group.map(t=>t.span[i]+(i?1:-1)*tolerance)
        return (values.reduce((s,x)=>s+x,0)-drop(...values))/(n-1)
      }
      // A cluster of longer turns can all disappear behind an obstruction
      // or an edit. Dropping just one would still imply a change. Include
      // every observed duration on that side without replacing the mean.
      const low=Math.min(bound(0,Math.max),...durations)
      const high=Math.max(bound(1,Math.min),...durations)
      return {n,mean,low,high}
    }
    const left=side(-1),right=side(1)
    if(left.mean===null || right.mean===null) return {left,right,gap:null,longer:null}
    if(left.unstable || right.unstable)
      return {left,right,unstable:true,gap:gap(left.mean,right.mean),longer:null}
    const longer=left.low>right.high?-1:right.low>left.high?1:null
    const low=longer===1?gap(left.high,right.low):longer===-1?gap(right.high,left.low):0
    const high=Math.max(gap(left.low,right.high),gap(left.high,right.low))
    return {left,right,longer,low,high,gap:gap(left.mean,right.mean),pace:(left.mean+right.mean)/2}
  }

  const properties=['task','pitch','snow','view','method']
  const byDay=(a,b)=>b.date.localeCompare(a.date)||b.turns.length-a.turns.length||a.clip.localeCompare(b.clip)
  function previousSetup(days,day,today){
    // Never copy the recording date, feedback, confirmation or approval.
    if(!dateOK(day.date,today))return null
    return days.filter(d=>!d.replayOnly&&d.clip!==day.clip&&d.date<=day.date).sort(byDay)[0]||null
  }
  // File order, timestamp and gap size cannot establish which run came first.
  function canPair(a,b) {
    if(!a||!b||a.replayOnly||b.replayOnly||a.clip===b.clip||
       a.date!==b.date||properties.some(k=>a[k]!==b[k]))return false
    for(const day of [a,b]){
      const m=measure(day)
      if(m.gap===null||m.unstable)return false
    }
    return true
  }
  function validLinks(days){
    if(!days.some(d=>d.retestOf))return true
    const index=new Map(days.map(d=>[d.clip,d]))
    for(const day of days){
      if(!day.retestOf)continue
      if(!canPair(day,index.get(day.retestOf)))return false
      // A file can be reordered when moved. Check the chain, not array order.
      const seen=new Set([day.clip])
      for(let id=day.retestOf;id;id=index.get(id)?.retestOf){
        if(seen.has(id)||!index.has(id))return false
        seen.add(id)
      }
    }
    return true
  }
  function sameDate(days,current){
    const index=new Map(days.map(d=>[d.clip,d]))
    return days.filter(row=>{
      if(!canPair(row,current))return false
      const seen=new Set([current.clip])
      for(let id=row.clip;id;id=index.get(id)?.retestOf){
        if(seen.has(id))return false
        seen.add(id)
      }
      return true
    })
  }
  function comparisons(days,current,onSkip){
    // A named before run cannot stand in for its completed retest on
    // a later day. Among independent runs prefer more evidence, never a
    // smaller gap. A verified link implies the same setup on both ends.
    const before=new Set(days.map(day=>day.retestOf).filter(Boolean))
    const prior=[], excluded={}, dates=new Set()
    for(const day of [...days].sort(byDay)){
      const skip=reason=>{
        excluded[reason]=(excluded[reason]||0)+1
        onSkip?.(day,reason)
      }
      if(day.replayOnly){skip('archive');continue}
      if(day.date>=current.date){skip(day.date===current.date?'today':'future');continue}
      const field=properties.find(k=>day[k]!==current[k])
      if(field){skip(field);continue}
      const m=measure(day)
      if(m.gap===null||m.unstable){skip(m.unstable?'angle':'count');continue}
      if(before.has(day.clip)||dates.has(day.date)){skip('extra');continue}
      dates.add(day.date)
      prior.push(day)
    }
    return {prior,excluded}
  }
  const samePace=(a,b)=>gap(a.pace,b.pace)<=20
  const timingChange=(a,b)=>a.high<b.low?'smaller':a.low>b.high?'larger':'unclear'
  function consecutive(current,prior,now){
    // Stop at the first tempo break. Do not skip ahead to a nicer result.
    const series=[current]
    for(const day of prior){
      if(!samePace(now,measure(day)))break
      series.push(day)
    }
    return series
  }
  function history(days,current){
    // The selected run anchors a cross-day view. A same-day retest can be
    // the anchor, but its before run is not a second ski day.
    const now=measure(current)
    const reason=current.replayOnly?'archive':now.gap===null?'count':now.unstable?'angle':null
    if(reason)return {reason,series:[],skipped:[]}
    const earlier=days.filter(row=>row.date<current.date)
    const skipped=[]
    const {prior}=comparisons(earlier,current,(row,why)=>skipped.push([row,why]))
    const series=consecutive(current,prior,now)
    prior.slice(series.length-1).forEach((row,i)=>skipped.push([row,i?'prior':'pace']))
    skipped.sort(([a],[b])=>byDay(a,b))
    return {series,skipped}
  }
  function assess(days,current,confirmed,confirmedThird=null) {
    const now=measure(current)
    // An explicit general preference in an older first log can still
    // shorten its task. Never let a missing linked exercise do that.
    const general=!days.length&&!current.feedbackFor
    const fallback=general&&current.practice==='hard'?'simplify':
      general&&current.practice==='skipped'?'repeat':now.longer?'balance':'repeat'
    const result={now,state:'baseline',cue:fallback,previous:null}
    const match=days.find(d=>d.clip===current.clip)||days.find(d=>!d.replayOnly&&similar(d,current))
    if(match)return {...result,state:'duplicate',cue:'distinct',match}
    if(current.replayOnly)return {...result,state:'archive',cue:'reshoot'}
    if(now.gap===null) return {...result,state:'reshoot',cue:'reshoot'}
    if(now.unstable) return {...result,state:'angle',cue:'level'}
    if(!days.some(d=>!d.replayOnly)&&!current.retestOf) return result
    const retest=!!current.retestOf
    const {prior,excluded}=retest?
      {prior:sameDate(days,current).filter(d=>d.clip===current.retestOf),excluded:{}}:
      comparisons(days,current)
    if(retest&&!prior.length)return {...result,state:'different',cue:'match'}
    if(retest)result.retest=true
    if(!prior.length) return {...result,state:'different',excluded,cue:'match'}
    if(!confirmed) return {...result,state:'verify',excluded,cue:'verify',toCheck:prior[0]}
    const previous=prior[0], before=measure(previous)
    if(!samePace(now,before)) return {...result,state:'pace',cue:'match',previous,excluded,before}
    const earlier=prior[1]
    const first=earlier?measure(earlier):null
    let state=timingChange(now,before)
    // Pairwise pace is not transitive. Confirming the last two runs
    // gives no information about the viewpoint of an older recording.
    const thirdPace=!!first&&(!samePace(before,first)||!samePace(now,first))
    const third=first&&!thirdPace?earlier:null
    const threeChecked=!!third&&third.clip===confirmedThird
    if(threeChecked&&state!=='larger'&&Math.max(now.high,before.high)<first.low)state='repeated'
    const answer=feedback(current,previous,'timing')
    const sameSide=now.longer&&now.longer===before.longer
    let cue
    // After two cues and a natural run, hold further changes until
    // there is new evidence. A review is not another assigned drill.
    const pause=previous.drill==='checkRhythm'||previous.drill==='natural'&&answer==='tried'
    if(answer==='hard')cue=previous.drill==='natural'?'checkRhythm':previous.drill==='simplify'?'natural':'simplify'
    else if(state==='unclear'&&sameSide&&pause)cue='checkRhythm'
    else if(answer==='skipped') cue='repeat'
    else if(state==='smaller'||state==='repeated') cue='retain'
    else if(state==='larger') cue=answer==='tried'&&previous.drill==='simplify'?'natural':'simplify'
    else if(sameSide&&answer==='tried'&&previous.drill!=='natural')
      cue=previous.drill==='change'?'natural':'change'
    else cue=fallback
    const series=consecutive(current,prior,now)
    if(series.length-1<prior.length)excluded.pace=prior.length-series.length+1
    return {...result,state,cue,previous,before,third,thirdPace,threeChecked,earlier:state==='repeated'?earlier:null,series,excluded}
  }
  // The viewer supplies these observations. A machine cannot use the
  // height of a projected wrist as a proxy for the skier's hand position.
  function handCounts(day){
    const values=new Map(day.hands||[])
    const total=day.turns.length
    let apart=0,near=0,unclear=0,left=0
    for(const turn of day.turns){
      if(turn.side===-1)left++
      const label=values.get(turn.num)
      if(label==='apart')apart++
      else if(label==='near')near++
      else if(label==='unclear')unclear++
    }
    const pending=total-apart-near-unclear
    return {apart,near,unclear,pending,left,right:total-left,total}
  }
  function handReview(day,result){
    const now=handCounts(day)
    if(day.replayOnly||!now.total||result.state==='duplicate')return null
    const partial={now,prior:null,difference:null}
    if(now.pending)return {...partial,cue:'handCheck'}
    if(now.unclear||['side','tracking'].includes(day.view))return {...partial,cue:'handFilm'}
    // Use the same confirmed comparison and pacing criteria as the
    // timing view. Never search past the matching run for a better result.
    const earlier=result.previous
    const base=now.near?'handReach':'handRepeat'
    if(!earlier?.hands||!['smaller','larger','repeated','unclear'].includes(result.state)||
        !['toward','away'].includes(day.view)||earlier.view!==day.view)
      return {...partial,cue:base}
    const before=handCounts(earlier)
    if(before.pending||before.unclear||Math.min(now.left,now.right)<2||
        before.left!==now.left||before.right!==now.right)return {...partial,cue:base}
    // Counts describe the displayed frames only. One changed answer on
    // each day can move the observed difference by up to two frames.
    const difference=now.apart-before.apart
    const answer=feedback(day,earlier,'hands')
    let cue=base
    const pause=earlier.drill==='handInspect'||earlier.drill==='handNatural'&&answer==='tried'
    if(answer==='hard')cue=earlier.drill==='handNatural'?'handInspect':earlier.drill==='handShort'?'handNatural':'handShort'
    else if(pause&&now.near&&Math.abs(difference)<=2)cue='handInspect'
    else if(answer==='tried'&&earlier.drill!=='handNatural'){
      if(difference>2||!now.near)cue='handRepeat'
      else if(difference< -2)cue=earlier.drill==='handShort'?'handNatural':'handShort'
      else cue=earlier.drill==='handChange'?'handNatural':'handChange'
    }
    return {now,prior:earlier,before,difference,cue}
  }
  // A response stays attached to the exercise named at save time. A new
  // filter, backfilled run or edited suggestion cannot take its place.
  function feedbackLog(days,rows=days){
    const records=new Map(days.map(day=>[day.clip,day]))
    const log=[]
    for(const day of rows){
      if(day.replayOnly||!day.feedbackFor||!['tried','hard','skipped'].includes(day.practice))continue
      const [clip,exercise]=day.feedbackFor
      if(!topic(exercise))continue
      const source=records.get(clip)
      // Only an explicit same-day link supplies order within that day.
      const seen=new Set()
      let parent=day
      while(parent?.retestOf&&!seen.has(parent.clip)){
        seen.add(parent.clip)
        parent=records.get(parent.retestOf)
      }
      const matches=source&&!source.replayOnly&&source.drill===exercise&&
        (day.retestOf?day.retestOf===clip&&day.date===source.date&&parent&&!parent.retestOf:
          day.date>source.date)&&properties.every(k=>day[k]===source[k])
      const different=!!day.drill&&(topic(exercise)==='hands')!==day.drill.startsWith('hand')
      log.push({day,exercise,prior:matches?source:null,different,depth:seen.size})
    }
    return log.sort((a,b)=>b.day.date.localeCompare(a.day.date)||b.depth-a.depth||
      a.day.clip.localeCompare(b.day.clip))
  }

  // Reopen only an unambiguous end of a linked chain. A date alone
  // cannot order several runs. A filter or an explicit choice can.
  function savedPractice(rows,clip){
    const options=rows.filter(d=>!d.replayOnly&&d.turns.length&&drills.includes(d.drill))
    if(!options.length)return null
    const latest=options.reduce((v,d)=>d.date>v?d.date:v,'')
    const chosen=options.find(d=>d.clip===clip)
    const date=chosen?.date||latest
    const same=options.filter(d=>d.date===date)
    const before=new Set(same.map(d=>d.retestOf).filter(Boolean))
    const last=same.filter(d=>!before.has(d.clip))
    return {date,latest,chosen,same,before,active:chosen||(last.length===1?last[0]:null)}
  }
  // Prioritize a review that can complete one side. A turn lost under
  // a small camera tilt is still open to inspection, never a shortcut to
  // a trend. A duration or apparent direction of improvement has no vote.
  function reviewGap(pending,m){
    const count=t=>t.side===-1?m.left.n:m.right.n
    const choices=pending.filter(t=>t.state==='candidate'&&t.span&&count(t)<2)
    return choices.sort((a,b)=>count(b)-count(a)||a.gaps.length-b.gaps.length||
      b.coverage-a.coverage||a.a-b.a)[0]
  }

  // Compare integer frame counts to break exact ties consistently.
  function exampleTurn(turns,side){
    const group=Array.from(turns).filter(t=>t.side===side)
    const total=group.reduce((sum,t)=>sum+t.b-t.a,0)
    const distance=t=>Math.abs((t.b-t.a)*group.length-total)
    return group.sort((a,b)=>distance(a)-distance(b)||a.gap-b.gap||b.coverage-a.coverage||a.a-b.a)[0]
  }
  return {reviewGap,history,timingChange,topic,feedbackLog,savedPractice,exampleTurn,schema,check,validate,record,append,similar,measure,assess,dateOK,previousSetup,comparisons,handCounts,handReview,
          sameDate,validLinks,drills}
}
const Season=buildSeason(typeof d!=='undefined'&&d.synthetic?'ski-season-demo-1':'ski-season-1')
