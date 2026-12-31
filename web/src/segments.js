import {preferred} from './international.js'
import {clips} from './catalog.js'
// Reviewed navigation windows [start,end), not independent training examples.
const timings=[
 'F50-55 S55-59 F61-67 M67-73 F74-77 S77-79 M81-82 M84-88 M90-96 F97-102 S102-104 M105-109 F111-115 M115-121 F123-129 S129-132 M134-137 F139-144 M144-151',
 'F39-84 F85-121 F123-155 M155-168 S169-177 M177-195',
 'F39-53 M53-59 F60-78 M78-87 F89-103 S103-108 M108-110 F111-121 M123-131 F132-144 M144-149 F151-160 M160-165 F166-175 M175-181',
 'F39-54 F78-95 F96-106 F107-117 S117-121 F122-140',
 'F39-46 M46-55 F65-74 S74-76 M76-79 F81-90 M90-109 F110-117 M117-126 S126-129 F130-137 M137-143 F144-151 M151-156',
 'F39-49 M49-58 S58-62 B62-65 F66-74 S74-80 M80-86 F87-98 F99-108 S108-113 M113-116 F117-123 M123-131 S131-134 B134-139 F141-156 F157-162 S162-167 M167-170',
 'F39-58 M58-63 F64-78 F79-84 F86-99 M99-103 F104-121 F124-134 M134-137 F138-153',
 'F40-53 S54-58 B58-62 F63-74 F75-82 F83-99 S99-104 M104-108 B108-110 F112-131 M131-136 S136-138 F139-156 M156-163 F164-178 S178-182 F183-196 M197-203',
 'F23-34 M34-37 F38-42 F43-58 M58-63 F65-78 S78-81 F82-97',
 'F22-40 F41-46 F47-52 F53-57 M57-62 F63-67 F68-85 F86-102',
 'F21-36 F37-43 F45-55 F56-61 F63-67 F68-90 F92-106 M107-108'
]
timings.push(timings[1])
export const courses=[...clips,{...clips[1],id:'GipJNrpL2dQ',published:'2024-12-08'}]
// The official on-screen badge can change within one film. Only reviewed
// intervals are eligible. Never infer a stage from a course number alone.
const reviewed={
 Dzjfk1IJmvs:['C','123-155 169-177'],
 GipJNrpL2dQ:['C','123-155 169-177'],
 '5U-XcOnOovU':['C','132-144 151-160 166-175'],
 NWMVF0KQz2k:['C','96-106 107-117'],
 'hDBJ-qF27tE':['R','130-137 144-151 110-117'],
 tBU0VJ0vBrs:['R','141-156 87-98 117-123 131-134 134-139'],
 uGo8r7lirLA:['R','124-134 104-121 138-153'],
 HX4CQc0kWb4:['R','112-131 139-156 164-178 183-196 178-182'],
 '3nZZkuAnrgk':['CR','23-34 43-58'],
 gbWvUannYnU:['CR','22-40 53-57'],
 u6Jzg3HxZeo:['CR','21-36 45-55']
}
export const segments=courses.flatMap((clip,i)=>timings[i].split(' ').map(code=>{
 const [start,end]=code.slice(1).split('-').map(Number)
 const view={F:'front',B:'back',S:'other',M:'mixed'}[code[0]]
 const [badge,ranges]=reviewed[clip.id]??[null,'']
 const rank=ranges.split(' ').indexOf(code.slice(1))
 return {...clip,stage:rank<0?null:badge,key:clip.id+'@'+start,start,end,view,primary:rank>=0&&clip.start===start&&clip.end===end}
}))
export function pickSegment(query,english=false){
 const match=preferred(query)
 if(match)return match
 if(query.association&& !['auto','CSIA'].includes(query.association))return null
 if(query.task==='wedge')return exercises.find(c=>c.note===(english?'blue':'white'))
 if(query.view==='back'&&query.line==='bumps'&&['advanced','expert','unknown'].includes(query.task))
  return exercises.find(c=>c.continuous)
 const line=['bumps','short'].includes(query.line)?query.line:null
 const rank=['intro','basic','intermediate','advanced','expert']
 const score=c=>(query.task==='unknown'?0:c.task===query.task?16:-3*Math.abs(rank.indexOf(query.task)-rank.indexOf(c.task)))+
   (query.line===c.line?6:0)+(c.view===query.view?4:0)+(c.primary?1:0)+(c.view==="back"?(c.end-c.start)*.01:0)+
   (c.id===(english?'GipJNrpL2dQ':'Dzjfk1IJmvs')?.2:0)
 const valid=segments.filter(c=>c.stage&&c.end-c.start>=3&&c.view!=='mixed'&&(c.view==='front'||c.view===query.view)&&
   (line?c.line===line:!['short','bumps'].includes(c.line)))
 // A basic parallel run should not default to wedge-to-parallel.
 const candidates=query.task==='basic'&&!line?valid.filter(c=>c.task==='intermediate'&&c.course===2):valid
 return candidates.sort((a,b)=>score(b)-score(a)||a.course-b.course)[0]
}

// Supplemental exercises from the alliance. No instructor certification is inferred.
const material=[
 ['HmnN7Ee1kIo','2024-12-23',2025,'初学犁式直滑 · 法语','Wedge glide · FR','wedge','unknown','front',[[126,131,'white'],[110,113,'pair']]],
 ['_gO_EQob2mk',null,2025,'初学犁式直滑 · 英语','Wedge glide · EN','wedge','unknown','front',[[72,76,'blue'],[143,144.8,'brief']]],
 ['GTn6ZWi4sOg','2026-09-24',null,'动态犁式专项 · 英语','Power plough · EN','drill','unknown','front',[[69,76,'drill'],[77,84,'drill']]],
 ['o6RSoCDEKFA','2026-09-24',null,'动态犁式专项 · 法语','Power plough · FR','drill','unknown','front',[[119,125,'drill'],[126,132,'drill']]],
 ['6-iMz_IOeBo','2026-11-08',null,'Julie · 背面训练','Julie · Rear view','advanced','bumps','back',[[28,40,'bumps'],[73,80,'powder'],[94,97,'brief']]],
 ['O9JdiK3L7HE','2026-09-20',null,'松雪转向 · 背面','Soft snow · Rear view','advanced','mixed','back',[[4,8,'brief']]]
]
export const training=material.map(([id,published,edition,zh,en,task,line,view,windows])=>({id,published,edition,zh,en,task,line,view,windows,course:null}))
export const exercises=training.flatMap(c=>c.windows.map(([start,end,note])=>({
 ...c,start,end,note,key:c.id+'@'+start,
 line:note==='powder'?'short':note==='brief'?'unknown':c.line,
 continuous:note==='bumps'
})))
