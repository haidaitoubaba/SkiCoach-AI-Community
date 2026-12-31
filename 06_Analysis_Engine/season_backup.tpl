// A download is not proof of a backup. To verify, let the user select
// the finished ZIP, check it in isolation, and show what would be added.
const seasonBackup=(()=>{
 const dialog=$('transferDialog'),picker=$('restoreFile'),open=$('transferOpen')
 let count=0,revision='',stage=null,running='',timer=0,unreadable=false
 const status=s=>{
   text('fileOutcome',s)
   if(s&&dialog.open)dialog.scrollTop=0
 }
 const changes=(add,repair,done=false)=>{
   const parts=[]
   if(add)parts.push(tr((done?'已恢复 ':'新增 ')+add+' 趟',(done?'Added ':'Add ')+add+(add===1?' run':' runs')))
   if(repair)parts.push(tr((done?'已补回 ':'补回 ')+repair+' 份回放',(done?'Recovered ':'Recover ')+repair+(repair===1?' replay':' replays')))
   return parts.join(tr('，',' · '))
 }
 function state(size,bad,rev){
  count=size;unreadable=!!bad;revision=rev
  $('makeBackup').hidden=$('backupSeason').hidden=!count
  $('backupOptions').hidden=!count
  $('makeBackup').disabled=$('backupSeason').disabled=unreadable||!!running
  $('checkBackup').disabled=unreadable||!!running
  $('transferIssue').hidden=!unreadable
  $('transferCount').textContent=tr('全部 '+count+' 趟，包括回放','All '+count+(count===1?' run':' runs')+' with replays')
 }
 function setRunning(value){
   running=value
   state(count,unreadable,revision)
   clearInterval(timer)
   $('addRuns').disabled=$('discardBackup').disabled=!!value
   const verb=value==='inspect'?tr('正在核对备份','Checking backup'):value==='prepare'?
     tr('正在整理回放','Preparing replays'):tr('正在恢复记录','Adding runs')
   text('transferOpen',value?verb+'…':tr('备份与恢复','Backup & restore'))
   if(!value)return
   status(verb+'…')
   if(value!=='add')timer=setInterval(async()=>{
     try{
       const progress=await fetch('archive/progress',{cache:'no-store'})
       const {current,total}=await progress.json()
       if(total&&running===value)status(verb+' · '+current+' / '+total)
     }catch{}
   },700)
 }
 function sizeLabel(bytes){
   return bytes>=2**30?(bytes/2**30).toFixed(2)+' GB':(bytes/2**20).toFixed(1)+' MB'
 }
 function failure(reason,action){
   if(reason==='busy')return tr('另一个备份任务还在进行。稍后重试。','Another backup task is still running. Try again shortly.')
   if(reason==='space')return tr('这台电脑的空间不足。腾出空间后重试。','This computer needs more free space. Make room and try again.')
   if(reason==='stale')return tr('雪季记录有变化。请重新打开「我的雪季」再试。','Your season changed. Reopen My season and try again.')
   if(reason==='limit')return tr('请选择完整的 ZIP 备份，最大 64 GB。','Choose a complete ZIP backup up to 64 GB.')
   if(reason==='conflict')return tr('发现可能重复的录像、复测条件冲突或超过 366 趟。保留了本机内容。请核对两份记录。','These runs may repeat a video, conflict with linked checks or exceed 366 runs. Local runs are unchanged. Compare the logs.')
   if(action==='prepare')return tr('无法备份全部视频。请检查原报告是否还在训练文件夹，或先导出记录。','Some replays could not be backed up. Check for missing reports or export the log separately.')
   if(action==='inspect')return tr('无法核对这份备份。请选 SkiCoach 导出的完整 ZIP，无需解压。没有写入记录。','Could not verify this backup. Choose the complete SkiCoach ZIP without unpacking it. No runs were added.')
   return tr('请重新打开「我的雪季」检查记录，再选择备份。','Reopen My season to check your runs, then choose the backup again.')
 }
 function post(action,data){
   const upload=action==='inspect'
   return fetch('archive/'+action,{method:'POST',headers:{'Content-Type':upload?'application/zip':'application/json'},
     body:upload?data:JSON.stringify(data),cache:'no-store'})
 }
 function back(){
   stage=null
   $('restorePreview').hidden=true
   $('restoreComplete').hidden=true
   $('transferOptions').hidden=false
 }
 function discard(){
   if(stage&&!running)post('discard',{ticket:stage.ticket}).catch(()=>{})
   back()
 }
 async function task(action,data){
   if(running)return
   setRunning(action)
   try{
    const response=await post(action,data),result=await response.json()
    if(!response.ok)throw Error(result.error)
    if(action==='prepare'){
     const a=document.createElement('a')
     a.href='archive/download/'+result.ticket
     a.download='SkiCoach-Replays-'+result.last+'-'+result.runs+'.zip'
     dialog.append(a)
     a.click()
     a.remove()
     status(tr('已请求下载 '+result.runs+' 趟回放（'+sizeLabel(result.size)+'）。下载完成后，选回这份 ZIP 就能核对。',
       'Download requested for '+result.runs+' runs ('+sizeLabel(result.size)+'). Once saved, choose the ZIP here to verify it.'))
    }else if(action==='inspect'){
      stage=result
      const {first,last,runs,kept,changed,add,repair}=result
      const when=first===last?first:first+' – '+last
      $('restorePreview').hidden=false
      $('transferOptions').hidden=true
      text('backupDates',when+tr(' · 共 '+runs+' 趟',' · '+runs+(runs===1?' run':' runs')))
      text('restoreTitle',repair?tr('本机有 '+repair+' 份回放缺失或已改动',repair+(repair===1?' replay is missing or changed':' replays are missing or changed')):
        add?tr('可新增 '+add+' 趟','Ready to add '+add+(add===1?' run':' runs')):
        tr('核对完成，所有滑行已在本机','Verified. All runs are already here.'))
      text('backupKept',kept?tr('本机已有 '+kept+' 趟。',kept+(kept===1?' run is already here. ':' runs are already here. '))+
        (changed?tr('其中 '+changed+' 趟内容不同，保留本机版本。',changed+' differ. Local versions will be kept.'):''):
        tr('这份备份里的记录和视频已逐一核对。','All records and replays in this backup were checked.'))
      if(repair)$('backupKept').append(tr('补回时另存一份回放，保留原有文件和手动更正。',' A new replay will be linked. Existing files and your corrections are kept.'))
      $('addRuns').hidden=!(add||repair)
      text('addRuns',repair?changes(add,repair):tr('恢复 '+add+' 趟到我的雪季','Add '+add+(add===1?' run':' runs')+' to My season'))
      text('discardBackup',add||repair?tr('取消，不恢复','Cancel without adding'):tr('返回','Back'))
      status('')
      if(dialog.open)$('restoreTitle').focus()
    }else{
      back()
      await library.reloaded()
      status('')
      $('transferOptions').hidden=true
      $('restoreComplete').hidden=false
      text('restoredCount',changes(result.added,result.repaired,true))
      if(dialog.open)$('restoredCount').focus()
    }
   }catch(error){
     if(action==='add')back()
     status(failure(error.message,action))
   }finally{setRunning('')}
 }
 open.onclick=()=>{if(!dialog.open)dialog.showModal()}
 $('seeRestored').onclick=$('transferClose').onclick=()=>dialog.close()
 dialog.onclose=()=>{
   if(!running){
     discard()
     status('')
   }
 }
 $('checkBackup').onclick=()=>picker.click()
 picker.onchange=()=>{
   const file=picker.files[0]
   picker.value=''
   if(!file)return
   if(!file.name.toLowerCase().endsWith('.zip')||!file.size||file.size>64*2**30){
     status(failure('limit','inspect'));return
   }
   task('inspect',file)
 }
 $('makeBackup').onclick=()=>task('prepare',{revision})
 $('addRuns').onclick=()=>{if(stage?.add||stage?.repair)task('add',{ticket:stage.ticket})}
 $('discardBackup').onclick=()=>{discard();status('');$('checkBackup').focus()}
 return {state,status}
})()
