import { T, h, sec, label, sideName, helpButton, icon, countTurns, round1, stampTime, button } from './ui.js'
import { measure, limit, mostInfluential } from './coaching.js'

export const percent = (p) => (Number.isFinite(p) ? round1(p) + '%' : '—')
export const interval = (m) => (!Number.isFinite(m?.low) ? '—' : round1(m.low) + '–' + round1(m.high) + '%')
export const average = (side) => (side.n ? sec(side.mean) : '—')
export const profileLine = (d) => ['view', 'line', 'level']
  .filter(k => d[k] !== 'general')
  .map(k => label(k, d[k]) + (d.estimated?.includes(k) ? T('（估计）', ' (est.)') : ''))
  .join(' · ')
export const conditions = (d) => ['pitch', 'snow', 'camera', 'method'].map((k) => label(k, d[k])).join(' · ')

export function explain(state) {
  return (
    {
      saved: T(
        '已存过这段原片。去雪季记录查看当时的取舍。',
        'This original is already in your season. Open the saved run to see the earlier selections.'
      ),
      duplicate: T(
        '动作和一条记录高度相似。换一趟原片，裁剪、镜像和转码都可能重复。',
        'This motion looks like a run already saved. Use a new run. Trims, mirrors and re-encodes may repeat the same evidence.'
      ),
      direction: T(
        '还不能确定拍摄方向。可先看画面和角度，或在上方展开设置，补选正面或背面。',
        'View unclear. Review the frames and angles, or set front or back above to compare.'
      ),
      size: T('暂时看不出弯型。要比较两趟，请在上方补选弯型。', 'To compare runs, set the turn size above.'),
      view: T(
        '侧面或混合视角会改变左右判断。选一段只拍正面或背面的画面。',
        'Side or mixed views change left and right. Select a continuous front or back view.'
      ),
      seek: T(
        '浏览器只能从播放器估时。可回看或改用手动标记，暂不做跨次比较。',
        'This browser estimated times from playback. Review the clip or mark it by hand to compare later.'
      ),
      count: T(
        '需要画面两侧各至少两个完整计时弯。可复查缺口或自己标记换向。',
        'Time at least two complete turns on each screen side. Review gaps or mark the changes by hand.'
      ),
      unstable: T(
        '轻微改变参考线就会移走某个弯的边界。保留画面，暂不下判断。',
        'A small change to the reference line moves a boundary too far. Keep the evidence and try another recording.'
      ),
      mixed: T(
        '不同大小的弯本来就可能用时不同。下次只选一组大小相近的弯。',
        'Different turn sizes naturally take different times. Try one consistent size for a comparison.'
      ),
      camera: T(
        '跨次比较需要站定拍摄。跟拍会让画面倾斜跟着变化。',
        'Use a stationary camera for comparison. A moving camera can change the apparent tilt.'
      ),
      conditions: T(
        '需要知道坡度和雪况。拿不准也能单独保存这次记录。',
        'Pitch and snow are needed for comparison. You can save this run on its own if unsure.'
      ),
      different: T(
        '还没找到相同动作、机位、弯型、坡度、雪况和计时方式的更早记录。',
        'There is no earlier match for your skiing, view, turn size, terrain, snow and timing method.'
      ),
      reference: T(
        '指定的那趟不能直接对照。请核对日期、拍摄条件、计时方式和有效弯数。仍可单独保存。',
        'The selected run is not comparable. Check date, conditions, timing method and usable turns. You can save separately.'
      ),
      baseline: T(
        '这次可以作为起点。下次用相同条件拍一趟新视频。',
        'This can be a baseline. Film another run under matching conditions.'
      ),
      pace: T(
        '两趟平均用时相差超过 20%，节奏变化过大，先分别保存。',
        'The runs differ by more than 20% in mean turn time. Save them separately.'
      ),
      confirm: T(
        '找到条件相近的记录。请核实是同一个人的不同滑行。',
        'We found a possible match. Verify that these are different runs by the same skier.'
      ),
      smaller: T(
        '两边用时差缩小，考虑边界变化后仍能分开。下一次看能否重复。',
        'The gap narrowed, even allowing for timing uncertainty. Check whether that repeats.'
      ),
      larger: T(
        '两边用时差变大，先检查路线和拍摄是否改变。',
        'The gap widened. Check whether the line or filming changed first.'
      ),
      unclear: T(
        '两次的估计范围有重叠。练习可能有效，但这两趟还分辨不出来。',
        'The ranges overlap. These runs cannot yet tell you whether the drill helped.'
      )
    }[state] || ''
  )
}

