import { lessonOf } from './lesson.js'
import { lessonHTML } from './lesson-view.js'
import {study} from './kinematics.js'
import { coverageHTML } from './knee-coverage.js'
import {
  T,
  icon,
  get,
  button,
  helpButton,
  sec,
  stampTime,
  sideName,
  countTurns,
  direction,
  round1, all } from './ui.js'
import { runOptions, runSummary } from './run-options.js'
import { nearest, playerHTML } from './player.js'
import { canRecover } from './recover-angles.js'
import { tabsHTML, tabKeys, drillShelf } from './tabs.js'
import { manualTurns, counted, changeHints, otherSections } from './evidence.js'
import { makeDay, coach, limit } from './coaching.js'
import { profileLine, planHTML, numbers, observation, compared, explain, savedAdvice } from './training.js'
import { clamp, spans } from './math.js'

export function summary(s, days) {
  const turns = s.manual ? manualTurns(s.marks, s.first) : s.report.turns
  const changes = s.overrides[s.manual ? 'manual' : 'auto']
  const day = makeDay({ ...s, turns, changes })
  const advice = s.saved
    ? savedAdvice(s.saved, days)
    : coach(day, s.demo ? [] : days, { ...s.response, reference: s.repeat?.id })
  return {
    turns,
    changes,
    day,
    advice,
    chosen: turns.filter((t) => counted(t, changes)),
    checks: turns.filter((t) => t.state === 'check' && changes[t.number] === undefined)
  }
}
export const isLocked = (s) => !!s.saved
export function reason(t) {
  return (
    {
      timed: T('边界清晰', 'Clear boundaries'),
      check: T('中间有缺口', 'Gap inside'),
      partial: T('没有拍全', 'Partial turn'),
      duration: T('时长异常', 'Unusual duration'),
      transition: T('换向不清', 'Unclear change'),
      missing: T('缺失太多', 'Too many gaps'),
      shallow: T('侧倾变化小', 'Small tilt'),
      mixed: T('方向不稳定', 'Unstable direction')
    }[t.state] || ''
  )
}
export function gapReason(code) {
  return (
    {
      occluded: T('轮廓被挡或不清', 'Outline unclear'),
      held: T('画面停住了', 'Frozen frame'),
      repeated: T('重复画面', 'Repeated frame'),
      gap: T('缺少画面', 'Frame missing'),
      outside: T('不在连续跟踪段内', 'Outside tracked run'),
      clock: T('时间点未对齐', 'Timing mismatch'),
      unclear: T('肩或双脚位置不清', 'Shoulders or boots unclear'),
      jump: T('位置突然跳动', 'Abrupt tracking jump'),
      brief: T('出现时间太短', 'Brief sighting'),
      separate: T('跟踪不连续', 'Tracking interrupted')
    }[code] || T('无法确认位置', 'Position uncertain')
  )
}
const turnLabel = (t) => T('第 ' + t.number + ' 弯', 'Turn ' + t.number)
const turnButton = (t, cls, title) => button('turn', title, cls, 'play', 'data-n="' + t.number + '"')
const timeRange = (t) => stampTime(t.start) + ' – ' + stampTime(t.end)

