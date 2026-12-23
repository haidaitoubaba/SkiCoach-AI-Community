// Precompute on the recorded 30 fps timeline. Never count browser animation ticks.
const issues=Array(total).fill(null)
for(const joint of [1,2,7,8,11,12]){
 let first=0
 for(let n=0;n<=total;n++){
  const f=frames[n]
  if(f?.state==='review' && !xy(f.t.checked[f.i],joint))continue
  if(n-first>=6){
   const span={first,end:n,joint}
   for(let k=first;k<n;k++)issues[k]??=span
  }
  first=n+1
 }
}
function median(a){
 a.sort((x,y)=>x-y)
 const m=Math.floor(a.length/2)
 return (a[m]+a[a.length-1-m])/2
}
const summaries=new Map()
function evidence(t,j){
 const key=t.number+'-'+j
 if(summaries.has(key))return summaries.get(key)
 const start=t.edges[j]-t.edges[0],end=t.edges[j+1]-t.edges[0]
 const rows=[]
 for(let k=start;k<end;k++){
  const a=t.cMetrics[k],b=t.yMetrics[k]
  if(t.state[k]==='agree' && [0,1,2].every(m=>a[m]!=null&&b[m]!=null&&Math.abs(a[m]-b[m])<=5))rows.push([a,b])
 }
 const supported=rows.length>=Math.max(6,.6*(end-start))
 const wrists=rows.filter(([a,b])=>a[4]!=null&&b[4]!=null&&a[4]>0&&b[4]>0)
 const result={supported,count:rows.length,size:end-start,
  values:supported?[0,1,2].map(m=>median(rows.map(([a])=>a[m])).toFixed(1)):[],
  lower:supported&&wrists.length>=.75*rows.length}
 summaries.set(key,result)
 return result
}
function reviewText(n){
 const {t,i,state}=frames[n],j=stage(t,i),issue=issues[n]
 const partial=!t.notes
 const title=name(t)+' · '+(partial?tr('不完整弯','Partial turn'):stages()[j])
 if(issue){
  const part=(issue.joint%2?tr('画面左','Screen left '):tr('画面右','Screen right '))+labels()[Math.floor((issue.joint-1)/2)]
  const times=(issue.first/30).toFixed(2)+'–'+((issue.end-1)/30).toFixed(2)+' s'
  return {title,issue,observation:tr(part+'位置持续分歧 · '+times,part+' estimates diverge · '+times),
   cue:tr('暂停这一段的姿态判断。先看两套骨架是否落在同一位置，再对照前后清晰画面。','Withhold judgement here. Check both overlays against the skier and compare clear frames before and after.'),meta:''}
 }
 if(partial||state!=='agree')return {title,observation:partial?tr('这里只保留部分弯型，适合观察进出画面的路线。','Only part of this turn is visible. Follow the path into or out of view.'):tr('当前帧不参与姿态判断。','This frame is excluded from posture feedback.'),cue:'',meta:''}
 const e=evidence(t,j)
 if(!e.supported)return {title,observation:tr('这一阶段可比帧较少，暂不评价动作。','Too few comparable frames to assess this phase.'),cue:'',meta:''}
 const [torso,legs,gap]=e.values
 const lower=e.lower&&j===2
 const observation=tr('下肢倾角 '+legs+'°，躯干 '+torso+'°。','Leg lean '+legs+'°, torso '+torso+'°. ')+
  (lower?tr('多数可比帧中，内手低于外手。','The inside hand is lower in most comparable frames.'):
   +gap>5?tr('下肢比躯干更向弯内倾斜。','The legs lean farther into the turn than the torso.'):
   +gap< -5?tr('躯干比下肢更向弯内倾斜。','The torso leans farther into the turn than the legs.'):
   tr('两者在画面中倾角接近。','The two projected angles are similar.'))
 const cue=lower?tr('下一趟保持内手在视野边缘，手腕稍向前送。回放时看内肩有没有跟着手向下沉。','Keep your inside hand in view and bring the wrist slightly forward. Check whether the inside shoulder drops with the hand.'):
  lang(t.fixes?.[j]||run.goals[j][1])
 return {title,observation,cue,meta:tr('阶段中位数 · 二维投影','Phase medians · 2D')+' · '+e.count+'/'+e.size+tr(' 帧',' frames')}
}
root.insertAdjacentHTML('beforeend',`<style>
.coachBox{background:#eef8f6;color:#153746;border:1px solid #c7e7e1;padding:14px 16px;border-radius:15px;font-size:14px;line-height:1.55}
.coachBox strong{color:#006a62}.coachBox p{margin:6px 0 0}.coachBox small{color:#486674;font-size:12px}
.coachBox .coachHead{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:4px}
.coachBox[data-alert="true"]{background:#fff4e3;border-color:#f2c28e}.coachBox[data-alert="true"] strong{color:#944206}
.coachBox button{margin-top:8px}.coachBox button[hidden],#views #toPose,#modelControls,#notes[hidden]{display:none}
#cycleCoach{margin:12px 0}#cycleTools{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:8px 0 12px}
#cycleTools small{margin-right:auto;color:var(--sub)}
#returnReview{margin-left:auto}
@media(max-width:700px){.coachBox{font-size:13px;padding:11px}#routeCoach{margin-top:9px}}
</style>`)
function box(id){
 const el=document.createElement('div')
 el.id=id;el.className='coachBox'
 el.innerHTML='<div class="coachHead"><strong></strong><small></small></div><p></p><p></p><button hidden></button>'
 el.querySelector('button').onclick=()=>inspect(+el.dataset.frame)
 return el
}
const rc=box('routeCoach'),cc=box('cycleCoach')
const compact=matchMedia('(max-width:700px)')
function placeFeedback(){
 if(compact.matches)$('rScene').after(rc)
 else $('routeSide').prepend(rc)
}
compact.addEventListener('change',placeFeedback)
placeFeedback()
$('player').querySelector('.tools').before(cc)
$('modelControls').insertAdjacentHTML('afterend','<div id="cycleTools"><small></small><button id="inspectA"></button><button id="inspectB"></button></div>')
$('views').firstElementChild.insertAdjacentHTML('beforeend','<button hidden id="returnReview"></button>')
let origin=null
function inspect(n){
 origin={trajectory:!root.hidden,y:window.scrollY}
 if(issues[n]){selected=issues[n].joint;flags.checked=false;$('p_checked').checked=false}
 switchRoute(false);jump(n);openPose()
 $('returnReview').hidden=false
 window.scrollTo(0,0)
}
$('returnReview').onclick=()=>{
 if(origin.trajectory)switchRoute(true)
 else view(false)
 $('returnReview').hidden=true
 window.scrollTo(0,origin.y)
}
const nAt=k=>choose(k).edges[0]+frame(choose(k),progress)
$('rToPose').onclick=()=>inspect(cur)
$('inspectA').onclick=()=>inspect(nAt(0))
$('inspectB').onclick=()=>inspect(nAt(1))
function renderAdvice(el,n,prefix=''){
 const d=reviewText(n)
 const key=[en,prefix,d.title,d.observation,d.meta,d.cue].join('|')
 el.dataset.frame=n
 if(el.dataset.key===key)return
 el.dataset.key=key;el.dataset.alert=String(!!d.issue)
 el.querySelector('strong').textContent=prefix+d.title
 el.querySelector('small').textContent=d.meta
 const [a,b]=el.querySelectorAll('p')
 a.textContent=d.observation
 b.textContent=d.cue?(d.issue?'':tr('练习 · ','Drill · '))+d.cue:''
 const btn=el.querySelector('button')
 btn.hidden=!d.issue;btn.textContent=tr('查看分歧画面 ↗','Inspect disagreement ↗')
}
function coachRoute(){
 renderAdvice(rc,cur)
 $('returnReview').hidden=$('pose').hidden
 txt('returnReview',tr('返回复盘','Back to review'))
}
function coachCycles(){
 if(!$('pose').hidden)return
 $('returnReview').hidden=true
 $('cycleTools').firstChild.textContent=tr('双模型交叉验证 · 板轴为人工标注','Cross-checked pose · Manual ski axes')
 for(const k of [0,1]){
  const n=nAt(k),d=reviewText(n),letter='AB'[k]
  txt('inspect'+letter,(d.issue?tr('查看分歧 ','Review difference '):tr('查看模型对照 ','Inspect '))+letter)
  txt('note'+k,d.issue||!d.meta?d.observation:tr('画面观察 · ','Video note · ')+lang(choose(k).notes[stage(choose(k),frame(choose(k),progress))]))
  if(!k){
   renderAdvice(cc,n,'A · ')
   $('guide').hidden=!d.meta
   if(d.meta)txt('cue',d.cue)
  }
 }
}
$('cycles').addEventListener('cycleframe',coachCycles)
// A disclosure keeps brief incidents reachable after playback has passed them.
const incidents=issues.filter((d,i)=>d&&(!i||!issues[i-1]))
const ledger=document.createElement('details')
ledger.className='card wide'
ledger.hidden=!incidents.length
ledger.innerHTML='<summary id="reviewList"></summary><div id="reviewTimes" style="display:flex;flex-wrap:wrap;gap:8px;margin-top:12px"></div>'
$('rMethod').parentNode.before(ledger)
function listIssues(){
 txt('reviewList',tr('回看持续分歧','Review sustained differences')+' · '+incidents.length)
 $('reviewTimes').replaceChildren(...incidents.map(d=>{
  const b=document.createElement('button')
  b.textContent=name(frames[d.first].t)+' · '+(d.first/30).toFixed(2)+' s'
  b.onclick=()=>{seekRoute(d.first);$('rMain').scrollIntoView({block:'start'})}
  return b
 }))
}
const method=$('rMethod').parentNode
method.insertAdjacentHTML('beforeend','<p id="coachMethod"></p>')
function explain(){
 listIssues()
 txt('coachMethod',tr('肩、髋、踝两侧落点差均在画面身高 6% 以内，且两模型的躯干、下肢及倾角差各相差不超过 5°，才计入阶段中位数。保留原版二维角度，至少 6 帧且覆盖该阶段 60% 才给建议。内手提示要求至少 75% 的可比帧双模型均显示内手较低。同一核心点连续偏离至少 6 帧才提醒。阈值用于筛选，不能测出脚底压力或判断真实立刃角。','Phase medians retain original 2D estimates when both shoulders, hips and ankles match within 6% of image height of the skier and torso, leg and differential angles each agree within 5°. Require 6 frames and 60% coverage. A low inside hand requires both estimates in at least 75% of accepted frames. Flag the same core joint after 6 consecutive divergent frames. These filters do not measure pressure or true edge angle.'))
}
const previousLanguage=$('language').onclick
$('language').onclick=()=>{previousLanguage();explain();if(!$('cycles').hidden)coachCycles()}
explain()
