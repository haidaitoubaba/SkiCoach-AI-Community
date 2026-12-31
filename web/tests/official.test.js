import test from 'node:test'
import assert from 'node:assert/strict'
import {pickSegment as recommend,segments} from '../src/segments.js'
import {criteria,clips} from '../src/catalog.js'
test('CSIA courses and skiing tasks are separate',()=>{
 assert.equal(new Set(clips.map(c=>c.id)).size,11)
 for(const c of clips)assert(c.start<c.end)
 for(const [task,line,view,course] of [['intermediate','short','front',2],['advanced','short','other',3],['expert','short','front',4],['advanced','bumps','other',3],['expert','bumps','front',4],['intro','medium','front',2],['basic','medium','other',2]]){
 assert.equal(recommend({task,line,view}).course,course)
 }
 assert.equal(recommend(criteria({level:'parallel',line:'short',view:'back'})).course,2)
 assert.equal(recommend({task:'wedge'}).key,'cXwMK0gr_Xg@11')
 assert.equal(clips.find(c=>c.id==='HX4CQc0kWb4').task,'intermediate')
 assert.equal(criteria({level:'general'}).task,'unknown')
})
test('navigation respects shot boundaries, rear excerpts and course language',()=>{
 assert.equal(segments.length,137)
 assert.equal(new Set(segments.map(s=>s.key)).size,137)
 const ends=new Map()
 for(const c of segments){
  assert(c.start>=(ends.get(c.id)??0)&&c.end>c.start)
  ends.set(c.id,c.end)
 }
 const choose=(task,line,view,en=false)=>recommend({task,line,view},en)
 assert.equal(choose('advanced','open','front').start,130)
 assert.equal(choose('advanced','short','back').start,134)
 assert.equal(choose('intermediate','medium','back').key,'1127675986@39')
 assert.equal(choose('intro','medium','front',true).key,'GipJNrpL2dQ@123')
 assert.equal(choose('intro','medium','front').key,'Dzjfk1IJmvs@123')
})
test('training clips do not imply a certification and rear bumps require bumps',()=>{
 const q={line:'bumps',view:'back',task:'advanced'}
 const c=recommend(q)
 assert.equal(c.course,null)
 assert.equal(c.key,'6-iMz_IOeBo@28')
 assert(c.continuous)
 assert.equal(recommend({...q,task:'wedge'},true).key,'1127677612@51')
 for(const task of ['intro','basic','intermediate','advanced','expert']){
  for(const line of ['medium','short','open'])assert.notEqual(recommend({...q,task,line}).id,c.id)
 }
})
import {foreignShots,sourceLinks} from '../src/international.js'
test('match the movement before course, language or camera',()=>{
 assert.equal(foreignShots.length,12)
 assert.equal(new Set(foreignShots.map(c=>c.key)).size,12)
 for(const [task,view,key] of [['wedge','front','cXwMK0gr_Xg@11'],['wedge','back','1127677612@51'],['wedge','other','g72aUOzbwo8@52'],['basic','back','1127675986@39'],['intermediate','back','1127675986@39'],['advanced','open','hDBJ-qF27tE@130']]){
   const c=recommend({task,line:'medium',view})
   assert.equal(c.key,key)
 }
 for(const c of foreignShots){
  assert(c.end>c.start)
  if(c.platform!=='Vimeo')continue
  for(const href of [sourceLinks(c).original,sourceLinks(c).embed]){
   const u=new URL(href)
   assert.equal(u.origin,'https://player.vimeo.com')
   assert.equal(u.searchParams.get('h'),c.task==='wedge'?'5efe5e7a34':'c8e39f457a')
   assert.equal(u.searchParams.get('keyboard'),'0')
   assert.equal(u.hash,'#t='+c.start+'s')
  }
 }
})
import {describeShot} from '../src/international.js'
test('association filter is strict, and detail views cannot win',()=>{
 const pick=(association,task='wedge',view='back',line='medium')=>recommend({association,task,view,line})
 assert.equal(pick('BASI').view,'front')
 assert.equal(pick('BASI','wedge','other').start,52)
 assert.equal(pick('CSIA').note,'white')
 assert.equal(pick('NZSIA Ski').course,2)
 assert.equal(pick('PSIA-AASI Central','basic').start,39)
 for(const org of ['BASI','PSIA-AASI Central','NZSIA Ski'])assert.equal(pick(org,'advanced','front','short'),null)
 const library=[...segments,...foreignShots].map(describeShot)
 assert.equal(new Set(library.map(c=>c.uid)).size,library.length)
 assert.equal(library.find(x=>x.key==='g72aUOzbwo8@60').framing,'partial')
 assert.equal(library.find(x=>x.key==='cXwMK0gr_Xg@11').audience,'beginner')
})
test('official recommendations and browsing share one verified range per replacement',()=>{
 const all=[...segments,...foreignShots]
 for(const [id,retired,start,end,task,line,view,association] of [
  ['NWMVF0KQz2k',55,96,106,'intermediate','short','front','CSIA'],
  ['hDBJ-qF27tE',56,130,137,'advanced','open','front','CSIA'],
  ['g72aUOzbwo8',79,52,59,'wedge','medium','other','BASI']
 ]){
  assert(!all.some(c=>c.id===id&&c.start===retired))
  assert.equal(all.filter(c=>c.id===id&&c.start===start&&c.end===end).length,1)
  for(const lang of [true,false])for(const org of ['auto',association]){
   const c=recommend({task,line,view,association:org},lang)
   assert.deepEqual([c.id,c.start,c.end,c.view],[id,start,end,'front'])
   const {original,embed}=sourceLinks(c)
   assert.equal(new URL(original).searchParams.get('t'),start+'s')
   const u=new URL(embed)
   assert.equal(+u.searchParams.get('start'),start)
   assert.equal(+u.searchParams.get('end'),end)
  }
 }
})

test('only reviewed higher-stage course windows can be recommended',()=>{
 for(const c of segments.filter(c=>c.primary))assert.equal(c.stage,{2:'C',3:'R',4:'CR'}[c.course])
 for(const task of ['intro','basic','intermediate','advanced','expert','unknown'])
 for(const line of ['medium','open','short','bumps','unknown'])
 for(const view of ['front','back','other','unknown']){
   const c=recommend({association:'CSIA',task,line,view})
   if(c.course)assert.equal(c.stage,{2:'C',3:'R',4:'CR'}[c.course])
 }
 for(const [task,line,key] of [['intermediate','medium','5U-XcOnOovU@132'],['advanced','short','tBU0VJ0vBrs@141'],['advanced','bumps','uGo8r7lirLA@124'],['expert','bumps','u6Jzg3HxZeo@21'],['expert','short','gbWvUannYnU@22'],['expert','open','3nZZkuAnrgk@23']]){
  assert.equal(recommend({task,line,view:'front'}).key,key)
 }
})
