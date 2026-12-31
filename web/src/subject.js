import { clamp, distance, median } from './math.js'

// Decides which person the clip is about, before any pose is read.
// Works on boxes from the guide pass: [x, y, w, h] centres in guide pixels,
// with a colour sample and the background shift between frames. The filmed
// skier is the one who keeps moving against the background while the camera
// keeps them in view. People who stand still, pass through or are swapped in
// by a cut with different clothing never join the chosen chain.

const compose = ([a, b, x, y], [c, d, u, v]) => [a * c - b * d, a * d + b * c, a * u - b * v + x, b * u + a * v + y]
const apply = ([a, b, x, y], [u, v]) => [a * u - b * v + x, b * u + a * v + y]
export const colourGap = (p, q) => {
  if (!p || !q) return null
  let sum = 0
  for (let i = 0; i < p.length; i++) sum += Math.abs(p[i] - q[i])
  return sum / p.length
}

// Mean colour of the jacket and of the trousers inside a box.
export function colourOf(rgba, width, height, [x, y, w, h]) {
  const out = []
  for (const [top, bottom] of [
    [0.2, 0.45],
    [0.58, 0.85]
  ]) {
    const x0 = clamp(Math.round(x - 0.2 * w), 0, width - 1),
      x1 = clamp(Math.round(x + 0.2 * w), x0, width - 1)
    const y0 = clamp(Math.round(y - h / 2 + top * h), 0, height - 1),
      y1 = clamp(Math.round(y - h / 2 + bottom * h), y0, height - 1)
    const sum = [0, 0, 0]
    let n = 0
    for (let j = y0; j <= y1; j++)
      for (let i = x0; i <= x1; i++) {
        const k = 4 * (j * width + i)
        sum[0] += rgba[k]
        sum[1] += rgba[k + 1]
        sum[2] += rgba[k + 2]
        n++
      }
    out.push(...sum.map((v) => v / n))
  }
  return out
}

// Silhouettes that sit inside a detected person are the same person.
export function candidates(people, snow) {
  const list = people.map(([x1, y1, x2, y2, s]) => ({
    x: (x1 + x2) / 2,
    y: (y1 + y2) / 2,
    w: x2 - x1,
    h: y2 - y1,
    s,
    seen: true
  }))
  for (const [x, y, h, s] of snow) {
    if (list.some((p) => p.seen && Math.abs(x - p.x) < 0.6 * p.w + 0.2 * h && Math.abs(y - p.y) < 0.6 * p.h && h < 1.5 * p.h))
      continue
    list.push({ x, y, w: 0.45 * h, h, s: clamp(s / 3, 0.05, 0.6), seen: false })
  }
  return list
}

// Each frame gets a map into the coordinates of the first frame of its
// stretch, so positions seconds apart can be compared as if the camera had
// not moved. A stretch ends where the background could not be matched.
function ground(frames, fps) {
  const maps = []
  let map = [1, 0, 0, 0],
    stretch = 0,
    recent = null,
    blind = 0
  for (const f of frames) {
    if (f.cut) {
      map = [1, 0, 0, 0]
      stretch++
      recent = null
      blind = 0
    } else if (!f.held) {
      // A frame or two without a match keeps the camera's last movement.
      if (f.shift) {
        map = compose(map, f.shift)
        recent = f.shift
        blind = 0
      } else if (recent && ++blind <= 0.5 * fps) map = compose(map, recent)
      else if (recent) {
        // The background stays unmatched. Positions are compared in the
        // picture itself until it can be matched again.
        map = [1, 0, 0, 0]
        stretch++
        recent = null
      }
    }
    maps.push({ map, stretch, zoom: Math.hypot(map[0], map[1]), known: !!recent })
  }
  return maps
}

// Gives every box the number of the unbroken run it belongs to: the same
// place and size from one frame to the next. Changing runs costs the path
// something, so it cannot stroll from one person to the next through a
// group by small hops.
function runs(nodes, maps) {
  let count = 0,
    before = []
  for (let i = 0; i < nodes.length; i++) {
    if (!nodes[i].length) continue
    const taken = new Set()
    for (const n of nodes[i]) {
      // Without a background match the camera's own movement is in the gap.
      let best = null,
        near = maps[i].known && maps[Math.max(0, i - 1)].stretch === maps[i].stretch ? 0.3 : 0.6
      for (const m of before) {
        if (taken.has(m) || i - m.i > 3 || Math.abs(Math.log(n.c.h / m.c.h)) > 0.3) continue
        const d = maps[m.i].stretch === maps[i].stretch ? distance(n.g, m.g) / maps[i].zoom / Math.max(n.c.h, m.c.h) : distance([n.c.x, n.c.y], [m.c.x, m.c.y]) / Math.max(n.c.h, m.c.h)
        if (d < near) {
          near = d
          best = m
        }
      }
      if (best) taken.add(best)
      n.run = best ? best.run : ++count
    }
    before = [...nodes[i], ...before.filter((m) => i - m.i < 3 && !taken.has(m))]
  }
}

