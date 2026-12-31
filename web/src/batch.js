import {T,h} from './ui.js'
import {newVideo,loadVideo,releaseVideo,scan} from './media.js'
import {batchZip} from './batch-zip.js'
import {batchReplay} from './film-export.js'
import {preciseCSV,timeOf} from './kinematics.js'
import {fileId} from './file-id.js'
import {saveBlob} from './analysis-view.js'
import {rateControl} from './rate-control.js'

export function batchDialog(){
  const d=document.createElement('dialog')
  d.style.cssText='width:min(94vw,610px);max-height:89dvh;border:0;border-radius:18px;color:#123338'
  d.innerHTML=`<form method="dialog"><button class="btn small">${T('关闭','Close')}</button></form>
    <h2>${T('批量分析视频','Analyse multiple clips')}</h2>
    <p>${T('每段 1–60 秒，可选择采样速度。页面保持打开，完成后下载 ZIP。批量结果单独保存，复测前请逐片确认滑手。','Choose 1–60 second clips. Choose the sampling rate below. Keep this page open for the ZIP. Review the skier before adding runs to your season.')}</p>
    <fieldset><legend>${T('选择文件或整个文件夹','Choose clips or a folder')}</legend>
    <label class="btn small">${T('选择多段视频','Select videos')}<input hidden multiple type="file" accept="video/*,.mov,.m4v,.mp4"></label>
    <label id="folder-label" class="btn small">${T('选择文件夹','Select folder')}<input hidden multiple type="file" webkitdirectory></label>
    <div id="file-count"></div>${rateControl('batch-rate')}
    <label><input type="checkbox" id="with-replay"> ${T('包含无声回放（含人物画面，文件较大）','Include silent replays (large, includes people)')}</label></fieldset>
    <p role="status"></p><progress max="1" value="0"></progress>
    <div class="actions"><button class="btn primary" id="start-batch" disabled>${T('开始批量分析','Start batch')}</button>
    <button class="btn small" id="save-batch" hidden>${T('下载 ZIP','Download ZIP')}</button>
    <button class="btn small" id="share-batch" hidden>${T('系统分享 ZIP','Share ZIP')}</button></div><ol></ol>`
  document.body.append(d)
  const $=s=>d.querySelector(s),go=$('#start-batch'),save=$('#save-batch'),share=$('#share-batch'),status=$('[role=status]')
  let files=[],running,archive
  if(!('webkitdirectory' in $('input[type=file]')))$('#folder-label').hidden=true
  for(const input of d.querySelectorAll('input[type=file]'))input.onchange=()=>{
    files=[...input.files].filter(f=>/\.(mov|m4v|mp4|webm)$/i.test(f.name)||f.type.startsWith('video/'))
    input.value=''
    $('#file-count').textContent=files.length+T(' 段视频',' clips')
    go.disabled=!files.length
    save.hidden=share.hidden=true
    $('ol').textContent=status.textContent=''
  }
  d.onclose=()=>{running?.abort();d.remove()}
  save.onclick=()=>saveBlob(archive,archive.name)
  share.onclick=async()=>{try{await navigator.share({files:[archive]})}catch(e){if(e.name!=='AbortError')status.textContent=T('请下载后分享。','Share from Downloads.')}}
  go.onclick=async()=>{
    if(running){running.abort();return}
    running=new AbortController()
    const signal=running.signal,fps=+$('#batch-rate').value,zip=batchZip(),items=[]
    const want=$('#with-replay').checked,original=go.textContent
    save.hidden=share.hidden=true
    archive=null
    $('fieldset').disabled=true
    go.textContent=T('停止并保留已完成的结果','Stop and keep completed runs')
    $('ol').textContent=''
    try{
      for(const [i,file] of files.entries()){
        if(signal.aborted)break
        const prefix=String(i+1).padStart(4,'0')+'/',li=document.createElement('li')
        $('ol').append(li)
        const video=newVideo(),url=URL.createObjectURL(file)
        const entry={file:file.name,folder:prefix,model}
        const show=(label,x)=>{status.textContent=(i+1)+' / '+files.length+' · '+label;$('progress').value=(i+x)/files.length}
        try{
          show(T('读取视频','Reading video'),0)
          const info=await loadVideo(video,url,signal)
          if(info.duration<1||info.duration>60.001)throw Error('duration')
          const id=await fileId(file,signal)
          const report=await scan({file,video,fps,selection:{...info,start:0,end:info.duration,model}},signal,
            p=>show(T('分析中','Analysing'),(p.progress||0)*(want?.8:1)))
          if(!report.readings)throw Error('empty')
          const turns=report.turns.filter(t=>t.span).map(t=>t.number)
          zip.add(prefix+'angles.csv',preciseCSV(report,'parallel',turns))
          const rows=report.records.filter(x=>x.p).map(r=>({t:timeOf(r),p:r.p}))
          zip.add(prefix+'pose.json',JSON.stringify({schema:'ski-pose-1',id,rows}))
          zip.add(prefix+'turns.json',JSON.stringify({requestedFps:report.requestedFps,sourceRate:report.sourceRate,turns:report.turns,fps:report.fps,width:info.width,height:info.height}))
          if(report.cross)zip.add(prefix+'cross.json',JSON.stringify(report.cross))
          entry.readings=report.readings
          entry.fps=report.fps
          entry.requestedFps=fps
          entry.total=report.records.length
          if(want){
            const html=await batchReplay({file,info,report},(n,total)=>show(T('生成回放','Rendering replay'),.8+.2*n/total),()=>!signal.aborted)
            zip.add(prefix+'replay.html',html)
          }
          entry.status=report.stats?.recovered?T('已重新找人，请核对人物','Reacquired subject. Check the skier.'):T('已完成','Complete')
        }catch(e){
          entry.status=signal.aborted?T('已停止','Stopped'):entry.readings?T('仅导出数据，回放未生成','Data only, replay failed'):e.message==='duration'?T('请先剪至 1–60 秒','Trim to 1–60 seconds'):T('未取得可用结果，请单独打开检查','Open separately to check')
        }finally{releaseVideo(video);URL.revokeObjectURL(url)}
        li.textContent=file.name+' · '+entry.status+(entry.fps?' · '+entry.fps+' fps · '+entry.readings+'/'+entry.total:'')
        items.push(entry)
      }
      const done=items.filter(x=>x.readings).length
      status.textContent=T('已生成分析数据 ','Runs with data ')+done+' / '+files.length
      if(!signal.aborted)$('progress').value=1
      if(done&&d.open){
        zip.add('index.json',JSON.stringify(items,null,2))
        zip.add('index.html','<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>'+T('弯弯看','TurnPeek')+'</title><h1>'+T('弯弯看','TurnPeek')+'</h1><ol>'+items.map(x=>'<li>'+h(x.file)+' · '+x.status+(x.readings?' <a href="'+x.folder+'angles.csv">CSV</a> '+(want&&x.status===T('已完成','Complete')?'<a href="'+x.folder+'replay.html">'+T('回放','Replay')+'</a>':''):'')+'</li>').join('')+'</ol>')
        archive=zip.file()
        save.hidden=false
        share.hidden=!(navigator.share&&navigator.canShare?.({files:[archive]}))
      }
    }finally{running=null;go.textContent=original;$('fieldset').disabled=false}
  }
  d.showModal()
}
