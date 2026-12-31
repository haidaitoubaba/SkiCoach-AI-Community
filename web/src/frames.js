import { BlobSource, Input, ALL_FORMATS, CanvasSink } from 'mediabunny'
import { fit, issue } from './math.js'

// Track timestamps are in seconds on the presentation timeline. Do not derive
// seconds by treating the source as 30 FPS: phones can use a variable rate.
export async function frameReader(file, selection) {
  if (typeof VideoDecoder !== 'function' || typeof OffscreenCanvas !== 'function') throw issue('native')
  const input = new Input({
    source: new BlobSource(file, { maxCacheSize: 8 * 1024 * 1024 }),
    formats: ALL_FORMATS
  })
  try {
    const track = await input.getPrimaryVideoTrack()
    if (!track || !(await track.canDecode())) throw issue('native')
    const w = await track.getDisplayWidth(),
      h = await track.getDisplayHeight()
    if (w < 32 || h < 32 || w * h > 36e6) throw issue('size')
    const first = await track.getFirstTimestamp()
    const end = await track.computeDuration()
    if (!Number.isFinite(end) || end <= first) throw issue('native')
    if (selection.width && Math.abs(w / h / (selection.width / selection.height) - 1) > 0.035)
      throw issue('native')
    if (selection.duration && Math.abs(end - selection.duration) > Math.max(0.3, 0.01 * end))
      throw issue('native')
    const get = async function* (times, size) {
      const { width, height } = fit(w, h, size)
      const sink = new CanvasSink(track, { width, height, fit: 'fill', poolSize: 2 })
      const labels = times.map((t) => Math.min(end - 0.00001, Math.max(first, t + 0.0001)))
      let i = 0
      for await (const frame of sink.canvasesAtTimestamps(labels)) {
        const target = times[i++]
        if (!frame || target < first - 0.05 || target >= end) {
          yield null
          continue
        }
        yield { canvas: frame.canvas, pts: frame.timestamp, duration: frame.duration }
      }
      if (i !== times.length) throw issue('native')
    }
    return {
      get,
      cadence:async()=> (await track.computePacketStats(120)).averagePacketRate,
      info: { width: w, height: h, first, end, codec: await track.getCodec() },
      close: () => input.dispose()
    }
  } catch (error) {
    input.dispose()
    if (error.code === 'size') throw error
    throw issue('native')
  }
}
