import {bindAnchors} from './anchor-panel.js'
import {
  T,
  h,
  get,
  all,
  button,
  header,
  footer,
  helpButton,
  changeLanguage,
  setLanguage,
  stampTime,
  applyTheme,
  nextTheme
} from './ui.js'
import { resolveRun } from './auto-run.js'
import { correctionTitle, runSummary } from './run-options.js'
import { issue, round } from './math.js'
import { newVideo, loadVideo, releaseVideo, scan, stills } from './media.js'
import { capture } from './paused.js'
import { fileId } from './file-id.js'
import { Player } from './player.js'
import { showRetest } from './retest-view.js'
import { counted, moments, otherSections, checkContinuity } from './evidence.js'
import { dateKey, stamp } from './coaching.js'
import { empty, add, removeDay, merge, validDate } from './book.js'
import {batchDialog} from './batch.js'
import { openBook, writeBook, getEvidence, downloadBook, readBackup } from './storage.js'
import { helpPanel } from './guide.js'
import { startPage, setupPage, targetStatus, trimTitle, busyPage } from './setup.js'
import { viewPage, summary, refreshReport, drawLesson, tickReading, gapStart } from './review.js'
import { playDrill } from './drills.js'
import { defaultRate } from './sampling.js'
import { lessonKeys } from './lesson-keys.js'
import { seasonPage, dayPage, saveFields, previewHTML } from './season.js'
import { startHistory, updateHistory } from './history.js'
import { savedAdvice } from './training.js'
import { recoverAngles } from './recover-angles.js'
import { visualTimeline } from './kinematics.js'
import { mountTabs, endTabs } from './tabs.js'
import { demoShelf } from './compare-tab.js'
import { lessonOf } from './lesson.js'
import { savedView, savedLesson } from './season.js'
import { localSeries, programRecord } from './program.js'
import { downloadCard } from './drill-card.js'
import { pop, dismiss, overlay, notice, clearNotice, message, errorPanel } from './notices.js'
import { offlinePanel, cacheOffline, removeOffline } from './offline.js'

import {updateMode} from './rate-control.js'
const shell = get('#shell')
const state = {
  history: startHistory(),
  page: 'home',
  current: null,
  record: null,
  rev: 0,
  book: empty(),
  available: false
}
let stopLessonFilm = null
let player = null,
  task = null,
  loading = null,
  job = false,
  waitingFor = null,
  incoming = null
const fields = ['level', 'view', 'line', 'pitch', 'snow', 'camera']
const base = () => ({
  level: 'general',
  view: 'unknown',
  line: 'unknown',
  pitch: 'unknown',
  snow: 'unknown',
  camera: 'unknown'
})
const profileOf = (d) => Object.fromEntries(fields.map((k) => [k, d.estimated?.includes(k) ? 'unknown' : d[k]]))
const find = (id) => state.book.days.find((d) => d.id === id)
const analyzeSummary = () => summary(state.current, state.book.days)
const inRecord = () => state.page === 'day'
const inSeason = () => state.page === 'season' || inRecord()
function createInput(id, accept) {
  const el = document.createElement('input')
  el.type = 'file'
  el.hidden = true
  el.id = id
  el.accept = accept
  document.body.append(el)
  return el
}
const movies = createInput('movie-file', 'video/*,.mp4,.mov,.m4v,.webm')
const backups = createInput('backup-file', '.json,application/json')
// Most tools sit under the Details fold. Anything that points at one opens it.
const unfold = (el) => {
  const fold = el?.closest?.('details.deep')
  if (fold) fold.open = true
}
const focusElement = (el) => {
  unfold(el)
  el?.focus({ preventScroll: true })
}
const reveal = (el) => {
  unfold(el)
  if (el && (el.getBoundingClientRect().top < 0 || el.getBoundingClientRect().bottom > innerHeight))
    el.scrollIntoView({ block: 'start' })
}
function askFile(mode = 'choose', id = null) {
  player?.stop()
  waitingFor = { mode, id }
  movies.value = ''
  movies.click()
}
function release(clip) {
  if (!clip) return
  releaseVideo(clip.video)
  if (clip.url) URL.revokeObjectURL(clip.url)
  if (clip.images) for (const p of clip.images) URL.revokeObjectURL(p.url)
}
function endPlayer() {
  if (!player) return
  endTabs()
  if (state.page === 'review' || state.page === 'setup') state.current.position = player.time
  if (inRecord()) state.record.position = player.time
  player.destroy()
  player = null
}
function leaveRecord() {
  if (!state.record) return
  endPlayer()
  release(state.record)
  state.record = null
}
function replaceSession(next) {
  endPlayer()
  leaveRecord()
  release(state.current)
  state.current = next
}
function cleanReview(s, report, markOnly = false) {
  const interruption = checkContinuity(report)
  s.inputs = { ...s.profile }
  s.profile = resolveRun(s.inputs, report, !!interruption)
  // The analysis measures whether the camera moved. Use that unless the
  // person has said otherwise, so advice never assumes a tripod.
  if (s.profile.camera === 'unknown' && ['moving', 'steady'].includes(report.stats?.camera)) s.profile.camera = report.stats.camera
  Object.assign(s, {
    report,
    reference: null,
    classicResume: null,
    draft: null,
    interruption,
    mode: 'review',
    markOnly,
    // Keep a single way back. A separate section can return no usable readings.
    original: s.otherPart ? s.editedFrom.original || s.editedFrom : s.original,
    otherPart: false,
    manual: markOnly,
    confirmed: !!s.demo,
    marks: [],
    first: null,
    overrides: { manual: {}, auto: {} },
    undos: [],
    saved: null,
    photos: false,
    movie: false,
    response: {},
    editedFrom: null,
    position: markOnly
      ? report.start
      : (interruption?.times[0] ??
        report.turns.find((t) => t.state === 'timed')?.time ??
        report.from ??
        report.start)
  })
}

