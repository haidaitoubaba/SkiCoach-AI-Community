import { T, get, all, sideName, stampTime, sec } from './ui.js'
import { pop, overlay, message } from './notices.js'
import { getEvidence } from './storage.js'
import { fileId } from './file-id.js'
import { frameAt, openFrames } from './paused.js'
import { pairedMoments, targetTimes } from './retest.js'

const title = () => T('并排看两趟', 'Compare the two runs')
const nameOf = (pair) =>
  pair.side
    ? sideName(pair.side)
    : pair.key === 'narrow'
      ? T('双脚较窄时', 'Narrower stance')
      : T('双脚较宽时', 'Wider stance')
const which = (i) => (i ? T('这次', 'This run') : T('上次', 'Earlier run'))
const loading = () => T('正在取画面…', 'Reading frame…')
const unavailable = () =>
  T(
    '这里无法精确取帧。可回到各自记录单独播放。',
    'Precise frames are unavailable. Replay each record separately.'
  )

function panel(day, index) {
  return (
    '<div class="run-image"><b>' +
    which(index) +
    ' · ' +
    day.date +
    '</b>' +
    '<div class="run-visual"><canvas hidden role="img"></canvas><img hidden alt="">' +
    '<span role="status">' +
    loading() +
    '</span></div>' +
    '<span class="run-point"></span><input hidden type="file" accept="video/*,.mp4,.mov,.m4v,.webm">' +
    '<button type="button" class="btn small" hidden>' +
    T('选择' + which(index) + '原片', index ? 'Choose this clip' : 'Choose earlier clip') +
    '</button>' +
    '<div class="run-error" role="alert" hidden></div></div>'
  )
}

