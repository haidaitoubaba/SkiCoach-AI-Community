// A self-contained report can play its own evidence without a server.
// Encoding is available only through the local application.
<!--paused-frame-->
function buildPhoneReplay(reportName,onMac){
 const dialog=$('pocketDialog'), player=$('pocketPlayer'), download=$('pocketDownload')
 const mode=$('pocketMode'), retry=$('pocketRetry'), status=$('pocketStatus')
 pausedFrame(player)
 const available=onMac||d.synthetic&&location.protocol==='http:'&&location.hostname==='127.0.0.1'&&reportName==='sample.html'
 const controls=$('pocketControls'),scrub=$('pocketScrub')
 const stamp=s=>Math.floor(s/60)+':'+String(Math.floor(s)%60).padStart(2,'0')
 const position=()=>{
  if(!Number.isFinite(player.duration))return
  const elapsed=stamp(player.currentTime),total=stamp(player.duration)
  scrub.value=player.currentTime
  scrub.setAttribute('aria-valuetext',elapsed+' / '+total)
  txt('pocketTime',elapsed+' / '+total)
  txt('pocketPlay',player.ended?L('重播','Replay'):player.paused?L('播放','Play'):L('暂停','Pause'))
 }
 const toggle=()=>{
  if(!player.paused){player.pause();return}
  if(player.ended)player.currentTime=0
  player.play().catch(()=>{})
 }
 $('pocketPlay').onclick=player.onclick=toggle
 for(const event of ['pause','play','ended','timeupdate','seeked'])player.addEventListener(event,position)
 scrub.oninput=()=>{player.pause();player.currentTime=Number(scrub.value)}
 let state=null, movie='', serial=0, stopWaiting=()=>{}
 const label=side=>side<0?L('画面左倾','Left lean'):L('画面右倾','Right lean')
 const clear=()=>{
  stopWaiting()
  player.onerror=player.onloadeddata=null
  player.pause()
  player.hidden=true
  controls.hidden=true
  download.hidden=true
  download.removeAttribute('href')
  if(movie){
    player.removeAttribute('src')
    player.load()
    URL.revokeObjectURL(movie)
    movie=''
  }
 }
 function offer(data){
   state=available&&data?.clips.length?data:null
   $('phoneReplay').hidden=!state
   $('phoneCompare').hidden=!state?.previous
   txt('phoneReplay',L('制作手机回放视频','Make a phone replay'))
   txt('phoneCompare',L('同步回看两次滑行','Replay the two runs together'))
   if(!state&&dialog.open)dialog.close()
 }
 async function make(){
   if(!state||!dialog.open)return
   const turn=++serial
   clear()
   const {current,clips,previous,revision,title,action,date}=state
   const side=Number(mode.value), pair=!!side, two=pair||clips.length>1
   mode.disabled=true
   retry.hidden=true
   status.hidden=false
   txt('pocketStatus',L('正在这台电脑上制作视频…','Preparing the video on this computer…'))
   const pairLine=pair?L('上方 · 上次 ','Top · Earlier ')+previous.date+'\n'+L('下方 · 本次 ','Bottom · Now ')+current.date:''
   txt('pocketPair',pair?pairLine:clips.map(id).join('  /  ')+L(' · 本次滑行',' · This run'))
   const note=two?L('两弯同时半速起播，先结束的一弯会定格。','Both turns start together at half speed. The shorter one holds its last frame.'):
     L('这一弯按半速播放，弯尾定格一秒。','This turn plays at half speed and holds its final frame for one second.')
   txt('pocketHow',note+L('用时按原速标注。这里只看代表弯，统计包含全部已选弯。',' Times show the original speed. The numbers in the report use all selected turns.'))
   txt('pocketPrivacy',L('无声视频会保留人物和背景。保存后可用隔空投送或数据线传到手机。','The silent video shows people and surroundings. Transfer it by AirDrop or cable after saving.'))
   try{
    const response=await fetch('phone-replay',{method:'POST',headers:{'Content-Type':'application/json'},
      body:JSON.stringify({name:reportName,clip:current.clip,ids:current.turns.map(t=>t.num),
        english:en,side,title,action,date,previous:pair?previous.clip:null,revision})})
    if(!response.ok)throw response.status
    const blob=await response.blob()
    if(!dialog.open||turn!==serial)return
    movie=URL.createObjectURL(blob)
    download.download='SkiCoach-'+(pair?(side<0?'Left-':'Right-'):'Replay-')+(current.date||'Video')+'.mp4'
    download.href=movie
    txt('pocketDownload',L('保存视频','Save video')+' · MP4 · '+(blob.size/1048576).toFixed(1)+' MB')
    download.hidden=false
    const unavailable=()=>{
      if(!movie||turn!==serial||!dialog.open)return
      player.hidden=true
      controls.hidden=true
      status.hidden=false
      txt('pocketStatus',L('这里无法预览。保存后用视频播放器打开。','Preview unavailable. Save the video to watch it in a media player.'))
    }
    player.onloadeddata=()=>{
      if(!movie||turn!==serial||!dialog.open)return
      status.hidden=true
      player.hidden=false
      controls.hidden=false
      scrub.max=player.duration
      scrub.setAttribute('aria-label',L('跳到回放中的位置','Seek through replay'))
      position()
      if(!matchMedia('(prefers-reduced-motion:reduce)').matches)player.play().catch(()=>{})
    }
    player.setAttribute('aria-label',$('pocketPair').textContent)
    player.onerror=unavailable
    player.src=movie
    player.hidden=false
    player.load()
    stopWaiting=firstPicture(player,unavailable)
   }catch(error){
    if(!dialog.open||turn!==serial)return
    txt('pocketStatus',error===412?
      L('雪季记录已更新。请从「我的雪季」重新打开录像，核对后再试。','The season log has changed. Reopen the run in My season and check it again.'):
      error===409?L('另一段录像还在处理中。请稍后再试。','Another clip is still processing. Try again shortly.'):
      error===400?L('无法读取选中的弯。请检查两次录像能否打开，改选 1 至 30 秒的完整弯。','Check that each recording opens. Choose complete turns lasting 1 to 30 seconds.'):
      L('视频没能做好。请保持应用打开，再试一次。也可以改存练习卡。','Keep SkiCoach open and try again, or save a practice card instead.'))
    retry.hidden=error===412||error===400
   }finally{
    if(turn===serial)mode.disabled=false
   }
 }
 function open(pair,side=-1){
   if(!state||pair&&!state.previous)return
   v.pause()
   txt('pocketTitle',L('手机回放','Phone replay'))
   txt('pocketClose',L('关闭','Close'))
   txt('pocketRetry',L('再试一次','Try again'))
   txt('pocketChoiceText',L('想看哪一段？','What would you like to see?'))
   mode.replaceChildren(new Option(L('本次滑行','This run'),'0'))
   if(state.previous)for(const side of [-1,1]){
     mode.add(new Option(L('两次滑行 · ','Both runs · ')+label(side),String(side)))
   }
   $('pocketChoice').hidden=!state.previous
   mode.value=pair?(side===1?'1':'-1'):'0'
   dialog.showModal()
   dialog.scrollTop=0
   make()
 }
 $('phoneReplay').onclick=()=>open(false)
 $('phoneCompare').onclick=()=>open(true)
 $('pocketClose').onclick=()=>dialog.close()
 dialog.addEventListener('close',()=>{serial++;clear()})
 mode.onchange=make
 retry.onclick=make
 return {offer,compare:side=>open(true,side)}
}
