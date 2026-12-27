<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Ski Coach 2.1</title>
<style>
*{box-sizing:border-box}body{font:16px/1.65 system-ui;color:#122f41;margin:0;background:linear-gradient(145deg,#dce9f1,#f4f9fa);min-height:100vh}main{width:min(920px,93%);margin:auto;padding:4vh 0}header,footer{display:flex;justify-content:space-between;align-items:center;gap:12px}b{letter-spacing:.09em}article{margin:26px 0;background:white;box-shadow:0 16px 55px #20496812;border-radius:26px;overflow:hidden;display:grid;grid-template-columns:1fr 1.2fr}section{padding:clamp(18px,3.2vw,38px)}section:first-child{background:#0b3347;color:white;display:flex;flex-direction:column;justify-content:space-between}h1{font-size:clamp(26px,3vw,36px);line-height:1.3;letter-spacing:-.035em}svg{width:100%;margin:12px 0}small{color:#547083}section:first-child small{color:#98ecda}button,a,label{cursor:pointer;font:inherit;text-decoration:none;color:inherit}button,a{border-radius:14px;border:0;padding:10px 18px;background:#deebef;font-weight:600}#go,a{background:#006c61;color:white;width:100%;text-align:center;margin:14px 0;padding:14px}button:disabled{opacity:.45;cursor:default}label{display:grid;place-content:center;background:#eef6f8;border:2px dashed #a0bfc8;text-align:center;border-radius:17px;padding:16px;min-height:210px}label.over{background:#d9f7ec}video{display:block;max-width:100%;max-height:320px;margin:auto;cursor:crosshair}#preview{position:relative;width:fit-content;margin:auto}#dot{position:absolute;width:30px;height:30px;border:3px solid #83ffe4;border-radius:50%;box-shadow:0 0 0 2px #033;transform:translate(-50%,-50%);pointer-events:none}input,progress{width:100%;accent-color:#007866}#name{overflow-wrap:anywhere}a:not([hidden]){display:block}[hidden]{display:none!important}@media(max-width:670px){article{display:block}svg{display:none}h1{margin:8px 0}p{margin:8px 0}}
</style>
<main><header><b>◢　SKI COACH　2.1</b><button id="lang">English</button></header>
<article><section><div><small data-en="LOCAL VIDEO REVIEW">本机视频分析</small><h1 data-en="Review your turns on snow">看清每一个弯</h1><p data-en="Choose a clip to create an interactive replay with pose estimates, turn timing and drills. No account needed.">选一段录像，生成带骨架、转弯节奏和练习建议的互动报告。无需登录。</p></div>
<svg viewBox="0 0 340 180" fill="none"><path d="M0 123 110 18 162 70 198 35 340 155 340 180 0 180" fill="#205168"/><path d="M0 123 110 18 162 70 198 35 340 155" stroke="#94bfc9" stroke-width="2"/><path d="M62 64 110 18 148 56 113 45 94 59 92 48Z M173 60 198 35 230 62 197 50Z" fill="#e4f1f4"/><path d="M125 80C245 56 305 99 193 111S67 136 184 169" stroke="#7ae6c9" stroke-width="4" stroke-linecap="round"/><circle cx="184" cy="169" r="6" fill="#ffb15d"/></svg>
<small data-en="Best with a short, continuous shot. Keep the skier in frame, helmet to boots.">建议用连续短片，尽量让头盔到雪靴都在画面内。</small></section>
<section><label id="drop" for="clip"><strong data-en="＋ Choose or drop a clip">＋ 选择或拖入录像</strong><small>MP4 · MOV · M4V　≤ 1 GB</small></label><input hidden type="file" accept=".mov,.mp4,.m4v" id="clip">
<div id="chosen" hidden><div id="preview"><video muted playsinline id="vid"></video><i hidden id="dot"></i></div><input type="range" id="slide" min="0" max="1" step=".001" value=".5"><small id="name"></small><p data-en="Tracking is automatic. If several people are visible, pause on a clear frame and click your skier.">默认自动跟踪。多人同框时可拖动进度条，点选要跟踪的人。</p><button id="reset" data-en="Change clip">重新选片</button> <button id="clear" data-en="Auto track">自动选择</button></div>
<div style="margin-top:12px"><button id="addRef" data-en="＋ Compare with a demo (optional)">＋ 添加示范视频对比（可选）</button><input id="ref" type="file" accept=".mov,.mp4,.m4v" hidden><small style="overflow-wrap:anywhere;display:block" id="refName"></small><button id="removeRef" hidden data-en="Remove demo">移除示范</button></div>
<details id="corrections" hidden><summary data-en="Edit turns in seconds (optional)">手动补弯或调整边界（可选）</summary>
<small data-en="Leave blank for automatic selection. For each clip, paste the complete list from its report, then edit or add a line. One start and end in seconds per line, at least one second, ordered without overlaps. Unreliable intervals remain excluded.">留空自动识别。可粘贴报告中的整组边界，编辑或补充一行。每行填写起止秒数，至少一秒，按序不重叠。低可信区间仍将排除。</small>
<label>A <textarea id="editA" rows="4" placeholder="5.50 12.97" style="width:90%"></textarea></label>
<label>B <textarea id="editB" rows="4" placeholder="0.93 4.03" style="width:90%"></textarea></label></details>
<button id="go" disabled data-en="Analyze and create report">一键分析并生成报告</button><progress id="bar" value="0" max="100" hidden></progress><div role="status" id="status"></div><a hidden id="report" target="_blank" data-en="Open report ↗">打开报告 ↗</a><small data-en="Saved automatically in">自动保存到</small> <small>02_Video_Analysis/Auto</small></section></article>
<footer><small data-en="Your video stays on this computer. Single reports include the scene, comparisons include cropped frames. Both are silent.">视频仅在本机处理。单片报告包含完整画面，对照报告包含裁剪片段，均无声。</small></footer></main>
<script>
const $=id=>document.getElementById(id),v=$('vid'),say=s=>$('status').textContent=s
let file,point=null,en=false,busy=false
const tr=(a,b)=>en?b:a
$('lang').onclick=()=>{en=!en;document.querySelectorAll('[data-en]').forEach(e=>{e.dataset.zh??=e.textContent;e.textContent=en?e.dataset.en:e.dataset.zh});$('lang').textContent=tr('English','简体中文')}
function clearPoint(){point=null;$('dot').hidden=true}
function choose(f){
 if(!f||busy)return
 if(!/\.(mov|mp4|m4v)$/i.test(f.name)||!f.size||f.size>1024**3)return say(tr('请选择 1 GB 内的 MP4、MOV 或 M4V。','Choose an MP4, MOV or M4V up to 1 GB.'))
 if(v.src)URL.revokeObjectURL(v.src);file=f;$('editA').value='';clearPoint();say('');$('report').hidden=true;$('name').textContent=f.name;$('chosen').hidden=false;$('drop').hidden=true
 v.onloadedmetadata=()=>{v.currentTime=v.duration*.5;$('slide').value=.5}
 v.onerror=()=>say(tr('浏览器无法预览，仍可尝试自动分析。','Preview unavailable. You can still try automatic analysis.'))
 v.src=URL.createObjectURL(f);$('go').disabled=false
}
$('clip').onchange=e=>choose(e.target.files[0])
document.ondragover=e=>{e.preventDefault();$('drop').classList.add('over')}
document.ondrop=e=>{e.preventDefault();$('drop').classList.remove('over');choose(e.dataTransfer.files[0])}
$('slide').oninput=e=>{clearPoint();if(v.duration)v.currentTime=v.duration*e.target.value}
v.onclick=e=>{if(busy||!v.videoWidth||v.seeking)return;let b=v.getBoundingClientRect(),x=(e.clientX-b.x)/b.width,y=(e.clientY-b.y)/b.height;point=[v.currentTime,x,y];$('dot').hidden=false;Object.assign($('dot').style,{left:x*100+'%',top:y*100+'%'})}
$('clear').onclick=clearPoint;$('reset').onclick=()=>location.reload()
let demo=null
$('addRef').onclick=()=>$('ref').click()
$('ref').onchange=e=>{
 let a=e.target.files[0];if(!a)return
 if(!a.size||a.size>1024**3||!/[.](mov|mp4|m4v)$/i.test(a.name))return say(tr('示范片需为 1 GB 内的 MP4、MOV 或 M4V。','Select a demo up to 1 GB.'))
 demo=a;$('editB').value='';$('corrections').hidden=false;$('refName').textContent='B · '+a.name;$('removeRef').hidden=false
}
$('removeRef').onclick=()=>{demo=null;$('corrections').hidden=true;$('ref').value='';$('refName').textContent='';$('removeRef').hidden=true}
$('go').onclick=async()=>{
 busy=true;$('report').hidden=true;$('bar').hidden=false;$('bar').value=0;for(let k of ['go','slide','reset','clear','addRef','removeRef'])$(k).disabled=true
 try{
 say(tr('正在读取本机文件…','Reading local file…'))
 const turns=demo?['editA','editB'].map(k=>$(k).value.trim().replaceAll('，',' ').replaceAll(',',' ')):['','']
 for(const text of turns){
  let end=0
  if(text.length>3000)throw Error(tr('边界列表过长','Too many intervals'))
  if(text)for(const row of text.split(/\n/)){
   if(!row.trim())continue
   const parts=row.trim().split(/\s+/).map(Number)
   if(!/^[0-9. \t]+$/.test(row)||parts.length!==2||parts.some(x=>!Number.isFinite(x))||parts[0]<end||parts[1]-parts[0]<.99999)throw Error(tr('请检查每行的起止秒数和顺序','Check start/end times and order'))
   end=parts[1]
  }
 }
 let r=await fetch('run',{method:'POST',body:demo?new Blob([file,demo]):file,headers:{'X-Source-Bytes':String(file.size),'Content-Type':'application/octet-stream','X-Point':JSON.stringify(point),'X-Turns':JSON.stringify(turns)}})
 if(!r.ok)throw Error(String(r.status))
 while(true){
 let s=await (await fetch('status')).json(),n=s.progress
 if(n<0)throw Error(s.error)
 $('bar').value=n
 if(n===100){$('report').href=s.name;$('report').hidden=false;say(tr('已保存 · ','Saved · ')+s.name);break}
 if(demo)say((n>=96?tr('生成对照报告','Rendering comparison'):n>=50?tr('B · 示范跟踪','B · Tracking demo'):tr('A · 个人跟踪','A · Tracking skier'))+'　'+n+'%')
 else say((n<10?tr('整理视频','Preparing video'):n<20?tr('跟踪滑雪者','Finding skier'):n<92?tr('逐帧识别姿态','Estimating poses'):tr('生成报告','Rendering report'))+'　'+n+'%')
 await new Promise(done=>setTimeout(done,850))
 }
 }catch(e){say(tr('分析未完成，请检查视频或改用清晰近景。','Analysis incomplete. Try a clearer clip. ')+e.message)}
 finally{busy=false;for(let k of ['go','slide','reset','clear','addRef','removeRef'])$(k).disabled=false}
}
</script></html>
