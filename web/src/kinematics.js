import { center, clamp, distance, median, projection, round } from './math.js'

// Each angle is a projection in the decoded picture. Signed inclinations
// look UP from the lower point. Screen sides follow the ankles on THIS frame.
export const basics = [
  'body',
  'trunk',
  'lower',
  'shoulder',
  'break',
  'kneeL',
  'kneeR',
  'hipL',
  'hipR',
  'shinL',
  'shinR',
  'inwardL',
  'inwardR',
  'lengthGap',
  'outsideGap'
]
export const alignment = [
  'hipHeight',
  'reachRatio',
  'hipLine',
  'rollDifference',
  'convergence',
  'ankleSpan',
  'kneeSpan',
  'outerShin',
  'innerShin',
  'shinMean',
  'innerKnee',
  'outerKnee',
  'kneeDifference',
  'innerHip',
  'outerHip',
  'wristDrop'
]
export const channels = [...basics, ...alignment]
export const asPercent = (k) =>
  ['outsideGap', 'lengthGap', 'hipHeight', 'reachRatio', 'ankleSpan', 'kneeSpan', 'wristDrop'].includes(k)
export const inferred = (k) =>
  [
    'outsideGap',
    'outerShin',
    'innerShin',
    'shinMean',
    'innerKnee',
    'outerKnee',
    'kneeDifference',
    'innerHip',
    'outerHip',
    'wristDrop'
  ].includes(k)
export function plausible(k, v, level) {
  if (v === null) return true
  if (!Number.isFinite(v) || Math.round(v * 10) / 10 !== v || (inferred(k) && ['wedge', 'general'].includes(level))) return false
  if (/^(?:knee[LR]|hip[LR]|innerKnee|outerKnee|innerHip|outerHip)$/.test(k)) return v >= 0 && v <= 180
  if (k === 'break') return Math.abs(v) <= 360
  if (k === 'reachRatio') return v >= 0 && v <= 100
  if (k === 'hipHeight') return Math.abs(v) <= 100
  if (['ankleSpan', 'kneeSpan'].includes(k)) return v >= 0 && v <= 250
  if (k === 'lengthGap' || k === 'outsideGap' || k === 'wristDrop') return Math.abs(v) <= 200
  return Math.abs(v) <= 180
}
export const degrees = (n) => (Number.isFinite(n) ? round(n, 1) : null)
const dotAngle = (a, b, c) =>
  degrees(
    (Math.acos(
      clamp(
        ((a[0] - b[0]) * (c[0] - b[0]) + (a[1] - b[1]) * (c[1] - b[1])) / (distance(a, b) * distance(c, b)),
        -1,
        1
      )
    ) *
      180) /
      Math.PI
  )
const blank = () => Object.fromEntries(channels.map((k) => [k, null]))
const pointOK = (a, min) =>
  a && a.every(Number.isFinite) && a[2] >= min && a[0] >= 0 && a[0] <= 1 && a[1] >= 0 && a[1] <= 1
