import { T } from './ui.js'
import { asPercent } from './kinematics.js'

// On-video marking for one selected measure, in the look people already know:
// teal bones, a yellow measured line, a white dashed baseline, an orange arc
// and a dark tag beside each joint. Everything is sized by `u`, one screen
// pixel, so it reads the same on a phone and on a zoomed picture.
const ink = '#0a2337',
  yellow = '#ffec47',
  teal = '#58ecdc',
  orange = '#ff963b'
const mid = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]
const far = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1])
const seen = (...ps) => ps.every((p) => p && p[2] >= 0.55)

const partName = () => ({
  shoulder: T('肩', 'Shoulder'),
  hip: T('髋', 'Hip'),
  knee: T('膝', 'Knee'),
  ankle: T('踝', 'Ankle'),
  wrist: T('腕', 'Wrist')
})

// Which leg a key means. Left and right follow the boots on screen, inside
// and outside follow the lean, exactly as the numbers are computed.
function legOf(key, p) {
  const l = p[11][0] < p[12][0] ? 0 : 1
  const leanRight = p[1][0] + p[2][0] > p[11][0] + p[12][0]
  const inside = leanRight ? 1 - l : l
  if (/^inner/.test(key)) return inside
  if (/^outer/.test(key)) return 1 - inside
  return key.endsWith('L') ? l : 1 - l
}

// What to draw for a key: `tilt` a line against the vertical, `level` a line
// against the horizontal, `joint` the opening at a joint, `span` a distance.
export function shapeOf(key, p) {
  const a = mid(p[1], p[2]),
    b = mid(p[7], p[8]),
    c = mid(p[11], p[12])
  const ok = (ids) => seen(...ids.map((i) => p[i]))
  const leg = (n) => ({ s: p[1 + n], h: p[7 + n], k: p[9 + n], t: p[11 + n], ids: [7 + n, 9 + n, 11 + n] })
  const tilt = (from, to, tags, ids) => ok(ids) && { kind: 'tilt', lines: [{ from, to, tags }] }
  const both = (fn) => {
    const lines = [0, 1].map(fn).filter(Boolean)
    return lines.length ? { kind: lines[0].kind, lines: lines.flatMap((x) => x.lines) } : null
  }
  switch (key) {
    case 'body':
      return tilt(c, a, ['ankle', 'shoulder'], [1, 2, 11, 12])
    case 'trunk':
      return tilt(b, a, ['hip', 'shoulder'], [1, 2, 7, 8])
    case 'lower':
      return tilt(c, b, ['ankle', 'hip'], [7, 8, 11, 12])
    case 'break':
      return ok([1, 2, 7, 8, 11, 12]) && { kind: 'bend', lines: [{ root: c, from: b, to: a, tags: ['ankle', 'hip', 'shoulder'] }] }
    case 'shoulder':
      return ok([1, 2]) && { kind: 'level', lines: [{ from: p[1], to: p[2], tags: ['shoulder', 'shoulder'] }] }
    case 'hipLine':
      return ok([7, 8]) && { kind: 'level', lines: [{ from: p[7], to: p[8], tags: ['hip', 'hip'] }] }
    case 'rollDifference':
      return (
        ok([1, 2, 7, 8]) && {
          kind: 'level',
          lines: [
            { from: p[1], to: p[2], tags: ['shoulder', 'shoulder'] },
            { from: p[7], to: p[8], tags: ['hip', 'hip'] }
          ]
        }
      )
    case 'ankleSpan':
      return ok([11, 12]) && { kind: 'span', lines: [{ from: p[11], to: p[12], tags: ['ankle', 'ankle'] }] }
    case 'kneeSpan':
      return ok([9, 10]) && { kind: 'span', lines: [{ from: p[9], to: p[10], tags: ['knee', 'knee'] }] }
    case 'wristDrop':
      return ok([5, 6]) && { kind: 'drop', lines: [{ from: p[5], to: p[6], tags: ['wrist', 'wrist'] }] }
    case 'hipHeight':
      return ok([7, 8, 11, 12]) && { kind: 'height', lines: [{ from: b, to: c, tags: ['hip', 'ankle'] }] }
    case 'reachRatio':
      return ok([7, 8, 11, 12]) && { kind: 'reach', lines: [{ from: b, to: c, tags: ['hip', 'ankle'] }] }
    case 'lengthGap':
    case 'outsideGap':
      return both((n) => ok(leg(n).ids) && { kind: 'reach', lines: [{ from: leg(n).h, to: leg(n).t, tags: ['hip', 'ankle'], alt: n === 1 }] })
    case 'convergence':
    case 'shinMean':
      return both((n) => ok([9 + n, 11 + n]) && { kind: 'tilt', lines: [{ from: leg(n).t, to: leg(n).k, tags: ['ankle', 'knee'], alt: n === 1 }] })
    case 'kneeDifference':
      return both((n) => ok(leg(n).ids) && { kind: 'joint', lines: [{ a: leg(n).h, at: leg(n).k, b: leg(n).t, tags: ['hip', 'knee', 'ankle'], alt: n === 1 }] })
  }
  const n = legOf(key, p),
    g = leg(n)
  if (/knee/i.test(key)) return ok(g.ids) && { kind: 'joint', lines: [{ a: g.h, at: g.k, b: g.t, tags: ['hip', 'knee', 'ankle'] }] }
  if (/hip/i.test(key)) return ok([1 + n, 7 + n, 9 + n]) && { kind: 'joint', lines: [{ a: g.s, at: g.h, b: g.k, tags: ['shoulder', 'hip', 'knee'] }] }
  if (/shin|inward/i.test(key)) return ok([9 + n, 11 + n]) && { kind: 'tilt', lines: [{ from: g.t, to: g.k, tags: ['ankle', 'knee'] }] }
  return null
}

