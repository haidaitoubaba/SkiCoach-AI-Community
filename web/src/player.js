import { followTrack } from './follow.js'
import { bindZoom, zoomControls, speedOptions } from './ui.js'
import { PausedImages } from './paused.js'
import { clamp, fit } from './math.js'
import { LINKS } from './pose.js'
import { position } from './motion.js'
import { T, icon, get, button, stampTime, sideName } from './ui.js'
import { annotate, bones, badges } from './annotate.js'

export function playerHTML({ selecting = false, measured = false, demo = false }) {
  const surface = selecting
    ? 'tabindex="0" role="button" aria-label="' +
      T(
        '点选滑雪者的上衣。也可以用方向键移动准星，再按回车。',
        'Tap the jacket. Or move the target with arrow keys and press Enter.'
      ) +
      '"'
    : 'role="img" aria-label="' + T('滑行回放', 'Run replay') + '"'
  return (
    '<div class="player"><div class="stage" id="stage">' +
    '<canvas id="overlay" ' +
    surface +
    '></canvas>' +
    '<span class="seeking" id="frame-wait" hidden>' +
    T('正在定位画面', 'Seeking') +
    '</span>' +
    (demo ? '<span class="demo-tag">' + T('模拟示例', 'Illustration') + '</span>' : '') +
    (selecting ? '<canvas id="loupe" width="224" height="224" hidden></canvas>' : '') +
    (measured ? '<div class="annotation" id="annotation"></div>' : '') +
    '</div><div class="controls">' +
    '<div class="scrub"><output id="stamp"></output><input id="scrub" type="range" min="0" step=".01" aria-label="' +
    T('视频位置', 'Playback position') +
    '"><span id="ending"></span></div>' +
    '<div class="control-row">' +
    button('play', T('播放', 'Play'), 'play-btn', 'play') +
    button(
      'back-step',
      '0.1 s',
      'step-btn',
      'prevFrame',
      'aria-label="' + T('后退 0.1 s', 'Step back 0.1 s') + '" title="−0.1 s"'
    ) +
    button(
      'next-step',
      '0.1 s',
      'step-btn',
      'nextFrame',
      'aria-label="' + T('前进 0.1 s', 'Advance 0.1 s') + '" title="+0.1 s"'
    ) +
    '<select id="speed" aria-label="' +
    T('播放速度', 'Playback speed') +
    '">' + speedOptions() + '</select>' +
    '</div></div>' +
    (measured
      ? '<div class="play-options">' +
        button('overlay', T('动作线', 'Guide'), 'toggle', 'target', 'aria-pressed="true"') +
        button('zoom', T('放大人物', 'Zoom'), 'toggle', 'zoom', 'aria-pressed="false"') +
        button('unloop', T('整段回放', 'Full clip'), 'toggle', 'repeat', 'hidden') +
        '</div>' + zoomControls('replay-zoom', true)
      : selecting
        ? ''
        : '<div class="play-options">' +
          button('unloop', T('整段回放', 'Full clip'), 'toggle', 'repeat', 'hidden') +
          '</div>') +
    '</div>'
  )
}

