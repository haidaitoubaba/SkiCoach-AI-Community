import { clamp, median, range, round } from './math.js'
import { position } from './motion.js'

// A narrow field of view, foreshortening or a camera pan can change this
// ratio. It is a cue for finding two frames to compare, never a wedge angle.
export function bootGap(r, w, h) {
  if (!r?.p) return null
  const { p } = r
  if ([1, 2, 11, 12].some((i) => p[i][2] < 0.65)) return null
  const { size } = position(p, w, h)
  if (size < 28 || size < 0.052 * h || Math.abs(r.lean) > 50) return null
  const ratio = (Math.abs(p[11][0] - p[12][0]) * w) / size
  return ratio <= 1.25 ? round(ratio, 3) : null
}
export function footEvidence(report) {
  const { width, height, records, fps } = report
  const good = []
  for (const r of records) {
    const gap = bootGap(r, width, height)
    if (gap != null) good.push({ time: r.pts ?? r.t, value: gap })
  }
  if (good.length < 1.5 * fps) return null
  good.sort((a, b) => a.value - b.value)
  const q = (a) => good[Math.round(a * (good.length - 1))]
  return { count: good.length, narrow: q(0.25), typical: q(0.5), wide: q(0.75) }
}

export function manualTurns(times, firstSide) {
  if (![-1, 1].includes(firstSide)) return []
  return times.slice(1).map((end, i) => {
    const start = times[i],
      duration = round(end - start)
    return {
      number: i + 1,
      side: i % 2 ? -firstSide : firstSide,
      start,
      end,
      time: round((start + end) / 2),
      state: duration >= 0.5 && duration <= 12 ? 'timed' : 'duration',
      duration,
      angle: null,
      gap: 0,
      coverage: null,
      gaps: [],
      span: duration > 0.5 ? [round(duration - 0.4), round(duration + 0.4)] : null
    }
  })
}

export const counted = (t, overrides = {}) =>
  t.state === 'timed' ? overrides[t.number] !== false : t.state === 'check' && overrides[t.number] === true

export function example(turns, side) {
  const list = turns.filter((t) => t.side === side)
  if (!list.length) return null
  const mid = median(list.map((t) => t.duration))
  const delta = (t) => Math.abs(t.duration - mid)
  return list.sort((a, b) => delta(a) - delta(b) || a.gap - b.gap || a.start - b.start)[0]
}

export function moments(turns, feet, level) {
  const marks = []
  const add = (t) => {
    if (t != null && marks.every((q) => Math.abs(q - t) > 0.05)) marks.push(t)
  }
  if (level === 'wedge' || !turns.length) {
    add(feet?.narrow.time)
    add(feet?.wide.time)
  }
  for (const s of [-1, 1]) add(example(turns, s)?.time)
  return marks
}

export function trace(report) {
  if (!report?.readings) return []
  const { records, width, height } = report
  // Compact, dimensionless samples of apparent lean and screen position for
  // spotting re-encodes, trims and mirrors of an earlier recorded run.
  const n = Math.min(180, Math.floor((report.end - report.start) * 6))
  return range(n).map((i) => {
    const r = records[clamp(Math.round(((i + 0.5) * records.length) / n), 0, records.length - 1)]
    if (!r?.p) return null
    const point = position(r.p, width, height)
    return [
      round(r.lean, 1),
      round(100 * (point.origin[0] / width - 0.5), 1),
      round((100 * point.size) / height, 1)
    ]
  })
}

function aligned(short, long, step, offset) {
  const minimum = Math.max(
    18,
    Math.ceil(0.6 * Math.min(short.count, long.count)),
    Math.ceil(short.rows.length * 0.25)
  )
  let n = 0,
    sum = 0,
    varSum = 0,
    sq = 0,
    flipped = 0,
    pos = 0,
    mirrorPos = 0,
    size = 0
  for (let i = 0; i < short.rows.length; i++) {
    const a = short.rows[i],
      b = long.rows[Math.round(offset + i * step)]
    if (!a || !b) continue
    n++
    sum += a[0]
    varSum += a[0] * a[0]
    sq += (a[0] - b[0]) ** 2
    flipped += (a[0] + b[0]) ** 2
    pos += (a[1] - b[1]) ** 2
    mirrorPos += (a[1] + b[1]) ** 2
    size += (a[2] - b[2]) ** 2
    if (Math.min(sq, flipped) > short.count * 20) return false
  }
  if (n < minimum || varSum / n - (sum / n) ** 2 < 16) return false
  return size / n < 14 && ((sq / n < 19 && pos / n < 12) || (flipped / n < 19 && mirrorPos / n < 12))
}

