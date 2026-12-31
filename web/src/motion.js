import { center, clamp, distance, pairs, range, round, spans, maxGap } from './math.js'

// Measurements are 2-D apparent angles in the camera frame, not edge angles.
// Samples carry either a measurement or a reason for abstaining, never a
// predicted angle. Missing samples may split a turn even when it looks smooth.
export function position(p, w, h) {
  const pixels = (j) => [p[j][0] * w, p[j][1] * h]
  const top = center(pixels(1), pixels(2)),
    boots = center(pixels(11), pixels(12))
  const origin = center(top, boots)
  return { origin, top, boots, size: distance(top, boots) }
}
const valid = (r) => Number.isFinite(r?.lean)
function reject(r, reason) {
  delete r.lean
  delete r.p
  r.reason = reason
}
export function clean(data) {
  const { records: rs, fps, width: w, height: h } = data
  const boxes = rs.map((r) => (r.p ? position(r.p, w, h) : null))
  const indices = range(rs.length).filter((i) => boxes[i] && valid(rs[i]))
  const dt = (i, j) => (j - i) / fps
  // Discard a lone excursion between agreeing neighbours, not a sustained
  // change in direction. Missing readings stay visible on the timeline.
  const remove = []
  for (let k = 1; k < indices.length - 1; k++) {
    const a = indices[k - 1],
      i = indices[k],
      b = indices[k + 1]
    if (dt(a, b) > 0.36) continue
    const l = rs[a].lean,
      r = rs[b].lean,
      angle = rs[i].lean
    const jump = Math.abs(angle - (l + r) / 2) > Math.max(15, Math.abs(l - r) * 1.6)
    const drift =
      distance(boxes[i].origin, center(boxes[a].origin, boxes[b].origin)) >
      (0.43 * (boxes[a].size + boxes[b].size)) / 2
    if (jump || drift) remove.push(i)
  }
  for (const i of remove) reject(rs[i], 'jump')
  // Very short sightings do not verify the identity of the skier.
  let cluster = []
  const flush = () => {
    if (cluster.length < Math.max(3, Math.ceil(0.25 * fps))) for (const i of cluster) reject(rs[i], 'brief')
    cluster = []
  }
  for (const i of indices) {
    if (!valid(rs[i])) continue
    if (cluster.length && dt(cluster.at(-1), i) > 0.26) flush()
    cluster.push(i)
  }
  flush()
  const remaining = indices.filter((i) => valid(rs[i]))
  const cuts = []
  for (const [i, j] of pairs(remaining)) {
    const a = boxes[i],
      b = boxes[j],
      seconds = dt(i, j)
    const relative = distance(a.origin, b.origin) / Math.max(a.size, b.size)
    const scale = Math.abs(Math.log(a.size / b.size))
    if (
      seconds > 0.75 ||
      relative > Math.min(1.6, 0.68 + 2.7 * seconds) ||
      scale > Math.min(0.97, 0.76 + 0.5 * seconds)
    )
      cuts.push([i, j])
  }
  if (!remaining.length) return []
  const chunks = []
  let current = remaining[0]
  for (const [i, j] of cuts) {
    chunks.push([current, i + 1])
    current = j
  }
  chunks.push([current, remaining.at(-1) + 1])
  // Every chunk belongs to the person chosen in the guide pass. A loss
  // between chunks stays empty. It no longer discards the rest of the run.
  return chunks
}

