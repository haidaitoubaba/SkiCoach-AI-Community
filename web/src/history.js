import { T, h, icon, button, label, countTurns, get } from './ui.js'
import { lessonName } from './lesson-view.js'
import { profileLine, conditions, cueTitle, changeTitle, percent, savedAdvice } from './training.js'

const pageSize = 12
export const startHistory = () => ({ query: '', kind: 'all', limit: pageSize, selected: null })
const words = (s) => s.toLowerCase().trim().split(/\s+/u)
const kindLabel = () => ({
  all: T('所有记录', 'All runs'),
  pair: T('有用时对照', 'Timing pairs'),
  feedback: T('有练习反馈', 'With feedback')
})
const data = (day) => 'data-id="' + day.id + '"'
function filterDays(days, filter) {
  const search = words(filter.query)
  return days.filter((d) => {
    if (filter.kind === 'pair' && !d.against) return false
    if (filter.kind === 'feedback' && d.attempt === 'first') return false
    if (!filter.query.trim()) return true
    const fields = [
      d.date,
      profileLine(d),
      conditions(d),
      lessonName(d.lesson) || cueTitle(d.cue),
      d.oldCue ? cueTitle(d.oldCue) : '',
      d.attempt !== 'first' ? label('attempt', d.attempt) : ''
    ]
      .join(' ')
      .toLowerCase()
    return search.every((s) => fields.includes(s))
  })
}
function line(d, days) {
  const { matched, state, now } = savedAdvice(d, days)
  const what = matched
    ? changeTitle(state)
    : d.follow
      ? T('练习反馈', 'Practice feedback')
      : T('单次记录', 'One run')
  const feedback = d.attempt !== 'first' ? '<small>' + label('attempt', d.attempt) + '</small>' : ''
  const text =
    '<span><b>' +
    d.date +
    '</b><small>' +
    profileLine(d) +
    '</small></span>' +
    '<span><b>' +
    (lessonName(d.lesson) || cueTitle(d.cue)) +
    '</b><small>' +
    conditions(d) +
    '</small></span>' +
    '<span><b>' +
    countTurns(d.turns.length) +
    '</b><small>' +
    what +
    '</small>' +
    feedback +
    '</span>' +
    '<span><small>' +
    T('用时差', 'Timing gap') +
    '</small><b>' +
    percent(now.gap) +
    '</b></span>' +
    icon('next', 19)
  return '<li>' + button('open-record', text, 'history-link', null, data(d)) + '</li>'
}
function controls(filter) {
  const text = T('搜索日期、拍摄方向或练习', 'Find a date, view or drill')
  const sort = T('按记录类型筛选', 'Filter by type')
  return (
    '<div class="history-tools"><input type="search" id="history-query" autocomplete="off" maxlength="64" placeholder="' +
    text +
    '" aria-label="' +
    text +
    '" value="' +
    h(filter.query) +
    '">' +
    '<select aria-label="' +
    sort +
    '" id="history-type">' +
    Object.entries(kindLabel())
      .map(
        ([v, t]) =>
          '<option value="' + v + '" ' + (filter.kind === v ? 'selected' : '') + '>' + t + '</option>'
      )
      .join('') +
    '</select>' +
    button('reset-history', T('清除筛选', 'Reset filters'), 'text-link') +
    '</div>'
  )
}
function content(days, filter) {
  const matched = filterDays(days, filter)
  const total = matched.length
  const shown = matched.slice(0, filter.limit)
  const count =
    T('共 ' + total + ' 条', 'Found ' + total + (total === 1 ? ' run' : ' runs')) +
    (total > shown.length ? T(' · 已显示 ' + shown.length, ' · Showing ' + shown.length) : '')
  const more =
    total > shown.length
      ? button('more-runs', T('查看更多记录', 'Show more runs'), 'btn small more-runs')
      : ''
  return (
    (days.length > 5 ? '<p class="caption" role="status" id="history-count">' + count + '</p>' : '') +
    (total
      ? '<ol class="history">' + shown.map((d) => line(d, days)).join('') + '</ol>' + more
      : '<p class="note">' +
        T('没有符合的记录。可以试试月份、正面或背面。', 'No matches. Try a month, front or back.') +
        '</p>')
  )
}
export function historyHTML(state) {
  const {
    book: { days }
  } = state
  if (days.length <= 5) state.history = startHistory()
  return (
    (days.length > 5 ? controls(state.history) : '') +
    '<div id="history-list">' +
    content(days, state.history) +
    '</div>'
  )
}
export function updateHistory(state, action) {
  const filter = state.history
  const query = get('#history-query')
  if (!query) return
  const previous = filter.limit
  if (action === 'more-runs') filter.limit += pageSize
  else if (action === 'reset-history') {
    Object.assign(filter, startHistory())
    query.value = ''
    get('#history-type').value = 'all'
    query.focus()
  } else {
    filter.query = query.value
    filter.kind = get('#history-type').value
    filter.limit = pageSize
    filter.selected = null
  }
  get('#history-list').innerHTML = content(state.book.days, filter)
  if (action === 'more-runs') get('.history li:nth-child(' + (previous + 1) + ') button')?.focus()
}

// Follow only explicit links, never infer a common skier or a change from
// close dates, matching conditions, or the order in the history list.
export function practicePath(day, days) {
  if (!day.follow && !day.against) return ''
  const list = []
  for (let d = day; d && list.length < 6; ) {
    list.push(d)
    const key = d.follow || d.against
    d = key ? days.find((r) => r.id === key) : null
  }
  if (list.length < 3) return ''
  const recent = list.at(-1)
  const earlier = recent.against || recent.follow
  const row = (d) => {
    const { matched, state } = savedAdvice(d, days)
    const proof = matched
      ? changeTitle(state)
      : d.follow
        ? T('仅练习反馈', 'Feedback only')
        : T('起点', 'Starting run')
    const note = d.attempt === 'first' ? '' : label('attempt', d.attempt) + ' · '
    const time = d.date + (d === day ? T(' · 本次', ' · Current') : '')
    const item =
      '<span><small>' +
      time +
      '</small><b>' +
      (lessonName(d.lesson) || cueTitle(d.cue)) +
      '</b><small>' +
      note +
      proof +
      '</small></span>'
    return (
      '<li>' +
      (d === day
        ? '<div aria-current="step">' + item + '</div>'
        : button('open-record', item + icon('next', 17), 'path-link', null, data(d))) +
      '</li>'
    )
  }
  return (
    '<details class="practice-path"><summary>' +
    T('练习是怎样调整的？', 'How has the drill changed?') +
    '</summary>' +
    '<p class="caption">' +
    T(
      '从早到晚，感受对应上次练习。点日期回看。',
      'Oldest first. Feedback refers to the preceding drill. Tap a date to review.'
    ) +
    (earlier ? T('这里只列最近六次。', ' Showing the latest six.') : '') +
    '</p><ol>' +
    list.reverse().map(row).join('') +
    '</ol></details>'
  )
}