export function cueTitle(code) {
  return (
    {
      frame: T('先拍清一组完整转弯', 'Film one clear sequence'),
      mark: T('先找准每次换向', 'Find each change of direction'),
      width: T('看看双脚的间距何时变化', 'Find when the stance changes'),
      link: T('把两个方向连起来', 'Link two directions'),
      even: T('数一数两边的节拍', 'Count the beats on both sides'),
      hold: T('重复同样大小的弯', 'Repeat one turn size'),
      pause: T('先把问题缩小到一弯', 'Focus on a single turn'),
      shorten: T('找出节奏被打断的一弯', 'Find a break in the rhythm'),
      simplify: T('先只练一左一右', 'Start with just one pair'),
      review: T('重看最不像的一对弯', 'Review the least similar pair'),
      retain: T('换一天重现这次节奏', 'Repeat this rhythm another day')
    }[code] || ''
  )
}

function task(code, day, m) {
  const longer = m.longer ? sideName(m.longer) : null
  const rhythm =
    day.level === 'wedge'
      ? T(
          '选舒服的缓坡，按自己的速度留意一左一右之间有没有停顿。',
          'On an easy slope at your own pace, notice any pause between two turns.'
        )
      : ['general', 'parallel'].includes(day.level)
        ? T(
            '在熟悉的缓坡保持平时速度，默数每次换向之间的节拍。',
            'On a familiar easy slope, count the beats between changes at your usual pace.'
          )
        : day.level === 'advanced'
          ? T(
              '保持相近的转弯宽度和线路，默数每一弯用了几拍。',
              'Hold a similar turn width and line. Count the beats in each turn.'
            )
          : day.line === 'short'
            ? T(
                '比较一组短弯的开头和末尾，听节拍何时改变，不为追拍提速。',
                'Compare the opening and closing beats of one short-turn sequence without speeding up.'
              )
            : T(
                '选一组线路相近的弧线，看每次换向是否落在预期节拍。',
                'Use a series of similar arcs. Notice whether each transition lands on the intended beat.'
              )
  return (
    {
      frame: T(
        '请同伴站在看得见、避开滑行路线的位置。拍一段全身清楚的正面或背面原速视频。',
        'Ask a friend to stand clear in a visible spot. Film a normal-speed front or back clip with the full skier in view.'
      ),
      mark: T(
        '慢放，找到肩从双脚一侧移向另一侧的时刻。能确认连续换向再逐个标记。',
        'Slow down the video and look for the shoulders passing from one side of the feet to the other. Mark only clear consecutive changes.'
      ),
      width: T(
        '先看较窄和较宽的两个时刻。留意变化是出现在换向附近，还是只因拍摄角度改变。不要刻意并脚。',
        'Compare the narrower and wider moments. Does the change occur near a turn transition or with a different view? Do not force your feet together.'
      ),
      link: T(
        '在熟悉的缓坡按舒服的速度连做两个弯，感受中间有没有停下来重新起步。',
        'On a familiar easy slope, link two turns at a comfortable speed. Notice whether you stop and restart between them.'
      ),
      even:
        rhythm +
        (longer
          ? T(
              ' 回放时数数' + longer + '是否多出一拍。',
              ' On replay, check for an extra beat on ' + longer.toLowerCase() + '.'
            )
          : ''),
      hold:
        day.line === 'mixed'
          ? T(
              '挑一段坡度稳定、能按舒服速度连续转弯的地方，下次只录一种弯型。',
              'Choose consistent terrain where you are comfortable linking turns. Film just one turn size next time.'
            )
          : rhythm,
      shorten: rhythm,
      pause: T(
        '今天只重看一弯，能指出哪里开始换向就够了。仍有困难时请教现场教练。',
        'Replay just one turn. Try to point out where direction starts to change. Ask an instructor in person if it still feels difficult.'
      ),
      simplify: T(
        '回到熟悉的缓坡。用平时舒服的速度只做一对弯，停稳后说出哪一个感觉更久。',
        'Return to an easy familiar slope. Ski one pair at a comfortable speed. Once stopped safely, say which felt longer.'
      ),
      review: T(
        '慢放本次计时中最长和最短的一弯，看看差在路线、停顿，还是标记位置。',
        'Replay the longest and shortest timed turns. Check whether the difference came from the line, a pause or a boundary.'
      ),
      retain: T(
        '下次在相近雪况、坡度和机位重复这组弯。先记住自己感觉的节拍，滑完再看数据。',
        'Repeat on similar snow and pitch with the same camera view. Recall the rhythm you felt before checking the numbers.'
      )
    }[code] || rhythm
  )
}

