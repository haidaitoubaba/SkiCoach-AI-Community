import { clamp, distance, median, range, issue } from './math.js'

// A low-resolution guide pass locates and follows silhouettes. These boxes
// only choose which pixels reach the pose model. They never produce readings.
export class SnowFinder {
  constructor(w, h) {
    this.w = w
    this.h = h
    const n = w * h
    this.grey = new Uint8Array(n)
    this.mask = new Uint8Array(n)
    this.scratch = new Uint8Array(n)
    this.todo = new Int32Array(n)
    this.histogram = new Uint32Array(256)
  }
  find(data) {
    const { w, h, histogram, grey } = this
    histogram.fill(0)
    let changes = 0,
      diff = 0
    for (let j = 0, i = 0; i < grey.length; i++, j += 4) {
      const value = (data[j] * 77 + data[j + 1] * 150 + data[j + 2] * 29) >> 8
      const delta = Math.abs(value - grey[i])
      if (delta > 12) changes++
      diff += delta
      grey[i] = value
      if ((i & 15) === 0) histogram[value]++
    }
    let snow = 0,
      goal = (0.7 * grey.length) / 16
    for (; snow < 255 && (goal -= histogram[snow]) > 0; snow++) {}
    const candidates = []
    if (snow > 40) {
      this.components(Math.min(190, snow * 0.69), snow, false, candidates)
      this.components(Math.min(54, snow * 0.27), snow, true, candidates)
    }
    const boxes = []
    for (const b of candidates.sort((a, b) => b[3] - a[3])) {
      if (!boxes.some((x) => Math.abs(Math.log(x[2] / b[2])) < 0.22 && distance(x, b) < 0.16 * b[2]))
        boxes.push(b)
      if (boxes.length === 14) break
    }
    return { boxes, snow, changed: changes / (w * h), diff: diff / (w * h) }
  }

  components(threshold, snow, legs, out) {
    const { w, h, grey, mask, scratch, todo } = this
    const n = w * h
    // Binary opening with a 2x2 neighbourhood. Ignore the outside border.
    for (let i = 0; i < n - w - 1; i++) {
      scratch[i] =
        grey[i] < threshold &&
        grey[i + 1] < threshold &&
        grey[i + w] < threshold &&
        grey[i + w + 1] < threshold
          ? 1
          : 0
    }
    mask.fill(0)
    for (let i = w + 1; i < n - w - 1; i++)
      mask[i] = scratch[i] | scratch[i - 1] | scratch[i - w] | scratch[i - w - 1]
    for (let i = w; i < n; i += w) mask[i] = mask[i - 1] = 0
    // A small closing joins a light belt or the gap between two boots.
    if (!legs) {
      for (let i = w + 1; i < n - w - 1; i++)
        scratch[i] = mask[i] | mask[i - 1] | mask[i + 1] | mask[i - w] | mask[i + w]
      for (let i = w + 1; i < n - w - 1; i++)
        mask[i] = scratch[i] & scratch[i - 1] & scratch[i + 1] & scratch[i - w] & scratch[i + w]
      for (let i = w; i < n; i += w) mask[i] = mask[i - 1] = 0
    }
    for (let i = w + 1; i < n - w - 1; i++) {
      if (!mask[i]) continue
      let min = w,
        max = 0,
        bottom = 0,
        area = 1
      const top = (i / w) | 0
      todo[0] = i
      mask[i] = 0
      for (let j = 0; j < area; j++) {
        const k = todo[j],
          y = (k / w) | 0,
          x = k - y * w
        min = Math.min(min, x)
        max = Math.max(max, x)
        bottom = Math.max(bottom, y)
        for (let a = k - w; a <= k + w; a += w) {
          if (mask[a - 1]) {
            todo[area++] = a - 1
            mask[a - 1] = 0
          }
          if (mask[a]) {
            todo[area++] = a
            mask[a] = 0
          }
          if (mask[a + 1]) {
            todo[area++] = a + 1
            mask[a + 1] = 0
          }
        }
      }
      const bw = max - min + 1,
        bh = bottom - top + 1,
        aspect = bw / bh
      if (
        bh < Math.max(8, h * 0.017) ||
        bh > h * (legs ? 0.46 : 0.92) ||
        aspect < 0.13 ||
        aspect > (legs ? 1.45 : 1.7) ||
        area < bw * bh * (legs ? 0.16 : 0.09) ||
        min < 2 ||
        top < 2 ||
        max >= w - 2 ||
        bottom >= h - 2
      )
        continue
      const x = (min + max + 1) / 2,
        y = top + bh * (legs ? 0.13 : 0.5)
      const center = Math.hypot((x / w - 0.5) * 0.82, y / h - 0.5)
      if (legs) {
        if (center > 0.41) continue
        let white = 0,
          count = 0
        const x1 = Math.max(0, Math.floor(x - bh * 0.5)),
          x2 = Math.min(w, Math.ceil(x + bh * 0.5))
        for (let row = bottom + 2; row < Math.min(h, bottom + 4 + bh * 0.44); row += 2) {
          for (let k = row * w + x1; k < row * w + x2; k += 2) {
            if (grey[k] > snow * 0.78) white++
            count++
          }
        }
        if (!count || white / count < 0.68) continue
        out.push([x, y, bh * 1.74, 1.85 - 4.7 * center])
      } else {
        const score = 2.45 - 4.7 * center - 0.8 * Math.abs(aspect - 0.49) + 0.24 * Math.min(1, bh / 46)
        if (score > 0.25) out.push([x, y, bh, score])
      }
    }
  }
}

