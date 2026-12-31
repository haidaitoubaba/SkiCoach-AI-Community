import { clamp, fit, issue } from './math.js'

function until(video, event, signal, ready) {
  return new Promise((resolve, reject) => {
    const done = (error) => {
      clearTimeout(timer)
      video.removeEventListener(event, ok)
      video.removeEventListener('error', bad)
      signal?.removeEventListener('abort', stop)
      if (error) reject(error)
      else resolve()
    }
    const ok = () => {
      if (ready()) done()
    }
    const bad = () => done(issue('format'))
    const stop = () => done(issue('cancel'))
    const timer = setTimeout(bad, 14000)
    video.addEventListener(event, ok)
    video.addEventListener('error', bad)
    signal?.addEventListener('abort', stop)
    if (signal?.aborted) stop()
    else if (video.error) bad()
    else ok()
  })
}
export function newVideo() {
  const video = document.createElement('video')
  video.playsInline = true
  video.preload = 'auto'
  video.defaultMuted = true
  video.muted = true
  video.disablePictureInPicture = true
  return video
}
export async function loadVideo(video, url, signal) {
  video.src = url
  video.load()
  await until(video, 'loadedmetadata', signal, () => video.readyState >= 1)
  const { duration, videoWidth: width, videoHeight: height } = video
  if (!Number.isFinite(duration) || !width || !height) throw issue('format')
  if (duration < 1) throw issue('duration')
  if (width < 32 || height < 32 || width * height > 36e6) throw issue('size')
  return { width, height, duration }
}
export async function seek(video, t, signal) {
  signal?.throwIfAborted()
  const time = clamp(t, 0, Math.max(0, video.duration - 0.001))
  if (Math.abs(video.currentTime - time) > 0.0001 || video.readyState < 2) video.currentTime = time
  if (video.seeking) await until(video, 'seeked', signal, () => !video.seeking)
  if (video.readyState < 2) await until(video, 'loadeddata', signal, () => video.readyState >= 2)
}
export function releaseVideo(video) {
  if (!video) return
  video.pause()
  video.removeAttribute('src')
  video.load()
  video.remove()
}

function runWorker(options, playback, signal, progress, compatible) {
  return new Promise((resolve, reject) => {
    const { file, selection, seed, fps, video } = options
    if (signal.aborted) return reject(issue('cancel'))
    const worker = new Worker(globalThis.skiBundle?.worker() ?? './scan.js')
    const local = !playback && globalThis.skiBundle?.localSource(file)
    const canvas = document.createElement('canvas')
    const ctx = canvas.getContext('2d', { willReadFrequently: true, alpha: false })
    let timer,
      complete = false
    const arm = () => {
      clearTimeout(timer)
      timer = setTimeout(() => finish(issue('timeout')), 90000)
    }
    const finish = (error, report) => {
      if (complete) return
      complete = true
      clearTimeout(timer)
      signal.removeEventListener('abort', stop)
      worker.terminate()
      if (local) local.close()
      if (error) reject(error)
      else resolve(report)
    }
    const stop = () => finish(issue('cancel'))
    signal.addEventListener('abort', stop, { once: true })
    worker.onerror = (e) => {
      e.preventDefault()
      finish(issue('browser'))
    }
    worker.onmessageerror = () => finish(issue('browser'))
    worker.onmessage = async ({ data }) => {
      arm()
      if (data.event === 'failure') finish(issue(data.code))
      else if (data.event === 'done') finish(null, data.report)
      else if (data.event === 'capture') {
        try {
          const { width, height, t } = data
          if (canvas.width !== width || canvas.height !== height) {
            canvas.width = width
            canvas.height = height
          }
          await seek(video, t, signal)
          if (complete) return
          ctx.drawImage(video, 0, 0, width, height)
          const { buffer } = ctx.getImageData(0, 0, width, height).data
          worker.postMessage({ buffer, pts: video.currentTime }, [buffer])
        } catch {
          finish(issue('decode'))
        }
      } else progress({ ...data, playback })
    }
    arm()
    const request = { event: 'start', selection, seed, fps, playback, compatible }
    try {
      if (local) worker.postMessage({ ...request, port: local.port, size: local.size }, [local.port])
      else worker.postMessage({ ...request, file: playback ? null : file })
    } catch {
      finish(issue('native'))
    }
  })
}
export const scan = (options, signal, progress = () => {}) => singleScan(options, signal, progress)
async function singleScan(options, signal, progress) {
  if (typeof Worker !== 'function' || !crypto.subtle) throw issue('browser')
  // A failed WASM instance must be discarded before using another runtime.
  let playback = false
  let compatible = false
  for (;;) {
    try {
      return await runWorker(options, playback, signal, progress, compatible)
    } catch (e) {
      if (signal.aborted) throw e
      if (e.code === 'native' && !playback) playback = true
      else if (!compatible && !globalThis.skiBundle && ['runtime', 'compile'].includes(e.code))
        compatible = true
      else throw e
    }
  }
}

// Only the requested stills, never audio, are included in a local photo set.
export async function stills(video, times, signal) {
  const before = video.currentTime
  // A muted, inline decoder can remain suspended after a long analysis.
  // Prime it inside the user's Save gesture before waiting on seeked.
  if (!Number.isFinite(before)) throw issue('photo')
  video.pause()
  let timer
  try {
    await Promise.race([
      video.play(),
      new Promise((resolve) => {
        timer = setTimeout(resolve, 2200)
      })
    ])
  } catch {
    /* Seeking can still work without playback. */
  } finally {
    clearTimeout(timer)
  }
  video.pause()
  const out = []
  const canvas = document.createElement('canvas')
  const { width, height } = fit(video.videoWidth, video.videoHeight, 640)
  canvas.width = width
  canvas.height = height
  const ctx = canvas.getContext('2d', { alpha: false })
  try {
    for (const t of times) {
      await seek(video, t, signal)
      ctx.drawImage(video, 0, 0, width, height)
      const image = await new Promise((resolve) => canvas.toBlob(resolve, 'image/jpeg', 0.85))
      if (!image) throw issue('photo')
      out.push({ t, image })
    }
    return out
  } catch {
    throw issue('photo')
  } finally {
    if (!signal.aborted) video.currentTime = before
  }
}