function chart(report) {
  const { records, fps, start, end } = report
  if (!records.length || !report.readings) return ''
  const x = (t) => clamp((1000 * (t - start)) / (end - start), 0, 1000).toFixed(2)
  const paths = spans(records, (r) => !!r.p)
    .map(
      ([a, b]) =>
        '<path d="' +
        records
          .slice(a, b)
          .map((r, i) => (i ? 'L' : 'M') + x(r.t) + ' ' + (50 - clamp(r.lean * 0.85, -46, 46)).toFixed(1))
          .join(' ') +
        '"/>'
    )
    .join('')
  const gaps = spans(records, (r) => !r.p)
    .map(
      ([a, b]) =>
        '<rect fill="#ecebe6" width="' +
        (x(start + b / fps) - x(start + a / fps)) +
        '" x="' +
        x(start + a / fps) +
        '" height="100"/>'
    )
    .join('')
  return (
    '<div class="motion-chart"><div class="chart-head"><b>' +
    T('画面侧倾', 'Screen tilt') +
    '</b><span>' +
    T('灰色位置没有读数', 'Gray areas have no reading') +
    '</span></div>' +
    '<div class="chart-body"><div><span>' +
    T('右', 'R') +
    '</span><span>' +
    T('左', 'L') +
    '</span></div><div class="track">' +
    '<svg aria-hidden="true" viewBox="0 0 1000 100" preserveAspectRatio="none">' +
    gaps +
    '<path d="M0 50H1000" stroke="#91aba9" stroke-dasharray="5 6" stroke-width="1.5"/><g fill="none" stroke="#0f7475" stroke-linecap="round" stroke-width="3.2">' +
    paths +
    '</g></svg>' +
    '<span id="needle"></span></div></div><p class="caption" id="now-detail"></p></div>'
  )
}

export function tickReading(report, time) {
  const marker = get('#needle')
  if (!marker) return
  marker.style.left = clamp((100 * (time - report.start)) / (report.end - report.start), 0, 100) + '%'
  const r = nearest(report, time)
  get('#now-detail').textContent =
    stampTime(time) +
    ' · ' +
    (r?.p
      ? T('肩相对双脚', 'Shoulders vs boots') +
        ' ' +
        (Math.abs(r.lean) < 1
          ? T('接近竖直', 'Almost upright')
          : sideName(r.lean) + ' ' + Math.round(Math.abs(r.lean)) + '°')
      : gapReason(r?.reason))
}

function markBox(s) {
  if (!s.manual || isLocked(s)) return ''
  const marks = s.marks
  const hints = changeHints(s.report).filter(
    (t) => !marks.length || (t - marks.at(-1) >= 0.49999 && t - marks.at(-1) <= 12.00001)
  )
  const navigate = hints.length
    ? '<div class="change-hints"><span>' +
      T('可能换向的位置', 'Possible changes') +
      '</span>' +
      hints
        .slice(0, 3)
        .map((t) => button('hint', stampTime(t), 'chip', null, 'data-t="' + t + '"'))
        .join('') +
      '<small>' +
      T(
        '点时间只定位，提示可能漏弯。看清后再标记。',
        'Tap to preview, then mark by hand. Check for missing turns.'
      ) +
      '</small></div>'
    : ''
  const instruction = !marks.length
    ? T(
        '慢放，找到肩从双脚一侧移到另一侧的时刻，暂停并标记。',
        'Slow down. Pause and mark when the shoulders pass from one side of the boots to the other.'
      )
    : marks.length === 1
      ? T(
          '向后播放，标记下一次换向。两次标记之间就是第一弯。',
          'Play on to the next change. Mark it to complete your first turn.'
        )
      : !s.first
        ? T(
            '回想头两个标记之间，肩偏向哪边？选好后，方向会左右交替。',
            'Which way did the shoulders lean between the first two marks? Sides then alternate.'
          )
        : marks.length < 5
          ? T(
              '还差 ' + (5 - marks.length) + ' 个换向点，两边就各有两弯。不要跳过中间的弯。',
              'Mark ' +
                (5 - marks.length) +
                ' more ' +
                (marks.length === 4 ? 'change' : 'changes') +
                ' for two turns per side. Keep them consecutive.'
            )
          : T(
              '再看一遍有没有漏弯。可以继续标记，或核对后保存。',
              'Replay to check for missed turns. Keep marking or confirm to save.'
            )
  const sideButton = (n) =>
    button(
      n < 0 ? 'first-left' : 'first-right',
      sideName(n),
      'toggle',
      null,
      'aria-pressed="' + (s.first === n) + '"'
    )
  return (
    '<section class="manual-box"><div class="between"><h2>' +
    T('标记每一次换向', 'Mark each direction change') +
    '</h2>' +
    helpButton('mark', T('怎么标', 'Show me')) +
    '</div>' +
    '<p class="caption" role="status">' +
    instruction +
    '</p>' +
    '<div class="between"><span>' +
    T('第一弯往画面哪边倾？', 'First lean on screen') +
    '</span><div class="inline">' +
    sideButton(-1) +
    sideButton(1) +
    '</div></div>' +
    '<div class="actions">' +
    button('mark', T('标记当前换向', 'Mark change here'), 'btn primary', 'plus') +
    button('undo-mark', T('撤销上一点', 'Undo last'), 'btn small', 'undo', marks.length ? '' : 'disabled') +
    '</div>' +
    navigate +
    '<div class="marks" role="status">' +
    (marks.length
      ? marks
          .map((x, i) => button('moment', i + 1 + ' · ' + stampTime(x), 'chip', null, 'data-t="' + x + '"'))
          .join('')
      : T('还没有标记。', 'No marks yet.')) +
    '</div><p class="problem" id="mark-error" role="alert" hidden></p></section>'
  )
}