export function exercise(day, advice) {
  const { now: m, cue } = advice
  const retry =
    (advice.matched || advice.follow) && advice.answer === 'skipped' && cue === advice.previous?.cue
  const instruction = task(cue, day, m)
  let test =
    day.level === 'wedge'
      ? T(
          '用相同方向再拍。回看相邻两个弯，中间是否还有明显停顿。',
          'Film from the same view. Check the pause between two linked turns.'
        )
      : T(
          '用同一机位再拍，保留两侧各两个完整弯。检查用时差的范围是否分开。',
          'Film from the same position with two complete turns per side. Check whether the gap ranges separate.'
        )
  if (cue === 'frame')
    test = T(
      '回放时能从头盔看到两只雪靴，画面不切换。',
      'Check that helmet and boots stay in view with no cuts.'
    )
  if (cue === 'mark')
    test = T(
      '试标连续五个换向点。看不清的地方保留为空。',
      'Find five consecutive changes. Leave uncertain parts unmarked.'
    )
  if (cue === 'width')
    test = T(
      '在相同方向、距离下复拍，检查同样的间距变化是否重复。',
      'Film at a similar distance and view. See if the same pattern repeats.'
    )
  if (cue === 'pause' || cue === 'simplify')
    test = T(
      '先确认能说明白刚才那一弯。做不到就暂缓比较。',
      'Can you describe that turn? If unsure, leave the comparison for later.'
    )
  if (cue === 'review')
    test = T(
      '排除跟错人的弯。还有差异时才用相同线路重拍。',
      'Exclude incorrect tracking. If a gap remains, film again on the same line.'
    )
  return { title: (retry ? T('上次没试 · ', 'Try again · ') : '') + cueTitle(cue), instruction, test }
}

export function feedbackNote(day, a) {
  if (!a.follow) return ''
  return (
    '<section class="journal-note"><b>' +
    T('练习反馈', 'Practice feedback') +
    ' · ' +
    a.previous.date +
    '</b>' +
    '<p>' +
    cueTitle(a.previous.cue) +
    '　' +
    label('attempt', a.answer) +
    '</p>' +
    '<p class="caption">' +
    T(
      '根据你的感受调整练习。这两趟没有做用时对照。',
      'The next drill uses your feedback. These runs have no timing comparison.'
    ) +
    '</p></section>'
  )
}

export function planHTML(day, advice) {
  const e = exercise(day, advice)
  return (
    feedbackNote(day, advice) +
    '<section class="plan"><div class="eyebrow">' +
    icon('flag', 17) +
    T('这次只练一件事', 'One focus') +
    '</div><h2>' +
    h(e.title) +
    '</h2><p>' +
    h(e.instruction) +
    '</p>' +
    '<div class="recheck"><b>' +
    T('怎么验证', 'Check it') +
    '</b><p>' +
    h(e.test) +
    '</p></div>' +
    button(
      'studio',
      T('打开六个雪日的训练计划', 'Open six-day training plan'),
      'btn wide plan-btn',
      'flag',
      'data-tab="days"'
    ) +
    button(
      'studio',
      T('下载完整报告 · 不含画面', 'Download full report · No frames'),
      'text-link report-file',
      'download',
      'data-tab="report"'
    ) +
    '</section>'
  )
}

