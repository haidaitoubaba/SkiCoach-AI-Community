import test from 'node:test'
import assert from 'node:assert/strict'
import { pairedMoments, targetTimes } from '../src/retest.js'
import { moments } from '../src/evidence.js'
const turn = (side, start, end, time) => ({ side, start, end, time, gap: 0 })
const first = {
  id: 'old',
  method: 'auto',
  view: 'front',
  level: 'parallel',
  line: 'medium',
  turns: [turn(1, 0, 1, 0.65), turn(-1, 1, 4, 3.4), turn(1, 4, 9, 7.2), turn(1, 10, 12, 11.4)]
}
const last = {
  ...first,
  id: 'new',
  against: first.id,
  turns: [turn(-1, 0.5, 2.5, 1.2), turn(1, 2.5, 6.5, 5.1)]
}

test('a saved view compares each picture side only with itself, at actual event times or a fraction of each turn', () => {
  const [left, right] = pairedMoments(first, last)
  assert.deepEqual(targetTimes(left), [3.4, 1.2])
  assert.deepEqual(targetTimes(right), [11.4, 5.1])
  assert.deepEqual(targetTimes(left, 25), [1.75, 1])
  assert.deepEqual(targetTimes(right, 50), [11, 4.5])
  assert.throws(() => targetTimes(right, 120))
  assert.deepEqual(
    moments(
      first.turns.map((t) => ({ ...t, duration: t.end - t.start })),
      null,
      first.level
    ),
    [3.4, 11.4]
  )
})

test('unrelated, changed views or methods and missing sides cannot manufacture a matched image', () => {
  assert.deepEqual(pairedMoments(null, last), [])
  for (const edit of [
    { id: 'other' },
    { line: 'short' },
    { level: 'expert' },
    { view: 'back' },
    { method: 'manual' },
    { turns: [] }
  ]) {
    assert.deepEqual(pairedMoments({ ...first, ...edit }, last), [])
  }
  const only = pairedMoments({ ...first, turns: first.turns.slice(0, 1) }, last)
  assert.deepEqual(
    only.map((p) => p.side),
    [1]
  )
})

test('a linked wedge drill can be revisited without claiming a turn phase or a timing change', () => {
  const feet = { narrow: { time: 1 }, wide: { time: 3 } }
  const previous = { ...first, level: 'wedge', feet, turns: [] }
  const latest = {
    ...previous,
    id: 'latest',
    follow: previous.id,
    feet: { narrow: { time: 2 }, wide: { time: 4 } }
  }
  const views = pairedMoments(previous, latest)
  assert.deepEqual(
    views.map((v) => v.key),
    ['narrow', 'wide']
  )
  assert.deepEqual(targetTimes(views[1], 50), [3, 4])
})