export function viewPage(s) {
  const measured = s.report.records.length > 0 && !s.interruption
  return (
    '<div class="page-head"><div><small id="run-summary" aria-live="polite">' +
    (s.demo ? profileLine(s.profile) : runSummary(s)) +
    '</small><h1>' +
    (s.demo ? T('试着看懂一趟滑行', 'Explore a sample run') : T('这趟滑行', 'Your run')) +
    '</h1></div><div class="inline">' +
    (s.original && !s.saved
      ? button('original-section', T('返回原结果', 'Back to original result'), 'text-link', 'back')
      : '') +
    (s.demo
      ? chooseReview()
      : button('edit', T('调整片段或选人', 'Adjust clip or skier'), 'btn small', 'edit')) +
    '</div></div>' +
    (s.demo
      ? '<div class="demo-explain">' +
        icon('play', 17) +
        T(
          '这是一段模拟动作。点任意一弯循环回放，试试复查第 6 弯。',
          'Illustrated example. Tap any turn to loop it. Try checking turn 6.'
        ) +
        '</div>'
      : '') +
    '<div class="work report-work"><section class="viewer"><div id="player-here">' +
    playerHTML({ demo: s.demo, measured }) +
    '<div id="watching" role="status" hidden></div></div>' +
    '<div id="mark-box">' +
    markBox(s) +
    '</div></section><section class="pane">' +
    tabsHTML(s, panels(s, measured), tabsFor(s)) +
    '</section></div>'
  )
}
// Which tabs a run can fill. Hand timing and a clip with a scene change have
// no automatic reading, so only the turn list applies.
export const tabsFor = (s) =>
  !s.manual && !s.interruption && !s.markOnly && s.report.records.length > 0 ? tabKeys : ['turns']
