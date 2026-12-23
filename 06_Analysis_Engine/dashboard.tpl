<!doctype html><html lang="zh-CN"><meta charset=utf-8><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="generator" content="ski-history-v1"><title>双板训练日志 · Ski Journal</title>
<style>
*{box-sizing:border-box}body{margin:0;font:15px/1.55 -apple-system,BlinkMacSystemFont,"PingFang SC",sans-serif;background:#eef3f4;color:#18323e}main{max-width:1160px;margin:auto;padding:20px 3% 72px}
header,nav,.bar{display:flex;align-items:center;flex-wrap:wrap;gap:10px}header,.bar{justify-content:space-between}header{margin-bottom:16px}h1,h2,h3,p{margin:0}h1{font-size:25px}h2{font-size:20px;margin-bottom:10px}h3{font-size:16px}a{color:#046a63;text-decoration:none;font-weight:600}button,select{font:inherit;font-size:14px;background:#e8f1f2;border-radius:8px;padding:8px 11px;border:0;color:#153842;max-width:100%;cursor:pointer}button.active,button:hover{color:white;background:#0b7067}
small,.sub{font-size:13px;color:#536c77}article,section{padding:20px;margin-top:16px;background:white;border-radius:18px}
article{background:#112f3d;color:white}article a,article small{color:#87ead0}article a{border-bottom:1px solid #4f8b89}article p{margin:10px 0}article h2{font-size:25px}
.grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px}.pane{background:#152f3b;color:#effafa;padding:10px;border-radius:12px;min-width:0}.pane nav{display:grid;grid-template-columns:1fr 1fr;gap:6px}.pane select{width:100%;padding:7px}.pane small{color:#b7d4df;display:block;padding:6px 0}
canvas{width:100%;height:clamp(240px,34vh,385px);background:#0f2230;display:block;border-radius:7px}input[type=range]{width:100%;accent-color:#087b6f;cursor:pointer}#control{margin:13px 0 4px}.note{background:#edf5f5;border-radius:10px;padding:11px 14px;margin:12px 0}.tab{overflow:auto}table{width:100%;border-collapse:collapse;text-align:left}th,td{padding:9px 7px;border-bottom:1px solid #e0e9eb;font-size:14px}th{color:#4e6c76}td a{white-space:nowrap}
#trend{width:100%;height:160px}.status{display:flex;justify-content:space-between;gap:8px;border-top:1px solid #e0e9eb;padding:9px 0}.status b{color:#07796b}
#plan{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px;margin:12px 0}
details{background:#f2f7f7;padding:13px;border-radius:10px}details p{margin:8px 0}summary{cursor:pointer;font-weight:600}label{cursor:pointer}input[type=checkbox]{accent-color:#08796e;height:17px;width:17px;vertical-align:middle}#elapsed{font-variant-numeric:tabular-nums}.pane b{font-size:13px}
@media(max-width:760px){main{padding:10px}section,article{padding:12px}.grid{gap:6px}.pane{padding:5px}.pane nav,#plan,.stack{grid-template-columns:1fr}.pane select{font-size:12px}canvas{height:210px}.pane b,.pane small{font-size:11px}#control{gap:5px}button{font-size:13px;padding:7px}h1{font-size:21px}article h2{font-size:20px}td,th{font-size:12px}#trend{height:115px}}
</style>
<main><header><h1>⛰　<span id="title"></span></h1><nav><a href="#progress" id="trenda"></a><a href="#days" id="plana"></a><button id="lang"></button></nav></header>
<article id="hero"></article>
<section><div class="bar"><h2 id="dual"></h2><nav><label><input type=checkbox id="bones" checked><span id="skeleton"></span></label><button id="swap">⇄</button></nav></div>
<div class="grid"><div class="pane"><nav><select id="a"></select><select id="at"></select></nav><small id="ad"></small><canvas id="ac"></canvas><b id="am"></b></div>
<div class="pane"><nav><select id="b"></select><select id="bt"></select></nav><small id="bd"></small><canvas id="bc"></canvas><b id="bm"></b></div></div>
<nav id="control"><button id="play" class="active"></button><select id="speed"><option value=".25">¼ ×</option><option value=".5" selected>½ ×</option><option value="1">1 ×</option></select><button id="prev">−</button><button id="next">+</button><span id="elapsed"></span></nav>
<input type="range" id="seek" min="0" value="0" step="1"><nav id="phases"></nav><div class="note" id="notice"></div><div class="grid stack" id="notes"></div>
</section>
<section id="progress"><div class="bar"><h2 id="trendTitle"></h2><select id="metric"></select></div><p class="sub" id="trendHelp"></p><div id="trend"></div><div class="tab"><table id="log"></table></div>
<div class="grid stack" style="margin-top:18px"><div id="scores"></div><div id="ready"></div></div></section>
<section id="days"><div class="bar"><h2 id="daytitle"></h2><b id="done"></b></div><p class="sub" id="store"></p><div id="plan"></div><div id="last"></div></section>
</main><script>
const R=@@sessions@@,S=@@skills@@,B=@@bones@@,$=id=>document.getElementById(id)
let en=false;try{en=localStorage.getItem('ski-review-language')==='en'}catch{}
const t=(z,e)=>en?e:z,l=p=>p[+en],h=x=>String(x).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;'),v=p=>h(l(p)),txt=(id,z,e)=>$(id).textContent=t(z,e),opt=(i,x)=>'<option value="'+i+'">'+h(x)+'</option>'
window.skiPoses={}
let pos=0,running=false,start=0,cache=new Map(),loading=new Set(),lastPaint=0
const idx=k=>+$(k).value,session=k=>R[idx(k)],turn=k=>session(k).turns[idx(k+'t')],path=r=>'04_Progress_History/'+r.id+'/',url=r=>'02_Video_Analysis/'+r.id+'/Ski-Review.html'
const names=()=>t(['过渡','入弯','弯中','收弯','释放'],['Transition','Initiation','Mid-turn','Finish','Release'])
function fill(k,i,j){
 $(k).innerHTML=R.map((r,n)=>opt(n,r.id)).join('');$(k).value=i
 let r=R[i];$(k+'t').innerHTML=r.turns.map((u,n)=>opt(n,(n+1)+' · '+(u.side>0?t('右倾','Right'):t('左倾','Left'))+(!u.complete?' *':''))).join('')
 $(k+'t').value=j??r.turns.findIndex(u=>u.peak===r.focus)
 if(idx(k+'t')<0||!$(k+'t').value)$(k+'t').value=0
 if(!loading.has(r.id)){loading.add(r.id);let script=document.createElement('script');script.src=path(r)+'poses.js';script.onload=draw;document.body.appendChild(script)}
}
function ends(k){const r=session(k),j=idx(k+'t');return [...r.turns[j].starts,r.turns[j+1]?.starts[0]??r.n]}
function schedule(){
 let a=ends('a'),b=ends('b'),times=[0]
 for(let j=1;j<Math.min(a.length,b.length);j++)times.push(times[j-1]+Math.max(a[j]-a[j-1],b[j]-b[j-1]))
 return times
}
function draw(){
 const times=schedule(),n=times.at(-1);pos=Math.min(pos,n-1)
 let j=times.findLastIndex(x=>x<=pos),p=(pos-times[j])/(times[j+1]-times[j])
 $('seek').value=pos;$('elapsed').textContent=names()[j]+' · '+Math.round(p*100)+'%'
 Array.from($('phases').children).forEach((b,i)=>b.classList.toggle('active',i===j))
 let notes=''
 for(let k of ['a','b']){
  let r=session(k),a=ends(k),i=a[j]+Math.floor(p*(a[j+1]-a[j])),d=window.skiPoses[r.id]?.[i],id=path(r)+Math.floor(i/64)+'.webp'
  let can=$(k+'c'),w=can.clientWidth*2,y=can.clientHeight*2
  if(can.width!==w||can.height!==y){can.width=w;can.height=y}
  let g=can.getContext('2d'),sz=Math.min(w,y),x=(w-sz)/2,z=(y-sz)/2
  let pic=cache.get(id)
  if(!pic){pic=new Image();pic.onload=draw;pic.src=id;cache.set(id,pic);if(cache.size>6)cache.delete(cache.keys().next().value)}
  g.clearRect(0,0,w,y)
  if(pic.complete&&pic.naturalWidth){
   g.drawImage(pic,i%8*240,(i>>3)%8*240,240,240,x,z,sz,sz)
   if(d?.[34]&&$('bones').checked){
    const xy=m=>[w/2+(d[m*2]-160)*sz/277.2,y/2+(d[m*2+1]-148)*sz/277.2]
    for(let [a,b] of B){g.beginPath();g.moveTo(...xy(a));g.lineTo(...xy(b));g.strokeStyle='#183243';g.lineWidth=6;g.stroke();g.strokeStyle=k==='a'?'#61f1ff':'#ffb755';g.lineWidth=3.6;g.stroke()}
   }
  }
  $(k+'m').textContent=(i/30).toFixed(2)+' s  ·  '+(d?.[34]?t('躯干 ','Torso ')+Math.round(d[26])+'° · '+t('腿 ','Legs ')+Math.round(d[27])+'°':t('无可靠角度','No reliable angles'))
  notes+='<div><b>'+r.id+' · '+t('第 ','Turn ')+(idx(k+'t')+1)+t(' 弯','')+'</b><p>'+v(turn(k).notes[j])+'</p></div>'
 }
 if($('notes').innerHTML!==notes)$('notes').innerHTML=notes
}
function stop(){running=false;txt('play','同步播放','Play together')}
function tick(now){if(!running)return;pos=Math.floor((now-start)*.03*idx('speed'))%schedule().at(-1);draw();requestAnimationFrame(tick)}
function seek(i){stop();pos=Math.max(0,Math.min(i,schedule().at(-1)-1));draw()}
function same(a,b){return !!a.group&&a.group===b.group&&a.task[1]===b.task[1]&&a.sha256!==b.sha256}
function link(href,title){return '<a target="_blank" rel="noopener" href="'+h(href)+'">'+h(title)+' ↗</a>'}
function update(){
 stop();let times=schedule();$('seek').max=times.at(-1)-1;$('phases').innerHTML=names().slice(0,times.length-1).map((n,i)=>'<button data-i="'+i+'">'+n+'</button>').join('')
 for(let k of ['a','b']){let r=session(k);$(k+'d').textContent=[r.task,r.view,r.terrain].map(l).join(' · ')}
 let a=session('a'),b=session('b')
 let alert=a.id===b.id?t('同一录像内对照，不代表跨日进步。','Same recording. This comparison does not show progress over time.'):same(a,b)&&turn('a').side===turn('b').side?t('同组同方向，结合雪况复核变化。','Matched group and direction. Check snow conditions before interpreting changes.'):t('条件未匹配或方向不同，仅作动作对照。','Unmatched conditions or direction. Compare movement only.')
 $('notice').textContent=alert+t('  两侧按共同阶段同步，速度会调整。角度为画面投影。* 表示不完整弯。','  Shared phases are time-aligned at adjusted speeds. Angles are 2D projections. * Partial turn.')
 let i=idx('b')
 $('hero').innerHTML='<small>'+t('选中记录','Selected run')+'  /  '+b.id+'　 ·　'+R.length+t(' 条录像',' recordings')+'</small><h2>'+v(b.level)+'</h2><p>'+v(b.priority)+'</p><nav>'+(b.shareUrl?link(b.shareUrl,t('分享网址','Share link'))+(b.hasQR?link('05_Sharing/'+b.id+'/Share-QR.png',t('分享二维码','Share QR')):''):'')+link(url(b),t('逐帧报告','Full review'))+link('05_Sharing/'+b.id+'/Ski-Share.mp4',t('标注视频','Annotated MP4'))+link('05_Sharing/'+b.id+'/Ski-Share.zip',t('分享包','Share ZIP'))+link('03_Training_Plans/'+b.id+'.md',t('训练清单','Training notes'))+'</nav>'
 $('scores').innerHTML='<h3>'+t('技能评分 · 训练参考','Skill ratings · Coaching estimates')+'</h3>'+S.map((name,j)=>'<div class="status"><span>'+v(name)+'</span><b>'+(b.scores[j]?'★'.repeat(b.scores[j])+'☆'.repeat(5-b.scores[j]):'—')+'</b></div>').join('')
 let labels=t(['示范平行弯','黑道短弯','高级平行弯','蘑菇雪道'],['Demonstration parallel','Short turns on black','Advanced parallel','Bumps'])
 $('ready').innerHTML='<h3>'+t('L3 备考 · 本次证据','L3 preparation · Evidence in this clip')+'</h3>'+labels.map((x,j)=>'<div class="status"><span>'+x+'</span><b>'+t(['未验证','部分展示','已观察'],['Unverified','Partial','Observed'])[b.l3[j]]+'</b></div>').join('')+'<p class="sub">'+t('已观察仅表示有相应任务的录像，不能据此判定考试通过。','Observed means the task was filmed. No pass mark is implied.')+'</p><p class="note">'+v(b.summary)+'</p>'
 $('log').innerHTML='<tr>'+t(['录像','任务','右倾 / 左倾 · 秒','时长差','报告'],['Run','Task','R / L · s','Gap','Review']).map(x=>'<th>'+x+'</th>').join('')+'</tr>'+R.map((r,j)=>'<tr><td><button data-run="'+j+'" class="'+(i===j?'active':'')+'">'+r.id+'</button></td><td>'+v(r.task)+'</td><td>'+r.timing.slice(0,2).map(x=>x??'—').join(' / ')+'</td><td>'+(r.timing[2]===null?'—':r.timing[2]+'%')+'</td><td>'+link(url(r),t('查看','Open'))+'</td></tr>').join('')
 trend();days();draw()
}
function trend(){
 const b=session('b'),m=idx('metric'),list=R.filter(r=>r===b||same(r,b)),pts=list.map(r=>m===10?r.timing[2]:r.scores[m]),max=m===10?Math.max(25,...pts):5
 let svg='',last=null
 for(let j=0;j<=5;j++){let y=130-22*j;svg+='<path stroke="#dae5e6" d="M48 '+y+'H744"/><text x="2" y="'+(y+5)+'">'+Math.round(j*max/5)+(m===10?'%':'')+'</text>'}
 pts.forEach((v,i)=>{let x=pts.length===1?396:82+610*i/(pts.length-1),y=130-v*110/max
 if(v===null){last=null;return}
 if(last)svg+='<path fill="none" stroke="#127b72" stroke-width="3" d="M'+last+'L'+x+' '+y+'"/>'
 svg+='<circle fill="'+(list[i]===b?'#d27823':'#0f766d')+'" cx="'+x+'" cy="'+y+'" r="6"><title>'+list[i].id+' · '+v+'</title></circle>'
 if(i===0||i===pts.length-1||pts.length<6)svg+='<text text-anchor="middle" x="'+x+'" y="154">'+list[i].date+'</text>'
 last=x+' '+y})
 $('trend').innerHTML='<svg width="100%" height="100%" viewBox="0 0 760 164" fill="#425967" font-size="14">'+svg+'</svg>'
 $('trendHelp').textContent=(pts.filter(x=>x!==null).length<2?t('缺少第二条可比读数，暂不计算进步。','No trend yet. Two comparable readings are needed.'):t('只连接同一任务、同一条件组的有效记录。','Only matched runs with usable data are connected.'))+t(' 时长差按两侧平均值之差除以较短一侧计算，每侧至少两个完整弯。',' Timing gap uses the shorter mean as denominator and requires two complete turns per side.')
}
let checks={}
try{checks=JSON.parse(localStorage.getItem('ski-training-days-v1')||'{}')}catch{}
function count(){let n=Object.values(checks[session('b').id]||{}).filter(Boolean).length;$('done').textContent=n+' / 6 '+t('雪日自评达标','days self-checked')}
function days(){
 const r=session('b'),state=checks[r.id]??={}
 $('plan').innerHTML=r.days.map((o,i)=>{let e=o.exercise;return '<details><summary>0'+(i+1)+'　'+v(e.name)+'</summary><p>'+v(e.volume)+'</p><p>'+v(o.cue)+'</p><ol>'+e.steps.map(x=>'<li>'+v(x)+'</li>').join('')+'</ol><p>'+link('https://www.youtube.com/watch?v='+e.video,t('看示范','Watch demo'))+'</p><label><input type="checkbox" data-day="'+i+'" '+(state[i]?'checked':'')+'>'+v(e.pass)+'</label></details>'}).join('')
 $('last').innerHTML='<b>'+t('上次目标复查','Follow-up on previous goals')+'</b><p>'+v(r.previous)+'</p>';count()
}
$('plan').onchange=e=>{checks[session('b').id][e.target.dataset.day]=e.target.checked;count();try{localStorage.setItem('ski-training-days-v1',JSON.stringify(checks))}catch{txt('store','此浏览器仅保留本次勾选。','Checks last for this session only.')}}
function translate(){
 document.documentElement.lang=en?'en':'zh-CN'
 txt('title','双板训练日志','Ski training journal');txt('lang','English','中文');txt('trenda','进步记录','Progress');txt('plana','六日训练','Practice');txt('dual','同步对照 · 右侧为选中记录','Compare turns · Right side selects the run');txt('skeleton','骨架','Skeleton');txt('trendTitle','可比记录趋势','Matched trends');txt('daytitle','六个雪日 · 每次 90 分钟','Six days · 90 min each');txt('store','展开训练日，达到自查标准后勾选。勾选保存在当前浏览器，不自动改变星级。','Expand a day to check the goal. Checks stay in this browser and do not change skill scores.')
 let m=idx('metric');$('metric').innerHTML=S.map((x,i)=>opt(i,l(x))).join('')+opt(10,t('左右弯时长差','Turn timing gap'));$('metric').value=m
}
for(let k of ['a','b']){$(k).onchange=()=>{fill(k,idx(k));pos=0;update()};$(k+'t').onchange=()=>{pos=0;update()}}
$('lang').onclick=()=>{en=!en;try{localStorage.setItem('ski-review-language',en?'en':'zh')}catch{}translate();for(let k of ['a','b'])fill(k,idx(k),idx(k+'t'));update()}
$('log').onclick=e=>{if(e.target.dataset.run!==undefined){fill('b',+e.target.dataset.run);pos=0;update();$('dual').scrollIntoView()}}
$('phases').onclick=e=>{if(e.target.dataset.i!==undefined)seek(schedule()[+e.target.dataset.i])}
$('swap').onclick=()=>{let i=idx('a'),j=idx('at');fill('a',idx('b'),idx('bt'));fill('b',i,j);update()}
$('metric').onchange=trend;$('bones').onchange=draw;$('seek').oninput=()=>seek(idx('seek'));$('prev').onclick=()=>seek(pos-1);$('next').onclick=()=>seek(pos+1)
$('play').onclick=()=>{if(running)return stop();start=performance.now()-pos/.03/idx('speed');running=true;txt('play','暂停','Pause');requestAnimationFrame(tick)}
$('speed').onchange=()=>{start=performance.now()-pos/.03/idx('speed')}
window.onresize=draw
translate();fill('a',Math.max(0,R.length-2));fill('b',R.length-1)
if(R.length===1&&session('b').turns.length>1)$('bt').value=(idx('at')+1)%session('b').turns.length
pos=schedule()[2]??0;if(pos>=schedule().at(-1))pos=0
update()
</script></main></html>