export function nearest(report, time) {
  if (!report?.records?.length) return null
  const i = Math.round((time - report.start) * report.fps)
  return report.records[clamp(i, 0, report.records.length - 1)] ?? null
}
function at(p, w, h) {
  return [p[0] * w, p[1] * h]
}
function line(ctx, a, b, width, color) {
  ctx.lineCap = 'round'
  ctx.lineWidth = width
  ctx.strokeStyle = color
  ctx.beginPath()
  ctx.moveTo(...a)
  ctx.lineTo(...b)
  ctx.stroke()
}
function ring(ctx, x, y, r, color, width, fill = false) {
  ctx.beginPath()
  ctx.arc(x, y, r, 0, Math.PI * 2)
  if (fill) {
    ctx.fillStyle = color
    ctx.fill()
  } else {
    ctx.lineWidth = width
    ctx.strokeStyle = color
    ctx.stroke()
  }
}
export function guide(ctx, r, w, h, scale, points = true) {
  const { top, boots, origin, size } = position(r.p, w, h)
  const s = scale
  if (points) {
    for (const [a, b] of LINKS) {
      if (r.p[a][2] < 0.6 || r.p[b][2] < 0.6) continue
      line(ctx, at(r.p[a], w, h), at(r.p[b], w, h), 1.6 * s, '#58ecdc')
    }
    for (const j of [1, 2, 7, 8, 9, 10, 11, 12]) {
      if (r.p[j][2] < 0.6) continue
      ring(ctx, ...at(r.p[j], w, h), 2.3 * s, 'white', 1, true)
    }
  }
  ctx.setLineDash([4 * s, 4 * s])
  line(ctx, boots, [boots[0], top[1] - size * 0.28], 2 * s, '#11394c')
  ctx.setLineDash([])
  line(ctx, top, boots, 5 * s, '#fffbec')
  line(ctx, top, boots, 2.8 * s, '#ea521e')
  for (const p of [top, boots]) {
    ring(ctx, ...p, 3 * s, '#ef4917', 1, true)
    ring(ctx, ...p, 3.7 * s, '#fff', 1.6 * s)
  }
  if (size / s < 40) ring(ctx, ...origin, Math.max(19 * s, size * 0.92), '#ec571b', 2.3 * s)
}

export class Player {
  constructor({
    file,
    video,
    info,
    report,
    seed,
    selecting = false,
    start = 0,
    end = info.duration,
    initial = start,
    choose = () => {},
    tick = () => {}
  }) {
    Object.assign(this, { video, info, report, seed, selecting, start, end, choose, tick })
    this.demo = !!report?.demo
    this.running = false
    this.ink = true
    this.zoom = false
    this.zoomFactor = 1
    if (report?.records?.length) this.track = followTrack(report)
    this.time = initial
    this.rate = selecting ? 1 : 0.5
    this.signal = new AbortController()
    const listen = (el, name, fn) => el.addEventListener(name, fn, { signal: this.signal.signal })
    const canvas = (this.canvas = get('#overlay'))
    const stage = (this.stage = get('#stage'))
    const slider = (this.slider = get('#scrub'))
    const size = fit(info.width, info.height, 1280)
    canvas.width = size.width
    canvas.height = size.height
    this.ctx = canvas.getContext('2d')
    if (file && video)
      this.reader = new PausedImages(file, info, (image) => {
        if (this.running || this.signal.signal.aborted) return
        this.pending = false
        this.still = image
        this.draw()
      })
    if (video) {
      video.controls = false
      video.setAttribute('aria-hidden', 'true')
      stage.prepend(video)
      listen(video, 'seeked', () => {
        clearTimeout(this.seekTimer)
        this.draw()
      })
      listen(video, 'loadeddata', () => this.draw())
      listen(video, 'pause', () => {
        if (this.running && !this.loop) this.stop()
      })
      listen(video, 'ended', () => this.stop())
    }
    slider.min = start
    slider.max = end
    get('#ending').textContent = stampTime(end)
    listen(slider, 'input', () => {
      this.unloop()
      this.seek(+slider.value)
    })
    const speed = get('#speed')
    speed.value = selecting ? '1' : '0.5'
    const sliderZoom = get('#replay-zoom')
    const zoomGroup = sliderZoom && bindZoom(sliderZoom, factor => {
      this.zoomFactor = factor
      this.draw()
    })
    listen(speed, 'change', () => {
      this.rate = +speed.value
      if (video) video.playbackRate = this.rate
    })
    listen(get('[data-do=play]'), 'click', () => (this.running ? this.stop() : this.play()))
    for (const [action, delta] of [
      ['back-step', -0.1],
      ['next-step', 0.1]
    ]) {
      listen(get('[data-do=' + action + ']'), 'click', () => {
        this.unloop()
        this.seek(this.time + delta)
      })
    }
    for (const [action, key] of [
      ['overlay', 'ink'],
      ['zoom', 'zoom']
    ]) {
      const b = get('[data-do=' + action + ']')
      if (b)
        listen(b, 'click', () => {
          this[key] = !this[key]
          if (key === 'zoom' && zoomGroup) zoomGroup.hidden = !this.zoom
          b.setAttribute('aria-pressed', String(this[key]))
          this.draw()
        })
    }
    const full = get('[data-do=unloop]')
    if (full)
      listen(full, 'click', () => {
        this.unloop()
        this.seek(this.start)
        this.play()
      })
    if (selecting) this.bindTarget(listen)
    else
      listen(canvas, 'click', (e) => {
        if (!this.hand) return this.running ? this.stop() : this.play()
        // A hand-measured point, in picture coordinates under any zoom.
        const box = canvas.getBoundingClientRect(),
          v = this.view ?? { x: 0, y: 0, w: canvas.width, h: canvas.height }
        this.hand(v.x + ((e.clientX - box.left) / box.width) * v.w, v.y + ((e.clientY - box.top) / box.height) * v.h)
      })
    this.resize = new ResizeObserver(() => this.draw())
    this.resize.observe(stage)
    this.seek(initial)
  }

