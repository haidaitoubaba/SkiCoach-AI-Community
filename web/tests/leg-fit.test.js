import test from 'node:test'
import assert from 'node:assert/strict'
import { fitLegs } from '../src/leg-fit.js'

// One model reading from the labelled set and the corrected joints computed
// independently when the map was fitted.
const read = [[649.965, 256.582, 0.699], [682.79, 256.483, 0.762], [628.752, 292.253, 0.849], [733.042, 249.811, 0.657], [600.806, 331.857, 0.813], [773.577, 257.46, 0.683], [601.657, 363.723, 0.828], [711.776, 313.53, 0.607], [680.887, 330.901, 0.65], [782.311, 352.104, 0.62], [669.32, 328.948, 0.663], [866.363, 377.232, 0.688], [730.189, 380.186, 0.76]]
const fitted = [[649.965, 256.582, 0.699], [682.79, 256.483, 0.762], [628.752, 292.253, 0.849], [733.042, 249.811, 0.657], [600.806, 331.857, 0.813], [773.577, 257.46, 0.683], [601.657, 363.723, 0.828], [716.033, 317.702, 0.607], [689.329, 336.045, 0.65], [781.258, 353.557, 0.62], [669.995, 328.017, 0.663], [878.433, 382.747, 0.688], [740.491, 384.757, 0.76]]

test('the leg correction reproduces the fitted map and leaves other joints alone', () => {
  const out = fitLegs(read)
  for (let k = 0; k < 13; k++) {
    for (const d of [0, 1]) assert.ok(Math.abs(out[k][d] - fitted[k][d]) < 0.02, 'joint ' + k)
    assert.equal(out[k][2], read[k][2])
  }
  for (const k of [0, 1, 2, 3, 4, 5, 6]) assert.deepEqual(out[k], read[k])
  assert.notDeepEqual(out[9], read[9])
})
test('a body too small to judge is returned unchanged', () => {
  const tiny = read.map(([x, y, v]) => [x / 40, y / 40, v])
  assert.deepEqual(fitLegs(tiny), tiny)
})
