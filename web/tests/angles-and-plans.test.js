import test from 'node:test'
import assert from 'node:assert/strict'
import { demoReport } from './sample-run.js'
import {
  channels,
  handAngle,
  foreAft,
  commonPhase,
  overlap,
  selectPair,
  visualTimeline,
  stableOnly,
  projected,
  study,
  compact,
  nearestIndex,
  summarize,
  stages,
  phaseIndex,
  phaseStats,
  preciseCSV
} from '../src/kinematics.js'
import { progressOf, programRecord, localSeries, angleFocus } from '../src/program.js'
import { check, empty, add, validDay, removeDay, merge } from '../src/book.js'
import { makeDay, stamp, coach } from '../src/coaching.js'
import { canRecover, recoverAngles } from '../src/recover-angles.js'
import { manualTurns } from '../src/evidence.js'

function sample(w, h, flip = false) {
  const xy = [
    [120, 20],
    [90, 40],
    [150, 40],
    [70, 70],
    [155, 80],
    [80, 100],
    [150, 100],
    [70, 100],
    [130, 100],
    [70, 150],
    [130, 150],
    [40, 180],
    [100, 180]
  ]
  return { t: 0, pts: 0, lean: 0, p: xy.map(([x, y]) => [flip ? 1 - x / w : x / w, y / h, 0.99]) }
}
const id = (n) => n.toString().padStart(64, '0')
const profile = {
  level: 'parallel',
  view: 'front',
  pitch: 'gentle',
  camera: 'steady',
  snow: 'groomed',
  line: 'medium'
}
const today = '2026-01-05'
const asDay = (r, n = 1, manual = false, turns = r.turns) =>
  makeDay({
    id: id(n),
    date: '2026-01-0' + n,
    profile,
    report: r,
    manual,
    turns,
    changes: {}
  })
