import { study } from './kinematics.js'
import { eligible } from './motion.js'
import { median } from './math.js'

// One lesson per run, in the order a CSIA instructor works: where the skier
// is on the pathway from snowplow to parallel, the one thing to change next,
// the moments that show it and a drill with a way to tell it worked.
// Everything here is read from stance and timing in the picture. Pressure
// under the feet and edge angle of the skis cannot be seen in a video, so the
// lesson asks about feel instead of guessing.

const quantile = (values, p) => {
  const a = values.filter(Number.isFinite).sort((x, y) => x - y)
  return a.length ? a[Math.min(a.length - 1, Math.floor(p * a.length))] : null
}
const mid = (values) => median(values.filter(Number.isFinite))

// Times of the widest stances, at least `apart` seconds from each other.
function widest(frames, records, fps, floor, apart = 2.5) {
  const half = Math.max(1, Math.round(0.15 * fps))
  const calm = frames.map((_, i) => mid(frames.slice(Math.max(0, i - half), i + half + 1).map((f) => f.ankleSpan)))
  const peaks = []
  for (let i = 1; i < calm.length - 1; i++) {
    if (!(calm[i] >= floor)) continue
    const near = calm.slice(Math.max(0, i - Math.round(fps)), i + Math.round(fps) + 1).filter(Number.isFinite)
    if (calm[i] >= Math.max(...near) && calm[i] - Math.min(...near) >= 15) peaks.push({ i, v: calm[i] })
  }
  const chosen = []
  for (const p of peaks.sort((a, b) => b.v - a.v))
    if (chosen.every((q) => Math.abs(q.i - p.i) >= apart * fps)) chosen.push(p)
  return chosen.sort((a, b) => a.i - b.i).map((p) => ({ t: records[p.i].t, value: Math.round(p.v) }))
}

