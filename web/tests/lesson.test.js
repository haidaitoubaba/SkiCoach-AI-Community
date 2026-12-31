import test from 'node:test'
import assert from 'node:assert/strict'
import { lessonOf } from '../src/lesson.js'
import { reportOf } from '../src/motion.js'
import { range } from '../src/math.js'

const width = 720,
  height = 1280,
  fps = 30
// A front view built from a lean angle, a boot gap and a knee gap, as
// shares of body height. Knees bend sideways with `sink`.
function body(lean, boots, knees, sink = 0) {
  const a = (lean * Math.PI) / 180,
    size = 0.3
  const foot = [0.5, 0.75],
    at = (up, side) => [foot[0] + (Math.sin(a) * up * size + Math.cos(a) * side * size) * (height / width), foot[1] - Math.cos(a) * up * size + Math.sin(a) * side * size, 1]
  const p = range(13).map(() => at(0.8, 0))
  p[0] = at(1.05, 0)
  p[1] = at(0.85, -0.12)
  p[2] = at(0.85, 0.12)
  p[7] = at(0.5, -0.07)
  p[8] = at(0.5, 0.07)
  p[9] = at(0.25, -knees / 2 - sink)
  p[10] = at(0.25, knees / 2 - sink)
  p[11] = at(0, -boots / 2)
  p[12] = at(0, boots / 2)
  return p
}
function run(seconds, pose) {
  const records = range(seconds * fps).map((i) => {
    const t = i / fps
    const [lean, boots, knees, sink] = pose(t)
    return { t, pts: t, p: body(lean, boots, knees, sink), lean }
  })
  return reportOf({ records, fps, width, height, start: 0, end: seconds })
}
const wave = (t, period) => Math.sin((2 * Math.PI * t) / period)

const keys = (lesson) => lesson.areas.map((a) => a.key)
const scenarios = {
  opening: (t) => [4 * wave(t, 8), 0.2 + 0.25 * Math.max(0, wave(t, 4)) ** 2, 0.1],
  wide: (t) => [3 * wave(t, 6), 0.42 + 0.02 * wave(t, 3), 0.2],
  stepping: (t) => [28 * wave(t, 5), 0.2 + 0.1 * Math.abs(Math.cos((2 * Math.PI * t) / 5)) ** 6, 0.13, 0.12 * Math.abs(wave(t, 5)) ** 2],
  aframe: (t) => [26 * wave(t, 5), 0.22, 0.11, 0.12 * Math.abs(wave(t, 5)) ** 2],
  uneven: (t) => [30 * Math.sin(2 * Math.PI * (t / 5 + 0.35 * Math.sin((2 * Math.PI * t) / 20))), 0.14, 0.13, 0.12],
  tall: (t) => [30 * wave(t, 5), 0.14, 0.13],
  sound: (t) => [30 * wave(t, 5), 0.14, 0.13, 0.12 * Math.abs(wave(t, 5)) ** 2],
  slow: (t) => [30 * wave(t, 12), 0.14, 0.13, 0.12 * Math.abs(wave(t, 12)) ** 2]
}

test('a skier who opens a wide snowplow for each turn: lighten the inside foot first, then two more steps', () => {
  const lesson = lessonOf(run(30, scenarios.opening))
  assert.equal(lesson.stage, 'bridge')
  assert.deepEqual(keys(lesson), ['match', 'traverse'])
  assert.equal(lesson.key, 'match')
  const first = lesson.areas[0]
  assert.ok(first.moments.length >= 3 && first.moments.length <= 5)
  // The moments are the widest stances, one per opening.
  for (const m of first.moments) assert.ok(Math.abs((((m.t - 1) % 4) + 4) % 4) < 0.4 || Math.abs((((m.t - 1) % 4) + 4) % 4 - 4) < 0.4, String(m.t))
  assert.ok(first.numbers.times >= 1.8)
  assert.ok(lesson.areas.every((a, k) => !k || a.score <= lesson.areas[k - 1].score))
})

test('a constant wide snowplow: make it smaller, then bring the skis side by side', () => {
  const lesson = lessonOf(run(20, scenarios.wide))
  assert.equal(lesson.stage, 'wedge')
  assert.deepEqual(keys(lesson), ['smaller', 'traverse'])
})

test('parallel turns that step open at each change: change edges together ranks first', () => {
  const lesson = lessonOf(run(30, scenarios.stepping))
  assert.equal(keys(lesson)[0], 'together')
  assert.equal(lesson.areas[0].moments.length, 3)
  assert.ok(lesson.areas[0].numbers.wider >= 10)
  assert.ok(!lesson.good.includes('edges'))
})

test('knees much closer than the feet: the inside knee ranks first', () => {
  const lesson = lessonOf(run(30, scenarios.aframe))
  assert.equal(keys(lesson)[0], 'knees')
  assert.ok(lesson.areas[0].numbers.share < 72)
  assert.ok(lesson.good.includes('rhythm') && !lesson.good.includes('legs'))
})

test('uneven turn lengths put rhythm among the areas', () => {
  const lesson = lessonOf(run(40, scenarios.uneven))
  const rhythm = lesson.areas.find((a) => a.key === 'rhythm')
  assert.ok(rhythm)
  assert.ok(rhythm.numbers.long > rhythm.numbers.short * 1.3)
  assert.equal(rhythm.moments.length, 2)
  assert.ok(!lesson.good.includes('rhythm'))
})

test('steady parallel turns at one height: sink and rise, then turn shape', () => {
  const lesson = lessonOf(run(30, scenarios.tall))
  assert.equal(lesson.stage, 'parallel')
  assert.deepEqual(keys(lesson), ['flex', 'round'])
})

test('a sound run gets no invented faults, only the next step', () => {
  const lesson = lessonOf(run(30, scenarios.sound))
  assert.deepEqual(keys(lesson), ['round'])
  assert.deepEqual(lesson.good, ['rhythm', 'edges', 'legs', 'flex'])
})

test('long slow arcs suggest shorter turns as a next step', () => {
  const lesson = lessonOf(run(60, scenarios.slow))
  assert.equal(keys(lesson)[0], 'shorter')
  assert.ok(lesson.areas[0].numbers.pace > 5)
})

test('too little of the skier gives filming advice, and a distant skier is flagged', () => {
  const short = run(2, (t) => [20 * wave(t, 2), 0.14, 0.13])
  assert.deepEqual(keys(lessonOf(short)), ['film'])
  const r = run(20, (t) => [30 * wave(t, 5), 0.14, 0.13])
  const small = { ...r, records: r.records.map((x) => ({ ...x, p: x.p.map(([u, v, s]) => [0.5 + (u - 0.5) * 0.25, 0.5 + (v - 0.5) * 0.25, s]) })) }
  assert.equal(lessonOf(small).far, true)
  assert.equal(lessonOf(r).far, false)
})

import { turnSize } from '../src/lesson.js'
test('turn size follows the time of a turn, with an in-between band at the boundary', () => {
  assert.deepEqual([0.8, 1.0, 1.29, 1.4, 1.6, 2.4, 3.1, 3.2, 5.8].map(turnSize), ['short', 'short', 'short', 'shortish', 'medium', 'medium', 'medium', 'large', 'large'])
})