function panels(s, measured) {
  const plain = tabsFor(s).length > 1
  const checks =
    (!s.demo && !s.saved && !s.interruption ? runOptions(s, true) : '') +
    measurements(s) +
    (measured
      ? '<p class="caption">' +
        T('左右按画面看。', 'Sides refer to the screen.') +
        helpButton('read', T('读懂度数', 'About angles')) +
        '</p>'
      : '')
  const old = '<div class="outcome" id="outcome" tabindex="-1"></div><section id="turn-list"></section>'
  return {
    lesson: '<section class="lesson" id="lesson" aria-labelledby="lesson-title"></section>' + drillShelf(),
    turns: plain
      ? '<div id="turn-rows"></div><details class="fold" id="deep"' +
        (s.saved ? ' open' : '') +
        '><summary>' +
        T('调整和核对', 'Adjust and check') +
        '</summary>' +
        old +
        checks +
        '</details>'
      : old + checks,
    angles: '',
    compare: ''
  }
}
// The lesson for this run sits beside the video. A hand-marked run or a
// clip with a scene change has no automatic reading to build one from.
export function drawLesson(s, available) {
  const node = get('#lesson')
  if (!node) return
  const usable = !s.manual && !s.interruption && !s.markOnly && s.report.records.length > 0
  node.hidden = !usable
  if (!usable) return
  s.lesson ??= lessonOf(s.report)
  // Keep whichever areas the person has unfolded.
  const unfolded = all('.area', node).filter((d) => d.open).map((d) => d.dataset.key)
  const first = !get('.area', node)
  const keep =
    s.demo || s.lesson.key === 'film'
      ? ''
      : s.saved
        ? '<p class="selected">' + icon('check') + T('已保存在本机', 'Saved on this device') + '</p>'
        : available && s.id
          ? button('lesson-save', T('跟的是我，保存这一趟', 'That is me. Save this run'), 'btn wide', 'save') +
            '<p class="caption">' +
            T('先看一眼画面上的线是不是一直跟着你。保存只写在这台设备上。', 'Check that the lines stay on you. Saving stays on this device.') +
            '</p>'
          : ''
  // Two people moved like the subject. Say so before any advice is trusted.
  const doubt =
    s.report.ask && !s.seed && !s.saved && !s.demo
      ? '<div class="note lesson-doubt"><p>' +
        T('画面里还有另一个人也在滑。先看一眼线跟的是不是你。', 'Someone else is skiing in this clip too. Check that the lines follow you.') +
        '</p>' +
        button('edit', T('不是我，重新点选', 'Not me. Pick again'), 'btn small') +
        '</div>'
      : ''
  node.innerHTML = doubt + lessonHTML(s.report, s.lesson, s.feels ?? {}) + (keep ? '<div class="lesson-keep">' + keep + '</div>' : '')
  if (!first) for (const d of all('.area', node)) d.open = unfolded.includes(d.dataset.key)
}
function chooseReview() {
  return button('choose', T('选择我的视频', 'Choose my clip'), 'btn primary', 'film')
}
function extraSections(report) {
  const list = otherSections(report)
  if (!list.length) return ''
  return (
    '<details class="other-sections"><summary>' +
    T(
      '查看另外 ' + list.length + ' 段未计入的画面',
      'Check ' + list.length + ' other ' + (list.length === 1 ? 'section' : 'sections')
    ) +
    '</summary><p class="caption">' +
    (list.length > 1 ? T('较长的片段排在前面。', 'Longest sections first. ') : '') +
    T(
      '这些画面可能跟到了别人。先看原片，找到自己后单独分析。',
      'These may show another skier. Preview first, then review your own part separately.'
    ) +
    '</p>' +
    sectionRows(list) +
    '</details>'
  )
}
function sectionRows(list) {
  return list
    .map(({ start, end }, i) => {
      const span = stampTime(start) + ' – ' + stampTime(end)
      const attr = (label) => 'data-n="' + i + '" aria-label="' + label + ' ' + span + '"'
      return (
        '<div class="section-row"><b>' +
        span +
        '</b><div class="inline">' +
        button('preview-section', T('先看', 'Preview'), 'btn small', 'play', attr(T('回放', 'Preview'))) +
        button('select-section', T('选这段', 'Select'), 'btn small', null, attr(T('选这段', 'Select'))) +
        '</div></div>'
      )
    })
    .join('')
}

function checkScene(s) {
  const { times, parts } = s.interruption
  const links = times
    .map((t, i) =>
      button(
        'review-cut',
        stampTime(t),
        'btn small',
        'play',
        'data-n="' + i + '" aria-label="' + T('回放画面突变附近 ', 'Play around ') + stampTime(t) + '"'
      )
    )
    .join('')
  return (
    '<section class="panel check-scene"><h2 id="turn-total">' +
    T('画面突然变了', 'The scene changed') +
    '</h2><p>' +
    T(
      '先慢放这里。如果换了人、镜头或方向，请选一段连续滑行，以免把剪辑算成转弯。',
      'Replay each change. If the skier, shot or view changed, pick one continuous section so a cut cannot count as a turn.'
    ) +
    '</p><div class="actions">' +
    links +
    '</div>' +
    (parts.length
      ? '<h3>' + T('选一段重新分析', 'Review one section') + '</h3>' + sectionRows(parts)
      : button('edit', T('调整片段', 'Adjust clip'), 'btn', 'edit')) +
    '<p class="caption">' +
    T('重选后可调整长度，再点上衣确认人物。', 'Adjust the range and tap your jacket after selecting.') +
    '</p>' +
    '<details><summary>' +
    T('只是晃动或光线变化？', 'Only camera shake or a lighting change?') +
    '</summary><p>' +
    T(
      '确定没有切镜，也没有换人，才继续查看整段。',
      'Check each marked time for a cut or a different skier before using the entire clip.'
    ) +
    '</p>' +
    button('continuous', T('已核对，是同一人连续滑行', 'I checked. One continuous run.'), 'btn') +
    '</details></section>'
  )
}

