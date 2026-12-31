// One example per available side. Choose a duration near that side's
// mean, so an extreme turn does not stand in for the whole recording.
function practiceClips(chosen){
 return [-1,1].map(side=>Season.exampleTurn(chosen,side)).filter(Boolean)
}
const sourceSeconds=i=>(i+(d.sourceRange?.[0]||0))/30
const replayTime=t=>d.sourceRange?
 L('选段 '+sec(t.a/30)+' · 原片 '+sec(sourceSeconds(t.a)),
   'Section '+sec(t.a/30)+' · Source '+sec(sourceSeconds(t.a))):
 L('从 '+sec(t.a/30)+' 回看','Replay from '+sec(t.a/30))
function showPracticeClips(clips,onPlay){
 const root=$('planEvidence')
 root.replaceChildren()
 for(const t of clips){
  const preview=d.previews?.[t.number]
  const card=document.createElement('button')
  const title=document.createElement('b'),stamp=document.createElement('small'),note=document.createElement('small')
  if(preview){
   const picture=document.createElement('span'),img=document.createElement('img')
   picture.className='snapshot';img.src='data:image/jpeg;base64,'+preview.image
   img.alt=L('原片 '+sec(sourceSeconds(preview.frame))+' 的画面','Source frame at '+sec(sourceSeconds(preview.frame)))
   picture.append(img);card.append(picture)
  }
  title.textContent=id(t)+' · '+(t.side===-1?L('画面左倾','Left lean'):L('画面右倾','Right lean'))
  stamp.textContent=replayTime(t)
  note.textContent=L('用时 ','Duration ')+sec(dur(t))+(t.gap>=4?L(' · 已核对缺口',' · Reviewed gap'):'')
  card.append(title,stamp,note)
  card.onclick=()=>onPlay(t)
  root.append(card)
 }
}

// Local PNG for the phone. No stills, source name, locations or tracking data.
function practiceCard({title,action,test,clips,meta,evidence,shot,checks}){
 const width=1080,pad=68,limit=width-2*pad
 const canvas=document.createElement('canvas'),ctx=canvas.getContext('2d')
 const font=getComputedStyle(document.body).fontFamily
 const navy='#102f35',pine='#125c5b',muted='#4c666b',ice='#e0efeb',hot='#ba3915'
 const weight=(px,bold=500)=>ctx.font=bold+' '+px+'px '+font
 function lines(text,px,bold=500){
  weight(px,bold)
  const chunks=String(text).match(/[a-zA-Z0-9½×%]+(?:[.']\w+)*%?|./gu)||[]
  const out=[]
  let current=''
  for(const token of chunks){
   const next=current+token
   if(current&&ctx.measureText(next).width>limit-28&&!/^[，。！？,.:;、）]$/u.test(token)){
    out.push(current.trim())
    current=token.trimStart()
   }else current=next
  }
  if(current.trim())out.push(current.trim())
  return out
 }
 const body=lines(action,49),head=lines(title,65,750),check=lines(test,44),setting=lines(meta,36)
 const base=evidence.flatMap(line=>lines(line,38,600))
 const middle=242+head.length*83+28+body.length*73+57
 const bottom=middle+136+check.length*65+55
 const foot=bottom+110+setting.length*50+base.length*56+clips.length*60+74
 canvas.width=width
 canvas.height=foot+120
 function fill(c,x,y,w,h){ctx.fillStyle=c;ctx.fillRect(x,y,w,h)}
 function draw(text,x,y,size,c=navy,bold=500,align='left'){
  weight(size,bold);ctx.textAlign=align;ctx.textBaseline='top';ctx.fillStyle=c
  ctx.fillText(text,x,y)
 }
 function paragraph(rows,y,step,size,c,bold){
  for(const row of rows){draw(row,pad,y,size,c,bold);y+=step}
  return y
 }
 fill('white',0,0,width,canvas.height)
 fill(navy,0,0,width,154)
 ctx.fillStyle='#9fe0d3'
 ctx.beginPath();ctx.moveTo(67,101);ctx.lineTo(112,37);ctx.lineTo(126,58);ctx.lineTo(95,101);ctx.fill()
 ctx.beginPath();ctx.moveTo(107,101);ctx.lineTo(132,66);ctx.lineTo(144,84);ctx.lineTo(132,101);ctx.fill()
 ctx.fillStyle='#ff7349';ctx.beginPath();ctx.moveTo(141,101);ctx.lineTo(149,90);ctx.lineTo(157,101);ctx.fill()
 draw('SkiCoach',184,45,55,'white',800)
 const badge=(d.synthetic?L('示例 · ','Demo · '):'')+(shot?L('拍摄卡','Filming card'):L('雪场练习卡','Practice card'))
 draw(badge,width-pad,57,39,'white',630,'right')
 draw(L('下一趟只做一件事','ONE FOCUS FOR THE NEXT RUN'),pad,187,35,hot,700)
 let y=paragraph(head,242,83,65,navy,750)
 paragraph(body,y+28,73,49,navy)
 fill('#d5e2e1',pad,middle,limit,3)
 draw(L('下次怎么检查','What to check next time'),pad,middle+46,48,pine,750)
 paragraph(check,middle+136,65,44,navy)
 fill(ice,0,bottom,width,foot-bottom)
 draw(d.sourceRange?L('回到原片核对 · 下列为原片时间','Check the original video · Source times'):L('回到录像里核对','Check the recording'),pad,bottom+36,45,pine,750)
 y=paragraph(setting,bottom+110,50,36,muted)
 y=paragraph(base,y+9,56,38,navy,600)
 for(const [index,t] of clips.entries()){
  const lean=t.side===-1?L('左倾','Left'):L('右倾','Right')
  const mark=lean+' · '+id(t)+'   '+(checks?L('定格 ','Still ')+sec(sourceSeconds(t.p)):sec(sourceSeconds(t.a))+' – '+sec(sourceSeconds(t.b)))
  weight(35,600)
  const size=Math.min(35,Math.floor(35*limit*.7/ctx.measureText(mark).width))
  draw(mark,pad,y+12,size,navy,600)
  draw(checks?checks[index]:L('用时 ','Took ')+sec(dur(t)),width-pad,y+12,35,navy,600,'right')
  y+=60
 }
 draw(checks?L('画面空隙受机位影响，无法评定技术水平。','A gap depends on the camera. It cannot rate skill.'):L('左右按画面判断。用时不能代表技术水平。','Screen directions. Timing alone does not rate skill.'),pad,foot+40,34,muted)
 return canvas.toDataURL('image/png')
}
function offerPracticeCard(model,enabled){
 const save=$('saveCard')
 save.hidden=!enabled
 $('planAction').className=enabled||model.checks?'link':'action'
 const shot=model.shot
 txt('saveCard',shot?L('保存拍摄卡','Save filming card'):L('保存练习卡','Save practice card'))
 txt('cardNote',enabled?L('把图片传到手机就能离线看。卡片不含视频和文件名。','Download an image to take to the hill. It contains no footage or filenames.'):'')
 save.onclick=()=>{
  try{
   const link=document.createElement('a')
   link.href=practiceCard(model)
   link.download='SkiCoach-'+(d.synthetic?'demo-':'')+(shot?'filming':'practice')+(model.date?'-'+model.date:'')+'.png'
   document.body.append(link);link.click();link.remove()
   txt('cardNote',L('保存后把图片传到手机，离线也能查看。','After saving, transfer the image to your phone for offline use.'))
  }catch{
   txt('cardNote',L('图片生成失败。请展开练习页面，用系统截图保存。','Could not create the image. Save a screenshot of this page instead.'))
  }
 }
}
