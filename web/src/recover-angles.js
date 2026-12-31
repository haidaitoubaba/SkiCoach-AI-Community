import { study, compact, nearestIndex, timeOf, visualTimeline } from './kinematics.js'
import { clamp } from './math.js'
import { localSeries } from './program.js'

// Upgrade a saved review, never count a second run. Use the previous
// boundaries and observation times, even when a decoder splits differently.
// File matching alone cannot establish which person was tracked.
export function canRecover(previous, run) {
  if (
    !previous || previous.model!==run?.model ||
    previous.peaks ||
    previous.centers ||
    !previous.readings ||
    !run?.readings ||
    !run.id ||
    !previous.trace?.length
  )
    return false
  if (
    !['id', 'line', 'level', 'view'].every((k) => previous[k] === run[k]) ||
    Math.abs(previous.start - run.start) > 0.0001 ||
    Math.abs(previous.end - run.end) > 0.0001
  )
    return false
  let seen = 0,
    matches = 0
  previous.trace.forEach((p, i) => {
    if (!p) return
    seen++
    const current = run.trace[Math.floor(((i + 0.5) * run.trace.length) / previous.trace.length)]
    if (
      current &&
      Math.abs(current[0] - p[0]) <= 8 &&
      Math.abs(current[1] - p[1]) <= 4 &&
      Math.abs(current[2] - p[2]) <= 8
    )
      matches++
  })
  return seen >= 4 && matches >= 0.8 * seen
}

export function recoverAngles(previous, run, report) {
  if (!canRecover(previous, run) || !report?.records?.length) return null
  const rows = report.records
  const manual = previous.method === 'manual'
  const timeline = manual
    ? visualTimeline(report, previous)
    : {
        ...report,
        turns: previous.turns.map((t) => {
          const a = clamp(Math.ceil((t.start - report.start) * report.fps - 0.0001), 0, rows.length - 1)
          const b = clamp(Math.ceil((t.end - report.start) * report.fps - 0.0001), a + 1, rows.length)
          const peak = clamp(nearestIndex(rows, t.time), a, b - 1)
          return {
            ...t,
            a,
            b,
            peak,
            time: timeOf(rows[peak]),
            duration: t.end - t.start,
            state: t.reviewed ? 'check' : 'timed'
          }
        })
      }
  const { frames, readable } = study(timeline, previous.level)
  if (!readable) return null
  // Reject shifted peak clocks and swaps at a previously timed peak.
  for (const [j, t] of timeline.turns.entries()) {
    const before = previous.turns[j],
      row = rows[t.peak]
    if (Math.abs(timeOf(row) - before.time) > 0.16) return null
    if (!manual && row.p && Number.isFinite(row.lean) && row.lean * t.side < 0) return null
  }
  const field = manual ? 'centers' : 'peaks'
  return { day: { ...previous, [field]: compact(timeline.turns, frames) }, series: localSeries(timeline) }
}
