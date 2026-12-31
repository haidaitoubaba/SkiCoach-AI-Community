// One wording for the saved reminder and its original report.
function practiceOptions(){
 return [['上次的练习做得怎样？','How did the prior drill go?'],
   ['new','没记录或不确定','Unsure / not recorded'],
   ['skipped','还没练','Not tried'],
   ['tried','已练过','Tried'],
   ['hard','还难做到','Difficult']]
}

function handCaption(cue,L){
 const words={
  handCheck:[
    ['先看每个弯的一张画面','Check one frame per turn'],
    ['看手套和外套之间。两边都能看到背景吗？只记这一帧，拿不准就选「看不清」。','Look between each glove and the jacket. Can you see the background on both sides? Mark just this frame. Choose Unclear if unsure.']],
  handFilm:[
    ['先换个能看清双手的机位','Get a clear view of both hands'],
    ['从正面或背面固定拍摄。让双手留在画面内。看不清的弯保留原样，不用猜。','Use a fixed front or rear view, keeping both hands in the picture. Leave unclear turns marked as such.']],
  handReach:[
    ['只留意双手的位置','Notice where your hands are'],
    ['先回看标为「贴近」的画面。下一趟照平常滑，提醒自己双手自然放在身前。不用刻意张开手臂。','Replay a frame marked Close. On the next run, keep your usual rhythm and notice your hands naturally in front. No need to spread your arms.']],
  handShort:[
    ['缩短到两对弯','Try two pairs of turns'],
    ['下一趟只在中间两对弯留意手的位置。保持熟悉的节奏，拍清前后各一个弯。','Focus on your hands for just two pairs in the middle of a run. Keep your usual rhythm and film an extra turn at both ends.']],
  handInspect:[
    ['先回看手位，不加新动作','Review the frames without a new drill'],
    ['把标为「贴近」的画面与上次对照。手套是否被身体遮住？看不清就改选「看不清」，不用为了画面刻意张开双手。','Compare Close frames with the previous run. Is a glove hidden by your body? Mark it Unclear if needed. No need to widen your arms for the camera.']],
  handNatural:[
    ['这趟不用管手的位置','Let your hands move naturally'],
    ['按平常的节奏滑，不加手部动作。回来只看每个弯的定格画面，记录手套与外套间能否看到背景。','Ski as usual without adding a hand movement. Afterwards, check one frame per turn for a gap between each glove and the jacket.']],
  handRepeat:[
    ['用同一个机位再拍一趟','Repeat from the same viewpoint'],
    ['保持弯形和节奏，不另外加动作。复拍后逐弯检查，看看相同的画面能否重现。','Keep the same turn shape and rhythm without adding another task. Check whether you see the same pattern on a new run.']],
  handChange:[
    ['换个提醒时机','Try a different reminder'],
    ['这次在开始转弯前提醒自己让双手自然放在身前。别追求画面中的间距。复拍后看同一时刻。','This time, remind yourself to keep your hands naturally in front just before starting each turn. Keep the movement natural. Check the same point on video.']]
 }
 return words[cue]?.map(([zh,en])=>L(zh,en))
}

// Describe only the turns that the skier chose. A single turn is still
// available to replay, but cannot stand in for that side's average.
function timingSummary(m,L){
  const count=L('左倾 '+m.left.n+' 弯 · 右倾 '+m.right.n+' 弯',m.left.n+' left · '+m.right.n+' right')
  if(m.gap===null){
    const needs=[]
    for(const [side,name] of [[m.left,L('左倾','left lean')],[m.right,L('右倾','right lean')]]){
      if(side.n>=2)continue
      const missing=2-side.n
      needs.push(L(name+'还差 '+missing+' 弯',missing+' more '+name+(missing===1?'':'s')))
    }
    return [count,L(needs.join('，'),'Need '+needs.join(' and '))]
  }
  const seconds=frames=>(frames/30).toFixed(2)+L(' 秒',' s')
  const means=L('左倾 '+m.left.n+' 弯，平均 '+seconds(m.left.mean)+' · 右倾 '+m.right.n+' 弯，平均 '+seconds(m.right.mean),
                m.left.n+' left, avg '+seconds(m.left.mean)+' · '+m.right.n+' right, avg '+seconds(m.right.mean))
  const delta=Math.abs(m.left.mean-m.right.mean)
  const time=delta>0&&delta<.15?L('不到 0.01 秒','<0.01 s'):seconds(delta)
  const ratio=(m.gap>0&&m.gap<.05?'<0.1':m.gap.toFixed(1))+'%'
  const side=m.longer===-1?L('左倾','Left'):L('右倾','Right')
  // A visible difference need not survive changes to the timing or selection.
  const fact=m.longer?L(side+'每弯平均多用 '+time,side+' leans take '+time+' longer on average'):
    L('每弯平均相差 '+time,'Average gap '+time)
  return [means,fact+L('（'+ratio+'）',' ('+ratio+')')]
}