// What a step from box a to a later box b earns, or null when it cannot be
// the same person. The search tries millions of steps, so the reason is
// only spelled out when `why` asks for it.
export function step(a, b, frames, maps, fps, dense, cut, why = false) {
  const i = a.i,
    j = b.i,
    dt = (j - i) / fps
  const same = maps[i].stretch === maps[j].stretch && !cut
  const colour = colourGap(a.c.colour, b.c.colour)
  const tiny = Math.min(a.c.h, b.c.h) < 18
  // Picking the person up again after a loss leans on clothing.
  // From one frame to the next, position already says who it is.
  // Where only the background match was lost, the next few frames still
  // continue in the picture itself.
  const close = !same && !cut && dt <= 0.2
  const again = dt > 0.5 || (!same && !close)
  if (colour > (again ? (tiny ? 65 : 48) : 95)) return why ? 'colour ' + Math.round(colour) : null
  // Accumulated zoom drifts, so after a loss sizes are compared as drawn.
  const grow = same && !again ? Math.log((b.c.h * maps[j].zoom) / (a.c.h * maps[i].zoom)) : Math.log(b.c.h / a.c.h)
  // A person lost and found again cannot have become several times smaller.
  if (Math.abs(grow) > (cut ? 1.6 : again ? Math.min(1.2, 0.35 + 0.35 * dt) : 0.35 + 0.8 * dt)) return why ? 'size ' + grow.toFixed(2) : null
  const size = Math.max(a.c.h, b.c.h)
  let back = a
  while (back.prev && a.i - back.prev.i <= dense && maps[back.prev.i].stretch === maps[a.i].stretch) back = back.prev
  if (!cut) {
    if (again) {
      const apart = same ? distance(a.g, b.g) / maps[j].zoom / size : Math.hypot(a.c.x - b.c.x, a.c.y - b.c.y) / size
      if (apart > (same ? 0.45 + 7 * dt : 0.6 + 10 * dt)) return why ? 'far ' + apart.toFixed(2) : null
    } else if (close) {
      const apart = Math.hypot(a.c.x - b.c.x, a.c.y - b.c.y) / size
      if (apart > 0.5 + 6 * dt) return why ? 'far ' + apart.toFixed(2) : null
    } else {
      // Where the person would be if they kept their recent speed.
      const steps = a.i - back.i
      // Plain numbers here: this line runs millions of times per clip.
      const gx = steps ? a.g[0] + ((a.g[0] - back.g[0]) / steps) * (j - i) : a.g[0]
      const gy = steps ? a.g[1] + ((a.g[1] - back.g[1]) / steps) * (j - i) : a.g[1]
      const miss = Math.hypot(gx - b.g[0], gy - b.g[1]) / maps[j].zoom / size
      if (miss > 0.3 + (steps ? 1.2 : 6) * dt + 3 * dt * dt) return why ? 'jump ' + miss.toFixed(2) : null
    }
  }
  // Speed over a third of a second, so pixel jitter on a distant
  // person does not count as movement.
  let moving = 0.4
  if (same && maps[j].known && maps[back.i].known && j - back.i >= 2) {
    const seconds = (j - back.i) / fps
    // A change of size counts only beyond what box jitter explains.
    const grow = Math.abs(Math.log((b.c.h * maps[j].zoom) / (back.c.h * maps[back.i].zoom)))
    const speed = (distance(back.g, b.g) / maps[j].zoom / b.c.h + Math.max(0, grow - 0.15)) / seconds
    moving = clamp((speed - 0.2) / 0.5, 0.04, 1)
  }
  return b.worth * moving - 0.1 * (dt - 1 / fps) - colour / 400 / fps - (again ? 0.15 : 0) - (a.run === b.run ? 0 : 0.12)
}

