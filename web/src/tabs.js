import { T, h, get, all, icon, button, stampTime, sideName, sec } from './ui.js'
import { study, channels, asPercent, preciseCSV, timeOf } from './kinematics.js'
import { names, metricHint, metricTitle, saveBlob } from './analysis-view.js'
import { nearest } from './player.js'
import { clamp } from './math.js'
import { eligible } from './motion.js'
import { drills, playDrill } from './drills.js'
import { mountCompare } from './compare-tab.js'
import { groups, readTiles, writeTiles, placeTile, defaultTiles } from './measures.js'

// One video, four tabs. Every tab works the same player, so tapping a time
// anywhere moves the picture above.
export const tabKeys = ['lesson', 'turns', 'angles', 'compare']
const tabNames = () => ({
  lesson: T('诊断', 'Diagnosis'),
  turns: T('逐弯', 'Turns'),
  angles: T('角度', 'Angles'),
  compare: T('对照', 'Compare')
})
// The five measures kept in view. The person can change them, and the choice stays on this device.
export const common = () => readTiles()
const shortName = () => ({
  ankleSpan: T('脚距', 'Feet apart'),
  body: T('身体倾斜', 'Body lean'),
  kneeL: T('左膝', 'Left knee'),
  kneeR: T('右膝', 'Right knee'),
  kneeSpan: T('膝距比', 'Knees apart')
})
export const metricName = (k) => shortName()[k] ?? names()[k]
const show = (v, k) => (Number.isFinite(v) ? v.toFixed(asPercent(k) ? 0 : 0) + (asPercent(k) ? '%' : '°') : '—')

export function tabsHTML(s, panels, allowed = tabKeys) {
  const now = allowed.includes(s.tab) ? s.tab : allowed[0]
  const title = tabNames()
  return (
    '<div class="tabs" role="tablist" aria-label="' +
    T('这趟滑行', 'This run') +
    '"' +
    (allowed.length < 2 ? ' hidden' : '') +
    '>' +
    allowed
      .map(
        (k) =>
          `<button type="button" role="tab" id="tab-${k}" data-tab="${k}" aria-controls="panel-${k}" aria-selected="${k === now}" tabindex="${k === now ? 0 : -1}">${title[k]}</button>`
      )
      .join('') +
    '</div>' +
    allowed
      .map((k) => `<div class="tab-panel" role="tabpanel" id="panel-${k}" aria-labelledby="tab-${k}"${k === now ? '' : ' hidden'}>${panels[k] ?? ''}</div>`)
      .join('')
  )
}

// Every drill in one place, for the day the suggested one does not suit.
export function drillShelf() {
  return (
    '<details class="fold" id="all-drills"><summary>' +
    T('全部练习', 'All drills') +
    '</summary><ul class="drill-list">' +
    drills()
      .map(
        (d, i) =>
          `<li><div><b>${d.name}</b><p>${d.cue}</p><small>${h(d.org)}</small></div>${button('shelf-drill', T('看示范', 'Watch'), 'btn small', 'play', 'data-n="' + i + '"')}<div class="lesson-film"></div></li>`
      )
      .join('') +
    '</ul></details>'
  )
}