export function observation(day, m) {
  if (day.view === 'other') return explain('view')
  if (day.view === 'unknown') return explain('direction')
  if (!day.turns.length)
    return day.feet
      ? T(
          '能看见双脚，换向还不够清楚。先看两个画面。',
          'Both boots are visible but transitions are unclear. Compare two moments.'
        )
      : T(
          '没有足够清晰的完整弯。可以定位本人重试或自己标记。',
          'No complete turn is clear enough. Pick yourself and retry, or mark turns by hand.'
        )
  if (day.method === 'seek') return explain('seek')
  if (m.gap == null)
    return T(
      '已计时 ' + countTurns(day.turns.length) + '，两侧还不能直接比较。',
      'Timed ' + countTurns(day.turns.length) + '. There are too few on each side for a comparison.'
    )
  if (day.line === 'mixed') return explain('mixed')
  if (m.limit === 'unstable') return explain('unstable')
  if (day.camera === 'moving') return explain('camera')
  if (m.longer)
    return T(
      sideName(m.longer) + '的弯平均多用 ' + sec(Math.abs(m.left.mean - m.right.mean)) + '。先核对一对弯。',
      sideName(m.longer) +
        ' takes ' +
        sec(Math.abs(m.left.mean - m.right.mean)) +
        ' longer on average. Check a pair.'
    )
  return T(
    '两边平均用时差 ' + percent(m.gap) + '。考虑标记误差，还不能确定哪边更久。',
    'A ' + percent(m.gap) + ' gap. Timing uncertainty makes the longer side unclear.'
  )
}

export function numbers(day, m) {
  if (!day.turns.length || day.view === 'other') return ''
  const side = (s, data) =>
    '<div><span>' +
    sideName(s) +
    '</span><b>' +
    average(data) +
    '</b><small>' +
    countTurns(data.n) +
    '</small></div>'
  return (
    '<div class="numbers">' +
    side(-1, m.left) +
    side(1, m.right) +
    '<div><span>' +
    T('用时差', 'Time gap') +
    '</span><b>' +
    percent(m.gap) +
    '</b><small>' +
    T('相对较短侧', 'vs shorter side') +
    '</small></div></div>' +
    (m.low != null
      ? '<p class="caption">' +
        T('估计范围 ', 'Plausible range ') +
        interval(m) +
        '　' +
        helpButton('range', T('怎么算的？', 'How is this calculated?')) +
        '</p>'
      : '')
  )
}

export function changeTitle(s) {
  return {
    smaller: T('这次两边用时更接近', 'The gap narrowed'),
    larger: T('这次两边用时相差更多', 'The gap widened'),
    unclear: T('还不能确定变化', 'Change is unclear')
  }[s]
}

