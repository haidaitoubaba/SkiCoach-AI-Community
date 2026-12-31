import test from 'node:test'
import assert from 'node:assert/strict'
import { reportOf, position, turns, midline } from '../src/motion.js'
import { projection, round, range } from '../src/math.js'
import {
  changeHints,
  checkContinuity,
  otherSections,
  bootGap,
  footEvidence,
  counted,
  manualTurns,
  example,
  moments
} from '../src/evidence.js'

const width = 960,
  height = 540
function pose(x = 0.5) {
  const p = range(13).map(() => [x, 0.5, 1])
  p[1] = [x - 0.04, 0.25, 1]
  p[2] = [x + 0.04, 0.25, 1]
  p[11] = [x - 0.05, 0.75, 1]
  p[12] = [x + 0.05, 0.75, 1]
  return p
}
function wave({ fps = 10, period = 2, size = 23, length = 16, offset = 0, direction = 1, lost = [] } = {}) {
  const records = range(length * fps).map((i) => {
    const t = i / fps
    const lean = offset + direction * size * Math.sin(((t + 0.5) * Math.PI) / period)
    return lost.some(([a, b]) => a <= i && i < b) ? { t, reason: 'gap' } : { t, p: pose(), lean }
  })
  return { fps, width, height, records, start: 0, end: length }
}
const timed = (t) => t.filter((v) => counted(v))

test('projection uses pixel dimensions and the side of the image', () => {
  const p = pose()
  p[1][0] += 0.1
  p[2][0] += 0.1
  const first = position(p, width, height)
  const mirror = position(
    p.map(([x, y, s]) => [1 - x, y, s]),
    width,
    height
  )
  assert.equal(round(projection(first.top, first.boots), 2), 19.57)
  assert.equal(round(projection(mirror.top, mirror.boots), 2), -19.57)
})

test('a mirrored sequence reverses picture sides, preserving times and incomplete ends', () => {
  for (const fps of [10, 15, 24, 25, 30]) {
    const a = reportOf(wave({ fps })),
      b = reportOf(wave({ fps, direction: -1 }))
    assert.equal(a.turns[0].state, 'partial')
    assert.equal(a.turns.at(-1).state, 'partial')
    assert.ok(timed(a.turns).length >= 6)
    assert.deepEqual(
      a.turns.map((t) => [t.start, t.end, t.side, t.state]),
      b.turns.map((t) => [t.start, t.end, -t.side, t.state])
    )
    assert.ok(
      timed(a.turns).every(
        (t) => Math.abs(t.duration - 2) <= 1 / fps && t.span && t.span[0] < 2 && t.span[1] > 2
      )
    )
  }
})
test('short-turn mode handles fast complete turns but does not invent them at normal sampling', () => {
  const slow = wave({ period: 2 / 3 }),
    fast = wave({ period: 2 / 3, fps: 15 })
  assert.equal(timed(turns(slow.records, 10)).length, 0)
  assert.ok(timed(turns(fast.records, 15)).length > 15)
})
test('stillness, shallow shifts and total dropout do not produce timed turns', () => {
  for (const args of [{ size: 0 }, { size: 3 }, { offset: 35, size: 5 }, { lost: [[0, 160]] }]) {
    const r = reportOf(wave(args))
    assert.equal(timed(r.turns).length, 0)
  }
})
test('a tilted camera shifts the lean curve without moving the turns', () => {
  const level = reportOf(wave())
  for (const offset of [-18, 9, 22]) {
    const tilted = reportOf(wave({ offset }))
    assert.deepEqual(
      timed(tilted.turns).map((t) => [t.start, t.end, t.side]),
      timed(level.turns).map((t) => [t.start, t.end, t.side])
    )
  }
  const lean = wave({ offset: 12 }).records.map((r) => r.lean)
  assert.ok(midline(lean).slice(30, 130).every((v) => Math.abs(v - 12) < 1.5))
  // One swing to each side is not enough to tell a tilt from a turn.
  assert.ok(midline(lean.slice(0, 25)).every((v) => v === 0))
})
test('a short internal gap is withheld for review and a missing transition stays out', () => {
  const a = reportOf(wave({ lost: [[24, 27]] }))
  assert.equal(a.readings, 157)
  assert.ok(a.records.slice(24, 27).every((r) => !r.p && r.lean === undefined))
  const review = a.turns.find((t) => t.state === 'check')
  assert.ok(review)
  assert.equal(counted(review), false)
  assert.equal(counted(review, { [review.number]: true }), true)
  const b = reportOf(wave({ lost: [[33, 37]] }))
  assert.ok(b.turns.some((t) => t.state === 'transition'))
  assert.ok(b.turns.filter((t) => t.state === 'transition').every((t) => !counted(t, { [t.number]: true })))
})
test('a large position jump leaves the uncertain neighbors blank without mutating raw frames', () => {
  const data = wave()
  data.records[45].p = pose(0.88)
  data.records[45].lean = -58
  const r = reportOf(data)
  assert.equal(r.records[45].reason, 'jump')
  assert.equal(r.records[45].p, undefined)
  assert.equal(data.records[45].lean, -58)
  // A gross displacement also breaks the three-frame neighborhood on both sides.
  assert.ok(r.records.slice(44, 47).every((v) => v.reason === 'jump' && !v.p))
  assert.ok(r.records[43].p && r.records[47].p)
  assert.ok(r.turns.some((t) => t.state === 'check'))
})
test('a single lean spike with a consistent location loses only the spike', () => {
  const data = wave()
  data.records[45].lean = -58
  const r = reportOf(data)
  assert.equal(r.readings, 159)
  assert.equal(r.records[45].reason, 'jump')
  assert.ok(r.records[44].p && r.records[46].p)
})
test('a long gap leaves every stretch of the chosen skier in the run', () => {
  const data = wave({ lost: [[53, 67]] })
  const r = reportOf(data)
  assert.equal(r.readings, 146)
  assert.equal(r.chunks.length, 2)
  assert.ok(r.records.slice(53, 67).every((x) => !x.p))
  assert.ok(r.records.slice(0, 53).every((x) => x.p) && r.records.slice(67).every((x) => x.p))
  // No turn is timed across the loss.
  assert.ok(timed(r.turns).every((t) => t.b <= 53 || t.a >= 67))
})
test('boot distances require visible shoulders and boots, adequate scale and enough frames', () => {
  const data = wave()
  const r = data.records[0]
  assert.equal(bootGap(r, width, height), 0.356)
  r.p[11][2] = 0.1
  assert.equal(bootGap(r, width, height), null)
  assert.equal(bootGap({ ...r, p: pose(), lean: 55 }, width, height), null)
  assert.equal(bootGap({ ...r, p: pose() }, 40, 20), null)
  assert.equal(footEvidence(wave({ length: 1 })), null)
  const feet = footEvidence(data)
  assert.equal(feet.count, 159)
  assert.ok(feet.narrow.time < feet.wide.time)
  assert.equal(moments([], feet, 'wedge').length, 2)
})
test('manual sides require a choice and rhythm survives removing one turn', () => {
  const times = [1, 2, 5, 6, 9]
  assert.equal(manualTurns(times, null).length, 0)
  assert.deepEqual(
    manualTurns(times, 1).map((t) => t.side),
    [1, -1, 1, -1]
  )
  const selected = manualTurns(times, -1).filter((t) => counted(t, { 2: false }))
  assert.deepEqual(
    selected.map((t) => t.side),
    [-1, -1, 1]
  )
  assert.equal(example(selected, 1).number, 4)
  assert.equal(counted(manualTurns([0, 0.49], 1)[0]), false)
  assert.equal(manualTurns([0, 0.5], 1)[0].span, null)
  assert.equal(counted(manualTurns([0, 13], 1)[0]), false)
})

