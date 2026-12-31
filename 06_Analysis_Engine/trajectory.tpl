if(run.route){
const route=run.route, paths=route.turns, nFrames=route.scene.length
const root=document.createElement('main')
root.id='trajectory'
root.innerHTML=`
<style>
#views .wrap{justify-content:center}
#trajectory{--a:#007c78;--b:#b6550d}
#trajectory .row{gap:8px}
#trajectory .intro{margin:15px 0}
#trajectory button,#trajectory select{font-size:13px}
#trajectory .card{padding:15px}
#routeGrid{display:grid;grid-template-columns:minmax(300px, .88fr) minmax(0,1.6fr);gap:16px;align-items:start}
#routeSide{display:grid;gap:14px;min-width:0}
#trajectory canvas{display:block;width:100%;touch-action:none}
#field{position:relative;overflow:hidden;background:#163041;border-radius:11px}
#snow{aspect-ratio:9/14}
#rTime,#rFrame,#rZoom{position:absolute;border-radius:7px;color:white;background:#102c42da;padding:5px 10px;font-size:12px;line-height:1.5}
#rTime{bottom:10px;left:10px}#rFrame{top:10px;left:10px}#rZoom{top:10px;right:10px;border:1px solid #efffff56;min-height:28px}
#rPlay{color:white;background:#007c78;border-radius:50%;width:36px;height:36px;flex-shrink:0}
#trajectory .controls{margin:10px 0 0;gap:5px}
#trajectory .controls input{width:50px}
#trajectory .actions{display:flex;gap:10px 15px;margin-top:10px;font-size:13px}
#trajectory .sub{line-height:1.5}
#trailMap,#arc{cursor:crosshair;border-radius:10px;margin:9px 0}
#trailMap{height:clamp(200px,20vw,274px);background:linear-gradient(150deg,#f1f8fb,#e8f1f4)}
#arc{height:146px}
#trajectory h2{font-size:17px}
#rTiles{display:flex;gap:8px;margin:10px 0 0}
#rTiles div{flex:1;background:#f2f6f9;padding:9px 12px;border-radius:10px;min-width:0;font-size:12px;color:#516d7c}
#rTiles b{display:block;font-size:21px;line-height:1.4;color:var(--ink)}
#rTiles div:first-child{background:#e3f5f0}#rTiles div:first-child b{color:var(--a)}
#rLegend,#rKey{display:flex;gap:6px 15px;flex-wrap:wrap;color:var(--sub);font-size:12px;align-items:center}
#trajectory i{display:inline-block;width:15px;height:4px;vertical-align:middle;border-radius:6px;margin-right:5px}
#rHint{font-size:13px;color:#345766;background:#eef7f6;border-left:3px solid #35948c;border-radius:0 8px 8px 0;padding:10px 12px;margin-top:10px}
#routeRows{margin-top:8px}
#routeRows>*{display:grid;grid-template-columns:1.12fr .75fr 1.42fr .85fr .92fr 1fr 1fr;gap:10px;align-items:center;border:1px solid transparent;border-bottom:1px solid #e8eef2;text-align:left;font-size:13px;padding:10px;width:100%;border-radius:7px}
#routeRows button.active{background:#e4f5f1;color:#006b63}
#routeRows button:hover{border-color:var(--a)}
#routeRows strong{font-size:14px}
#routeRows .pctbar{position:relative;height:9px;background:#dce7eb;border-radius:6px;display:block}
#routeRows .pctbar em{position:absolute;top:-2px;height:13px;border-radius:3px;background:#52bdae88}
#routeRows .pctbar b{height:17px;width:3px;background:#006d68;position:absolute;top:-4px;border-radius:4px}
#routeRows .pctbar:after{content:'';position:absolute;left:50%;height:15px;border-left:1px dashed #40596e;top:-3px}
#rMain{scroll-margin-top:8px}
#rQuality{font-size:12px;font-weight:650;color:#09665e;border-radius:7px;background:#dff4ed;padding:5px 9px}
#rQuality.warn{background:#fff0d9;color:#99530e}
#rSelect{max-width:100%}
#trajectory details p{font-size:13px;color:var(--sub)}
#rMode{font-size:12px;color:var(--sub)}
#trajectory footer{padding-bottom:28px}
@media(max-width:900px){#routeGrid{grid-template-columns: minmax(260px,.86fr) minmax(0,1.2fr);gap:10px}#trajectory .card{padding:11px}#rTiles div{padding:7px}#rTiles b{font-size:17px}#trajectory h2{font-size:15px}#rTiles{gap:5px}#trajectory .controls{flex-wrap:wrap}#routeRows>*{gap:6px;font-size:12px;padding:9px 3px}}
@media(max-width:700px){#routeGrid{display:block}#rMain{margin-bottom:11px}#rScene{max-width:350px;margin:auto}#snow{aspect-ratio:4/5}#trajectory .actions{font-size:12px}#trailMap{height:185px}#routeRows>*{grid-template-columns:1.15fr 1fr 1fr 1fr;gap:5px}#routeRows span:nth-child(2),#routeRows span:nth-child(3),#routeRows span:nth-child(7){display:none}#views .wrap{gap:9px;flex-wrap:nowrap}#views button{font-size:12px;white-space:nowrap}#trajectory button,#trajectory select{font-size:12px;padding:6px}#trajectory h1{font-size:21px}#routeSide{gap:10px}#rTiles div{font-size:11px}#rTiles b{font-size:16px}#rMain .actions{gap:9px}#routeRows strong{font-size:12px}}
</style>
<div class="row intro"><div><h1 id="rTitle"></h1><p id="rSub" class="sub"></p></div><div class="actions"><select id="rSelect"></select><button id="rToPose"></button><button id="rToCycle"></button></div></div>
<div id="routeGrid">
<section id="rMain" class="card">
<div id="rScene">
<div id="field"><canvas id="snow"></canvas><b id="rFrame"></b><span id="rTime"></span><button id="rZoom"></button></div>
<div class="controls"><button id="rPlay"></button><button id="rPrev">‹</button><button id="rNext">›</button><input type="range" id="rSeek" min="0" step="1"><select id="rSpeed" aria-label="Speed"><option>0.25×</option><option selected>0.5×</option><option>1×</option><option>1.5×</option></select></div>
</div>
<div class="actions" id="rFlags"></div>
<p class="hint" id="rHelp"></p>
</section>
<div id="routeSide">
<section class="card">
<div class="row"><h2 id="mapTitle"></h2><span id="rQuality"></span></div>
<canvas id="trailMap"></canvas><div id="rLegend"></div>
<div id="rTiles"></div>
</section>
<section class="card">
<div class="row"><select id="arcTitle"></select><select id="compareTurn"></select></div>
<canvas id="arc"></canvas>
<div id="rKey"></div><div id="rHint"></div>
</section>
</div></div>
<section class="card wide">
<div class="row"><h2 id="rTableTitle"></h2><span class="sub" id="rowHelp"></span></div><div id="routeRows"></div><div class="tip" id="rFinding"></div>
</section>
<details class="card wide"><summary id="rMethod"></summary><div id="rRules"></div></details>
<footer id="rFooter"></footer>`
document.body.appendChild(root)
const nav=document.createElement('button')
nav.id='toRoute';$('views').firstElementChild.prepend(nav)
const teal='#00847e',gold='#dc7623',pink='#994186',gray='#7894a5'
const choices=paths.filter(t=>t.stats)
const belongs=paths.flatMap(t=>Array(t.end-t.start).fill(t))
const routeCache=new Map(), opt={feet:true,hip:false,future:true,raw:false,loop:false}
let direction=false
let cur=run.focus, ref=choices.find(t=>t.start>cur)||choices[0],running=false,zoom=false,raf,clock,targets=[]
const size=route.size, projection=(v,i)=>{if(!v)return null;const [[a,b,c],[d,e,f]]=route.T[i];return [a*v[0]+b*v[1]+c,d*v[0]+e*v[1]+f]}
const lens=route.raw.map((p,i)=>projection(p,i))
const relative=(t,i)=>100*(i-t.start)/(t.end-t.start)
const fmtPct=v=>v==null?'—':v.toFixed(1)+'%'
const rev=t=>t.stats?t.start+t.stats.index:t.start
const trim=t=>t.complete?'':tr(' · 片段',' · Partial')
const label=t=>name(t)+' · '+side(t)+trim(t)
const currentTurn=()=>belongs[cur]
const chartBounds=arr=>{
 let lo=[Infinity,Infinity],hi=[-Infinity,-Infinity]
 for(const p of arr)if(p)for(let j=0;j<2;j++){lo[j]=Math.min(lo[j],p[j]);hi[j]=Math.max(hi[j],p[j])}
 return [lo,hi]
}
const bounds=chartBounds(route.feet), screenBounds=chartBounds(lens)
function canvas(id){
 const c=$(id),w=c.clientWidth,h=c.clientHeight,z=2
 if(c.width!==w*z||c.height!==h*z){c.width=w*z;c.height=h*z}
 const g=c.getContext('2d');g.setTransform(z,0,0,z,0,0);g.clearRect(0,0,w,h)
 return [g,w,h]
}
function text(g,x,y,s,color='#476172',anchor='center',weight=500){
 g.font=weight+' 11px system-ui';g.fillStyle=color;g.textAlign=anchor;g.textBaseline='middle';g.fillText(s,x,y)
}
function trace(g,start,end,fn,col,width,dash=[]){
 g.save();g.lineWidth=width;g.strokeStyle=col;g.lineCap='round';g.lineJoin='round';g.setLineDash(dash)
 let connected=false;g.beginPath()
 for(let i=start;i<end;i++){
  const p=fn(i)
  if(!p){connected=false;continue}
  if(connected)g.lineTo(...p);else g.moveTo(...p)
  connected=true
 }
 g.stroke();g.restore()
}
function marker(g,p,col,r=5){
 if(!p)return
 dot(g,p,col+'33',r*2);dot(g,p,'white',r+2);dot(g,p,col,r)
}
function load(i){
 if(!routeCache.has(i)){
  const im=new Image()
  im.onload=()=>{if(i===cur&&!root.hidden)video()}
  im.src='data:image/webp;base64,'+route.scene[i];routeCache.set(i,im)
  if(routeCache.size>50)routeCache.delete(routeCache.keys().next().value)
 }
 return routeCache.get(i)
}
function video(){
 const im=load(cur)
 if(!im.complete||!im.naturalWidth)return
 const [g,w,h]=canvas('snow'),t=currentTurn()
 const z=Math.max(w/size[0],h/size[1])*(zoom?2.1:1)
 const mid=lens[cur]||projection(route.hip[cur],cur)||[size[0]/2,size[1]/2]
 const x=Math.max(w-size[0]*z,Math.min(0,w/2-z*mid[0]))
 const y=Math.max(h-size[1]*z,Math.min(0,h*.53-z*mid[1]))
 g.drawImage(im,x,y,z*size[0],z*size[1])
 const screen=p=>p&&[x+p[0]*z,y+p[1]*z]
 function trail(arr,col,real=true){
  const point=i=>screen(real?projection(arr[i],cur):arr[i])
  const a=Math.max(0,cur-180)
  const end=t.end
  if(opt.future){trace(g,cur,end,point,'#fff9',4,[5,6]);trace(g,cur,end,point,col,2,[5,6])}
  trace(g,a,cur+1,point,'#ffffffde',5)
  trace(g,a,cur+1,point,col,2.8)
  marker(g,point(cur),col,4)
 }
 if(opt.raw)trail(lens,gray,false)
 if(opt.hip)trail(route.hip,pink)
 if(opt.feet)trail(route.feet,teal)
 if(!route.feet[cur]){
  g.fillStyle='#152e44db';g.fillRect(0,h*.73,w,32)
  text(g,w/2,h*.73+16,tr('双踝被遮挡 · 轨迹留空','Ankles unavailable · Gap'),'white')
 }
}
function overview(){
 const [g,w,h]=canvas('trailMap')
 const [lo,hi]=bounds, t=currentTurn()
 const scale=Math.min((w-60)/Math.max(1,hi[0]-lo[0]),(h-48)/Math.max(1,hi[1]-lo[1]))
 const map=p=>p&&[w/2+(p[0]-(hi[0]+lo[0])/2)*scale,h/2+(p[1]-(hi[1]+lo[1])/2)*scale]
 targets=[]
 for(let x=16;x<w;x+=26)for(let y=14;y<h;y+=26)dot(g,[x,y],'#d4e2e8',.9)
 const at=i=>map(route.feet[i])
 for(let i=0;i<nFrames;i++)if(route.feet[i])targets.push([...at(i),i])
 for(const item of paths){
  const active=t===item,col=active?teal:item===ref?gold:item.complete?'#7090a4':'#9db1bf'
  const end=Math.min(item.end+1,nFrames)
  trace(g,item.start,end,at,'#ffffff',active?7:5)
  trace(g,item.start,end,at,col,active?4:2.6,item.complete?[]:[3,4])
  const ii=item.stats?rev(item):Math.floor((item.start+item.end)/2)
  const q=at(ii)
  if(q){
   const dx=item.stats?Math.sign(q[0]-(at(item.start)?.[0]??q[0]))*17:0
   const dy=item.stats?0:-14
   dot(g,[q[0]+dx,q[1]+dy],col,10)
   text(g,q[0]+dx,q[1]+dy,item.number,'white','center',700)
   targets.push([q[0]+dx,q[1]+dy,ii])
  }
  if(at(item.start))marker(g,at(item.start),'#51738b',2.4)
 }
 if(opt.hip)trace(g,0,nFrames,i=>map(route.hip[i]),pink,1.8)
 if(opt.raw){
  const [a,b]=screenBounds
  trace(g,0,nFrames,i=>lens[i]&&[w/2+(lens[i][0]-(a[0]+b[0])/2)*scale,h/2+(lens[i][1]-(a[1]+b[1])/2)*scale],gray,1.5,[3,3])
 }
 marker(g,at(cur),teal,6)
}
function profile(){
 const [g,w,h]=canvas('arc'),t=currentTurn()
 const X=u=>34+u*(w-50),Y=v=>12+(h-35)*(1-v/100)
 for(const v of [0,50,100]){
  line(g,[34,Y(v)],[w-16,Y(v)],'#dce7ed',1)
  text(g,27,Y(v),direction?(v*1.8-90)+'°':v+'%','#536d7e','right')
 }
 for(let j=0;j<=4;j++)text(g,X(j/4),h-8,j*25+'%')
 if(!t.stats){
  text(g,w/2,h/2,tr('仅完整且可测的弯可对照','A complete measurable turn is required'));return
 }
 const val=(s,i)=>{
  const v=direction?s.stats.angles[i]:s.stats.shape[i]
  return v==null?null:[X(i/(s.end-s.start)),Y(direction?(v+90)/1.8:100-v)]
 }
 const [a,b]=(direction?t.stats.window:t.stats.zone)||[0,0]
 if(direction)for(const v of [25,75])line(g,[34,Y(v)],[w-16,Y(v)],'#bddcd9',1)
 g.fillStyle='#00ac921a';g.fillRect(X(a/(t.end-t.start)),7,X(b/(t.end-t.start))-X(a/(t.end-t.start)),h-29)
 for(const s of [ref,t])if(s&&s.stats){
  const col=s===t?teal:gold
  trace(g,0,s.stats.shape.length,i=>val(s,i),col,s===t?2.8:2,s===t?[]:[6,4])
  marker(g,val(s,s.stats.index),col,3.6)
 }
 const i=cur-t.start, x=X(i/(t.end-t.start))
 line(g,[x,6],[x,h-20],'#123849',1)
 marker(g,val(t,i),teal)
}
const swatch=(col,s)=>'<span><i style="background:'+col+'"></i>'+s+'</span>'
function renderTurn(){
 const t=currentTurn(),s=t.stats
 if(t===ref)ref=choices.find(other=>other!==t&&other.side!==t.side)||choices.find(other=>other!==t)
 $('compareTurn').replaceChildren(...choices.filter(o=>o!==t).map(o=>new Option(tr('对照 · ','Compare · ')+name(o),o.number)))
 if(ref)$('compareTurn').value=ref.number
 $('compareTurn').disabled=!s||!ref
 $('rSelect').value=t.number
 $('rToCycle').disabled=!t.complete
 const key=swatch(teal,name(t))+(ref?swatch(gold,name(ref)):'')
 fill('rLegend',key+swatch('#7894a5',tr('其他弯','Other turns'))+(opt.hip?swatch(pink,tr('髋中点','Hip center')):'')+(opt.raw?swatch(gray,tr('未补偿 · 居中虚线','Raw · centered dashes')):''))
 fill('rKey',s?key+'<span>'+(direction?tr('横轴为整弯进度，出弯方向统一为正。','Time fraction, positive toward exit.'):tr('横轴为整弯进度，纵轴为归一化横移。','Turn progress vs. normalized lateral excursion.'))+'</span>':'')
 const tiles=[
  [tr('横向折返','Reversal'),s?fmtPct(s.pct):'—'],
  [tr('相对弯宽','Relative span'),s?s.width.toFixed(2)+' H':'—'],
  [tr('本弯时长','Duration'),fmt((t.end-t.start)/30)+' s'],
  [tr('缺失帧','Gaps'),t.missing]]
 fill('rTiles',tiles.map(([l,v])=>'<div>'+l+'<b>'+v+'</b></div>').join(''))
 let hint=tr('本段不满足弯型比较条件，仅展示可见路线。','This section is excluded from shape statistics.')
 if(s){
  const diff=ref?s.pct-ref.stats.pct:0
  const change=ref&&diff?tr(name(t)+'比'+name(ref)+(diff<0?'早':'晚')+Math.abs(diff).toFixed(1)+' 个百分点折返。',name(t)+' reverses '+Math.abs(diff).toFixed(1)+' percentage points '+(diff<0?'earlier':'later')+' than '+name(ref)+'. '):''
  hint=change+tr('浅绿带是接近横向极值的范围。点曲线回看，观察双脚开始回转时髋部是否仍在移动。','Green marks the near-extreme interval. Scrub the chart to check hip motion as the feet change direction.')
 }
 if(s&&direction){
  const seconds=o=>o?.stats?.window?fmt((o.stats.window[1]-o.stats.window[0]+1)/30)+' s':'—'
  hint=name(t)+' '+seconds(t)+(ref?' · '+name(ref)+' '+seconds(ref):'')+tr('。浅绿带为投影方向从 −45° 转到 +45° 的区间。时间越短，画面里的改向越集中。',' · Green marks the projected −45° to +45° interval. Shorter intervals indicate a more concentrated image turn.')
 }
 txt('rHint',hint)
 for(const el of $('routeRows').querySelectorAll('button'))el.classList.toggle('active',+el.dataset.num===t.number)
}
let displayed
function redraw(){
 if(root.hidden)return
 const t=currentTurn(),j=Math.min(4,t.edges.findLastIndex(f=>f<=cur))
 if(t!==displayed){renderTurn();displayed=t}
 const q=route.quality[cur]
 $('rSeek').value=cur
 txt('rTime',(cur/30).toFixed(2)+' s · F'+cur)
 txt('rFrame',name(t)+' · '+stages()[j])
 txt('rQuality',!route.feet[cur]?tr('双踝缺失','Ankle gap'):!cur?tr('参考帧','Reference'):q[0]===2?tr('背景匹配稳定','Stable match'):tr('背景匹配较弱','Weaker match'))
 $('rQuality').classList.toggle('warn',!route.feet[cur]||q[0]===1)
 coachRoute();video();overview();profile()
 for(let i=1;i<=6&&cur+i<nFrames;i++)load(cur+i)
}
function playTitle(){
 txt('rPlay',running?'Ⅱ':'▶')
 $('rPlay').setAttribute('aria-label',running?tr('暂停','Pause'):tr('播放','Play'))
}
function halt(){running=false;cancelAnimationFrame(raf);playTitle()}
function seekRoute(i){halt();cur=Math.max(0,Math.min(nFrames-1,i));redraw()}
function tickRoute(now){
 const t=currentTurn(),speed=parseFloat($('rSpeed').value)
 const n=Math.floor((now-clock)*.03*speed)
 if(opt.loop&&n>=t.end){cur=t.start;clock=now-cur/(.03*speed);redraw()}
 else if(n>=nFrames)return seekRoute(nFrames-1)
 else if(n!==cur){cur=n;redraw()}
 raf=requestAnimationFrame(tickRoute)
}
function toggleRoute(){
 if(running)return halt()
 if(cur===nFrames-1)cur=0
 running=true;playTitle();clock=performance.now()-cur/(.03*parseFloat($('rSpeed').value))
 raf=requestAnimationFrame(tickRoute)
}
function localRoute(){
 nav.textContent=tr('滑行轨迹','Trajectory')
 txt('rTitle',tr('滑行轨迹与弯型','Trajectory & turn shape'))
 txt('rSub',[run.id,lang(run.task),tr('镜头运动补偿','Camera compensated'),tr('双踝中点','Ankle center')].join('  /  '))
 txt('rToPose',tr('查看模型对照','Inspect models'));txt('rToCycle',tr('转弯周期 ↗','Cycle ↗'))
 txt('rZoom',zoom?tr('拉远','Wide'):tr('放大','Zoom'))
 $('rSelect').replaceChildren(...paths.map(t=>new Option(label(t),t.number)))
 $('arcTitle').setAttribute('aria-label',tr('分析指标','Metric'));$('rSelect').setAttribute('aria-label',tr('选择弯','Choose turn'));$('compareTurn').setAttribute('aria-label',tr('对照弯','Reference turn'))
 $('rSeek').setAttribute('aria-label',tr('视频帧','Frame'))
 $('rPrev').title=tr('上一帧','Previous frame');$('rNext').title=tr('下一帧','Next frame')
 txt('mapTitle',tr('全程路线 · 画面投影','Full run · Image projection'))
 $('arcTitle').replaceChildren(new Option(tr('横向折返对照','Lateral reversal'),'x'),new Option(tr('行进方向对照','Travel direction'),'angle'))
 $('arcTitle').value=direction?'angle':'x'
 txt('rTableTitle',tr('逐弯分析','Turn breakdown'))
 txt('rowHelp',tr('点行跳到折返点。色带表示极值附近，虚线为整弯中点。','Tap a row to seek. Shading marks the near-extreme interval. Dashed line at 50%.'))
 fill('rFlags',Object.keys(opt).map((k,i)=>'<label><input type="checkbox" id="rt_'+k+'" '+(opt[k]?'checked':'')+'>'+tr(['双脚','髋部','后续路线','未补偿','单弯循环'],['Feet','Hips','Upcoming','Raw','Loop turn'])[i]+'</label>').join(''))
 for(const k of Object.keys(opt))$('rt_'+k).onchange=()=>{opt[k]=$('rt_'+k).checked;renderTurn();redraw()}
 txt('rHelp',tr('实线为过去 6 秒，虚线为本弯后续的估计路线。拖动路线图可定位，方向键逐帧，空格播放。','Solid traces show up to 6 seconds of history. Dashes show later positions in this turn. Scrub the map, use arrows to step or space to play.'))
 const hdr=tr(['完整弯','用时','横向折返区间','折返进度','相对弯宽','改向用时','旧版复算'],['Full turn','Time','Reversal zone','Progress','Span','Redirect','1.0 check'])
 fill('routeRows','<div class="sub">'+hdr.map(h=>'<span>'+h+'</span>').join('')+'</div>'+paths.filter(t=>t.complete).map(t=>{
  const s=t.stats,d=t.end-t.start,band=s?'<em style="left:'+100*s.zone[0]/d+'%;width:'+100*(s.zone[1]-s.zone[0]+1)/d+'%"></em><b style="left:'+s.pct+'%"></b>':''
  return '<button data-num="'+t.number+'"><strong>'+name(t)+' · '+side(t)+'</strong><span>'+fmt(d/30)+' s</span><span class="pctbar">'+band+'</span><span>'+fmtPct(s?.pct)+'</span><span>'+(s?fmt(s.width)+' H':'—')+'</span><span>'+(s?.window?fmt((s.window[1]-s.window[0]+1)/30)+' s':'—')+'</span><span>'+fmtPct(t.old)+'</span></button>'
 }).join(''))
 const group=dir=>choices.filter(t=>t.side===dir).map(t=>t.stats.pct)
 const mean=arr=>arr.length?(arr.reduce((x,y)=>x+y)/arr.length).toFixed(1)+'%':'—'
 const summary=[1,-1].map(dir=>tr(dir>0?'右倾':'左倾',dir>0?'Right':'Left')+' (n='+group(dir).length+') '+mean(group(dir))).join('  ·  ')
 txt('rFinding',tr('平均折返进度  ','Mean reversal progress  ')+summary+tr('。按原画面分组。折返指双踝中点在补偿后的画面里改变横移方向，不能用来判定换刃或压力峰值。',' · Original screen lean. The ankle midpoint reverses laterally in the stabilized image. This does not identify edge change or peak pressure.'))
 txt('rMethod',tr('测量方法、复算与局限','Measurement, checks and limits'))
 const held=route.quality.slice(1).map(q=>q[3]).sort((a,b)=>a-b)
 const refCount=choices.filter(t=>t.old!=null).length
 const weak=route.quality.filter(q=>q[0]===1).length
 const proof=tr('每帧跟踪人物区域以外的背景纹理，剔除异常运动，估计画面平移、转动和缩放。短段匹配预留点的逐帧中位残差再取中位数为 ','Background tracking excludes the target and rejects outliers to estimate translation, rotation and scale. Median of framewise held-out residual medians: ')+fmt(held[Math.floor(held.length/2)])+' px / '+size[0]+' px · '+tr('较弱匹配 ','Weaker fits ')+weak+tr(' 帧。残差不代表全程路线误差。',' frames. This does not measure accumulated drift.')
 const notes=[proof,tr('行进方向取前后各 6 帧的位移，相对补偿画面的竖直向下测量，左右弯按出弯方向统一符号。改向用时只统计连续经过 ±45° 的区间。它受拍摄视角影响，不代表雪板朝向、坡面落线或转向质量。','Direction uses displacement over ±6 frames relative to image-down, mirrored by exit direction. Redirect time counts a continuous passage through ±45°. It depends on viewpoint and does not measure ski orientation or the fall line.'),tr('双踝与髋部来自筛选后的 Model B 关节，分连续区间平滑，遮挡时断开。髋中点只反映身体位置。图中没有雪道标定，不推算真实半径、速度、重心、立刃角或承重。','Filtered Model B ankle and hip positions are smoothed within uninterrupted stretches. Missing data stays blank. Hip center is a body landmark. No calibrated radius, speed, center of mass, edge angle or loading is inferred.'),
 tr('以本弯首末帧连线为参照确定横向偏离方向，再取该方向横坐标极值。转弯时间从原标注开始，极值附近 2% 弯宽为浅绿区。横移曲线以各弯的横向范围归一化，折返点为 100%。','The start-to-end chord identifies the excursion side. The extreme horizontal position on that side defines reversal. The zone spans 2% of the lateral range near that extreme. Each turn is normalized to 100% at reversal.'),
 tr('H 是该弯补偿画面中跟踪身高的中位数。相对弯宽为横向跨度除以 H。受坡度、透视、变焦和跟踪框影响，只适合同机位初步对照。旧版复算沿用同一镜头补偿，用 归档双踝替换 Model B。','H is median projected tracking height over the turn. Span is horizontal range divided by H. Perspective, slope and scale affect this proxy. The 1.0 check substitutes archived ankles under the same camera transform.')+' '+refCount+' / '+choices.length+tr(' 个弯可复算，缺少边界或折返附近观测时留空。',' turns comparable. Unsupported endpoints or gaps near reversal are withheld.')]
 fill('rRules',notes.map(s=>'<p>'+s+'</p>').join(''))
 txt('rFooter',tr('离线回放 · 全程图按原始画面方向展示，不是雪道俯视图。','Offline replay · Projected image coordinates, not an overhead map.'))
 playTitle();renderTurn();redraw()
}
function switchRoute(open){
 root.hidden=!open;nav.classList.toggle('on',open)
 if(!open){halt();return}
 stop();pause()
 for(const id of ['cycles','pose'])$(id).hidden=true
 for(const id of ['toPose','toCycle'])$(id).classList.remove('on')
 localRoute()
}
const changeLanguage=$('language').onclick,openPose=$('toPose').onclick,openCycles=$('toCycle').onclick
$('language').onclick=()=>{changeLanguage();localRoute()}
$('toPose').onclick=()=>{if(!root.hidden)jump(cur);switchRoute(false);openPose()}
$('toCycle').onclick=()=>{const exact=!root.hidden&&currentTurn().complete;switchRoute(false);if(exact){jump(cur);switchToCycle()}else openCycles()}
nav.onclick=()=>{if(!$('pose').hidden)cur=pos;else if(!$('cycles').hidden)cur=choose(0).edges[0]+frame(choose(0),progress);switchRoute(true)}
$('rToPose').onclick=$('toPose').onclick;$('rToCycle').onclick=$('toCycle').onclick
$('rPlay').onclick=toggleRoute;$('rSeek').max=nFrames-1
$('rSeek').oninput=()=>seekRoute(+$('rSeek').value)
$('rPrev').onclick=()=>seekRoute(cur-1);$('rNext').onclick=()=>seekRoute(cur+1)
$('rSpeed').onchange=()=>{if(running){halt();toggleRoute()}}
$('rZoom').onclick=()=>{zoom=!zoom;txt('rZoom',zoom?tr('拉远','Wide'):tr('放大','Zoom'));video()}
$('rSelect').onchange=()=>seekRoute(rev(paths[+$('rSelect').value-1]))
$('arcTitle').onchange=()=>{direction=$('arcTitle').value==='angle';renderTurn();profile()}
$('compareTurn').onchange=()=>{ref=paths[+$('compareTurn').value-1];renderTurn();redraw()}
$('routeRows').onclick=e=>{const b=e.target.closest('button');if(!b)return;seekRoute(rev(paths[+b.dataset.num-1]));$('routeGrid').scrollIntoView({block:'start'})}
for(const id of ['trailMap','arc']){
 const c=$(id)
 function move(e){
  const r=c.getBoundingClientRect(),x=e.clientX-r.left,y=e.clientY-r.top
  if(id==='arc'){
   const t=currentTurn()
   if(t.stats)seekRoute(t.start+Math.round(clamp((x-34)/(r.width-50))*(t.end-t.start-1)))
  }else{
   let best=Infinity,at=cur
   for(const [a,b,i] of targets){const distance=(a-x)**2+(b-y)**2;if(distance<=best){at=i;best=distance}}
   seekRoute(at)
  }
 }
 c.onpointerdown=e=>{c.setPointerCapture(e.pointerId);move(e)}
 c.onpointermove=e=>{if(c.hasPointerCapture(e.pointerId))move(e)}
}
document.addEventListener('keydown',e=>{
 if(root.hidden||e.target.closest('input,select,dialog,textarea,summary')||e.metaKey||e.altKey||e.ctrlKey)return
 if(e.code==='Space'&&!e.target.matches('button:focus-visible')){e.preventDefault();toggleRoute()}
 if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();seekRoute(cur+(e.key==='ArrowRight'?1:-1))}
})
window.addEventListener('resize',redraw)
document.addEventListener('skicoach-help',halt)
document.addEventListener('visibilitychange',()=>{if(document.hidden)halt()})
<!--coach-->
switchRoute(true)
}