// The readings as one line with the turns shaded behind it.
function curve(report, frames, key) {
  const wide = 600,
    tall = 150
  const values = frames.map((f) => f[key])
  const real = values.filter(Number.isFinite)
  if (real.length < 2) return `<p class="caption">${T('这一项在这段视频里读不出来。', 'This measure cannot be read in this clip.')}</p>`
  let low = Math.min(...real),
    high = Math.max(...real)
  if (low > 0 && !asPercent(key) && high - low < 20) [low, high] = [low - 5, high + 5]
  if (low < 0 && high > 0) {
    const most = Math.max(-low, high)
    low = -most
    high = most
  }
  if (high - low < 1) high = low + 1
  const n = values.length
  const x = (i) => (wide * i) / Math.max(1, n - 1)
  const y = (v) => 8 + (tall - 16) * (1 - (v - low) / (high - low))
  let d = '',
    open = false
  values.forEach((v, i) => {
    if (!Number.isFinite(v)) return (open = false)
    d += (open ? 'L' : 'M') + x(i).toFixed(1) + ' ' + y(v).toFixed(1)
    open = true
  })
  const bands = report.turns
    .filter(eligible)
    .map((t) => `<rect x="${x(t.a).toFixed(1)}" y="0" width="${(x(t.b) - x(t.a)).toFixed(1)}" height="${tall}" class="${t.side < 0 ? 'band-left' : 'band-right'}"/>`)
    .join('')
  const zero = low < 0 && high > 0 ? `<line x1="0" x2="${wide}" y1="${y(0)}" y2="${y(0)}" class="zero"/>` : ''
  const unit = asPercent(key) ? '%' : '°'
  return (
    `<div class="curve" id="curve" data-n="${n}"><svg viewBox="0 0 ${wide} ${tall}" preserveAspectRatio="none" aria-hidden="true">${bands}${zero}<path d="${d}" fill="none" vector-effect="non-scaling-stroke"/></svg>` +
    `<span class="curve-top">${Math.round(high)}${unit}</span><span class="curve-low">${Math.round(low)}${unit}</span><i id="curve-now"></i></div>` +
    `<p class="caption">${T('深浅色块是一个个弯。点曲线任意位置，视频跳到那一刻。', 'Each shaded block is one turn. Tap anywhere on the line to jump there.')}</p>`
  )
}

// The 31 measures as groups of buttons. `attr` names the data attribute a tap is read from.
export function groupList(key, tiles, attr = 'pick') {
  return groups
    .map(
      ([id, zh, en, hintZh, hintEn, keys]) =>
        `<section class="measure-group" aria-labelledby="${attr}-group-${id}"><h4 id="${attr}-group-${id}">${T(zh, en)}</h4><p>${T(hintZh, hintEn)}</p><div class="chips">${keys
          .map((k) => `<button type="button" class="chip" data-${attr}="${k}" aria-pressed="${k === key}">${names()[k]}${tiles.includes(k) ? '<i aria-hidden="true">★</i><span class="sr">' + T('，在常用的 5 个里', ', among your five') + '</span>' : ''}</button>`)
          .join('')}</div></section>`
    )
    .join('')
}
function anglesHTML(s, frames) {
  const key = s.metric
  const tiles = common()
  const extra = !tiles.includes(key)
  const tile = (k, slot) =>
    s.editing && slot != null
      ? `<button type="button" class="tile swap" data-slot="${slot}" aria-pressed="${s.slot === slot}"><small>${metricName(k)}</small><b>${T('换', 'Swap')}</b></button>`
      : `<button type="button" class="tile" data-metric="${k}" aria-pressed="${k === key}"><small>${metricName(k)}</small><b data-value="${k}">—</b></button>`
  const list = groupList(key, tiles)
  return (
    '<div class="tiles">' +
    tiles.map((k, i) => tile(k, i)).join('') +
    (extra && !s.editing ? tile(key) : '') +
    '</div>' +
    (s.editing
      ? `<p class="note" role="status">${s.slot == null ? T('先点上面要换掉的一格。', 'First tap the one above that you want to replace.') : T('再在下面选一个量放进这一格。', 'Now pick a measure below to put there.')}</p><div class="chips">` +
        `<button type="button" class="chip" id="tiles-done">${T('完成', 'Done')}</button><button type="button" class="chip" id="tiles-reset">${T('恢复默认', 'Reset to default')}</button></div>`
      : '<div class="chips marks-row">' +
        `<button type="button" class="chip" id="marks-on" aria-pressed="${s.marks !== false}">${T('标注', 'Marking')}</button>` +
        `<button type="button" class="chip" id="tags-on" aria-pressed="${s.tags !== false}"${s.marks === false ? ' disabled' : ''}>${T('标注文字', 'Marking labels')}</button>` +
        `<button type="button" class="chip" id="tiles-edit">${icon('edit', 14)}${T('换这 5 个', 'Change these five')}</button></div>` +
        `<p class="metric-hint">${metricHint(key)}</p>` +
        curve(s.report, frames, key)) +
    `<details class="fold" id="angle-all"${s.editing || s.allOpen ? ' open' : ''}><summary>${T('全部 31 项，按用途分组', 'All 31 measures, by purpose')}</summary>` +
    `<p class="caption">${T('点一个量，视频上就标出它。带 ★ 的已经在上面 5 个里。', 'Tap a measure to mark it on the video. A ★ means it is one of the five above.')}</p>` +
    list +
    `<div class="chips"><button type="button" class="chip" id="all-close">${T('收起这个列表', 'Close this list')}</button></div>` +
    '</details>' +
    '<details class="fold" id="angle-more"><summary>' +
    T('导出、手量和全部标注', 'Export, hand measuring and every marking') +
    '</summary><div class="chips">' +
    `<button type="button" class="chip" id="mark-all" aria-pressed="${!!s.markAll}">${T('上面 5 个一起标出来', 'Mark all five at once')}</button>` +
    `<button type="button" class="chip" id="hand" aria-pressed="false">${icon('target', 14)}${T('手量一条线', 'Measure a line by hand')}</button>` +
    `<button type="button" class="chip" id="angle-csv">${icon('download', 14)}${T('导出数据', 'Export data')}</button>` +
    '</div><p class="caption" id="hand-note" hidden></p>' +
    `<p class="caption">${T('骨架用视频下面的“动作线”开关。左右按画面里的雪靴排列。读数是画面上的投影，镜头角度、遮挡和识别误差都会影响它，只适合看变化和左右对比。', 'The skeleton has its own Guide switch under the video. Left and right follow the boots on screen. Readings are projections in the picture. Camera angle, hidden joints and detection error all shift them, so use them for change and for left against right.')}</p>` +
    '</details>'
  )
}

