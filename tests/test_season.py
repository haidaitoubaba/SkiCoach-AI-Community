"""Execute the same offline decision code shipped inside each single report."""
from pathlib import Path
import shutil
import subprocess
import unittest

ENGINE = Path(__file__).resolve().parents[1]/'06_Analysis_Engine'
PRELUDE = """
const assert=require('node:assert/strict')
const {check,assess,measure,append,similar}=Season
const today='2026-12-31'
let serial=0
function day(date,L=150,R=150,extra={}){
 const clip=String(++serial).padStart(32,'0')
 let at=40
 const turns=[L,R,L,R,L,R].map((n,i)=>{
  const a=at
  at+=n
  return {num:i+2,a,b:at,p:a+Math.floor(n/2),side:i%2?1:-1,
          gap:0,coverage:100,reviewed:false,span:[n-9,n+9]}
 })
 return {clip,date,frames:at+40,turns,practice:'new',task:'medium',pitch:'gentle',
         snow:'groomed',view:'toward',method:'auto',signature:[],...extra}
}
function book(...days){return {schema:'ski-season-1',days}}
const base=day('2026-12-01',130,225)
const next=day('2026-12-02',160,160,{practice:'tried'})
"""


@unittest.skipUnless(shutil.which('node'),'Node runs offline season decisions')
class SeasonChecks(unittest.TestCase):
    def js(self,code):
        engine=(ENGINE/'season_rules.tpl').read_text()
        subprocess.run(['node'],input=engine+PRELUDE+code,text=True,check=True)

    def test_review_targets_missing_evidence_without_favouring_an_outcome(self):
        self.js("""
{
const gap=(side,a,span=[90,130],n=1)=>({
 state:'candidate',side,a,b:a+100,coverage:92,span,gaps:Array(n).fill([a+17,a+24])
})
const shaky=gap(1,14,null,5),left=gap(-1,135),right=gap(1,240)
const split=gap(1,360,[93,130],3)
const turns=[shaky,left,split,right]
const before=JSON.stringify(turns)
const pick=(x,y)=>Season.reviewGap(turns,{left:{n:x},right:{n:y}})
assert.equal(pick(2,2),undefined)
assert.equal(pick(3,1),right)
assert.equal(pick(1,3),left)
assert.equal(pick(0,1),right)
assert.equal(pick(1,1),left)
assert.equal(Season.reviewGap([shaky],{left:{n:2},right:{n:1}}),undefined)
assert.equal(JSON.stringify(turns),before)
}
""")

    def test_feedback_diary_uses_the_named_exercise_across_filters_and_edits(self):
        self.js("""
{
const a={...base,drill:'balance'}
const b={...next,drill:'change',feedbackFor:[a.clip,'balance']}
const c=day(b.date,160,160,{practice:'hard',drill:'natural',
   feedbackFor:[b.clip,'change'],retestOf:b.clip})
const other=day(a.date,130,200,{drill:'balance'})
const d=day('2026-12-03',150,180,{drill:'handCheck',hands:[],practice:'skipped',
   feedbackFor:[c.clip,'natural']})
const legacy=day('2026-12-04',150,180,{drill:'balance',practice:'tried'})
const all=[other,d,c,legacy,b,a]
const log=rows=>Season.feedbackLog(all,rows)
assert.deepEqual(log([b,c,d]).map(x=>x.prior.clip),[c.clip,b.clip,a.clip])
assert.deepEqual(log([b,c,d]),Season.feedbackLog([...all].reverse()))
assert.deepEqual(log([other,a,legacy]),[])
assert.equal(log([c])[0].prior,b)
assert.equal(log([d])[0].different,true)
assert.equal(log([d])[0].day.practice,'skipped')
for(const change of [{task:'short'},{snow:'soft'},{date:b.date},{replayOnly:true},
      {drill:'simplify'},{clip:other.clip}]){
 const [item]=Season.feedbackLog([{...a,...change},b])
 assert.equal(item.prior,null)
 assert.equal(item.exercise,'balance')
 assert.equal(item.day.practice,'tried')
}
const bad=(modified)=>Season.feedbackLog([a,b,modified],[modified])[0]
assert.equal(bad({...c,retestOf:undefined}).prior,null)
assert.equal(bad({...c,retestOf:other.clip}).prior,null)
assert.equal(bad({...c,date:a.date}).prior,null)
assert.equal(bad({...c,practice:'new'}),undefined)
assert.equal(bad({...c,replayOnly:true}),undefined)
const one={...b,drill:'handShort',hands:[]}
const two={...c,feedbackFor:[one.clip,'handShort'],drill:'handInspect',hands:[]}
const [first,second]=Season.feedbackLog([a,two,one])
assert.equal(first.different,false)
assert.equal(second.different,true)
assert.equal(first.prior,one)
assert.equal(Season.feedbackLog([{...one,retestOf:two.clip},two])[0].prior,null)
}
""")

    def test_cluster_of_excluded_long_turns_cannot_look_like_improvement(self):
        self.js("""
const prior=day('2026-10-11')
let at=12
prior.turns=[90,90,135,90,135,90,135,90,90,90].map((length,i)=>{
  const a=at
  at+=length
  return {num:i+1,a,b:at,p:a+45,side:i%2?1:-1,coverage:100,gap:0,
          reviewed:false,span:[length,length]}
})
prior.frames=at+5
const trimmed={...prior,clip:'e'.repeat(32),date:'2026-10-12',
   turns:prior.turns.filter(t=>t.b-t.a===90)}
const result=assess([prior],trimmed,true)
assert.equal(result.before.gap,30)
assert.equal(result.now.gap,0)
assert.equal(result.state,'unclear')
assert.equal(result.before.longer,null)
assert.equal(result.before.low,0)
assert.equal(result.before.left.mean,117)
const steady=day('2026-10-11',120,90)
assert.equal(assess([steady],trimmed,true).state,'smaller')
""")

    def test_summary_counts_missing_sides_and_distinguishes_unstable_directions(self):
        self.js((ENGINE/'practice_copy.tpl').read_text()+"""
const english=(_,en)=>en, chinese=zh=>zh
const summary=(turns,lang=english)=>timingSummary(measure({...base,turns}),lang)
const oneLeft=base.turns.filter((t,i)=>!i||t.side===1)
assert.equal(summary(oneLeft)[1],'Need 1 more left lean')
assert.equal(summary(oneLeft,chinese)[1],'左倾还差 1 弯')
assert.doesNotMatch(summary(oneLeft)[0],/—|avg/)
assert.match(summary(base.turns)[1],/Right leans take 3.17 s longer on average/)
assert.match(summary(base.turns,chinese)[1],/73.1%/)
const unstable=base.turns.map(t=>({...t,span:null}))
assert.match(summary(unstable)[1],/Average gap 3.17 s/)
assert.doesNotMatch(summary(unstable)[1],/longer|Right/)
assert.equal(summary(day('2026-12-21').turns)[1],'Average gap 0.00 s (0.0%)')
""")

    def test_archive_with_no_timing_or_known_conditions_is_never_progress(self):
        self.js("""
const replay={...base,task:'unknown',view:'unknown',snow:'unknown',pitch:'unknown',turns:[],replayOnly:true}
assert(check(book(replay),today))
assert(!check(book({...replay,task:'unsure'}),today))
assert(!check(book({...replay,practice:'unknown'}),today))
assert(!check(book({...replay,method:'unknown'}),today))
const normal=structuredClone(replay)
delete normal.replayOnly
assert(!check(book({...normal,turns:base.turns}),today))
assert.equal(assess([],replay,true).state,'archive')
assert.equal(assess([replay],next,true).state,'baseline')
assert.equal(Season.previousSetup([replay],next,today),null)
""")

    def test_one_run_per_day_priority_and_no_picking_a_favorable_day(self):
        self.js("""
const day3=day('2026-12-03',160,160,{practice:'tried'})
const short={...day('2026-12-02',150,150),turns:next.turns.slice(0,4)}
const future=day('2026-12-09')
const same=day('2026-12-03',100,130)
const archive={...day('2026-12-03'),replayOnly:true}
const other=day('2026-12-01',190,125,{snow:'soft'})
const records=[base,short,future,same,other,next,archive]
const choice=Season.comparisons(records,day3)
assert.deepEqual(choice.prior.map(d=>d.clip),[next.clip,base.clip])
assert.deepEqual(choice.excluded,{future:1,today:1,archive:1,extra:1,snow:1})
assert.equal(Season.previousSetup(records,day3,today),same)
assert.equal(Season.previousSetup(records,{...day3,date:''},today),null)
const needs=assess(records,day3,false)
assert.equal(needs.toCheck,next);assert(!needs.series)
assert.deepEqual(assess(records,day3,true).series.map(d=>d.clip),[day3.clip,next.clip,base.clip])
const faster={...day('2026-12-02',65,80)}
assert.equal(assess([base,faster],day3,true).state,'pace')
const day4=day('2026-12-04',160,160)
const result=assess([base,faster,day3],day4,true)
assert.deepEqual(result.series,[day4,day3])
assert.equal(result.excluded.pace,2)
""")

    def test_season_view_stops_at_incompatible_pace_and_accounts_for_earlier_runs(self):
        self.js("""
const anchor=day('2026-12-07',155,155)
const other=day('2026-12-07')
const later=day('2026-12-12')
const middle=day('2026-12-05',108,208)
const end=day(middle.date,165,155,{retestOf:middle.clip})
const early=day('2026-12-03')
const slow=day('2026-12-04',240,245)
const change=day('2026-12-06',160,160,{view:'away'})
const short=day('2026-12-05',160,160,{turns:next.turns.slice(0,3)})
const archive=day('2026-12-01',160,160,{replayOnly:true})
const records=[middle,later,early,anchor,other,slow,end,base,change,short,archive]
const x=Season.history(records,anchor)
assert.deepEqual(x.series,[anchor,end])
assert.deepEqual(x.series,assess(records.filter(t=>t!==anchor),anchor,true).series)
assert.deepEqual(Season.history([...records].reverse(),anchor),x)
assert.deepEqual(x.skipped.map(([r,why])=>why).sort(),['archive','count','extra','pace','prior','prior','view'])
assert.equal(new Set([...x.series,...x.skipped.map(([r])=>r)]).size,9)
assert.equal(Season.history(records,short).reason,'count')
assert.equal(Season.history(records,archive).reason,'archive')
const fragile={...anchor,turns:anchor.turns.map(t=>({...t,span:null}))}
assert.equal(Season.history(records,fragile).reason,'angle')
""")

    def test_full_season_and_same_day_check_have_different_endpoints(self):
        self.js("""
const prior=Array.from({length:24},(_,i)=>day('2026-11-'+String(i+1).padStart(2,'0'),155,160))
const earlier=day('2026-12-03',189,129)
const retest=day(earlier.date,160,160,{retestOf:earlier.clip})
const records=[...prior,earlier]
const {series,skipped}=Season.history([...records,retest],retest)
assert.equal(series.length,25)
assert.equal(series.at(-1),prior[0])
assert.deepEqual(skipped,[])
assert.deepEqual(assess(records,retest,true).series,[retest,earlier])
assert.equal(Season.timingChange(measure(retest),measure(earlier)),'smaller')
assert.equal(Season.timingChange(measure(retest),measure(retest)),'unclear')
assert.equal(Season.timingChange(measure(earlier),measure(retest)),'larger')
""")

    def test_saved_snapshot_export_replaces_only_the_reopened_day(self):
        self.js("""
;(async()=>{
 const archive=book(base,next)
 assert(await Season.validate(archive,today))
 assert(Object.isFrozen(archive.days[0].turns[0].span))
 assert.throws(()=>append(archive,next,today))
 const changed={...next,practice:'hard'}
 const copy=append(archive,changed,today,next)
 assert.equal(copy.days.length,2)
 assert.equal(copy.days[1].practice,'hard')
 assert.equal(archive.days[1].practice,'tried')
 assert.throws(()=>append(archive,changed,today,base))
 const long=book(...Array.from({length:40},()=>day('2026-09-12')))
 assert(await Season.validate(long,today))
 const damaged=structuredClone(long)
 damaged.days[39].clip=damaged.days[12].clip
 assert(!await Season.validate(damaged,today))
})().catch(err=>{console.error(err);process.exitCode=1})
""")

    def test_resume_uses_only_the_saved_run_or_an_unambiguous_link(self):
        self.js("""
const a={...base,drill:'balance'}
const b=day(a.date,150,160,{drill:'repeat',retestOf:a.clip})
const c=day(a.date,155,155,{drill:'change',retestOf:b.clip})
const older=day('2026-11-25',130,210,{drill:'balance'})
const loose=day(a.date,155,230,{drill:'repeat'})
const film=day(next.date,150,150,{replayOnly:true,turns:[]})
const pick=Season.savedPractice
assert.equal(pick([film,next]),null)
for(const rows of [[a,b,c,next,film,older],[next,c,older,a,film,b]]){
 assert.equal(pick(rows).active,c)
 assert.equal(pick(rows,loose.clip).active,c)
 assert.equal(pick(rows,older.clip).active,older)
 assert.equal(pick(rows,a.clip).active,a)
 assert.equal(pick(rows.concat(loose)).active,null)
 assert.equal(pick(rows.concat({...loose,retestOf:a.clip})).active,null)
 assert.equal(pick(rows.concat(loose),b.clip).active,b)
}
""")

    def test_clips_come_from_each_side_near_its_own_mean(self):
        self.js((ENGINE/'practice.tpl').read_text()+"""
const dur=t=>(t.b-t.a)/30
const sample=(side,a,n)=>({side,a,b:a+n})
const turns=[sample(-1,10,30),sample(1,50,45),sample(-1,110,90),sample(1,210,60),
             sample(-1,290,190),sample(1,490,90)]
assert.deepEqual(practiceClips(new Set(turns)).map(t=>t.a),[110,210])
assert.deepEqual(practiceClips(new Set(turns.filter(t=>t.side===1))),[turns[3]])
assert.deepEqual(practiceClips(new Set()),[])
// Two observations are exactly equidistant. Prefer the clearer example
// before using the earlier timestamp, regardless of insertion order.
const first={...sample(-1,391,159),gap:0,coverage:100}
const second={...sample(-1,728,151),gap:9,coverage:94}
assert.equal(practiceClips([second,first])[0],first)
assert.equal(practiceClips([{...first,gap:10,coverage:92},second])[0],second)
assert.equal(practiceClips([second,{...first,gap:9,coverage:94}])[0].a,391)
""")

    def test_hand_observations_are_human_marks_on_specific_selected_turns(self):
        self.js("""
const marks=(d,n=4)=>d.turns.map((t,i)=>[t.num,i<n?'apart':'near'])
const a={...base,drill:'handReach',hands:marks(base,1)}
const b={...next,practice:'tried',hands:marks(next,4)}
assert(check(book(a,b),today))
assert(!check(book({...a,hands:undefined}),today))
for(const hands of [[],[[1,'near']],[[2,'guess']],[[2,'near'],[2,'near']],[[2,'near',4]],[[4,'apart'],[3,'apart']]])
 assert(!check(book({...base,hands}),today))
assert(!check(book({...a,replayOnly:true}),today))
const assessHands=(prev,now,verified=true)=>Season.handReview(now,assess([prev],now,verified))
assert.equal(assessHands(a,b).difference,3)
assert.equal(assessHands(a,b).cue,'handRepeat')
assert.equal(assessHands(a,{...b,practice:'hard'}).cue,'handShort')
assert.equal(assessHands(a,{...b,hands:marks(next,3)}).cue,'handChange')
assert.equal(assessHands(a,{...b,hands:marks(next,3),practice:'skipped'}).cue,'handReach')
const poor={...b,hands:[[2,'unclear'],...b.hands.slice(1)]}
assert.equal(assessHands(a,poor).now.unclear,1)
assert.equal(assessHands(a,poor).cue,'handFilm')
assert.equal(assessHands(a,{...b,view:'tracking'}).cue,'handFilm')
assert.equal(assessHands(a,{...b,hands:b.hands.slice(1)}).now.pending,1)
assert.equal(assessHands(a,{...b,hands:b.hands.slice(1)}).cue,'handCheck')
assert.equal(assessHands(a,{...b,clip:a.clip}),null)
for(const test of [poor,{...b,view:'side'},{...b,pitch:'steep'},
  {...b,turns:b.turns.slice(0,5),hands:b.hands.slice(0,5)}]){
 assert.equal(assessHands(a,test).prior,null)
 assert.equal(assessHands(test,a).prior,null)
}
assert.equal(assessHands(a,b,false).prior,null)
assert.equal(assessHands(base,b).prior,null)
assert.equal(assessHands({...a,hands:a.hands.slice(1)},b).prior,null)
assert.equal(assessHands(a,{...b,date:a.date}).prior,null)
assert.equal(assessHands(a,{...b,date:a.date,retestOf:a.clip}).prior.clip,a.clip)
""")

    def test_minimum_sample_and_direction(self):
        self.js("""
const m=measure(base)
assert.equal(m.left.n,3)
assert.equal(m.right.mean,225)
assert.equal(m.longer,1)
assert(Math.abs(m.gap-100*95/130)<1e-8)
assert.equal(measure({...base,turns:base.turns.slice(0,3)}).gap,null)
assert.equal(measure({...base,turns:[]}).gap,null)
assert.equal(measure(next).gap,0)
assert.equal(measure(next).longer,null)
assert.equal(assess([],{...base,turns:[]},true).state,'reshoot')
""")

    def test_same_day_retest_requires_a_selected_prior_run_and_stays_out_of_the_trend(self):
        self.js("""
const before=day('2026-12-02',132,223,{drill:'balance'})
const current={...next,retestOf:before.clip}
assert.equal(assess([before],next,true).state,'different')
assert.equal(assess([base,before],current,false).state,'verify')
const result=assess([base,before],current,true)
assert(result.retest)
assert.equal(result.previous.clip,before.clip)
assert.equal(result.state,'smaller')
assert.equal(result.series.length,2)
assert.equal(assess([before],{...current,practice:'hard'},true).cue,'simplify')
assert.equal(assess([base,before],{...current,pitch:'moderate'},true).state,'different')
assert.equal(assess([before],{...current,clip:before.clip},true).state,'duplicate')
const fast=day('2026-12-02',70,70,{retestOf:before.clip})
assert.equal(assess([before],fast,true).state,'pace')
assert.equal(Season.comparisons([before,current],day('2026-12-04')).prior.length,1)
""")

    def test_retest_links_reject_loops_missing_references_and_stale_conditions(self):
        self.js("""
const a=day('2026-12-03',121,213,{drill:'repeat'})
const b=day(a.date,150,150,{retestOf:a.clip,drill:'retain'})
const c=day(a.date,140,140,{retestOf:b.clip})
assert(check(book(b,a,c),today))
assert(check(append(book(a,b),c,today),today))
assert.deepEqual(Season.sameDate([b,c],a),[])
assert(!check(book(b,c),today))
assert(!check(book({...a,retestOf:c.clip},b,c),today))
assert(!check(book(a,{...b,snow:'soft'}),today))
assert(!check(book(a,{...b,drill:'<b>result</b>'}),today))
assert(!check(book(a,{...b,replayOnly:true}),today))
assert(!check(book({...a,turns:a.turns.slice(0,3)},b),today))
assert(!check(book({...a,drill:'verify'}),today))
assert.throws(()=>append(book(a,b),{...a,date:'2026-12-01'},today,a))
""")

    def test_shared_mark_error_cannot_manufacture_a_change(self):
        self.js("""
function marked(date,l,r,method='manual'){
 const d=day(date,l,r,{method})
 for(const t of d.turns)t.span=[t.b-t.a,t.b-t.a]
 return d
}
// With the same actual rhythm, opposing errors at shared boundaries
// can stretch one side by 12 frames and shrink the other by 12.
const a=marked('2026-12-01',138,162)
const b=marked('2026-12-02',150,150)
const c=marked('2026-12-03',95,205)
assert.equal(measure(a).left.mean,138)
assert.equal(measure(a).longer,null)
assert.equal(assess([a],b,true).state,'unclear')
assert.equal(assess([b],c,true).state,'larger')
const automatic=marked('2026-12-01',149,151,'auto')
assert.equal(measure(automatic).longer,null)
assert.equal(measure(automatic).gap,100*2/149)
""")

    def test_evidence_before_coaching_and_adaptation(self):
        self.js("""
const instructed={...base,drill:'balance'}
const fragile=structuredClone(next)
fragile.turns[0].span=null
assert.equal(assess([base],fragile,true).state,'angle')
assert.equal(assess([fragile],{...next,date:'2026-12-03',clip:'b'.repeat(32)},true).state,'different')
assert.equal(assess([],base,false).state,'baseline')
assert.equal(assess([base],next,false).state,'verify')
assert.equal(assess([base],next,true).state,'smaller')
assert.equal(assess([instructed],{...next,practice:'hard'},true).cue,'simplify')
const similarDay=day('2026-12-03',130,221,{practice:'tried'})
assert.equal(assess([base],similarDay,true).state,'unclear')
assert.equal(assess([instructed],similarDay,true).cue,'change')
assert.equal(assess([next],similarDay,true).state,'larger')
assert.equal(assess([base],day('2026-12-03',70,70),true).state,'pace')
assert.equal(assess([instructed],{...next,practice:'skipped'},true).cue,'repeat')
const later=day('2026-12-05',169,169,{practice:'tried'})
assert.equal(assess([base,next],later,true).state,'unclear')
assert.equal(assess([base,next],later,true,base.clip).state,'repeated')
assert.equal(assess([base,next],later,true).previous.date,next.date)
""")

    def test_a_linked_before_run_cannot_replace_todays_last_completed_drill(self):
        self.js("""
const first={...base,drill:'balance'}
const middle=day(base.date,142,196,{drill:'change',retestOf:first.clip})
const last=day(base.date,131,219,{drill:'simplify',retestOf:middle.clip})
last.turns=last.turns.slice(0,4)
assert(check(book(first,middle,last),today))
const now={...next,practice:'hard',feedbackFor:[last.clip,last.drill]}
for(const days of [[first,middle,last],[last,middle,first],[middle,first,last]]){
 const r=assess(days,now,true)
 assert.equal(r.previous.clip,last.clip)
 assert.equal(r.cue,'natural')
 assert.deepEqual(r.excluded,{extra:2})
 assert.equal(Season.savedPractice(days).active.clip,last.clip)
}
assert.equal(assess([first,middle],last,true).previous.clip,middle.clip)
const slow=day(base.date,274,360,{drill:'simplify',retestOf:first.clip})
assert.equal(assess([first,slow],next,true).state,'pace')
""")

    def test_feedback_belongs_to_the_selected_exercise_not_other_goals(self):
        self.js("""
const marks=base.turns.map(t=>[t.num,'near'])
const hands={...base,hands:marks,drill:'handReach'}
const same=day('2026-12-03',130,221,{hands:marks,practice:'tried'})
const measured=assess([hands],same,true)
for(const practice of ['new','tried','hard','skipped']){
 const trial={...same,practice}
 const actual=assess([hands],trial,true)
 assert.equal(actual.cue,'balance')
 assert.deepEqual(actual.now,measured.now)
 assert.equal(actual.state,measured.state)
}
const timing={...hands,drill:'balance'}
assert.equal(assess([timing],same,true).cue,'change')
assert.equal(Season.handReview(same,assess([timing],same,true)).cue,'handReach')
const bound={...same,feedbackFor:[hands.clip,hands.drill]}
assert(check(book(hands,bound),today))
assert.equal(Season.handReview(bound,assess([hands],bound,true)).cue,'handChange')
assert.equal(assess([timing],bound,true).cue,'balance')
assert.equal(assess([{...timing,clip:next.clip}],{...same,feedbackFor:[timing.clip,'balance']},true).cue,'balance')
for(const feedbackFor of [[],null,[null,'repeat'],[same.clip,'balance'],[base.clip,'bogus'],[base.clip,'level'],[base.clip,'balance',0]])
 assert(!check(book({...same,feedbackFor}),today))
assert(!check(book({...bound,practice:'new'}),today))
assert(!check(book({...bound,hands:undefined,replayOnly:true}),today))
assert.equal(assess([base],same,true).cue,'balance')
assert.equal(assess([],{...bound,practice:'hard'},false).cue,'balance')
""")

    def test_two_checked_runs_do_not_confirm_three_or_imply_transitive_pace(self):
        self.js("""
const current=day('2026-12-04',161,161)
const pair=assess([next],current,true)
const unchecked=assess([base,next],current,true)
assert.equal(unchecked.state,pair.state)
assert.equal(unchecked.cue,pair.cue)
assert.equal(unchecked.third.clip,base.clip)
assert.equal(assess([base,next],current,false,base.clip).state,'verify')
assert.equal(assess([base,next],current,true,next.clip).state,pair.state)
assert.equal(assess([base,next],current,true,base.clip).state,'repeated')
const a=day('2026-12-01',89,131),b=day('2026-12-02',134,134),c=day('2026-12-03',118,118)
assert(check(book(a,b,c),today))
assert.equal(assess([a],b,true).state,'pace')
assert.equal(assess([a],c,true).state,'smaller')
const bad=assess([a,b],c,true,a.clip)
assert.equal(bad.state,'unclear')
assert.equal(bad.third,null)
assert.equal(bad.thirdPace,true)
const boundary=day('2026-12-02',132,132)
assert.equal(assess([a,boundary],c,true,a.clip).state,'repeated')
const retest=day(b.date,118,118,{retestOf:b.clip})
assert.equal(assess([a,b],retest,true,a.clip).third,null)
assert.equal(assess([a,b],retest,true,a.clip).state,'unclear')
""")

    def test_repeated_difficulty_or_persistent_pattern_goes_to_a_natural_run(self):
        self.js("""
const marks=base.turns.map(t=>[t.num,'near'])
const later=day('2026-12-03',130,221,{hands:marks})
for(const sign of [1,-1]){
 const before={...base,turns:base.turns.map(t=>({...t,side:sign*t.side}))}
 const after={...later,turns:later.turns.map(t=>({...t,side:sign*t.side}))}
 const response=(drill,practice)=>assess([{...before,drill}],{...after,practice},true)
 assert.equal(response('balance','hard').cue,'simplify')
 assert.equal(response('simplify','hard').cue,'natural')
 assert.equal(response('change','tried').cue,'natural')
 assert.equal(response('change','skipped').cue,'repeat')
 assert.equal(response('natural','hard').cue,'checkRhythm')
 assert.equal(response('natural','tried').cue,'checkRhythm')
 assert.equal(response('change','tried').state,'unclear')
 assert.equal(response('checkRhythm','new').cue,'checkRhythm')
 assert.equal(assess([{...before,drill:'checkRhythm'}],next,true).cue,'retain')
}
const reply=(drill,practice)=>{
 const previous={...base,hands:marks,drill}
 const now={...later,practice}
 return Season.handReview(now,assess([previous],now,true)).cue
}
assert.equal(reply('handShort','hard'),'handNatural')
assert.equal(reply('handNatural','hard'),'handInspect')
assert.equal(reply('handChange','tried'),'handNatural')
assert.equal(reply('handChange','skipped'),'handReach')
assert.equal(reply('handNatural','tried'),'handInspect')
assert.equal(reply('handInspect','new'),'handInspect')
assert(!Season.topic('handInspect')&&!Season.topic('checkRhythm'))
""")

    def test_compare_only_matched_earlier_days(self):
        self.js("""
for(const [k,v] of Object.entries({task:'long',pitch:'moderate',snow:'soft',view:'away',method:'manual'})){
 const other={...base,[k]:v}
 assert.equal(assess([other],next,true).state,'different')
}
assert.equal(assess([base],{...next,date:base.date},true).state,'different')
assert.equal(assess([next],base,true).state,'different')
assert.equal(assess([base],{...next,clip:base.clip},true).state,'duplicate')
const earlier=day('2026-12-01',145,130,{view:'away'})
assert.equal(assess([base,earlier],next,true).previous.clip,base.clip)
""")

    def test_portable_history_validation(self):
        self.js("""
assert(check(book(base,next),today))
assert(!check(book(base,base),today))
assert(!check({schema:'ski-day-1',sides:[]},today))
assert(!check(null,today))
assert(!check(book(null),today))
for(const patch of [{date:'2026-02-30'},{date:'2027-01-01'},{clip:'bad'},
 {view:'<svg>'},{practice:'yes'},{frames:Infinity},{signature:Array(200).fill('1')},
 {turns:[base.turns[0],base.turns[0]]},{turns:null},{unknown:1}]){
 assert(!check(book({...base,...patch}),today),JSON.stringify(patch))
}
for(const patch of [{side:0},{a:-1},{b:5},{p:2},{coverage:74},{gap:19},
 {span:[130,70]},{span:['100',140]},{gap:3,coverage:100},{gap:8,reviewed:false},{gap:2,coverage:86,reviewed:false},{num:'1'}]){
 assert(!check(book({...base,turns:[{...base.turns[0],...patch}]}),today))
}
const prior=book(base)
const updated=append(prior,next,today)
assert.equal(updated.days.length,2)
assert.equal(prior.days.length,1)
assert.throws(()=>append(prior,{...base,date:next.date},today))
assert.throws(()=>append(prior,{...next,task:'unknown'},today))
""")

    def test_rebound_and_difficulty_override_apparent_long_term_improvement(self):
        self.js("""
const rebound=day('2026-12-03',143,191,{practice:'tried'})
assert.equal(assess([base,next],rebound,true).state,'larger')
assert.equal(assess([base,next],rebound,true).cue,'simplify')
assert.equal(assess([],{...base,practice:'hard'},false).cue,'simplify')
assert.equal(assess([],{...base,practice:'skipped'},true).cue,'repeat')
""")

    def test_probable_repeats_support_replay_without_changing_the_trend(self):
        self.js("""
const signature=Array.from({length:100},(_,i)=>Math.round(22*Math.sin(i*.23)))
const framing=signature.map((_,i)=>Math.round(16*Math.cos(.17*i)))
const a={...base,frames:1400,signature,framing}
const b={...next,frames:1260,signature:signature.slice(6,96).map(x=>-x+4),
 framing:framing.slice(6,96).map(x=>-x)}
assert(similar(a,b)&&similar(b,a))
assert(!similar(a,{...b,framing:b.framing.map((x,i)=>i%2?-x:x)}))
assert.throws(()=>append(book(a),b,today))
const replay={...b,replayOnly:true}
assert(check(append(book(a),replay,today),today))
assert(!check(book(a,{...replay,clip:a.clip}),today))
assert.equal(assess([a],replay,true).state,'duplicate')
assert.equal(assess([replay],a,true).state,'baseline')
assert.equal(assess([replay],{...a,clip:replay.clip},true).state,'duplicate')
const later=day('2026-12-03',168,168)
assert.equal(assess([a,replay],later,true).previous.clip,a.clip)
assert.equal(assess([replay],later,true).state,'baseline')
for(const value of [[],null,framing.map(x=>x+100),[null,...framing.slice(1)]]){
 assert(!check(book({...a,framing:value}),today))
}
assert(!check(book({...a,replayOnly:'true'}),today))
""")

    def test_reencoded_and_mirrored_replay_not_new_training(self):
        self.js("""
const sig=Array.from({length:80},(_,i)=>Math.round(18*Math.sin(i/6)))
const a={...base,signature:sig}
for(const sign of [1,-1]){
 const b={...next,frames:a.frames+1,signature:sig.map((x,i)=>sign*x+i%2)}
 assert(similar(a,b))
 assert.equal(assess([a],b,true).state,'duplicate')
 assert(!check(book(a,b),today))
}
assert(!similar(a,{...next,frames:a.frames,signature:sig.map((x,i)=>i%2?x:-x)}))
assert(!similar(a,{...next,frames:a.frames,signature:[]}))
""")


