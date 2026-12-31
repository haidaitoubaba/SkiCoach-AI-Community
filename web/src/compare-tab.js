import { T, h, get, all, icon, button, stampTime, sideName } from './ui.js'
import { projected, asPercent } from './kinematics.js'
import { eligible } from './motion.js'
import { clamp } from './math.js'
import { LINKS } from './pose.js'
import { annotate, bones, badges } from './annotate.js'
import { newVideo, loadVideo, releaseVideo, scan } from './media.js'
import { defaultRate } from './sampling.js'
import { segments, pickSegment } from './segments.js'
import { criteria } from './catalog.js'
import { sourceLinks } from './international.js'
import { common, metricName, groupList } from './tabs.js'
import { pop, dismiss, overlay } from './notices.js'

// Compare: a suggested official demonstration to watch, and a side-by-side of
// two turns that the app can read itself (two of this run, or another video
// the person picks). Both sides are lined up by progress through the turn.
const mirror = (row) => (row?.p ? { ...row, lean: -row.lean, p: row.p.map(([x, y, v]) => [1 - x, y, v]) } : row)
const show = (v, k) => (Number.isFinite(v) ? v.toFixed(0) + (asPercent(k) ? '%' : '°') : '—')
const turnsOf = (report) => report.turns.filter(eligible)
const demoTitle = (c) => T(c.zh, c.en) + ' · ' + (c.org || 'CSIA') + (c.course ? ' L' + c.course : '')

