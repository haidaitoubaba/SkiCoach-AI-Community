const d=JSON.parse(document.getElementById('sc-replay-v1').textContent),f=d.frames,n=f.length,ts=d.turns,full=ts.filter(t=>t.full)
const $=id=>document.getElementById(id),v=$('v'),stage=$('stage'),curve=$('curve')
const params=new URLSearchParams(location.hash.slice(1))
let previewStop=null,gapBox=null,decoded=v.readyState>=2
let en=params.get('lang')!=='zh',idx=-1,lock=null,prevFrame=-1,page='review',requested=null
const L=(a,b)=>en?b:a,pair=a=>a[+en],txt=(key,s)=>$(key).textContent=s
const on=k=>$(k).classList.contains('active'),dur=t=>(t.b-t.a)/30
const metric=(name,val)=>'<div><small>'+name+'</small><b>'+val+'</b></div>'
const median=a=>{const s=[...a].sort((a,b)=>a-b);return (s[Math.floor((s.length-1)/2)]+s[Math.floor(s.length/2)])/2}
const mid=full.length?median(full.map(dur)):0,ordered=[...full].sort((a,b)=>dur(a)-dur(b))
const short=ordered[0],long=ordered.at(-1),delta=full.length>1?dur(long)-dur(short):0
const id=t=>L('第 '+t.number+' 弯','Turn '+t.number),sec=x=>x.toFixed(2)+L(' 秒',' s'),deg=x=>x==null?'—':x+'°'
const frame=()=>Math.min(n-1,Math.floor(v.currentTime*30+.001))
const active=i=>ts.findIndex(t=>t.a<=i&&t.b>i)
const heldFrames=new Uint8Array(n)
for(const [a,b] of d.holds||[])heldFrames.fill(1,a,b)
const includesHold=(a,b)=>heldFrames.subarray(a,b).includes(1)
// A background WebKit window may stop on metadata without ever dispatching
// loadeddata. Retry only local, idle, unplayed video. Never interrupt a seek,
// active decode or user playback, or reset a video which has shown a frame.
function firstPicture(media,onStalled){
 let stopped=false,retries=0,timer=null
 function end(){
  stopped=true
  clearTimeout(timer)
  media.removeEventListener('loadeddata',end)
  media.removeEventListener('error',fail)
 }
 function fail(){
  if(stopped)return
  end()
  onStalled()
 }
 function check(){
  if(stopped||media.readyState>=2)return end()
  if(media.error)return fail()
  if(media.readyState===1&&media.networkState===1&&!media.seeking&&media.paused&&media.currentTime===0){
   if(retries>=2)return fail()
   ++retries
   const speed=media.playbackRate
   media.load()
   media.playbackRate=speed
  }
  if(!stopped)timer=setTimeout(check,2400)
 }
 if(media.readyState<2){
   media.addEventListener('loadeddata',end)
   media.addEventListener('error',fail)
   timer=setTimeout(check,1700)
 }
 return end
}
function setOn(k,value){
 $(k).classList.toggle('active',value)
 $(k).setAttribute('aria-pressed',String(value))
}
function switchTab(name){
 v.pause()
 previewStop=null
 if(page==='review'&&name!=='review'){seasonUI.finishPractice();seasonUI.cancelGap()}
 page=name
 for(const tab of document.querySelectorAll('[data-section]')){
  const selected=tab.dataset.section===name
  tab.setAttribute('aria-current',selected?'page':'false')
  $(tab.dataset.section).hidden=!selected
 }
 const topics={review:'replay',season:'save',plan:'practice'}
 document.querySelector('.sc-tools [data-guide]').dataset.guide=topics[name]
 if(name==='review')draw(frame())
 if(name==='season')seasonUI.enter()
 window.scrollTo(0,0)
}
function showVideo(){
 if(page!=='review')switchTab('review')
 const rect=stage.getBoundingClientRect()
 if(rect.top<0||rect.bottom>innerHeight||innerWidth<=830)stage.scrollIntoView({block:'start'})
}
function jump(i,pause=true){
 if(pause){v.pause();previewStop=null}
 if(!Number.isFinite(i))return
 i=Math.max(0,Math.min(n-1,Math.floor(i)))
 if(lock&&!(i>=lock.a&&i<lock.b)){
   lock=ts[active(i)]||null
   setOn('loop',!!lock)
 }
 requested=i
 // WebKit can leave a hidden window seeking indefinitely when currentTime
 // is set before the first picture. Retain only the latest requested frame.
 if(!decoded&&v.readyState<2)return
 decoded=true
 v.currentTime=(i+.05)/30
 if(!v.seeking&&v.readyState>=2){requested=null;draw(i)}
}
<!--season_rules-->
<!--practice-->
<!--practice_copy-->
<!--hand_review-->
<!--pocket-->
<!--season_ui-->
function startLabel(){
 return d.sourceRange?L('从选段开头看','Watch selection'):L('从头看全片','Watch full run')
}
function replayLabels(){
 txt('play',v.paused?L('播放','Play'):L('暂停','Pause'))
 const now=ts[idx]
 $('zoom').title=on('zoom')?L('取消放大，查看完整画面','Turn off zoom to see the full frame'):L('放大并跟随滑雪者','Zoom in and follow the skier')
 $('bones').title=L('在录像上标出身体关节和连线','Mark the joints and connecting lines')
 $('angles').title=L('显示这一帧两膝的画面角度','Show both knee angles in this frame')
 $('loop').disabled=!now
 $('loop').title=now?L('反复播放'+id(now),'Repeat '+id(now)):L('先选一个弯','Choose a turn first')
 for(const k of ['zoom','bones','angles','loop'])setOn(k,on(k))
}
function populateTurns(){
 const list=$('turns')
 list.replaceChildren()
 const largest=Math.max(1,...ts.filter(t=>t.edges).map(dur))
 for(const t of ts){
  const b=document.createElement('button')
  b.className='turn'+(t.full?'':t.state==='candidate'?' pending':' incomplete')
  const label=t.full?(t.side<0?L('画面左倾','Lean left'):L('画面右倾','Lean right')):seasonUI.reason(t)
  const duration=t.edges?sec(dur(t)):L('仅回看','Replay')
  const width=t.edges?100*dur(t)/largest:0
  b.innerHTML='<b>'+id(t)+'</b><div class="bar" style="width:'+width+'%"></div><span class="duration">'+duration+'</span><em>'+label+'</em>'
  b.setAttribute('aria-label',L('回看','Replay ')+id(t)+' · '+duration+' · '+label)
  b.onclick=()=>{seasonUI.cancelGap();showVideo();jump(t.p)}
  list.append(b)
 }
 txt('legend',ts.length&&!ts.some(t=>t.edges)?L('点一段回看画面。当前没有可比较的整弯。','Choose a segment to replay. There are no complete turns to compare.'):ts.length?L('点一个弯跳到侧倾最大的一帧。横条越长，用时越长。','Select a turn to see peak lean. Longer bars mean more time.'):
  L('没有拍到可识别的连续转弯。保留全身和首尾，再拍一段。','No linked turns found. Refilm the full body and leave room at both ends.'))
 txt('edge',full.length===ts.length?'':L('标为「仅回看」的片段不计时。橙色片段需要你核对。','Replay-only segments have no timing. Check any orange gaps.'))
 $('windowCheck').hidden=$('inspect').hidden=!ts.length
}
function language(){
 document.documentElement.lang=L('zh-CN','en')
 document.title='SkiCoach · '+L('滑行回放','Run review')
 for(const [k,a,b] of [
  ['lang','English','简体中文'],['tabReview','看回放','Replay'],['tabSeason','记录与对比','Log & compare'],['tabPlan','下一趟练什么','Next run'],
  ['summary','整段滑行的计时和画面质量','Timing and recording quality'],['list','逐弯回看','Review each turn'],
  ['prev','上一帧','Prev frame'],['next','下一帧','Next frame'],['speedLabel','速度','Speed'],
  ['layerLabel','放大、骨架与循环播放','Zoom, overlays & loop'],
  ['zoom','放大人物','Zoom on skier'],['bones','显示骨架','Show joints'],['angles','显示膝角','Knee angles'],['loop','循环这弯','Loop turn'],['chart','身体侧倾 · 点曲线回看','Body lean · Tap to replay'],
  ['axis','膝角、髋角按画面左、右排列。','Knees and hips are listed in screen order, left then right.'],
  ['training','想换个练习？查看 6 个备选动作','See 6 alternative drills'],['foot','单机位估计。画面左右按屏幕方向区分，不能据此判断刃角或脚底压力。','Single camera. Left and right refer to the screen. Edge angle and load are unavailable.'],
  ['howPlay','播放说明','Controls'],['howEdit','怎样修正分弯？','How do I edit turns?'],['howMeasured','这些数值说明什么？','What do these values mean?'],
  ['anglesTitle','查看这一帧的身体角度','Body angles in this frame'],['missingWhy','为什么没算？','Why excluded?'],
  ['planTitle','下一趟练什么','Next run'],['planLabel','这次只做一件事','One thing to try'],['testHead','下次怎么检查','How to check next time'],
  ['helpPractice','怎样选练习？','How to choose a drill'],['helpSave','如何保存和找回？','Saving and reopening'],
  ['verifyTitle','确认是你的滑行','Check your footage'],
  ['resultLabel','本次结果','This run'],['adviceLabel','下一趟','Next run'],['seePractice','查看练习和复测方法 →','See practice and retest →'],
  ['fileHelp','怎样把记录带到另一台电脑？','How can I move my records?'],['howTiming','左右用时差怎么算？','How is the timing gap calculated?'],
  ['doneReview','选好了，记录这趟','Continue to run log'],
  ['demoCaption','这是示例，试一试不会改变你的雪季记录。','This example leaves your own season unchanged.'],
 ])txt(k,L(a,b))
 txt('fromStart',startLabel())
 $('demoNotice').hidden=!d.synthetic
 $('missingWhy').hidden=ts.length>0&&full.length===ts.length
 $('seek').setAttribute('aria-label',L('选择播放位置','Seek in video'))
 $('speed').setAttribute('aria-label',L('播放速度','Playback speed'))
 $('stage').setAttribute('aria-label',L('滑行回放。点画面播放或暂停。','Run replay. Select to play or pause.'))
 document.querySelector('.player').setAttribute('aria-label',L('滑行视频','Run video'))
 $('stats').innerHTML=metric(L('回放片段','Segments'),ts.length)+metric(L('可计时','Timed'),full.length)+metric(L('弯时中位数','Median turn'),full.length?sec(mid):'—')
 txt('quality',L('可读取姿态的画面 ','Frames with usable poses ')+d.valid+' / '+n+' · '+(100*d.valid/n).toFixed(1)+'%'+L('。这不是动作准确率。',' of frames. This does not measure accuracy.'))
 txt('note',full.length<2?L('可计时的弯不足两个。请检查全身是否一直在画面里。','Fewer than two timed turns. Check that the full body remains in view.'):
  L(id(long)+' 比'+id(short)+' 多用 '+sec(delta)+'。先在回放中看看这两个弯的弯宽和方向。',id(long)+' took '+sec(delta)+' longer than '+id(short)+'. Check the turn widths and directions in replay.'))
 populateTurns()
 txt('focus',L('按今天的目标选一项就够了。点开动作可看步骤和检查方法。','Pick one drill for today. Open it for steps and a way to check your progress.'))
 const expanded=new Set(Array.from($('days').querySelectorAll('details[open]')).map(row=>Number(row.dataset.drill)))
 $('days').innerHTML=[5,3,0,1,2,4].map(k=>{
   const q=d.drills[k]
   return '<details data-drill="'+k+'" '+(expanded.has(k)?'open':'')+'><summary>'+pair(q.name)+'</summary><p>'+pair(q.volume)+'</p><ol>'+
    q.steps.map(s=>'<li>'+pair(s)+'</li>').join('')+'</ol><b>'+L('自检','Check')+'</b> · '+pair(q.pass)+'<p>'+pair(q.error)+
    '</p><a target="_blank" rel="noopener noreferrer" href="https://www.youtube.com/watch?v='+q.video+'">'+L('在 YouTube 看示范','Watch on YouTube')+' ↗</a></details>'
 }).join('')
 seasonUI.language()
 replayLabels()
 prevFrame=-1
 draw(frame())
}
function context(c){let r=Math.min(2,devicePixelRatio),w=c.clientWidth,h=c.clientHeight;if(c.width!==Math.round(w*r)||c.height!==Math.round(h*r)){c.width=Math.round(w*r);c.height=Math.round(h*r)}let g=c.getContext('2d');g.setTransform(r,0,0,r,0,0);g.clearRect(0,0,w,h);return [g,w,h]}
function draw(i){
 if(page!=='review'||v.seeking||!stage.clientWidth)return
 if(v.readyState<2){
  if(!decoded){
   const [ctx,width,height]=context(stage)
   ctx.save()
   ctx.fillStyle='#d4f0ed';ctx.textAlign='center'
   ctx.font='500 16px "Avenir Next","PingFang SC",sans-serif'
   ctx.fillText(v.error?L('无法读取画面','Video unavailable'):L('正在打开视频…','Loading video…'),width/2,height/2)
   ctx.restore()
  }
  return
 }
 prevFrame=i;idx=active(i);let t=ts[idx],[x,y,h,m,pts]=f[i], [g,w,H]=context(stage)
 const check=gapBox&&i>=gapBox.start&&i<=gapBox.stop
 const cropped=check&&gapBox.enlarge
 const follow=!check&&on('zoom')&&!!m
 const z=cropped?Math.min(w/gapBox.width,H/gapBox.height):follow?Math.min(H/(h*1.75),w/(h*1.72)):Math.min(w/d.width,H/d.height)
 const X=cropped?w/2-gapBox.x*z:follow?w/2-x*z:(w-d.width*z)/2
 const Y=cropped?H/2-gapBox.y*z:follow?H/2-y*z:(H-d.height*z)/2
 if(v.readyState>=2)g.drawImage(v,X,Y,d.width*z,d.height*z)
 const point=p=>[X+(x+(p[0]-160)*h/168)*z,Y+(y+(p[1]-148)*h/168)*z]
 function line(a,b,color,size){g.lineWidth=size;g.strokeStyle=color;g.beginPath();g.moveTo(...a);g.lineTo(...b);g.stroke()}
 function label(s,u,b){g.font='600 13px "Avenir Next","PingFang SC",sans-serif' ;const len=g.measureText(s).width+16;u=Math.min(w-len-4,Math.max(3,u));g.fillStyle='#082839e6';g.fillRect(u,b,len,26);g.fillStyle='#fff';g.fillText(s,u+8,b+18)}
 if(m&&on('bones')&&!check&&h*z>=54){
 for(const [a,b] of [[1,2],[1,3],[3,5],[2,4],[4,6],[1,7],[2,8],[7,8],[7,9],[9,11],[8,10],[10,12]])if(pts[a]&&pts[b]){let A=point(pts[a]),B=point(pts[b]);line(A,B,'#0b2938aa',4.5);line(A,B,b>8?'#ffc765':'#4dfbd9',2.6)}
 for(const p of pts)if(p){g.beginPath();g.arc(...point(p),3.4,0,2*Math.PI);g.fillStyle='#fff';g.fill()}
 }
 if(m&&on('angles')&&!check)for(let j=0;j<2;j++)if(m[1+j]!=null){let [u,b]=point(pts[9+j]);if(h*z>50)label(deg(m[1+j]),u+(j?16:-66),b-12)}
 if(!on('zoom')&&m&&!cropped){g.strokeStyle='#008975';g.lineWidth=2;g.strokeRect(X+(x-h*.57)*z,Y+(y-h*.68)*z,h*z*1.14,h*z*1.36)}
 if(heldFrames[i])label(L('画面近乎静止 · 无读数','Nearly still · No reading'),9,10)
 else if(check)label(!m?L('无读数','No reading'):gapBox.many?L('整弯慢放','Full turn'):i<gapBox.gap?L('缺口前','Before gap'):L('缺口后','After gap'),9,10)
 else if(!m)label(d.focus&&(i<d.focus.start||i>=d.focus.end)?L('这段只回放，不计时','Replay only · Not timed'):L('这一帧仅看画面','Video only'),9,10)
 else if(t)label(id(t)+(on('angles')&&w>340?L(' · 侧倾 ',' · Lean ')+deg(m[0]):''),9,10)
 if(d.sourceRange){
   $('sourceTime').hidden=false
   const [a,b]=d.sourceRange
   txt('sourceTime',L('原片 ','Source ')+sec((a+i)/30)+L(' · 选段 ',' · Section ')+(a/30).toFixed(2)+'–'+sec(b/30))
 }
 txt('time',(i/30).toFixed(2)+' / '+(n/30).toFixed(2)+' s');$('seek').value=i
 $('seek').setAttribute('aria-valuetext',sec(i/30)+L('，共 ',' of ')+sec(n/30))
 const direction=m&&m[0]?m[0]<0?L('画面左倾 ','Left '):L('画面右倾 ','Right '):''
 txt('lean',m?direction+deg(Math.abs(m[0])):'—');txt('current',t?id(t)+'  ·  '+(t.a/30).toFixed(2)+' – '+sec(t.b/30):L('未识别连续转弯','No linked turns detected'))
 txt('state',heldFrames[i]?L('画面近乎静止','Nearly still'):!m?L('暂不测量','No reading'):t?(t.side>0?L('画面向右','Screen right'):L('画面向左','Screen left')):L('姿态','Pose'))
 const r=d.readings[i]
 $('autoMeasures').hidden=!r
 if(r){
  const [height,outer,inner,reach,offset,roll]=r
  txt('measureHead',L('当前帧 · 自动测量','Current frame · Estimates'))
  const fields=[[L('相对髋高','Hip height'),height,'%'],[L('外小腿','Outside shin'),outer,'°'],[L('内小腿','Inside shin'),inner,'°'],[L('小腿内收','Convergence'),outer==null?null:outer-inner,'°'],[L('伸展差','Reach gap'),reach,'%'],[L('髋前后位置','Hip offset'),offset,'%'],[L('肩髋倾角差','Roll gap'),roll,'°']]
  $('projections').innerHTML=fields.filter(q=>q[1]!=null).map(([label,x,u])=>metric(label,x.toFixed(1)+u)).join('')
  txt('measureCue',outer!=null&&outer-inner>10?L('小腿向膝部靠拢，慢放检查内脚是否跟上外脚。','Shins converge. Replay to check inside-foot timing.'):offset!=null&&offset<0?L('髋部投影在踝后，结合膝角回看，不足以认定后坐。','The hip projects behind the ankles. Review knee flexion before judging balance.'):L('结合相邻帧，观察身体高度是否平顺变化。','Review adjacent frames for smooth changes in height.'))
  txt('measureHint',L('仅显示可辨的二维投影。小腿相对画面竖直线，向弯内为正。髋高、髋前后位置按腿长归一化，伸展差为外内腿髋踝直距之差除以均值。无法测量刃角或压力。','Visible projections only. Shin tilt is inward from screen vertical. Hip measurements use projected leg length. Reach is outside minus inside hip–ankle span over the mean. Edge angle and pressure are unknown.'))
 }
 const pairDeg=j=>m?deg(m[j])+' / '+deg(m[j+1]):'—'
 $('values').innerHTML=metric(L('侧倾','Lean'),m?deg(m[0]):'—')+metric(L('膝角','Knees'),pairDeg(1))+metric(L('髋角','Hips'),pairDeg(3))
 const j=t?.edges?t.edges.findIndex(x=>x>i)-1:-1
 const cues=[['换弯','Transition','观察旧弯结束后，双脚是否能平顺回到身体下方。','Watch whether the feet return smoothly under the body.'],['入弯','Initiation','看新弯开始时双手是否稳定。试着让双腿引导转向。','Watch the hands. Try to let the legs guide the new turn.'],['弯中','Shaping','对照相邻弯的侧倾峰值。练习时保持视线看向下一段路线。','Compare peak lean in adjacent turns. Keep looking ahead.'],['出弯','Finish','对照两个弯的结束位置，观察是否一侧横穿更久。','Compare the end of each arc for a longer traverse on one side.'],['释放','Release','试着逐渐屈腿释放旧弯，避免突然向上伸展。','Try a gradual flexion release without an abrupt upward movement.']]
 $('phase').innerHTML=!m?L('此帧关节识别不稳定，已隐藏骨架和角度。','Uncertain pose. Skeleton and angles hidden.'):j<0?L('仅回看画面和二维姿态，不判断阶段。','Replay and 2D pose only. Phase withheld.'):'<b>'+cues[j][+en]+L(' · 估计阶段',' · estimated')+'</b>'+cues[j][2+Number(en)]
 if(t){
 const diff=dur(t)-mid
 if(m&&j>=0&&t.full&&full.length>=2){
 const late=(t.p-t.a)/(t.b-t.a)
 let cue=''
 if(j===0||j===4){
  if(diff>.12*mid)cue=L('这个弯用时偏长。回看前后两次换弯，比较双脚经过身体下方时有没有停顿。','This turn took longer. Replay both transitions and look for a pause as the feet cross under the body.')
  if(diff<-.12*mid)cue=L('这个弯用时较短。对照较长的一侧，看出弯是否提早结束。','This turn was shorter. Compare the finish to see whether it ended earlier.')
 }else if(j===2){
  const other=full.filter(r=>r.side!==t.side)
  if(other.length){
  const gap=t.angle-median(other.map(r=>r.angle))
  cue=L('本弯峰值与反方向中位数相差 ','Peak lean differs from the opposite median by ')+deg(Math.abs(gap).toFixed(1))+L('。',' ')+L('对照骨架和镜头角度，不必追求更大的侧倾。','Check camera perspective before changing how far you lean.')
  }
 }else if(late>.6&&j===1)cue=L('侧倾峰值出现在弯的后段。对照上一弯，检查入弯是否较晚。','Lean peaked late. Compare initiation with the preceding turn.')
 if(cue)$('phase').innerHTML='<b>'+cues[j][+en]+L(' · 估计阶段',' · estimated')+'</b>'+cue
 }
 const timing=t.full&&full.length>=2?L('相对本片中位数 ','vs. median ')+(diff>0?'+':'')+sec(diff):L('不作节奏对比','Timing not compared')
 const percent=Math.round(100*(t.p-t.a)/(t.b-t.a))
 txt('compare',seasonUI.reason(t)+' · '+L('有效姿态 ','Valid ')+t.coverage+'% · '+timing+(t.full?L('。侧倾峰值出现在本弯的 ',' · Peak lean at ')+percent+'%'+L(' 处。','.'):''))
 }else txt('compare','')
 Array.from($('turns').children).forEach((b,k)=>{
   b.classList.toggle('active',k===idx)
   b.setAttribute('aria-current',String(k===idx))
 })
 replayLabels()
 if(!curve.clientWidth)return
 let [c,W,B]=context(curve);c.fillStyle='#ffffff16';if(t)c.fillRect(t.a*W/n,0,(t.b-t.a)*W/n,B);c.fillStyle='#ffffff40';c.fillRect(0,B/2,W,1)
 c.beginPath();let gap=true;f.forEach((r,k)=>{if(!r[3]){gap=true;return}c[gap?'moveTo':'lineTo'](k*W/n,B/2-r[3][0]*B/96);gap=false});c.strokeStyle='#7de5cd';c.lineWidth=2;c.stroke();c.fillStyle='#ff7349';c.fillRect(i*W/n,0,2,B)
}
function play(){
 if(!v.paused){v.pause();return}
 if(gapBox&&frame()>=gapBox.stop){jump(gapBox.start);previewStop=gapBox.stop}
 txt('playerMessage','')
 v.play().catch(err=>{
  if(err.name!=='AbortError')txt('playerMessage',L('请在支持视频的浏览器中打开完整 HTML。','Open the complete HTML in a video-capable browser.'))
 })
}
function fullReplay(){
 if(gapBox){
  gapBox.enlarge=!gapBox.enlarge
  txt('fromStart',gapBox.enlarge?L('看全景','Full view'):L('局部放大','Zoom in'))
  draw(frame())
  return
 }
 showVideo()
 lock=null;setOn('zoom',false);setOn('loop',false)
 $('speed').value='1'
 v.playbackRate=1
 jump(0)
 play()
 txt('playerMessage',L('看完整段，确认跟踪框一直跟着同一个人。','Check that the box stays on the same skier throughout.'))
}
v.onplay=v.onpause=replayLabels
v.onended=()=>{if(lock){jump(lock.a,false);play()}}
function tick(){
 if(page==='review'&&!v.seeking&&v.readyState>=2){
  if((previewStop!==null||gapBox)&&!v.paused&&frame()>=(previewStop??gapBox.stop)){
    v.pause();previewStop=null
  }
  if(lock&&!v.paused&&frame()>=lock.b-1)jump(lock.a,false)
  if(frame()!==prevFrame)draw(frame())
 }
 requestAnimationFrame(tick)
}
$('play').onclick=stage.onclick=play
$('fromStart').onclick=fullReplay
$('prev').onclick=()=>jump((requested??frame())-1)
$('next').onclick=()=>jump((requested??frame())+1)
$('seek').max=n-1
$('seek').oninput=e=>jump(+e.target.value)
curve.onclick=e=>jump(Math.round(n*e.offsetX/curve.clientWidth))
for(const k of ['zoom','bones','angles'])$(k).onclick=()=>{setOn(k,!on(k));draw(frame())}
$('loop').onclick=()=>{
 lock=lock?null:ts[idx]
 setOn('loop',!!lock)
 if(lock){jump(lock.a,false);if(v.paused)play()}
}
$('speed').onchange=e=>v.playbackRate=Number(e.target.value)
$('lang').onclick=()=>{en=!en;language()}
for(const tab of document.querySelectorAll('[data-section]'))tab.onclick=()=>switchTab(tab.dataset.section)
$('doneReview').onclick=()=>switchTab('season')
$('seePractice').onclick=()=>switchTab('plan')
document.addEventListener('skicoach-help',()=>v.pause())
document.addEventListener('keydown',e=>{
 if(gapBox||page!=='review'||e.defaultPrevented||e.isComposing||e.altKey||e.shiftKey||e.ctrlKey||e.metaKey||
   e.target.closest('dialog,input,select,textarea,button,summary,a'))return
 if(['ArrowLeft','ArrowRight',' '].includes(e.key)){
  e.preventDefault()
  if(e.key===' ')play()
  else jump((requested??frame())+(e.key==='ArrowRight'?1:-1))
 }
})
const compactPlayer=matchMedia('(max-width:830px)')
const layoutPlayer=()=>{
 $('viewOptions').open=!compactPlayer.matches
 if(page==='review'&&decoded)draw(frame())
}
$('viewOptions').ontoggle=()=>{if($('viewOptions').open&&page==='review'&&decoded)draw(frame())}
$('viewOptions').open=!compactPlayer.matches
compactPlayer.addEventListener('change',layoutPlayer)
window.onresize=()=>draw(frame())
v.onseeked=()=>{requested=null;draw(frame())}
let slowStart=false
firstPicture(v,()=>{
 slowStart=true
 txt('playerMessage',v.error?L('无法读取画面。请从应用重新打开回放或选择原片再分析。','Reopen the replay from the app or analyze the original clip again.'):
   L('第一帧还没显示。点「播放」继续读取。','The first frame is still loading. Press Play to continue.'))
 draw(frame())
})
v.onloadeddata=()=>{
 if(slowStart){txt('playerMessage','');slowStart=false}
 decoded=true
 if(requested!==null)jump(requested,false)
 else draw(frame())
}
v.playbackRate=.5
language()
const bookmark=params.get('frame')
jump(bookmark&&/^[0-9]{1,7}$/.test(bookmark)&&Number(bookmark)<n?Number(bookmark):(seasonUI.opening()||full[0]||ts[0]||{p:f.findIndex(r=>r[3])}).p)
tick()