test('body, leg and joint projections use decoded pixels, unaffected by portrait aspect', () => {
  const a = projected(sample(640, 240), 640, 240)
  const b = projected(sample(240, 640), 240, 640)
  assert.deepEqual(a, b)
  assert.equal(a.body, 19.7)
  assert.equal(a.kneeL, 135)
  assert.equal(a.hipR, 161.6)
  assert.equal(a.trunk, 18.4)
  assert.equal(a.lower, 20.6)
  assert.equal(a.shinL, 45)
  assert.equal(a.inwardR, -45)
  assert.equal(a.lengthGap, 0)
})
test('horizontal mirror reverses signed axes, swaps the two screen legs and keeps inferred reach', () => {
  const a = demoReport(),
    r = a.records[6],
    x = projected(r, a.width, a.height)
  const y = projected({ ...r, p: r.p.map(([u, v, c]) => [1 - u, v, c]) }, a.width, a.height)
  for (const k of ['body', 'trunk', 'shoulder', 'lower', 'break', 'lengthGap']) assert.equal(x[k], -y[k])
  for (const k of ['knee', 'hip', 'inward']) assert.equal(x[k + 'L'], y[k + 'R'])
  assert.equal(x.shinL, -y.shinR)
  assert.equal(x.outsideGap, y.outsideGap)
  assert.equal(projected(r, a.width, a.height, 'wedge').outsideGap, null)
})
test('low visibility, occlusion, small images and overlap withhold only supported measurements', () => {
  const r = sample(240, 640)
  r.p[9][2] = 0.4
  const a = projected(r, 240, 640)
  assert.equal(a.kneeL, null)
  assert.equal(a.shinL, null)
  assert.equal(a.kneeR, 135)
  r.p[11][0] = r.p[12][0]
  assert.equal(projected(r, 240, 640).why, 'overlap')
  assert.equal(projected(r, 24, 64).why, 'small')
  assert.ok(channels.every((k) => projected({ reason: 'occluded' }, 240, 640)[k] === null))
})
test('manual axis and opening measurements reject coincident taps', () => {
  assert.equal(
    handAngle(
      [
        [0, 0],
        [30, 30]
      ],
      true
    ),
    45
  )
  assert.equal(
    handAngle([
      [0, 0],
      [0, 90],
      [90, 90]
    ]),
    90
  )
  assert.equal(
    handAngle([
      [0, 0],
      [1, 2],
      [23, 34]
    ]),
    null
  )
  assert.equal(
    handAngle([
      [0, 0],
      [1, 2],
      [NaN, 3]
    ]),
    null
  )
})
test('five landmarks follow each turn peak, never spill into the next turn, and abstain over gaps', () => {
  const r = demoReport(),
    { frames } = study(r, 'parallel')
  for (const t of r.turns) {
    const ix = stages.map((z) => phaseIndex(t, z))
    assert.deepEqual(
      ix,
      ix.slice().sort((a, b) => a - b)
    )
    assert.equal(ix[0], t.a)
    assert.equal(ix[2], t.peak)
    assert.equal(ix[4], t.b - 1)
    const phases = phaseStats(r, t, frames)
    assert.equal(
      phases.reduce((s, a) => s + a.total, 0),
      t.b - t.a
    )
    for (const f of phases) if (f.valid < 2 || f.valid / f.total < 0.6) assert.equal(f.gap, null)
  }
  assert.equal(nearestIndex(r.records, 10.93), 109)
  assert.equal(frames[109].body, null)
  assert.equal(nearestIndex(r.records, 1000), r.records.length - 1)
})
test('the CSV contains every sample, no file names or coordinates, and a gap stays blank', () => {
  const r = demoReport()
  r.file = 'private.mov'
  const csv = preciseCSV(r, 'parallel', [2, 3])
  assert(!csv.includes(r.file))
  assert(!csv.includes('undefined'))
  assert(!csv.includes('NaN'))
  const lines = csv.trim().split('\r\n')
  assert.equal(lines.length, r.records.length + 1)
  assert(lines.every((l) => l.split(',').length === 9 + channels.length))
  assert(lines[110].includes('occluded'))
  assert(
    lines[110]
      .split(',')
      .slice(9)
      .every((s) => !s)
  )
  assert.equal(lines[1 + r.turns[1].peak].split(',')[3], '1')
})
test('only timed turns and two readings per side produce a difference. Missing angles are not zeros', () => {
  const r = demoReport(),
    f = study(r, 'parallel').frames
  const turns = r.turns.filter((t) => t.state === 'timed')
  const rows = compact(turns, f)
  assert.equal(summarize(rows, turns.slice(0, 2), 'body').delta, null)
  assert(summarize(rows, turns, 'body').delta != null)
  const drop = rows.map(([n]) => [n, null])
  assert.equal(summarize(drop, turns, 'body').delta, null)
  assert.equal(summarize(drop, turns, 'body').left.value, null)
})
test('local coordinate series omits file, screenshots and decoder metadata. Compact 3.1 and original 3.0 both import', () => {
  const r = { ...demoReport(), file: 'private.mov', photos: [], url: 'blob:foo' }
  const d = asDay(r),
    a = coach(d, []),
    old = stamp(d, a),
    turns = r.turns.filter((t) => t.state === 'timed')
  const record = programRecord(old, a, r, turns)
  const book = add(empty(), record)
  assert(validDay(old, today))
  assert.equal(check(add(empty(), old), today).days[0].id, record.id)
  assert.equal(merge(empty(), JSON.parse(JSON.stringify(book))).days[0].peaks.length, turns.length)
  const series = localSeries(r)
  assert(!('file' in series || 'url' in series || 'photos' in series))
  assert(!JSON.stringify(book).includes('"p":'))
  assert(!JSON.stringify(book).includes('private.mov'))
  for (const mutate of [
    (x) => (x.peaks[0][1] = 'img'),
    (x) => (x.peaks[0][6] = 197),
    (x) => x.peaks.splice(1, 1),
    (x) => (x.course[0] = x.course[1]),
    (x) => x.practice.push(null),
    (x) => (x.practice[1] = ['done', '2026-02-31']),
    (x) => (x.practice[0] = ['pass', '2026-01-05']),
    (x) => (x.more = 'extra'),
    (x) => (x.follow = null)
  ]) {
    const invalid = structuredClone(record)
    mutate(invalid)
    assert(!validDay(invalid, today))
  }
})
test('course adapts to new timing, hard attempts and feedback links. Unrelated runs get a fresh plan', () => {
  const r = { start: 0, end: 10, records: [], fps: 10, readings: 0 }
  const d0 = asDay(r, 1, true, manualTurns([0.5, 1.5, 4.5, 5.5, 8.5], -1))
  const a0 = coach(d0, []),
    base = programRecord(stamp(d0, a0), a0, r, [])
  base.practice[base.course[0]] = ['done', d0.date]
  assert(validDay(base, today))
  const d = asDay(r, 2, true, manualTurns([0.5, 2.5, 4.5, 6.5, 8.5], -1))
  const a = coach(d, [base], { confirmed: true, against: base.id, attempt: 'tried' })
  const plan = progressOf(d, a)
  assert.equal(a.state, 'smaller')
  assert.equal(plan.done, 1)
  assert.equal(plan.next, 5)
  const hard = coach(d, [base], { confirmed: true, against: base.id, attempt: 'hard' })
  assert(progressOf(d, hard).easier)
  assert.equal(progressOf(d, coach(d, [base])).done, 0)
  const next = programRecord(stamp(d, a), a, r, [])
  const book = add(add(empty(), base), next)
  assert.equal(removeDay(book, base.id).days[0].against, null)
  assert.equal(progressOf({ ...d, practice: Array(6).fill(['done', today]) }, a).next, undefined)
  const newBlock = progressOf(d, { ...a, previous: { ...base, practice: Array(6).fill(['done', today]) } })
  assert.equal(newBlock.done, 0)
})
test('an apparent angular pattern is not inferred from one turn or an unmatched view', () => {
  const turns = Array.from({ length: 6 }, (_, i) => ({
    side: i % 2 ? -1 : 1,
    number: i + 1,
    span: [0.8, 1.2]
  }))
  const d = { ...profile, method: 'auto', turns }
  const cols = turns.map((t) => [t.number, t.side === 1 ? 12 : -34])
  assert.equal(angleFocus(d, cols).key, 'body')
  assert.equal(angleFocus(d, cols.slice(1)), null)
  turns[0].span = null
  assert.equal(stableOnly(d).length, 5)
  assert.equal(angleFocus(d, cols), null)
  turns[0].span = [0.8, 1.2]
  for (const changes of [{ camera: 'moving' }, { level: 'wedge' }, { line: 'mixed' }, { method: 'seek' }])
    assert.equal(angleFocus({ ...d, ...changes }, cols), null)
})