test('navigation hints require a visible crossing and never count by themselves', () => {
  const full = reportOf(wave())
  const first = changeHints(full)
  assert.ok(first.length >= 6)
  const boundary = first[2]
  const i = Math.round(boundary * 10)
  const missing = reportOf(wave({ lost: [[i - 1, i + 2]] }))
  assert.ok(changeHints(missing).every((t) => Math.abs(t - boundary) > 0.4))
  assert.deepEqual(changeHints({ turns: [], records: [], fps: 10 }), [])
  assert.equal(manualTurns([], 1).length, 0)
})

test('a long excluded cluster can be revisited without joining it to a different person', () => {
  const records = range(94).map((i) => ({
    t: 6 + i / 10,
    reason: i < 30 || (i >= 50 && i < 58) || i >= 90 ? 'separate' : i < 50 ? 'ok' : 'jump'
  }))
  const r = {
    fps: 10,
    start: 6,
    end: 15.4,
    chunks: [
      [0, 30],
      [30, 50],
      [50, 58],
      [58, 94]
    ],
    records
  }
  const before = structuredClone(r)
  assert.deepEqual(otherSections(r), [{ start: 6, end: 9, position: 7.5 }])
  assert.deepEqual(r, before)
  assert.deepEqual(otherSections({ ...r, chunks: undefined }), [])
  for (const rec of records.slice(58)) rec.reason = 'separate'
  assert.deepEqual(
    otherSections({ ...r, end: 15.36 }).map((x) => [x.start, x.end]),
    [
      [11.8, 15.36],
      [6, 9]
    ]
  )
})

test('image jumps invite a review without changing turn or pose evidence', () => {
  const r = {
    records: range(90).map((i) => ({ t: 2 + i / 10 })),
    sceneChanges: range(90).map(() => [12, 0.37]),
    fps: 10,
    start: 2,
    end: 11,
    readings: 76
  }
  r.sceneChanges[0] = [94, 1]
  r.sceneChanges[5] = [26, 0.9]
  r.sceneChanges[9] = [99, 0.12]
  assert.equal(checkContinuity(r), null)
  r.sceneChanges[26] = [34, 0.7]
  r.sceneChanges[27] = [46, 0.8]
  r.sceneChanges[60] = [57, 0.95]
  const before = structuredClone(r)
  const result = checkContinuity(r)
  assert.deepEqual(result.times, [4.7, 8])
  assert.deepEqual(
    result.parts.map((p) => [p.start, p.end]),
    [
      [2, 4.6],
      [4.8, 7.9],
      [8.1, 11]
    ]
  )
  assert.deepEqual(r, before)
  assert.equal(checkContinuity({ ...r, readings: 0 }), null)
  assert.equal(checkContinuity({ ...r, sceneChanges: null }), null)
})
