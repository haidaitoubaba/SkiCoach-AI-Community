import { example } from './evidence.js'

// Compare only linked runs. Pick the same representative turns used by
// optional saved stills. These points are review targets, not 3D poses.
export function pairedMoments(older, newer) {
  if (
    !older ||
    !(newer.against || newer.follow) ||
    (newer.against || newer.follow) !== older.id ||
    older.view !== newer.view ||
    older.level !== newer.level ||
    older.line !== newer.line ||
    older.method !== newer.method
  )
    return []
  const days = [older, newer]
  const selected = []
  if (newer.level === 'wedge' && days.every((day) => day.feet)) {
    for (const key of ['narrow', 'wide']) {
      selected.push({ key, points: days.map((day) => day.feet[key]) })
    }
  }
  for (const side of [-1, 1]) {
    const points = days.map((day) =>
      example(
        day.turns.map((t) => ({
          ...t,
          duration: Math.round((t.end - t.start) * 1000) / 1000
        })),
        side
      )
    )
    if (points.every(Boolean)) selected.push({ key: side < 0 ? 'left' : 'right', side, points })
  }
  return selected
}

export function targetTimes(pair, percent = null) {
  if (!pair.side || percent === null) return pair.points.map((point) => point.time)
  if (!Number.isFinite(percent) || percent < 0 || percent > 100) throw RangeError('Unknown turn position')
  return pair.points.map((t) => t.start + (percent / 100) * (t.end - t.start))
}
