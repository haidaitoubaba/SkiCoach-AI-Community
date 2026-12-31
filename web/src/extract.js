import { SnowFinder } from './finder.js'
import { candidates, chooseSubject, colourOf } from './subject.js'
import { register } from './registration.js'
import { anchorAt } from './anchors.js'
import { sampleRate, rates } from './sampling.js'
import { normalizedPose, body } from './pose.js'
import { fit, range, distance, round, issue, clamp, spans, median } from './math.js'

const clock = () => Math.round(performance.now())
const makeCanvas = (w, h) => {
  if (typeof OffscreenCanvas === 'function') return new OffscreenCanvas(w, h)
  const c = document.createElement('canvas')
  c.width = w
  c.height = h
  return c
}
function maskHolds(rows, fps) {
  for (const [a, b] of spans(rows, (r) => r.repeat)) {
    if (b - a >= Math.ceil(0.34 * fps)) for (let i = a; i < b; i++) rows[i].held = true
  }
}
// The box around the joints the model found, as [cx, cy, w, h].
function extent(points, min = 0.3) {
  const seen = points.filter((p) => p[2] >= min)
  if (seen.length < 5) return null
  const xs = seen.map((p) => p[0]),
    ys = seen.map((p) => p[1])
  const x0 = Math.min(...xs),
    x1 = Math.max(...xs),
    y0 = Math.min(...ys),
    y1 = Math.max(...ys)
  return [(x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0]
}

// Two passes over the selected seconds. The guide pass finds every person
// and decides who the clip is about. The reading pass asks the pose model
// about that person only, at the highest resolution the device decodes.
export async function extract({ reader, net, selection, seed, report = () => {}, fps = 10 }) {
  const guideSize = 768
  if (!rates.includes(fps)) throw issue('rate')
  const requestedFps = fps
  const sourceRate = fps > 15 && reader.cadence ? await reader.cadence().catch(() => null) : null
  if (fps > 15) fps = sampleRate(fps, sourceRate)
  const start = clock()
  const stats = { calls: 0, backend: net.backend }
  const { width, height } = reader.info
  const time0 = selection.start,
    length = selection.end - time0
  if (!(length >= 1 && length <= 60.001) || time0 < 0 || !Number.isFinite(time0)) throw issue('duration')
  if (seed && !(seed.t >= time0 && seed.t <= selection.end && seed.x >= 0 && seed.x <= 1 && seed.y >= 0 && seed.y <= 1))
    throw issue('point')
  const times = range(Math.ceil(length * fps - 0.00001)).map((i) => round(time0 + i / fps, 5))
  const { width: w, height: h } = fit(width, height, guideSize)
  const finder = new SnowFinder(w, h)
  const small = makeCanvas(w, h).getContext('2d', { willReadFrequently: true })
  const tw = Math.round((192 * w) / Math.max(w, h)),
    th = Math.round((192 * h) / Math.max(w, h))
  const tiny = makeCanvas(tw, th).getContext('2d', { willReadFrequently: true })
  const pick = seed ? [clamp(Math.round((seed.t - time0) * fps), 0, times.length - 1), seed.x * w, seed.y * h] : null
  const observations = [],
    frames = []
  let last = null,
    before = null
  report('locate', 0, 0, times.length)
  for await (const image of reader.get(times, guideSize)) {
    const i = observations.length
    const row = { t: times[i], missing: !image }
    const frame = { boxes: [], shift: null, cut: false, held: true }
    if (image) {
      const { canvas, pts } = image
      small.drawImage(canvas, 0, 0, w, h)
      const rgba = small.getImageData(0, 0, w, h).data
      const result = finder.find(rgba)
      row.pts = pts
      row.duplicate = last != null && pts <= last + 1e-5
      row.repeat = row.duplicate || (i > 0 && result.changed < 0.00025 && result.diff < 0.65)
      row.diff = result.diff
      row.changed = result.changed
      last = pts
      if (!row.duplicate) {
        const people = await net.people(small.canvas)
        stats.calls++
        frame.boxes = candidates(people, result.boxes)
        for (const c of frame.boxes) c.colour = colourOf(rgba, w, h, [c.x, c.y, c.w, c.h])
        tiny.drawImage(small.canvas, 0, 0, tw, th)
        const data = tiny.getImageData(0, 0, tw, th).data
        const lum = new Uint8Array(tw * th)
        for (let k = 0; k < lum.length; k++) lum[k] = data[4 * k + 1]
        if (before) {
          // People are not background. Leave them out of the match.
          const k = tw / w
          const omit = people.map(([x1, y1, x2, y2]) => [((x1 + x2) / 2) * k, ((y1 + y2) / 2) * k, Math.max((x2 - x1) / 1.5, (y2 - y1) / 2) * k * 1.15])
          frame.shift = register(lum, before, tw, th, omit.length ? omit : null)?.model ?? null
          // Registration works on the thumbnail. Boxes are in guide pixels.
          if (frame.shift) {
            const s = w / tw
            frame.shift = [frame.shift[0], frame.shift[1], frame.shift[2] * s, frame.shift[3] * s]
          }
        }
        before = lum
        frame.held = false
      }
    }
    observations.push(row)
    frames.push(frame)
    if (!(i % 4)) report('locate', (0.4 * (i + 1)) / times.length, i + 1, times.length)
  }
  if (observations.length !== times.length) throw issue('decode')
  maskHolds(observations, fps)
  observations.forEach((r, i) => {
    if (r.held) frames[i].held = true
  })
  // A cut is one sudden change between two calm frames with nothing to
  // match across it. Fast camera movement stays high for several frames.
  for (let i = 1; i < frames.length; i++) {
    const d = observations[i].diff,
      a = observations[i - 1].diff,
      b = observations[i + 1]?.diff ?? 0
    frames[i].cut = !frames[i].held && !frames[i].shift && d > 14 && d > 3 * Math.max(a ?? 0, b, 2)
  }
  if (pick && observations[pick[0]].held) throw issue('point')
  const subject = chooseSubject(frames, w, h, fps, pick)
  if (pick && !subject) throw issue('point')
  const moved = frames.filter((f) => f.shift)
  const drift = moved.map((f) => Math.hypot(f.shift[2] + (f.shift[0] - 1) * w * 0.5, f.shift[3] + (f.shift[0] - 1) * h * 0.5) / Math.max(w, h))
  stats.camera = moved.length < 0.4 * frames.length ? 'unknown' : median(drift) * fps > 0.012 || drift.filter((d) => d * fps > 0.03).length > 0.2 * drift.length ? 'moving' : 'steady'
  stats.locate = clock() - start
  stats.size = subject?.count ?? 0
  stats.rival = subject ? round(subject.rival / Math.max(subject.score, 1e-6), 2) : 0
  const records = observations.map((r) => ({
    t: r.t,
    pts: r.pts == null ? null : round(r.pts, 5),
    reason: r.held ? 'held' : r.duplicate ? 'repeated' : r.missing ? 'gap' : 'outside'
  }))
  const path = range(times.length).map((i) => {
    const anchor = anchorAt(selection.anchors, times[i], w, h)
    if (anchor) return { box: [anchor.box[0], anchor.box[1], anchor.box[2] * 0.5, anchor.box[2]], observed: true, fixed: true }
    return subject?.path[i] ?? null
  })
  const wanted = range(times.length).filter((i) => path[i] && !observations[i].held && !observations[i].duplicate && !observations[i].missing)
  const begin = wanted[0] ?? 0,
    end = wanted.length ? wanted.at(-1) + 1 : 0
  const probe = { first: begin, last: Math.max(begin, end - 1), boxes: subject?.count ?? 0 }
  // Read a distant skier from more pixels. Near subjects do not need them.
  const typical = median(wanted.map((i) => path[i].box[3])) ?? h
  // Full-size frames cost a phone hundreds of megabytes, so only the
  // graphics-processor path, which is never a phone's Safari, uses them.
  const size = Math.min(Math.max(width, height), typical < 0.2 * Math.max(w, h) && net.backend === 'webgpu' ? 1920 : 1280)
  report('measure', 0.4, 0, end - begin)
  let index = begin,
    prev = null
  if (end > begin)
    for await (const image of reader.get(times.slice(begin, end), size)) {
      const i = index++,
        obs = observations[i],
        r = records[i],
        guide = path[i]
      if (selection.exclusions?.some(([a, b]) => r.t >= a && r.t < b)) {
        r.reason = 'occluded'
        prev = null
        continue
      }
      if (image && guide && !obs.held && !obs.duplicate && !obs.missing) {
        const { canvas, pts } = image
        const cw = canvas.width,
          ch = canvas.height,
          k = cw / w
        r.reason = 'unclear'
        if (Math.abs(pts - obs.pts) > 0.06 || Math.abs(pts - times[i]) > 0.16) r.reason = 'clock'
        else {
          const recent = prev && i - prev.i <= fps * 0.34 ? prev : null
          const tries = []
          // A recent reading places the body better than a coarse silhouette.
          if (recent && !guide.fixed) {
            const b = recent.around
            tries.push([b[0] + (guide.box[0] * k - recent.guide[0]), b[1] + (guide.box[1] * k - recent.guide[1]), b[2], b[3]])
          }
          tries.push(guide.box.map((v) => v * k))
          let found = null
          for (const first of tries) {
            let box = first,
              points = null
            // The second look is centred on the joints of the first.
            for (let step = 0; step < 2; step++) {
              points = await net.read(canvas, box, step || guide.seen || first !== tries.at(-1) ? 1.25 : 1.45)
              stats.calls++
              const around = extent(points)
              if (!around) {
                points = null
                break
              }
              const tight = [around[0], around[1], around[2] * 1.12, around[3] * 1.12]
              const settled = distance(tight, box) < 0.08 * box[3] && Math.abs(Math.log(tight[3] / box[3])) < 0.15 && tight[2] < box[2] * 1.2
              box = tight
              if (settled) break
            }
            if (!points) continue
            const around = extent(points)
            const g = guide.box.map((v) => v * k)
            // The reading must be the person the guide pass chose.
            const scale = Math.max(g[3], around[3])
            if (distance(around, g) > (guide.observed ? 0.45 : 0.7) * scale || around[3] < 0.4 * g[3] || around[3] > 2.2 * g[3]) continue
            if (recent && distance(around, recent.around) > Math.max(0.9, 3 * (i - recent.i) / fps) * Math.max(around[3], recent.around[3])) continue
            found = { points, around, guide: [g[0], g[1]] }
            break
          }
          if (found) {
            const legs = Math.min(...[7, 8, 11, 12].map((j) => found.points[j][2]))
            const pose = legs < 0.39 ? null : body(found.points, cw, ch)
            if (!pose) r.reason = legs < 0.39 || found.points.some((p) => p[0] < 0 || p[0] >= cw || p[1] < 0 || p[1] >= ch) ? 'occluded' : 'unclear'
            else {
              Object.assign(r, normalizedPose(pose, cw, ch))
              r.pts = round(pts, 5)
              delete r.reason
              prev = { ...found, i }
            }
          }
        }
      }
      if (!(i % 2)) report('measure', 0.4 + (0.59 * (i - begin + 1)) / (end - begin), i - begin + 1, end - begin)
    }
  if (index !== end && end > begin) throw issue('decode')
  if (pick) {
    const [pos, x, y] = pick
    const valid = [pos, pos - 1, pos + 1].find((i) => {
      const j = records[i]?.p
      if (!j) return false
      const center = [(j[1][0] + j[2][0] + j[7][0] + j[8][0]) * w * 0.25, (j[1][1] + j[2][1] + j[7][1] + j[8][1]) * h * 0.25]
      const scale = Math.hypot((j[0][0] - (j[11][0] + j[12][0]) * 0.5) * w, (j[0][1] - (j[11][1] + j[12][1]) * 0.5) * h)
      return distance(center, [x, y]) < scale * 0.6
    })
    if (valid == null) throw issue('point')
    probe.picked = valid
  }
  stats.duration = clock() - start
  // Preview-only diagnostics. Reuse the existing image differences so a
  // 4K video never needs another decode pass. Do not affect pose or timing.
  const sceneChanges = observations.map((r, i) =>
    i && !r.missing && !r.duplicate && !observations[i - 1].missing ? [round(r.diff, 2), round(r.changed, 4)] : null
  )
  // When two people move like the subject, the page asks which one to follow.
  const ask = subject?.ask ? { t: times[subject.ask.i], x: round(subject.ask.box[0] / w, 4), y: round(subject.ask.box[1] / h, 4) } : null
  // Guide-pass evidence for offline checks of the subject choice. Never saved.
  const debug = selection.debug ? { frames, w, h, path } : undefined
  return { records, probe, stats, ask, debug, sourceRate, requestedFps, fps, width, height, start: time0, end: selection.end, sceneChanges }
}