async function refresh() {
  try {
    const current = await openBook()
    Object.assign(state, current, { available: true })
    if (state.current?.saved) state.current.saved = find(state.current.saved.id) ?? null
  } catch {
    state.available = false
  }
}
function noteForView() {
  const p = state.current.profile
  const reviewOnly = p.view === 'other'
  get('.start-scan').hidden = reviewOnly
  get('#view-note').hidden = !reviewOnly && !['short', 'mixed'].includes(p.line)
  get('#view-note').className = reviewOnly ? 'note' : 'caption'
  get('#view-note').textContent = reviewOnly
    ? T(
        '可以在播放器里慢放。侧面或中途换方向时，无法可靠区分左右弯。请截取连续的正面或背面片段，再选对应方向。',
        'Use slow motion in the player. Side and changing views make the sides unreliable. Trim to one continuous front or back view, then choose it above.'
      )
    : p.line === 'short'
      ? T('短弯会多读一些画面，分析可能更久。', 'Short turns use more samples and may take longer.')
      : p.line === 'mixed'
        ? T('弯型不一致时只做单次复盘。', 'Mixed sizes are reviewed separately.')
        : T(
            '左右指画面两侧。复测请保持同一拍摄方向。',
            'Sides refer to the screen. Repeat with the same view.'
          )
}
function setupPlayer() {
  const s = state.current
  player = new Player({
    file: s.file,
    video: s.video,
    info: s.info,
    selecting: true,
    seed: s.seed,
    initial: s.position,
    choose(seed) {
      s.seed = seed
      get('#target').innerHTML = targetStatus(seed)
      get('#problem').hidden = true
    }
  })
  bindAnchors(s,player)
  noteForView()
}
function showReview() {
  const s = state.current,
    r = s.report
  player = new Player({
    file: s.file,
    video: s.video,
    info: s.info,
    report: s.interruption ? null : r,
    start: r.start,
    end: r.end,
    initial: s.position,
    tick: (t) => tickReading(r, t)
  })
  refreshReport(s, analyzeSummary(), state.available)
  mountTabs(s, player)
}
function savedPlayer() {
  const r = state.record
  const view = savedView(r)
  if (view) {
    // A saved run with its readings opens in the same four tabs as a new one.
    player = new Player({
      file: r.file,
      video: r.video,
      info: r.info ?? { width: view.report.width, height: view.report.height, duration: view.report.end },
      report: view.report,
      start: r.day.start,
      end: r.day.end,
      initial: r.position ?? r.day.start
    })
    view.lesson ??= lessonOf(view.report)
    const node = get('#lesson')
    if (node) node.innerHTML = savedLesson(r.day, view, savedAdvice(r.day, state.book.days).previous)
    mountTabs(view, player)
    return
  }
  if (!r.video) return
  player = new Player({
    file: r.file,
    video: r.video,
    info: r.info,
    start: r.day.start,
    end: r.day.end,
    initial: r.position ?? r.day.start
  })
}
function homeView() {
  const s = state.current
  return (
    (s
      ? '<div class="resume between"><span>' +
        T('已打开 ', 'Open now · ') +
        h(s.demo ? T('模拟示例', 'Sample run') : s.file.name) +
        '</span><div class="inline">' +
        button('resume', T('继续查看', 'Resume'), 'btn small', 'play') +
        button('forget', T('关闭', 'Close'), 'text-link') +
        '</div></div>'
      : '') + startPage(state.book.days[0])
  )
}
function render(page = state.page, top = true) {
  clearNotice()
  endPlayer()
  dismiss()
  state.page = page
  const layouts = {
    home: homeView,
    setup: () => setupPage(state.current),
    review: () => viewPage(state.current),
    season: () => seasonPage(state),
    day: () => dayPage(state.record, state.book.days),
    busy: busyPage
  }
  const content = layouts[page]()
  const head = header(inSeason() ? 'season' : 'home')
  shell.innerHTML =
    head +
    '<main tabindex="-1" class="wrap content" data-page="' +
    page +
    '">' +
    content +
    '</main>' +
    footer()
  document.title = T('弯弯看 · 滑雪视频分析', 'TurnPeek · Ski video review')
  if (page === 'setup') {
    setupPlayer()
    if (state.current.editedFrom)
      get('.page-head').insertAdjacentHTML(
        'beforeend',
        button('undo-edit', T('返回原结果', 'Back to result'), 'text-link', 'back')
      )
  }
  if (page === 'review') showReview()
  if (page === 'day') savedPlayer()
  if (page === 'busy')
    for (const el of all('button:not([data-do=cancel-job]):not([data-do=fast-restart]),a', shell)) {
      el.setAttribute('aria-disabled', 'true')
      if (el.tagName === 'BUTTON') el.disabled = true
    }
  if (top) {
    window.scrollTo(0, 0)
    focusElement(get('main'))
  }
}

