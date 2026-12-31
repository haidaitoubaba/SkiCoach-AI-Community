import { loadEngine } from './engine.js'
import { frameReader } from './frames.js'
import { extract } from './extract.js'
import { reportOf } from './motion.js'
import { fit, issue } from './math.js'

let receive = null

// Some browsers can play the clip in <video> but do not expose its decoder
// to workers. Ask the page for one bounded image at a time in that case.
function playbackReader(info) {
  async function* get(times, size) {
    const { width, height } = fit(info.width, info.height, size)
    const canvas = new OffscreenCanvas(width, height)
    const ctx = canvas.getContext('2d', { alpha: false, willReadFrequently: true })
    for (const t of times) {
      const reply = await new Promise((resolve) => {
        receive = resolve
        postMessage({ event: 'capture', width, height, t })
      })
      if (reply.error) throw issue('decode')
      ctx.putImageData(new ImageData(new Uint8ClampedArray(reply.buffer), width, height), 0, 0)
      yield { canvas, pts: reply.pts }
    }
  }
  return { info, get, close() {} }
}
async function analyze({ file, selection, seed, fps, playback, compatible }) {
  let reader,
    net,
    stage = 'native'
  try {
    if (typeof OffscreenCanvas !== 'function' || !crypto.subtle) throw issue('browser')
    reader = playback ? playbackReader(selection) : await frameReader(file, selection)
    const end = Math.min(selection.end, reader.info.end ?? selection.duration)
    stage = 'compile'
    postMessage({ event: 'model' })
    let tick = 0
    net = await loadEngine(undefined, (loaded, bytes) => {
      const now = performance.now()
      if (now - tick < 120 && loaded < bytes) return
      tick = now
      postMessage({ event: 'model', loaded, bytes })
    }, compatible)
    stage = playback ? 'decode' : 'native'
    const raw = await extract({
      reader,
      net,
      seed,
      fps,
      selection: { start: selection.start, end, anchors: selection.anchors, exclusions: selection.exclusions, debug: selection.debug },
      report: (event, progress, i, n) => postMessage({ event, progress, i, n })
    })
    stage = 'readings'
    const report = reportOf(raw)
    if (seed && !report.readings) throw issue('point')
    postMessage({ event: 'done', report: { ...report, model: 'pose2', playback } })
  } catch (e) {
    const known = ['browser', 'size', 'point', 'model', 'runtime', 'integrity', 'duration', 'native']
    postMessage({ event: 'failure', code: known.includes(e?.code) ? e.code : stage })
  } finally {
    reader?.close()
    net?.close()
  }
}

self.onmessage = ({ data }) => {
  if (data.event === 'start') analyze(data)
  else if (receive) {
    const reply = receive
    receive = null
    reply(data)
  }
}
