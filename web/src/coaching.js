import { mean, round, median } from './math.js'
import { similar, counted, trace, footEvidence } from './evidence.js'

export const choices = {
  level: ['general', 'wedge', 'parallel', 'advanced', 'expert'],
  view: ['unknown', 'front', 'back', 'other'],
  line: ['unknown', 'open', 'medium', 'short', 'mixed'],
  pitch: ['gentle', 'moderate', 'steep', 'unknown'],
  snow: ['groomed', 'hard', 'soft', 'mixed', 'unknown'],
  camera: ['steady', 'moving', 'unknown'],
  attempt: ['first', 'tried', 'worked', 'skipped', 'hard']
}
export const matchKeys = ['level', 'view', 'line', 'pitch', 'snow', 'camera', 'method', 'fps']
export const cues = [
  'frame',
  'mark',
  'width',
  'link',
  'even',
  'hold',
  'pause',
  'shorten',
  'simplify',
  'review',
  'retain'
]
export const dateKey = (now = new Date()) => {
  const local = new Date(now.getTime() - now.getTimezoneOffset() * 60000)
  return local.toISOString().slice(0, 10)
}

export function makeDay({ id, date, profile, report, manual, turns, changes }) {
  const { level, view, line, pitch, snow, camera } = profile
  const chosen = turns.filter((t) => counted(t, changes))
  return {
    id,
    date,
    ...(profile.estimated ? { estimated: profile.estimated } : {}),
    level,
    view,
    line,
    pitch,
    snow,
    camera,
    method: manual ? 'manual' : report.playback ? 'seek' : 'auto',
    fps: manual ? 0 : report.fps,
    ...(!manual&&['heavy','dual','precision','pose2'].includes(report.model)?{model:report.model}:{}),
    start: round(report.start, 5),
    end: round(report.end, 5),
    readings: report.readings,
    total: report.records.length,
    trace: trace(report),
    feet: footEvidence(report),
    turns: chosen.map((t) => ({
      number: t.number,
      start: t.start,
      end: t.end,
      time: t.time,
      side: t.side,
      span: t.span,
      angle: t.angle,
      coverage: t.coverage,
      gap: t.gap,
      reviewed: t.state === 'check'
    }))
  }
}

// Left and right always describe the picture. Neither is an anatomical
// judgment. Intervals combine alternative boundaries and removing a turn.
// This is a sensitivity analysis, not an estimated probability of success.
const gap = (a, b) => (100 * Math.abs(a - b)) / Math.min(a, b)
// Sensitivity to omitting one measured duration, holding the other
// boundaries fixed. This diagnostic must never edit or rescore a saved run.
export function mostInfluential(day, metric = measure(day)) {
  if (metric.limit || !Number.isFinite(metric.gap)) return null
  let best = null
  for (const turn of day.turns) {
    const same = turn.side < 0 ? metric.left : metric.right
    const other = turn.side < 0 ? metric.right : metric.left
    const remaining = (same.n * same.mean - round(turn.end - turn.start)) / (same.n - 1)
    if (!(remaining > 0)) continue
    const without = gap(remaining, other.mean)
    const swing = round(Math.abs(without - metric.gap), 6)
    if (swing < 0.1 || (best && swing <= best.swing)) continue
    best = { turn, swing, without }
  }
  return best
}

export function measure(day) {
  const side = (sign) => {
    const list = day.turns.filter((t) => t.side === sign)
    const times = list.map((t) => round(t.end - t.start))
    const base = { n: times.length, mean: mean(times) }
    if (times.length < 2 || list.some((t) => !t.span)) return base
    const low = list.map((t) => t.span[0]),
      high = list.map((t) => t.span[1])
    const averageDropping = (xs, omit) => (xs.reduce((a, b) => a + b, 0) - omit) / (xs.length - 1)
    return {
      ...base,
      low: Math.min(...times, averageDropping(low, Math.max(...low))),
      high: Math.max(...times, averageDropping(high, Math.min(...high)))
    }
  }
  const left = side(-1),
    right = side(1)
  const times = day.turns.map((t) => round(t.end - t.start))
  const middle = median(times)
  const nearest = times.length < 3 ? null : median(times.map((x) => Math.abs(x - middle)))
  const rhythm = { typical: middle, variation: nearest == null ? null : round((100 * nearest) / middle, 1) }
  const basic = { left, right, ...rhythm, gap: null, longer: 0 }
  if (day.view === 'unknown') return { ...basic, limit: 'direction' }
  if (Math.min(left.n, right.n) < 2) return { ...basic, limit: 'count' }
  const pace = (left.mean + right.mean) / 2
  const present = { ...basic, pace, gap: gap(left.mean, right.mean) }
  if (!(left.low > 0 && right.low > 0)) return { ...present, limit: 'unstable' }
  const longer = left.low > right.high ? -1 : right.low > left.high ? 1 : 0
  const low = longer === 1 ? gap(left.high, right.low) : longer === -1 ? gap(left.low, right.high) : 0
  const high = Math.max(gap(left.low, right.high), gap(left.high, right.low))
  return { ...present, longer, low, high, limit: null }
}