export const turnSize = (seconds) => (seconds < 1.3 ? 'short' : seconds < 1.6 ? 'shortish' : seconds < 3.2 ? 'medium' : 'large')
export function lessonOf(report) {
  const { records, fps, width, height } = report
  const frames = study(report, 'parallel').frames
  const seen = records.filter((r) => r.p)
  const seconds = seen.length / fps
  // Head to boots as a share of the picture height.
  const tall = mid(seen.map((r) => Math.hypot((r.p[0][0] - (r.p[11][0] + r.p[12][0]) / 2) * (width / height), r.p[0][1] - (r.p[11][1] + r.p[12][1]) / 2)))
  // On the labelled set, knee angles from bodies under about 150 pixels had
  // twice the error. Below 120 the lesson says so.
  const far = tall != null && tall * height < 120
  const spans = frames.map((f) => f.ankleSpan)
  const stance = spans.filter(Number.isFinite).length / fps
  // A small body in a low-resolution file is a recording setting, not distance.
  const coarse = far && Math.max(width, height) < 1000 && tall >= 0.12
  const base = { seconds: Math.round(seconds), far, coarse, tall }
  if (seconds < 3 || stance < 2) {
    const only = { key: 'film', score: 1, moments: [], numbers: {} }
    return { ...base, ...only, stage: null, areas: [only], good: [] }
  }
  const low = quantile(spans, 0.1),
    usual = quantile(spans, 0.5),
    high = quantile(spans, 0.9)
  const knees = quantile(frames.map((f) => f.kneeSpan / f.ankleSpan), 0.5)
  const turns = report.turns.filter(eligible)
  const part = (t, a, b) => frames.slice(Math.round(t.a + (t.b - t.a) * a), Math.round(t.a + (t.b - t.a) * b) + 1)
  const bend = (rows) => mid(rows.map((f) => Math.min(f.kneeL ?? Infinity, f.kneeR ?? Infinity)).filter((v) => v < 999))
  const each = turns.map((t) => {
    const middle = part(t, 0.4, 0.6),
      change = part(t, 0, 0.15)
    return {
      t,
      seconds: t.end - t.start,
      open: mid(change.map((f) => f.ankleSpan)) - mid(middle.map((f) => f.ankleSpan)),
      kneeMiddle: bend(middle),
      kneeChange: bend(change),
      ratio: mid(middle.map((f) => f.kneeSpan / f.ankleSpan))
    }
  })
  const at = (t, share) => Math.round((t.start + (t.end - t.start) * share) * 10) / 10
  const pickTurns = (list, score, share, n = 3) =>
    list
      .filter((x) => Number.isFinite(score(x)))
      .sort((a, b) => score(b) - score(a))
      .slice(0, n)
      .sort((a, b) => a.t.start - b.t.start)
      .map((x) => ({ t: at(x.t, share), turn: x.t.number }))
  const numbers = { low: Math.round(low), usual: Math.round(usual), high: Math.round(high), turns: turns.length }
  // Every pattern that shows is scored from 0 (absent) upwards, so the
  // lesson can open with a diagnosis and rank the three that matter most.
  const found = []
  const add = (key, score, moments, extra = {}) => {
    if (score > 0) found.push({ key, score: Math.round(score * 100) / 100, moments, numbers: { ...numbers, ...extra } })
  }
  const good = []
  let stage
  if (turns.length < 3) {
    const narrow = spans.filter((v) => v < 35).length / Math.max(1, spans.filter(Number.isFinite).length)
    const swings = high >= 70 && low < 40
    stage = swings ? 'bridge' : usual >= 50 ? 'wedge' : 'basic'
    const openings = widest(frames, records, fps, Math.max(60, usual + 8))
    if (swings) add('match', 1 + (high - low - 30) / 60, openings.slice(0, 5), { opens: openings.length, times: Math.round((10 * high) / Math.max(low, 1)) / 10 })
    add('smaller', (usual - 42) / 20, widest(frames, records, fps, usual).slice(0, 3))
    // Between snowplow turns the skis can run side by side across the hill.
    // The next step on the way to parallel, offered even when it already shows.
    if (stage !== 'basic') add('traverse', Math.min(0.9, Math.max(0.3, (0.3 - narrow) / 0.3 + 0.2)), narrowest(frames, records, fps).slice(0, 2), { narrow: Math.round(100 * narrow) })
    if (stage === 'basic') add('link', 1, [])
    if (narrow >= 0.3) good.push('glide')
  } else {
    stage = mid(turns.map((t) => t.angle)) >= 28 ? 'parallel' : 'basic'
    const opens = each.filter((x) => x.open >= 10)
    const open = mid(each.map((x) => x.open))
    if (knees < 0.85) add('together', (open - 4) / 12, pickTurns(each, (x) => x.open, 0.07), { opens: opens.length, wider: Math.round(open) })
    if (usual >= 38) add('knees', (0.78 - knees) / 0.2, pickTurns(each, (x) => -x.ratio, 0.5), { share: Math.round(100 * knees) })
    const times = each.map((x) => x.seconds)
    const typical = median(times)
    const uneven = median(times.map((v) => Math.abs(v - typical))) / typical
    const order = each.slice().sort((a, b) => a.seconds - b.seconds)
    add(
      'rhythm',
      (uneven - 0.1) / 0.1,
      [order[0], order.at(-1)].sort((a, b) => a.t.start - b.t.start).map((x) => ({ t: at(x.t, 0), turn: x.t.number })),
      { short: Math.round(order[0].seconds * 10) / 10, long: Math.round(order.at(-1).seconds * 10) / 10 }
    )
    const sink = mid(each.map((x) => x.kneeChange - x.kneeMiddle))
    // From the front or back only part of a knee bend shows, so this counts for less.
    if (sink != null) add('flex', (0.7 * (32 - sink)) / 22, pickTurns(each, (x) => x.kneeMiddle, 0.5), { sink: Math.max(0, Math.round(sink)) })
    // Long, slow arcs are fine. Shorter ones are the next thing to own.
    add('shorter', (typical - 3.5) / 3, pickTurns(each, (x) => x.seconds, 0), { pace: Math.round(typical * 10) / 10 })
    // Always open to a skier whose basics hold: shape the whole turn.
    add('round', 0.3, pickTurns(each, (x) => x.t.angle, 0.5), { pace: Math.round(typical * 10) / 10 })
    numbers.pace = Math.round(typical * 10) / 10
    // Turn size by time alone. Slalom racers ran 0.8 to 1.0 s a turn in the trial set, recreational
    // parallel turns 2.2 s and up. Near a boundary the size is given as in between.
    base.pace = Math.round(typical * 10) / 10
    base.size = turnSize(typical)
    if (uneven <= 0.12) good.push('rhythm')
    if (!(open >= 8)) good.push('edges')
    if (knees >= 0.78 || usual < 38) good.push('legs')
    if (sink != null && sink >= 32) good.push('flex')
  }
  // The three strongest. A pattern scoring under a quarter is noise, except
  // that there is always at least one thing to work on.
  found.sort((a, b) => b.score - a.score)
  const areas = found.filter((f, k) => k === 0 || f.score >= 0.25).slice(0, 3)
  const top = areas[0]
  return { ...base, key: top.key, stage, moments: top.moments, numbers: top.numbers, areas, good }
}

// Times of the narrowest stances, for showing what side-by-side looks like.
function narrowest(frames, records, fps) {
  const rows = frames.map((f, i) => ({ i, v: f.ankleSpan })).filter((x) => Number.isFinite(x.v)).sort((a, b) => a.v - b.v)
  const chosen = []
  for (const r of rows) if (chosen.every((q) => Math.abs(q.i - r.i) >= 3 * fps)) chosen.push(r)
  return chosen.slice(0, 3).sort((a, b) => a.i - b.i).map((p) => ({ t: records[p.i].t, value: Math.round(p.v) }))
}
