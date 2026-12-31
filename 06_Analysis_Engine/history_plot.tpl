// Read-only view. The user's comparison belongs to this pair and revision.
// Changing a date, editing a record or reopening the library clears it.
const historyPlot=(()=>{
 const panel=$('seasonHistory'),plot=$('historyChart'),menu=$('historyEarlier')
 const confirm=$('historyConfirm'),details=$('historyDetails')
 let source='',series=[],matching=[],skipped=[],values=[],selected=0,take=6,short=false
 const node=(tag,label,css)=>{
   const el=document.createElement(tag)
   if(label)el.textContent=label
   if(css)el.className=css
   return el
 }
 const percent=value=>value>0&&value<.05?'<0.1%':value.toFixed(1)+'%'
 const delay=frames=>(frames/30).toFixed(2)+tr(' 秒',' s')
 function replay(day,turn,caption){
   const a=node('a',caption+' ↗','plain')
   a.href='saved-'+day.clip+'.html#frame='+(turn?.p??0)+(en?'&lang=en':'')
   a.target='_blank'
   a.rel='noopener noreferrer'
   return a
 }
 function draw(){
   if(!panel.open||values.length<2||!plot.clientWidth)return
   const w=plot.clientWidth,h=plot.clientHeight
   const left=w<300?45:58,right=w-10,top=16,floor=h-34
   const ceiling=Math.max(1,...values.map(v=>v.high))
   const step=10**Math.floor(Math.log10(ceiling))
   const max=Math.ceil(ceiling/step*5)*step/5
   const x=i=>left+(right-left)*i/(values.length-1),y=p=>floor-p/max*(floor-top)
   const frag=document.createDocumentFragment()
   const svg=(name,attrs,caption)=>{
     const el=document.createElementNS('http://www.w3.org/2000/svg',name)
     for(const [k,v] of Object.entries(attrs))el.setAttribute(k,v)
     if(caption)el.textContent=caption
     frag.append(el)
     return el
   }
   for(const t of [0,max/2,max]){
     svg('line',{x1:left,x2:right,y1:y(t),y2:y(t),stroke:'#dce8e7'})
     svg('text',{x:left-7,y:y(t)+4,fill:'currentColor','text-anchor':'end'},Number(t.toFixed(2))+'%')
   }
   const last=values.length-1
   const label=(i,align,at)=>svg('text',{x:at,y:h-6,fill:'currentColor','text-anchor':align},series[i].date)
   label(0,'start',Math.max(0,left-26));label(last,'end',w)
   // Equal spacing represents recorded days, never elapsed calendar time.
   const width=Math.min(7,Math.max(1,(right-left)/(last+1)*.32))
   const bar=(i,color,weight)=>{
     const v=values[i]
     svg('line',{x1:x(i),x2:x(i),y1:y(v.low),y2:y(v.high),stroke:color,'stroke-width':weight,'stroke-linecap':'round'})
   }
   values.forEach((_,i)=>bar(i,'#c7dedb',width))
   const points=values.map((v,i)=>x(i)+','+y(v.gap)).join(' ')
   svg('polyline',{points,stroke:'#247674','stroke-width':1.8,fill:'none'})
   values.forEach((v,i)=>{
     const radius=Math.max(1,Math.min(3.5,(right-left)/(last+1)*.18))
     svg('circle',{cx:x(i),cy:y(v.gap),r:radius,fill:'#125c5b'})
   })
   for(const i of [last,selected]){
     const ink=i===last?'#0e5958':'#b93912'
     bar(i,ink,3)
     svg('circle',{cx:x(i),cy:y(values[i].gap),r:5.8,fill:ink,stroke:'white','stroke-width':2})
   }
   plot.setAttribute('aria-label',tr('最早 '+series[0].date+'，最近 '+series[last].date,'From '+series[0].date+' to '+series[last].date))
   plot.setAttribute('viewBox','0 0 '+w+' '+h)
   plot.replaceChildren(frag)
   plot.toggleAttribute('data-interactive',last>1)
   plot.onclick=event=>{
     const at=event.clientX-plot.getBoundingClientRect().left
     const pos=Math.round(last*(at-left)/(right-left))
     if(pos<0||pos>=last||pos===selected)return
     choose(pos)
   }
 }
 function reading(day,m,reference){
   const block=node('section')
   const which=reference?tr('对照日','Earlier'):tr('这次','This run')
   const title=node('h4',which+' · '),date=node('time',day.date)
   date.dateTime=day.date
   title.append(date)
   block.append(title)
   const range=node('p')
   range.append(node('strong',percent(m.gap),'histValue'),
     node('span',tr('范围 ','Range ')+percent(m.low)+' – '+percent(m.high),'histReading histRange'))
   const clips=node('div',null,'histClips')
   for(const side of [-1,1]){
     const turn=Season.exampleTurn(day.turns,side)
     const lean=side<0?tr('左倾','Left lean'):tr('右倾','Right lean')
     const name=lean+tr(' · 第 '+turn.num+' 弯',' · Turn '+turn.num)
     const a=replay(day,turn,name)
     a.setAttribute('aria-label',day.date+' '+name+' · '+delay(turn.p))
     clips.append(a)
   }
   const description=timingSummary(m,tr)[0]
   block.append(range,node('p',description,'histReading'),clips)
   if(Season.drills.includes(day.drill)){
     const [title]=practiceWords(day.drill,m,tr)
     const plan=replay(day,day.turns[0],tr('当时的建议 · ','Saved tip · ')+title)
     plan.href+='&practice=1'
     plan.setAttribute('aria-label',day.date+' '+plan.textContent)
     plan.classList.add('histPlan')
     block.append(plan)
   }
   return block
 }
 function contrast(){
   const now=values.at(-1),earlier=values[selected]
   const state=Season.timingChange(now,earlier)
   const words={
     smaller:['和对照日相比，这次左右用时差变小。','The timing gap is smaller than on the earlier day.'],
     larger:['和对照日相比，这次左右用时差变大。','The timing gap is larger than on the earlier day.'],
     unclear:['两次范围有重叠，暂时分不清差距有没有变化。','The ranges overlap. The change is unclear.']
   }
   text('historyContrast',!confirm.checked?'':tr(...words[state])+tr(
     '只说明这两趟的节奏。换一天用同样的弯形和机位再拍。',
     ' This describes the rhythm of two runs. Repeat the turn shape and camera setup another day.'))
 }
 function choose(i,keep=false){
   selected=i
   menu.value=series[i].clip
   if(!keep)confirm.checked=false
   $('historyPair').replaceChildren(reading(series[i],values[i],true),reading(series.at(-1),values.at(-1),false))
   contrast()
   draw()
 }
 function why(key){
   const names={
     task:['弯形不同','Different turn shape'],pitch:['坡度不同','Different pitch'],
     snow:['雪况不同','Different snow'],view:['拍摄方向不同','Different viewpoint'],
     method:['标弯方式不同','Different timing method'],angle:['镜头角度会影响计时','Sensitive to tilt'],
     archive:['仅回看','Replay only'],count:['左右未各满两个弯','Fewer than two turns per side'],
     pace:['平均每弯用时相差超过 20%，往前的记录分开看。','Mean turn time differs by over 20%. Earlier days are kept separate.'],
     prior:['在节奏明显变化之前','Before the break in tempo'],
     extra:['同日另有复测或选中记录','Another run represents this day']
   }
   return tr(...names[key])
 }
 function omissions(){
   const list=$('historyExclusions')
   list.replaceChildren()
   for(const [day,whyKey] of skipped.slice(0,take)){
     const li=node('li')
     const go=replay(day,day.turns[0],day.date+' · '+delay(day.frames))
     go.setAttribute('aria-label',go.textContent+' '+why(whyKey)+' '+label(day))
     li.append(go,node('span',why(whyKey)))
     list.append(li)
   }
   $('moreExclusions').hidden=skipped.length<=take
   text('moreExclusions',tr('查看更多未计入的滑行','Show more excluded runs'))
 }
 function clear(){
   source=''
   panel.hidden=true
   panel.open=details.open=confirm.checked=false
   menu.replaceChildren()
   plot.replaceChildren()
   plot.onclick=null
   $('historyPair').replaceChildren()
   $('historyExclusions').replaceChildren()
   text('historyContrast','')
   series=[];values=[];matching=[];skipped=[];take=6;short=false
 }
 function load(days,current,revision){
   if(!days.some(row=>row.date<current.date))return clear()
   const key=revision+'/'+current.clip,keep=key===source&&!!revision
   if(!keep)clear()
   source=key
   const result=Season.history(days,current)
   matching=result.series.reverse()
   skipped=result.skipped
   panel.hidden=false
   const enough=matching.length>1
   $('historyComparison').hidden=!enough
   details.hidden=!skipped.length
   text('historySummary',enough?tr('查看左右用时差 · '+matching.length+' 个雪日','Compare timing across '+matching.length+' ski days'):
     tr('为什么还不能跨天对比？','Why can’t I compare days yet?'))
   let scope
   if(result.reason){
     scope=why(result.reason)+tr('。下次用水平机位拍清至少 6 个连续弯。',' • Keep the camera level and film at least six linked turns.')
   }else if(!enough){
     scope=tr('还没有与这次练习条件、节奏相近的其他雪日。','No earlier day has matching conditions and a similar pace.')
   }else{
     scope=tr('从 '+current.date+' 跨月往前看。选择一个早些的雪日，回放两天的左右弯。',
       'Looking back from '+current.date+' across all months. Pick an earlier day to replay both leans.')
     showRange(keep)
   }
   text('historyScope',scope)
   if(skipped.length){
     text('historyReasons',tr('为什么另外 '+skipped.length+' 趟没计入？','Why '+skipped.length+(skipped.length===1?' run was':' runs were')+' left out'))
     omissions()
   }
 }
 function showRange(keep){
   series=short?matching.slice(-6):matching
   values=series.map(Season.measure)
   $('historyRange').hidden=matching.length<=6
   text('historyRange',short?tr('查看全部 '+matching.length+' 个雪日','All '+matching.length+' ski days'):
     tr('只看最近 6 个雪日','Last 6 ski days'))
   const prior=series.slice(0,-1)
   menu.replaceChildren(...prior.map((row,i)=>new Option(row.date+' · '+percent(values[i].gap),row.clip)))
   choose(keep?selected:0,keep)
 }
 $('historyRange').onclick=()=>{short=!short;showRange(false)}
 menu.onchange=()=>choose(menu.selectedIndex)
 confirm.onchange=contrast
 $('moreExclusions').onclick=()=>{take+=12;omissions()}
 panel.addEventListener('toggle',draw)
 new ResizeObserver(draw).observe(plot)
 return {load,clear}
})()