// Gaussian smoothing only at observed samples. Never use a zero or a pose
// from a rejected sample as input to either the border or the peak.
function smooth(records, fps) {
  const radius = Math.max(1, Math.round(0.2 * fps))
  return records.map((r, i) => {
    if (!valid(r)) return null
    let sum = 0,
      weight = 0
    for (let k = -radius; k <= radius; k++) {
      const p = records[i + k]
      if (!valid(p)) continue
      const d = Math.exp(-0.5 * (k / (0.087 * fps)) ** 2)
      sum += p.lean * d
      weight += d
    }
    return sum / weight
  })
}
// A hand-held or following camera is rarely level, and a slope seen at an
// angle tilts everyone on it. Both shift the whole lean curve to one side,
// slowly. The midline between each swing to one side and the next swing to
// the other follows that shift, so turns are split where the lean crosses
// the midline, not where it crosses the picture's vertical. A real,
// constant difference between left and right turns is removed with it and
// cannot be measured from one uncalibrated camera.
export function midline(lean) {
  const seen = range(lean.length).filter((i) => lean[i] != null)
  if (seen.length < 3) return lean.map(() => 0)
  const swing = 6
  const tops = []
  let high = seen[0],
    low = seen[0],
    way = 0
  for (const i of seen) {
    if (lean[i] > lean[high]) high = i
    if (lean[i] < lean[low]) low = i
    if (way >= 0 && lean[high] - lean[i] >= swing) {
      tops.push(high)
      way = -1
      low = i
    } else if (way <= 0 && lean[i] - lean[low] >= swing) {
      tops.push(low)
      way = 1
      high = i
    }
  }
  if (tops.length < 3) return lean.map(() => 0)
  const mids = pairs(tops).map(([a, b]) => [(a + b) / 2, clamp((lean[a] + lean[b]) / 2, -25, 25)])
  // Average neighbouring midpoints so one uneven turn does not bend the line.
  const calm = mids.map(([at], k) => [at, (mids[Math.max(0, k - 1)][1] + 2 * mids[k][1] + mids[Math.min(mids.length - 1, k + 1)][1]) / 4])
  let k = 0
  return lean.map((_, i) => {
    while (k + 1 < calm.length && calm[k + 1][0] <= i) k++
    const [a, va] = calm[k],
      next = calm[k + 1]
    if (i <= a || !next) return va
    return va + ((next[1] - va) * (i - a)) / (next[0] - a)
  })
}
function dividers(lean, fps) {
  const runs = []
  let group = []
  const end = () => {
    if (group.length >= Math.max(2, Math.round(0.18 * fps))) {
      const start = group[0],
        stop = group.at(-1)
      const same = runs.at(-1)
      const strong = group.filter((i) => Math.abs(lean[i]) >= 4).length
      if (same && Math.sign(lean[same.start]) === Math.sign(lean[start])) {
        same.stop = stop
        same.strong += strong
      } else runs.push({ start, stop, strong })
    }
    group = []
  }
  for (let i = 0; i < lean.length; i++) {
    const a = lean[i]
    if (a == null || Math.abs(a) < 2) continue
    if (group.length && Math.sign(a) !== Math.sign(lean[group[0]])) end()
    group.push(i)
  }
  end()
  return pairs(runs).map(([l, r]) => {
    const left = l.stop,
      right = r.start
    const section = lean.slice(left, right + 1)
    const seen = range(section.length)
      .filter((j) => section[j] != null)
      .map((j) => left + j)
    const crossings = pairs(seen).filter(([i, j]) => Math.sign(lean[i]) !== Math.sign(lean[j]))
    const [a, b] = crossings[Math.floor(crossings.length / 2)]
    const k = Math.abs(lean[a]) <= Math.abs(lean[b]) ? a : b
    const gap = maxGap(spans(section, (v) => v == null))
    // A basic parallel skier glides across the hill between turns, so up
    // to 1.5 s between -2 and +2 still counts as one change of direction.
    const reliable =
      right - left <= 1.5 * fps && gap / fps < 0.15 && Math.min(l.strong, r.strong) >= Math.max(2, 0.18 * fps)
    return { k, reliable }
  })
}

