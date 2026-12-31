import { frameReader } from './frames.js'
import { clamp, issue } from './math.js'

// A damaged or slow clip should never hold the player or save dialog open.
function bounded(promise, late = () => {}, ms = 10000) {
  let abandoned = false,
    timer
  const task = promise.then((value) => {
    if (abandoned) late(value)
    return value
  })
  const timeout = new Promise((resolve, reject) => {
    timer = setTimeout(() => {
      abandoned = true
      reject(issue('photo'))
    }, ms)
  })
  return Promise.race([task, timeout]).finally(() => clearTimeout(timer))
}
export const openFrames = (file, info) =>
  bounded(frameReader(file, info), (r) => r?.close()).catch(() => null)

// A paused <video> can fire seeked before it actually presents the new
// pixels. Decode a paused image on the same time base as the analysis.
// Coalesce dragging so only the latest request can replace the view.
export class PausedImages {
  constructor(file, info, show) {
    this.source = openFrames(file, info)
    this.show = show
    this.closed = false
    this.queue = null
    this.busy = false
    this.current = null
  }
  select(time) {
    if (this.closed) return
    this.queue = { time }
    this.current = null
    if (!this.busy) this.drain()
  }
  skip() {
    this.current = null
    this.queue = null
  }
  async drain() {
    this.busy = true
    const reader = await this.source
    while (!this.closed && this.queue) {
      const item = (this.current = this.queue)
      this.queue = null
      let image = null
      try {
        if (reader) image = await frameAt(reader, item.time, 1280)
      } catch {
        /* Offer playback-only review when a codec cannot seek. */
      }
      if (!this.closed && item === this.current) this.show(image)
    }
    this.busy = false
  }
  close() {
    this.closed = true
    this.skip()
    this.source.then((r) => r?.close()).catch(() => {})
  }
}
export const frameAt = (reader, t, size) => bounded(readOne(reader, t, size))
async function readOne(reader, t, size) {
  const target = clamp(t, reader.info.first, reader.info.end - 0.0001)
  for await (const frame of reader.get([target], size)) {
    if (!frame || Math.abs(frame.pts - t) > Math.max(0.16, (frame.duration || 0) + 0.005)) return null
    return frame
  }
  return null
}

export async function capture(file, info, times) {
  const reader = await openFrames(file, info)
  if (!reader) return null
  const output = []
  const c = document.createElement('canvas')
  const ctx = c.getContext('2d', { alpha: false })
  try {
    for (const t of times) {
      const frame = await frameAt(reader, t, 640)
      if (!frame) throw issue('photo')
      c.width = frame.canvas.width
      c.height = frame.canvas.height
      ctx.drawImage(frame.canvas, 0, 0)
      const image = await bounded(new Promise((resolve) => c.toBlob(resolve, 'image/jpeg', 0.86)))
      if (!image) throw issue('photo')
      output.push({ t, image })
    }
    return output
  } finally {
    reader.close()
  }
}