export function bones(ctx, p, links, u) {
  ctx.save()
  ctx.lineCap = 'round'
  for (const [i, j] of links) {
    if (!seen(p[i], p[j])) continue
    for (const [color, width] of [
      ['#0b213a9e', 4.4 * u],
      [teal, 2.2 * u]
    ]) {
      ctx.strokeStyle = color
      ctx.lineWidth = width
      ctx.beginPath()
      ctx.moveTo(p[i][0], p[i][1])
      ctx.lineTo(p[j][0], p[j][1])
      ctx.stroke()
    }
  }
  for (const q of p.slice(1)) {
    if (!seen(q)) continue
    ctx.beginPath()
    ctx.arc(q[0], q[1], 3.2 * u, 0, Math.PI * 2)
    ctx.fillStyle = teal
    ctx.fill()
    ctx.strokeStyle = '#142d40'
    ctx.lineWidth = 1.2 * u
    ctx.stroke()
  }
  ctx.restore()
}

// Draws the selected measure. `box` is the visible rectangle in the same
// coordinates as the points, so tags stay on screen when the picture is zoomed.
export function annotate(ctx, p, key, u, box, labels = true) {
  const shape = shapeOf(key, p)
  if (!shape) return false
  const names = partName()
  ctx.save()
  ctx.lineCap = 'round'
  const stroke = (a, b, color, dash) => {
    ctx.setLineDash(dash ? dash.map((d) => d * u) : [])
    for (const [c, w] of [
      [ink, 7.5 * u],
      [color, 3.8 * u]
    ]) {
      ctx.strokeStyle = c
      ctx.lineWidth = w
      ctx.beginPath()
      ctx.moveTo(a[0], a[1])
      ctx.lineTo(b[0], b[1])
      ctx.stroke()
    }
    ctx.setLineDash([])
  }
  const dot = (q, color = yellow) => {
    ctx.beginPath()
    ctx.arc(q[0], q[1], 5.6 * u, 0, Math.PI * 2)
    ctx.fillStyle = color
    ctx.fill()
    ctx.lineWidth = 2.5 * u
    ctx.strokeStyle = ink
    ctx.stroke()
  }
  const arc = (at, from, to, fill = true) => {
    const angle = (q) => Math.atan2(q[1] - at[1], q[0] - at[0])
    const start = angle(from),
      diff = angle(to) - start,
      sweep = Math.atan2(Math.sin(diff), Math.cos(diff))
    const r = Math.min(45 * u, far(at, from) * 0.7, far(at, to) * 0.7)
    if (fill) {
      ctx.beginPath()
      ctx.moveTo(at[0], at[1])
      ctx.arc(at[0], at[1], r, start, start + sweep, sweep < 0)
      ctx.closePath()
      ctx.fillStyle = '#ffdd0080'
      ctx.fill()
    }
    ctx.beginPath()
    ctx.arc(at[0], at[1], r, start, start + sweep, sweep < 0)
    ctx.strokeStyle = ink
    ctx.lineWidth = 7.5 * u
    ctx.stroke()
    ctx.strokeStyle = orange
    ctx.lineWidth = 4.4 * u
    ctx.stroke()
  }
  const tags = []
  const tag = (q, name, dir) => labels && tags.push({ q, text: names[name], dir })
  const centre = mid(mid(p[1], p[2]), mid(p[11], p[12]))
  const away = (q) => (q[0] < centre[0] ? -1 : 1)
  for (const l of shape.lines) {
    const color = l.alt ? '#47fff0' : yellow
    if (shape.kind === 'tilt') {
      const up = [l.from[0], l.from[1] - Math.max(60 * u, far(l.from, l.to) * 1.05)]
      stroke(l.from, up, 'white', [9, 8])
      stroke(l.from, l.to, color)
      arc(l.from, up, l.to)
      dot(l.from, color)
      dot(l.to, color)
      if (shape.lines.length === 1) {
        tag(l.from, l.tags[0], l.to[0] > l.from[0] ? -1 : 1)
        tag(l.to, l.tags[1], l.to[0] > l.from[0] ? 1 : -1)
      }
    } else if (shape.kind === 'bend') {
      const d = far(l.root, l.from) || 1
      const on = [l.from[0] + ((l.from[0] - l.root[0]) / d) * 75 * u, l.from[1] + ((l.from[1] - l.root[1]) / d) * 75 * u]
      stroke(l.root, l.from, 'white')
      stroke(l.from, on, 'white', [9, 8])
      stroke(l.from, l.to, color)
      arc(l.from, on, l.to)
      for (const q of [l.root, l.from, l.to]) dot(q)
      tag(l.root, l.tags[0], away(l.root))
      tag(l.from, l.tags[1], l.to[0] > l.from[0] ? -1 : 1)
      tag(l.to, l.tags[2], l.to[0] > l.from[0] ? 1 : -1)
    } else if (shape.kind === 'level') {
      const [a, b] = l.from[0] <= l.to[0] ? [l.from, l.to] : [l.to, l.from]
      const flat = [a[0] + Math.max(60 * u, far(a, b) * 1.1), a[1]]
      stroke(a, flat, 'white', [9, 8])
      stroke(a, b, color)
      arc(a, flat, b)
      dot(a)
      dot(b)
      tag(a, l.tags[0], -1)
      tag(b, l.tags[1], 1)
    } else if (shape.kind === 'joint') {
      stroke(l.at, l.a, color)
      stroke(l.at, l.b, color)
      arc(l.at, l.a, l.b, false)
      dot(l.a, color)
      dot(l.b, color)
      dot(l.at, color)
      if (shape.lines.length === 1) {
        const dir = away(l.at)
        tag(l.a, l.tags[0], dir)
        tag(l.at, l.tags[1], dir)
        tag(l.b, l.tags[2], dir)
      }
    } else if (shape.kind === 'span' || shape.kind === 'drop') {
      const side = shape.kind === 'drop'
      const offset = side ? Math.max(l.from[0], l.to[0]) + 26 * u : Math.max(l.from[1], l.to[1]) + 28 * u
      const foot = (q) => (side ? [offset, q[1]] : [q[0], offset])
      for (const q of [l.from, l.to]) stroke(q, foot(q), 'white', [8, 7])
      stroke(foot(l.from), foot(l.to), color)
      dot(l.from)
      dot(l.to)
      tag(l.from, l.tags[0], l.from[0] < l.to[0] ? -1 : 1)
      tag(l.to, l.tags[1], l.from[0] < l.to[0] ? 1 : -1)
    } else if (shape.kind === 'height') {
      const x = l.from[0] + (l.from[0] < centre[0] ? -52 : 52) * u
      for (const q of [l.from, l.to]) stroke(q, [x, q[1]], 'white', [8, 7])
      stroke([x, l.from[1]], [x, l.to[1]], color)
      stroke(l.from, l.to, '#5af8ff', [10, 6])
      dot(l.from)
      dot(l.to)
      tag(l.from, l.tags[0], x < l.from[0] ? 1 : -1)
      tag(l.to, l.tags[1], x < l.from[0] ? 1 : -1)
    } else if (shape.kind === 'reach') {
      stroke(l.from, l.to, color)
      dot(l.from, color)
      dot(l.to, color)
      if (shape.lines.length === 1) {
        tag(l.from, l.tags[0], away(l.from))
        tag(l.to, l.tags[1], away(l.to))
      }
    }
  }
  // Tags last, so no line runs across the words.
  const size = (/[a-z]/i.test(names.hip) ? 15 : 19) * u
  ctx.font = 'bold ' + size + 'px system-ui, sans-serif'
  ctx.textBaseline = 'middle'
  ctx.textAlign = 'left'
  const placed = []
  for (const t of tags) {
    const width = ctx.measureText(t.text).width + 10 * u,
      height = size * 1.45
    const lead = 26 * u
    let x = t.dir > 0 ? t.q[0] + lead : t.q[0] - lead - width
    x = Math.max(box.x + 3 * u, Math.min(box.x + box.w - width - 3 * u, x))
    let y = Math.max(box.y + height, Math.min(box.y + box.h - height, t.q[1]))
    while (placed.some((r) => Math.abs(r.x - x) < Math.max(r.width, width) && Math.abs(r.y - y) < height * 1.05)) y += height * 1.1
    placed.push({ x, y, width })
    ctx.strokeStyle = ink
    ctx.lineWidth = 2.4 * u
    ctx.beginPath()
    ctx.moveTo(t.q[0], t.q[1])
    ctx.lineTo(x + (x > t.q[0] ? 0 : width), y)
    ctx.stroke()
    ctx.fillStyle = ink
    ctx.fillRect(x, y - height / 2, width, height)
    ctx.fillStyle = 'white'
    ctx.fillText(t.text, x + 5 * u, y + size * 0.04)
  }
  ctx.restore()
  return true
}