function inspect(rows, lean, from, to, fps, number) {
  const a = from.k,
    b = to.k
  const samples = range(b - a)
    .map((i) => a + i)
    .filter((i) => lean[i] != null)
  if (samples.length < 2) return null
  const gaps = spans(lean.slice(a, b), (a) => a == null).map(([l, r]) => [l + a, r + a])
  const gap = maxGap(gaps)
  const peak = samples.reduce((best, i) => (Math.abs(lean[i]) > Math.abs(lean[best]) ? i : best))
  const side = Math.sign(lean[peak])
  const angle = Math.abs(lean[peak])
  const support = samples.filter((i) => side * lean[i] >= 6).length
  const same = samples.filter((i) => side * lean[i] > 0).length / samples.length
  if (angle < 9 || support / fps < 0.23) return null
  const coverage = samples.length / (b - a)
  let state = 'timed'
  if (from.edge || to.edge) state = 'partial'
  else if (!from.reliable || !to.reliable) state = 'transition'
  else if (b - a < (fps >= 15 ? 8 * fps / 15 : 0.8 * fps) || b - a > 12 * fps) state = 'duration'
  else if (angle < 12 || support / fps < 0.32) state = 'shallow'
  else if (coverage < 0.8 || gap / fps > 0.5 || gap / (b - a) > 0.16) state = 'missing'
  else if (Math.min(peak - a, b - peak) / fps < 0.16 || same < 0.85) state = 'mixed'
  else if (
    gaps.some(
      ([i, j]) =>
        j - i >= 0.15 * fps && (i === a || j === b || Math.min(side * lean[i - 1], side * lean[j]) < 4)
    )
  )
    state = 'transition'
  else if (gap / fps >= 0.15 || coverage < 0.9) state = 'check'
  const stamp = (i) => (i < rows.length ? rows[i].t : round(rows.at(-1).t + 1 / fps, 5))
  const start = stamp(a),
    end = stamp(b)
  return {
    number,
    a,
    b,
    peak,
    side,
    angle: round(angle, 1),
    time: rows[peak].pts ?? rows[peak].t,
    start,
    end,
    duration: round(end - start),
    state,
    coverage: Math.floor(100 * coverage),
    gap: round(gap / fps),
    lost: round((b - a - samples.length) / fps),
    gaps,
    span: null
  }
}

function segment(rows, smoothAngles, fps, offset = 0) {
  const lean = smoothAngles.map((x) => (x == null ? null : x + offset))
  const first = lean.findIndex((x) => x != null)
  if (first < 0) return []
  let last = lean.length
  while (lean[last - 1] == null) last--
  const limits = [{ k: first, edge: true }, ...dividers(lean, fps), { k: last, edge: true }]
  const result = []
  for (const [left, right] of pairs(limits)) {
    const turn = inspect(rows, lean, left, right, fps, result.length + 1)
    if (turn) result.push(turn)
  }
  return result
}
export const eligible = (t) => t.state === 'timed' || t.state === 'check'
export function turns(records, fps) {
  const raw = smooth(records, fps)
  const base = midline(raw)
  const a = raw.map((v, i) => (v == null ? null : v - base[i]))
  const result = segment(records, a, fps)
  if (!result.some(eligible)) return result
  const trials = [-3, -2, -1, 1, 2, 3].map((d) => segment(records, a, fps, d).filter(eligible))
  for (const t of result.filter(eligible)) {
    const lengths = [t.duration]
    for (const trial of trials) {
      const other = trial.find((u) => u.a <= t.peak && t.peak < u.b && u.side === t.side)
      if (!other) break
      const overlap = Math.min(other.b, t.b) - Math.max(other.a, t.a)
      const union = Math.max(other.b, t.b) - Math.min(other.a, t.a)
      if (overlap * 2 < union) break
      lengths.push(other.duration)
    }
    // Include an extra sampling interval for boundary quantization.
    if (lengths.length === trials.length + 1)
      t.span = [round(Math.min(...lengths) - 1 / fps), round(Math.max(...lengths) + 1 / fps)]
  }
  return result
}

export function reportOf(data) {
  const retained = data.records.map((r) => ({ ...r }))
  const chunks = clean({ ...data, records: retained })
  const series = turns(retained, data.fps)
  for (const turn of series) {
    if (turn.end > data.end) {
      turn.end = round(data.end, 5)
      turn.duration = round(turn.end - turn.start)
    }
  }
  const good = retained.filter(valid)
  return {
    ...data,
    records: retained,
    turns: series,
    chunks,
    readings: good.length,
    from: good[0]?.t ?? null,
    to: good.at(-1)?.t ?? null,
    percent: Math.floor((100 * good.length) / Math.max(1, retained.length))
  }
}