export function projected(row, width, height, level = 'parallel') {
  const v = blank()
  const p = row?.p
  if (!p || p.length !== 13 || !Number.isFinite(row.lean) || !width || !height)
    return { ...v, why: row?.reason || 'lost' }
  const q = p.map((a) => [a[0] * width, a[1] * height])
  const reliable = (...ids) => ids.every((j) => pointOK(p[j], 0.55))
  const a = center(q[1], q[2]),
    b = center(q[7], q[8]),
    c = center(q[11], q[12])
  const size = distance(a, c)
  const min = Math.max(4, size * 0.075)
  if (size < 26 || !reliable(1, 2, 11, 12)) return { ...v, why: size < 26 ? 'small' : 'weak' }
  v.body = degrees(projection(a, c))
  const hips = reliable(7, 8)
  if (hips && distance(a, b) > min && distance(b, c) > min) {
    v.trunk = degrees(projection(a, b))
    v.lower = degrees(projection(b, c))
    v.break = degrees(v.lower - v.trunk)
  }
  const shoulders = [q[1], q[2]].sort((l, r) => l[0] - r[0])
  if (shoulders[1][0] - shoulders[0][0] > min)
    v.shoulder = degrees(
      (Math.atan2(shoulders[1][1] - shoulders[0][1], shoulders[1][0] - shoulders[0][0]) * 180) / Math.PI
    )
  const idx = q[11][0] < q[12][0] ? [0, 1] : [1, 0]
  if (size < 42 || Math.abs(q[11][0] - q[12][0]) < min) return { ...v, why: size < 42 ? 'small' : 'overlap' }
  const lengths = []
  for (const [i, j] of idx.entries()) {
    const side = i ? 'R' : 'L',
      s = 1 + j,
      h = 7 + j,
      k = 9 + j,
      t = 11 + j
    if (!reliable(k, t) || distance(q[k], q[t]) < min || q[k][1] >= q[t][1]) continue
    v['shin' + side] = degrees(projection(q[k], q[t]))
    v['inward' + side] = (i ? -1 : 1) * v['shin' + side]
    if (!reliable(h) || distance(q[h], q[k]) < min || distance(q[h], q[t]) < min * 2) continue
    v['knee' + side] = dotAngle(q[h], q[k], q[t])
    if (reliable(s) && distance(q[s], q[h]) > min) v['hip' + side] = dotAngle(q[s], q[h], q[k])
    lengths[i] = distance(q[h], q[t])
  }
  if (lengths[0] && lengths[1]) {
    const legPath = [0, 1].map((j) => distance(q[7 + j], q[9 + j]) + distance(q[9 + j], q[11 + j]))
    const length = (legPath[0] + legPath[1]) / 2
    if (length >= 25) {
      v.hipHeight = degrees((100 * (c[1] - b[1])) / length)
      v.reachRatio = degrees((100 * distance(b, c)) / length)
    }
    const [l, r] = idx
    const hipX = q[7 + r][0] - q[7 + l][0]
    if (hipX > Math.max(5, 0.07 * length)) {
      v.hipLine = degrees((Math.atan2(q[7 + r][1] - q[7 + l][1], hipX) * 180) / Math.PI)
      if (v.shoulder != null && Math.abs(v.shoulder) < 45 && Math.abs(v.hipLine) < 45)
        v.rollDifference = degrees(v.shoulder - v.hipLine)
    }
    const shinX = q[9][0] + q[10][0] - q[11][0] - q[12][0]
    const shinY = q[9][1] + q[10][1] - q[11][1] - q[12][1]
    const norm = Math.hypot(shinX, shinY)
    const gap = (j) =>
      (100 * ((q[j + r][0] - q[j + l][0]) * -shinY + (q[j + r][1] - q[j + l][1]) * shinX)) / (norm * length)
    const boots = gap(11),
      knees = gap(9)
    if (
      length < 25 ||
      hipX <= 0 ||
      norm < 0.42 * length ||
      boots < 10 ||
      knees < 4.5 ||
      boots > 250 ||
      knees > 250 ||
      q[9 + l][0] >= q[9 + r][0] ||
      Math.min(...lengths) < 0.45 * length
    )
      return { ...v, why: 'partial' }
    v.convergence = degrees(v.shinL - v.shinR)
    v.ankleSpan = degrees(boots)
    v.kneeSpan = degrees(knees)

    v.lengthGap = degrees((200 * (lengths[0] - lengths[1])) / (lengths[0] + lengths[1]))
    // Hypothesis only. Do not infer an outer leg in a wedge or near neutral.
    if (!['wedge', 'general'].includes(level) && Math.abs(v.body) >= 10 && v.lower * v.body > 0) {
      const side = Math.sign(v.body)
      const inside = side > 0 ? 'R' : 'L',
        outside = side > 0 ? 'L' : 'R'
      v.outsideGap = side * v.lengthGap
      v.outerShin = side * v['shin' + outside]
      v.innerShin = side * v['shin' + inside]
      v.shinMean = degrees((v.outerShin + v.innerShin) / 2)
      for (const k of ['Knee', 'Hip']) {
        v['inner' + k] = v[k.toLowerCase() + inside]
        v['outer' + k] = v[k.toLowerCase() + outside]
      }
      v.kneeDifference = degrees(v.outerKnee - v.innerKnee)
      if (reliable(5, 6) && q[5 + l][0] + 0.15 * size < q[5 + r][0]) {
        const drop = (100 * side * (q[5 + r][1] - q[5 + l][1])) / size
        if (Math.abs(drop) <= 200) v.wristDrop = degrees(drop)
      }
    }
  }
  return { ...v, why: channels.slice(0, 14).some((k) => v[k] === null) ? 'partial' : null }
}

export function phaseIndex(turn, fraction) {
  const { a, peak, b } = turn
  const u = clamp(fraction, 0, 1)
  return Math.round(u <= 0.5 ? a + (peak - a) * 2 * u : peak + (b - 1 - peak) * (2 * u - 1))
}
export const stages = [0, 0.25, 0.5, 0.75, 1]
export const timeOf = (row) => row.pts ?? row.t
export function nearestIndex(rows, time) {
  let l = 0,
    r = rows.length - 1
  if (r < 0) return -1
  while (l < r) {
    const m = (l + r) >> 1
    if (timeOf(rows[m]) < time) l = m + 1
    else r = m
  }
  return l && Math.abs(time - timeOf(rows[l - 1])) < Math.abs(time - timeOf(rows[l])) ? l - 1 : l
}
const cache = new WeakMap()
export function study(report, level) {
  if (cache.get(report)?.level === level && cache.has(report)) return cache.get(report)
  const frames = report.records.map((row) => projected(row, report.width, report.height, level))
  const result = { level, frames, readable: frames.filter((v) => v.body != null).length }
  cache.set(report, result)
  return result
}
export const compact = (turns, frames) =>
  turns.map((t) => [t.number, ...channels.map((k) => frames[t.peak]?.[k] ?? null)])