// The big number in the corner and the time and frame at the top.
export function badges(ctx, box, u, { value, key, stamp, note, left = false }) {
  ctx.save()
  ctx.textBaseline = 'middle'
  const pill = (text, x, y, size, color, right) => {
    ctx.font = 'bold ' + size + 'px system-ui, sans-serif'
    const width = ctx.measureText(text).width + size * 0.9,
      height = size * 1.7
    const left = right ? x - width : x
    ctx.fillStyle = 'rgba(10,35,55,.9)'
    ctx.beginPath()
    if (ctx.roundRect) ctx.roundRect(left, y - height, width, height, 5 * u)
    else ctx.rect(left, y - height, width, height)
    ctx.fill()
    ctx.fillStyle = color
    ctx.textAlign = 'left'
    ctx.fillText(text, left + size * 0.45, y - height / 2 + size * 0.05)
  }
  const pad = 7 * u
  if (stamp) pill(stamp, box.x + pad, box.y + pad + 13 * u * 1.7, 13 * u, 'white', false)
  if (Number.isFinite(value))
    // The number sits in the corner away from the skier, so it never covers a tag.
    pill(value.toFixed(1) + (asPercent(key) ? '%' : '°'), left ? box.x + pad : box.x + box.w - pad, box.y + box.h - pad, 21 * u, yellow, !left)
  if (note) pill(note, box.x + pad, box.y + box.h - pad, 12 * u, 'white', false)
  ctx.restore()
}