function penalizePrint(rows, height) {
  const still = rows.map((boxes, i) =>
    boxes.map((p) => {
      if (p[2] >= 0.16 * height) return false
      let sightings = 0
      for (let j = Math.max(0, i - 5); j < Math.min(rows.length, i + 6); j++) {
        if (
          rows[j].some(
            (q) => distance(p, q) < Math.max(1.1, 0.065 * p[2]) && Math.abs(p[2] - q[2]) < 0.18 * p[2]
          )
        )
          sightings++
      }
      return sightings >= 7
    })
  )
  if (still.filter((bs) => bs.filter(Boolean).length >= 4).length < Math.max(4, 0.1 * rows.length))
    return rows
  return rows.map((bs, i) =>
    bs.map(([x, y, h, s, t], j) => [
      x,
      y,
      h,
      s + 2.8 * Math.min(0.35, h / height) - (still[i][j] ? 1.25 : 0),
      t
    ])
  )
}

export function follow(observations, width, height, seed = null, fps = 10) {
  const rows = penalizePrint(
    observations.map((r) => r.boxes),
    height
  )
  let aim = -1
  if (seed) {
    const [i, x, y] = seed
    aim = [i, i - 1, i + 1].find((k) =>
      rows[k]?.some((b) => distance(b, [x, y]) < (k === i ? 0.65 : 0.36) * b[2])
    )
    if (aim === undefined) throw issue('point')
  }
  const routes = []
  let best = null
  for (let i = 0; i < rows.length; i++) {
    const here = []
    for (const box of rows[i]) {
      let prev = null,
        high = 0
      for (let k = Math.max(0, i - 2 * fps); k < i; k++) {
        const dt = ((i - k) * 10) / fps
        for (const choice of routes[k]) {
          const d = distance(box, choice.box) / Math.max(box[2], choice.box[2])
          const size = Math.abs(Math.log(box[2] / choice.box[2]))
          if (d > Math.min(1.8, 0.62 * dt + 0.18) || size > 0.44 + 0.065 * dt) continue
          const paired = box[3] > 5 && choice.box[3] > 5
          if (dt > 10 && !paired) continue
          const value = choice.score - 0.75 * d - 1.35 * size - (paired ? 0.38 : 0.65) * (dt - 1)
          if (value > high) {
            high = value
            prev = choice
          }
        }
      }
      let score = high + box[3]
      if (i === aim) {
        const d = distance(box, seed.slice(1)) / box[2]
        if (d < 0.65) score += 10000 - 100 * d
      }
      const current = { i, box, score, prev }
      here.push(current)
      if (!best || current.score > best.score) best = current
    }
    routes.push(here)
  }
  if (seed && (!best || best.score < 9000)) throw issue('point')
  const nodes = []
  for (let cursor = best; cursor; cursor = cursor.prev) nodes.push(cursor)
  nodes.reverse()
  if (nodes.length < Math.ceil(0.75 * fps)) return null
  const smooth = nodes.map((p, i) => median(nodes.slice(Math.max(0, i - 2), i + 3).map((q) => q.box[2])))
  const fixed = nodes.map(({ i, box }, j) => ({
    i,
    x: box[0],
    y: box[1],
    theta: box[4],
    h: 0.5 * smooth[j] + 0.25 * (smooth[j - 1] ?? smooth[j]) + 0.25 * (smooth[j + 1] ?? smooth[j])
  }))
  let next = 0
  const path = range(rows.length).map((i) => {
    while (next + 1 < fixed.length && fixed[next].i < i) next++
    const a = fixed[Math.max(0, next - 1)],
      b = fixed[next]
    const z = clamp((i - a.i) / Math.max(b.i - a.i, 1), 0, 1)
    const mix = (p, q) => p + (q - p) * z
    const gap = Math.min(Math.abs(i - b.i), Math.abs(i - a.i)) > 0.22 * fps
    return {
      box: [mix(a.x, b.x), mix(a.y, b.y), mix(a.h, b.h)],
      gap,
      observed: i === b.i,
      theta: i === b.i ? b.theta : null
    }
  })
  return { path, first: fixed[0].i, last: fixed.at(-1).i, count: nodes.length }
}
