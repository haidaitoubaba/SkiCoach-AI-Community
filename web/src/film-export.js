import {openFrames} from './paused.js'
import {timeOf,study} from './kinematics.js'
import {T} from './ui.js'
import {saveBlob} from './analysis-view.js'
import {LINKS} from './pose.js'

// The reader strips audio and metadata by drawing decoded samples.
// This function is serialized into a standalone document. Keep it self-contained.
function replay(clips,links){
  const $=id=>document.getElementById(id)
  let timer=0,serial=0
  const range=$('time')
  const selection=clips.map((clip,j)=>{
    const s=$('pick'+j)
    for(const t of clip.turns)s.add(new Option('#'+t.number+' '+(t.side<0?'←':'→')+' '+t.start.toFixed(2)+' s',String(t.number)))
    s.onchange=()=>{stop();range.value=0;draw()}
    return s
  })
  const current=j=>clips[j].turns.find(t=>t.number===+selection[j].value)||{a:0,b:clips[j].frames.length}
  function draw(){
    const token=++serial
    clips.forEach((clip,j)=>{
      const t=current(j)
      const index=Math.min(t.b-1,t.a+Math.floor(+range.value*(t.b-t.a)/100000))
      const f=clip.frames[index],c=$('frame'+j),g=c.getContext('2d')
      const img=new Image()
      img.onload=()=>{
        if(token!==serial)return
        c.width=img.width;c.height=img.height;g.drawImage(img,0,0)
        const p=f.p
        if(p&&$('pose').checked){
          g.lineWidth=Math.max(2,c.height/260)
          for(const [a,b] of links)if(p[a][2]>=.55&&p[b][2]>=.55){
            g.strokeStyle=b>8?'#ffc765':'#4dfbd9';g.beginPath()
            g.moveTo(p[a][0]*c.width,p[a][1]*c.height)
            g.lineTo(p[b][0]*c.width,p[b][1]*c.height);g.stroke()
          }
        }
        $('label'+j).textContent=f.t.toFixed(2)+' s · '+f.v.map(x=>x==null?'—':x.toFixed(1)+'°').join(' / ')
      }
      img.src=f.image
    })
  }
  function stop(){clearInterval(timer);timer=0;$('play').textContent='▶'}
  function step(n){
    const t=current(0),count=t.b-t.a
    let index=Math.min(count-1,Math.floor(+range.value*count/100000))+n
    if(index>=count)index=timer?0:count-1
    range.value=Math.ceil(Math.max(0,index)*100000/count)
    draw()
  }
  $('play').onclick=()=>{
    if(timer)return stop()
    $('play').textContent='Ⅱ'
    timer=setInterval(()=>step(1),1000/clips[0].fps/+$('speed').value)
  }
  $('prev').onclick=()=>{stop();step(-1)}
  $('next').onclick=()=>{stop();step(1)}
  range.oninput=()=>{stop();draw()}
  $('pose').onchange=draw
  $('speed').onchange=()=>{if(timer){stop();$('play').click()}}
  draw()
}
async function encode(source,level,progress,alive){
  const r=source.report,reader=await openFrames(source.file,source.info||r)
  if(!reader)throw Error()
  const readings=study(r,level).frames,frames=[]
  try{
    for await(const f of reader.get(r.records.map(timeOf),640)){
      if(!alive()||!f)throw Error()
      const i=frames.length, row=r.records[i],v=readings[i]
      const blob=await (f.canvas.convertToBlob?f.canvas.convertToBlob({type:'image/jpeg',quality:.72}):new Promise(resolve=>f.canvas.toBlob(resolve,'image/jpeg',.72)))
      const image=await new Promise((ok,fail)=>{
        const reader=new FileReader()
        reader.onload=()=>ok(reader.result)
        reader.onerror=fail
        reader.readAsDataURL(blob)
      })
      frames.push({t:timeOf(row),p:row.p,image,v:[v.body,v.kneeL,v.kneeR]})
      if(i%10===0)progress(i,r.records.length)
    }
  }finally{reader.close()}
  return {fps:r.fps,frames,turns:r.turns.map(({a,b,number,side,start})=>({a,b,number,side,start}))}
}
export function filmExport(el,sources,levels){
  if(sources.some(s=>!s.file||s.report.demo)){el.hidden=true;return}
  el.innerHTML=`<summary>${T('导出全时段回放','Save full replay')}</summary>
    <p>${T('含所选时段的无声全景、骨架、角度和可重选的弯次。可能拍到旁人，文件较大。','Includes silent full views of the analyzed ranges, poses, angles and selectable turns. The file can be large and include bystanders.')}</p>
    <button type="button" class="btn small">${T('生成离线 HTML','Build offline HTML')}</button><p role="status"></p>`
  let running=false
  const button=el.querySelector('button'),status=el.querySelector('[role=status]'),start=button.textContent
  button.onclick=async()=>{
    if(running){running=false;button.disabled=true;return}
    running=true
    button.textContent=T('停止','Stop')
    const alive=()=>running&&el.isConnected
    try{
      const clips=[]
      for(const [j,s] of sources.entries())clips.push(await encode(s,levels[j],(i,n)=>{status.textContent='AB'[j]+' · '+i+' / '+n},alive))
      if(!alive())return
      const html=replayPage(clips)
      saveBlob(new Blob([html],{type:'text/html'}),'TurnPeek-Replay.html')
      status.textContent=T('已生成回放。','Replay generated.')
    }catch{status.textContent=running?T('生成失败，请缩短时段或换用支持逐帧读取的浏览器。','Try a shorter range or a browser with frame decoding.'):T('已停止','Stopped')}
    finally{running=false;button.disabled=false;button.textContent=start}
  }
}

function replayPage(clips){
  return `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
      <meta http-equiv="Content-Security-Policy" content="default-src 'none';img-src data:;script-src 'unsafe-inline';style-src 'unsafe-inline'">
      <title>${T('弯弯看','TurnPeek')}</title><style>body{max-width:940px;margin:auto;padding:16px;background:#f2f8f7;color:#10303a;font:16px/1.6 system-ui}main{display:flex;gap:8px}section{flex:1;min-width:0}canvas,select{width:100%}canvas{height:48vh;object-fit:contain;background:#102f36}button,select{padding:10px;font:inherit}#time{width:100%}#speed{width:6em}</style>
      <h2>${T('弯弯看','TurnPeek')} · ${T('整弯回放','Whole-turn replay')}</h2>
      <p>${T('原片时间 · 侧倾 / 画面左膝 / 右膝。按整段进度同步。','Source time · Lean / screen-left knee / right knee. Synced by relative progress.')}</p>
      <main>${clips.map((_,j)=>`<section><label>${'AB'[j]}<select id="pick${j}"><option value="-1">${T('全时段','Full range')}</option></select></label><canvas id="frame${j}"></canvas><div id="label${j}"></div></section>`).join('')}</main>
      <input type="range" id="time" min="0" max="100000" value="0">
      <button id="prev">−1</button><button id="play">▶</button><button id="next">+1</button>
      <select id="speed">${[.125,.25,.5,.75,1,1.25,1.5,1.75].map(n=>`<option value="${n}" ${n===.5?'selected':''}>${n}×</option>`).join('')}</select>
      <label><input type="checkbox" id="pose" checked>${T('骨架','Pose')}</label>
      <script>(${replay.toString()})(${JSON.stringify(clips).replaceAll('<','\\u003c')},${JSON.stringify(LINKS)})</script>`
}
export async function batchReplay(source,progress,alive){
  return replayPage([await encode(source,'parallel',progress,alive)])
}