// The best path through the boxes, one per frame at most. A step is only
// allowed between boxes that can be the same person: similar clothing, a
// reachable position and a believable change of size. Steps earn more when
// the person moves against the background near the middle of the picture.
function follow(frames, maps, width, height, fps, skip, must, like = null) {
  const half = Math.hypot(width, height) / 2
  const nodes = frames.map((f, i) =>
    f.held
      ? []
      : f.boxes
          .filter((c) => !skip?.(i, c))
          .map((c) => {
            const middle = 1 - 0.8 * clamp(Math.hypot(c.x - width / 2, c.y - height / 2) / (0.75 * half), 0, 1)
            const size = clamp(Math.sqrt(c.h / Math.max(width, height) / 0.2), 0.25, 1)
            const g = apply(maps[i].map, [c.x, c.y])
            return { i, c, g, worth: (middle * size * (c.seen ? 1 : 0.5) * (like ? like(c) : 1)) / fps, score: 0, prev: null, bonus: 0 }
          })
  )
  runs(nodes, maps)
  const reach = Math.round(4 * fps),
    dense = Math.max(3, Math.round(0.34 * fps))
  let best = null
  for (let j = 0; j < frames.length; j++) {
    for (const b of nodes[j]) {
      if (must && b.i === must.i && b.c === must.c) b.bonus = 1e6
      let top = 0.3 * b.worth,
        from = null
      for (let i = j - 1; i >= Math.max(0, j - reach); i--) {
        if (j - i > dense && (j - i) % 3) continue
        const dt = (j - i) / fps
        let cut = false
        for (let k = i + 1; k <= j && !cut; k++) cut = frames[k].cut
        for (const a of nodes[i]) {
          const gain = step(a, b, frames, maps, fps, dense, cut)
          if (gain == null) continue
          const s = a.score + gain
          if (s > top) {
            top = s
            from = a
          }
        }
      }
      b.score = top + b.bonus
      b.prev = from
      if (!best || b.score > best.score) best = b
    }
  }
  const chain = []
  for (let n = best; n; n = n.prev) chain.unshift(n)
  return { chain, score: best ? best.score - (must ? 1e6 : 0) : 0, nodes, dense }
}

// The chain is built outwards from the stretch that earned the most. That
// stretch is first followed to where the person stood still. An earlier or
// later stretch across a loss rejoins only if the person was not already
// accounted for there, and if it earned enough not to be a bystander.
// A stretch reached by a hand-over from another person never rejoins.
function settle(chain, nodes, frames, maps, fps, dense, must) {
  // Leaving a box whose unbroken run carries on afterwards means the path
  // moved from one person to another who was still standing there.
  // Two boxes on one body (a detection and its silhouette) are not a hand-over.
  const members = new Map()
  for (const list of nodes)
    for (const n of list) {
      if (!members.has(n.run)) members.set(n.run, [])
      members.get(n.run).push(n)
    }
  const parts = [[chain[0]]],
    handed = [false]
  for (let k = 1; k < chain.length; k++) {
    const a = chain[k - 1],
      b = chain[k]
    const still = a.run === b.run ? null : members.get(a.run).find((n) => n.i >= b.i && n.i <= b.i + 3)
    const over = !!still && distance([still.c.x, still.c.y], [b.c.x, b.c.y]) > 0.6 * Math.max(still.c.h, b.c.h)
    if (over || b.i - a.i > 0.5 * fps) {
      parts.push([])
      handed.push(over)
    }
    parts.at(-1).push(b)
  }
  const earned = (part) => part.at(-1).score - (part[0].prev?.score ?? 0)
  const total = earned(chain)
  const pinned = (part) => part.some((n) => must && n.i === must.i && n.c === must.c)
  let main = parts.findIndex(pinned)
  if (main < 0) main = parts.reduce((best, p, k) => (earned(p) > earned(parts[best]) ? k : best), 0)
  const out = parts[main].slice()
  extend(out, nodes, frames, maps, fps, dense)
  for (let k = main - 1; k >= 0; k--) {
    if (handed[k + 1] || parts[k].at(-1).i >= out[0].i || earned(parts[k]) < 0.05 * total) break
    out.unshift(...parts[k])
    extend(out, nodes, frames, maps, fps, dense, -1)
  }
  for (let k = main + 1; k < parts.length; k++) {
    if (handed[k] || parts[k][0].i <= out.at(-1).i || earned(parts[k]) < 0.05 * total) break
    out.push(...parts[k])
    extend(out, nodes, frames, maps, fps, dense, 1)
  }
  return out
}

