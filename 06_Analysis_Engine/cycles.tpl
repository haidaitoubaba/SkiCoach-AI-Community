<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>SkiCoach · 转弯周期</title>
<style>
*{box-sizing:border-box}body{--a:#007b79;--b:#bc510a;--ink:#142d40;--sub:#536d7e;--line:#dae4ea;margin:0;background:#f1f5f8;color:var(--ink);font:14px/1.55 -apple-system,BlinkMacSystemFont,"PingFang SC",Arial,sans-serif;font-variant-numeric:tabular-nums}
header{background:#102d41;color:white}main,.wrap{max-width:1300px;margin:auto;padding:0 3%}.wrap,.row,.actions,label,.brand,nav{display:flex;align-items:center;gap:10px}.wrap,.row{justify-content:space-between;flex-wrap:wrap}.wrap{min-height:60px}.brand{font-weight:700;font-size:19px;letter-spacing:-.4px}.badge{font-size:11px;font-weight:650;letter-spacing:1px;color:#95eddd;border:1px solid #427274;border-radius:5px;padding:2px 7px}button,select{font:inherit;font-weight:550;cursor:pointer;border:1px solid var(--line);background:white;color:var(--ink);padding:7px 11px;border-radius:9px;min-height:34px;max-width:100%}button:hover,select:hover{border-color:var(--a);color:var(--a)}button:disabled{opacity:.5;cursor:default}button:focus-visible,select:focus-visible,input:focus-visible{outline:3px solid #50b9dc}header button{background:#244458;border-color:#466173;color:white;font-size:13px}header button:hover{color:#95eddd}a{color:var(--a)}
h1,h2,h3,p{margin:0}h1{font-size:26px;font-weight:720;letter-spacing:-.6px}h2{font-size:17px;letter-spacing:-.25px}h3{font-size:15px}small,.sub,footer{font-size:13px;color:var(--sub)}.intro{margin:19px 0 16px}.intro .sub{margin-top:2px}.tabs{background:#e1e9ef;padding:4px;border-radius:11px;gap:3px}.tabs button{border:0;background:none;color:var(--sub);font-size:13px}.tabs button.on{background:white;color:var(--a);box-shadow:0 1px 4px #1539481a}
.grid{display:grid;grid-template-columns:minmax(0,1.48fr) minmax(375px,1fr);gap:16px;align-items:start}.card{background:white;border:1px solid var(--line);border-radius:17px;box-shadow:0 3px 8px #15394805;min-width:0;padding:18px}.player{padding:14px}.pair{display:grid;grid-template-columns:1fr 1fr;gap:10px}.pair>*{min-width:0}.sel{display:flex;align-items:center;gap:6px;margin:0 0 10px}.sel select{flex:1;min-width:0;padding:6px;font-size:14px}.pill{font-size:13px;font-weight:750;border-radius:7px;padding:4px 9px;background:#d9f4f0;color:var(--a)}.orange{background:#ffebd9;color:var(--b)}
.view{position:relative;overflow:hidden;border-radius:11px;background:#132d3b}.view canvas{display:block;width:100%;aspect-ratio:1}.stamp,.flag{position:absolute;font-size:12px;font-weight:550;background:#112b41df;color:white;padding:4px 8px;border-radius:6px;left:9px;bottom:9px}.flag{bottom:auto;top:9px;background:#102d41c9}.flag:empty{display:none}.meta{display:flex;justify-content:space-between;align-items:center;gap:3px;flex-wrap:wrap;color:var(--sub);font-size:12px;margin:7px 1px}.meta b{color:var(--ink)}
.controls{margin:6px 0 11px;display:flex;gap:8px;align-items:center}.controls button{padding:6px;min-width:31px;display:grid;place-items:center}.controls select{padding:6px 4px}.controls svg{width:17px;height:17px;fill:currentColor}.controls #play{background:var(--a);color:white;min-width:39px;height:39px;border-radius:50%;border:0}.controls input{flex:1;min-width:20px;width:100%;accent-color:var(--a);cursor:pointer}.controls strong{font-size:13px;min-width:39px;text-align:right}.actions{flex-wrap:wrap;gap:8px 15px;font-size:13px}.actions label{cursor:pointer;gap:5px}input[type=checkbox]{margin:0;accent-color:var(--a);width:15px;height:15px}.tools{border-top:1px solid var(--line);padding-top:13px}.tools .sub{font-size:12px;margin-top:8px}
.readouts{display:flex;margin:14px 0;gap:8px}.readouts div{padding:10px;flex:1;background:#f1f5f8;border-radius:10px}.readouts div:first-child{background:#e5f6f3;color:var(--a)}.readouts div:nth-child(2){background:#fff2e7;color:var(--b)}.readouts b{display:block;font-size:23px;line-height:1.35}.readouts span{font-size:12px;font-weight:620}.chart{position:relative;cursor:crosshair;touch-action:none}.chart canvas{width:100%;height:188px;display:block}#metric{max-width:62%;font-size:13px}.phases{display:grid;grid-template-columns:repeat(5,1fr);gap:4px;margin:6px 0 10px}.phases button{padding:6px 1px;font-weight:550;font-size:12px;border-radius:7px;background:#f3f6f9;border:1px solid transparent}.phases button.on{color:#00615d;background:#dcf5ef;border-color:#86cfc0}.note{display:flex;gap:9px;align-items:flex-start;margin-top:12px;font-size:13px}.note .pill{line-height:1.2}.hint{border-top:1px solid var(--line);margin-top:12px;padding-top:11px;font-size:12px;color:var(--sub)}
.wide{margin-top:16px}.analysis{display:grid;grid-template-columns:1.2fr 1fr;gap:26px;margin-top:12px}.summary{display:flex;gap:24px;flex-wrap:wrap;margin-top:8px}.summary b{display:block;font-size:23px}.summary div{font-size:13px}.tip{margin-top:12px;background:#edf6f7;border-left:3px solid var(--a);padding:12px;border-radius:0 10px 10px 0}.tip p{margin-top:5px}.phaseRow{display:grid;width:100%;grid-template-columns:1fr 1.4fr 1.4fr .8fr;gap:9px;align-items:center;text-align:left;font-size:13px;border:1px solid transparent;padding:7px 5px}.phaseRow span:last-child{text-align:right}.phaseRow.hot{background:#eef6f7}.track{display:flex;align-items:center;gap:6px}.track i{height:6px;background:#298e90;display:block;border-radius:5px}.track+.track i{background:#ed904c}.track em{font-style:normal;min-width:32px}.phaseRow small{font-size:12px}
#turns{display:grid;grid-template-columns:repeat(auto-fit,minmax(154px,1fr));gap:12px;margin-top:12px}.turn{padding:10px;border:1px solid var(--line);border-radius:12px}.turn img{width:100%;aspect-ratio:1.6;object-fit:cover;border-radius:7px;display:block;margin-bottom:8px}.turn button{font-size:12px;padding:5px 8px;flex:1}.turn .row{gap:6px}.turn p{font-size:13px;margin:5px 0 9px;color:var(--sub)}.turn .a{color:var(--a);background:#e5f6f3}.turn .b{color:var(--b);background:#fff2e7}.tip b{color:#086962}summary{cursor:pointer;font-size:15px;font-weight:650}details p{margin:9px 0 0}footer{padding:18px 0 32px}#guide{margin:10px 0 0}.smallbtn{font-size:12px;padding:6px 10px}
@media(max-width:940px){.grid,.analysis{grid-template-columns:1fr}.analysis{gap:10px}.chart canvas{height:200px}.view{max-height:380px}.view canvas{max-height:380px;object-fit:contain}}
@media(max-width:600px){main,.wrap{padding:0 10px}.card{padding:12px}.player{padding:9px}.wrap{min-height:52px}.intro{margin:13px 2px}.pair{gap:6px}.sel{gap:3px}.sel select{font-size:12px;padding:6px 1px}.pill{padding:4px 6px}.stamp,.flag{font-size:10px;left:5px;padding:3px 5px}.stamp{bottom:5px}.flag{top:5px}.actions{font-size:12px;gap:9px}.meta{font-size:11px}.controls{gap:4px}.controls #play{min-width:34px;height:34px}.controls button{min-width:26px;padding:3px}.controls strong{min-width:33px}.controls select{font-size:12px}.grid{gap:11px}.summary{gap:16px}.summary b{font-size:20px}.readouts b{font-size:20px}.readouts div{padding:9px}.phaseRow{gap:3px;font-size:12px}.track{gap:2px}.brand{font-size:17px}.badge{font-size:10px}.tabs{width:100%}.tabs button{flex:1}.phases button{font-size:11px}.chart canvas{height:164px}h1{font-size:23px}h2{font-size:16px}.sub,small{font-size:12px}#turns{grid-template-columns:repeat(2,minmax(0,1fr))}.turn{padding:7px}.wide{margin-top:11px}}
.spread{display:flex;gap:6px 12px;align-items:center;justify-content:space-between;color:var(--sub);font-size:12px;background:#f2f6f8;padding:7px 8px;margin-top:9px;border-radius:8px;flex-wrap:wrap}
.spread label{cursor:pointer;gap:5px}.phases button span{display:block;font-size:10px;color:var(--sub);font-weight:450;letter-spacing:-.1px}
@media(max-width:500px){.actions{display:grid;grid-template-columns:repeat(3,1fr)}.phases button span{font-size:9px}.actions label{font-size:11px}}
</style></head>
<body><header><div class="wrap"><div class="brand"><svg width="40" height="32" viewBox="0 0 40 32" aria-hidden="true"><path fill="#65dfc7" d="M0 26 14 5l7 11 5-8 14 18H28L14 11 4 26Z"/><path fill="white" d="M8 26 15 16 24 26H8ZM23 18l3-4 8 10Z"/></svg>SkiCoach <span class="badge">Community</span></div><button id="language">English</button></div></header>
<main id="cycles"><div class="row intro"><div><h1 id="title"></h1><p class="sub" id="session"></p></div><nav class="tabs"><button id="phase"></button><button id="whole"></button></nav></div>
<div id="modelControls"></div><div class="grid">
<section class="card player" id="player">
<div class="pair" id="pair"></div>
<div class="controls">
<button id="play"></button>
<button id="back"><svg viewBox="0 0 20 20"><path d="M3 3h2v14H3zm14 0L6 10l11 7z"/></svg></button>
<button id="next"><svg viewBox="0 0 20 20"><path d="M15 3h2v14h-2zM3 3l11 7-11 7z"/></svg></button>
<input id="seek" type="range" min="0" max="100" step="any" value="50">
<strong id="pct"></strong>
<select id="speed" aria-label="Speed"><option>0.25×</option><option selected>0.5×</option><option>1×</option><option>1.5×</option></select>
</div>
<div class="tools"><div id="tools" class="actions"></div><p class="sub" id="help"></p></div>
</section>
<section class="card"><div class="row"><h2 id="chartTitle"></h2><select id="metric"></select></div>
<div class="readouts" id="readouts"></div>
<div class="chart" id="chart"><canvas id="plot"></canvas></div>
<nav class="phases" id="phases"></nav>
<p class="sub" id="legend"></p>
<div class="spread"><label><input type="checkbox" id="all"><span id="allLabel"></span></label><span id="spread"></span></div>
<div id="notes"></div><p class="hint" id="definition"></p>
</section></div>
<section class="card wide"><div class="row"><h2 id="comparison"></h2><button class="smallbtn" id="release"></button></div>
<div class="analysis"><div><div id="stats" class="summary"></div><p class="sub" id="sample"></p><div class="tip" id="why"></div></div>
<div id="table"></div></div></section>
<section class="card wide"><div class="row"><h2 id="turnTitle"></h2><span class="sub" id="turnHelp"></span></div><div id="turns"></div>
<div class="tip" id="guide"></div></section>
<details class="card wide"><summary id="method"></summary><div id="explain"></div></details>
<footer id="footer"></footer></main>
<script type="application/json" id="data">@@runs@@</script>
<script>
'use strict';
const $=id=>document.getElementById(id), runs=JSON.parse($('data').textContent), run=runs[0], list=runs.flatMap((r,j)=>r.turns.map(t=>({...t,run:j,n:t.frames.length})))
const txt=(id,s)=>$(id).textContent=s, fill=(id,s)=>$(id).innerHTML=s
let en=false, phased=true, playing=false, progress=.45, metric=1, anim=0, last=0
const tr=(zh,eng)=>en?eng:zh, lang=pair=>pair[+en], fmt=v=>v==null?'—':v.toFixed(2), choose=k=>list[index[k]]
let a=run.turns.findIndex(t=>t.peak===run.focus)
if(a<0)a=Math.floor(run.turns.length/2)
const index=[a,list.findIndex((t,i)=>i>a&&t.side!==list[a].side)]
if(index[1]<0)index[1]=a===0?1:0
const stages=()=>tr(['转换','入弯','弯中','收弯','释放'],['Switch','Initiate','Shape','Finish','Release'])
const side=t=>t.side===1?tr('右倾','Right'):tr('左倾','Left')
const name=t=>tr('第 '+t.number+' 弯','Turn '+t.number), duration=t=>(t.n/30).toFixed(2)+' s'
const colors=['#007b79','#c8550b'], bones=[[1,2],[1,3],[3,5],[2,4],[4,6],[1,7],[2,8],[7,8],[7,9],[9,11],[8,10],[10,12]]
const switches={mirror:choose(0).side!==choose(1).side,bones:true,axis:false,ghost:false,diff:false,loop:true}
const panel=k=>`<div><div class="sel"><span class="pill ${k?'orange':''}">${'AB'[k]}</span><select id="sel${k}" aria-label="${'AB'[k]}"></select></div><div class="view"><canvas width="620" height="620" id="video${k}"></canvas><span class="flag" id="flag${k}"></span><span class="stamp" id="time${k}"></span></div><div class="meta"><b id="stage${k}"></b><span id="status${k}"></span></div></div>`
fill('pair',panel(0)+panel(1))
const clamp=x=>Math.max(0,Math.min(1,x))
function stage(t,i){return Math.min(4,t.edges.findLastIndex(v=>v<=t.edges[0]+i))}
function frame(t,p){
 if(!phased)return Math.min(t.n-1,Math.floor(p*t.n+1e-8))
 const j=Math.min(4,Math.floor(p*5+1e-8)),start=t.edges[j],n=t.edges[j+1]-start
 return start-t.edges[0]+Math.min(n-1,Math.floor((p*5-j)*n+1e-8))
}
function position(t,i){
 if(!phased)return i/t.n
 const j=stage(t,i)
 return (j+(i+t.edges[0]-t.edges[j])/(t.edges[j+1]-t.edges[j]))/5
}
function mark(t,j){return phased?j/5:(t.edges[j]-t.edges[0])/t.n}
function unit(){return metric===4||metric===5?'%':'°'}
function value(t,i){return t.metrics[i][metric]}
function format(v){return v==null?'—':v.toFixed(1)+unit()}
const cache=new Map()
function image(k,i){
 const key=index[k]+'-'+i
 if(!cache.has(key)){
  const img=new Image()
  img.onload=()=>{if(key===index[k]+'-'+frame(choose(k),progress))paint(k)}
  img.src='data:image/webp;base64,'+choose(k).frames[i]
  cache.set(key,img)
  if(cache.size>72)cache.delete(cache.keys().next().value)
 }
 return cache.get(key)
}
function points(t,i,flip){
 const p=t.poses[i]
 if(!p)return null
 return Array.from({length:13},(_,j)=>p[2*j]==null?null:[310+(p[2*j]-160)*620/302.4*(flip?-1:1),310+(p[2*j+1]-148)*620/302.4])
}
function paint(k){
 const t=choose(k),i=frame(t,progress),img=image(k,i),flip=k===1&&switches.mirror
 const ctx=$('video'+k).getContext('2d')
 if(!img.complete||!img.naturalWidth){ctx.clearRect(0,0,620,620);return}
 ctx.save();if(flip){ctx.translate(620,0);ctx.scale(-1,1)}ctx.drawImage(img,0,0,620,620);ctx.restore()
 const p=points(t,i,flip)
 if(!p)return
 function stroke(u,v,color,width){
  ctx.strokeStyle=color;ctx.lineWidth=width;ctx.lineCap='round';ctx.beginPath();ctx.moveTo(...u);ctx.lineTo(...v);ctx.stroke()
 }
 function skeleton(arr,color,ghost){
  if(ghost)ctx.setLineDash([8,7])
  for(const [u,v] of bones){if(!arr[u]||!arr[v])continue;stroke(arr[u],arr[v],'#0b213a9e',7);stroke(arr[u],arr[v],color,3.5)}
  ctx.setLineDash([])
  for(const pt of arr.slice(1)){if(!pt)continue;ctx.beginPath();ctx.arc(...pt,5,0,Math.PI*2);ctx.fillStyle=color;ctx.fill();ctx.strokeStyle='#142d40';ctx.lineWidth=2;ctx.stroke()}
 }
 if(switches.bones)skeleton(p,k?'#ffac48':'#51feea',false)
 if(switches.axis&&t.axes[i]){
  const z=t.axes[i],xy=j=>[310+(z[j]*2-160)*620/302.4*(flip?-1:1),310+(z[j+1]*2-148)*620/302.4]
  stroke(xy(0),xy(2),'#243653',9);stroke(xy(0),xy(2),'#fbf985',5)
 }
 if(k===0&&(switches.ghost||switches.diff)){
  const b=choose(1),q=points(b,frame(b,progress),switches.mirror)
  if(!q||!q[7]||!q[8]||!p[7]||!p[8])return
  const offset=[0,1].map(j=>(p[7][j]+p[8][j]-q[7][j]-q[8][j])/2)
  const aligned=q.map((_,j)=>{const v=q[switches.mirror&&j?j+(j%2?1:-1):j];return v&&[v[0]+offset[0],v[1]+offset[1]]})
  if(switches.ghost)skeleton(aligned,'#ffab46',true)
  if(switches.diff)for(const j of [1,2,5,6,9,10,11,12]){
   if(p[j]&&aligned[j]&&Math.hypot(...aligned[j].map((x,n)=>x-p[j][n]))>620*.05){
    stroke(p[j],aligned[j],'#612852',6);stroke(p[j],aligned[j],'#ff8bce',3)
    ctx.beginPath();ctx.arc(...p[j],9,0,Math.PI*2);ctx.stroke()
   }
  }
 }
}
const metrics=()=>tr(['躯干倾角','下肢倾角','下肢 − 躯干','肩线倾角','内外手高度差','双踝横向间距','板轴投影','内侧膝角','外侧膝角','内侧髋角','外侧髋角'],['Torso lean','Leg lean','Legs − torso','Shoulder line','Wrist drop','Ankle spacing','Ski axis','Inside knee','Outside knee','Inside hip','Outside hip'])
function buildSeries(){
 return list.map((_,k)=>{
  const t=list[k]
  return Array.from({length:101},(_,n)=>{
   const i=frame(t,n/100),prev=frame(t,Math.max(0,n-1)/100)
   return {i,v:value(t,i),gap:t.metrics.slice(prev,i+1).some(a=>a[metric]==null)}
  })
 })
}
let series,allSeries,chartW
function plot(){
 const c=$('plot'),w=c.clientWidth,h=c.clientHeight,ratio=Math.min(devicePixelRatio||1,3)
 if(!w)return
 if(c.width!==Math.round(w*ratio)||c.height!==Math.round(h*ratio)){c.width=Math.round(w*ratio);c.height=Math.round(h*ratio)}
 const g=c.getContext('2d');g.setTransform(ratio,0,0,ratio,0,0);g.clearRect(0,0,w,h)
 const left=35,W=w-left-15,H=h-36,x=n=>left+n*W
 chartW=W
 const outside=$('all').checked?allSeries.slice(0,run.turns.length).filter((_,i)=>!index.includes(i)):[]
 const vs=[...series,...outside].flat().map(s=>s.v).filter(v=>v!=null)
 const hi=Math.ceil(Math.max(5,...vs)/5)*5,lo=Math.floor(Math.min(0,...vs)/5)*5
 const step=Math.ceil((hi-lo)/4),y=v=>11+H-H*(v-lo)/(4*step)
 function line(x0,y0,x1,y1,col,l=1){
  g.strokeStyle=col;g.lineWidth=l;g.beginPath();g.moveTo(x0,y0);g.lineTo(x1,y1);g.stroke()
 }
 const t=choose(0),j=stage(t,frame(t,progress))
 g.fillStyle='#ebf7f5';g.fillRect(x(mark(t,j)),11,W*(mark(t,j+1)-mark(t,j)),H)
 g.font='11px system-ui';g.fillStyle='#536d7e';g.textAlign='right'
 for(let i=0;i<=4;i++){let v=lo+step*i;line(left,y(v),left+W,y(v),v===0?'#a6b8c1':'#dce5eb');g.fillText(v+unit(),left-5,y(v)+4)}
 g.textAlign='center'
 for(let n=0;n<=5;n++){g.fillText(20*n+'%',x(n/5),h-5);line(x(mark(t,n)),11,x(mark(t,n)),H+11,'#d8e3e8')}
 ;[...outside,...series].forEach((s,i)=>{
  const k=i-outside.length
  g.strokeStyle=k<0?'#899eb6':colors[k];g.lineWidth=k<0?1.2:2.4;g.lineJoin='round';g.beginPath()
  s.forEach(({v,gap},i)=>{if(v!=null){if(!i||gap||s[i-1].v==null)g.moveTo(x(i/100),y(v));else g.lineTo(x(i/100),y(v))}})
  g.stroke()
 })
 line(x(progress),6,x(progress),H+14,'#2d4b5b',1.3)
 for(let k=0;k<2;k++){
  const t=choose(k),v=value(t,frame(t,progress))
  if(v==null)continue
  g.beginPath();g.arc(x(progress),y(v),4.8,0,Math.PI*2);g.fillStyle=colors[k];g.fill();g.lineWidth=2;g.strokeStyle='white';g.stroke()
 }
 if(!vs.length){g.fillStyle='#526675';g.fillText(tr('所选弯没有可信测量','No usable samples'),w/2,h/2)}
}
function show(){
 const vals=[]
 const samples=list.slice(0,run.turns.length).map(t=>value(t,frame(t,progress))).filter(v=>v!=null)
 const range=samples.length>=2?format(Math.min(...samples))+' – '+format(Math.max(...samples)):'—'
 txt('spread',tr('本次范围 ','Run range ')+range+' · n='+samples.length)
 for(let k=0;k<2;k++){
  const t=choose(k),i=frame(t,progress),j=stage(t,i),n=t.edges[0]+i
  const pole=t.pole&&n>=t.pole[0]&&n<t.pole[1]
  vals.push(value(t,i))
  txt('time'+k,(n/30).toFixed(2)+' s  ·  F'+n)
  txt('flag'+k,[k&&switches.mirror?tr('镜像','Mirror'):'',pole?tr('摆杖窗口','Pole swing'):'',!t.poses[i]?tr('遮挡 / 低可信','Low confidence'):t.poses[i].slice(2).includes(null)?tr('部分关节隐藏','Partial pose'):''].filter(Boolean).join(' · '))
  txt('stage'+k,stages()[j]+' · '+Math.floor(100*(n-t.edges[j])/(t.edges[j+1]-t.edges[j]))+'%')
  txt('status'+k,duration(t)+' · '+side(t))
  txt('note'+k,lang(t.notes[j]))
  paint(k)
  for(let m=1;m<=5&&i+m<t.n;m++)image(k,i+m)
 }
 const delta=vals.includes(null)?null:Math.abs(vals[0]-vals[1])
 ;[...vals,delta].forEach((v,i)=>txt('val'+i,format(v)))
 $('seek').value=progress*100;txt('pct',Math.round(progress*100)+'%')
 const j=stage(choose(0),frame(choose(0),progress))
 Array.from($('phases').children).forEach((b,i)=>b.classList.toggle('on',i===j))
 const goal=runs[0].goals[j]
 txt('goal',lang(goal[0]));txt('cue',lang(choose(0).fixes?.[j]||goal[1]))
 if(run.route) $('cycles').dispatchEvent(new Event('cycleframe'))
 plot()
}
function icon(){
 const label=playing?tr('暂停','Pause'):tr('同步播放','Play together')
 $('play').title=label;$('play').setAttribute('aria-label',label)
 fill('play','<svg viewBox="0 0 20 20"><path d="'+(playing?'M4 3h4v14H4zm8 0h4v14h-4z':'M5 2l13 8-13 8z')+'"/></svg>')
}
function pause(){playing=false;cancelAnimationFrame(anim);icon()}
function seek(p){pause();progress=clamp(p);show()}
function tick(now){
 const elapsed=(now-last)/1000*parseFloat($('speed').value)
 last=now
 // Normalized time follows the longer sample in each interval.
 const span=t=>t.edges.slice(1).map((v,i)=>v-t.edges[i])
 const lengths=phased?span(choose(0)).map((n,i)=>Math.max(n,span(choose(1))[i])):[Math.max(choose(0).n,choose(1).n)]
 let remain=elapsed*30
 while(remain>0&&progress<1){
  const j=Math.min(lengths.length-1,Math.floor(progress*lengths.length+1e-8)),end=(j+1)/lengths.length
  const take=Math.max(0,(end-progress)*lengths.length*lengths[j])
  if(remain<take){progress+=remain/lengths[j]/lengths.length;break}
  remain-=take;progress=end
 }
 if(progress>=1){if(switches.loop)progress=0;else pause()}
 show();if(playing)anim=requestAnimationFrame(tick)
}
function toggle(){
 if(playing)return pause()
 if(progress>=1)progress=0
 playing=true;last=performance.now();icon();anim=requestAnimationFrame(tick)
}
function step(dir){
 const t=choose(0),i=frame(t,progress)+dir
 seek(i<=0?0:i>=t.n-1?1:position(t,i))
}
function goPhase(j){
 seek(mark(choose(0),j))
}
function mode(v){
 const t=choose(0),i=frame(t,progress)
 pause();phased=v;progress=position(t,i);refresh()
}
function select(k,i,peak=false){
 pause()
 if(i===index[1-k]){
  if(i>=run.turns.length||index[k]>=run.turns.length){if(k===1&&run.turns.length>1)index[0]=i===0?1:0;else return}
  else index[1-k]=index[k]
 }
 index[k]=i
 switches.mirror=choose(0).side!==choose(1).side
 if(peak)progress=position(list[i],list[i].peak-list[i].edges[0])
 refresh()
}
function compareStage(j){
 if(choose(0).side===choose(1).side||choose(1).run!==0){
  const opposite=run.turns.findIndex(t=>t.side!==choose(0).side)
  if(opposite>=0)select(1,opposite)
 }
 switches.mirror=choose(0).side!==choose(1).side
 phased=true;progress=j/5;pause();refresh();$('player').scrollIntoView({block:'start'})
}
function stats(){
 const [right,left]=run.stats.groups, gap=run.stats.gap
 let summary=''
 for(const [i,g] of [right,left].entries()){
  if(!g)continue
  summary+='<div>'+tr(i?'左倾均时':'右倾均时',i?'Left mean':'Right mean')+' · n='+g.n+'<b>'+fmt(g.mean)+' s</b><small>CV '+(g.cv==null?'—':g.cv.toFixed(1)+'%')+'</small></div>'
 }
 summary+='<div>'+tr('相对时差','Timing gap')+'<b>'+(gap==null?'—':gap.toFixed(1)+'%')+'</b></div>'
 fill('stats',summary)
 txt('sample',tr('按原画面倾向分组。仅统计本次完整弯，样本少，不能据此判断惯用侧。','Grouped by original screen lean. Few complete turns, so avoid inferring a dominant side.'))
 const delta=stages().map((_,i)=>right&&left?right.phase[i]-left.phase[i]:0)
 const largest=delta.map(Math.abs).indexOf(Math.max(...delta.map(Math.abs)))
 const max=Math.max(...(right?.phase||[]),...(left?.phase||[]))
 const bar=v=>v==null?'<span>—</span>':'<span class="track"><em>'+fmt(v)+'</em><i style="width:'+v/max*57+'%"></i></span>'
 fill('table','<div class="phaseRow sub"><span>'+tr('阶段','Phase')+'</span><span>'+tr('右倾 / 秒','Right / s')+'</span><span>'+tr('左倾 / 秒','Left / s')+'</span><span>'+tr('右 − 左','R − L')+'</span></div>'+stages().map((s,j)=>'<button class="phaseRow '+(j===largest&&gap!=null?'hot':'')+'" data-j="'+j+'"><span>'+s+'</span>'+bar(right?.phase[j])+bar(left?.phase[j])+'<span>'+(right&&left?((delta[j]>0?'+':'')+fmt(delta[j])):'—')+'</span></button>').join(''))
 const d=delta[largest]
 txt('why',gap!=null&&d?tr(stages()[largest]+'阶段的平均时差最大。'+(d>0?'右倾':'左倾')+'弯多用 '+fmt(Math.abs(d))+' 秒。点选表格中的阶段，对照双腿和躯干的动作顺序。均值来自整组，回放显示选中的两个弯。',stages()[largest]+' has the largest gap. '+(d>0?'Right':'Left')+' takes '+fmt(Math.abs(d))+' s longer. Select a row to compare movement order. Means cover all complete turns, playback shows the selected pair.'):tr('每侧至少需要两个完整弯才能比较相对时差。','The relative gap requires at least two complete turns on each side.'))
 txt('release',tr('回看'+stages()[largest]+'阶段 ↗','Inspect '+stages()[largest]+' ↗'))
 $('release').onclick=()=>compareStage(largest)
 $('table').onclick=e=>{const b=e.target.closest('button');if(b)compareStage(+b.dataset.j)}
}
function refresh(){
 document.documentElement.lang=en?'en':'zh-CN';txt('language',tr('English','中文'))
 document.title='SkiCoach · '+tr('转弯周期','Turn cycles')+' · '+run.id
 txt('title',tr('转弯周期分析','Turn cycle analysis'))
 txt('session',[run.id,lang(run.task),lang(run.view),tr(run.turns.length+' / '+run.count+' 个完整弯',run.turns.length+' of '+run.count+' turns complete')].join('   /   '))
 txt('phase',tr('五阶段对齐','Align phases'));txt('whole',tr('整弯对齐','Whole turn'))
 $('phase').classList.toggle('on',phased);$('whole').classList.toggle('on',!phased)
 for(let k=0;k<2;k++){
  const sel=$('sel'+k);sel.replaceChildren()
  list.forEach((t,i)=>{
   if(k===0&&t.run)return
   const option=new Option((t.run?runs[t.run].id+' · ':'')+name(t)+' · '+side(t),i)
   option.disabled=i===index[1-k]&&run.turns.length===1
   sel.add(option)
  })
  sel.value=index[k];sel.onchange=()=>select(k,+sel.value)
 }
 fill('tools',Object.keys(switches).map((key,i)=>'<label><input type="checkbox" id="'+key+'" '+(switches[key]?'checked':'')+'>'+tr(['镜像 B','骨架','板轴','B 参考虚影','差异高亮','循环'],['Mirror B','Skeleton','Ski axis','B shadow','Differences','Loop'])[i]+'</label>').join(''))
 for(const key of Object.keys(switches))$(key).onchange=()=>{switches[key]=$(key).checked;show();help()}
 function help(){
  txt('help',switches.diff||switches.ghost?tr('B 按髋中点叠到 A。粉线标记投影偏移超过画宽 5% 的关节，不代表动作错误。','B aligns to A at the hips. Pink lines show offsets over 5% of the frame width, not technical faults.'):tr('方向键逐帧看 A，空格同步播放。计时和左右标签沿用原画面。','Arrows step A. Space plays both. Times and sides refer to the source.'))
 }
 help();icon()
 for(const [key,label] of Object.entries({next:tr('下一帧 A','Next A frame'),back:tr('上一帧 A','Previous A frame'),seek:tr('周期进度','Cycle progress'),metric:tr('分析指标','Metric')})){
  $(key).title=label;$(key).setAttribute('aria-label',label)
 }
 txt('chartTitle',tr('动作曲线','Motion curves'))
 $('metric').replaceChildren(...metrics().map((m,i)=>new Option(m,i)));$('metric').value=metric
 fill('readouts',[0,1,2].map(i=>'<div><span>'+(i===2?tr('绝对差','Abs. gap'):'AB'[i]+' · '+name(choose(i)))+'</span><b id="val'+i+'"></b></div>').join(''))
 const phaseTime=(t,j)=>((t.edges[j+1]-t.edges[j])/30).toFixed(2)
 fill('phases',stages().map((s,j)=>'<button data-j="'+j+'">'+s+'<span>'+phaseTime(choose(0),j)+' / '+phaseTime(choose(1),j)+'</span></button>').join(''))
 txt('legend',tr('下标为 A / B 秒数。','Labels show A / B seconds. ')+(phased?tr('各阶段等宽，点击曲线或阶段跳转。断线表示不可测。','Equal-width phases. Tap to seek. Gaps indicate unavailable data.'):tr('横轴为各弯实际用时占比，底色和分界线跟随 A。','Actual elapsed fraction of each turn. Shading and phase lines follow A.')))
 fill('notes',[0,1].map(k=>'<div class="note"><span class="pill '+(k?'orange':'')+'">'+'AB'[k]+'</span><p id="note'+k+'"></p></div>').join(''))
 txt('definition',metric>=7?tr('只在已复核的侧视区间显示。内外侧按倾向和画面位置推定。','Only reviewed side views. Inside and outside follow projected lean.'):tr(['髋到肩相对画面竖直的倾角，向弯内为正。','双踝中点至髋中点相对画面竖直的倾角，向弯内为正。','下肢与躯干投影倾角之差，不能等同于三维折角。','肩线相对水平，向弯内降低为正。','内手腕低于外手腕为正，单位为跟踪身高的百分比。','画面中双踝的水平距离，占跟踪身高的百分比。','板轴相对水平的投影，向弯内降低为正。不是立刃角。'],['Hips to shoulders from vertical, inward positive.','Ankles to hips from vertical, inward positive.','Projected leg lean minus torso lean. Not 3D angulation.','Shoulders from horizontal, inside lower is positive.','Positive when inside wrist is lower. Percent of tracked height.','Horizontal ankle gap as a percentage of tracked height.','Projected ski line from horizontal, inside lower positive. Not edge angle.'])[metric])
 txt('comparison',tr('左右弯用时与一致性','Timing and consistency'));stats()
 txt('turnTitle',tr('选择对照弯','Pick a reference'))
 txt('turnHelp',tr('选 B 作为个人参考，点击缩略图查看代表帧。','Set B as your reference. Tap a thumbnail to inspect the key frame.'))
 fill('turns',run.turns.map((t,i)=>{
  const good=t.poses.filter(p=>p&&[1,2,7,8,11,12].every(j=>p[j*2]!=null)).length
  return '<div class="turn"><button style="border:0;padding:0;width:100%" data-pick="'+i+'" aria-label="'+name(t)+'"><img src="data:image/webp;base64,'+t.frames[t.peak-t.edges[0]]+'" alt=""></button><div class="row"><b>'+name(t)+' · '+side(t)+'</b>'+duration(list[i])+'</div><p>'+tr('姿态有效 ','Pose coverage ')+(100*good/t.poses.length).toFixed(1)+'%</p><div class="row">'+[0,1].map(k=>'<button data-pick="'+i+'" data-k="'+k+'" class="'+(index[k]===i?'ab'[k]:'')+'">'+(index[k]===i?tr('当前 ','Current '):tr('选为 ','Set '))+'AB'[k]+'</button>').join('')+'</div></div>'
 }).join(''))
 fill('guide','<b id="goal"></b><p id="cue"></p>')
 txt('method',tr('读图说明与测量边界','How to read the data'))
 const explanations=tr([
 '时间以 30 fps 工作副本为准。每弯取 101 个进度点，取该时刻所在帧，100% 停在本弯末帧。分阶段模式把每段分配到 20% 横轴，整弯模式保留原始时间比例。同步播放按较长的一段定速，短段会放慢。',
 '仅使用标为完整且五阶段齐全的弯。相对时差为两组平均用时之差的绝对值除以较短均时。CV 为同侧时长总体标准差除以平均值，只描述片内节奏波动。时差不直接说明技术原因。',
 '本次范围取同一进度下本片所有可测弯的最小值和最大值，n 为有效弯数。灰线代表其他弯。镜像只改变 B 画面。曲线已按原倾向统一朝向，角度为二维投影。画面左右不等于解剖侧，交叉、遮挡或机位变化会影响比较。摆杖窗口不等于杖尖触雪时刻。',
 '虚影取自你选中的 B 弯，按跟踪尺度与髋中点配准，仅用于相似视角。缺失姿态隐藏骨架与数值，板轴在人工关键帧之间插值。有效帧占比不表示识别准确率。'
 ],[
 'At 30 fps we sample 101 positions, using the last frame at 100%. Phase alignment gives each phase 20% of the chart. Whole-turn alignment keeps original time fractions. Playback follows the longer interval and stretches the shorter one.',
 'Only complete five-phase turns count. Relative gap divides the absolute mean difference by the shorter mean. CV divides population standard deviation by mean time within one side. Timing alone does not establish cause.',
 'Run range spans all valid turns in this run at this progress. Gray lines are other turns. Mirroring affects B visually. Signs follow original lean. Angles are 2D projections. Screen sides are not anatomical sides. Occlusion and perspective affect comparisons. Pole windows indicate swing, not snow contact.',
 'The selected B turn provides the hip-aligned shadow at tracked scale. Compare similar views. Missing poses hide skeletons and values. Ski axes interpolate between annotations. Coverage does not measure accuracy.'
 ])
 $('explain').replaceChildren(...explanations.map(s=>{const p=document.createElement('p');p.textContent=s;return p}))
 txt('footer',tr('仅本地回放 · 姿态与阶段沿用原始复核记录 · 训练参考','Local replay · Uses archived pose estimates and reviewed phases · Training reference'))
 txt('allLabel',tr('显示其余弯','Other turns'))
 allSeries=buildSeries();series=index.map(i=>allSeries[i]);show()
}
$('turns').onclick=e=>{const el=e.target.closest('[data-pick]');if(!el)return;select(+(el.dataset.k||0),+el.dataset.pick,true);$('player').scrollIntoView({block:'start'})}
$('all').onchange=plot
$('language').onclick=()=>{en=!en;refresh()}
$('metric').onchange=()=>{metric=+$('metric').value;refresh()}
$('phases').onclick=e=>{if(e.target.dataset.j!=null)goPhase(+e.target.dataset.j)}
$('phase').onclick=()=>mode(true);$('whole').onclick=()=>mode(false)
$('play').onclick=toggle;$('back').onclick=()=>step(-1);$('next').onclick=()=>step(1)
$('seek').oninput=()=>seek(+$('seek').value/100)
function scrub(e){seek((e.clientX-$('plot').getBoundingClientRect().left-35)/chartW)}
$('chart').onpointerdown=e=>{$('chart').setPointerCapture(e.pointerId);scrub(e)}
$('chart').onpointermove=e=>{if($('chart').hasPointerCapture(e.pointerId))scrub(e)}
document.onkeydown=e=>{
 if($('cycles').hidden)return
 if(e.target.matches('input,select')||e.altKey||e.metaKey||e.ctrlKey)return
 if(e.target.matches('button')&&e.code==='Space'&&e.target.matches(':focus-visible'))return
 if(e.code==='Space'){e.preventDefault();toggle()}
 if(e.key==='ArrowRight'||e.key==='ArrowLeft'){e.preventDefault();step(e.key==='ArrowRight'?1:-1)}
}
window.onresize=plot
document.onvisibilitychange=()=>{if(document.hidden)pause()}
const anchor=choose(0).peak-choose(0).edges[0]
const nearest=Math.round(position(choose(0),anchor+0.5)*100)/100
progress=frame(choose(0),nearest)===anchor?nearest:position(choose(0),anchor)
refresh()
</script>
<!--pose-panel-->
</body></html>