export function mountCompare(panel, s, player, frames, hooks) {
  const stop = new AbortController()
  const own = turnsOf(s.report)
  const level = s.profile?.level ?? s.day?.level ?? 'parallel'
  s.compare ??= {}
  const c = s.compare
  let ref = c.ref ?? null,
    video = null,
    url = null,
    job = null,
    table = null,
    canvas = null,
    refFrames = null,
    frame = null,
    mine = null,
    mineFrame = null,
    flipped = false

  const suggestion = () => {
    try {
      return pickSegment({ ...criteria(s.profile ?? s.day ?? {}), association: 'auto' }, T(false, true))
    } catch {
      return null
    }
  }
  function home(problem = '') {
    endPair()
    const pick = c.demo ? segments.find((x) => x.key === c.demo) : suggestion()
    const others = segments.filter((x) => x.stage && x.end - x.start >= 3 && x.view !== 'mixed')
    panel.innerHTML =
      `<h3>${T('自己比', 'Compare your own turns')}</h3>` +
      `<p class="caption">${T('两边按弯的进度对齐，同时显示骨架、标注和数字。', 'Both sides are lined up by progress through the turn, with skeleton, marking and numbers.')}</p>` +
      '<div class="actions">' +
      (own.length >= 2 ? button('', T('本趟两个弯互比', 'Two turns of this run'), 'btn', 'compare', 'id="pair-own"') : '') +
      (s.demo ? '' : button('', T('用自己的视频当示范', 'Use a video of mine as the demo'), 'btn', 'film', 'id="pair-file"')) +
      '</div><input type="file" id="pair-input" accept="video/*" hidden>' +
      `<p class="problem" id="pair-problem" role="alert"${problem ? '' : ' hidden'}>${problem}</p>` +
      '<div id="pair-wait" hidden><progress max="1" value="0"></progress><span></span>' +
      button('', T('取消', 'Cancel'), 'text-link', null, 'id="pair-cancel"') +
      '</div>' +
      `<h3>${T('官方示范', 'Official demonstration')}</h3>` +
      (pick
        ? `<p><b>${demoTitle(pick)}</b> · ${Math.round(pick.start)}–${Math.round(pick.end)} s</p><div class="actions">` +
          button('', T('播放示范', 'Play the demonstration'), 'btn primary', 'play', 'id="demo-play"') +
          '</div><div class="demo-film" id="demo-film"></div>'
        : `<p class="caption">${T('没有找到合适的官方示范。', 'No suitable official demonstration was found.')}</p>`) +
      `<p class="caption">${T('官方示范是协会发布的外部视频，需要联网，只能观看。软件读不到它的画面，所以不能和它对比骨架和数字。', 'Official demonstrations are outside videos published by the associations. They need a connection and are for watching only. The app cannot read their pictures, so it cannot compare skeletons or numbers with them.')}</p>` +
      `<details class="fold"><summary>${T('换一段示范', 'Another demonstration')}</summary><ul class="demo-list">${others
        .map((x) => `<li><button type="button" class="text-link" data-demo="${h(x.key)}">${demoTitle(x)} · ${Math.round(x.start)}–${Math.round(x.end)} s</button></li>`)
        .join('')}</ul></details>`
    const on = (id, name, fn) => get('#' + id, panel)?.addEventListener(name, fn, { signal: stop.signal })
    on('pair-own', 'click', () => {
      c.mode = 'turns'
      ref = c.ref = { report: s.report, frames, file: s.file, name: T('本趟', 'This run'), same: true }
      pair()
    })
    on('pair-file', 'click', () => get('#pair-input', panel).click())
    on('pair-input', 'change', (e) => e.target.files[0] && load(e.target.files[0]))
    on('pair-cancel', 'click', () => job?.abort())
    on('demo-play', 'click', () => {
      const film = get('#demo-film', panel)
      if (!navigator.onLine) {
        film.innerHTML = `<p class="problem">${T('现在没有联网，官方示范放不了。', 'You are offline, so the official demonstration cannot play.')}</p>`
        return
      }
      const { embed, original } = sourceLinks(pick)
      film.innerHTML = `<div class="film"><iframe title="${h(demoTitle(pick))}" referrerpolicy="origin" allow="autoplay; fullscreen; picture-in-picture" src="${h(embed)}"></iframe></div><p class="caption"><a target="_blank" rel="noopener noreferrer" href="${h(original)}">${T('在原网站打开', 'Open on the original site')}</a></p>`
    })
    for (const b of all('[data-demo]', panel))
      b.addEventListener(
        'click',
        () => {
          c.demo = b.dataset.demo
          home()
          get('#demo-play', panel)?.focus()
        },
        { signal: stop.signal }
      )
  }
  async function load(file) {
    const wait = get('#pair-wait', panel),
      problem = get('#pair-problem', panel)
    problem.hidden = true
    wait.hidden = false
    for (const b of all('.actions button', panel)) b.disabled = true
    job = new AbortController()
    const v = newVideo(),
      link = URL.createObjectURL(file)
    try {
      const info = await loadVideo(v, link, job.signal)
      const report = await scan(
        { file, video: v, fps: defaultRate(), selection: { ...info, start: 0, end: Math.min(60, info.duration) } },
        job.signal,
        (p) => {
          if (p.progress == null) return
          get('progress', wait).value = p.progress
          get('span', wait).textContent = T('正在读这段示范 ', 'Reading the demo ') + Math.floor(100 * p.progress) + '%'
        }
      )
      if (!turnsOf(report).length) throw Error('turns')
      c.mode = 'file'
      ref = c.ref = { report, file, name: file.name, frames: report.records.map((row) => projected(row, report.width, report.height, level)) }
      c.b = null
      pair()
    } catch (e) {
      if (stop.signal.aborted) return
      home(
        job.signal.aborted
          ? ''
          : e.message === 'turns'
            ? T('这段视频里没有读到完整的弯，换一段试试。', 'No complete turn was found in that video. Try another one.')
            : T('这段视频读不了，换一段试试。', 'That video could not be read. Try another one.')
      )
    } finally {
      releaseVideo(v)
      URL.revokeObjectURL(link)
      job = null
    }
  }
  function endPair() {
    if (video) releaseVideo(video)
    if (url) URL.revokeObjectURL(url)
    video = url = canvas = mine = table = null
    get('.report-work')?.classList.remove('pairing')
    player.afterDraw = null
  }
  const turnA = () => own.find((t) => t.number === c.a) ?? own[0]
  const turnB = () => turnsOf(ref.report).find((t) => t.number === c.b)
  function pair() {
    endPair()
    const theirs = turnsOf(ref.report)
    c.a = turnA()?.number
    if (!turnB()) {
      // Start from a turn to the same side, and a different one within the same run.
      const a = turnA()
      const same = theirs.filter((t) => t.side === a.side && !(ref.same && t.number === a.number))
      c.b = (same[0] ?? theirs.find((t) => !(ref.same && t.number === a.number)) ?? theirs[0]).number
    }
    const options = (list, chosen) =>
      list.map((t) => `<option value="${t.number}"${t.number === chosen ? ' selected' : ''}>${T('第 ' + t.number + ' 弯', 'Turn ' + t.number)} · ${sideName(t.side)}</option>`).join('')
    panel.innerHTML =
      '<div class="pair-head">' +
      button('', T('返回', 'Back'), 'text-link', 'back', 'id="pair-back"') +
      `<label class="field"><span>${T('左：我的', 'Left: mine')}</span><select id="pair-a">${options(own, c.a)}</select></label>` +
      `<label class="field"><span>${T('右：', 'Right: ')}${h(ref.name)}</span><select id="pair-b">${options(theirs, c.b)}</select></label></div>` +
      '<div id="pair-measures"></div>' +
      '<div class="pair-stage"><canvas id="pair-mine"></canvas><canvas id="pair-canvas"></canvas></div>' +
      `<p class="caption" id="pair-note"></p>` +
      `<table class="pair-table"><thead><tr><th></th><th>${T('我的', 'Mine')}</th><th>${ref.same ? T('另一个弯', 'Other turn') : T('示范', 'Demo')}</th><th>${T('相差', 'Gap')}</th></tr></thead><tbody></tbody></table>`
    canvas = get('#pair-canvas', panel)
    table = get('tbody', panel)
    measures()
    mine = get('#pair-mine', panel)
    // Both pictures have the same size and frame the skier the same way, so they can be read against each other.
    for (const cv of [mine, canvas]) {
      cv.width = 540
      cv.height = 720
    }
    frame = null
    mineFrame = null
    get('.report-work')?.classList.add('pairing')
    player.afterDraw = () => paint()
    if (ref.file) {
      video = newVideo()
      url = URL.createObjectURL(ref.file)
      video.src = url
      video.addEventListener('seeked', () => paint(), { signal: stop.signal })
      video.addEventListener('loadeddata', () => paint(), { signal: stop.signal })
    }
    get('#pair-back', panel).addEventListener('click', () => {
      c.mode = null
      player.unloop()
      home()
    })
    const change = () => {
      frame = mineFrame = null
      c.a = +get('#pair-a', panel).value
      c.b = +get('#pair-b', panel).value
      ready()
    }
    get('#pair-a', panel).addEventListener('change', change)
    get('#pair-b', panel).addEventListener('change', change)
    ready()
  }
  // The measure being compared is chosen here too, without going back to Angles.
  function measures() {
    const node = get('#pair-measures', panel)
    if (!node) return
    const five = common()
    const chip = (k) => `<button type="button" class="chip" data-pair-metric="${k}" aria-pressed="${k === s.metric}">${metricName(k)}</button>`
    // The full list opens as a sheet with its own close button. Inside the page it could slide
    // under the fixed video, where it could be neither opened nor closed.
    node.innerHTML = `<div class="chips pair-chips" role="group" aria-label="${T('对比哪个量', 'Measure to compare')}">${five.map(chip).join('')}${five.includes(s.metric) ? '' : chip(s.metric)}<button type="button" class="chip more" id="pair-more">${T('全部 31 项', 'All 31 measures')}</button></div>`
  }
  function choose(key) {
    s.metric = key
    measures()
    hooks.redraw()
    paint()
  }
  function sheet() {
    pop({
      title: T('对比哪个量', 'Measure to compare'),
      body: `<p class="caption">${T('点一个量，两个画面一起换。带 ★ 的是你常用的 5 个。', 'Tap a measure to change both pictures. A ★ marks your five.')}</p>` + groupList(s.metric, common(), 'sheet-metric')
    })
  }
  overlay.addEventListener(
    'click',
    (e) => {
      const b = e.target.closest('[data-sheet-metric]')
      if (!b) return
      dismiss()
      choose(b.dataset.sheetMetric)
    },
    { signal: stop.signal }
  )
  function ready() {
    const a = turnA(),
      b = turnB()
    flipped = a.side !== b.side
    refFrames = flipped
      ? ref.report.records.map((row) => projected(mirror(row), ref.report.width, ref.report.height, level))
      : ref.frames
    get('#pair-note', panel).textContent = flipped
      ? T('两个弯方向相反，右边的画面已左右翻转，方便直接比。', 'The two turns go opposite ways, so the right-hand picture is flipped left to right for a direct comparison.')
      : ''
    player.replay(a.start, a.end)
    const note = get('#watching')
    if (note) {
      note.hidden = false
      note.textContent = T('循环回放 · 第 ' + a.number + ' 弯', 'Looping · Turn ' + a.number) + ' · ' + stampTime(a.start) + ' – ' + stampTime(a.end)
    }
  }
  let last = null
  function at(time) {
    const a = turnA(),
      b = turnB()
    const p = clamp((time - a.start) / Math.max(0.05, a.end - a.start), 0, 1)
    return { p, a, b, tb: b.start + p * (b.end - b.start), ratio: (b.end - b.start) / Math.max(0.05, a.end - a.start) }
  }
  // One side of the comparison: the picture framed on the skier, then skeleton, marking and number.
  function side(cv, held, { report, row, image, mirrored, value, stamp }) {
    const g = cv.getContext('2d'),
      { width: w, height: hh } = cv
    g.save()
    g.fillStyle = '#0d2733'
    g.fillRect(0, 0, w, hh)
    const sw = report.width,
      sh = report.height
    let box = { x: 0, y: 0, w: sw, h: (sw * hh) / w }
    const pts = row?.p?.map(([x, y, v]) => [x * sw, y * sh, v])
    if (pts) {
      const xs = pts.map((q) => q[0]),
        ys = pts.map((q) => q[1])
      const tall = Math.max(40, Math.max(...ys) - Math.min(...ys))
      // Ease the frame, so it does not shake with every small change in pose.
      const want = { h: tall * 1.75, x: (Math.min(...xs) + Math.max(...xs)) / 2, y: (Math.min(...ys) + Math.max(...ys)) / 2 }
      const f = held.frame
      held.frame = f && Math.abs(f.x - want.x) < want.h ? { h: f.h + (want.h - f.h) * 0.2, x: f.x + (want.x - f.x) * 0.35, y: f.y + (want.y - f.y) * 0.35 } : want
      const bw = (held.frame.h * w) / hh
      box = { x: held.frame.x - bw / 2, y: held.frame.y - held.frame.h / 2, w: bw, h: held.frame.h }
    }
    const zoom = w / box.w
    g.scale(zoom, zoom)
    g.translate(-box.x, -box.y)
    if (image) {
      if (mirrored) {
        g.save()
        g.translate(sw, 0)
        g.scale(-1, 1)
        g.drawImage(image, 0, 0, sw, sh)
        g.restore()
      } else g.drawImage(image, 0, 0, sw, sh)
    }
    // On a phone each picture is narrow, so lines and tags are drawn smaller to leave the skier visible.
    const wide = Math.max(1, cv.clientWidth)
    const u = (Math.max(0.01, w / wide) * clamp(wide / 300, 0.62, 1)) / zoom
    if (pts && player.ink) bones(g, pts, LINKS, u)
    const marks = s.marks !== false
    const drawn = pts && marks && Number.isFinite(value) && annotate(g, pts, s.metric, u, box, s.tags !== false)
    badges(g, box, u, {
      key: s.metric,
      value: drawn ? value : null,
      stamp,
      note: pts ? (drawn || !marks ? null : T('这一刻读不出这一项', 'No reading for this here')) : T('这里没有读数', 'No reading here')
    })
    g.restore()
  }
  const holdA = { frame: null },
    holdB = { frame: null }
  function paint() {
    if (!canvas || !last) return
    const report = ref.report
    const i = clamp(Math.round((last.tb - report.start) * report.fps), 0, report.records.length - 1)
    if (frame === null) holdB.frame = null
    if (mineFrame === null) holdA.frame = null
    frame = mineFrame = true
    side(canvas, holdB, {
      report,
      row: flipped ? mirror(report.records[i]) : report.records[i],
      image: video && video.readyState >= 2 ? video : null,
      mirrored: flipped,
      value: refFrames[i]?.[s.metric],
      stamp: stampTime(last.tb) + ' · ' + Math.round(100 * last.p) + '%'
    })
    const run = s.report,
      k = clamp(Math.round((player.time - run.start) * run.fps), 0, run.records.length - 1)
    side(mine, holdA, {
      report: run,
      row: run.records[k],
      image: (!player.running && player.still?.canvas) || (player.video?.readyState >= 2 ? player.video : null),
      mirrored: false,
      value: frames[k]?.[s.metric],
      stamp: stampTime(player.time) + ' · ' + Math.round(100 * last.p) + '%'
    })
    const now = frames[k] ?? {}
    const five = common()
    const keys = five.includes(s.metric) ? five : [...five, s.metric]
    table.innerHTML = keys
      .map((key) => {
        const x = now[key],
          y = refFrames[i]?.[key]
        const gap = Number.isFinite(x) && Number.isFinite(y) ? x - y : null
        return `<tr${key === s.metric ? ' class="on"' : ''}><th><button type="button" class="text-link" data-pair-metric="${key}">${metricName(key)}</button></th><td>${show(x, key)}</td><td>${show(y, key)}</td><td>${gap == null ? '—' : (gap > 0 ? '+' : '') + gap.toFixed(0)}</td></tr>`
      })
      .join('')
  }
  panel.addEventListener(
    'click',
    (e) => {
      if (e.target.closest('#pair-more')) return sheet()
      const b = e.target.closest('[data-pair-metric]')
      if (!b) return
      choose(b.dataset.pairMetric)
    },
    { signal: stop.signal }
  )
  function tick(time) {
    if (!c.mode || !canvas) return
    last = at(time)
    if (video) {
      const drift = Math.abs(video.currentTime - last.tb)
      if (player.running) {
        video.playbackRate = clamp(player.rate * last.ratio, 0.07, 8)
        if (drift > 0.2) video.currentTime = last.tb
        if (video.paused) video.play().catch(() => {})
      } else {
        if (!video.paused) video.pause()
        if (drift > 0.01) video.currentTime = last.tb
      }
    }
    paint()
  }
  if (c.mode && ref) pair()
  else home()
  return {
    tick,
    pause: () => video?.pause(),
    close() {
      stop.abort()
      job?.abort()
      endPair()
    }
  }
}