test('manual boundaries preserve pre-analysed pose samples without inventing a peak', () => {
  const r = demoReport(),
    turns = manualTurns([1, 3.5, 5.7, 7.7, 9.6], 1)
  const d = asDay(r, 1, true, turns)
  const view = visualTimeline(r, d)
  assert.equal(view.byHand, true)
  assert.equal(view.records, r.records)
  assert.equal(view.turns[0].state, 'manual')
  assert(Math.abs(view.turns[0].time - 2.25) < 0.051)
  assert.equal(view.turns.length, 4)
  assert.equal(visualTimeline(view, d), view)
  assert(preciseCSV(view, 'parallel', [1, 2]).includes('midpoint_sample'))
  const a = coach(d, []),
    saved = programRecord(stamp(d, a), a, r, turns)
  assert.equal(saved.centers.length, 4)
  assert(!('peaks' in saved))
  assert(validDay(saved, today))
  assert(!validDay({ ...saved, peaks: saved.centers }, today))
  const empty = { records: [] }
  assert.equal(visualTimeline(empty, d), empty)
})
test('frontal spacing, shin convergence and offsets use a directed, explicitly supplied tail-to-tip axis', () => {
  const r = sample(640, 240),
    size = { width: 640, height: 240 }
  const p = projected(r, size.width, size.height)
  assert.equal(p.convergence, 0)
  assert.equal(p.innerShin, 45)
  assert.equal(p.outerShin, 45)
  assert.equal(p.kneeDifference, 0)
  assert.equal(p.ankleSpan, p.kneeSpan)
  assert.equal(p.rollDifference, 0)
  assert.equal(p.hipHeight, 86.6)
  assert.equal(
    foreAft(r, size, [
      [0, 0],
      [19, 0]
    ]),
    null
  )
  assert.equal(
    foreAft(r, size, [
      [0, 0],
      [120, 0]
    ]).hip,
    32.5
  )
  assert.equal(
    foreAft(r, size, [
      [120, 0],
      [0, 0]
    ]).hip,
    -32.5
  )
  const v = projected(r, 640, 240, 'wedge')
  assert.equal(v.innerShin, null)
  assert.equal(v.innerKnee, null)
  assert.equal(v.convergence, 0)
})
test('phase comparison uses unique matched samples, not two disjoint sets of observations', () => {
  const t = { a: 0, b: 21, peak: 10, side: 1 }
  const first = Array.from({ length: 21 }, (_, i) => ({ body: i }))
  const second = Array.from({ length: 21 }, (_, i) => ({ body: i + 3 }))
  const paired = () => commonPhase(t, t, first, second, 0.5, 'body')
  assert.equal(paired().delta, -3)
  assert.equal(paired().total, 5)
  first[8].body = null
  assert.equal(paired().delta, -3)
  second[9].body = null
  assert.equal(paired().count, 3)
  assert.equal(paired().delta, null)
  assert.equal(commonPhase(t, { ...t, side: -1 }, first, second, 0.5, 'body'), null)
  const scaled = commonPhase(t, { ...t, b: 10, peak: 4 }, first, second, 0.25, 'body')
  assert.equal(new Set(scaled.pairs.map((p) => p.n)).size, scaled.count)
  assert.equal(new Set(scaled.pairs.map((p) => p.m)).size, scaled.count)
})