async function readClip(file, request) {
  if (!file || loading || job || task) return
  player?.stop()
  const control = (loading = new AbortController())
  const opening = { file, url: URL.createObjectURL(file), video: newVideo() }
  let accepted = false
  pop({
    title: T('正在打开本机视频', 'Opening local video'),
    kind: 'opening',
    body: '<p>' + h(file.name) + '</p>' + button('cancel-open', T('取消', 'Cancel'), 'btn'),
    locked: true
  })
  try {
    const info = await loadVideo(opening.video, opening.url, control.signal)
    control.signal.throwIfAborted()
    opening.info = info
    if (request.mode === 'relink' || request.mode === 'link-angles') {
      const id = await fileId(file, control.signal)
      control.signal.throwIfAborted()
      if (!inRecord() || id !== state.record?.day.id) throw issue('relink')
      Object.assign(state.record, opening)
      accepted = true
      if (request.mode === 'link-angles') reanalyseOriginal()
      else render('day')
      return
    }
    const prev = request.mode === 'retest' ? find(request.id) : null
    Object.assign(opening, {
      mode: 'setup',
      profile: prev ? profileOf(prev) : base(),
      repeat: prev || null,
      rate:prev?.fps || defaultRate(),
      date: dateKey(),
      seed: null,
      position: 0,
      start: 0,
      end: Math.min(info.duration, 60)
    })
    replaceSession(opening)
    accepted = true
    render('setup')
  } catch (e) {
    if (!control.signal.aborted) errorPanel(e.code || 'format')
  } finally {
    if (!accepted) release(opening)
    if (loading === control) loading = null
  }
}

function showProblem(code) {
  const el = get('#problem')
  el.hidden = false
  el.innerHTML =
    h(message(code)) + (['model','runtime','compile','integrity','readings'].includes(code)?button('analyze',T('重新准备并分析','Retry analysis'),'btn small'):'') +
    ' ' +
    helpButton(
      code === 'seed' || code === 'point' ? 'select' : 'trouble',
      T('查看帮助', 'Get help')
    )
  focusElement(el)
  reveal(el)
}
function trim() {
  const s = state.current
  const a = get('#start').valueAsNumber,
    b = get('#end').valueAsNumber
  if (
    !Number.isFinite(a) ||
    !Number.isFinite(b) ||
    a < 0 ||
    b > s.info.duration + 0.0001 ||
    b - a < 1 - 0.000001 ||
    b - a > 60.00001
  ) {
    get('.trim').open = true
    return false
  }
  s.start = a
  s.end = Math.min(b, s.info.duration)
  get('#trim-summary').textContent = trimTitle(s.start, s.end)
  return true
}
function stageProgress(p) {
  const target = get('#phase')
  if (!target) return
  const status = {

    model: T('正在准备分析工具','Preparing analysis tools'),
    locate: T('正在找到滑雪者', 'Locating the skier'),
    measure: T('正在核对动作和换向', 'Checking motion and turns'),
    file: T('正在核对本地文件', 'Checking the local file')
  }[p.event]
  target.textContent=(p.total===2?p.pass+'/2 · '+T('核对 · ','Check · '):'')+status
  const value = get('#progress')
  get('#fast-restart').hidden=state.current.rate<=15
  if (p.progress != null) {
    value.value = p.progress
    get('#wait-path')?.setAttribute('stroke-dashoffset', String(1 - p.progress))
    get('#pct').textContent = Math.floor(100 * p.progress) + '%'
  } else {
    value.removeAttribute('value')
    get('#pct').textContent = ''
  }
  get('#process-detail').textContent =
    (p.playback ? T('使用播放器估时 · ', 'Using player timing · ') : '') +
    (p.n
      ? T('已查看 ' + p.i + ' / ' + p.n + ' 个时点', p.i + ' / ' + p.n + ' samples')
      : p.event === 'model'
        ? (p.loaded?T('已读取 ','Loaded ')+(p.loaded/1e6).toFixed(1)+(p.bytes?' / '+(p.bytes/1e6).toFixed(1):'')+' MB':T('首次准备可能需要联网。','First use may require a connection.'))
        : '')
}
async function run(markOnly) {
  if (task || state.page !== 'setup') return
  const s = state.current
  player.stop()
  if (s.profile.view === 'other') return
  if (!trim()) return showProblem('duration')
  if (!markOnly && s.seed && (s.seed.t < s.start || s.seed.t > s.end)) return showProblem('seed')
  const ctl = (task = new AbortController())
  const selection = { ...s.info, start: s.start, end: s.end, anchors:s.anchors, exclusions:s.exclusions }
  // If the system reloads the page mid-way, the next visit can say why.
  try {
    sessionStorage.setItem('ski.reading', '1')
  } catch {}
  render('busy')
  // Keep the screen awake while the clip is read. Not every browser can.
  let awake = null
  try {
    awake = await navigator.wakeLock?.request('screen')
  } catch {}
  try {
    const fps = s.rate || defaultRate()
    const r = markOnly
      ? { ...selection, records: [], turns: [], fps, readings: 0, percent: 0 }
      : await scan({ file: s.file, selection, seed: s.seed, fps, video: s.video }, ctl.signal, stageProgress)
    ctl.signal.throwIfAborted()
    stageProgress({ event: 'file', progress: 0.99 })
    try {
      s.id ??= await fileId(s.file, ctl.signal)
    } catch {
      if (!ctl.signal.aborted) s.id = null
    }
    ctl.signal.throwIfAborted()
    cleanReview(s, r, markOnly)
    if (!s.id) state.available = false
    render('review')
    if (!s.id) notice(message('identify'))
  } catch (e) {
    render('setup')
    if (!ctl.signal.aborted) showProblem(e.code || 'readings')
  } finally {
    awake?.release().catch(() => {})
    try {
      sessionStorage.removeItem('ski.reading')
    } catch {}
    task = null
    if(ctl.restart&&state.current===s){
      s.rate = 15
      render('setup',false)
      await run(false)
    }
  }
}
function edit(section = null) {
  const s = state.current
  if (!s || s.demo) return
  endPlayer()
  state.current = { ...s, profile: { ...s.profile, ...s.inputs }, mode: 'setup', editedFrom: s }
  for (const k of ['view', 'line'])
    if (state.current.profile[k] === 'unclear') state.current.profile[k] = 'unknown'
  if (section) Object.assign(state.current, section, { seed: null, anchors:[], exclusions:[], otherPart: true })
  render('setup')
}
function redraw(changed = false, mark = true) {
  const s = state.current
  if (changed) s.response = {}
  const active = document.activeElement?.id
  refreshReport(s, analyzeSummary(), state.available && !!s.id, mark)
  if (active) focusElement(document.getElementById(active))
}
function markAtTime() {
  const s = state.current
  if (!s.manual || s.saved || (!player.running && get('#overlay')?.dataset.ready === 'waiting')) return
  player.stop()
  player.unloop()
  const t = round(player.time, 5),
    last = s.marks.at(-1)
  if (last != null && (t - last < 0.49999 || t - last > 12.00001)) {
    const error = get('#mark-error')
    error.hidden = false
    error.textContent = T(
      '请在上一点之后 0.5–12 秒标记下一个换向。',
      'Mark the next change 0.5–12 seconds after the last one.'
    )
    return
  }
  s.marks.push(t)
  s.confirmed = false
  redraw(true)
  focusElement(get('[data-do=mark]'))
}
function resetMarks() {
  const s = state.current
  s.undos = []
  s.overrides.manual = {}
  s.confirmed = false
  redraw(true)
}
function changeCount(n, verified = false) {
  const s = state.current
  const { turns, changes } = analyzeSummary()
  const t = turns.find((t) => t.number === n)
  if (!t || s.saved || !['check', 'timed'].includes(t.state)) return
  const value = counted(t, changes)
  if (!value && t.state === 'check' && !verified) {
    player.stop()
    pop({
      title: T('这段缺口能核实吗？', 'Can you verify the gap?'),
      body:
        '<p>' +
        T(
          '请确认缺口前后是同一个人、同一个弯，而且没有漏掉一次换向。看不清就先不计。',
          'Check that the same skier continued the same turn with no hidden change of direction. Leave it out if unsure.'
        ) +
        '</p>' +
        '<div class="actions">' +
        button('gap', T('再看缺口', 'See gap'), 'btn', 'play', 'data-n="' + n + '"') +
        button(
          'verified',
          T('已核实，计入', 'Verified, include'),
          'btn primary',
          'check',
          'data-n="' + n + '"'
        ) +
        '</div>'
    })
    return
  }
  dismiss()
  s.undos.push({ n, was: changes[n] })
  changes[n] = !value
  redraw(true, false)
  focusElement(get('#turn-' + n + ' [data-do=count]'))
  notice(
    value
      ? T('已移出计时，可撤销。', 'Excluded. You can undo this.')
      : T('已计入，结果已更新。', 'Included. Timing updated.')
  )
}

