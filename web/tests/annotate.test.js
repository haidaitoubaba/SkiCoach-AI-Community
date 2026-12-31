import test from 'node:test'
import assert from 'node:assert/strict'
import { shapeOf } from '../src/annotate.js'
import { channels } from '../src/kinematics.js'

// A skier leaning to screen right, every joint visible. Head, shoulders, elbows, wrists, hips, knees, ankles.
const pose = [[230, 60], [205, 100], [255, 104], [190, 150], [275, 150], [180, 195], [290, 190], [200, 200], [240, 204], [185, 280], [235, 284], [160, 360], [215, 364]].map(([x, y]) => [x, y, 1])

test('every one of the 31 measures has a marking to draw', () => {
  assert.equal(channels.length, 31)
  for (const key of channels) {
    const shape = shapeOf(key, pose)
    assert.ok(shape && shape.lines.length, key + ' has no marking')
  }
})
test('inside and outside follow the lean, left and right follow the boots', () => {
  // Leaning right: the inside leg is the right one on screen.
  assert.deepEqual(shapeOf('innerKnee', pose).lines[0].at, pose[10])
  assert.deepEqual(shapeOf('outerKnee', pose).lines[0].at, pose[9])
  assert.deepEqual(shapeOf('kneeL', pose).lines[0].at, pose[9])
  assert.deepEqual(shapeOf('hipR', pose).lines[0].at, pose[8])
})
test('a hidden joint leaves the measure unmarked', () => {
  const hidden = pose.map((p, i) => (i === 9 ? [p[0], p[1], 0.2] : p))
  assert.equal(shapeOf('kneeL', hidden), false)
  assert.ok(shapeOf('kneeR', hidden))
})