function turnsHTML(s, frames) {
  const r = s.report
  const rows = r.turns.filter(eligible)
  if (!rows.length) return `<p class="caption">${T('这段还没有读到完整的弯。', 'No complete turns were found in this clip.')}</p>`
  const peak = (t, k) => {
    const slice = frames.slice(t.a, t.b + 1).map((f) => f[k]).filter(Number.isFinite)
    return slice.length ? Math.max(...slice.map(Math.abs)) : null
  }
  const longest = Math.max(...rows.map((t) => t.duration))
  return (
    `<p class="caption">${T('点一个弯，上面的视频循环慢放这一个弯。', 'Tap a turn to loop it slowly in the video above.')}</p><ol class="turn-rows">` +
    rows
      .map(
        (t) =>
          `<li><button type="button" class="turn-row" data-do="turn" data-n="${t.number}"><i>${t.number}</i><span><b>${sideName(t.side)}</b><small>${stampTime(t.start)} – ${stampTime(t.end)}</small></span>` +
          `<span class="turn-bar"><u style="width:${Math.round((100 * t.duration) / longest)}%"></u><b>${sec(t.duration)}</b></span>` +
          `<span><b>${show(peak(t, 'body'), 'body')}</b><small>${T('最大倾斜', 'Peak lean')}</small></span></button></li>`
      )
      .join('') +
    '</ol>'
  )
}