function confirmBox(s, data) {
  // Automatic runs are saved from the diagnosis. Only hand timing is confirmed here.
  if (!s.manual) return ''
  const has = s.manual ? data.chosen.length : s.report.readings || data.chosen.length
  if (s.demo || isLocked(s)) return ''
  if (s.manual && s.marks.length >= 2 && !s.first)
    return (
      '<div class="notice" role="status">' +
      T(
        '已标 ' + s.marks.length + ' 个换向点。选择第一弯往画面哪边倾，就能看到计时。',
        'You marked ' + s.marks.length + ' changes. Choose the first lean to see the timing.'
      ) +
      ' ' +
      button('go-first', T('去选方向', 'Choose side'), 'text-link', 'back') +
      '</div>'
    )
  if (!has)
    return (
      '<div class="notice">' +
      T('暂时没有可确认的动作。', 'No clear motion to confirm yet.') +
      ' ' +
      helpButton(s.manual ? 'mark' : 'select', T('下一步', 'What next')) +
      '</div>'
    )
  const check = s.manual
    ? T(
        '已核对换向点和第一弯方向。同一人滑双板，原速，中间没剪过。',
        'I checked the marks and first side. One alpine skier, original speed, no cuts.'
      )
    : T(
        '我已回看。橙线跟着同一人滑双板，原速，中间没剪过。',
        'I checked the guide. It follows one alpine skier at original speed with no cuts.'
      )
  return (
    '<div class="verify"><label class="box"><input id="confirmed" type="checkbox" ' +
    (s.confirmed ? 'checked' : '') +
    '><span>' +
    check +
    '</span></label>' +
    (!s.confirmed
      ? '<p class="caption">' +
        T(
          '确认后查看练习并保存。跟错人就重新选。',
          'Confirm to see your drill and save. Pick again if tracking switched.'
        ) +
        '</p><div class="actions">' +
        button('watch-all', T('从头回看', 'Replay from start'), 'btn small', 'play') +
        (!s.manual ? button('edit', T('重新点选', 'Pick again'), 'text-link', 'target') : '') +
        '</div>'
      : '') +
    '</div>'
  )
}
export function resultHTML(s, d, available) {
  const { day, advice: a, chosen, checks } = d
  const report = s.report
  const show = !s.manual || s.demo || s.confirmed || isLocked(s)
  const measured = !!report.records.length
  const found = day.turns.length > 0
  const prepared = s.manual
    ? T('手动计时', 'Manual timing')
    : report.playback
      ? T('播放器估时', 'Player estimate')
      : T('自动计时', 'Automatic timing')
  const separate = report.records.some((r) => r.reason === 'separate')
  const interrupted =
    report.readings && (separate || report.from - report.start > 1 || report.end - report.to > 1)
  const track =
    measured && !s.manual && !s.saved && !s.confirmed && report.readings >= 2
      ? '<div class="track-check' +
        (interrupted ? ' caution' : '') +
        '">' +
        '<p>' +
        T('跟踪时段 ', 'Tracking ') +
        stampTime(report.from) +
        ' – ' +
        stampTime(report.to) +
        '</p>' +
        (interrupted
          ? '<p>' +
            T(
              '只跟踪到部分画面。先确认橙线跟对了人。',
              'Only part of the clip was tracked. Check who the guide follows.'
            ) +
            '</p>'
          : '') +
        (separate && !s.demo ? extraSections(report) : '') +
        '</div>'
      : ''
  const note = measured
    ? '<p class="caption">' +
      T('有动作线的时点 ', 'Samples with a guide ') +
      report.readings +
      ' / ' +
      report.records.length +
      ' · ' +
      report.percent +
      '%　' +
      helpButton('gaps', T('为什么没算', 'Missing turns')) +
      '</p>'
    : ''
  const read = s.manual
    ? T(
        '先选第一弯的方向。连续标 5 个换向点，就有 4 个弯。',
        'Choose the first lean. Five changes give you four turns.'
      )
    : observation(day, a.now)
  const subs = checks.length
    ? '<div class="review-needed"><span>' +
      T(
        '有 ' + checks.length + ' 个弯待复查',
        checks.length + (checks.length === 1 ? ' turn needs review' : ' turns need review')
      ) +
      '</span>' +
      button(
        'gap',
        T('看第 ' + checks[0].number + ' 弯缺口', 'Check turn ' + checks[0].number),
        'text-link',
        'play',
        'data-n="' + checks[0].number + '"'
      ) +
      '</div>'
    : ''
  const edit =
    !s.markOnly && !s.demo && !isLocked(s)
      ? '<div class="switch-time">' +
        button(
          'method',
          s.manual ? T('切回自动计时', 'Back to automatic timing') : T('自己标记换向', 'Mark turns by hand'),
          'text-link',
          'edit'
        ) +
        helpButton('mark', T('怎么标', 'How to mark')) +
        '</div>'
      : ''
  const allow = (s.demo || s.saved || s.confirmed) && (day.readings || found)
  const duplicate = ['saved', 'duplicate'].includes(a.state)
  const canSave = !s.demo && s.confirmed && !s.saved && !duplicate
  const save = s.demo
    ? '<div class="block"><p>' +
      T('示例不保存。现在可以试试自己的视频。', 'Examples are not saved. Try your own clip next.') +
      '</p>' +
      chooseReview() +
      '</div>'
    : s.saved
      ? '<div class="block"><p class="selected">' +
        icon('check') +
        T('已保存在本机', 'Saved on this device') +
        '</p><div class="actions">' +
        button('open-record', T('查看记录', 'Open record'), 'btn', 'archive', 'data-id="' + day.id + '"') +
        button('choose', T('再看一趟', 'Next run'), 'text-link', 'film') +
        '</div></div>'
      : duplicate
        ? '<div class="note"><p>' +
          explain(a.state) +
          '</p>' +
          (s.confirmed &&
          a.state === 'saved' &&
          a.previous?.readings &&
          !a.previous.peaks &&
          !a.previous.centers
            ? canRecover(a.previous, day) && !s.interruption
              ? '<p>' +
                T(
                  '原记录缺少角度。确认是同一位滑雪者后，可以补入本次骨架和角度，保留原有计时、练习、截图和视频。',
                  'Missing angle history. If this is the same skier, add poses and angles. Keep the original timing, training, stills and clips.'
                ) +
                '</p>' +
                button(
                  'add-angles',
                  T('补回 ' + a.previous.date + ' 的角度', 'Add angles to ' + a.previous.date),
                  'btn primary',
                  'chart'
                )
              : '<p>' +
                T(
                  '本次片段、设置或轨迹和原记录不一致。请从原记录打开原片，核对选人和时段。',
                  'The clip, settings or tracking differ. Reopen the original from Season and check the skier and range.'
                ) +
                '</p>'
            : '') +
          button(
            'open-record',
            T('查看已有记录', 'See saved run'),
            'text-link',
            'archive',
            'data-id="' + a.previous.id + '"'
          ) +
          '</div>'
        : canSave
          ? '<div class="save-run">' +
            (available
              ? button('save', T('保存与复测', 'Save & compare'), 'btn primary wide', 'save') +
                '<p class="caption">' +
                T('填好拍摄条件，确认后才存到本机。', 'Check filming conditions before saving locally.') +
                '</p>'
              : '<p class="note">' +
                T(
                  '本机记录暂不可用。仍可回放和保存练习卡。',
                  'Season storage is unavailable. Replay and the drill card still work.'
                ) +
                '</p>') +
            button(
              'card',
              T('下载练习卡 · 不含画面', 'Save drill card · No frames'),
              'text-link',
              'download'
            ) +
            '</div>'
          : ''
  return (
    '<div class="panel overview">' +
    track +
    '<div class="eyebrow">' +
    icon('chart', 17) +
    prepared +
    '</div><h2 id="turn-total">' +
    (found
      ? !show && !s.manual
        ? T('待确认 ' + countTurns(chosen.length), countTurns(chosen.length) + ' to check')
        : T('已计时 ' + countTurns(chosen.length), countTurns(chosen.length) + ' timed')
      : T('还没有完整计时弯', 'No timed turns yet')) +
    '</h2>' +
    '<p>' +
    (s.manual ? (found ? observation(day, a.now) : read) : '') +
    '</p>' +
    subs +
    note +
    (s.interruption ? '' : coverageHTML(report, T)) +
    confirmBox(s, d) +
    edit +
    '</div>' +
    (s.manual || s.saved || duplicate ? save : '')
  )
}