  bindTarget(listen) {
    const view = this.canvas
    const lens = get('#loupe')
    const point = (e) => {
      if (e.clientX == null) return null
      const rect = view.getBoundingClientRect()
      const scale = Math.min(rect.width / view.width, rect.height / view.height)
      const x = (e.clientX - rect.left - rect.width / 2) / (view.width * scale) + 0.5
      const y = (e.clientY - rect.top - rect.height / 2) / (view.height * scale) + 0.5
      return x >= 0 && x <= 1 && y >= 0 && y <= 1 ? { x, y } : null
    }
    const magnify = (p) => {
      if (!p || !this.video || this.video.readyState < 2) {
        lens.hidden = true
        return
      }
      lens.hidden = false
      lens.style.left = p.x > 0.5 ? '12px' : 'auto'
      lens.style.right = p.x > 0.5 ? 'auto' : '12px'
      const ctx = lens.getContext('2d')
      const { width, height } = this.info
      const w = Math.max(48, Math.max(width, height) * 0.13)
      ctx.fillStyle = '#152528'
      ctx.fillRect(0, 0, 224, 224)
      const image = this.still?.canvas || this.video
      const scale = this.still ? image.width / width : 1
      ctx.drawImage(
        image,
        (width * p.x - w / 2) * scale,
        (height * p.y - w / 2) * scale,
        w * scale,
        w * scale,
        0,
        0,
        224,
        224
      )
      ring(ctx, 112, 112, 17, 'white', 5)
      ring(ctx, 112, 112, 17, '#db4a11', 3)
    }
    const place = (p) => {
      if (!p || this.pending || (!this.still && this.video?.seeking)) return
      this.stop()
      this.seed = { ...p, t: this.time }
      this.cursor = null
      lens.hidden = true
      this.choose(this.seed)
      this.draw()
    }
    listen(view, 'pointerdown', (e) => {
      this.stop()
      view.setPointerCapture(e.pointerId)
      magnify(point(e))
    })
    listen(view, 'pointermove', (e) => {
      if (view.hasPointerCapture(e.pointerId)) magnify(point(e))
    })
    listen(view, 'pointerup', (e) => {
      lens.hidden = true
      if (view.hasPointerCapture(e.pointerId)) place(point(e))
    })
    listen(view, 'pointercancel', () => {
      lens.hidden = true
    })
    listen(view, 'keydown', (e) => {
      if (!['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', ' ', 'Enter', 'Escape'].includes(e.key))
        return
      e.preventDefault()
      this.stop()
      const p = this.cursor || { x: this.seed?.x ?? 0.5, y: this.seed?.y ?? 0.5 }
      if (e.key === 'Enter' || e.key === ' ') {
        place(p)
        return
      }
      if (e.key === 'Escape') {
        this.cursor = null
        lens.hidden = true
        this.draw()
        return
      }
      const step = e.shiftKey ? 0.04 : 0.005
      this.cursor = {
        x: clamp(p.x + step * ((e.key === 'ArrowRight') - (e.key === 'ArrowLeft')), 0, 1),
        y: clamp(p.y + step * ((e.key === 'ArrowDown') - (e.key === 'ArrowUp')), 0, 1)
      }
      magnify(this.cursor)
      this.draw()
    })
    listen(view, 'blur', () => {
      this.cursor = null
      lens.hidden = true
      this.draw()
    })
  }

