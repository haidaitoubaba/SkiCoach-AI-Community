<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Ski Coach 2.1 · 雪上复盘</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#eaf1f5;color:#103147;font:15px/1.6 system-ui;font-variant-numeric:tabular-nums}main{width:min(1210px,95%);margin:auto;padding:20px 0 48px}header,.row,.controls{display:flex;align-items:center;gap:9px;flex-wrap:wrap}header,.row{justify-content:space-between}header{margin-bottom:18px}header b{letter-spacing:.11em}header i{color:#007463;font-style:normal}h1{font-size:24px;margin:0}h2{font-size:17px;margin:0 0 10px}h3,p{margin:6px 0}small,footer{color:#516d7f}button,select,a{cursor:pointer;font:inherit;font-size:14px;font-weight:600;border:0;border-radius:10px;padding:8px 12px;color:#204559;background:#e8f1f5;text-decoration:none}button:hover,a:hover{filter:brightness(.94)}.active,a,#play{background:#006e63;color:white}.grid{display:grid;grid-template-columns:minmax(0,1.24fr) minmax(0,1fr);gap:16px;align-items:start}section{background:white;padding:18px;border-radius:20px;box-shadow:0 4px 20px #12365006;margin-bottom:14px}.player{background:#102f42;color:white;position:sticky;top:10px}.player button,.player select{background:#24495e;color:white}.player .active,#play{background:#7ce3c9;color:#092d36}canvas{display:block;width:100%;touch-action:manipulation}#stage{height:clamp(330px,53vh,640px);border-radius:12px;background:#082435;cursor:pointer}.controls{gap:6px;margin:10px 0}.controls button,.controls select{padding:7px 10px}.player small{color:#c1d7e0}#curve{height:72px;cursor:crosshair;background:#0a2435;border-radius:10px}input{accent-color:#8be6d1;width:100%;display:block;margin:9px 0}#time{margin-left:auto;font-size:13px}.metrics{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin:10px 0}.metrics div{background:#eff6f7;border-radius:13px;padding:11px}.metrics b{display:block;font-size:clamp(16px,1.8vw,24px);letter-spacing:-.03em}.tag{font-size:13px;color:#086657;background:#d9f6eb;font-weight:650;border-radius:20px;padding:4px 11px}.turn{width:100%;display:grid;grid-template-columns:32px 1fr 60px 78px;align-items:center;text-align:left;margin:4px 0;background:#f1f6f8}.turn em{font-style:normal;text-align:right}.bar{background:#49bba1;height:7px;border-radius:10px}.turn.active .bar{background:#9ce7d4}.turn:last-child{margin-bottom:0}#phase{background:#fff4e1;border-radius:12px;padding:12px;margin:12px 0 4px;color:#63421d}#phase b{display:block;margin-bottom:4px}details{border-top:1px solid #d6e4ec;padding:12px 0}summary{cursor:pointer;font-weight:650}details a{display:inline-block;margin:8px 0}footer{font-size:13px}#note{color:#456073}#chart{margin:8px 0}#days{columns:2;column-gap:36px}details{break-inside:avoid}#plan{margin-top:4px}video{display:none}
@media(max-width:830px){.grid{display:block}.player{position:static}#days{columns:1}main{padding-top:10px}section{padding:13px}.controls{gap:5px}.controls button{font-size:13px;padding:7px}#stage{height:42vh;min-height:270px}.metrics div{padding:8px}header{margin-bottom:10px}h1{font-size:21px}.turn{grid-template-columns:29px 1fr 53px 72px}}
</style>
<main><header><b>◢　SKI COACH <i>2.1</i></b><span class="tag" id="local"></span><button id="lang">English</button></header>
<div class="grid"><section class="player">
<video id="v" preload="auto" playsinline muted src="data:video/mp4;base64,__VIDEO__"></video>
<canvas id="stage"></canvas>
<div class="controls"><button id="play">▶</button><button id="prev">−1</button><button id="next">+1</button><select id="speed"><option>0.25</option><option selected>0.5</option><option>1</option><option>1.5</option></select>× <span id="time"></span></div>
<input type="range" min="0" step="1" value="0" id="seek">
<div class="controls"><button id="zoom" class="active"></button><button id="bones" class="active"></button><button id="angles" class="active"></button><button id="loop"></button></div>
<div class="row"><small id="chart"></small><small id="lean"></small></div><canvas id="curve"></canvas>
</section>
<div><section><h1 id="summary"></h1><div class="metrics" id="stats"></div><p id="note"></p><small id="quality"></small></section>
<section><div class="row"><h2 id="current"></h2><span class="tag" id="state"></span></div><div class="metrics" id="values"></div><small id="axis"></small><div id="phase"></div><p id="compare"></p></section>
<section><h2 id="list"></h2><small id="legend"></small><div id="turns"></div><small id="edge"></small></section></div></div>
<section id="autoMeasures"><h2 id="measureHead"></h2><div class="metrics" id="projections"></div><p id="measureCue"></p><small id="measureHint"></small></section>
<section id="plan"><h2 id="training"></h2><p id="focus"></p><div id="days"></div></section><footer id="foot"></footer></main>
<script>
const d=__DATA__,f=d.frames,n=f.length,ts=d.turns,full=ts.filter(t=>t.full),$=id=>document.getElementById(id),v=$('v'),stage=$('stage'),curve=$('curve')
let en=false,idx=-1,lock=null,prevFrame=-1
const L=(a,b)=>en?b:a,pair=a=>a[+en],txt=(k,s)=>$(k).textContent=s,on=k=>$(k).classList.contains('active'),dur=t=>(t.b-t.a)/30
const metric=(name,val)=>'<div><small>'+name+'</small><b>'+val+'</b></div>'
const median=a=>{let s=[...a].sort((a,b)=>a-b);return (s[Math.floor((s.length-1)/2)]+s[Math.floor(s.length/2)])/2}
const mid=median(full.map(dur)),short=[...full].sort((a,b)=>dur(a)-dur(b))[0],long=[...full].sort((a,b)=>dur(b)-dur(a))[0]
const delta=full.length>1?dur(long)-dur(short):0,variable=delta>.18*mid
const id=t=>'T'+String(ts.indexOf(t)+1).padStart(2,'0'),sec=x=>x.toFixed(2)+' s',deg=x=>x==null?'—':x+'°'
const frame=()=>Math.min(n-1,Math.floor(v.currentTime*30+.001))
const active=i=>ts.findIndex(t=>t.a<=i&&t.b>i)
function jump(i,pause=true){if(pause)v.pause();i=Math.max(0,Math.min(n-1,i));if(lock&&! (i>=lock.a&&i<lock.b))lock=ts[active(i)];v.currentTime=(i+.05)/30;draw(i)}
function language(){
 document.documentElement.lang=L('zh-CN','en');document.title='Ski Coach 2.1 · '+L('雪上复盘','Run review')
 for(const [k,a,b] of [['local','本机自动分析','Local analysis'],['lang','English','简体中文'],['summary','滑行概览','Run overview'],['list','逐弯回看','Review each turn'],['legend','点击跳到倾斜峰值 · 横条表示时长','Select a peak · bars show duration'],['edge','* 首尾或证据不足，仅供回看，不计入节奏。','* Clip edges or limited evidence. Excluded from timing.'],['zoom','跟随','Follow'],['bones','骨架','Pose'],['angles','角度','Angles'],['loop','单弯循环','Loop turn'],['chart','身体侧倾 · 点击定位','Body lean · click to seek'],['axis','膝角、髋角按画面左 / 右排列，单位为度。','Knees and hips in degrees, screen left / right.'],['training','六个雪日 · 练习建议','Six days on snow'],['foot','单机位二维估计。弯界来自肩踝连线方向变化，五阶段为估计窗口。画面左右不等于滑雪者左右，无法据此确定立刃角、脚底压力、点杖时机或 CSIA 等级。分享前留意同场人员。','Single-view estimates. Turns use shoulder-to-ankle lean reversals. Phase windows are approximate. Screen sides differ from anatomical sides. Edge angle, pressure, pole timing and CSIA level are not determined. Check for bystanders before sharing.']])txt(k,L(a,b))
 $('stats').innerHTML=metric(L('片段','Segments'),ts.length)+metric(L('可比较','Comparable'),full.length)+metric(L('时长中位数','Median turn'),full.length?sec(mid):'—')
 txt('quality',L('有效姿态 ','Usable poses ')+d.valid+' / '+n+' · '+(100*d.valid/n).toFixed(1)+'%')
 txt('note',full.length<2?L('可比较的弯不足两个。请先确认跟踪对象和完整度。','Fewer than two comparable turns. Check tracking and framing.'):L(id(long)+' 用时 '+sec(dur(long))+'，比 '+id(short)+' 长 '+sec(delta)+'。'+(variable?'先回看两次换弯，检查是否有一次在横坡等待更久。':'这组转弯用时较接近，试着保持相同节奏。'),id(long)+' took '+sec(dur(long))+', '+sec(delta)+' longer than '+id(short)+'. '+(variable?'Compare the transitions for a longer traverse.':'Keep the same rhythm on the next run.')))
 $('turns').replaceChildren()
 for(const t of ts){let b=document.createElement('button');b.className='turn';b.innerHTML='<b>'+id(t)+'</b><div class="bar" style="width:'+100*dur(t)/Math.max(...ts.map(dur))+'%"></div><em>'+(t.side<0?'↖':'↗')+deg(Math.round(t.angle))+'</em><em>'+dur(t).toFixed(2)+'s'+(t.full?'':'*')+'</em>';b.onclick=()=>{jump(t.p);if(innerWidth<=830)stage.scrollIntoView({block:'start'})};$('turns').append(b)}
 $('loop').disabled=!ts.length
 txt('focus',!full.length?L('以下为通用练习。下次尽量录下完整连续的弯。','General drills. Film complete linked turns next time.'):variable?L('先练等宽走廊弯，下次在相近坡度比较完整弯的时长差。','Start with fixed-width turns. Compare duration spread on a similar slope next time.'):L('先练平顺释放，再检查能否保持节奏。','Start with a smooth release and check your rhythm.'))
 $('days').innerHTML=(variable?[5,3,0,1,2,4]:[3,0,1,5,2,4]).map((k,i)=>{let q=d.drills[k];return '<details '+(i===0?'open':'')+'><summary>0'+(i+1)+'　'+pair(q.name)+'</summary><p>'+pair(q.volume)+'</p><ol>'+q.steps.map(s=>'<li>'+pair(s)+'</li>').join('')+'</ol><b>'+L('自检','Check')+'</b> · '+pair(q.pass)+'<p>'+pair(q.error)+'</p><a target="_blank" rel="noopener noreferrer" href="https://www.youtube.com/watch?v='+q.video+'">'+L('动作示范','Watch drill')+' ↗</a></details>'}).join('')
 prevFrame=-1;draw(frame())
}
function context(c){let r=Math.min(2,devicePixelRatio),w=c.clientWidth,h=c.clientHeight;if(c.width!==Math.round(w*r)||c.height!==Math.round(h*r)){c.width=Math.round(w*r);c.height=Math.round(h*r)}let g=c.getContext('2d');g.setTransform(r,0,0,r,0,0);g.clearRect(0,0,w,h);return [g,w,h]}
function draw(i){
 prevFrame=i;idx=active(i);let t=ts[idx],[x,y,h,m,pts]=f[i], [g,w,H]=context(stage)
 const z=on('zoom')?Math.min(H/(h*1.75),w/(h*1.72)):Math.min(w/d.width,H/d.height)
 const X=on('zoom')?w/2-x*z:(w-d.width*z)/2,Y=on('zoom')?H/2-y*z:(H-d.height*z)/2
 if(v.readyState>=2)g.drawImage(v,X,Y,d.width*z,d.height*z)
 const point=p=>[X+(x+(p[0]-160)*h/168)*z,Y+(y+(p[1]-148)*h/168)*z]
 function line(a,b,color,size){g.lineWidth=size;g.strokeStyle=color;g.beginPath();g.moveTo(...a);g.lineTo(...b);g.stroke()}
 function label(s,u,b){g.font='bold 13px system-ui';const len=g.measureText(s).width+16;u=Math.min(w-len-4,Math.max(3,u));g.fillStyle='#082839e6';g.fillRect(u,b,len,26);g.fillStyle='#fff';g.fillText(s,u+8,b+18)}
 if(m&&on('bones')){
 for(const [a,b] of [[1,2],[1,3],[3,5],[2,4],[4,6],[1,7],[2,8],[7,8],[7,9],[9,11],[8,10],[10,12]])if(pts[a]&&pts[b]){let A=point(pts[a]),B=point(pts[b]);line(A,B,'#0b2938aa',4.5);line(A,B,b>8?'#ffc765':'#4dfbd9',2.6)}
 for(const p of pts)if(p){g.beginPath();g.arc(...point(p),3.4,0,2*Math.PI);g.fillStyle='#fff';g.fill()}
 }
 if(m&&on('angles'))for(let j=0;j<2;j++)if(m[1+j]!=null){let [u,b]=point(pts[9+j]);if(h*z>50)label(deg(m[1+j]),u+(j?16:-66),b-12)}
 if(!on('zoom')&&m){g.strokeStyle='#008975';g.lineWidth=2;g.strokeRect(X+(x-h*.57)*z,Y+(y-h*.68)*z,h*z*1.14,h*z*1.36)}
 label((t?id(t)+'   ':'')+(!m?L('需复核','Check frame'):L('身体侧倾 ','Lean ')+deg(m[0])),10,10)
 txt('time',(i/30).toFixed(2)+' / '+sec(n/30));$('seek').value=i
 txt('lean',m?deg(m[0]):'—');txt('current',t?id(t)+'  ·  '+sec(t.a/30)+' – '+sec(t.b/30):L('未识别连续转弯','No linked turns detected'))
 txt('state',!m?L('暂不测量','No reading'):t?(t.side>0?L('画面向右','Screen right'):L('画面向左','Screen left')):L('姿态','Pose'))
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
 let a=t?(i<=t.p?(i-t.a)/Math.max(1,t.p-t.a)*.5:.5+(i-t.p)/Math.max(1,t.b-t.p)*.5):0
 let j=a<.14?0:a<.35?1:a<.65?2:a<.87?3:4
 const cues=[['换弯','Transition','观察旧弯结束后，双脚是否能平顺回到身体下方。','Watch whether the feet return smoothly under the body.'],['入弯','Initiation','看新弯开始时双手是否稳定。试着让双腿引导转向。','Watch the hands. Try to let the legs guide the new turn.'],['弯中','Shaping','对照相邻弯的侧倾峰值。练习时保持视线看向下一段路线。','Compare peak lean in adjacent turns. Keep looking ahead.'],['出弯','Finish','对照两个弯的结束位置，观察是否一侧横穿更久。','Compare the end of each arc for a longer traverse on one side.'],['释放','Release','试着逐渐屈腿释放旧弯，避免突然向上伸展。','Try a gradual flexion release without an abrupt upward movement.']]
 $('phase').innerHTML=!m?L('此帧关节识别不稳定，已隐藏骨架和角度。','Uncertain pose. Skeleton and angles hidden.'):!t?L('仅显示二维姿态。','2D pose only.'):'<b>'+cues[j][+en]+L(' · 估计阶段',' · estimated')+'</b>'+cues[j][2+Number(en)]
 if(t){
 const diff=dur(t)-mid
 if(m&&t.full&&full.length>=2){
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
 txt('compare',L('有效姿态 ','Valid ')+t.coverage+'% · '+timing+(t.full?L('。侧倾峰值出现在本弯的 ',' · Peak lean at ')+percent+'%'+L(' 处。','.'):''))
 }else txt('compare','')
 Array.from($('turns').children).forEach((b,k)=>b.classList.toggle('active',k===idx))
 let [c,W,B]=context(curve);c.fillStyle='#ffffff16';if(t)c.fillRect(t.a*W/n,0,(t.b-t.a)*W/n,B);c.fillStyle='#ffffff40';c.fillRect(0,B/2,W,1)
 c.beginPath();let gap=true;f.forEach((r,k)=>{if(!r[3]){gap=true;return}c[gap?'moveTo':'lineTo'](k*W/n,B/2-r[3][0]*B/96);gap=false});c.strokeStyle='#7de5cd';c.lineWidth=2;c.stroke();c.fillStyle='#ffbc65';c.fillRect(i*W/n,0,2,B)
}
function play(){if(v.paused)v.play();else v.pause()}
v.onplay=()=>txt('play','Ⅱ');v.onpause=()=>txt('play','▶')
v.onended=()=>{if(lock){jump(lock.a,false);v.play()}}
function tick(){if(lock&&!v.paused&&frame()>=lock.b-1&&!v.seeking)jump(lock.a,false);if(frame()!==prevFrame)draw(frame());requestAnimationFrame(tick)}
$('play').onclick=stage.onclick=play;$('prev').onclick=()=>jump(frame()-1);$('next').onclick=()=>jump(frame()+1)
$('seek').max=n-1;$('seek').oninput=e=>jump(+e.target.value);curve.onclick=e=>jump(Math.round(n*e.offsetX/curve.clientWidth))
for(const k of ['zoom','bones','angles'])$(k).onclick=()=>{$(k).classList.toggle('active');draw(frame())}
$('loop').onclick=()=>{lock=lock?null:ts[idx];$('loop').classList.toggle('active',!!lock);if(lock){jump(lock.a,false);v.play()}}
$('speed').onchange=e=>v.playbackRate=Number(e.target.value)
$('lang').onclick=()=>{en=!en;language()}
window.onresize=()=>draw(frame());v.onseeked=()=>draw(frame());v.onloadeddata=()=>draw(frame());v.playbackRate=.5
language();jump((full[0]||ts[0]||{p:f.findIndex(r=>r[3])}).p);tick()
</script></html>