export function gapStart(t, s) {
  return s.report.records[t.gaps[0]?.[0]]?.t ?? t.time
}
export function turnListHTML(s, d) {
  const { turns, chosen, changes } = d
  if (!turns.length) return ''
  const changeable = !isLocked(s)
  const row = (t) => {
    const included = chosen.includes(t)
    const possible = ['timed', 'check'].includes(t.state)
    const resolve = changes[t.number] !== undefined
    const detail =
      t.state === 'check'
        ? T('最长缺口 ', 'Longest gap ') + sec(t.gap) + ' · ' + stampTime(gapStart(t, s))
        : reason(t)
    const status = included
      ? t.state === 'check'
        ? T('核对后计入', 'Reviewed')
        : T('已计入', 'Included')
      : possible
        ? resolve
          ? T('已移出', 'Excluded')
          : T('待复查', 'Review')
        : T('未计入', 'Not timed')
    const operation = included
      ? T('移出计时', 'Exclude')
      : t.state === 'check'
        ? T('核对后计入', 'Review & include')
        : T('恢复计时', 'Include')
    const control =
      !possible || !changeable
        ? ''
        : button(
            'count',
            operation,
            'btn small',
            included ? null : 'check',
            'data-n="' + t.number + '" aria-label="' + operation + ' · ' + turnLabel(t) + '"'
          )
    return (
      '<li class="turn-row ' +
      (included ? 'in' : 'out') +
      '" id="turn-' +
      t.number +
      '">' +
      turnButton(
        t,
        'row-play',
        '<span><b>' +
          turnLabel(t) +
          '　' +
          direction(t.side) +
          ' ' +
          sideName(t.side) +
          '</b><small>' +
          timeRange(t) +
          '</small></span>'
      ) +
      '<div class="duration"><b>' +
      (possible ? sec(t.duration) : '—') +
      '</b><small>' +
      (t.span ? round1(t.span[0]) + '–' + sec(t.span[1]) : '') +
      '</small></div>' +
      '<div class="turn-status"><b>' +
      status +
      '</b>' +
      (t.state === 'check'
        ? button('gap', detail, 'text-link', null, 'data-n="' + t.number + '"')
        : '<small>' + detail + '</small>') +
      '</div><div class="row-actions">' +
      control +
      '</div></li>'
    )
  }
  return (
    '<div class="list-head"><div><h2>' +
    T('逐弯回看', 'Every turn') +
    '</h2><p class="caption">' +
    T('点弯号循环慢放。序号也包括未计入的片段。', 'Tap a number to loop. Numbers include untimed segments.') +
    '</p></div>' +
    (changeable && s.undos.length
      ? button('undo-change', T('撤销上次调整', 'Undo last change'), 'btn small', 'undo')
      : '') +
    '</div>' +
    '<ol class="turns">' +
    turns.map(row).join('') +
    '</ol>'
  )
}
export function refreshReport(s, d, available, mark = true) {
  drawLesson(s, available)
  if (s.interruption) {
    get('#outcome').innerHTML = checkScene(s)
    get('#turn-list').innerHTML = ''
    return
  }
  if (mark) {
    get('#mark-box').innerHTML = markBox(s)
    const add = get('[data-do=mark]')
    if (add) add.disabled = get('#overlay')?.dataset.ready === 'waiting'
  }
  get('#outcome').innerHTML = resultHTML(s, d, available)
  get('#turn-list').innerHTML = turnListHTML(s, d)
}