export function showRetest(record, previous, session) {
  const days = [previous, record.day]
  const pairs = pairedMoments(...days)
  if (!pairs.length) return
  const journal = !!record.day.follow
  const views = pairs.map((pair, i) => '<option value="' + i + '">' + nameOf(pair) + '</option>').join('')
  pop({
    kind: 'retest',
    title: title(),
    body:
      '<div id="retest-view"><label class="run-choice">' +
      T('对照画面', 'Review together') +
      '<select id="run-selector">' +
      views +
      '</select></label>' +
      '<div class="run-images">' +
      days.map(panel).join('') +
      '</div>' +
      '<div id="run-sync" hidden><label for="run-slider">' +
      T('一起拖动两趟的进度', 'Scrub both turns together') +
      '</label>' +
      '<output for="run-slider"></output><input type="range" id="run-slider" min="0" max="100" step="1" value="50">' +
      '<button type="button" class="text-link">' +
      T('回到关键画面', 'Back to key frames') +
      '</button></div>' +
      '<p class="caption" id="run-note"></p><p class="caption">' +
      (journal
        ? T(
            '这两趟只关联了练习感受，未比较用时。',
            'Linked by practice feedback only. No timing comparison. '
          )
        : '') +
      T(
        '重新选片只供本次查看，关闭后不另存。',
        'Clips chosen here are temporary. No new copies are saved.'
      ) +
      '</p></div>'
  })

  const root = get('#retest-view')
  const alive = () => overlay.open && root.isConnected
  const controller = new AbortController()
  const select = get('#run-selector', root),
    sync = get('#run-sync', root),
    slider = get('#run-slider', root)
  const panels = all('.run-image', root).map((el, i) => ({
    el,
    day: days[i],
    reader: null,
    photos: [],
    opening: true,
    unavailable: false,
    canvas: get('canvas', el),
    image: get('img', el),
    status: get('[role=status]', el),
    point: get('.run-point', el),
    button: get('button', el),
    error: get('.run-error', el),
    input: get('input', el)
  }))
  let current = 0,
    percent = null,
    revision = 0,
    busy = false
  const urls = []
  overlay.addEventListener(
    'close',
    () => {
      controller.abort()
      for (const panel of panels) panel.reader?.close()
      for (const url of urls) URL.revokeObjectURL(url)
    },
    { once: true }
  )

  function refresh() {
    if (!alive()) return
    const pair = pairs[current]
    const both = pair.side && panels.every((p) => p.reader)
    sync.hidden = !both
    if (!both) percent = null
    const times = targetTimes(pair, percent)
    const labels = pair.points.map((pt, i) => ({
      text:
        (pair.side
          ? T('第 ' + pt.number + ' 弯', 'Turn ' + pt.number) + ' · ' + sec(pt.duration) + ' · '
          : '') + stampTime(times[i]),
      target: times[i]
    }))
    const strength = pair.side
      ? percent === null
        ? record.day.method === 'manual'
          ? T('手动标记的时间中点。', 'Midpoints of manually timed turns. ')
          : T(
              '每趟取这一侧用时接近中间值的一弯，看画面倾斜最大时。',
              'Each image shows peak screen lean in a turn of typical duration on this side. '
            )
        : T(
            '两弯分别从开始走到结束。相同进度不保证是同一动作阶段。',
            'Progress is relative to each timed turn. Matching percentages may show different movements. '
          )
      : T(
          '各取双脚在画面里相对较窄或较宽的时刻。远近和机位会改变观感。',
          'Each image is a relatively narrow or wide stance within its own run. Distance and camera position affect the view.'
        )
    const how =
      pair.side && !both && panels.some((p) => !p.reader && !p.unavailable && !p.opening)
        ? T(' 选齐两份原片，就能一起拖动进度。', ' Choose both originals to scrub together.')
        : ''
    get('#run-note', root).textContent = strength + how
    get('output', sync).textContent = percent === null ? T('关键画面', 'Key frames') : percent + '%'
    slider.value = percent ?? 50
    slider.setAttribute('aria-valuetext', get('output', sync).textContent)
    for (const [i, p] of panels.entries()) {
      p.canvas.hidden = p.image.hidden = true
      p.status.hidden = false
      p.status.textContent = loading()
      p.point.textContent = labels[i].text
      const alt = which(i) + ' · ' + p.day.date + ' · ' + nameOf(pair) + ' · ' + labels[i].text
      p.canvas.setAttribute('aria-label', alt)
      p.image.alt = alt
      p.button.hidden = p.opening || !!p.reader || p.unavailable
      const still = percent === null && p.photos.find((photo) => Math.abs(photo.t - times[i]) < 0.001)
      if (still) {
        p.image.src = still.url
        p.image.hidden = false
        p.status.hidden = true
      } else if (!p.reader && !p.opening) {
        p.status.textContent = p.unavailable ? unavailable() : T('需要这趟的原片', 'Original needed')
      }
      p.target = still ? null : times[i]
    }
    revision++
    if (!busy) draw()
  }

  // Coalesce rapid input and commit both decoded images as one revision.
  // Never label a stale canvas with the new timestamp.
  async function draw() {
    busy = true
    while (alive()) {
      const id = revision
      const images = await Promise.all(
        panels.map((p) =>
          p.reader && p.target !== null ? frameAt(p.reader, p.target, 960).catch(() => null) : null
        )
      )
      if (!alive()) break
      if (id !== revision) continue
      for (const [i, p] of panels.entries()) {
        if (!p.reader || p.target === null) continue
        const image = images[i]?.canvas
        if (!image) {
          p.status.textContent = unavailable()
          continue
        }
        p.canvas.width = image.width
        p.canvas.height = image.height
        p.canvas.getContext('2d', { alpha: false }).drawImage(image, 0, 0)
        p.canvas.hidden = false
        p.status.hidden = true
      }
      break
    }
    busy = false
  }

  async function attach(p, file, verify) {
    p.error.hidden = true
    p.opening = true
    refresh()
    try {
      if (verify && (await fileId(file, controller.signal)) !== p.day.id) {
        p.error.textContent = message('relink')
        p.error.hidden = false
        return
      }
      if (!alive()) return
      const reader = await openFrames(file, {})
      if (!alive()) {
        reader?.close()
        return
      }
      p.reader = reader
      p.unavailable = !reader
    } catch {
      p.error.textContent = message('identify')
      p.error.hidden = false
    } finally {
      p.opening = false
      refresh()
    }
  }
  async function initialize(p, i) {
    try {
      const prior = i ? null : await getEvidence(p.day.id)
      if (!alive()) return
      p.photos = i
        ? record.images
        : (prior?.photos || []).map((item) => {
            const url = URL.createObjectURL(item.image)
            urls.push(url)
            return { url, t: item.t }
          })
      const current = session?.id === p.day.id ? session.file : null
      const file = (i ? record.file : prior?.video) || current
      if (file) return attach(p, file, false)
    } catch {
      p.error.textContent = message('storage')
      p.error.hidden = false
    }
    p.opening = false
    refresh()
  }

  select.onchange = () => {
    current = Number(select.value)
    percent = null
    refresh()
  }
  slider.oninput = () => {
    percent = Number(slider.value)
    refresh()
  }
  get('button', sync).onclick = () => {
    percent = null
    refresh()
  }
  panels.forEach((p, i) => {
    p.button.onclick = () => {
      p.input.value = ''
      p.input.click()
    }
    p.input.onchange = () => {
      const file = p.input.files[0]
      if (file && !p.opening && alive()) attach(p, file, true)
    }
    initialize(p, i)
  })
}