test('an old review can add detail at the original times without changing its training or timing', () => {
  const report = demoReport(),
    day = asDay(report),
    old = stamp(day, coach(day, []))
  const { series, day: updated } = recoverAngles(old, day, report)
  assert.deepEqual(updated.turns, old.turns)
  assert.equal(updated.peaks.length, old.turns.length)
  assert.equal(series.records.length, report.records.length)
  assert.ok(validDay(updated, today))
  assert.deepEqual({ ...old, peaks: updated.peaks }, updated)
  assert.equal(canRecover(updated, day), false)
  for (const patch of [
    { id: id(5) },
    { level: 'wedge' },
    { view: 'back' },
    { line: 'short' },
    { end: day.end - 0.02 },
    { trace: [] },
    { trace: day.trace.map(() => [0, 40, 1]) }
  ])
    assert.equal(recoverAngles(old, { ...day, ...patch }, report), null)
  const changed = structuredClone(report)
  changed.turns = []
  assert.deepEqual(recoverAngles(old, day, changed).day.peaks, updated.peaks)
})
test('manual times from an older scan remain midpoints when adding local detail', () => {
  const report = demoReport(),
    run = asDay(report),
    day = asDay(report, 1, true, manualTurns([1, 3, 5, 7], -1))
  const old = stamp(day, coach(day, []))
  const next = recoverAngles(old, run, report)
  assert.equal(next.day.centers.length, 3)
  assert(!next.day.peaks)
  assert.equal(next.series.byHand, true)
  assert.ok(validDay(next.day, today))
})

test('comparison prefers independent stable turns with readable peaks on the same side', () => {
  const a = { side: -1, peak: 0, start: 0, end: 2, span: null },
    b = { side: 1, peak: 1, start: 2, end: 4, span: [1.9, 2.1] }
  const c = { ...b, peak: 2, start: 4, end: 6 },
    d = { ...b, peak: 3, start: 6, end: 8 }
  const data = [a, b, c, d],
    frames = [
      [{ body: 2 }, { body: 16 }, { body: null }, { body: 14 }],
      [{ body: 3 }, { body: 17 }, { body: null }, { body: 15 }]
    ]
  assert.deepEqual(selectPair([data, data], frames, true), [b, d])
  assert.deepEqual(selectPair([data, data], frames, false), [b, b])
  assert.deepEqual(selectPair([[], data], frames, false), [undefined, b])
  const early = { ...b, peak: 0, span: null }
  assert.deepEqual(selectPair([[early, b], [early]], frames), [b, early])
  assert.equal(overlap({ ...a, end: 2.1 }, b), true)
  assert.equal(overlap(a, b), false)
})