function watch(t, gap = false) {
  if (!player || !t) return
  dismiss()
  let start = t.start,
    end = t.end
  if (gap) {
    const center = gapStart(t, state.current)
    start = Math.max(t.start, center - 0.65)
    end = Math.min(t.end, center + t.gap + 0.65)
  }
  const status = get('#watching')
  status.hidden = false
  status.textContent =
    T('循环回放 · 第 ' + t.number + ' 弯', 'Looping · Turn ' + t.number) +
    (gap ? T(' · 缺口附近', ' · Around the gap') : '') +
    ' · ' +
    stampTime(start) +
    ' – ' +
    stampTime(end)
  player.replay(start, end)
  reveal(get('#player-here'))
}

function updatePreview() {
  const s = state.current
  const ok = validDate(s.date)
  get('#compare-preview').innerHTML = ok
    ? previewHTML(s, analyzeSummary(), state.book.days)
    : '<p class="problem">' + message('date') + '</p>'
  get('[data-do=write]').disabled = !ok
}
function askSave() {
  const s = state.current
  if (!s?.confirmed || s.demo || s.saved || s.interruption || !s.id || !state.available) return
  player.stop()
  pop({ title: T('保存与复测', 'Save & compare'), body: saveFields(s, analyzeSummary()), kind: 'save' })
  updatePreview()
}
async function saveCurrent() {
  const s = state.current
  if (job || !s || s.demo || s.saved || !s.confirmed || !s.id || !validDate(s.date) || !get('#save-fields'))
    return
  const { day, chosen, advice } = analyzeSummary()
  const next = programRecord(stamp(day, advice), advice, s.report, chosen, s.draft)
  if (s.lesson && lessonKeys.includes(s.lesson.key)) {
    next.lesson = s.lesson.key
    // The ranked priorities, so the next run can be compared on the same three things.
    next.areas = s.lesson.areas.map((x) => x.key).filter((k) => lessonKeys.includes(k)).slice(0, 3)
  }
  const times = moments(chosen, day.feet, day.level)
  const position = player.time
  if (!s.photos) times.length = 0
  job = true
  pop({
    title: T('正在保存到本机', 'Saving on this device'),
    body: '<p>' + T('不会提交到网站。', 'Nothing is submitted to the site.') + '</p>',
    locked: true
  })
  try {
    const data = add(state.book, next)
    const photos = times.length
      ? ((await capture(s.file, s.info, times)) ??
        (await stills(s.video, times, new AbortController().signal)))
      : []
    const series = s.report.readings ? localSeries(visualTimeline(s.report, day)) : null
    const attachment =
      photos.length || s.movie || series
        ? { id: s.id, photos, series, ...(s.movie ? { video: s.file } : {}) }
        : undefined
    const written = await writeBook(state.rev, data, { attachment })
    Object.assign(state, written)
    state.history = startHistory()
    s.original = null
    s.saved = next
    s.draft = null
    s.position = position
    render('review')
    notice(T('本次已保存，可在雪季记录中回看。', 'Saved. Open Season to review.'))
  } catch (e) {
    if (e.code === 'stale') {
      await refresh()
      s.response = {}
      const { advice } = analyzeSummary()
      if (state.available && ['saved', 'duplicate'].includes(advice.state)) {
        s.position = position
        render('review', false)
        const open = get('[data-do=open-record]')
        reveal(open)
        focusElement(open)
        return
      }
    }
    askSave()
    const error = get('#save-error')
    if (error) {
      error.hidden = false
      error.textContent =
        e.code === 'stale'
          ? T(
              '已读到另一页的新记录。请核对上方选项，再保存这趟。',
              'Another tab made changes. Check the refreshed options above, then save again.'
            )
          : message(e.code === 'backup' ? 'failed' : e.code || 'storage')
      reveal(error)
    } else errorPanel(e.code || 'storage')
  } finally {
    job = false
  }
}

