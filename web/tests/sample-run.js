import { clamp, center, projection, range, round } from '../src/math.js'
import { reportOf } from '../src/motion.js'

// An authored, articulated illustration, deliberately unequal in tempo.
// It has no camera footage and is never a measurement or a saved snow day.
const width = 960,
  height = 650
const lengths = [1.4, 2.9, 1.7, 2.8, 1.6, 2.9, 1.7, 2.8, 1.7, 1.3]
const end = round(lengths.reduce((a, b) => a + b))
function skier(t) {
  let phase = 0
  for (const span of lengths) {
    phase += clamp(t / span, 0, 1) * Math.PI
    t -= span
  }
  const lean = Math.sin(phase),
    across = Math.cos(phase)
  const x = 480 + across * 198
  const y = 512 + 12 * Math.sin(2 * phase)
  const size = 1 - 0.06 * lean ** 2
  const dx = lean * 100,
    dy = 196 * size
  const pair = (px, py, w, d = 0) => [
    [px - w, py - d],
    [px + w, py + d]
  ]
  const shoulders = [x + dx, y - dy]
  const points = [
    [x + dx * 1.01, y - dy - 39],
    ...pair(...shoulders, 39, lean * 8),
    ...pair(x + dx * 0.89, y - dy + 35, 58, lean * 6),
    ...pair(x + dx * 0.79, y - dy + 60, 75, lean * 8),
    ...pair(x + dx * 0.84, y - 115 * size, 20, lean * 6),
    ...pair(x + dx * 0.45, y - 65 * size, 23, lean * 11),
    ...pair(x, y, 27, lean * 5)
  ]
  return { points, across, lean: projection(shoulders, [x, y]) }
}
export function demoReport() {
  const records = range(Math.round(end * 10)).map((i) => {
    const t = i / 10
    if (t >= 10.9 && t < 11.2) return { t, pts: t, reason: 'occluded' }
    const { points, lean } = skier(t)
    return { t, pts: t, lean: round(lean, 2), p: points.map(([x, y]) => [x / width, y / height, 1]) }
  })
  return { ...reportOf({ records, start: 0, end, width, height, fps: 10 }), demo: true }
}
export function drawSample(ctx, t) {
  const { points: p, across } = skier(t)
  const line = (a, b, c, w) => {
    ctx.strokeStyle = c
    ctx.lineWidth = w
    ctx.beginPath()
    ctx.moveTo(...a)
    ctx.lineTo(...b)
    ctx.stroke()
  }
  const dot = ([x, y], r, c) => {
    ctx.beginPath()
    ctx.arc(x, y, r, 0, 2 * Math.PI)
    ctx.fillStyle = c
    ctx.fill()
  }
  const shape = (list, c) => {
    ctx.beginPath()
    list.forEach(([x, y], i) => (i ? ctx.lineTo(x, y) : ctx.moveTo(x, y)))
    ctx.closePath()
    ctx.fillStyle = c
    ctx.fill()
  }
  const navy = '#103243',
    ink = '#072331',
    sky = '#b6d8e1',
    ice = '#eff7f8',
    orange = '#e24f1b'
  ctx.save()
  ctx.scale(ctx.canvas.width / width, ctx.canvas.height / height)
  ctx.fillStyle = sky
  ctx.fillRect(0, 0, width, height)
  dot([686, 93], 58, '#fff0d2')
  shape(
    [
      [0, 126],
      [110, 18],
      [265, 125],
      [416, 41],
      [559, 130],
      [685, 84],
      [788, 160],
      [960, 42],
      [960, 230],
      [0, 230]
    ],
    '#638f9e'
  )
  shape(
    [
      [48, 82],
      [110, 18],
      [265, 125],
      [135, 64],
      [154, 93],
      [93, 57]
    ],
    '#f3fafb'
  )
  shape(
    [
      [338, 85],
      [416, 41],
      [550, 124],
      [433, 73],
      [469, 111],
      [399, 72]
    ],
    ice
  )
  shape(
    [
      [783, 165],
      [960, 42],
      [960, 109],
      [929, 85],
      [862, 162],
      [893, 108]
    ],
    ice
  )
  shape(
    [
      [0, 113],
      [351, 160],
      [830, 130],
      [960, 104],
      [960, 650],
      [0, 650]
    ],
    ice
  )
  shape(
    [
      [0, 242],
      [190, 181],
      [0, 146]
    ],
    '#dae9ee'
  )
  shape(
    [
      [320, 650],
      [960, 332],
      [960, 650]
    ],
    '#deedf3'
  )
  for (let i = 0; i < 72; i++) {
    const x = (i * 19) % 960
    if (x > 365 && x < 620) continue
    const h = 33 + ((i * 31) % 62)
    const y = 151 + Math.abs(x - 480) * 0.065 + 17 * Math.sin(x * 0.03)
    shape(
      [
        [x - h * 0.26, y],
        [x, y - h],
        [x + h * 0.28, y]
      ],
      i % 2 ? '#356575' : '#598390'
    )
    shape(
      [
        [x - h * 0.18, y - h * 0.31],
        [x, y - h],
        [x + h * 0.17, y - h * 0.34],
        [x, y - h * 0.49]
      ],
      '#cde0e2'
    )
  }
  ctx.lineCap = 'round'
  for (let i = 0; i < 27; i++) {
    const d = ((t * 0.17 + i / 27) % 1) ** 2
    const x = ((i * 137) % 880) + 40
    const y = 190 + d * 490
    line([x, y], [x - 17 - 65 * d, y + 6 * d], '#c4dce4', 2 + d)
  }
  for (const side of [-1, 1]) {
    let last
    const duration = Math.min(t, 6)
    for (let j = 0; j <= 80; j++) {
      const dt = (duration * j) / 80
      const q = skier(t - dt).points
      const pos = q[side === -1 ? 11 : 12]
      const z = 1 / (1 + 0.31 * dt)
      const at = [480 + (pos[0] - 480) * z, 155 + (pos[1] - 155) * z]
      if (last) line(last, at, '#c7dce1', 5 * z)
      last = at
    }
  }
  const mid = center(p[11], p[12])
  ctx.save()
  ctx.translate(mid[0], mid[1] + 15)
  ctx.rotate(0.12)
  ctx.fillStyle = '#aacbd8'
  ctx.beginPath()
  ctx.ellipse(48, 0, 111, 12, 0, 0, Math.PI * 2)
  ctx.fill()
  ctx.restore()
  for (const i of [0, 1]) {
    const s = i ? 1 : -1
    const [x, y] = p[11 + i]
    const tilt = -Math.sqrt(Math.max(0, 1 - across ** 2)) * Math.sign(p[0][0] - mid[0])
    const nose = [x + tilt * 61, y + 38],
      tail = [x - tilt * 52, y - 19]
    line(tail, nose, ink, 14)
    line(tail, nose, orange, 7)
    line(p[i + 7], p[i + 9], navy, 34)
    line(p[i + 9], p[i + 11], i ? '#1a4355' : navy, 29)
    line([x, y - 14], [x + tilt * 8, y + 5], ink, 22)
    const bottom = [p[i + 5][0] + s * 52, y + (i ? 4 : -13)]
    line(p[i + 5], bottom, '#496573', 4)
    line([bottom[0] - 7, bottom[1] - 7], [bottom[0] + 7, bottom[1] - 7], ink, 3)
  }
  const neck = center(p[1], p[2])
  const seat = center(p[7], p[8])
  line(neck, seat, '#a32e13', 75)
  shape([p[1], p[2], [seat[0] + 35, seat[1]], [seat[0] - 35, seat[1]]], orange)
  line(neck, seat, '#b93d14', 3)
  for (const i of [0, 1]) {
    line(p[i + 1], p[i + 3], '#f36825', 29)
    line(p[i + 3], p[i + 5], orange, 24)
    dot(p[i + 5], 14, ink)
  }
  const [hx, hy] = p[0]
  dot([hx, hy + 8], 27, navy)
  dot([hx, hy - 6], 28, ink)
  line([hx - 22, hy + 1], [hx + 22, hy + 1], ice, 15)
  line([hx - 15, hy + 3], [hx + 15, hy + 3], '#f77b32', 12)
  ctx.restore()
}