class SeasonExport(unittest.TestCase):
    def test_signature_omits_missing_frames_and_path(self):
        import sys
        import numpy as np
        sys.path.insert(0,str(ENGINE))
        import quick
        d=np.ones((240,38))
        d[:,31]=20
        mask: np.ndarray=np.ones(240,bool)
        mask[:6]=False
        meta=dict(name='personal.mov',sha256='a'*64)
        evidence=quick.evidence(meta,d,mask)
        self.assertEqual(set(evidence),{'clip','signature'})
        self.assertEqual(evidence['signature'],[None]+[20]*29)
        self.assertNotIn(meta['name'],str(evidence))
        self.assertNotIn(meta['sha256'],str(evidence))
        d[:6,31]=np.nan
        self.assertEqual(quick.evidence(meta,d,mask),evidence)

    def test_single_corrected_windows_respect_missing_data(self):
        import sys
        import numpy as np
        sys.path.insert(0,str(ENGINE))
        import quick
        d=np.ones((360,38))
        d[:,31]=25*np.sin(np.arange(360)*np.pi/90)
        v=np.ones((360,13))
        result=quick.measure(d,v,'3 6\n6 9')[1]
        self.assertEqual([(t['a'],t['b'],t['state']) for t in result],[(90,180,'manual'),(180,270,'manual')])
        v[210:232,11:]=0
        with self.assertRaisesRegex(ValueError,'lines 2'):
            quick.measure(d,v,'3 6\n6 9')

    @unittest.skipUnless(shutil.which('node'),'Node checks generated JavaScript')
    def test_embedded_report_is_standalone_and_never_overwritten(self):
        import sys
        import tempfile
        sys.path.insert(0,str(ENGINE))
        import quick
        with tempfile.TemporaryDirectory() as temp:
            out=Path(temp)/'example.html'
            movie=Path(temp)/'sample.mp4'
            movie.write_bytes(b'placeholder')
            quick.render(dict(label='</script><b>test</b>'),movie,out)
            text=out.read_text()
            self.assertNotIn('<!--season',text)
            self.assertNotIn('</script><b>test',text)
            self.assertNotIn('__VIDEO__',text)
            for src in (text,(ENGINE/'launch.tpl').read_text()):
                script=src.split('<script>')[1].split('</script>')[0]
                subprocess.run(['node','--check'],input=script,text=True,check=True)
            with self.assertRaises(FileExistsError):
                quick.render({},movie,out)