export function limit(day, metric = measure(day)) {
  if (day.view === 'other') return 'view'
  if (day.method === 'seek') return 'seek'
  if (metric.limit) return metric.limit
  if (day.line === 'unknown') return 'size'
  if (day.line === 'mixed') return 'mixed'
  if (day.camera !== 'steady') return 'camera'
  if (day.pitch === 'unknown' || day.snow === 'unknown') return 'conditions'
  return null
}

export function previousRun(day, history, reference = null) {
  const same = history.find((d) => d.id === day.id)
  if (same) return { state: 'saved', previous: same }
  const earlier = history.filter((d) => d.date <= day.date)
  const match = history.find((d) => similar(day, d))
  if (match) return { state: 'duplicate', previous: match }
  const reason = limit(day)
  if (reason) return { state: reason }
  const previous = earlier.find(
    (d) => (!reference || reference === d.id) && !limit(d) && day.model===d.model && matchKeys.every((key) => day[key] === d[key])
  )
  if (reference && !previous)
    return { state: 'reference', previous: history.find((d) => d.id === reference) }
  if (!previous) return { state: earlier.length ? 'different' : 'baseline' }
  const before = measure(previous),
    now = measure(day)
  const paceGap = gap(before.pace, now.pace)
  // Decimal times such as 1.5 and 1.8 can yield 20.000000000000004%.
  // Preserve any old feedback-only link at this boundary. It had no consent
  // for a comparison. All newly offered comparisons use the same 20% limit.
  if (round(paceGap, 9) > 20 || (paceGap > 20 && day.follow === previous.id))
    return { state: 'pace', previous, before }
  return { state: 'confirm', previous, before }
}

// A gap shrinking is evidence about time, not a claim of better skiing.
// Do not compare two takes solely by date or silently reuse a prior answer.
export function coach(
  day,
  history,
  { confirmed = false, against = null, attempt = 'first', reference = null } = {}
) {
  const now = measure(day)
  const search = previousRun(day, history, reference)
  const { before } = search
  let state = search.state
  const visible = (d) => d.turns.length > 0 || !!(['general', 'wedge'].includes(d.level) && d.feet)
  // A practice journal can adapt to reported effort without attributing any
  // measured progress. Keep that link separate from a numeric comparison.
  const feedback =
    !['confirm', 'saved', 'duplicate', 'view', 'direction', 'baseline'].includes(state) && visible(day)
      ? history.find(
          (d) =>
            d.date <= day.date &&
            visible(d) &&
            d.level === day.level &&
            d.view === day.view &&
            d.line === day.line &&
            (reference ? d.id === reference : day.model===d.model && matchKeys.every((k) => day[k] === d[k]))
        )
      : null
  const previous = feedback || search.previous
  const agreed = !!previous && confirmed && against === previous.id
  const matched = state === 'confirm' && agreed
  const journal = !!feedback && agreed
  const answer = (matched || journal) && choices.attempt.includes(attempt) ? attempt : 'first'
  const linked = journal && answer !== 'first'
  let cue
  if (day.view === 'other') cue = 'frame'
  else if (['general', 'wedge'].includes(day.level) && day.feet && !day.turns.length) cue = 'width'
  else if (!day.turns.length) cue = day.readings >= 15 ? 'mark' : 'frame'
  else if (day.view === 'unknown') cue = 'mark'
  else if (day.line === 'mixed') cue = 'hold'
  else if (day.level === 'wedge') cue = 'link'
  else if (day.camera === 'moving' || now.limit === 'unstable' || day.method === 'seek') cue = 'mark'
  else if (now.longer) cue = 'even'
  else if (day.line === 'short') cue = 'shorten'
  else cue = 'hold'
  if (matched) state = now.high < before.low ? 'smaller' : now.low > before.high ? 'larger' : 'unclear'
  if (matched || linked) {
    if (answer === 'hard') cue = ['simplify', 'pause'].includes(previous.cue) ? 'pause' : 'simplify'
    else if (answer === 'skipped') {
      const needsTurns = ['even', 'review', 'retain', 'shorten'].includes(previous.cue)
      if ((!needsTurns || day.turns.length >= 2) && (previous.cue !== 'width' || day.feet))
        cue = previous.cue
    } else if (state === 'smaller') cue = 'retain'
    else if (state === 'larger') cue = 'simplify'
    else if (answer === 'worked') cue = day.level === 'wedge' ? 'link' : 'hold'
    else if (answer === 'tried' && day.turns.length >= 2)
      cue = previous.cue === 'review' ? 'hold' : 'review'
  }
  return {
    now,
    previous,
    before: matched || state === 'confirm' ? before : null,
    matched,
    feedback: !!feedback,
    journal,
    answer,
    state,
    cue,
    binding: matched ? previous.id : null,
    follow: linked ? previous.id : null,
    oldCue: matched || linked ? previous.cue : null
  }
}

export function stamp(day, advice) {
  const record = {
    ...day,
    cue: advice.cue,
    attempt: advice.answer,
    against: advice.binding,
    oldCue: advice.oldCue
  }
  if (advice.follow) record.follow = advice.follow
  else delete record.follow
  return record
}
