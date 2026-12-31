<style>
[hidden]{display:none!important}
#views{background:#ffffff;border-bottom:1px solid var(--line)}
#views .wrap{justify-content:flex-start;min-height:46px;gap:22px}
#views button{border:0;border-radius:0;border-bottom:3px solid transparent;padding:11px 2px;color:#617587}
#views button.on{color:#00716b;border-color:var(--a)}
#modelControls{display:flex;flex-wrap:wrap;align-items:center;gap:10px;margin-bottom:12px}
#modelControls small{flex:1;min-width:150px}
#reviewGrid{grid-template-columns:minmax(0,1.6fr) minmax(365px,1fr)}
#pose .view canvas{aspect-ratio:1.03;object-fit:cover}
.modelName{display:flex;align-items:center;gap:7px;font-size:14px;font-weight:650;margin-bottom:10px}
#pose .actions{margin:8px 0 3px}
#pose .controls{margin:5px 0}
#strip{width:100%;height:26px;display:block;cursor:pointer;touch-action:none;border-radius:4px}
#pclock{font-size:12px;white-space:nowrap}
#pstat{background:#e5f6f3;color:var(--a);padding:4px 8px;border-radius:7px;font-weight:600;font-size:12px}
#pstat[data-tone="warn"]{background:#fff0e1;color:#984a10}
#pose .meta{margin-top:9px}
#pose .meta b{font-size:14px}
#pose .live{display:grid;grid-template-columns:1fr 1fr;gap:8px;margin:12px 0}
#pose .live div{font-size:12px;line-height:1.7;padding:7px 12px;border-radius:9px;background:#edf6f6;color:var(--a)}
#pose .live div+div{background:#fff2e7;color:var(--b)}
#pose .live b{font-size:18px;display:block;line-height:1.2}
#joints{font-size:13px}
.jrow{display:grid;grid-template-columns:1.08fr 1fr 1fr;align-items:center;border-bottom:1px solid #edf1f3;padding:5px 0;gap:5px}
.jrow button{padding:6px 2px;min-height:28px;text-align:center;font-size:12px;line-height:1.3;font-weight:600;border-color:transparent;background:#e8f6f2;color:#076860}
.jrow button.rev{background:#fff0df;color:#a14e12}
.jrow button.na{color:#5b7280;background:#f1f4f7}
.jrow button.sel{border-color:#1b4963;box-shadow:0 0 0 1px #1b4963}
#jinfo{font-size:13px;min-height:52px;margin:10px 0}
#plays{display:flex;gap:7px;flex-wrap:wrap;margin:10px 0}
#plays button{font-size:12px;padding:5px 9px}
#plays button:hover{background:#edf8f7}
#pfoot{padding:12px 0 26px}
#bench{display:grid;grid-template-columns:repeat(4,1fr);gap:10px;margin:12px 0}
#bench div{padding:12px;border-radius:12px;background:#f0f5f8}
#bench div:first-child{background:#e6f6f4;color:var(--a)}
#bench div:nth-child(2){background:#fff1e5;color:var(--b)}
#bench b{display:block;font-size:25px}#bench small{font-size:12px}
#pside{padding:16px}
#ptoggle{background:var(--a);color:white;min-width:38px;height:38px;border-radius:50%}
#pseek{accent-color:var(--a)}
#checks{font-size:14px}
#checks table{width:100%;margin-top:12px;border-collapse:collapse;text-align:left}
#checks td,#checks th{padding:8px 4px;border-bottom:1px solid var(--line)}
#checks .sub{margin-top:9px}
#paneTip{margin:8px 0}
@media(max-width:940px){#reviewGrid{grid-template-columns:1fr}#bench{grid-template-columns:1fr 1fr}}
@media(max-width:600px){#bench div{padding:9px;font-size:12px}#bench b{font-size:21px}#views .wrap{gap:16px}#views button{font-size:13px}#pose .actions{display:flex;gap:8px}#pose .actions label{font-size:12px}#ptoggle{min-width:31px;height:31px}#pclock{font-size:11px}.modelName{font-size:12px;gap:4px}#pose .meta b{font-size:12px}#pose .meta{margin:6px 0}#checks{font-size:12px}#pTurn{width:100%}#pose .stamp{font-size:10px}#pstat{font-size:11px}}
</style>
<nav id="views"><div class="wrap"><button id="toPose"></button><button id="toCycle"></button></div></nav>
<main id="pose">
<div class="row intro"><div><h1 id="pTitle"></h1><p class="sub" id="pSubtitle"></p></div><select id="pTurn"></select></div>
<div class="grid" id="reviewGrid">
<section class="card player">
<div class="pair" id="compare"></div>
<div class="row meta"><b id="where"></b><span id="pstat"></span></div>
<canvas id="strip"></canvas>
<div class="controls"><button id="ptoggle"></button><button id="pback">‹</button><button id="pnext">›</button><input id="pseek" type="range" min="0" step="1"><b id="pclock"></b><select id="pspeed" aria-label="Speed"><option>0.25×</option><option selected>0.5×</option><option>1×</option></select></div>
<div class="tools"><div class="actions" id="plabels"></div><div class="sub" id="phelp"></div></div>
</section>
<section class="card" id="pside">
<div class="row"><h2 id="jointTitle"></h2><small id="junit"></small></div>
<div class="live"><div><span id="leanA"></span><b id="oldA"></b></div><div><span id="leanB"></span><b id="newA"></b></div></div>
<div id="joints"></div><p id="jinfo"></p>
<div class="row"><h3 id="inspect"></h3><button id="cross" class="smallbtn"></button></div>
<div id="plays"></div><p id="pwhy" class="sub"></p>
</section>
</div>
<section class="card wide"><div class="row"><h2 id="result"></h2><small id="count"></small></div><div id="bench"></div><p id="pdetail"></p><p class="tip" id="benchTip"></p></section>
<section class="card wide" id="followCard"><div class="row"><h2 id="followTitle"></h2><button class="smallbtn" id="worst"></button></div><p id="followText" style="margin:9px 0"></p><p id="followNote" class="sub"></p></section>
<section class="card wide" id="checks"></section>
<details class="card wide"><summary id="pmethod"></summary><div id="prules"></div></details>
<footer id="pfoot"></footer>
</main>
<script>
;(()=>{
const audit=run.audit, total=audit.total, turns=[...run.turns,...run.extra].sort((a,b)=>a.number-b.number)
const frames=turns.flatMap(t=>t.frames.map((src,i)=>({t,i,src,state:t.state[i]})))
$('views').after($('cycles'))
$('cycles').hidden=true
let pos=run.focus,playing=false,handle,start,selected=5,model=run.route?2:0
const flags={skeleton:true,stack:false,checked:false,highlight:true,repeat:false}
if(run.follow)flags.track=false
const labels=()=>tr(['肩','肘','腕','髋','膝','踝'],['Shoulder','Elbow','Wrist','Hip','Knee','Ankle'])
const stateText=()=>en?{blocked:'Possible occlusion',agree:'Core aligned',review:'Core disagreement',new:'Model B only',old:'Archive only',missing:'Insufficient pose'}:{blocked:'疑似遮挡',agree:'核心点一致',review:'核心点分歧',new:'仅新模型可用',old:'仅旧版可用',missing:'姿态不足'}
const palette={agree:'#299990',blocked:'#a7475f',review:'#e89a40',new:'#547bb9',old:'#8b74ad',missing:'#a3b3bc'}
const base=list.map(t=>[t.poses,t.metrics])
const pcache=new Map()
const line=(g,u,v,c,w)=>{g.strokeStyle=c;g.lineWidth=w;g.lineCap='round';g.beginPath();g.moveTo(...u);g.lineTo(...v);g.stroke()}
const dot=(g,u,c,w)=>{g.beginPath();g.arc(...u,w,0,2*Math.PI);g.fillStyle=c;g.fill()}
const xy=(p,j)=>p&&p[2*j]!=null?[310+(p[2*j]-160)*620/302.4,310+(p[2*j+1]-148)*620/302.4]:null
function pic(n){
 if(!pcache.has(n)){
  const im=new Image()
  im.onload=()=>{if(n===pos)draw()}
  im.src='data:image/webp;base64,'+frames[n].src
  pcache.set(n,im)
  if(pcache.size>50)pcache.delete(pcache.keys().next().value)
 }
 return pcache.get(n)
}
function draw(){
 const im=pic(pos),{t,i}=frames[pos],models=[t.poses[i],t.secondary[i]]
 for(let k=0;k<2;k++){
  const g=$('pview'+k).getContext('2d')
  if(!im.complete||!im.naturalWidth){g.clearRect(0,0,620,620);continue}
  g.drawImage(im,0,0,620,620)
  if(flags.track){
   const [u,v,h,detected]=k?run.follow.path[pos]:[0,0,1,1]
   const scale=620/1.8, x=310+u*scale,y=310+v*scale,half=h*scale/2
   g.save()
   g.lineWidth=3;g.strokeStyle=k?'#ffb155':'#29d9c5'
   if(!detected)g.setLineDash([10,6])
   g.strokeRect(x-half,y-half,half*2,half*2)
   line(g,[x-10,y],[x+10,y],g.strokeStyle,3)
   line(g,[x,y-10],[x,y+10],g.strokeStyle,3)
   g.restore()
  }
  const layer=(m,secondary)=>{
   const p=models[m],col=m?'#ffac48':'#51feea'
   if(!p)return
   const pt=j=>flags.checked&&!xy(t.checked[i],j)?null:xy(p,j)
   g.save()
   if(secondary){g.setLineDash([9,7]);g.globalAlpha=.85}
   if(flags.skeleton||secondary){
    for(const [u,v] of bones){
     const a=pt(u),b=pt(v);if(!a||!b)continue
     line(g,a,b,'#102139ae',6.7);line(g,a,b,col,3.6)
    }
    if(!secondary)for(let j=1;j<=12;j++){
     const a=pt(j);if(!a)continue
     dot(g,a,'#0c2138',6);dot(g,a,col,4)
    }
   }
   if(!secondary)for(let j=1;j<=12;j++){
    const a=pt(j),b=xy(models[1-m],j)
    if(!a)continue
    if(flags.highlight&&b&&!xy(t.checked[i],j)){
     line(g,a,b,'#6b133b',5);line(g,a,b,'#ff90bb',3);dot(g,a,'#e03868',6)
    }
    if(selected===j){
     g.beginPath();g.arc(...a,14,0,Math.PI*2);g.strokeStyle='#102139';g.lineWidth=6;g.stroke()
     g.strokeStyle='#fff';g.lineWidth=3;g.stroke()
    }
   }
   g.restore()
  }
  if(flags.stack)layer(1-k,true)
  layer(k,false)
 }
}
function strip(){
 const c=$('strip'),w=c.clientWidth,h=26
 if(!w)return
 if(c.width!==w*2){c.width=2*w;c.height=52}
 const g=c.getContext('2d')
 g.setTransform(2,0,0,2,0,0)
 g.clearRect(0,0,w,h)
 frames.forEach((f,j)=>{g.fillStyle=palette[f.state];g.fillRect(w*j/total,3,w/total+1,20)})
 for(const t of turns){
  const x=t.edges[0]*w/total
  line(g,[x,3],[x,23],'white',1.5)
  g.fillStyle='#fff';g.font='bold 11px system-ui';g.fillText(t.number,x+5,17)
 }
 const x=pos*w/total
 line(g,[x,2],[x,24],'white',5);line(g,[x,1],[x,25],'#102d41',2.8)
}
function current(){
 const {t,i,state}=frames[pos], q=t.quality[i]
 const filtered=flags.checked
 for(let k=0;k<2;k++){
  const p=k?t.secondary[i]:t.poses[i]
  const count=Array.from({length:12},(_,j)=>xy(p,j+1)&&(!filtered||xy(t.checked[i],j+1))).filter(Boolean).length
  txt('shown'+k,count?tr('可见 ','Visible ')+count+'/12':tr('无可用点','No valid points'))
  const usable=!filtered||[1,2,7,8,11,12].every(j=>xy(t.checked[i],j))
  const vals=k?t.yMetrics[i]:t.metrics[i]
  txt(k?'newA':'oldA',[0,1].map(m=>usable&&vals[m]!=null?vals[m].toFixed(1)+'°':'—').join(' / '))
 }
 txt('where',name(t)+' · '+stages()[stage(t,i)]+' · F'+pos+(flags.track?' · Δ '+run.follow.path[pos][4].toFixed(1)+'%':''))
 txt('pstat',stateText()[state]);$('pstat').dataset.tone=state==='agree'?'':'warn'
 $('pTurn').value=t.number
 $('pseek').value=pos;txt('pclock',(pos/30).toFixed(2)+' s')
 for(let j=1;j<=12;j++){
  const b=$('j'+j),[score,delta,blocked]=q[j]
  b.className=(delta==null?'na':xy(t.checked[i],j)?'':'rev')+(j===selected?' sel':'')
  b.textContent=blocked?tr('遮挡','Overlap'):delta==null?'—':delta.toFixed(1)+'%'
 }
 const [score,delta,blocked]=q[selected],good=xy(t.checked[i],selected)
 const reason=blocked?tr('其他人框重叠','Other box overlap'):!xy(t.secondary[i],selected)?tr('新模型点未通过筛选','New point withheld'):!t.poses[i]?tr('旧版缺失','Archive unavailable'):good?tr('两者一致','Within tolerance'):tr('分歧，需复核','Check disagreement')
 txt('jinfo',(selected%2?tr('画面左','Screen left '):tr('画面右','Screen right '))+labels()[Math.floor((selected-1)/2)]+' · '+reason+' · '+tr('新模型原始分 ','Raw Model B score ')+score.toFixed(2))
 txt('pwhy',({agree:tr('两套模型的双肩、双髋与双踝均在容差内。手腕等其他点仍需单独检查。','Shoulders, hips and ankles agree. Check the remaining points separately.'),blocked:tr('检测到其他人框与关节重叠，隐藏可能受影响的新模型点。','Another detection overlaps the target. Affected Model B points are hidden.'),review:tr('查看橙色读数。粉线连接同一画面位置排序的两套关节估计。','Check amber readings. Pink links show differences between screen-ordered points.'),new:tr('旧版无有效姿态。右侧为单模型候选，不能当作双模型验证结果。','Only a Model B candidate is available. Cross-checking is unavailable.')}[state])||tr('可用信息不足，回看原画面。','Inspect the raw frame.'))
 $('cross').disabled=!run.turns.includes(t)
 strip();draw()
 for(let j=1;j<6&&j+pos<total;j++)pic(pos+j)
}
function playLabel(){
 txt('ptoggle',playing?'Ⅱ':'▶')
 $('pseek').setAttribute('aria-label',tr('视频帧','Frame'));$('pnext').title=tr('下一帧','Next frame');$('pback').title=tr('上一帧','Previous frame')
 $('ptoggle').setAttribute('aria-label',playing?tr('暂停','Pause'):tr('同步播放','Play'))
}
function stop(){playing=false;cancelAnimationFrame(handle);playLabel()}
function jump(n){stop();pos=Math.min(total-1,Math.max(0,n));current()}
function animate(now){
 const n=Math.floor((now-start)*.03*parseFloat($('pspeed').value))
 if(n>=total){
  if(!flags.repeat)return jump(total-1)
  start=now;pos=0;current()
 }else if(pos!==n){pos=n;current()}
 handle=requestAnimationFrame(animate)
}
function play(){
 if(playing)return stop()
 if(pos===total-1)pos=0
 playing=true;playLabel();start=performance.now()-pos/(.03*parseFloat($('pspeed').value))
 handle=requestAnimationFrame(animate)
}
function changeModel(){
 model=+$('dataSource').value
 list.forEach((t,i)=>{
  t.poses=model===0?base[i][0]:model===1?t.secondary:t.checked
  t.metrics=model===0?base[i][1]:model===1?t.yMetrics:t.cMetrics
 })
 txt('sourceHelp',tr(['归档骨架与角度，保留原始缺口。','仅显示通过筛选的 Model B 关节，单模型点仍需复核。','保留双模型一致的旧版关节。板轴始终沿用人工标记。'],['Archived estimates and gaps.','Filtered Model B joints. Single-model estimates need review.','Retain supported archive points. Ski axes stay manually annotated.'])[model])
 refresh()
}
function view(pose){
 stop();pause()
 $('pose').hidden=!pose;$('cycles').hidden=pose
 $('toPose').classList.toggle('on',pose);$('toCycle').classList.toggle('on',!pose)
 if(pose)current();else show()
}
function switchToCycle(){
 const {t,i}=frames[pos],n=run.turns.indexOf(t)
 if(n<0)return
 select(0,n);progress=position(choose(0),i);view(false)
}
function localize(){
 txt('toPose',tr('模型对照','Pose comparison'))
 txt('toCycle',tr('转弯周期','Turn cycles'))
 txt('pTitle',tr('同帧姿态对照','Same-frame pose comparison'))
 txt('pSubtitle',[run.id,lang(run.task),lang(run.view),'30 fps'].join('   /   '))
 $('pTurn').replaceChildren(...turns.map(t=>new Option(name(t)+' · '+side(t)+(run.turns.includes(t)?'':tr(' · 不完整',' · Partial')),t.number)))
 $('pTurn').setAttribute('aria-label',tr('转弯','Turn'))
 txt('tag0',tr('旧版','1.0'));txt('tag1',tr('新模型','New'))
 txt('jointTitle',tr('关节位置差','Joint offsets'))
 txt('junit',tr('占跟踪身高比例','% of tracked height'))
 for(const k of [0,1])txt(k?'leanB':'leanA',(k?'Model B':'Archive A')+tr(' · 躯干 / 下肢',' · Torso / legs'))
 fill('joints','<div class="jrow sub"><span>'+tr('选点查看','Inspect')+'</span><center>'+tr('画面左','Left')+'</center><center>'+tr('画面右','Right')+'</center></div>'+labels().map((s,j)=>'<div class="jrow"><span>'+s+'</span><button id="j'+(j*2+1)+'"></button><button id="j'+(j*2+2)+'"></button></div>').join(''))
 for(let j=1;j<=12;j++)$('j'+j).onclick=()=>{selected=j;current()}
 txt('inspect',tr('重点回看','Frame examples'))
 txt('cross',tr('在周期里看 ↗','View in cycle ↗'))
 fill('plabels',Object.keys(flags).map((k,i)=>'<label><input type="checkbox" id="p_'+k+'" '+(flags[k]?'checked':'')+'>'+tr(['骨架','叠加对方','仅一致点','分歧标记','循环','追踪框'],['Skeleton','Overlay','Agreed only','Mark gaps','Loop','Track boxes'])[i]+'</label>').join(''))
 for(const k of Object.keys(flags))$('p_'+k).onchange=()=>{flags[k]=$('p_'+k).checked;current()}
 txt('phelp',tr('点彩条定位。绿为核心点一致，橙为分歧，蓝为仅新模型可用，红为疑似遮挡。左右键逐帧，空格播放。','Seek on the strip. Teal agrees, amber differs, blue is Model B only, red flags overlap. Arrows step, space plays.'))
 txt('result',tr('全片识别结果','Full clip results'));txt('count',total+tr(' 帧 · 含不完整弯',' frames including partial turns'))
 fill('bench',[audit.old,audit.new,audit.matched,audit.onlyNew].map((v,i)=>'<div>'+tr(['旧版有效帧','新模型核心点可用','六个核心点一致','仅新模型可用'],['Archive valid','Model B core usable','Six points agree','Model B only'])[i]+'<b>'+v+'</b><small>'+(v/total*100).toFixed(1)+'% '+tr('占全片','of clip')+'</small></div>').join(''))
 const med=audit.median
 txt('pdetail',tr('双方可比 '+audit.paired+' 帧，核心点分歧 '+(audit.paired-audit.matched)+' 帧。','Both usable in '+audit.paired+' frames, with '+(audit.paired-audit.matched)+' core disagreements. ')+(med.length?tr('躯干和下肢倾角的绝对差中位数分别为 ','Median absolute torso and leg differences are ')+med[0]+'° / '+med[1]+'°。':''))
 txt('benchTip',tr('覆盖率不代表准确率。旧版使用原归档的整帧筛选，新模型要求双肩、双髋和双踝均可用。两套模型共用原来的跟踪区域，可能同时出错。','Coverage is not accuracy. Archived frame filtering differs from the six-joint Model B test. Both models share the original tracked crop and can fail together.'))
 $('followCard').hidden=!run.follow
 if(run.follow){
  const f=run.follow
  txt('followTitle',tr('独立追踪测试 · 仅给首帧位置','Independent tracking · first-frame seed only'))
  txt('followText',tr('独立检出 '+f.detected+' / '+total+' 帧。相对旧跟踪中心，偏移中位数为身高的 '+f.median+'%，第 95 百分位为 '+f.p95+'%。','Detections in '+f.detected+' / '+total+' frames. Center offsets from archived tracking, as a fraction of tracked height, are '+f.median+'% median and '+f.p95+'% at the 95th percentile.'))
  txt('followNote',tr('勾选「追踪框」对照旧位置（左）和独立跟踪（右）。方框按各自估计身高绘制，虚线代表预测。偏移不等于真实误差，骨架比较仍采用同一裁剪区域。','Track boxes compare archived (left) and independently followed (right) centers and scales. Dashes indicate prediction. Offsets are not ground-truth errors. Poses still use identical crops.'))
  txt('worst',tr('回看最大偏移','Inspect largest offset')+' · F'+f.worst)
  $('worst').onclick=()=>{flags.track=true;$('p_track').checked=true;jump(f.worst);$('reviewGrid').scrollIntoView()}
 }
 const c=audit.check
 $('checks').hidden=!c
 if(c)fill('checks','<h2>'+tr('腕踝落点抽查','Wrist and ankle spot check')+'</h2><p class="sub">'+tr('先看不带骨架的 320 × 320 裁剪图，目测标点。抽看 '+c.sampled+' 帧，其中 '+c.frames+' 帧有可配对的点。表中为到目测点的距离中位数，越低越接近。','Visual labels placed on plain 320 × 320 crops. '+c.frames+' of '+c.sampled+' sampled frames had paired points. Lower median distance means closer to the visual estimate.')+'</p><table><tr><th>'+tr('部位','Joint')+'</th><th>n</th><th>Archive A</th><th>Model B</th></tr>'+c.groups.map((g,j)=>'<tr><td>'+labels()[j?5:2]+'</td><td>'+g.n+'</td><td>'+fmt(g.median[0])+' px</td><td>'+fmt(g.median[1])+' px</td></tr>').join('')+'</table><p class="sub">'+tr('样本少且带有目测误差，不能据此判定哪套模型整体更准。','Small visual sample with label uncertainty. No overall accuracy ranking.')+'</p>')
 txt('pmethod',tr('跟踪、筛选与分歧判据','Tracking and filtering rules'))
 const rules=tr([
 '沿用原片的人物位置与尺度，以候选框、髋部连续性和尺寸选择目标。遇到候选过近、其他框覆盖关节或快速孤立跳点时，保留缺口。新模型原始分低于 0.55 的点不显示。',
 '双侧关节按画面横坐标排序，交叉时可能交换。两套估计的平面距离不超过跟踪身高的 6% 则标为一致。这是复核阈值，并非准确概率。白圈为选中点，粉线为超过阈值的差异。',
 '仅一致点保留各自位置。周期分析中的交叉验证模式保留获得支持的旧版坐标。仅有一个模型识别的帧不补入交叉验证结果。上方角度为向弯内为正的二维投影。'
 ],[
 'Existing tracked crops seed subject selection by box scale and hip continuity. Ambiguous matches, overlapping points, isolated jumps and Model B scores below 0.55 are withheld.',
 'Pairs follow screen order and may swap during crossings. Agreement means a 2D offset within 6% of tracked height, not a calibrated probability. White rings mark selected joints. Pink links mark disagreement.',
 'Agreed only shows both original positions. Cross-check in the cycle tab keeps supported archive positions without filling gaps from one model. Signed angles are 2D, positive inward.'
 ])
 fill('prules',rules.map(x=>'<p>'+x+'</p>').join(''))
 txt('pfoot',tr('本机离线复盘 · 无声跟踪画面 · 画面侧别与原片一致','Local silent replay · Original screen directions'))
 txt('backPose',tr('同帧核对 A ↗','Inspect A ↗'))
 $('dataSource').replaceChildren(...tr(['Archive A','Model B','双模型交叉验证'],['Archive A','Model B','Cross-checked']).map((s,i)=>new Option(s,i)))
 $('dataSource').value=model
 fill('plays','')
 for(const state of ['new','review','blocked','agree','old','missing']){
  const pool=frames.map((f,n)=>f.state===state?n:-1).filter(n=>n>=0)
  if(!pool.length)continue
  const b=document.createElement('button')
  let n=pool[Math.floor(pool.length/2)]
  if(state==='review')n=pool.reduce((a,b)=>peak(a)>peak(b)?a:b)
  if(state==='agree'&&frames[run.focus].state==='agree')n=run.focus
  b.textContent=stateText()[state]+' · '+(n/30).toFixed(2)+'s'
  b.onclick=()=>jump(n);$('plays').appendChild(b)
 }
 changeModel();playLabel();current()
}
function peak(n){
 const {t,i}=frames[n]
 return Math.max(...t.quality[i].slice(1).map(q=>q[1]||0))
}
fill('compare',['Archive A','Model B'].map((s,j)=>'<div><div class="modelName"><span id="tag'+j+'" class="pill '+(j?'orange':'')+'"></span>'+s+'</div><div class="view"><canvas id="pview'+j+'" width="620" height="620"></canvas><span class="stamp" id="shown'+j+'"></span></div></div>').join(''))
fill('modelControls','<select id="dataSource" aria-label="Pose model"></select><button id="backPose"></button><small id="sourceHelp"></small>')
$('ptoggle').onclick=play;$('pback').onclick=()=>jump(pos-1);$('pnext').onclick=()=>jump(pos+1)
$('pseek').max=total-1;$('pseek').oninput=()=>jump(+$('pseek').value)
$('pTurn').onchange=()=>jump(turns.find(t=>t.number===+$('pTurn').value).edges[0])
$('pspeed').onchange=()=>{if(playing){stop();play()}}
$('cross').onclick=switchToCycle
$('backPose').onclick=()=>{const t=choose(0);jump(t.edges[0]+frame(t,progress));view(true)}
$('language').onclick=()=>{en=!en;localize()}
$('toPose').onclick=()=>view(true);$('toCycle').onclick=()=>view(false)
$('dataSource').onchange=changeModel
function scrubPose(e){const r=$('strip').getBoundingClientRect();jump(Math.floor((e.clientX-r.left)/r.width*total))}
$('strip').onpointerdown=e=>{$('strip').setPointerCapture(e.pointerId);scrubPose(e)}
$('strip').onpointermove=e=>{if($('strip').hasPointerCapture(e.pointerId))scrubPose(e)}
document.addEventListener('keydown',e=>{
 if($('pose').hidden||e.target.closest('input,select,dialog,textarea,summary')||e.altKey||e.metaKey||e.ctrlKey)return
 if(e.code==='Space'&&!e.target.matches('button:focus-visible')){e.preventDefault();play()}
 if(e.key==='ArrowRight'||e.key==='ArrowLeft'){e.preventDefault();jump(pos+(e.key==='ArrowRight'?1:-1))}
})
window.addEventListener('resize',()=>{if(!$('pose').hidden)strip()})
document.addEventListener('skicoach-help',stop)
document.addEventListener('visibilitychange',()=>{if(document.hidden)stop()})
localize();view(true)
<!--trajectory-panel-->
})()
</script>
