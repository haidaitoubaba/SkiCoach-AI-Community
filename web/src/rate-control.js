import { T } from './ui.js'

// One recognition engine for everyone. The only choice left is how many
// samples per second to read, for people in a hurry or with fast footage.
export function rateControl(id, rate = 30) {
  const options = [30, 15, 10, 60]
  if ([20, 24, 25, 50].includes(rate)) options.splice(1, 0, rate)
  const name = (n) =>
    n === 60
      ? T('跟随原片，最高 60 次', 'Follow the source, up to 60')
      : n === 30
        ? T('精细，每秒 30 次', 'Fine, 30 per second')
        : n === 15
          ? T('快一些，每秒 15 次', 'Quicker, 15 per second')
          : n === 10
            ? T('最快，每秒 10 次', 'Quickest, 10 per second')
            : T('每秒 ' + n + ' 次', n + ' per second')
  return `<div class="sample-choice"><label for="${id}">${T('读取密度', 'Samples')}</label>
    <select id="${id}" aria-describedby="${id}-help">${options.map((n) => `<option value="${n}" ${rate === n ? 'selected' : ''}>${name(n)}</option>`).join('')}</select>
    <p id="${id}-help" class="caption">${T('读得越密用时越长。读得密不代表角度更准。', 'More samples take longer and do not make angles more accurate.')}</p></div>`
}
export function updateMode(s, el) {
  if (el.id === 'sample-rate') s.rate = Number(el.value)
}