async function openSaved(id, replaySource = null) {
  const day = find(id)
  if (!day || job) return
  job = true
  endPlayer()
  let detail = { day, images: [] }
  let warning = ''
  try {
    const attached = await getEvidence(id)
    detail.report = attached?.series || null
    if (attached?.photos?.length)
      detail.images = attached.photos.map((p) => ({ t: p.t, url: URL.createObjectURL(p.image) }))
    const file = attached?.video || replaySource
    if (file) {
      const url = URL.createObjectURL(file)
      const video = newVideo()
      try {
        const info = await loadVideo(video, url)
        Object.assign(detail, { file, video, info, url })
      } catch {
        release({ video, url })
        warning = message('format')
      }
    }
  } catch {
    warning = message('storage')
  } finally {
    job = false
  }
  leaveRecord()
  state.record = detail
  render('day')
  if (warning) notice(warning)
}

function askRemoval(id) {
  player?.stop()
  const single = !!id
  const day = single ? find(id) : null
  if (single && !day) return
  pop({
    title: single ? T('删除这趟记录？', 'Delete this run?') : T('清空本机所有记录？', 'Clear this season?'),
    body:
      '<p>' +
      (single
        ? day.date +
          ' · ' +
          T(
            '删除这一趟的计时、练习、截图和自存原片。使用它的对照会解除。',
            'Delete its timing, drill, stills and stored copy. Comparisons to it will be unlinked.'
          )
        : T(
            '本浏览器中的 ' + state.book.days.length + ' 份记录、截图和自存原片都将移除。',
            'Remove all ' + state.book.days.length + ' local records, stills and saved videos.'
          )) +
      '</p>' +
      '<p class="caption">' +
      T(
        '不会动相册或导出的文件。此操作不能撤销。',
        'Your library and exports stay intact. This cannot be undone.'
      ) +
      '</p>' +
      '<div class="actions">' +
      button('dismiss', T('取消', 'Cancel'), 'btn') +
      button(
        'delete-now',
        single ? T('确认删除', 'Delete run') : T('确认清空', 'Clear all'),
        'btn fatal',
        'trash',
        single ? 'data-id="' + id + '"' : ''
      ) +
      '</div>'
  })
}
async function writeSeason(data, options) {
  if (job) return
  job = true
  try {
    const written = await writeBook(state.rev, data, options)
    if (!written.book.days.length || written.book.days.length > state.book.days.length)
      state.history = startHistory()
    Object.assign(state, written)
    if (state.current?.saved) state.current.saved = find(state.current.saved.id) ?? null
    if (state.current) state.current.response = {}
    leaveRecord()
    render('season')
    notice(T('雪季记录已更新。', 'Season updated.'))
  } finally {
    job = false
  }
}

