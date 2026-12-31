import { choices } from './coaching.js'

export const version = '3.4.0'
export const singleFile = !!globalThis.skiBundle
export const manualURL = singleFile ? '?manual' : './manual.html'
export const appURL = singleFile ? globalThis.skiBundle.app || '?review' : './'
export const licenseURL = singleFile ? globalThis.skiBundle.license : './licenses.txt'

const key = 'ski.lang'
// English unless the person has switched to Chinese on this device.
let selected = 'en'
try {
  if (localStorage.getItem(key) === 'zh') selected = 'zh'
} catch {}
export const T = (zh, en) => (selected === 'zh' ? zh : en)
export function changeLanguage() {
  selected = T('en', 'zh')
  try {
    localStorage.setItem(key, selected)
  } catch {}
  setLanguage()
}
export function setLanguage() {
  document.documentElement.lang = T('zh-Hans', 'en')
}
export const h = (v) =>
  String(v).replace(
    /[&<>"']/g,
    (s) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[s]
  )
export const get = (s, root = document) => root.querySelector(s)
export const all = (s, root = document) => Array.from(root.querySelectorAll(s))
export const round1 = (x) => (Math.abs(x) < 0.05 ? '0.0' : x.toFixed(1))
export const sec = (x) => round1(x) + T(' 秒', ' s')
export function stampTime(seconds) {
  const n = Math.max(0, Math.round(10 * seconds))
  const minutes = Math.floor(n / 600)
  return (
    String(minutes).padStart(2, '0') + ':' + String(Math.floor(n / 10) % 60).padStart(2, '0') + '.' + (n % 10)
  )
}
export const sideName = (s) => (s < 0 ? T('画面左', 'Screen left') : T('画面右', 'Screen right'))
export const direction = (s) => (s < 0 ? '↙' : '↘')
export const countTurns = (n) => T(n + ' 个弯', n + (n === 1 ? ' turn' : ' turns'))
export const icons = {
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2m0 16v2M2 12h2m16 0h2M4.9 4.9l1.4 1.4m11.4 11.4 1.4 1.4m0-14.2-1.4 1.4M6.3 17.7l-1.4 1.4"/>',
  moon: '<path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5Z"/>',
  themeAuto: '<circle cx="12" cy="12" r="9"/><path fill="currentColor" d="M12 3a9 9 0 0 1 0 18Z"/>',
  film: '<rect x="2.5" y="5" width="13" height="14" rx="2"/><path d="m15.5 9 6-3v12l-6-3"/>',
  help: '<circle cx="12" cy="12" r="9"/><path d="M9 9a3 3 0 1 1 4.5 2.6c-1.3.7-1.5 1-1.5 2.4m0 2.8v.1"/>',
  book: '<path d="M12 6C10 4 6 3 2 4v15c4-1 8 0 10 2 2-2 6-3 10-2V4c-4-1-8 0-10 2v15"/>',
  archive: '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M7 3v4m10-4v4M3 10h18m-13 5h3m2 0h3"/>',
  target:
    '<circle cx="12" cy="12" r="4"/><path d="M3 8V4q0-1 1-1h4m8 0h4q1 0 1 1v4m0 8v4q0 1-1 1h-4m-8 0H4q-1 0-1-1v-4"/>',
  lock: '<rect x="4.5" y="10" width="15" height="11" rx="2"/><path d="M7.5 10V7a4.5 4.5 0 0 1 9 0v3M12 14v3"/>',
  back: '<path d="m10 5-7 7 7 7m-7-7h18"/>',
  forward: '<path d="m14 5 7 7-7 7m7-7H3"/>',
  next: '<path d="m9 5 7 7-7 7"/>',
  close: '<path d="m5 5 14 14M5 19 19 5"/>',
  plus: '<path d="M4 12h16m-8-8v16"/>',
  play: '<path fill="currentColor" d="M6 4v16l14-8Z"/>',
  pause: '<path stroke-width="4" d="M8 5v14m8-14v14"/>',
  prevFrame: '<path d="M5 5v14M18 5 9 12l9 7Z"/>',
  nextFrame: '<path d="M19 5v14M6 5l9 7-9 7Z"/>',
  repeat: '<path d="m15 2 4 4-4 4m4-4H7q-4 0-4 5m6 11-4-4 4-4m-4 4h12q4 0 4-5"/>',
  check: '<path d="m4 13 5 5L20 6"/>',
  undo: '<path d="M9 5 3 11l6 6M3 11h11q7 0 7 8"/>',
  cloud: '<path d="M12 10v9m-4-4 4 4 4-4M5 16a4 4 0 0 1 0-8 7 7 0 0 1 14 1 4 4 0 0 1 0 7"/>',
  save: '<path d="M18 21H6a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h10l4 4v12a2 2 0 0 1-2 2ZM8 3v6h8V3M8 21v-7h8v7"/>',
  compare:
    '<rect x="2" y="4" width="8" height="16" rx="1.5"/><rect x="14" y="4" width="8" height="16" rx="1.5"/>',
  chart: '<path d="M4 4v16h17M7 15l4-5 4 2 5-7"/>',
  download: '<path d="M3 16v4h18v-4M12 3v13m-5-5 5 5 5-5"/>',
  upload: '<path d="M3 16v4h18v-4M12 16V3M7 8l5-5 5 5"/>',
  alert: '<circle cx="12" cy="12" r="9"/><path d="M12 8v5m0 3v.1"/>',
  flag: '<path d="M5 21V4c6-5 8 5 15 0v10c-7 5-9-5-15 0"/>',
  zoom: '<circle cx="10.5" cy="10.5" r="7"/><path d="M8 10.5h5m-2.5-2.5v5M16 16l5 5"/>',
  trash: '<path d="M3 6h18M9 3h6m4 3-1 15H6L5 6m5 4v7m4-7v7"/>',
  external: '<path d="M6 18 18 6M7 6h11v11"/>',
  edit: '<path d="m4 16 12-12a2 2 0 0 1 4 4L8 20H4ZM14 6l4 4"/>',
  list: '<path d="M9 6h12m-12 6h12m-12 6h12M4 6h.5M4 12h.5M4 18h.5"/>',
  snow: '<path d="M12 2v20M3.4 7l17.2 10m0-10L3.4 17M9 4l3 3 3-3M9 20l3-3 3 3M3 11l4-1-1-4m12 12-1-4 4-1M6 18l1-4-4-1m18-2-4-1 1-4"/>'
}
export function icon(name, size = 20) {
  if (!name) return ''
  return (
    '<svg aria-hidden="true" width="' +
    size +
    '" height="' +
    size +
    '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round">' +
    icons[name] +
    '</svg>'
  )
}

export function button(action, text, style = 'btn', symbol, attrs = '') {
  return (
    '<button type="button" data-do="' +
    action +
    '" class="' +
    style +
    '" ' +
    attrs +
    '>' +
    icon(symbol) +
    text +
    '</button>'
  )
}
export const linkButton = (action, label, attrs = '') =>
  button(action, label + icon('forward', 16), 'text-link', null, attrs)
export const helpButton = (topic, title = T('了解原因', 'Learn why')) =>
  button('help', title, 'text-link', 'help', 'data-topic="' + topic + '"')
export function options() {
  return {
    level: {
      general: T('按视频给建议', 'Video-based tips'),
      wedge: T('初学 · 犁式', 'Learning · wedge'),
      parallel: T('基础平行弯', 'Basic parallel'),
      advanced: T('进阶平行弯', 'Advanced'),
      expert: T('高手 · 短弯或大弯', 'Expert')
    },
    view: {
      unknown: T('方向待确认', 'View unclear'),
      front: T('正面 · 滑向镜头', 'Front · toward camera'),
      back: T('背面 · 滑离镜头', 'Back · skiing away'),
      other: T('侧面或混合', 'Side or mixed')
    },
    line: {
      unknown: T('弯型未定', 'Size unclear'),
      open: T('大弯', 'Long turns'),
      medium: T('中弯', 'Medium turns'),
      short: T('短弯', 'Short turns'),
      mixed: T('弯型有变化', 'Mixed turns')
    },
    pitch: {
      gentle: T('缓坡', 'Gentle'),
      moderate: T('中坡', 'Moderate'),
      steep: T('陡坡', 'Steep'),
      unknown: T('不确定', 'Not sure')
    },
    snow: {
      groomed: T('压雪道', 'Groomed'),
      soft: T('松雪', 'Soft'),
      hard: T('偏硬', 'Firm'),
      mixed: T('混合', 'Mixed'),
      unknown: T('不确定', 'Not sure')
    },
    camera: {
      steady: T('站定拍摄', 'Stationary'),
      moving: T('边滑边拍', 'Following'),
      unknown: T('不确定', 'Not sure')
    },
    method: {
      auto: T('自动计时', 'Automatic'),
      manual: T('手动计时', 'Manual'),
      seek: T('播放器估时', 'Approximate')
    },
    attempt: {
      first: T('先不反馈', 'No feedback'),
      tried: T('练过，没把握', 'Tried, unsure'),
      worked: T('顺利做到了', 'Felt manageable'),
      skipped: T('没试过', 'Not tried'),
      hard: T('太难了', 'Too difficult')
    }
  }
}
export const label = (name, value) => options()[name]?.[value] ?? '—'
export const fieldTitles = () => ({
  level: T('现在最像哪一类？', 'Which describes your skiing?'),
  view: T('镜头拍到哪一面？', 'Which way are you skiing?'),
  line: T('主要弯型', 'Turn size'),
  pitch: T('坡度', 'Pitch'),
  snow: T('雪况', 'Snow'),
  camera: T('拍摄方式', 'Camera'),
  attempt: T('上次的练习做了吗？', 'How did the last drill go?')
})
export function select(name, value, title = fieldTitles()[name]) {
  return (
    '<label class="field"><span>' +
    title +
    '</span><select data-field="' +
    name +
    '">' +
    choices[name]
      .map(
        (k) =>
          '<option value="' + k + '"' + (k === value ? ' selected' : '') + '>' + label(name, k) + '</option>'
      )
      .join('') +
    '</select></label>'
  )
}
export function radios(name, value, title = fieldTitles()[name]) {
  return (
    '<fieldset class="choice ' +
    name +
    '"><legend>' +
    title +
    '</legend><div>' +
    choices[name]
      .map(
        (k) =>
          '<label><input type="radio" name="' +
          name +
          '" data-field="' +
          name +
          '" value="' +
          k +
          '"' +
          (k === value ? ' checked' : '') +
          '><span>' +
          label(name, k) +
          '</span></label>'
      )
      .join('') +
    '</div></fieldset>'
  )
}

// Day, night or the device's own setting. The stylesheet follows the
// device until someone picks one here.
const themeKey = 'ski.theme'
export function theme() {
  try {
    const v = localStorage.getItem(themeKey)
    if (v === 'light' || v === 'dark') return v
  } catch {}
  return 'auto'
}
export function applyTheme(next = theme()) {
  const root = document.documentElement
  if (next === 'auto') delete root.dataset.theme
  else root.dataset.theme = next
  try {
    if (next === 'auto') localStorage.removeItem(themeKey)
    else localStorage.setItem(themeKey, next)
  } catch {}
  const dark = next === 'dark' || (next === 'auto' && globalThis.matchMedia?.('(prefers-color-scheme: dark)').matches)
  document.querySelector('meta[name=theme-color]')?.setAttribute('content', dark ? '#0c0d1a' : '#f2f4f8')
}
export const nextTheme = () => applyTheme({ auto: 'light', light: 'dark', dark: 'auto' }[theme()])
const themeName = () => ({ auto: T('跟随系统', 'Auto'), light: T('白天', 'Day'), dark: T('夜间', 'Night') })[theme()]
const markURL = (night) => (singleFile ? globalThis.skiBundle[night ? 'markNight' : 'mark'] : night ? './mark-night.svg' : './mark.svg')
const markImage = (night) => (markURL(night) ? '<img class="mark-' + (night ? 'night' : 'day') + '" src="' + markURL(night) + '" alt="" width="34" height="34">' : '')

export function header(tab) {
  const link = (k, title) => button(k, title, 'nav-item', null, tab === k ? 'aria-current="page"' : '')
  const wordmark =
    markImage(false) +
    markImage(true) +
    '<span lang="' +
    T('zh-Hans', 'en') +
    '">' +
    T('弯弯看', 'TurnPeek') +
    '</span>'
  const manual = tab === 'manual'
  return (
    '<header class="top"><div class="bar wrap">' +
    (manual ? '<a class="logo" href="' + appURL + '">' + wordmark + '</a>' : button('home', wordmark, 'logo')) +
    (manual
      ? '<a class="text-link" href="' + appURL + '">' + icon('back') + T('回到分析', 'Back to review') + '</a>'
      : '') +
    '<div class="tools">' +
    (manual ? '' : link('season', T('我的雪季', 'My season'))) +
    (manual ? '' : button('help', '', 'nav-action icon-only', 'help', 'aria-label="' + T('帮助', 'Help') + '"')) +
    button('theme', '', 'nav-action icon-only', { auto: 'themeAuto', light: 'sun', dark: 'moon' }[theme()], 'aria-label="' + T('外观：', 'Appearance: ') + themeName() + T('。点一下切换', '. Tap to change') + '" title="' + themeName() + '"') +
    button('language', T('EN', '中文'), 'nav-action language', null, 'aria-label="' + T('Switch to English', '切换到中文') + '"') +
    '</div></div></header>'
  )
}
export function footer() {
  return (
    '<footer class="bottom wrap"><span>' + T('弯弯看', 'TurnPeek') + ' &nbsp; ' + version + '</span><div>' +
    (singleFile
      ? helpButton('offline', T('本地文件版', 'Local file'))
      : button('offline', T('离线使用', 'Use offline'), 'text-link', 'download')) +
    '<a class="text-link" href="' +
    manualURL +
    '" target="_blank" rel="noopener">' +
    icon('book', 18) +
    T('用户手册', 'User manual') +
    icon('external', 15) +
    '</a></div></footer>'
  )
}

export const speedOptions = () =>
  [0.125, 0.25, 0.5, 0.75, 1, 1.25, 1.5, 1.75].map(rate =>
    `<option value="${rate}" ${rate === 0.5 ? 'selected' : ''}>${rate}×</option>`).join('')

export const zoomControls = (id, hidden = false) =>
  `<div class="skier-zoom" ${hidden ? 'hidden' : ''}>
    <label for="${id}">${T('人物大小','Skier size')} <span>1.0×</span></label>
    <input type="range" id="${id}" min="0.5" max="2.5" step="0.1" value="1">
    <button type="button" class="text-link">${T('复位','Reset')}</button>
  </div>`
export function bindZoom(input, change) {
  const group = input.parentElement
  input.oninput = () => {
    const label = Number(input.value).toFixed(1) + '×'
    group.querySelector('label span').textContent = label
    input.setAttribute('aria-valuetext', label)
    change(+input.value)
  }
  group.querySelector('button').onclick = () => {
    input.value = 1
    input.oninput()
  }
  return group
}