  draw() {
    if (this.signal.signal.aborted) return
    const { canvas, ctx, video, report, time } = this
    const { width: w, height: h } = canvas
    const pixel = 1 / Math.max(0.01, Math.min(this.stage.clientWidth / w, this.stage.clientHeight / h))
    ctx.clearRect(0, 0, w, h)
    const wait = get('#frame-wait')
    const frame = this.running ? null : this.still
    const pending = this.pending || (!frame && video && (video.seeking || video.readyState < 2))
    canvas.dataset.ready = pending ? 'waiting' : frame ? 'exact' : this.demo ? 'demo' : 'player'
    const mark = get('[data-do=mark]')
    if (mark) mark.disabled = !!pending && !this.running
    const note = get('#annotation')
    if (note) note.hidden = !!pending
    wait.hidden = !pending
    if (pending) return
    if (frame) ctx.drawImage(frame.canvas, 0, 0, w, h)
    if (this.selecting) {
      const p = this.cursor || (this.seed && Math.abs(time - this.seed.t) < 0.06 ? this.seed : null)
      if (p) {
        ring(ctx, p.x * w, p.y * h, 16 * pixel, '#fff', 5 * pixel)
        ring(ctx, p.x * w, p.y * h, 16 * pixel, '#e03d0c', 2.7 * pixel)
        ring(ctx, p.x * w, p.y * h, 3 * pixel, '#e03d0c', 1, true)
      }
      return
    }
    if (!report?.records.length) return
    const r = nearest(report, time)
    if (note)
      note.textContent = !r?.p
        ? T('这里没有读数', 'No reading here')
        : (Math.abs(r.lean) < 1 ? T('接近竖直', 'Nearly upright') : sideName(r.lean)) +
          ' · ' +
          Math.round(Math.abs(r.lean)) +
          '°'
    const visual = this.track(time)
    const focus = visual.frame
    const origin = focus && [focus.origin[0] * w / report.width, focus.origin[1] * h / report.height]
    const zoom = this.zoom && focus
      ? 1 + (clamp((0.41 * report.height * this.zoomFactor) / focus.size, 1, 10) - 1) * focus.strength : 1
    ctx.save()
    if (zoom > 1) {
      const x = clamp(origin[0] - w / (2 * zoom), 0, w - w / zoom),
        y = clamp(origin[1] - h / (2 * zoom), 0, h - h / zoom)
      ctx.scale(zoom, zoom)
      ctx.translate(-x, -y)
      if (frame || video?.readyState >= 2) ctx.drawImage(frame?.canvas || video, 0, 0, w, h)
    }
    const view = zoom > 1
      ? { x: clamp(origin[0] - w / (2 * zoom), 0, w - w / zoom), y: clamp(origin[1] - h / (2 * zoom), 0, h - h / zoom), w: w / zoom, h: h / zoom }
      : { x: 0, y: 0, w, h }
    // A chosen measure replaces the lean line with that measure's own marking.
    // The skeleton, the marking of the chosen measure and its text tags each have their own switch.
    const chosen = this.measure?.(time)
    if (chosen) {
      const u = pixel / zoom
      const p = r?.p?.map(([x, y, v]) => [x * w, y * h, v])
      if (p && this.ink) bones(ctx, p, LINKS, u)
      if (p && chosen.show && this.markAll) for (const k of this.markAll) if (k !== chosen.key) annotate(ctx, p, k, u, view, false)
      const drawn = p && chosen.show && Number.isFinite(chosen.value) && annotate(ctx, p, chosen.key, u, view, chosen.tags)
      badges(ctx, view, u, {
        key: chosen.key,
        value: drawn ? chosen.value : null,
        stamp: stampTime(time) + ' · F' + chosen.index,
        note: !p || drawn || !chosen.show ? null : [1, 2, 7, 8, 9, 10, 11, 12].some((j) => p[j][2] < 0.55) ? T('部分关节隐藏', 'Some joints hidden') : T('这一刻读不出这一项', 'No reading for this here'),
        left: p ? (p[1][0] + p[2][0] + p[11][0] + p[12][0]) / 4 > view.x + view.w / 2 : false
      })
      if (note) note.hidden = true
    } else if (this.ink && visual.row.p) {
      const { size } = position(visual.row.p, w, h)
      guide(ctx, visual.row, w, h, pixel / zoom, (size * zoom) / pixel >= 50)
    }
    if (this.handLine?.length) {
      const u = pixel / zoom
      for (const [color, width] of [['#0a2337', 7 * u], ['#ffec47', 3.6 * u]]) {
        ctx.strokeStyle = color
        ctx.fillStyle = color
        ctx.lineWidth = width
        ctx.lineCap = 'round'
        ctx.beginPath()
        ctx.moveTo(...this.handLine[0])
        ctx.lineTo(...this.handLine.at(-1))
        ctx.stroke()
        for (const q of this.handLine) {
          ctx.beginPath()
          ctx.arc(q[0], q[1], width, 0, Math.PI * 2)
          ctx.fill()
        }
      }
    }
    ctx.restore()
    this.view = view
    this.afterDraw?.()
  }
  update() {
    this.slider.value = this.time
    this.slider.setAttribute('aria-valuetext', stampTime(this.time))
    get('#stamp').textContent = stampTime(this.time)
    this.draw()
    this.tick(this.time)
  }
  setButton() {
    const b = get('[data-do=play]')
    if (b)
      b.innerHTML = this.running
        ? icon('pause', 18) + T('暂停', 'Pause')
        : icon('play', 18) + T('播放', 'Play')
  }
  move(time) {
    this.time = clamp(time, this.start, this.end)
    if (!this.running && this.reader) {
      this.pending = true
      this.still = null
      this.reader.select(this.time)
    }
    const v = this.video
    if (v) {
      if (Math.abs(v.currentTime - this.time) > 0.0001 || v.readyState < 2) v.currentTime = this.time
      clearTimeout(this.seekTimer)
      // Some WebKit decoders stay suspended on a seek after the element
      // returns to the page. Wake only a stuck, muted, paused decoder.
      this.seekTimer = setTimeout(async () => {
        if (!v.seeking || this.running || this.signal.signal.aborted) return
        try {
          await v.play()
        } catch {
          return
        }
        if (this.running || this.signal.signal.aborted) return
        v.pause()
        if (Math.abs(v.currentTime - this.time) > 0.001) v.currentTime = this.time
        this.draw()
      }, 380)
    }
    this.update()
  }
  seek(time) {
    this.stop(false)
    this.move(time)
  }
  unloop() {
    this.loop = null
    const b = get('[data-do=unloop]')
    if (b) b.hidden = true
    const note = get('#watching')
    if (note) note.hidden = true
  }
  replay(start, end) {
    this.loop = { start, end }
    const b = get('[data-do=unloop]')
    if (b) b.hidden = false
    this.seek(start)
    this.play()
  }
  async play() {
    const span = this.loop || this
    if (this.time < span.start || this.time >= span.end - 0.02) this.move(span.start)
    if (this.running) return
    this.reader?.skip()
    this.pending = false
    this.still = null
    this.running = true
    this.draw()
    const token = (this.playToken = {})
    this.setButton()
    let last = performance.now()
    const step = (now) => {
      if (!this.running || this.playToken !== token) return
      this.time = this.video
        ? this.video.currentTime
        : this.time + Math.min(100, now - last) * 0.001 * this.rate
      last = now
      const area = this.loop || this
      if (this.time >= area.end - 0.006) {
        if (this.loop) this.move(this.loop.start)
        else {
          this.stop()
          this.move(this.start)
          return
        }
      }
      this.update()
      this.raf = requestAnimationFrame(step)
    }
    if (this.video) {
      this.video.playbackRate = this.rate
      try {
        await this.video.play()
      } catch {
        if (this.playToken === token) this.stop()
        return
      }
    }
    if (this.running && this.playToken === token) this.raf = requestAnimationFrame(step)
  }
  stop(freeze = true) {
    const prior = this.running
    this.running = false
    this.video?.pause()
    cancelAnimationFrame(this.raf)
    this.setButton()
    if (prior && freeze && this.reader && !this.signal.signal.aborted) this.move(this.time)
  }
  destroy() {
    clearTimeout(this.seekTimer)
    this.reader?.close()
    this.signal.abort()
    this.resize.disconnect()
    this.stop()
  }
}
