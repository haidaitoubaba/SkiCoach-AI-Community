<!doctype html><html lang="zh-CN"><meta charset=utf-8><meta name="viewport" content="width=device-width,initial-scale=1"><title>@@w0@@</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#edf2f4;color:#162e3a;font:15px/1.6 -apple-system,BlinkMacSystemFont,"PingFang SC",sans-serif}main{max-width:1280px;margin:auto;padding:16px 3% 48px}header,.bar,nav,.row{display:flex;align-items:center;gap:8px;flex-wrap:wrap}header,.bar{justify-content:space-between}header{margin:0 0 14px}h1,h2,h3,p{margin:0}h1{font-size:23px;letter-spacing:1px}h2{font-size:21px;margin:8px 0}h3{font-size:16px}small,.muted{color:#526b78;font-size:13px}b,button{font-weight:600}button,select{cursor:pointer;background:#eaf0f2;color:inherit;border:none;padding:7px 11px;border-radius:8px;font:600 13px/1.45 inherit;font-family:inherit}button:hover{filter:brightness(.93)}button.on,.primary{background:#096f68;color:white}.layout{display:grid;grid-template-columns:1.38fr 1fr;gap:16px;align-items:start}section,article{background:white;border-radius:16px;overflow:hidden}article{background:#102733;color:#f3fafb;padding:14px}article button,article select{background:#263f4d;color:white}article button.on,#play{color:#0c3037;background:#70e4c0}article small{color:#bed0d9}#stage{position:relative;margin:12px 0;background:#0a1d27;border-radius:10px;overflow:hidden}canvas{display:block;width:100%;cursor:pointer}#screen{height:clamp(340px,49vh,620px)}#stamp{position:absolute;left:12px;top:12px;background:#102733df;padding:3px 9px;border-radius:6px;font-size:12px;pointer-events:none}#graph{height:72px}input{display:block;accent-color:#74e3c2;cursor:pointer;width:100%;margin:6px 0 12px}time,strong{font-variant-numeric:tabular-nums}section{padding:19px}aside{display:grid;gap:14px}.tag{color:#087166;font-weight:700;font-size:13px;letter-spacing:1px}.cue{margin:12px 0;background:#e4f6ef;border-left:3px solid #108878;padding:10px 13px;border-radius:0 8px 8px 0}.cue b{display:block;color:#09675c}.numbers{display:grid;grid-template-columns:repeat(2,1fr);gap:8px;margin:10px 0}.numbers div{background:#f1f5f7;padding:8px 12px;border-radius:9px}.numbers strong{display:block;font-size:21px;line-height:1.4}.wide{margin-top:16px}#turns{display:grid;grid-template-columns:repeat(7,1fr);gap:7px;margin-top:12px}#turns button{padding:5px;text-align:left}img{width:100%;display:block;border-radius:6px;margin-bottom:5px}#turns span{display:block;font-size:12px;font-weight:400}#turns b,#turns span{padding:0 5px}#phases{margin:12px 0}#levels{display:grid;grid-template-columns:repeat(2,1fr);gap:14px;margin-top:14px}#levels div{border-top:1px solid #d9e3e5;padding:12px 0}a{color:#087166}details{margin-top:16px}summary{cursor:pointer;font-weight:bold}p+p,details p{margin-top:8px}video{position:absolute;width:1px;height:1px;opacity:0;pointer-events:none}#pole{font-size:14px}#clock{font:14px ui-monospace,monospace}.dot{font-size:16px}#note{font-size:13px;margin:8px 0 0;color:#bcd3dc}
@media(max-width:850px){.layout,#levels{grid-template-columns:1fr}#turns{grid-template-columns:repeat(4,1fr)}main{padding:10px}section,article{padding:12px}#screen{height:42vh;min-height:280px}h1{font-size:20px}button,select{padding:7px 8px}#graph{height:54px}header small{display:none}}
.study,.workshop{display:grid;grid-template-columns:1fr 1fr;gap:22px;margin-top:16px}
.study>div{border-top:1px solid #d8e6ea;padding-top:12px}
.study h3,.workshop li{margin-bottom:7px}
.timebar,#days{display:flex;gap:6px;margin:12px 0;flex-wrap:wrap}
.timebar span{font-size:13px;padding:6px 10px;background:#e6f4f0;color:#095b53;flex:auto;text-align:center}
#days button{flex:1 1 120px;font-size:15px;text-align:left;padding:10px 14px}
#days small{display:block;color:inherit;font-weight:400}
.example{background:#eef4f6;border-radius:12px;padding:14px}
#mini{aspect-ratio:5/3;margin:8px 0;border-radius:8px;background:#d8e7ec}
#demos{margin:12px 0;font-size:14px}#demos a{display:block;font-weight:bold;margin:7px 0}
header nav a,article a{font-size:13px;font-weight:600;text-decoration:none;padding:6px}
article a{color:#85e9ce}#warn{padding:8px;color:white}
#screen{background:center/contain no-repeat url('data:image/jpeg;base64,@@poster@@')}
@media(max-width:850px){.study,.workshop{grid-template-columns:1fr}#days button{flex-basis:28%;padding:8px;font-size:13px}.timebar span{padding:5px}header nav{gap:3px}}

#language{background:#096f68;color:white;border:1px solid #096f68;padding:7px 14px;min-width:82px;font-size:14px}
html:lang(en) body{line-height:1.47}
html:lang(en) #turns button{min-width:0;overflow-wrap:anywhere}
html:lang(en) #days button{flex-basis:135px}
html:lang(en) #turns span{font-size:11px}
html:lang(en) .numbers{grid-template-columns:repeat(2,minmax(0,1fr))}
html:lang(en) .numbers strong{font-size:clamp(16px,2vw,21px)}
html:lang(en) .layout>*{min-width:0}
html:lang(en) #phases button{font-size:12px;padding:6px 8px}
@media(max-width:850px){header nav{order:3;width:100%}header h1{font-size:18px}#language{margin-left:auto}html:lang(en) #turns{grid-template-columns:repeat(3,1fr)}html:lang(en) #days button{flex-basis:40%}html:lang(en) #modes{gap:4px}html:lang(en) .numbers div{padding:8px}}

.rating{margin:14px 0;border-block:1px solid #d8e6ea}
.rating>div{display:grid;grid-template-columns:130px minmax(180px,1fr) 3fr;gap:14px;align-items:center;padding:14px}
.rating>div+div{border-top:1px solid #d8e6ea}
.rating>div:nth-child(2){background:#eaf7f2}
.rating strong{color:#08695f}
h2.rateNext{margin:24px 0 0}
@media(max-width:850px){.rating>div{grid-template-columns:1fr;gap:4px;padding:12px}}

.skillSummary{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin:14px 0}
.skillSummary>div{padding:14px;background:#e7f6f0;color:#14584f;border-radius:10px}
.skillSummary>div+div,.skillGrid .skill2{background:#fff3de;color:#754009}
.skillSummary p{color:#253d48;margin-top:5px}
.skillGrid{width:100%;border-collapse:collapse;margin:8px 0 12px;text-align:left;font-size:14px}
.skillGrid th,.skillGrid td{padding:11px 10px;border-bottom:1px solid #dce5ea}
.skillGrid thead{background:#193744;color:white}
.skillGrid th:first-child{width:20%}
.skillGrid td:nth-child(2),.skillGrid td:last-child{white-space:nowrap}
.skillGrid .stars{font:18px/1.4 -apple-system,sans-serif;color:#087166;letter-spacing:1px}
.skillGrid .skill2 .stars{color:#a65305}
.skillGrid .skill0{color:#526b78}
.skillGrid td b{font-size:13px;margin-left:4px}
@media(max-width:800px){
.skillSummary{grid-template-columns:1fr}
.skillGrid,.skillGrid tbody{display:block}
.skillGrid thead{position:absolute;width:1px;height:1px;overflow:hidden;clip-path:inset(50%)}
.skillGrid tr{display:grid;grid-template-columns:minmax(0,1fr) auto;align-items:center;gap:7px 10px;padding:12px 7px;border-bottom:1px solid #dce5ea}
.skillGrid th,.skillGrid td{border:0;padding:0}
.skillGrid th:first-child{width:auto}
.skillGrid td:nth-child(2),.skillGrid td:last-child{text-align:right}
.skillGrid .stars{font-size:15px;letter-spacing:0}
.skillGrid td:nth-child(3){grid-column:1/-1}
.skillGrid td:last-child{grid-column:2}
.skillGrid .skill0 td:last-child{display:none}}
#angles span:first-child{color:#7df2c8;font-size:15px;line-height:1}
#angles[aria-pressed=true]{box-shadow:inset 0 0 0 1px #7df2c8}
#stage+div.bar nav{max-width:100%}
@media(max-width:480px){#stage+div.bar nav{gap:4px}#stage+div.bar nav button{padding:7px 6px;font-size:12px}}
</style>
<main><header><h1><svg width="36" height="23" viewBox="0 0 36 23"><path d="M1 21L14 2 21 13 27 5 35 21Z" fill="#12796e"/><path d="M9 21L17 10 24 21" fill="#edf2f4"/></svg> 双板滑行复盘</h1><button id="language" type="button" lang="en">English</button><nav><a href="#assessment">水平与差距 ↓</a><a href="#plan">六日训练与示范 ↓</a></nav><small>@@w4@@</small></header>
<div class="layout"><article>
<div class="bar"><nav id="modes"><button class="on">跟随</button><button>全景</button><button>并排对照</button></nav><time id="clock"></time></div>
<div id="stage"><canvas id="screen"></canvas><div id="stamp"></div></div>
<div class="bar"><nav><button id="sk" aria-pressed="true"><span style="color:#60eaff">●</span> 骨架</button><button id="gh"><span style="color:#ffac51">●</span> 虚影</button><button id="ax"><span style="color:#e5ec70">●</span> 板轴</button><button id="angles" aria-pressed="false"><span aria-hidden="true">∠</span> <span id="angleText">角度</span></button></nav><button id="clear">纯视频</button></div>
<div id="warn" hidden>无法读取此帧，请使用下方原片链接。</div><div class="bar"><small>离线逐帧回放 · 30 fps</small><a href="Ski-Review.mp4" target="_blank">单独播放高清 MP4 ↗</a></div><p id="note">青色为姿态估计，橙色为动作提示。点画面暂停。</p>
<div class="bar" style="margin-top:10px"><small>肩中点相对双踝的倾向　↑ 画面右　↓ 画面左</small><small>点击曲线定位</small></div>
<canvas id="graph"></canvas><input id="seek" type="range" min="0" max="@@max@@" value="@@focus@@" aria-label="视频帧">
<div class="bar"><nav><button id="home" title="从头回看">从头</button><button id="play">播放</button><button id="prev">−1 帧</button><button id="next">+1 帧</button><select id="speed" aria-label="速度"><option value=".125">⅛ ×</option><option value=".25">¼ ×</option><option value=".5" selected>½ ×</option><option value="1">1 ×</option><option value="1.5">1.5 ×</option></select></nav><nav><button id="loop">循环关</button><button id="sound">静音</button></nav></div>
</article><aside><section><div class="bar"><b class="tag" id="label"></b><small id="range"></small></div>
<nav id="phases"></nav><h2 id="title"></h2><p id="obs"></p><div class="cue"><b id="aim"></b><span id="fix"></span></div><p id="pole"></p><nav style="margin-top:10px"><button id="polebtn"></button><button id="peak">看弯中</button></nav></section>
<section><div class="bar"><h3>姿态测量 · 二维投影</h3><small id="quality"></small></div><div class="numbers" id="nums"></div><p class="muted" id="explain"></p></section></aside></div>
<section class="wide"><div class="bar"><h3>逐弯索引</h3><small>@@w30@@</small></div><div id="turns"></div></section>
<section class="wide" id="assessment">@@assessment@@</section>
<section class="wide" id="plan">
<div class="bar"><h2>六个雪日训练计划</h2><small>每次 90 分钟　·　按动作质量决定是否进阶</small></div>
<div class="timebar"><span>15′ 热身</span><span>30′ 专项</span><span>20′ 融入正常弯</span><span>15′ 连滑</span><span>10′ 复盘</span></div>
<nav id="days"></nav>
<div class="workshop">
<div><b class="tag" id="en"></b><h2 id="drill"></h2><p id="target"></p><ol id="steps"></ol><div class="cue"><b>完成标准</b><span id="pass"></span></div><p class="muted" id="mistake"></p></div>
<div class="example"><div class="bar"><b>我的对应片段</b><time id="ab"></time></div><canvas id="mini" aria-label="练习对照回放"></canvas><div class="bar"><button class="primary" id="practice">循环播放我的片段</button><button id="expand">到主画面细看 ↑</button></div>
<div id="demos"></div><small>示范视频在新窗口联网打开，可与左侧要点及本机回放对照。各来源的动作版本和任务不同。</small></div>
</div>
</section>
<section class="wide"><details><summary>如何读角度、虚影和时间线</summary>
<p>@@w88@@</p>
<p>躯干为髋中点至肩中点，下肢为踝中点至髋中点，二者以画面竖直为零，右正左负。肩线与板轴以水平为零，向右下为正。膝为髋–膝–踝夹角，髋为肩–髋–膝夹角，伸直约 180°。按画面左右排列，非解剖左右。远景、正面和重叠时不报告关节角。雪靴遮挡脚踝，不给踝背屈角。</p>
<p>黄色短线取可见雪板的纵轴方向，人工在关键画面估读，帧间线性插值，重叠或迎面时留空。几度以内的变化不作技术结论。相机跟拍且坡面未标定，无法由此求出立刃角、真实弯半径、速度、脚底压力或重心位置。弯段依据倾向过中与板向变化粗分，曲线表示身体倾向，不能当作雪上轨迹。摆杖窗口是观察区间，触雪瞬间及受力无法确认。</p>
<p>橙色虚影以你的踝部为锚点，按阶段调整手位、肩线、髋膝位置，夸张显示练习方向。它是二维教学示意，没有统一的标准角度，也不代表 CSIA 官方动作模板。用并排模式看差别，不要逐点追求重合。以上训练建议为本片解读，四级链接为参考资料。</p>
<p>@@w92@@</p></details></section></main>
<audio id="audio" preload="metadata" src="data:audio/mpeg;base64,@@audio@@"></audio><script type="text/plain" id="payload">@@frames@@</script>
<script>
let english=false
try{english=localStorage.getItem('ski-review-language')==='en'}catch{}
const words=@@words@@,tr=i=>words[i][english?1:0]
const original=new Map(words.slice(0,96).map(([cn],i)=>[cn,i])), fixed=[]
for(const pair of @@pairs@@){original.set(pair[0],words.length);words.push(pair)}

function bindLanguage(){
 const walker=document.createTreeWalker(document.querySelector('main'),NodeFilter.SHOW_TEXT)
 while(walker.nextNode()){
  const n=walker.currentNode, raw=n.nodeValue, key=raw.trim(),i=original.get(key)
  if(i!==undefined)fixed.push(()=>{n.nodeValue=english?raw.replace(key,tr(i)):raw})
 }
 for(const el of document.querySelectorAll('[aria-label],[title]'))for(const a of ['aria-label','title']){
  let i=original.get(el.getAttribute(a));if(i!==undefined)fixed.push(()=>el.setAttribute(a,tr(i)))
 }
}
function localize(){
 document.getElementById('angleText').textContent=english?'Angles':'角度'
 document.getElementById('angles').title=english?'Show the measured 2D angles in the replay. Left and right follow the screen.':'显示当前帧的二维投影角度，左右按画面区分。'
 document.documentElement.lang=english?'en':'zh-CN'
 document.title=tr(0)
 for(const apply of fixed)apply()
 const btn=document.getElementById('language')
 btn.textContent=english?'中文':'English'
 btn.lang=english?'zh-CN':'en'
}
bindLanguage();localize()

if(!Array.prototype.findLastIndex)Array.prototype.findLastIndex=function(fn){for(let j=this.length-1;j>=0;j--)if(fn(this[j]))return j;return -1};
const D=@@data@@,thumbs=@@thumbs@@,review=@@review@@,T=review.turns,L=o=>o[english?1:0]
const bounds=T.map(t=>t.starts),peaks=T.map(t=>t.peak),poles=T.map(t=>t.pole)
let names,observations,goals,poleText,drills
function refreshText(){
names=[tr(96),tr(97),tr(98),tr(99),tr(100)]
observations=T.map(t=>t.notes.map(L));poleText=T.map(t=>L(t.pole_note));goals=review.goals.map(g=>g.map(L));drills=review.days.map(o=>{let a=o.exercise;return [L(a.name),a.term,L(a.volume),L(o.cue),a.steps.map(L),L(a.pass),L(a.error),...o.range,a.video,L(a.caption),L(a.hint),a.extra,L(a.extraLabel)]})
















}
refreshText()
const axes=review.axes
function axis(i){let k=axes.findLastIndex(a=>a[0]<=i),a=axes[k],b=axes[k+1];if(!a||a.length<2)return;if(i===a[0])return a.slice(1);if(!b||b.length<2)return;return a.slice(1).map((x,j)=>x+(b[j+1]-x)*(i-a[0])/(b[0]-a[0]))}
const $=id=>document.getElementById(id),C=$('screen'),G=$('graph'),sec=i=>(i/30).toFixed(2),buttons=['sk','gh','ax','angles'],end=k=>bounds[k+1]?.[0]??D.length,side=k=>T[k].side>0?tr(151):tr(152)
let frame=review.focus,k=0,s=0,mode=0,flags=[true,true,false,false],loop=0,windowAB=null,started=false
function jump(i,pause=true){if(pause)v.pause();i=Math.min((D.length-1),Math.max(0,i));frame=i;v.ended=false;sync();update()}
function size(c){let w=Math.round(c.clientWidth*2),h=Math.round(c.clientHeight*2);if(w!==c.width||h!==c.height){c.width=w;c.height=h}return c.getContext('2d')}
const bones=[[1,2],[1,3],[3,5],[2,4],[4,6],[1,7],[2,8],[7,8],[7,9],[9,11],[8,10],[10,12]]
function measurements(i){
 const d=D[i],a=axis(i),valid=d[37],joint=valid&&review.joint.some(([a,b])=>a<=i&&i<b)
 const deg=x=>Math.round(x)+'°',pair=j=>joint?deg(d[j])+' / '+deg(d[j+1]):'—'
 return {joint,items:[[tr(170),valid?deg(d[29]):'—'],[tr(171),valid?deg(d[30]):'—'],[tr(172),valid&&Math.abs(d[32])<45&&Math.abs(d[7]-d[5])>15?deg(d[32]):'—'],[tr(173),a?deg(Math.atan2(a[3]-a[1],a[2]-a[0])*180/Math.PI):'—'],[tr(174),pair(33)],[tr(175),pair(35)]]}
}
function angleStrip(g,W,top,height){
 const labels=english?['Torso','Legs','Shoulders','Ski axis','Knees L / R','Hips L / R']:['躯干','下肢','肩线','板轴','膝角 左 / 右','髋角 左 / 右']
 const {items}=measurements(frame),narrow=W<1160
 g.save()
 g.fillStyle='#071e29';g.fillRect(0,top,W,height)
 g.fillStyle='#327467';g.fillRect(0,top,W,2)
 g.textBaseline='middle';g.textAlign='center'
 for(let j=0;j<6;j++){
  let col=j,y=top,h=height,w=W/8,x=j*w
  if(narrow){
   col=j%3;w=W/3;x=col*w;h=height/2
   if(j>=3)y+=h
  }else if(j>=4){w=W/4;x=W/2+(j-4)*w}
  if(col){g.fillStyle='#284351';g.fillRect(x,y+13,2,h-26)}
  g.font='500 '+(narrow?22:24)+'px sans-serif';g.fillStyle='#c5dbe3'
  g.fillText(labels[j],x+w/2,y+h*.29,w-10)
  const value=items[j][1]
  g.fillStyle=value==='—'?'#88a2ad':j===3?'#e5ec70':'#7df2c8'
  g.font='bold '+(narrow?27:31)+'px sans-serif'
  g.fillText(value,x+w/2,y+h*.71,w-12)
 }
 g.restore()
}
function draw(){
let image=getImage(frame);for(let j=1;j<5&&frame+j<D.length;j++)getImage(frame+j);if(!image.complete||!image.naturalWidth)return
let g=size(C),W=C.width,strip=flags[3]?(W<1160?176:104):0,H=C.height-strip,d=D[frame],P=Array.from({length:13},(_,j)=>d.slice(3+j*2,5+j*2)),Q=P.map(a=>a.slice()),dir=T[k].side,inside=dir>0?2:1,out=3-inside
let amount=Math.min(1,Math.abs(d[31])/22)
for(let j=1;j<=6;j++){Q[j][0]-=dir*amount*6;Q[j][1]-=(j%2===inside%2?1:-.25)*amount*(j<3?7:j<5?10:15);if(j>=5){Q[j][0]+=j===5?-5:5;Q[j][1]-=5}}
Q[0][0]-=dir*amount*7;Q[0][1]-=3
if(s===2||s===1){Q[inside+8][1]-=5*amount;Q[inside+6][0]+=dir*3;Q[out+6][0]+=dir*3}
if(s===3||s===4||s===0){for(let j=0;j<=8;j++)Q[j][1]+=s===3?4:7;Q[out+8][0]+=dir*7;Q[out+8][1]+=3;Q[out+4][0]+=dir*10;Q[out+4][1]-=6}
function pane(x,w,actual,ghost,label){
g.save();g.beginPath();g.rect(x,0,w,H);g.clip();g.fillStyle='#0a1d27';g.fillRect(x,0,w,H)
let z=mode===1?Math.min(w/review.width,H/review.height):Math.min(w/1.62,H/1.55)/d[2],ox=x+w/2-z*(mode===1?review.width/2:d[0]),oy=H/2-z*(mode===1?review.height/2:d[1])
g.drawImage(image,0,0,270,480,ox,oy,review.width*z,review.height*z);if(mode!==1){let L=3.3*d[2]*z;g.drawImage(image,270,0,480,480,x+(w-L)/2,(H-L)/2,L,L)}
g.translate(ox+d[0]*z,oy+d[1]*z);let r=z*d[2]/168;g.scale(r,r);g.translate(-160,-148)
function line(a,b,col,l){g.beginPath();g.moveTo(...a);g.lineTo(...b);g.lineWidth=l;g.strokeStyle=col;g.stroke()}
g.lineCap='round'
function body(p,col,ref){
g.save();g.globalAlpha=ref?.80:.98
if(ref||!d[37])g.setLineDash([5,4])
for(let [a,b] of bones){line(p[a],p[b],ref?'#ffae4966':'#09232acc',ref?8:3.2);line(p[a],p[b],col,ref?2.7:1.65)}
for(let j=1;j<13;j++){g.beginPath();g.arc(...p[j],ref?2:2.45,0,7);g.fillStyle=col;g.fill();g.strokeStyle=ref?'#9c4913':'#103041';g.lineWidth=.7;g.stroke()}
let neck=p[1].map((x,i)=>(x+p[2][i])/2);line(neck,p[0],col,1.6)
if(ref){g.beginPath();g.arc(...p[0],10,0,7);g.strokeStyle=col;g.lineWidth=2;g.stroke()}g.restore()}
if(ghost&&d[37])body(Q,'#ff8724',true);if(actual&&d[37])body(P,'#63f1ff',false)
let a=axis(frame);if(flags[2]&&a){let [u,y,t,b]=a.map(x=>2*x);line([u,y],[t,b],'#26362e',3.3);line([u,y],[t,b],'#f1ff56',1.9)}
g.restore()
if(label){g.font='bold 23px sans-serif';g.fillStyle='#102733dc';g.fillRect(x+12,H-60,Math.min(156,w-18),48);g.fillStyle='white';g.fillText(label,x+25,H-27,Math.min(133,w-38))}}
if(mode===2){pane(0,W/2-2,flags[0],false,tr(153));pane(W/2+2,W/2-2,false,flags[1],tr(154))}else pane(0,W,flags[0],flags[1])
if(strip)angleStrip(g,W,H,strip)
mirror()
}
function graph(){let g=size(G),w=G.width,h=G.height,X=i=>i*w/D.length,Y=i=>h*(.5-D[i][31]/82);g.clearRect(0,0,w,h);g.fillStyle='#274a57';let [a,b]=windowAB||[bounds[k][0],end(k)];g.fillRect(X(a),0,X(b-a),h)
g.strokeStyle='#627883';g.lineWidth=1;g.beginPath();g.moveTo(0,h/2);g.lineTo(w,h/2);for(let [f] of bounds){g.moveTo(X(f),0);g.lineTo(X(f),h)}g.stroke();g.strokeStyle='#70e4c0';g.lineWidth=4;g.beginPath();D.forEach((d,i)=>g.lineTo(X(i),Y(i)));g.stroke();g.fillStyle='#ffbb6a';g.fillRect(X(frame)-2,0,4,h);g.beginPath();g.arc(X(frame),Y(frame),8,0,7);g.fill()}
let last=''
function update(){
let i=frame,d=D[i],valid=d[37],{joint,items}=measurements(i)
k=bounds.findLastIndex(b=>i>=b[0]);s=bounds[k].findLastIndex(f=>i>=f)
$('clock').textContent=sec(i)+' / '+sec(D.length)+' s';$('seek').value=i
$('stamp').textContent='F '+String(i).padStart(4,'0')+'　'+(valid?tr(155)+(k+1)+tr(156)+names[s]:tr(157))
if(last!==k+'-'+s){
last=k+'-'+s
$('label').textContent=tr(155)+(k+1)+tr(158)+side(k)+tr(159)
$('range').textContent=sec(bounds[k][s])+' – '+sec(bounds[k][s+1]??end(k))+' s'
$('phases').replaceChildren(...bounds[k].map((f,j)=>{let b=document.createElement('button');b.textContent=k===0&&j===0&&!T[0].complete?tr(160):names[j];b.className=j===s?'on':'';b.onclick=()=>go(f);return b}))
$('title').textContent=goals[s][0];$('obs').textContent=observations[k][s];$('aim').textContent=tr(161);$('fix').textContent=T[k].fixes?L(T[k].fixes[s]):goals[s][1]
$('pole').textContent=tr(162)+poleText[k]+(!poles[k]?'':tr(163))
$('polebtn').hidden=!poles[k];$('polebtn').textContent=tr(164)
Array.from($('turns').children).forEach((b,j)=>b.classList.toggle('on',k===j))
}
$('quality').textContent=!valid?tr(165):d[2]<110?tr(167):tr(169)
$('nums').innerHTML=items.map(([l,x])=>'<div><small>'+l+'</small><strong>'+x+'</strong></div>').join('')
$('explain').innerHTML=tr(176)+(joint?tr(177):tr(178))
graph();draw()}
function setLoop(n,ab){if(n!==4&&practiceMode){practiceMode=false;posterForDay(day)}loop=n;windowAB=ab||null;$('loop').textContent=[tr(25),tr(179),tr(180),tr(181),tr(182)][n];$('loop').classList.toggle('on',!!n);graph()}
function go(i){let n=loop;jump(i);setLoop(n>=3?0:n,n===1?[bounds[k][0],end(k)]:n===2?[bounds[k][s],bounds[k][s+1]??end(k)]:null)}
function toggle(){if(v.paused){if(v.ended)jump(0);v.play()}else v.pause()}
$('home').onclick=()=>{setLoop(0);jump(0);v.play()};$('play').onclick=C.onclick=toggle
$('prev').onclick=()=>go(frame-1);$('next').onclick=()=>go(frame+1)
$('seek').oninput=e=>go(+e.target.value)
G.onclick=e=>go(Math.floor(e.offsetX/G.clientWidth*D.length))
$('sound').onclick=()=>{v.muted=!v.muted;sync();$('sound').textContent=v.muted?tr(26):tr(183)}
$('speed').onchange=()=>{v.playbackRate=+$('speed').value;sync()}
$('loop').onclick=()=>{let n=(loop+1)%3;if(loop>=3)n=0;setLoop(n,n===1?[bounds[k][0],end(k)]:n===2?[bounds[k][s],bounds[k][s+1]??end(k)]:null)}
$('polebtn').onclick=()=>{let ab=poles[k];setLoop(3,ab);jump(ab[0]);v.play()}
$('peak').onclick=()=>go(peaks[k])
function controls(){buttons.forEach((id,j)=>{$(id).style.opacity=flags[j]?1:.48;$(id).setAttribute('aria-pressed',flags[j])});$('clear').textContent=flags.some(Boolean)?tr(11):tr(184);Array.from($('modes').children).forEach((b,j)=>b.classList.toggle('on',mode===j));draw()}
buttons.forEach((id,j)=>$(id).onclick=()=>{flags[j]=!flags[j];controls()})
$('clear').onclick=()=>{flags=flags.some(Boolean)?[false,false,false,false]:[true,true,false,false];if(mode===2)mode=0;controls()}
Array.from($('modes').children).forEach((b,j)=>b.onclick=()=>{mode=j;if(j===2)flags=[true,true,flags[2],flags[3]];controls()})
function renderTurns(){$('turns').innerHTML=peaks.map((i,j)=>'<button data-f="'+i+'"><img alt="" src="data:image/jpeg;base64,'+thumbs[j]+'"><b>0'+(j+1)+'　'+side(j)+tr(185)+sec(bounds[j][0])+' s '+(!T[j].complete?tr(186):'')+'</span></button>').join('')}
renderTurns()
document.onclick=e=>{let b=e.target.closest('[data-f]');if(b){go(+b.dataset.f);$('stage').scrollIntoView({block:'center'})}}
document.onkeydown=e=>{if(['SELECT','BUTTON','A','SUMMARY'].includes(e.target.tagName)&&e.code==='Space'&&e.target.matches(':focus-visible'))return;if(e.code==='Space'){e.preventDefault();toggle()}else if(e.key.startsWith('Arrow')&&['ArrowRight','ArrowLeft'].includes(e.key)){e.preventDefault();go(frame+(e.key==='ArrowRight'?1:-1)*(e.shiftKey?30:1))}else if(/^[1-9]$/.test(e.key)&&+e.key<=peaks.length)go(peaks[+e.key-1])}
let day=0,practiceMode=false
const mini=$('mini')
function mirror(){if(!practiceMode)return;let ctx=size(mini);let z=Math.min(mini.width/C.width,mini.height/C.height);ctx.fillStyle='#102733';ctx.fillRect(0,0,mini.width,mini.height);ctx.drawImage(C,(mini.width-C.width*z)/2,(mini.height-C.height*z)/2,C.width*z,C.height*z)}
function card(n){
 day=n;practiceMode=false;v.pause();setLoop(0);showDay(n)
}
function showDay(n){
 let [name,en,volume,target,steps,pass,err,start,stop,id,caption,hint,other,extra]=drills[n]
 Array.from($('days').children).forEach((b,j)=>b.classList.toggle('on',n===j))
 $('en').textContent=en;$('drill').textContent=name;$('target').innerHTML='<b>'+volume+'</b><br>'+target
 $('steps').innerHTML=steps.map(x=>'<li>'+x+'</li>').join('')
 $('pass').textContent=pass;$('mistake').textContent=err
 $('ab').textContent=sec(start)+' – '+sec(stop)+' s'
 $('practice').textContent=tr(67)
 $('demos').innerHTML='<a target="_blank" rel="noopener noreferrer" href="https://www.youtube.com/watch?v='+id+tr(245)+caption+' ↗</a><p>'+hint+'</p>'+(other?'<a target="_blank" rel="noopener noreferrer" href="'+other+'">'+extra+' ↗</a>':'')
 if(!practiceMode)posterForDay(n)
}
function posterForDay(n){
 $('practice').textContent=tr(67)
 let [start,stop]=drills[n].slice(7,9)
 let poster=new Image();poster.onload=()=>{if(n===day&&!practiceMode){let ctx=size(mini),w=mini.width,h=mini.height;ctx.drawImage(poster,270,96,480,288,0,0,w,h)}};poster.src=src(Math.floor((start+stop)/2))
}
function renderDays(){$('days').replaceChildren();drills.forEach((a,j)=>{let b=document.createElement('button');b.innerHTML=tr(246)+(j+1)+'</small>'+a[0];b.onclick=()=>card(j);$('days').appendChild(b)})}
renderDays()
$('practice').onclick=()=>{if(practiceMode&&!v.paused){v.pause();return}
let [a,b]=drills[day].slice(7,9);practiceMode=true;mode=0;flags=[true,false,false,flags[3]];controls();setLoop(4,[a,b]);jump(a);v.play()}
mini.onclick=()=>$('practice').click()
$('expand').onclick=()=>{if(!practiceMode)$('practice').click();$('stage').scrollIntoView({block:'center'})}
const frames=$('payload').textContent.trim().split('\n'),src=i=>'data:image/webp;base64,'+frames[i],cache=new Map(),audio=$('audio')
function getImage(i){
 if(!cache.has(i)){
 let img=new Image();cache.set(i,img)
 img.onload=()=>{if(i===frame){draw();$('warn').hidden=true}}
 img.onerror=()=>{if(i===frame)$('warn').hidden=false}
 img.src=src(i)
 if(cache.size>30)cache.delete(cache.keys().next().value)
 }
 return cache.get(i)
}
let baseTime=0,baseFrame=0,anim=0
function sync(){baseFrame=frame;baseTime=performance.now()
 if(!v.muted&&!v.paused){try{audio.currentTime=frame/30;audio.playbackRate=v.playbackRate;audio.play().catch(()=>{})}catch{}}
 else audio.pause()}
const v={paused:true,ended:false,muted:true,playbackRate:.5,
 pause(){this.paused=true;cancelAnimationFrame(anim);audio.pause();$('play').textContent=tr(21);if(practiceMode)$('practice').textContent=tr(247)},
 play(){this.paused=false;this.ended=false;sync();$('play').textContent=tr(248);if(practiceMode)$('practice').textContent=tr(249);cancelAnimationFrame(anim);anim=requestAnimationFrame(advance)}
}
function advance(now){
 if(v.paused)return
 let i=baseFrame+Math.floor(Math.max(0,now-baseTime)*.03*v.playbackRate)
 if(windowAB&&i>=windowAB[1]){jump(windowAB[0],false)}
 else if(i>(D.length-1)){frame=(D.length-1);v.ended=true;v.pause();update();return}
 else if(frame!==i){frame=i;update()}
 anim=requestAnimationFrame(advance)
}
function init(){window.onresize=()=>{graph();draw();if(!practiceMode)posterForDay(day)};controls();update();card(0)}

$('language').onclick=()=>{
 english=!english
 try{localStorage.setItem('ski-review-language',english?'en':'zh')}catch{}
 localize()
 refreshText()
 renderTurns();renderDays();showDay(day)
 $('play').textContent=tr(v.paused?21:248)
 $('sound').textContent=tr(v.muted?26:183)
 if(practiceMode)$('practice').textContent=tr(v.paused?247:249)
 setLoop(loop,windowAB)
 last='';controls();update()
}

init()</script></html>