function inspectChange(day, a, canReplay) {
  const detail = (s) => (s.n ? s.mean.toFixed(2) + T(' 秒', ' s') : '—')
  const line = (name, m) =>
    '<div class="before-after"><span>' +
    name +
    '</span><b>' +
    detail(m.left) +
    '</b><b>' +
    detail(m.right) +
    '</b></div>'
  const impact = mostInfluential(day, a.now)
  let why
  if (impact) {
    const t = impact.turn
    const caption =
      T('第 ' + t.number + ' 弯', 'Turn ' + t.number) + ' · ' + sideName(t.side) + ' · ' + stampTime(t.start)
    why =
      '<p>' +
      T(
        '本次最值得复核的是第 ' +
          t.number +
          ' 弯。单独略过它重算，用时差会从 ' +
          percent(a.now.gap) +
          ' 变为 ' +
          percent(impact.without) +
          '。',
        'Check turn ' +
          t.number +
          ' first. Leaving it out would shift the gap from ' +
          percent(a.now.gap) +
          ' to ' +
          percent(impact.without) +
          '.'
      ) +
      '</p>' +
      (canReplay
        ? button('impact', T('回看 ', 'Replay ') + caption, 'text-link', 'play', 'data-n="' + t.number + '"')
        : '<b>' + caption + '</b>') +
      '<p class="caption">' +
      T(
        '核对起止画面。这次试算没有移除任何弯。',
        'Check where the turn starts and ends. All turns remain in the record.'
      ) +
      '</p>'
  } else {
    why =
      '<p>' +
      T(
        '这次单独略过任意一弯，差值都改变不到 0.1 个百分点。请核对两次是否用同一种换向动作计时。',
        'Omitting any one turn moves this gap by less than 0.1 percentage points. Check that both runs used the same transition cue.'
      ) +
      '</p>'
  }
  return (
    '<details class="inspect-change"><summary>' +
    T('核对两边用时和关键一弯', 'Check each side and the key turn') +
    '</summary>' +
    '<div class="before-after labels"><span>' +
    T('平均用时', 'Mean time') +
    '</span><span>' +
    sideName(-1) +
    '</span><span>' +
    sideName(1) +
    '</span></div>' +
    line(T('上次', 'Earlier'), a.before) +
    line(T('这次', 'Current'), a.now) +
    why +
    (a.state === 'unclear'
      ? '<p class="caption">' +
        (day.method === 'manual'
          ? T(
              '手动计时每弯前后各留 0.4 秒，短弯更难看出细微变化。下一趟用同一种换向标志。',
              'Manual timing allows 0.4 seconds either way per turn. Small changes in short turns are hard to distinguish. Use the same cue next time.'
            )
          : T(
              '先慢放换向附近的画面。下次用相同机位拍一组大小接近的完整弯。',
              'Replay the transitions. Next time film similar complete turns from the same spot.'
            )) +
        '</p>'
      : '') +
    '</details>'
  )
}

export function compared(day, a, canReplay = false) {
  if (!a.matched) return ''
  const row = (date, m) =>
    '<div class="before-after"><span>' +
    date +
    '</span><b>' +
    percent(m.gap) +
    '</b><span>' +
    interval(m) +
    '</span></div>'
  return (
    '<section class="compare"><div class="eyebrow">' +
    icon('chart', 18) +
    (day.date === a.previous.date ? T('当天两趟', 'Same day') : T('跨日复测', 'Across days')) +
    '</div><h3>' +
    changeTitle(a.state) +
    '</h3>' +
    '<div class="before-after labels"><span>' +
    T('拍摄日', 'Filmed') +
    '</span><span>' +
    T('用时差', 'Gap') +
    '</span><span>' +
    T('估计范围', 'Range') +
    '</span></div>' +
    row(day.date === a.previous.date ? T('上次', 'Earlier') : a.previous.date, a.before) +
    row(day.date === a.previous.date ? T('这次', 'Current') : day.date, a.now) +
    '<p>' +
    explain(a.state) +
    '</p><p class="caption">' +
    T(
      '这是节奏变化，技术好坏还要回看路线和动作。',
      'Timing alone cannot establish better technique. Check line and movement.'
    ) +
    '</p>' +
    inspectChange(day, a, canReplay) +
    helpButton('range', T('理解范围', 'Read the ranges')) +
    '</section>'
  )
}

export function savedAdvice(day, history) {
  const previous = history.find((d) => d.id === (day.against || day.follow)) || null
  const now = measure(day)
  const before = previous && day.against ? measure(previous) : null
  const state = before
    ? now.high < before.low
      ? 'smaller'
      : now.low > before.high
        ? 'larger'
        : 'unclear'
    : limit(day)
  return {
    now,
    before,
    previous,
    state,
    cue: day.cue,
    matched: !!before,
    follow: day.follow,
    answer: day.attempt
  }
}