// The official demonstrations on their own, from the home page.
export function demoShelf() {
  const list = segments.filter((x) => x.stage && x.end - x.start >= 3 && x.view !== 'mixed')
  pop({
    title: T('官方示范', 'Official demonstrations'),
    body:
      `<p class="caption">${T('协会发布的外部视频，需要联网。点一段在这里播放。', 'Outside videos published by the associations. They need a connection. Tap one to play it here.')}</p><div class="demo-film" id="shelf-film"></div><ul class="demo-list">` +
      list.map((x) => `<li><button type="button" class="text-link" data-shelf="${h(x.key)}">${demoTitle(x)} · ${Math.round(x.start)}–${Math.round(x.end)} s</button></li>`).join('') +
      '</ul>'
  })
  for (const b of all('[data-shelf]'))
    b.addEventListener('click', () => {
      const pick = list.find((x) => x.key === b.dataset.shelf),
        film = get('#shelf-film')
      if (!navigator.onLine) {
        film.innerHTML = `<p class="problem">${T('现在没有联网，官方示范放不了。', 'You are offline, so the official demonstration cannot play.')}</p>`
        return
      }
      const { embed, original } = sourceLinks(pick)
      film.innerHTML = `<div class="film"><iframe title="${h(demoTitle(pick))}" referrerpolicy="origin" allow="autoplay; fullscreen; picture-in-picture" src="${h(embed)}"></iframe></div><p class="caption"><a target="_blank" rel="noopener noreferrer" href="${h(original)}">${T('在原网站打开', 'Open on the original site')}</a></p>`
      film.scrollIntoView({ block: 'nearest' })
    })
}
