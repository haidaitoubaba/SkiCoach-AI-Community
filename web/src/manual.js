import {
  header,
  T,
  h,
  get,
  all,
  changeLanguage,
  setLanguage,
  applyTheme,
  button,
  icon,
  appURL,
  version,
  licenseURL
} from './ui.js'
import { chapters, chapterHTML } from './guide.js'

const home = document.getElementById('shell')
function render(jump = false) {
  const title = T('用户手册', 'User manual')
  const list = chapters()
  document.title = title + ' · ' + T('弯弯看', 'TurnPeek') + ' ' + version
  home.innerHTML =
    header('manual') +
    '<main class="wrap manual-page"><section class="manual-hero"><div><small>' + T('弯弯看', 'TurnPeek') + ' &nbsp; ' + version + '</small><h1>' +
    title +
    '</h1></div><div class="search">' +
    icon('help') +
    '<input type="search" id="search" aria-label="' +
    T('搜索手册', 'Search manual') +
    '" placeholder="' +
    T('搜索，如「背面」或「计时」', 'Search, e.g. timing or camera') +
    '"></div></section>' +
    '<div class="manual-layout"><nav class="manual-menu" aria-label="' +
    T('目录', 'Contents') +
    '">' +
    list
      .map(
        (c, i) =>
          '<a data-item="' +
          c.id +
          '" href="#' +
          c.id +
          '"><span>' +
          String(i + 1).padStart(2, '0') +
          '</span>' +
          h(c.title) +
          '</a>'
      )
      .join('') +
    '</nav>' +
    '<div><p class="empty-result" role="status" hidden></p>' +
    list
      .map(
        (c, i) =>
          '<section class="chapter" id="' +
          c.id +
          '" tabindex="-1" data-item="' +
          c.id +
          '"><small>' +
          String(i + 1).padStart(2, '0') +
          ' / ' +
          list.length +
          '</small><h2>' +
          h(c.title) +
          '</h2>' +
          chapterHTML(c) +
          '<a class="text-link" href="#shell">' +
          T('返回目录', 'Back to contents') +
          ' ↑</a></section>'
      )
      .join('') +
    '</div></div></main>' +
    '<footer class="wrap bottom"><a class="text-link" href="' +
    appURL +
    '">' +
    icon('back') +
    T('回到视频分析', 'Back to video review') +
    '</a>' +
    button('print', T('打印 / 存为 PDF', 'Print / Save PDF'), 'text-link', 'download') +
    '<a href="' +
    h(licenseURL) +
    '" class="text-link" target="_blank" rel="noopener">' +
    T('开源许可', 'Licenses') +
    '</a></footer>'
  get('[data-do=language]').onclick = () => {
    changeLanguage()
    render(true)
  }
  get('[data-do=print]').onclick = () => window.print()
  get('#search').oninput = (e) => {
    const terms = e.target.value.toLowerCase().trim().split(/\s+/u)
    let n = 0
    for (const c of list) {
      const body = [c.title, c.lead, ...c.steps, c.tip].join(' ').toLowerCase()
      const visible = terms.every((k) => body.includes(k))
      if (visible) n++
      for (const el of all('[data-item="' + c.id + '"]')) el.hidden = !visible
    }
    const msg = get('.empty-result')
    msg.hidden = !!n
    msg.textContent = T(
      '没有找到相关问题。试试“保存”“跟错”或“用时”。',
      'No match. Try “save”, “turns” or “time”.'
    )
  }
  if (jump || location.hash)
    requestAnimationFrame(() => document.getElementById(location.hash.slice(1))?.scrollIntoView())
}
setLanguage()
applyTheme()
render()