function measurements(s){
  const r=s.report
  if(!r?.records?.length||s.interruption)return ''
  const frames=study(r,s.profile.level).frames
  const counts=new Map()
  for(const row of r.records)if(row.reason&&!row.p)counts.set(row.reason,(counts.get(row.reason)||0)+1)
  const small=frames.filter(v=>v.why==='small').length
  const overlap=frames.findIndex(v=>v.why==='overlap'||v.why==='occluded')
  const jump=i=>button('moment',T('查看画面 ','See frame ')+stampTime(r.records[i].t),'text-link','play','data-t="'+r.records[i].t+'"')
  const diff=r.cross?.checks?.findIndex(c=>c?.close&&c.sides.some(v=>v?.gap>10))??-1
  const pair=diff>=0?r.cross.checks[diff].sides.find(v=>v?.gap>10):null
  const unique=new Set(r.records.map(row=>row.pts).filter(Number.isFinite)).size
  const interval=counts.has('separate')&&Number.isFinite(r.from)&&Number.isFinite(r.to)
    ? '<p class="note">'+T('跟踪中断，本次只分析 ','Tracking interrupted. Analysed only ')+stampTime(r.from)+' – '+stampTime(r.to)+
      T('。比较不同设置前，请在「分析时段」选定同一段滑行。','. Select the same clip range before comparing settings.')+'</p>':''
  return interval+(small>=Math.max(3,frames.length*.1)?'<p class="note">'+T('人物较远，部分关节看不清。','Small skier. Some joints are unclear.')+
   T('下次拍近一些，让人占到画面高度的四分之一以上。',' Next time fill at least a quarter of the picture height.')+'</p>':'')+
   (overlap>=0?'<p class="caption">'+T('部分画面双腿靠近或轮廓不清。','Legs close or outline unclear. ')+jump(overlap)+'</p>':'')+
   (pair?'<details class="readout"><summary>'+T('膝角读数不稳定 · 查看两次结果','Unstable knee angle · Compare readings')+'</summary>'+jump(diff)+' Heavy '+pair.heavy.toFixed(1)+'° / Full '+pair.full.toFixed(1)+'°</details>':'')+
   '<details class="readout"><summary>'+T('测量详情','Measurement details')+'</summary><p>'+
   ({precision:T('远景复核','Crop check'),dual:'Heavy + Full',heavy:'Heavy',pose2:T('3.3 识别','3.3 engine')}[r.model]||'Full')+(r.stats?.backend?' · '+(r.stats.backend==='webgpu'?T('图形加速','GPU'):T('处理器','CPU')):'')+' · '+r.fps+T(' 帧/秒采样',' fps grid')+
   (r.playback?T(' · 播放器估时',' · Player estimates'):T(' · 独立时间戳 ',' · Unique timestamps ')+unique+' / '+frames.length)+
   (r.sourceRate?T(' · 原片前段约 ',' · Opening cadence ≈ ')+r.sourceRate.toFixed(2)+' fps':'')+
   '</p><p>'+T('有效姿态 ','Pose samples ')+r.readings+' / '+frames.length+' · '+[...counts].map(([k,n])=>gapReason(k)+' '+n).join(' · ')+'</p></details>'
}
