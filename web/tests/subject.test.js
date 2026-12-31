import test from 'node:test'
import assert from 'node:assert/strict'
import { chooseSubject, candidates, colourOf } from '../src/subject.js'

const W = 432,
  H = 768,
  fps = 30
const red = [200, 40, 40, 60, 60, 70],
  black = [20, 20, 25, 25, 25, 30],
  white = [235, 235, 240, 40, 40, 50]
const box = (x, y, h, colour, seen = true) => ({ x, y, w: 0.4 * h, h, s: 0.8, seen, colour })
// A skier linking turns down the middle while the camera stays still.
const skier = (i, colour = red) => box(216 + 90 * Math.sin(i / 14), 300 + i * 0.6, 60 + i * 0.1, colour)
function clip(n, people) {
  return Array.from({ length: n }, (_, i) => ({
    boxes: people.flatMap((p) => p(i) ?? []),
    shift: i ? [1, 0, 0, 0] : null,
    cut: false,
    held: false
  }))
}
const on = (path, i, b) => path[i] && Math.hypot(path[i].box[0] - b.x, path[i].box[1] - b.y) < 0.3 * b.h

test('the moving skier is chosen over a larger person standing in front', () => {
  const stander = () => box(120, 560, 190, black)
  const frames = clip(240, [skier, stander])
  const r = chooseSubject(frames, W, H, fps)
  for (let i = 0; i < 240; i++) assert.ok(on(r.path, i, skier(i)), 'frame ' + i)
  assert.equal(r.ask, null)
})

test('a tap overrides the automatic choice', () => {
  const stander = () => box(120, 560, 190, black)
  const frames = clip(120, [skier, stander])
  const r = chooseSubject(frames, W, H, fps, [40, 122, 565])
  for (const i of [0, 40, 119]) assert.ok(on(r.path, i, stander()))
  assert.equal(chooseSubject(frames, W, H, fps, [40, 400, 100]), null)
})

test('a skier hidden for a second is picked up again and the hidden frames are only bridged', () => {
  const hidden = (i) => (i >= 90 && i < 120 ? null : skier(i))
  const r = chooseSubject(clip(240, [hidden]), W, H, fps)
  assert.ok(on(r.path, 89, skier(89)) && on(r.path, 130, skier(130)))
  assert.equal(r.path[100].observed, false)
  assert.equal(r.count, 210)
})

test('the path does not hand over to someone dressed differently', () => {
  // The skier leaves after four seconds. Another person skis past later.
  const first = (i) => (i < 120 ? skier(i) : null)
  const later = (i) => (i >= 135 ? box(60 + (i - 135) * 2, 250 + (i - 135), 58, black) : null)
  const r = chooseSubject(clip(240, [first, later]), W, H, fps)
  assert.ok(on(r.path, 100, skier(100)))
  assert.ok(r.path.slice(135).every((p) => !p))
})

test('walking through a group in small hops does not replace the skier', () => {
  // Three people stand in a row next to where the skier waits, then sets off.
  const waiting = (i) => (i < 60 ? box(150, 340, 42, white) : box(150 + (i - 60) * 1.5 + 40 * Math.sin((i - 60) / 12), 340 + (i - 60) * 0.8, 42, white))
  const group = [0, 1, 2].map((k) => (i) => box(200 + 26 * k + (i < 60 ? -i * 0.2 : -12), 345, 24, black))
  const r = chooseSubject(clip(300, [waiting, ...group]), W, H, fps)
  for (const i of [0, 30, 59, 61, 150, 299]) assert.ok(on(r.path, i, waiting(i)), 'frame ' + i)
})

test('two equally plausible skiers lead to a question, a passer-by does not', () => {
  const twin = (i) => box(216 - 90 * Math.sin(i / 14), 330 + i * 0.6, 60 + i * 0.1, white)
  const both = chooseSubject(clip(240, [skier, twin]), W, H, fps)
  assert.ok(both.ask)
  const passer = (i) => (i > 100 && i < 150 ? box(40 + (i - 100) * 7, 600, 150, black) : null)
  assert.equal(chooseSubject(clip(240, [skier, passer]), W, H, fps).ask, null)
})

test('a silhouette inside a detected person is the same candidate', () => {
  const list = candidates([[100, 100, 140, 200, 0.9]], [
    [120, 150, 90, 2],
    [300, 150, 40, 1.5]
  ])
  assert.equal(list.length, 2)
  assert.deepEqual([list[0].seen, list[1].seen], [true, false])
})

test('clothing colour is sampled from the jacket and the trousers', () => {
  const w = 20,
    h = 40,
    rgba = new Uint8ClampedArray(w * h * 4)
  for (let y = 0; y < h; y++)
    for (let x = 0; x < w; x++) rgba.set(y < 20 ? [200, 10, 10, 255] : [10, 10, 200, 255], 4 * (y * w + x))
  assert.deepEqual(colourOf(rgba, w, h, [10, 20, 10, 40]), [200, 10, 10, 10, 10, 200])
})