export function similar(a, b) {
  if (a.id && a.id === b.id) return true
  if (!a.trace?.length || !b.trace?.length) return false
  const length = (d) => d.end - d.start
  if (length(a) > length(b)) [a, b] = [b, a]
  const shape = (d) => ({ rows: d.trace, count: d.trace.filter(Boolean).length })
  const short = shape(a),
    long = shape(b)
  if (Math.min(short.count, long.count) < 18) return false
  const w = short.rows.length - 1,
    h = long.rows.length - 1
  if (aligned(short, long, h / w, 0)) return true
  const extra = h * (1 - length(a) / length(b))
  if (extra < 0.5 || extra > 0.55 * h) return false
  for (let lag = 0; lag <= Math.ceil(extra); lag++) {
    if (aligned(short, long, (h - extra) / w, Math.min(extra, lag))) return true
  }
  return false
}

// Navigation hints only. Never turn these into marks or fill in missing
// samples. Both sides must already be visible in the continuous report.
export function changeHints(report) {
  const { turns, records, fps } = report
  const reach = Math.max(2, Math.round(fps * 0.3))
  const hints = []
  for (let i = 1; i < turns.length; i++) {
    const a = turns[i - 1],
      b = turns[i],
      k = b.a
    if (a.b !== k || a.side !== -b.side || a.end !== b.start) continue
    if (k < reach || k + reach >= records.length) continue
    const near = records.slice(k - reach, k + reach + 1)
    if (near.some((r) => !r.p || !Number.isFinite(r.lean))) continue
    if (near[0].lean * a.side <= 0 || near.at(-1).lean * b.side <= 0) continue
    hints.push(b.start)
  }
  return hints
}

// Excluded clusters are navigation targets, never extra turns. A second
// cluster may be a different person. Selecting it starts a separate review.
export function otherSections(report) {
  const parts = []
  const { records, fps } = report
  for (const [a, b] of report.chunks || []) {
    const rows = records.slice(a, b)
    const samples = rows.filter((r) => r.reason === 'separate')
    if (!samples.length || samples.length < 1.5 * fps || samples.length < rows.length * 0.55) continue
    const start = Math.max(report.start, samples[0].t)
    const end = Math.min(report.end, samples.at(-1).t + 1 / fps)
    if (end - start < 1.5 - 1e-5) continue
    parts.push({
      start: round(start, 5),
      end: round(end, 5),
      position: samples[Math.floor(samples.length / 2)].t
    })
  }
  return parts.sort((a, b) => b.end - b.start - (a.end - a.start) || a.start - b.start)
}

// A sudden change across the image may be a cut, a different skier,
// or a camera shake. It cannot by itself identify a person. Ask the
// viewer to check the original footage before interpreting the timing.
export function checkContinuity(report) {
  const { sceneChanges: changes, records, fps, start, end } = report
  if (!changes?.length || !report.readings) return null
  const width = Math.max(3, Math.round(fps * 0.4))
  const peaks = []
  for (let i = 2; i < changes.length - 2; i++) {
    const item = changes[i]
    if (!item || item[0] < 25 || item[1] < 0.5) continue
    const near = []
    for (let k = i - width; k <= i + width; k++) if (k !== i && changes[k]) near.push(changes[k][0])
    if (near.length < 4 || item[0] < median(near) * 2.2) continue
    const time = records[i].t
    const previous = peaks.at(-1)
    if (previous && time - previous.time < 0.3) {
      if (item[0] > previous.delta) peaks[peaks.length - 1] = { time, delta: item[0] }
    } else peaks.push({ time, delta: item[0] })
  }
  if (!peaks.length) return null
  const times = peaks.map((p) => p.time)
  const parts = []
  const edges = [start, ...times, end]
  for (let i = 1; i < edges.length; i++) {
    const a = i === 1 ? start : round(edges[i - 1] + 1 / fps, 5)
    const b = i === edges.length - 1 ? end : round(edges[i] - 1 / fps, 5)
    if (b - a >= 1.5 - 1e-5) parts.push({ start: a, end: b, position: round((a + b) / 2, 5) })
  }
  return { times, parts }
}