// The skier often stands still before setting off and after stopping.
// Follow the same box outwards from both ends while it stays in place.
function extend(chain, nodes, frames, maps, fps, dense, only = 0) {
  for (const way of only ? [only] : [-1, 1]) {
    for (;;) {
      const end = way < 0 ? chain[0] : chain.at(-1)
      let next = null,
        near = 0.35
      for (let i = end.i + way; i >= 0 && i < frames.length && Math.abs(i - end.i) <= dense && !next; i += way) {
        if (frames[way < 0 ? i + 1 : i].cut) break
        for (const n of nodes[i]) {
          if (maps[i].stretch !== maps[end.i].stretch || Math.abs(Math.log(n.c.h / end.c.h)) > 0.3) continue
          const d = distance(n.g, end.g) / maps[i].zoom / Math.max(n.c.h, end.c.h)
          if (d < near && colourGap(n.c.colour, end.c.colour) < 60) {
            near = d
            next = n
          }
        }
      }
      if (!next) break
      if (way < 0) chain.unshift(next)
      else chain.push(next)
    }
  }
}

// frames[i] = { boxes: [{x,y,w,h,s,seen,colour}], shift: [a,b,x,y] | null, cut, held }
// pick = [index, x, y] when the user tapped a person.
export function chooseSubject(frames, width, height, fps, pick = null, log = null) {
  const maps = ground(frames, fps)
  let must = null
  if (pick) {
    const [at, x, y] = pick
    let near = 0.6
    for (const i of [at, at - 1, at + 1])
      for (const c of frames[i]?.held ? [] : (frames[i]?.boxes ?? [])) {
        const d = distance([x, y], [c.x, c.y]) / c.h
        if (d < near) {
          near = d
          must = { i, c }
        }
      }
    if (!must) return null
  }
  // First find the person, then look again knowing what they wear, so the
  // path cannot wander onto someone dressed differently.
  const first = follow(frames, maps, width, height, fps, null, must)
  if (first.chain.length < Math.max(3, 0.25 * fps)) return null
  const clear = first.chain.filter((n) => n.c.seen && n.c.h >= 18)
  const sample = (clear.length >= fps ? clear : first.chain).map((n) => n.c.colour)
  const wear = sample[0].map((_, k) => median(sample.map((c) => c[k])))
  const like = (c) => {
    const d = colourGap(c.colour, wear)
    // Shade and exposure change colours, so only a gross mismatch rules a box out.
    return d > (c.h < 18 ? 130 : 110) ? 0 : Math.max(0.08, Math.exp(-((d / 45) ** 2)))
  }
  const again = follow(frames, maps, width, height, fps, (i, c) => like(c) === 0, must, like)
  const chain = settle(again.chain, again.nodes, frames, maps, fps, again.dense, must)
  const score = again.score
  if (chain.length < Math.max(3, 0.25 * fps)) return null
  const taken = new Map(chain.map((n) => [n.i, n.c]))
  const other = pick
    ? { chain: [], score: 0 }
    : follow(frames, maps, width, height, fps, (i, c) => {
        const t = taken.get(i)
        return t && (t === c || distance([t.x, t.y], [c.x, c.y]) < 0.5 * Math.max(t.h, c.h))
      })
  if (log) log({ nodes: follow(frames, maps, width, height, fps, (i, c) => like(c) === 0, must, like).nodes, maps, chain, step, dense: Math.max(3, Math.round(0.34 * fps)) })
  if (log) log('chain', chain.length, 'score', score.toFixed(2), 'rival', other.score.toFixed(2), 'from', (chain[0].i / fps).toFixed(1), 'to', (chain.at(-1).i / fps).toFixed(1))
  const path = new Array(frames.length).fill(null)
  for (const { i, c } of chain) path[i] = { box: [c.x, c.y, c.w, c.h], seen: c.seen, observed: true }
  // Bridge short losses inside the chain. The pose model still has to
  // find a body there. A bridged box is never a reading on its own.
  let prev = -1
  for (let i = 0; i < path.length; i++) {
    if (!path[i]) continue
    if (prev >= 0 && i - prev > 1 && i - prev <= Math.round(1.5 * fps) && !frames.slice(prev + 1, i + 1).some((f) => f.cut)) {
      const a = path[prev].box,
        b = path[i].box
      for (let j = prev + 1; j < i; j++) {
        if (frames[j].held) continue
        const u = (j - prev) / (i - prev)
        path[j] = { box: a.map((v, k) => v + (b[k] - v) * u), seen: false, observed: false }
      }
    }
    prev = i
  }
  // Ask only about someone who is there for much of the clip, not a passer-by.
  const ask = other.chain.length > 0.5 * chain.length && other.score > 0.75 * score
  const second = ask ? other.chain.slice().sort((p, q) => q.c.h - p.c.h)[0] : null
  return {
    path,
    count: chain.length,
    first: chain[0].i,
    last: chain.at(-1).i,
    score,
    rival: other.score,
    ask: second ? { i: second.i, box: [second.c.x, second.c.y, second.c.w, second.c.h] } : null
  }
}
