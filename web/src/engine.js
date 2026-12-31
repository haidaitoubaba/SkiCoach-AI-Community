import * as fast from 'onnxruntime-web/webgpu'
import * as plain from 'onnxruntime-web/wasm'
import { issue } from './math.js'
import { fitLegs } from './leg-fit.js'

// One local engine for every device: a small person detector and RTMPose-m.
// The build pins each file's size and SHA-256 in __ENGINE__.
const POSE_W = 192,
  POSE_H = 256,
  FIND = 320
// COCO order from the model, reduced to the 13 replay joints. The head is
// the best visible face point so a rear view still has one.
const FACE = [0, 1, 2, 3, 4]
const BODY = [5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
// Maps a SimCC peak to the 0–1 visibility used across the app. On 569
// hand-labelled knee angles, peaks below 0.35 had twice the median error.
export const visibility = (score) => Math.min(1, Math.max(0, score * 1.6))

export async function digest(data) {
  const hash = await crypto.subtle.digest('SHA-256', data)
  return Array.from(new Uint8Array(hash), (x) => x.toString(16).padStart(2, '0')).join('')
}
async function part(root, name, size, progress) {
  let result
  try {
    result = await fetch(new URL(name, root), { referrerPolicy: 'no-referrer' })
  } catch {
    throw issue('model')
  }
  if (!result.ok) throw issue('model')
  return readPart(result, name, size, progress)
}
// Hosts that compress files report the compressed length, so progress is
// only counted while streaming an uncompressed body. Taking a reader locks
// the body, so the choice is made before one is taken.
export async function readPart(result, name, size, progress) {
  const packed = result.headers.get('content-encoding')
  const stream = packed ? null : result.body?.getReader?.()
  if (!stream) {
    const bytes = new Uint8Array(await result.arrayBuffer())
    progress(name, bytes.length)
    return bytes
  }
  const bytes = new Uint8Array(size)
  let n = 0
  for (;;) {
    const { value, done } = await stream.read()
    if (done) break
    if (n + value.length > size) throw issue('integrity')
    bytes.set(value, n)
    n += value.length
    progress(name, n)
  }
  if (n !== size) throw issue('model')
  return bytes
}
// Parts are written straight into one buffer. A second copy of a 27 MB
// model is memory a phone may not have.
async function asset(root, { parts, bytes, sha }, progress) {
  const data = new Uint8Array(bytes)
  let at = 0
  const starts = parts.map(([, size]) => {
    const start = at
    at += size
    return start
  })
  if (at !== bytes) throw issue('integrity')
  await Promise.all(
    parts.map(async ([name, size], k) => {
      const piece = await part(root, name, size, progress)
      if (piece.length !== size) throw issue('integrity')
      data.set(piece, starts[k])
    })
  )
  if ((await digest(data)) !== sha) throw issue('integrity')
  return data
}

function canvas2d(w, h) {
  const canvas = typeof OffscreenCanvas === 'function' ? new OffscreenCanvas(w, h) : document.createElement('canvas')
  canvas.width = w
  canvas.height = h
  return canvas.getContext('2d', { alpha: false, willReadFrequently: true })
}
// Sub-bin peak of one SimCC axis. The bins are half pixels of the crop.
function peak(values, from, n) {
  let best = from
  for (let i = from + 1; i < from + n; i++) if (values[i] > values[best]) best = i
  let sum = 0,
    weight = 0
  for (let i = Math.max(from, best - 6); i <= Math.min(from + n - 1, best + 6); i++) {
    const w = Math.max(0, values[i]) ** 2
    sum += w * (i - from)
    weight += w
  }
  return [weight > 0 ? sum / weight / 2 : (best - from) / 2, values[best]]
}

// `cpu` skips the graphics processor, for a retry after it failed mid-run.
export async function loadEngine(base, progress = () => {}, cpu = false, files = globalThis.__ENGINE__) {
  if (!files) throw issue('model')
  const root = new URL(base || './', location.href)
  // Measured in Safari's engine: 2.4 GB of page memory with the graphics
  // processor against 0.5 GB without, for the same two models. A phone
  // reloads the page long before that, so every WebKit browser, which
  // includes all browsers on iPhone and iPad, runs on the processor.
  const ua = navigator.userAgent
  const webkit = /AppleWebKit/.test(ua) && !/Chrome|Chromium|Edg\/|Android/.test(ua)
  let gpu = false
  if (!cpu && !webkit) {
    try {
      gpu = !!(await navigator.gpu?.requestAdapter())
    } catch {}
  }
  const ort = gpu ? fast : plain
  const engine = gpu ? files.runtime : files.plain
  const sizes = new Map()
  const total = [engine, files.pose, files.person].reduce((n, f) => n + f.bytes, 0)
  const tick = (name, n) => {
    sizes.set(name, n)
    let loaded = 0
    for (const v of sizes.values()) loaded += v
    progress(loaded, total)
  }
  const [runtime, pose, person] = await Promise.all([engine, files.pose, files.person].map((f) => asset(root, f, tick)))
  ort.env.wasm.wasmBinary = runtime.buffer
  ort.env.wasm.numThreads = 1
  ort.env.wasm.proxy = false
  ort.env.logLevel = 'error'
  const open = async (bytes, providers) => {
    try {
      return await ort.InferenceSession.create(bytes, { executionProviders: providers, graphOptimizationLevel: 'all' })
    } catch (error) {
      if (providers[0] === 'webgpu') return null
      throw issue(/wasm|backend|runtime/i.test(String(error?.message)) ? 'runtime' : 'compile')
    }
  }
  let backend = gpu ? 'webgpu' : 'wasm'
  let reader = gpu ? await open(pose, ['webgpu']) : null
  let finder = reader ? await open(person, ['webgpu']) : null
  if (!reader || !finder) {
    backend = 'wasm'
    await reader?.release()
    reader = await open(pose, ['wasm'])
    finder = await open(person, ['wasm'])
  }
  // The runtime has its own copy of everything now.
  ort.env.wasm.wasmBinary = undefined
  const a = canvas2d(FIND, FIND),
    b = canvas2d(POSE_W, POSE_H)
  const pixelsA = new Float32Array(3 * FIND * FIND),
    pixelsB = new Float32Array(3 * POSE_W * POSE_H)
  async function run(session, tensor) {
    let out
    try {
      out = await session.run({ [session.inputNames[0]]: tensor })
      return await Promise.all(session.outputNames.map((n) => out[n].getData()))
    } catch {
      throw issue('runtime')
    } finally {
      tensor.dispose()
      if (out) for (const v of Object.values(out)) v.dispose()
    }
  }
  return {
    backend,
    // Person boxes [x1, y1, x2, y2, score] in the pixels of `image`.
    // `region` [x, y, w, h] looks only at part of the picture.
    async people(image, region = [0, 0, image.width, image.height], threshold = 0.25) {
      const [rx, ry, rw, rh] = region
      const scale = FIND / Math.max(rw, rh)
      a.fillStyle = 'rgb(114,114,114)'
      a.fillRect(0, 0, FIND, FIND)
      a.drawImage(image, rx, ry, rw, rh, 0, 0, rw * scale, rh * scale)
      const rgba = a.getImageData(0, 0, FIND, FIND).data,
        n = FIND * FIND
      for (let i = 0, k = 0; k < n; i += 4, k++) {
        pixelsA[k] = (rgba[i + 2] - 103.53) / 57.375
        pixelsA[n + k] = (rgba[i + 1] - 116.28) / 57.12
        pixelsA[2 * n + k] = (rgba[i] - 123.675) / 58.395
      }
      const [boxes] = await run(finder, new ort.Tensor('float32', pixelsA, [1, 3, FIND, FIND]))
      const out = []
      for (let i = 0; i + 4 < boxes.length; i += 5) {
        if (!(boxes[i + 4] >= threshold)) continue
        const box = [0, 1, 2, 3].map((j) => boxes[i + j] / scale + (j % 2 ? ry : rx))
        if (box[2] - box[0] > 2 && box[3] - box[1] > 4) out.push([...box, boxes[i + 4]])
      }
      return out
    },
    // Thirteen joints [x, y, visibility] for the person in box [cx, cy, w, h].
    async read(image, [cx, cy, bw, bh], pad = 1.25) {
      const scale = Math.max(bw / POSE_W, bh / POSE_H) * pad
      const x0 = cx - (POSE_W / 2) * scale,
        y0 = cy - (POSE_H / 2) * scale
      b.fillStyle = '#000'
      b.fillRect(0, 0, POSE_W, POSE_H)
      b.imageSmoothingQuality = 'high'
      b.drawImage(image, x0, y0, POSE_W * scale, POSE_H * scale, 0, 0, POSE_W, POSE_H)
      const rgba = b.getImageData(0, 0, POSE_W, POSE_H).data,
        n = POSE_W * POSE_H
      for (let i = 0, k = 0; k < n; i += 4, k++) {
        pixelsB[k] = (rgba[i] - 123.675) / 58.395
        pixelsB[n + k] = (rgba[i + 1] - 116.28) / 57.12
        pixelsB[2 * n + k] = (rgba[i + 2] - 103.53) / 57.375
      }
      const [xs, ys] = await run(reader, new ort.Tensor('float32', pixelsB, [1, 3, POSE_H, POSE_W]))
      const all = []
      for (let j = 0; j < 17; j++) {
        const [u, su] = peak(xs, j * POSE_W * 2, POSE_W * 2)
        const [v, sv] = peak(ys, j * POSE_H * 2, POSE_H * 2)
        all.push([x0 + u * scale, y0 + v * scale, visibility(Math.min(su, sv))])
      }
      const head = FACE.map((j) => all[j]).sort((p, q) => q[2] - p[2])
      // Average the clearly visible face points. A lone ear stands in from behind.
      const seen = head.filter((p) => p[2] >= Math.max(0.4, head[0][2] - 0.2))
      const use = seen.length ? seen : [head[0]]
      const top = [0, 1].map((k) => use.reduce((s, p) => s + p[k], 0) / use.length)
      return fitLegs([[...top, head[0][2]], ...BODY.map((j) => all[j])])
    },
    close() {
      reader?.release()
      finder?.release()
    }
  }
}
