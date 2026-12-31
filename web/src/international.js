// One entry per original. Replays of the same run are not separate demonstrations.
const psia='PSIA-AASI Central'
export const international=[
 {org:'NZSIA Ski',platform:'YouTube',id:'cXwMK0gr_Xg',course:2,task:'wedge',zh:'连续犁式转弯',en:'Linked wedge turns',
  shots:[[11,44,'front','黑衣红裤学员。二级考试中的初级动作。','Black jacket, red pants. Beginner task in a Level 2 exam.']]},
 {org:psia,platform:'Vimeo',id:'1127677612',hash:'5efe5e7a34',page:'wedge-turn',task:'wedge',zh:'犁式转弯',en:'Wedge turns',
  shots:[[51,60,'back','绿衣，后方广角跟拍，含斜后和侧面。','Green jacket. Wide following shot with rear and side views.'],
  [12,32,'front','深衣，正面和斜前。','Dark jacket, front and oblique.'],[34,49,'front','绿衣，背景有其他人。','Green jacket, others in the background.'],[72,92,'front','紫衣，正面。','Purple jacket, front view.']]},
 {org:psia,platform:'Vimeo',id:'1127675986',hash:'c8e39f457a',page:'basic-parallel',task:'basic',zh:'基础平行弯',en:'Basic parallel',
  shots:[[39,52,'back','紫衣，从后上方跟拍，含斜后。','Purple jacket, filmed from above and behind.'],
  [74,82,'back','深蓝衣，后方跟拍。','Dark blue jacket, following shot.'],[98,110,'back','绿衣，后方跟拍。','Green jacket, following shot.'],[53,65,'front','紫衣，可与 39 秒的背面片段比较。','Purple jacket. Compare with the rear view at 39 s.']]},
 {org:'BASI',platform:'YouTube',id:'g72aUOzbwo8',task:'wedge',zh:'犁式教学进程',en:'Wedge progression',
  shots:[[52,59,'front','正面犁式练习。','Front view of the wedge.'],[60,78,'mixed','雪板特写，约 70 秒出画。','Ski close-up, moves out of frame near 70 s.'],[112,120,'mixed','斜后下半身细节，仅供观察。','Rear-oblique lower body detail only.']]}
]
export const foreignShots=international.flatMap(c=>c.shots.map(([start,end,view,zhHint,enHint])=>({
 ...c,key:c.id+'@'+start,start,end,view,zhHint,enHint,line:'unknown',continuous:view==='back'
})))
export function preferred({task,line,view,association='auto'}){
 if(association!=='auto'){
  if(association==='CSIA')return null
  if(task!=='wedge'&&(!['basic','intermediate'].includes(task)||['short','bumps'].includes(line)))return null
  const same=foreignShots.filter(c=>c.org===association&&c.task===(task==='wedge'?'wedge':'basic')&&c.view!=='mixed')
  return same.find(c=>c.view===view)??same.find(c=>c.view==='front')??same[0]??null
 }
 let key
 if(task==='wedge')key=view==='back'?'1127677612@51':view==='other'?'g72aUOzbwo8@52':'cXwMK0gr_Xg@11'
 else if(['basic','intermediate'].includes(task)&&!['bumps','short'].includes(line)&&view==='back')key='1127675986@39'
 return foreignShots.find(c=>c.key===key)
}
export function sourceLinks(c){
 const start=Math.ceil(c.start),end=Math.floor(c.end)
 if(c.platform==='Vimeo'){
  const base='https://player.vimeo.com/video/'+c.id+'?h='+c.hash+'&keyboard=0'
  return {original:base+'#t='+start+'s',embed:base+'&dnt=1&autoplay=1&muted=1&playsinline=1#t='+start+'s',
   full:'https://psia-c.org/education/alpine/alpine-resources/'+c.page+'/'}
 }
 const full='https://www.youtube.com/watch?v='+c.id
 return {full,original:full+'&t='+start+'s',embed:'https://www.youtube-nocookie.com/embed/'+c.id+'?start='+start+'&end='+end+'&enablejsapi=1&autoplay=1&mute=1&playsinline=1&rel=0'}
}


// Keep the original language variants addressable, grouped by footage in the UI.
export const translations={Dzjfk1IJmvs:'GipJNrpL2dQ',o6RSoCDEKFA:'GTn6ZWi4sOg'}
export function describeShot(c){
 const platform=c.platform||'YouTube',association=c.org||'CSIA'
 const detail=c.org==='BASI'&&c.view==='mixed'
 const crowded=['pair','blue','white'].includes(c.note)||['5U-XcOnOovU@111','NWMVF0KQz2k@122','1127677612@34','hDBJ-qF27tE@90','hDBJ-qF27tE@126'].includes(c.key)
 const quality=detail?'detail':crowded?'group':c.note==='powder'?'cropped':c.end-c.start<3||c.view==='back'&&!c.continuous?'brief':c.view==='mixed'?'mixed':'standard'
 return {...c,association,platform,uid:[platform,c.id,c.start,c.end].join(':'),
  audience:({wedge:'beginner',intro:'beginner',drill:'basic'})[c.task]||c.task||'unknown',
  line:c.line||'unknown',task:c.task||'unknown',quality,
  framing:detail||quality==='cropped'?'partial':c.org?'full':'unconfirmed'}
}
