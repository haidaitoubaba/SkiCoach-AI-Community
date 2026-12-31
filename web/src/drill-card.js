import { T, countTurns, sideName } from './ui.js'
import { exercise, percent, average, profileLine, interval } from './training.js'
import { issue } from './math.js'

// The card is deliberately redrawn. It cannot inherit a video frame,
// file name, location, account, thumbnail, timestamp or camera metadata.
export async function downloadCard(day, advice) {
  const canvas = document.createElement('canvas')
  canvas.width = 1080
  canvas.height = 1500
  const ctx = canvas.getContext('2d')
  const ink = '#12393e',
    accent = '#b93e16',
    muted = '#46656a'
  const font = (size, weight = 500) => {
    ctx.font = weight + ' ' + size + 'px "Avenir Next","PingFang SC",system-ui,sans-serif'
  }
  const text = (s, x, y, size, weight = 500, color = ink, width = 928) => {
    font(size, weight)
    ctx.fillStyle = color
    ctx.fillText(s, x, y, width)
  }
  const box = (color, x, y, w, h) => {
    ctx.fillStyle = color
    ctx.fillRect(x, y, w, h)
  }
  function paragraph(s, y, size) {
    font(size)
    const words = T(
      [...s],
      s.split(' ').map((w) => w + ' ')
    )
    let line = ''
    for (const w of words) {
      if (ctx.measureText(line + w).width > 916) {
        text(line, 76, y, size)
        y += size * 1.48
        line = ''
      }
      line += w
    }
    text(line, 76, y, size)
    return y + size * 1.48
  }
  const e = exercise(day, advice)
  const m = advice.now
  box('#f7f8f4', 0, 0, 1080, 1500)
  box(ink, 0, 0, 1080, 298)
  box('#fd733b', 76, 62, 13, 47)
  text(T('弯弯看','TurnPeek'), 108, 106, 53, 850, '#fff')
  text(T('下趟练习卡', 'Next run'), 740, 101, 34, 600, '#c6e2dd', 260)
  text(profileLine(day), 76, 223, 40, 600, '#fff')
  text(T('这次只练一件事', 'One focus'), 76, 402, 35, 710, accent)
  text(e.title, 76, 497, 65, 790)
  const end = paragraph(e.instruction, 578, 40)
  const pos = Math.max(end + 40, 832)
  text(T('怎么验证', 'How to check'), 76, pos, 36, 710, accent)
  const base = Math.max(1090, paragraph(e.test, pos + 73, 37) + 44)
  box('#d8e6e3', 76, base, 928, 2)
  text(T('本次计时', 'Timing') + '   /   ' + countTurns(day.turns.length), 76, base + 70, 33, 650, muted)
  const labels = [sideName(-1), sideName(1), T('用时差', 'Gap')]
  ;[average(m.left), average(m.right), percent(m.gap)].forEach((value, i) => {
    text(labels[i], 76 + i * 319, base + 144, 31, 590, muted, 292)
    text(value, 76 + i * 319, base + 208, 50, 750, ink, 292)
  })
  text(
    (m.low != null ? T('范围 ', 'Range ') + interval(m) + '   ·   ' : '') +
      T('画面计时无法代表技术等级', 'Timing does not measure skill'),
    76,
    base + 282,
    29,
    550,
    muted
  )
  if (base + 320 > canvas.height) throw issue('card')
  const image = await new Promise((resolve) => canvas.toBlob(resolve, 'image/png'))
  if (!image) throw issue('card')
  const url = URL.createObjectURL(image)
  const a = document.createElement('a')
  a.download = 'TurnPeek-practice.png'
  a.href = url
  document.body.append(a)
  a.click()
  a.remove()
  setTimeout(() => URL.revokeObjectURL(url), 60000)
}