async function importPreview(file) {
  if (!file || job) return
  job = true
  try {
    incoming = null
    const other = await readBackup(file)
    const result = merge(state.book, other)
    const n = result.days.length - state.book.days.length
    if (!n) {
      notice(T('备份没有新记录。', 'No new records found.'))
      return
    }
    incoming = result
    pop({
      title: T('合并 ' + n + ' 条新记录？', 'Merge ' + n + ' new records?'),
      body:
        '<p>' +
        T(
          '保留本机已有记录。备份里没有视频或截图。请只使用你自己的训练记录。',
          'Existing records stay intact. Backups have no clips or stills. Use only your own history.'
        ) +
        '</p>' +
        '<div class="actions">' +
        button('combine', T('确认合并', 'Merge'), 'btn primary', 'archive') +
        button('dismiss', T('取消', 'Cancel'), 'btn') +
        '</div>'
    })
  } finally {
    job = false
  }
}
async function offline(action) {
  player?.stop()
  if (action === 'offline') return pop(await offlinePanel())
  if (job) return
  job = true
  try {
    pop({
      title: T('正在处理离线文件', 'Updating offline files'),
      body: '<p>' + T('请保持网络连接。', 'Stay connected for a moment.') + '</p>',
      locked: true
    })
    if (action === 'install') await cacheOffline()
    else await removeOffline()
    pop({
      title:
        action === 'install'
          ? T('离线文件已准备', 'Offline files ready')
          : T('已移除离线文件', 'Offline files removed'),
      body:
        '<p>' +
        (action === 'install'
          ? T(
              '出发前打开飞行模式，关掉再重新打开，确认能用。',
              'Before leaving, turn on airplane mode, close this and open it again to check.'
            )
          : T('本机雪季记录没有改变。', 'Your saved runs are unchanged.')) +
        '</p>' +
        button('dismiss', T('完成', 'Done'), 'btn primary')
    })
  } finally {
    job = false
  }
}
function guard(fn) {
  return async (arg) => {
    try {
      await fn(arg)
    } catch (e) {
      if (e?.name === 'AbortError' || e?.code === 'cancel') return
      errorPanel(e.code)
    }
  }
}
function onField(el) {
  if(state.page==='setup'&&el.id==='sample-rate')return updateMode(state.current,el)
  if (state.page === 'season' && el.id === 'history-type') return updateHistory(state)
  const s = state.current
  if (!s || job || task) return
  if (el.id === 'confirmed') {
    s.confirmed = el.checked
    s.response = {}
    redraw(false, false)
    if (s.confirmed) reveal(get('.plan'))
  } else if (el.id === 'start' || el.id === 'end') {
    get('#problem').hidden = true
    trim()
  } else if (el.id === 'date') {
    s.date = el.value
    s.response = {}
    updatePreview()
  } else if (el.id === 'match' || el.id === 'feedback') {
    const prior = analyzeSummary().advice.previous
    s.response = el.checked ? { confirmed: true, against: prior.id, attempt: 'first' } : {}
    updatePreview()
    focusElement(get('#' + el.id))
  } else if (el.id === 'photos' || el.id === 'movie') s[el.id] = el.checked
  else if (el.dataset.field === 'attempt') {
    s.response.attempt = el.value
    updatePreview()
    focusElement(get('[name=attempt]:checked'))
  } else if (state.page === 'review' && el.closest('.run-options') && !s.saved) {
    const k = el.dataset.field
    if (!['view', 'line', 'level'].includes(k)) return
    s.inputs[k] = el.value
    const corrected = resolveRun(s.inputs, s.report, !!s.interruption)
    s.profile = corrected
    s.reference = null
    if (k === 'level') s.draft = s.draft?.poles ? { poles: s.draft.poles } : null
    get('#run-summary').textContent = runSummary(s)
    el.closest('details').querySelector('summary').textContent = correctionTitle(s)
    redraw(true, false)
  } else if (fields.includes(el.dataset.field)) {
    s.profile[el.dataset.field] = el.value
    if (state.page === 'review') s.inputs[el.dataset.field] = el.value
    s.response = {}
    if (get('#save-fields')) updatePreview()
    else if (state.page === 'setup') {
      noteForView()
      get('#problem').hidden = true
    }
  }
}
function reanalyseOriginal() {
  if (!inRecord() || !state.record?.file) return
  const { file, video, url, info, day } = state.record
  const next = {
    file,
    video,
    url,
    info,
    profile: profileOf(day),
    mode: 'setup',
    date: day.date,
    rate:day.fps || 30,
    seed: null,
    position: day.start,
    start: day.start,
    end: day.end,
    id: day.id
  }
  state.record.video = null
  state.record.url = null
  replaceSession(next)
  render('setup')
}
async function addOldAngles() {
  const s = state.current
  if (state.page !== 'review' || !s?.confirmed || s.saved || s.interruption || job || !state.available) return
  const old = find(s.id)
  const extra = recoverAngles(old, analyzeSummary().day, s.report)
  if (!extra)
    return notice(
      T(
        '新旧记录的姿态或时刻对不上。请核对跟踪，原记录已保留。',
        'Pose or time mismatch. Check tracking. The old run was kept.'
      )
    )
  job = true
  const rev = state.rev
  const data = { ...state.book, days: state.book.days.map((item) => (item.id === s.id ? extra.day : item)) }
  try {
    const prior = await getEvidence(s.id)
    if (prior?.series) throw issue('stale')
    const attachment = {
      id: s.id,
      photos: prior?.photos || [],
      series: extra.series,
      ...(prior?.video ? { video: prior.video } : {})
    }
    const updated = await writeBook(rev, data, { attachment })
    Object.assign(state, updated)
  } catch (e) {
    notice(message(e.code || 'storage'))
    return
  } finally {
    job = false
  }
  await openSaved(s.id, s.file)
  if (state.record?.day.id === s.id) {
    notice(
      T('已补回详细角度，原计时和训练记录保持不变。', 'Angles added. Original timing and practice were kept.')
    )
  }
}
async function doAction(el) {
  const { do: action, topic, id } = el.dataset,
    n = Number(el.dataset.n)
  const s = state.current
  if (loading && action === 'cancel-open') {
    loading.abort()
    dismiss()
    return
  }
  if(task&&action==='fast-restart'){task.restart=true;task.abort();return}
  if (task && action === 'cancel-job') {
    task.abort()
    return
  }
  if (task || loading || job) return
  switch (action) {
    case 'reanalyze':
      return reanalyseOriginal()
    case 'add-angles':
      return addOldAngles()
    case 'dismiss':
      dismiss()
      return
    case 'reset-history':
    case 'more-runs':
      return updateHistory(state, action)
    case 'theme':
      nextTheme()
      render(state.page, false)
      return
    case 'language':
      if (state.history.query) state.history = startHistory()
      changeLanguage()
      render(state.page, false)
      return
    case 'help': {
      player?.stop()
      const fromSave = overlay.open && overlay.dataset.kind === 'save'
      const panel = helpPanel(topic)
      if (fromSave)
        panel.body = button('save', T('返回保存', 'Back to save'), 'text-link', 'back') + panel.body
      pop({ ...panel, kind: fromSave ? 'save' : 'help' })
      return
    }
    case 'offline':
    case 'install':
    case 'uninstall':
      return offline(action)
    case 'home':
      leaveRecord()
      render('home')
      return
    case 'season':
    case 'refresh': {
      const fromSave = state.page === 'review' && action === 'refresh'
      const backTo = inRecord() && state.history.selected
      leaveRecord()
      await refresh()
      if (s) s.response = {}
      render(fromSave ? 'review' : 'season')
      if (backTo) get('.history-link[data-id="' + backTo + '"]')?.focus()
      return
    }
    case 'batch':return batchDialog()
    case 'choose':
    case 'retest':
    case 'link-angles':
    case 'relink':
      askFile(action, id)
      return
    case 'forget':
      replaceSession(null)
      render('home')
      return
    case 'demo':
      return demoShelf()
    case 'resume':
      leaveRecord()
      render(s?.mode || 'home')
      return
    case 'clear-seed':
      s.seed = player.seed = null
      player.draw()
      get('#target').innerHTML = targetStatus(null)
      get('#problem').hidden = true
      return
    case 'use-start':
    case 'use-end': {
      player.stop()
      const key = action === 'use-start' ? 'start' : 'end'
      const a = get('#start'),
        b = get('#end')
      get('#' + key).value = round(player.time, 5)
      if (key === 'start' && (b.valueAsNumber - a.valueAsNumber > 60 || a.valueAsNumber >= b.valueAsNumber))
        b.value = round(Math.min(s.info.duration, a.valueAsNumber + 60), 5)
      if (key === 'end' && (b.valueAsNumber - a.valueAsNumber > 60 || a.valueAsNumber >= b.valueAsNumber))
        a.value = round(Math.max(0, b.valueAsNumber - 60), 5)
      get('#problem').hidden = true
      if (!trim()) showProblem('duration')
      return
    }
    case 'analyze':
    case 'manual-start':
      return run(action === 'manual-start')
    case 'review-cut': {
      const t = s?.interruption?.times[n]
      if (t == null || state.page !== 'review') return
      const status = get('#watching')
      status.hidden = false
      status.textContent = T('画面突变附近 ', 'Around the change ') + stampTime(t)
      player.replay(Math.max(s.report.start, t - 0.85), Math.min(s.report.end, t + 0.85))
      reveal(get('#player-here'))
      return
    }
    case 'continuous':
      if (!s?.interruption || state.page !== 'review') return
      s.interruption = null
      s.confirmed = false
      render('review')
      return
    case 'preview-section':
    case 'select-section': {
      if (!s || s.manual || s.saved || s.demo || state.page !== 'review') return
      const part = (s.interruption?.parts ?? otherSections(s.report))[n]
      if (!part) return
      if (action === 'select-section') return edit(part)
      const status = get('#watching')
      status.hidden = false
      status.textContent =
        (s.interruption ? T('原片预览 ', 'Preview ') : T('原片预览 · 未计入 ', 'Preview · Not counted ')) +
        stampTime(part.start) +
        ' – ' +
        stampTime(part.end)
      player.replay(part.start, part.end)
      reveal(get('#player-here'))
      return
    }
    case 'edit':
      edit()
      return
    case 'original-section':
    case 'undo-edit':
      if (!(action === 'undo-edit' ? s?.editedFrom : s?.original)) return
      endPlayer()
      state.current = action === 'undo-edit' ? s.editedFrom : s.original
      render('review')
      return
    case 'count':
    case 'verified':
      changeCount(n, action === 'verified')
      return
    case 'undo-change': {
      const item = s.undos.pop()
      if (item) {
        const changes = analyzeSummary().changes
        if (item.was === undefined) delete changes[item.n]
        else changes[item.n] = item.was
        redraw(true, false)
        notice(T('已撤销。', 'Change undone.'))
      }
      return
    }
    case 'turn':
    case 'impact':
    case 'gap': {
      const list = inRecord() ? state.record.day.turns : analyzeSummary().turns
      watch(
        list.find((t) => t.number === n),
        action === 'gap'
      )
      return
    }
    case 'watch-all':
      dismiss()
      player.unloop()
      player.seek(player.start)
      player.play()
      reveal(get('#player-here'))
      return
    case 'jump-result': {
      const result = get('#outcome')
      unfold(result)
      result.scrollIntoView({ block: 'start' })
      focusElement(result)
      return
    }
    case 'run-pair': {
      if (!inRecord()) return
      player?.stop()
      const prior = savedAdvice(state.record.day, state.book.days).previous
      return showRetest(state.record, prior, s)
    }
    case 'pair-moment':
      dismiss()
      player.unloop()
      player.seek(+el.dataset.t)
      reveal(get('#player-here'))
      return
    case 'moment':
      player.unloop()
      player.seek(+el.dataset.t)
      reveal(get('#player-here'))
      return
    case 'method':
      s.manual = !s.manual
      s.draft = s.draft?.poles ? { poles: s.draft.poles } : null
      s.reference = null
      s.confirmed = false
      s.undos = []
      player.stop()
      player.unloop()
      // Hand timing has no automatic reading, so the tabs it can fill change.
      if (!s.manual) s.tab = 'turns'
      render('review', false)
      reveal(s.manual ? get('#mark-box') : get('#outcome'))
      return
    case 'go-first':
      reveal(get('#mark-box'))
      focusElement(get('[data-do=first-left]'))
      return
    case 'first-left':
    case 'first-right': {
      const side = action === 'first-left' ? -1 : 1
      if (s.first !== side) {
        s.first = side
        s.confirmed = false
        redraw(true)
        focusElement(get('[data-do=' + action + ']'))
      }
      return
    }
    case 'hint': {
      if (!s.manual || s.saved) return
      player.unloop()
      player.seek(+el.dataset.t)
      reveal(get('#player-here'))
      return
    }
    case 'mark':
      markAtTime()
      return
    case 'undo-mark':
      s.marks.pop()
      if (!s.marks.length) s.first = null
      resetMarks()
      return
    case 'save':
      askSave()
      return
    case 'lesson-save':
      // One tap confirms the skier and opens the save sheet.
      s.confirmed = true
      s.response = {}
      redraw(false, false)
      askSave()
      return
    case 'lesson-feel':
      s.feels = { ...s.feels, [el.dataset.key]: +el.dataset.n }
      drawLesson(s, state.available && !!s.id)
      return
    case 'drill-demo':
      stopLessonFilm?.()
      stopLessonFilm = playDrill(get('.lesson-film', el.closest('.area')), +el.dataset.n)
      return
    case 'write':
      return saveCurrent()
    case 'open-record':
      if (!inRecord()) state.history.selected = state.page === 'season' ? id : null
      return openSaved(id)
    case 'photo': {
      const photo = state.record.images[Number(el.dataset.index)]
      const title = T('关键画面 ', 'Saved moment ') + stampTime(photo.t)
      pop({ title, body: '<img class="large-still" src="' + h(photo.url) + '" alt="' + title + '">' })
      return
    }
    case 'card': {
      if (inRecord()) return downloadCard(state.record.day, savedAdvice(state.record.day, state.book.days))
      const { day, advice } = analyzeSummary()
      return downloadCard(day, advice)
    }
    case 'remove':
    case 'clear':
      askRemoval(id)
      return
    case 'delete-now':
      return writeSeason(id ? removeDay(state.book, id) : empty(), id ? { remove: id } : { clear: true })
    case 'export':
      downloadBook(state.book)
      return
    case 'import':
      backups.value = ''
      backups.click()
      return
    case 'combine':
      if (incoming) return writeSeason(incoming)
      return
  }
}

