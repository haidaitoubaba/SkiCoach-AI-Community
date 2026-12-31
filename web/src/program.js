import { compact, study, summarize, visualTimeline, stableOnly } from './kinematics.js'
import { median, range } from './math.js'

// Evidence guides attention. Pose amplitudes are not technique scores.
// Require 3 timed samples per side, disjoint ranges, and a sensitivity
// margin before highlighting a repeated difference. A cue to compare only.
export function angleFocus(day, peaks) {
  if (
    !peaks?.length ||
    day.method !== 'auto' ||
    day.view === 'unknown' ||
    day.line === 'mixed' ||
    day.camera === 'moving' ||
    day.level === 'wedge'
  )
    return null
  for (const k of ['body', 'break']) {
    const s = summarize(peaks, stableOnly(day), k)
    if (s.left.n < 3 || s.right.n < 3) continue
    const separation = Math.max(s.left.range[0] - s.right.range[1], s.right.range[0] - s.left.range[1])
    if (separation >= (k === 'body' ? 5 : 8)) return { key: k, ...s }
  }
  return null
}
export function spotlight(day, advice, peaks) {
  const stable = stableOnly(day)
  const turns = stable.length ? stable : day.turns
  const longer = advice.now?.longer
  const pairs = turns.filter((t) => !longer || t.side === longer)
  const target = median(pairs.map((t) => t.end - t.start))
  const typical = (set, m) =>
    set.slice().sort((a, b) => Math.abs(a.end - a.start - m) - Math.abs(b.end - b.start - m))[0]
  const primary = typical(pairs, target)
  const other = turns.filter((t) => t.side !== primary?.side)
  const secondary = typical(other, median(other.map((t) => t.end - t.start)))
  return { primary, secondary, signal: angleFocus(day, peaks) }
}
export const defaults = () => Array(6).fill(null)
export function progressOf(day, advice, peaks) {
  const prev =
    (advice.matched || advice.follow) && advice.previous?.level === day.level ? advice.previous : null
  const inherit = prev?.practice?.some(Boolean) && !prev.practice.every((a) => a?.[0] === 'done')
  const practice = day.practice || (inherit ? prev.practice.slice() : defaults())
  let priority = 0
  if (day.level === 'wedge') priority = advice.cue === 'width' ? 1 : day.turns.length >= 2 ? 3 : 0
  else if (['simplify', 'pause', 'frame', 'mark'].includes(advice.cue)) priority = 0
  else if (advice.state === 'smaller' || advice.cue === 'retain') priority = 5
  else if (advice.now?.longer || advice.cue === 'even') priority = 3
  else if (angleFocus(day, peaks)?.key === 'break') priority = 1
  else if (day.line === 'short' && day.level === 'expert') priority = 4
  const order = inherit && prev.course ? prev.course : range(6)
  const keep = order.filter((id) => practice[id])
  const rest = order.filter((id) => !practice[id])
  if (rest.includes(priority)) rest.splice(0, 0, ...rest.splice(rest.indexOf(priority), 1))
  const course = day.course || [...keep, ...rest]
  const done = course.filter((id) => practice[id]?.[0] === 'done').length
  const next = course.find((id) => practice[id]?.[0] !== 'done')
  const easier = practice[next]?.[0] === 'hard' || advice.answer === 'hard' || advice.state === 'larger'
  return { practice, course, done, next, easier }
}
export function programRecord(day, advice, report, chosen, draft) {
  const peaks = day.method === 'manual' ? undefined : compact(chosen, study(report, day.level).frames)
  const centers =
    day.method === 'manual' && report.readings
      ? compact(visualTimeline(report, day).turns, study(report, day.level).frames)
      : undefined
  const { course, practice } = progressOf({ ...day, ...draft }, advice, peaks)
  return {
    ...day,
    ...(peaks ? { peaks } : {}),
    ...(centers ? { centers } : {}),
    ...(draft?.poles?.length ? { poles: draft.poles } : {}),
    course,
    practice
  }
}
// The season JSON stores compact numerical summaries. Coordinates remain
// in the local evidence store, never copied into portable backups.
export function localSeries(report) {
  const { width, height, records, start, end, turns, readings, fps, playback } = report
  return {
    width,
    height,
    start,
    end,
    turns,
    readings,
    fps,
    sourceRate:report.sourceRate,requestedFps:report.requestedFps,model:report.model, cross:report.cross, rechecked:report.rechecked,
    playback: !!playback,
    byHand: !!report.byHand,
    records: records.map(({ t, pts, lean, p, reason, cropBefore }) => (p ? { t, pts, lean, p, ...(cropBefore?{cropBefore}:{}) } : { t, pts, reason }))
  }
}