let closeTabs = null
// Draws the tabs for a run with readings and keeps them in step with the player.
export function mountTabs(s, player, hooks = {}) {
  closeTabs?.()
  const root = get('.pane')
  if (!root) return
  const stop = new AbortController()
  const on = (el, name, fn) => el?.addEventListener(name, fn, { signal: stop.signal })
  const r = s.report
  const measured = r?.records?.length > 0 && !s.interruption
  const frames = measured ? study(r, s.profile?.level ?? s.day?.level ?? 'parallel').frames : []
  s.metric ??= common()[1]
  let hand = null,
    zoomed = false,
    compare = null,
    film = null

  const index = (time) => clamp(Math.round((time - r.start) * r.fps), 0, frames.length - 1)
  const select = (key) => {
    s.tab = key
    for (const b of all('[role=tab]', root)) {
      const active = b.dataset.tab === key
      b.setAttribute('aria-selected', String(active))
      b.tabIndex = active ? 0 : -1
    }
    for (const p of all('.tab-panel', root)) p.hidden = p.id !== 'panel-' + key
    if (key !== 'compare') compare?.pause()
    // Angles are read on a close-up. Zoom in for them, and give the choice back after.
    const close = ['angles', 'compare'].includes(key)
    if (measured && close !== zoomed && player.zoom !== close) get('[data-do=zoom]')?.click()
    zoomed = close
    draw()
    hooks.changed?.(key)
  }
  const measure = (time) => {
    if (!measured || !['angles', 'compare'].includes(s.tab)) return null
    const i = index(time)
    return { key: s.metric, value: frames[i]?.[s.metric], index: i, show: s.marks !== false, tags: s.tags !== false }
  }
  player.measure = measure
  const tick = (time) => {
    if (!measured) return
    const i = index(time)
    if (s.tab === 'angles') {
      for (const b of all('[data-value]', root)) b.textContent = show(frames[i]?.[b.dataset.value], b.dataset.value)
      const now = get('#curve-now')
      if (now) now.style.left = (100 * i) / Math.max(1, frames.length - 1) + '%'
    }
    if (s.tab === 'compare') compare?.tick(time)
  }
  const draw = () => {
    if (!measured) return
    if (s.tab === 'turns') {
      const node = get('#turn-rows')
      if (node && !node.dataset.done) {
        node.innerHTML = turnsHTML(s, frames)
        node.dataset.done = '1'
      }
    }
    if (s.tab === 'angles') {
      get('#panel-angles').innerHTML = anglesHTML(s, frames)
      bindAngles()
    }
    if (s.tab === 'compare' && !compare)
      compare = mountCompare(get('#panel-compare'), s, player, frames, { redraw: () => player.draw(), ...hooks })
    player.draw()
    tick(player.time)
  }
  function bindAngles() {
    const panel = get('#panel-angles')
    for (const b of all('[data-metric]', panel))
      on(b, 'click', () => {
        s.metric = b.dataset.metric
        draw()
      })
    const redraw = () => {
      s.allOpen = !!get('#angle-all')?.open
      const more = !!get('#angle-more')?.open
      draw()
      get('#angle-more').open = more
    }
    for (const b of all('[data-pick]', panel))
      on(b, 'click', () => {
        const key = b.dataset.pick
        if (s.editing && s.slot != null) {
          writeTiles(placeTile(common(), s.slot, key))
          s.slot = null
        }
        s.metric = key
        redraw()
        if (!s.editing) get('#player-here')?.scrollIntoView({ block: 'nearest' })
      })
    for (const b of all('[data-slot]', panel))
      on(b, 'click', () => {
        s.slot = +b.dataset.slot
        redraw()
      })
    on(get('#all-close'), 'click', () => {
      get('#angle-all').open = false
      s.allOpen = false
      get('#tab-angles')?.scrollIntoView({ block: 'nearest' })
    })
    on(get('#tiles-edit'), 'click', () => {
      s.editing = true
      s.slot = null
      redraw()
    })
    on(get('#tiles-done'), 'click', () => {
      s.editing = false
      s.slot = null
      redraw()
    })
    on(get('#tiles-reset'), 'click', () => {
      writeTiles(defaultTiles)
      s.slot = null
      redraw()
    })
    const line = get('#curve')
    const seek = (e) => {
      const box = line.getBoundingClientRect()
      const i = Math.round(clamp((e.clientX - box.left) / box.width, 0, 1) * (frames.length - 1))
      player.unloop()
      player.seek(timeOf(r.records[i]) ?? r.start + i / r.fps)
    }
    on(line, 'pointerdown', (e) => {
      if (!line) return
      line.setPointerCapture?.(e.pointerId)
      seek(e)
    })
    on(line, 'pointermove', (e) => e.buttons && seek(e))
    on(get('#marks-on'), 'click', (e) => {
      s.marks = s.marks === false
      e.currentTarget.setAttribute('aria-pressed', String(s.marks))
      get('#tags-on').disabled = !s.marks
      player.draw()
    })
    on(get('#tags-on'), 'click', (e) => {
      s.tags = s.tags === false
      e.currentTarget.setAttribute('aria-pressed', String(s.tags))
      player.draw()
    })
    on(get('#mark-all'), 'click', (e) => {
      s.markAll = !s.markAll
      e.currentTarget.setAttribute('aria-pressed', String(s.markAll))
      player.markAll = s.markAll ? common() : null
      player.draw()
    })
    on(get('#angle-csv'), 'click', () =>
      saveBlob(new Blob([preciseCSV(r, s.profile?.level ?? 'parallel', r.turns.filter(eligible))], { type: 'text/csv' }), 'turnpeek-angles.csv')
    )
    on(get('#hand'), 'click', (e) => {
      const active = e.currentTarget.getAttribute('aria-pressed') !== 'true'
      e.currentTarget.setAttribute('aria-pressed', String(active))
      const note = get('#hand-note')
      note.hidden = !active
      note.textContent = active ? T('暂停视频，在画面上依次点线的两端，比如板尾和板头。', 'Pause, then tap the two ends of a line in the picture, such as the tail and tip of a ski.') : ''
      hand = active ? [] : null
      player.stop()
      player.hand = active
        ? (x, y) => {
            if (hand.length >= 2) hand = []
            hand.push([x, y])
            player.handLine = hand
            if (hand.length === 2) {
              const [a, b] = hand[0][1] > hand[1][1] ? hand : [hand[1], hand[0]]
              const angle = (Math.atan2(b[0] - a[0], a[1] - b[1]) * 180) / Math.PI
              note.textContent = T('这条线偏离竖直 ', 'This line is ') + Math.abs(angle).toFixed(1) + '°' + T(angle < 0 ? '，向左倒。' : '，向右倒。', angle < 0 ? ' from vertical, to the left.' : ' from vertical, to the right.')
            }
            player.draw()
          }
        : null
      if (!active) player.handLine = null
      player.draw()
    })
    player.markAll = s.markAll ? common() : null
  }
  for (const b of all('[role=tab]', root)) on(b, 'click', () => select(b.dataset.tab))
  on(get('[data-do=overlay]'), 'click', () => s.tab === 'compare' && compare?.tick(player.time))
  on(get('.tabs', root), 'keydown', (e) => {
    const keys = all('[role=tab]', root).map((b) => b.dataset.tab)
    const step = { ArrowRight: 1, ArrowLeft: -1 }[e.key]
    if (!step) return
    e.preventDefault()
    const next = keys[(keys.indexOf(s.tab) + step + keys.length) % keys.length]
    select(next)
    get('#tab-' + next).focus()
  })
  on(root, 'click', (e) => {
    const b = e.target.closest('[data-do=shelf-drill]')
    if (!b) return
    film?.()
    film = playDrill(get('.lesson-film', b.closest('li')), +b.dataset.n)
  })
  const prior = player.tick
  player.tick = (time) => {
    prior(time)
    tick(time)
  }
  closeTabs = () => {
    stop.abort()
    compare?.close()
    film?.()
    player.measure = null
    player.hand = null
    closeTabs = null
  }
  select(all('[role=tab]', root).some((b) => b.dataset.tab === s.tab) ? s.tab : all('[role=tab]', root)[0]?.dataset.tab)
  return { select, close: closeTabs }
}
export const endTabs = () => closeTabs?.()
