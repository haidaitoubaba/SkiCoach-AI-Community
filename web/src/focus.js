import {study,stableOnly,phaseIndex} from './kinematics.js'
import {median} from './math.js'
import {matchKeys} from './coaching.js'

export const goals=['tempo','balance','width']
export const answers=['later','better','same','hard']
export const emptyFocus=()=>({key:null,skip:[],responses:[null,null,null],partner:false,poleReady:false,balance:false,slide:false,terrain:'regular'})
// Persist only the phase summaries needed to replay the decision after export.
// Missing samples stay missing, independently for each measurement.
export function phaseData(day,r){
  if(!r?.records?.length||day.method!=='auto')return []
  const fs=study(r,day.level).frames
  return day.turns.map(({number})=>{
    const t=r.turns.find(x=>x.number===number)
    if(!t)return [number,null,null]
    function phase(k,start,end){
      const rows=fs.slice(phaseIndex(t,start),phaseIndex(t,end)+1)
      const a=rows.map(x=>x[k]).filter(Number.isFinite)
      return a.length>=Math.max(2,rows.length*.6)?median(a):null
    }
    const gap=phase('break',.4,.6),change=phase('ankleSpan',0,.18),mid=phase('ankleSpan',.4,.6)
    return [number,gap==null?null:Math.round(Math.abs(gap)*10)/10,
      change==null||mid==null?null:Math.round((change-mid)*10)/10]
  })
}
export function validFocus(f,day){
 const has=n=>day.turns.some(t=>t?.number===n)
 return !!f&&Object.keys(f).filter(k=>!['partner','poleReady'].includes(k)).sort().join()==='balance,key,phases,responses,skip,slide,terrain'&&
   ['partner','poleReady'].every(k=>!(k in f)||typeof f[k]==='boolean')&&
   (f.key===null||goals.includes(f.key))&&['regular','transition','bumps','varied'].includes(f.terrain)&&
   typeof f.balance==='boolean'&&typeof f.slide==='boolean'&&Array.isArray(f.responses)&&f.responses.length===3&&
   f.responses.every(v=>v===null||answers.includes(v))&&Array.isArray(f.skip)&&f.skip.length<=120&&
   new Set(f.skip).size===f.skip.length&&f.skip.every(has)&&Array.isArray(f.phases)&&f.phases.length<=day.turns.length&&
   f.phases.every((r,i)=>Array.isArray(r)&&r.length===3&&r[0]===day.turns[i]?.number&&
     r.slice(1).every(v=>v===null||(Number.isFinite(v)&&Math.abs(v)<=360)))
}
const closeTo=(rows,target)=>rows.slice().sort((a,b)=>Math.abs(a.v-target)-Math.abs(b.v-target))[0]
export function assess(day,f=day.focus||emptyFocus()){
 const total=day.turns.length, usable=stableOnly(day).filter(t=>!f.skip.includes(t.number))
 const stats={},findings=[]
 const variable=day.line==='mixed'||['varied','bumps'].includes(f.terrain)
 const angle=day.method==='auto'&&['front','back'].includes(day.view)&&day.camera!=='moving'&&
   !['wedge','general'].includes(day.level)&&f.terrain==='regular'
 for(const [j,key] of goals.entries()){
   const rows=usable.map(t=>({...t,v:j?f.phases?.find(p=>p[0]===t.number)?.[j]:t.end-t.start})).filter(t=>Number.isFinite(t.v))
   const n=rows.length
   const s=stats[key]={key,total,n,allowed:!variable&&(!j||angle),miss:total-n}
   if(!s.allowed)continue
   let flag=false
   if(key==='width'){
     if(n<4)continue
     const wide=rows.filter(t=>t.v>=12)
     s.v=100*wide.length/n
     s.count=wide.length
     s.margin=100/n
     const order=rows.slice().sort((a,b)=>b.v-a.v)
     s.pair=[order[0],order.at(-1)]
     flag=wide.length>=2
   }else{
     const [l,r]=[-1,1].map(side=>rows.filter(t=>t.side===side))
     if(Math.min(l.length,r.length)<3)continue
     const med=arr=>median(arr.map(t=>t.v))
     s.left=med(l);s.right=med(r)
     const a=s.left>s.right?l:r,b=a===l?r:l
     s.v=Math.abs(s.left-s.right)
     const noise=key==='tempo'?Math.max(.15,Math.min(s.left,s.right)*.12,2/(day.fps||10)):8
     const mad=g=>median(g.map(t=>Math.abs(t.v-med(g))))
     s.margin=Math.max(noise,mad(a)+mad(b))
     const high=a.filter(t=>t.v-med(b)>=s.margin)
     s.count=high.length
     s.pair=[closeTo(high.length?high:a,med(a)),closeTo(b,med(b))]
     flag=s.v>=s.margin&&s.count>=2
   }
   if(flag)findings.push(s)
 }
 const rank=s=>s.key===f.key?100:s.key==='tempo'?5:Math.min(4,s.count/s.n*4)
 findings.sort((a,b)=>rank(b)-rank(a))
 return {stats,findings,variable,usable}
}
export function previousGoal(day,days,reference){
 const index=days.findIndex(d=>d.id===day.id)
 const available=days.filter((d,i)=>d.id!==day.id&&d.date<=day.date&&(index<0||d.date<day.date||i>index)&&d.focus)
 const old=available.filter(d=>d.focus.key||d.against&&available.some(x=>x.id===d.against&&x.focus.key))
 return old.find(d=>d.id===(reference||day.against))||old[0]
}
export function compareGoal(day,prior,f,confirmed=false,history=[]){
 if(!prior?.focus)return null
 const baseline=history.find(x=>x.id===prior.against&&x.id!==prior.id)
 const key=prior.focus.key||baseline?.focus?.key
 if(!key)return null
 const a=assess(prior).stats[key],b=assess(day,f).stats[key]
 let state='unmatched'
 const comparable=confirmed&&day.id!==prior.id&&day.model===prior.model&&
   day.view!=='unknown'&&day.line!=='unknown'&&f.terrain===prior.focus.terrain&&
   matchKeys.every(k=>day[k]===prior[k])
 if(comparable){
   if(![a.v,b.v].every(Number.isFinite)||!a.allowed||!b.allowed||b.n<a.n||b.miss>a.miss||
     day.total&&prior.total&&day.readings*prior.total<prior.readings*day.total)state='missing'
   else{
     const delta=b.v-a.v,margin=Math.max(a.margin,b.margin)
     const answer=prior.focus.responses[goals.indexOf(key)]??(!prior.focus.key?baseline?.focus?.responses[goals.indexOf(key)]:null)
     const rush=key==='tempo'&&Math.max(b.left,b.right)<Math.min(a.left,a.right)
     state=Math.abs(delta)<=margin?'steady':delta>0?'worse':rush?'review':'repeat'
     if(answer==='hard')state=state==='repeat'?'review':'easier'
     else if(answer==='better'&&state==='worse'||answer==='same'&&state==='repeat')state='review'
     else if(answer==='better'&&state==='repeat')state='checkAgain'
     if(state==='steady'&&prior.against&&answer==='better'&&delta<=0){
       const base=history.find(x=>x.id===prior.against&&x.focus?.key===key)
       if(base&&compareGoal(prior,base,prior.focus,true)?.state==='checkAgain')state='maintain'
     }
   }
 }
 return {a,b,key,state}
}

export function drillChoice(day,f,key,prior){
 const i=goals.indexOf(key)
 const response=f.responses[i]||(prior?.focus?.key===key&&day.level===prior.level&&day.line===prior.line&&prior.focus.terrain===f.terrain?prior.focus.responses[i]:null)
 const easy=response==='hard'
 const gated=key==='balance'&&(!f.balance||easy)||key==='width'&&(!f.slide||easy)
 const choice=gated?-1:key==='balance'&&f.balance?0:key==='width'&&f.slide&&!easy?3:
   key==='tempo'&&day.level==='wedge'&&f.partner&&!easy&&f.terrain==='regular'?6:
   key==='tempo'&&day.line==='short'&&['advanced','expert'].includes(day.level)&&f.poleReady&&response==='same'?8:7
 return {choice,gated,easy,response}
}

// Titles of the three focuses older records were saved with.
export const focusTitle=(k,T)=>T(['左右弯的节奏','弯中上身与腿的倾斜差','换弯时的两脚间距'],['Turn rhythm','Upper and lower body at mid-turn','Foot spacing at transition'])[goals.indexOf(k)]
