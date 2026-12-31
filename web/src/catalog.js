// The year in the video title is distinct from the publication date.
const sourceDates={
  "DqclsetHFd8": ["2025-11-25", 2026],
  "Dzjfk1IJmvs": ["2024-12-08", null],
  "5U-XcOnOovU": ["2024-11-15", 2025],
  "NWMVF0KQz2k": ["2024-12-08", null],
  "hDBJ-qF27tE": ["2024-12-23", 2025],
  "tBU0VJ0vBrs": ["2024-12-23", null],
  "uGo8r7lirLA": ["2024-12-23", 2025],
  "HX4CQc0kWb4": ["2024-12-23", 2025],
  "3nZZkuAnrgk": ["2025-11-18", 2026],
  "gbWvUannYnU": ["2025-11-18", 2026],
  "u6Jzg3HxZeo": ["2025-11-18", 2026]
}
// Source course, demonstrated task, audience, turn shape and camera are independent.
export const clips = [
 ['DqclsetHFd8',1,'基础滑行','Skiing standard','basic','medium','other',49.833333,59.8],
 ['Dzjfk1IJmvs',2,'犁式过渡到平行弯','Intro to parallel','intro','medium','front',123,155],
 ['5U-XcOnOovU',2,'平行弯示范','Demo parallel','intermediate','medium','front',132,144],
 ['NWMVF0KQz2k',2,'基础短弯','Basic short turns','intermediate','short','front',96,106],
 ['hDBJ-qF27tE',3,'高级平行弯','Advanced parallel','advanced','open','front',130,137],
 ['tBU0VJ0vBrs',3,'高级短弯','Advanced short turns','advanced','short','front',141,156],
 ['uGo8r7lirLA',3,'雪包滑行','Bump skiing','advanced','bumps','front',124,134],
 ['HX4CQc0kWb4',3,'中级平行弯','Intermediate parallel','intermediate','medium','front',112,131],
 ['3nZZkuAnrgk',4,'专家平行弯','Expert parallel','expert','open','front',23,34],
 ['gbWvUannYnU',4,'专家短弯','Expert short turns','expert','short','front',22,40],
 ['u6Jzg3HxZeo',4,'专家雪包滑行','Expert bumps','expert','bumps','front',21,36]
].map(([id,course,zh,en,task,line,view,start,end])=>({id,course,zh,en,task,line,view,start,end,published:sourceDates[id][0],edition:sourceDates[id][1]}))

export function criteria({level,line,view}){
  const task=level==='parallel'?(line==='short'?'intermediate':'basic'):level==='general'?'unknown':level||'unknown'
  return {task,line:line||'unknown',view:view||'unknown'}
}
// Current teaching and team footage is browsable without assigning a certification level.
export const additionalDemos=[
 {id:'9RS_Q1q3ZMM',published:'2026-11-16',edition:null,course:null,zh:'蒙特朗布朗 · 教练滑行',en:'Mont-Tremblant · Instructor run',start:4.166666,end:12.791666,view:'front'}
]