export function summarize(rows, turns, key) {
  const dim = channels.indexOf(key) + 1
  const stats = (side) => {
    const readings = rows.filter(
      (r) => turns.some((t) => t.number === r[0] && t.side === side) && Number.isFinite(r[dim])
    )
    const xs = readings.map((r) =>
      ['body', 'lower', 'trunk', 'break', 'shoulder'].includes(key) ? Math.abs(r[dim]) : r[dim]
    )
    return {
      n: xs.length,
      value: degrees(median(xs)),
      range: xs.length ? [Math.min(...xs), Math.max(...xs)] : null
    }
  }
  const left = stats(-1),
    right = stats(1)
  const delta = left.n >= 2 && right.n >= 2 ? degrees(left.value - right.value) : null
  return { left, right, delta }
}
export function preciseCSV(report, level, included) {
  const { frames } = study(report, level)
  const header = [
    'sample_s',
    'video_s',
    'turn',
    'included',
    'screen_lean',
    report.byHand ? 'midpoint_sample' : 'peak_sample',
    'status',
    'reason',
    'detail_quality',
    ...channels.map((x) => x + (asPercent(x) ? '_pct' : '_deg'))
  ]
  const data = report.records.map((row, i) => {
    const t = report.turns.find((t) => i >= t.a && i < t.b)
    const v = frames[i]
    return [
      row.t,
      row.pts ?? '',
      t?.number ?? '',
      t ? Number(included.includes(t.number)) : '',
      t ? (t.side < 0 ? 'left' : 'right') : '',
      t ? Number(i === t.peak) : '',
      t?.state ?? '',
      row.reason ?? '',
      v.why ?? 'ok',
      ...channels.map((k) => v[k])
    ]
  })
  return [header, ...data].map((r) => r.join(',')).join('\r\n') + '\r\n'
}

// Deliberate two/three point readings. Coordinates have a single pixel scale.
// A short segment amplifies a one-pixel movement, so reject coincident taps.
export function handAngle(points, axis = false) {
  if (points.length !== (axis ? 2 : 3) || points.some((p) => p.length !== 2 || !p.every(Number.isFinite)))
    return null
  if (distance(points[0], points[1]) < 12 || (!axis && distance(points[1], points[2]) < 12)) return null
  if (!axis) return dotAngle(...points)
  const [[x, y], [u, v]] = points
  return degrees((Math.atan2(Math.abs(v - y), Math.abs(u - x)) * 180) / Math.PI)
}
export function phaseStats(report, turn, frames) {
  const indexes = stages.map((f) => phaseIndex(turn, f))
  const left = (idx) => (idx === 0 ? turn.a : Math.floor((indexes[idx] + indexes[idx - 1]) / 2) + 1)
  return indexes.map((index, j) => {
    const start = left(j),
      end = j === 4 ? turn.b : left(j + 1)
    const block = frames.slice(start, end)
    const paired = block.filter((v) => v.lower != null && v.trunk != null)
    const enough = paired.length >= 2 && paired.length >= block.length * 0.6
    const dim = (k) => (enough ? degrees(median(paired.map((v) => v[k]))) : null)
    const wrist = []
    if (j === 2 && turn.state === 'timed') {
      for (const r of report.records.slice(start, end)) {
        if (!r.p || ![1, 2, 5, 6, 11, 12].every((i) => pointOK(r.p[i], 0.75)) || r.lean * turn.side < 10)
          continue
        const [l, q] = [r.p[5], r.p[6]].sort((a, b) => a[0] - b[0])
        const delta = center(r.p[11], r.p[12])[1] - center(r.p[1], r.p[2])[1]
        if (delta > 0.08 && (q[0] - l[0]) * report.width > delta * report.height * 0.2)
          wrist.push(((q[1] - l[1]) / delta) * turn.side)
      }
    }
    return {
      index,
      start,
      end,
      valid: paired.length,
      total: block.length,
      lower: dim('lower'),
      trunk: dim('trunk'),
      gap: dim('break'),
      hand:
        wrist.length >= 3 &&
        wrist.length >= 0.65 * block.length &&
        wrist.filter((x) => x > 0.14).length >= 0.75 * wrist.length
    }
  })
}