document.addEventListener(
  'click',
  guard((e) => {
    const el = e.target.closest('[data-do]')
    if (el && !el.disabled) return doAction(el)
  })
)
document.addEventListener(
  'change',
  guard((e) => onField(e.target))
)
document.addEventListener(
  'input',
  guard((e) => {
    if (state.page === 'season' && e.target.id === 'history-query') {
      clearNotice()
      updateHistory(state)
    }
  })
)
movies.addEventListener(
  'change',
  guard(() => readClip(movies.files[0], waitingFor || { mode: 'choose' }))
)
backups.addEventListener(
  'change',
  guard(() => importPreview(backups.files[0]))
)
for (const action of ['dragover', 'drop', 'dragleave'])
  window.addEventListener(
    action,
    guard((e) => {
      if (!e.dataTransfer?.types.includes('Files')) return
      e.preventDefault()
      if (state.page !== 'home' || overlay.open) return
      shell.classList.toggle('dropping', action === 'dragover')
      if (action === 'drop') return readClip(e.dataTransfer.files[0], { mode: 'choose' })
    })
  )
window.addEventListener('pagehide', () => {
  task?.abort()
  loading?.abort()
  player?.stop()
})
document.addEventListener('visibilitychange', () => {
  if (document.hidden) player?.stop()
})
setLanguage()
applyTheme()
render('home', false)
// A page the system reloaded during analysis never ran its clean-up.
let interrupted = false
try {
  interrupted = sessionStorage.getItem('ski.reading') === '1'
  sessionStorage.removeItem('ski.reading')
} catch {}
if (interrupted)
  pop({
    title: T('上次分析被系统中断了', 'The last analysis was interrupted'),
    body:
      '<p>' +
      T(
        '手机在分析中途重新打开了这个页面，多半是内存不够。请先关掉其他标签页和后台应用，再选一次视频。视频越短越稳，可以在“更多设置”里只截取 20 到 30 秒。',
        'Your phone reopened this page part-way through, most likely because it ran short of memory. Close other tabs and background apps, then choose the video again. Shorter clips are safer: under More settings you can keep just 20 to 30 seconds.'
      ) +
      '</p>' +
      button('dismiss', T('知道了', 'OK'), 'btn primary')
  })
refresh().then(() => {
  if (state.page === 'home' && state.book.days.length && !overlay.open) render('home', false)
})