function practiceWords(key,m,L){
  if(key.startsWith('hand'))return handCaption(key,L)
  const side=m.longer===-1?L('画面左倾','screen-left'):L('画面右倾','screen-right')
  return {
    level:[['固定机位，再拍一组','Check the camera angle'],
           ['轻微改变画面竖直方向后，有弯无法重新配对。保持镜头水平，保留转弯前后的画面。','A small tilt changed which turns could be matched. Keep the camera level and film extra turns at both ends.']],
    review:[['先看看有没有跟错人','Check the skier first'],
            ['看全景时，留意绿框是否始终跟着同一个人。再看选中的弯从哪里开始、到哪里结束。','Watch the full view. Does the box stay on the same skier? Check where each selected turn starts and ends.']],
    reshoot:[['从头到尾拍清 6 个弯','Film six complete turns'],
             ['录下至少 6 个连续等宽弯。让拍摄者保留首尾，头盔和双脚都要入镜。','Film at least six linked turns of similar width. Leave room at both ends and keep helmet and boots visible.']],
    distinct:[['换一段新的滑行','Use a new run'],
              ['不同转码和镜像可能来自同一段录像。请用另一次独立滑行验证。','Re-encodes and mirrors can show the same run. Verify with another recording.']],
    verify:[['确认任务和拍摄条件','Confirm the comparison'],
            ['核对是否为本人两次独立滑行，坡度、弯形任务和拍摄方向是否相近。','Check two distinct runs by the same skier on similar terrain with a matching task and camera direction.']],
    match:[['复现上次的拍摄条件','Repeat the original setup'],
           ['沿用上次的弯形、节拍和机位。保留真实条件，另建基线也可以。','Repeat the turn shape, tempo and camera view. Keep the actual settings even when that means a new baseline.']],
    balance:[['听两侧节拍是否一致','Listen for an even beat'],
             [side+'的弯用时较长。先回看出弯，再用相同宽度连续做弯，每次换向数一拍。','The '+side+' turns take longer. Replay the finish, then count one beat at each change of direction in equal-width turns.']],
    change:[['改用固定宽度作参照','Switch to a width cue'],
            ['上次练过后，'+side+'用时仍较长。这趟只看能否在相同宽度内完成两侧的弯。','After practice, '+side+' turns still take longer. This time use the same corridor width on both sides.']],
    simplify:[['先把练习缩短','Shorten the drill'],
              ['先按熟悉的节奏做两对左右一样宽的弯。拍摄时前后各多留一个弯。','Try two pairs of equal-width turns at your usual tempo. Film one extra turn at each end.']],
    repeat:[['再滑一组，左右尽量一样宽','Repeat the same turn shape'],
            ['在同一段坡上连滑 6 个弯。每次开始转向另一边时默念“换”，听听左右的节奏是否一样。','Make six turns on the same pitch. Think “switch” at each change of direction. Listen for an even beat from side to side.']],
    checkRhythm:[['先对照两趟录像','Review before changing drills'],
            ['两趟各挑一个同侧的弯，慢放核对起止位置。看不出稳定差别时，按平常节奏滑，不追求把数字滑成一样。','Replay a turn on the same side from each run. Check the start and finish in slow motion. If the difference is unclear, keep your usual rhythm without trying to force equal times.']],
    natural:[['先滑一趟，不加练习','Take a run without a drill'],
            ['用熟悉的弯形，先不数拍，也不刻意调整左右。请按上次的方式拍一趟，看看自然滑行时的节奏。','Use your familiar turns. Skip counting and let both sides feel natural. Film one run from the same viewpoint to check your usual rhythm.']],
    retain:[['在原条件下再验证一次','Repeat under the same conditions'],
            ['保持弯形和拍摄位置，再拍一组。看较小的左右用时差能否重现。','Keep the turn shape and camera position. Film one more set to check whether the smaller gap repeats.']]
  }[key].map(([zh,en])=>L(zh,en))
}