// The user supplies a directed visible ski axis (tail to tip). Never infer
// forward from body tilt or feet. Positive offsets lie toward that tip.
export function foreAft(row, report, points) {
  if (
    !row?.p ||
    handAngle(points, true) == null ||
    ![1, 2, 7, 8, 9, 10, 11, 12].every((i) => pointOK(row.p[i], 0.55))
  )
    return null
  const p = row.p.map(([x, y]) => [report.width * x, report.height * y])
  const length =
    [0, 1].reduce((s, j) => s + distance(p[7 + j], p[9 + j]) + distance(p[9 + j], p[11 + j]), 0) / 2
  const [[x, y], [u, v]] = points,
    n = distance(...points)
  if (length < 25 || n < 30) return null
  const [a, b] = center(p[11], p[12])
  const along = (k) => {
    const [h, t] = center(p[k], p[k + 1])
    return degrees((100 * ((h - a) * (u - x) + (t - b) * (v - y))) / (n * length))
  }
  return { hip: along(7), knee: along(9), shoulder: along(1) }
}

// Align each pair of phases once, at the sparser sequence's resolution.
// No interpolated values, borrowing from another phase or double-counting
// a single convenient sample when one clip is substantially slower.
export function commonPhase(first, second, frames, other, phase, k, legacy = false) {
  if (!first || !second || first.side !== second.side || !stages.includes(phase)) return null
  const j = stages.indexOf(phase)
  const interval = (t) => {
    const middle = (x) => Math.floor((phaseIndex(t, stages[x]) + phaseIndex(t, stages[x + 1])) / 2) + 1
    return [j === 0 ? t.a : middle(j - 1), j === 4 ? t.b : middle(j)]
  }
  const [a, b] = interval(first),
    [c, d] = interval(second)
  const total = legacy && b>a && d>c ? 20 : Math.min(b - a, d - c)
  const pairs = []
  for (let i = 0; i < total; i++) {
    const f = (i + 0.5) / total
    const m = a + Math.floor(f * (b - a)),
      n = c + Math.floor(f * (d - c))
    const left = frames[m]?.[k],
      right = other[n]?.[k]
    if (Number.isFinite(left) && Number.isFinite(right)) pairs.push({ m, n, left, right })
  }
  const enough = legacy ? pairs.length>=5 && ['m','n'].every(k=>new Set(pairs.map(p=>p[k])).size>=4) :
    total >= 2 && pairs.length / total >= 0.7
  return {
    total,
    count: pairs.length,
    enough,
    pairs,
    left: enough ? degrees(median(pairs.map((p) => p.left))) : null,
    right: enough ? degrees(median(pairs.map((p) => p.right))) : null,
    delta: enough ? degrees(median(pairs.map((p) => p.left - p.right))) : null
  }
}

// Hand timing is independent of pose. If the skier analysed first and then
// marked changes, retain the actual samples. The middle is a clock midpoint,
// never an imputed tilt peak. Do not fabricate a series for timing-only runs.
export function visualTimeline(report, day) {
  if (day.method !== 'manual' || !report?.records?.length || report.byHand) return report
  const rows = report.records
  const turns = day.turns.map((t) => {
    const a = clamp(Math.ceil((t.start - report.start) * report.fps - 1e-4), 0, rows.length - 1)
    const b = clamp(Math.ceil((t.end - report.start) * report.fps - 1e-4), a + 1, rows.length)
    const peak = clamp(nearestIndex(rows, t.time), a, b - 1)
    const visible = rows.slice(a, b).filter((r) => r.p).length
    return {
      ...t,
      a,
      b,
      peak,
      time: timeOf(rows[peak]),
      duration: round(t.end - t.start),
      state: 'manual',
      coverage: Math.floor((100 * visible) / (b - a))
    }
  })
  return { ...report, byHand: true, turns }
}
export const stableOnly = (day) => (day.method === 'manual' ? day.turns : day.turns.filter((t) => t.span))

// Prefer two different, well-supported turns over the first detected event.
// Scoring here only ranks frame availability. It never ranks the skier.
export const overlap = (a, b) => Math.max(a.start, b.start) < Math.min(a.end, b.end) - 0.001
export function selectPair(turns, frames, sameFile = false) {
  const usable = (j, t) => frames[j][t.peak]?.body != null
  const first = (j) => turns[j].find((t) => t.span && usable(j, t)) ?? turns[j][0]
  let best = [first(0), first(1)],
    priority = -1
  for (const a of turns[0])
    for (const b of turns[1]) {
      if (sameFile && overlap(a, b)) continue
      const supported = a.span && b.span
      const clear = usable(0, a) && usable(1, b)
      const match = a.side === b.side
      const score = (supported ? 8 : 0) + (match ? 4 : 0) + (clear ? 2 : 0) + (a.span || b.span ? 1 : 0)
      if (score > priority) {
        priority = score
        best = [a, b]
      }
      if (score === 15) return best
    }
  return best
}
