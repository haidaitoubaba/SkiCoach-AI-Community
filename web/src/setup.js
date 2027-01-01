import {anchorHTML} from './anchor-panel.js'
import { focusTitle } from './focus.js'
import { rateControl } from './rate-control.js'
import { defaultRate } from './sampling.js'
import { lessonName } from './lesson-view.js'
import { runOptions } from './run-options.js'
import hero from './hero.tpl'
import { T, h, button, icon, helpButton, sec, stampTime, singleFile } from './ui.js'
import { playerHTML } from './player.js'
import { profileLine, cueTitle } from './training.js'

export const chooseButton = (title = T('选一段滑雪视频', 'Choose a ski video')) =>
  button('choose', title, 'btn primary')
export const privacy = () =>
  '<p class="privacy">' +
  icon('lock', 16) +
  T('全程在本机分析，视频和截图都不上传。', 'Your video and stills stay on this device.') +
  '</p>'
export function startPage(last) {
  const carry = last
    ? '<div class="last-run"><div><small>' +
      T('上次练习', 'Last drill') +
      ' · ' +
      last.date +
      '</small><b>' +
      (lessonName(last.lesson)||focusTitle(last.focus?.key, T)||cueTitle(last.cue)) +
      '</b><span>' +
      profileLine(last) +
      '</span></div><div class="lab-actions">' +
      button(
        'retest',
        T('照上次条件复测', 'Repeat the setup'),
        'btn',
        'repeat',
        'data-id="' + last.id + '"'
      ) +
      '</div></div>'
    : ''
  return (
    '<div class="home-page"><section class="hero">' +
    hero +
    '<div class="hero-body"><h1>' +
    T('看清这一弯，<br>知道下一趟练什么。', 'See this turn.<br>Know what to practise next.') +
    '</h1>' +
    chooseButton() +
    '<p class="hero-sub">' +
    button('demo', T('先看官方示范', 'Watch official demonstrations'), 'text-link') +
    '<span>' +
    T('视频不离开这台设备', 'Your video never leaves this device') +
    '</span></p></div></section>' +
    '<div class="home-more">' +
    carry +
    '<div class="home-links">' +
    helpButton('film', T('怎么拍更清楚', 'Filming tips')) +
    helpButton('trouble', T('相册选片没有预览？', 'No preview from Photos?')) +
    helpButton('privacy', T('保存和隐私', 'Storage and privacy')) +
    button('batch', T('一次分析多段', 'Analyse several clips'), 'text-link') +
    '</div></div></div>'
  )
}

export function targetStatus(seed) {
  return seed
    ? '<span class="selected">' +
        icon('check', 17) +
        T('已选中 ', 'Selected at ') +
        stampTime(seed.t) +
        '</span>' +
        button('clear-seed', T('清除选点', 'Clear'), 'text-link')
    : ''
}
const trimField = (id, t, title, action) =>
  '<div><label for="' +
  id +
  '">' +
  title +
  '</label><div class="inline"><input type="number" step="any" inputmode="decimal" min="0" id="' +
  id +
  '" value="' +
  Number(t.toFixed(5)) +
  '">' +
  button(action, T('用当前画面', 'Use playhead'), 'btn small') +
  '</div></div>'
export const trimTitle = (a, b) => T('分析时段', 'Clip range') + '　' + stampTime(a) + ' – ' + stampTime(b)
export function setupPage(s) {
  const { file, info, seed, start, end } = s
  const rangeFirst = info.duration > 60 || s.otherPart || start > 0 || end < info.duration
  const range =
    '<details class="trim" ' +
    (rangeFirst ? 'open' : '') +
    '><summary id="trim-summary">' +
    trimTitle(start, end) +
    '</summary>' +
    '<p>' +
    h(file.name) +
    ' · ' +
    sec(info.duration) +
    '</p>' +
    '<p class="caption">' +
    T(
      '每次分析 1–60 秒。拖动进度条再设起点和终点，原片不变。',
      'Review 1–60 seconds. Scrub and set the limits. The original stays intact.'
    ) +
    '</p>' +
    '<div class="trim-fields">' +
    trimField('start', start, T('开始（秒）', 'Start (s)'), 'use-start') +
    trimField('end', end, T('结束（秒）', 'End (s)'), 'use-end') +
    '</div></details>'
  return (
    '<div class="page-head"><div><h1>' +
    T('就是这一段吗？', 'Is this the run?') +
    '</h1></div>' +
    button('choose', T('换视频', 'Change clip'), 'btn small') +
    '</div>' +
    '<div class="work"><section class="viewer">' +
    playerHTML({ selecting: true }) +
    (rangeFirst ? range : '') +
    '</section>' +
    '<section class="setup-fields setup-simple">' +
    (s.otherPart
      ? '<p class="note">' +
        T('已选另一段画面，之前的选人已清除。', 'Another section is selected. The previous pick was cleared.') +
        '</p>'
      : '') +
    (s.repeat
      ? '<p class="note">' +
        T('沿用 ', 'Using the setup from ') +
        s.repeat.date +
        T(' 的选项。请按本次实拍核对。', '. Check the settings against this clip.') +
        '</p>'
      : '') +
    '<p id="view-note" class="caption" role="status"></p>' +
    '<div id="problem" class="problem" tabindex="-1" role="alert" hidden></div>' +
    '<div class="start-scan">' +
    button('analyze', T('开始', 'Start'), 'btn primary wide') +
    '<p class="caption">' +
    (singleFile
      ? T('会自动找到在滑的那个人。视频留在本机。', 'It finds the skier by itself. Your video stays here.')
      : T('会自动找到在滑的那个人。第一次用要下载 45 到 60 MB 的识别工具。想断网使用，请先点页面底部的“离线使用”。视频留在本机。', 'It finds the skier by itself. The first run downloads 45 to 60 MB of recognition tools. To work without a signal, set up Use offline at the bottom of the page first. Your video stays here.')) +
    '</p></div>' +
    '<div class="target-note"><div class="between"><b>' +
    T('画面里有好几个人在滑？暂停后点一下自己', 'Several skiers in view? Pause and tap yourself') +
    '</b>' +
    helpButton('select', T('怎么点', 'How')) +
    '</div><div id="target" class="inline" role="status">' +
    targetStatus(seed) +
    '</div></div>' +
    '<details class="more-setup"><summary>' +
    T('更多设置', 'More settings') +
    '</summary>' +
    (rangeFirst ? '' : range) +
    rateControl('sample-rate', s.rate || defaultRate()) +
    runOptions(s) +
    anchorHTML() +
    button('manual-start', T('只回放，自己标记换向', 'Replay and mark turns by hand'), 'text-link', 'edit') +
    '</details></section></div>'
  )
}

export function busyPage() {
  // The run draws itself while the clip is read.
  const d = 'M4 60C40 60 40 18 80 18S120 102 160 102 200 18 240 18 280 102 320 102 360 60 396 60'
  return (
    '<section class="waiting panel"><div class="wait-line"><svg viewBox="0 0 400 120" preserveAspectRatio="none" aria-hidden="true"><defs><linearGradient id="wait-ink" x1="0" x2="1"><stop stop-color="var(--line-a)"/><stop offset="1" stop-color="var(--line-b)"/></linearGradient></defs><path class="ghost" d="' +
    d +
    '"/><path id="wait-path" pathLength="1" stroke-dasharray="1" stroke-dashoffset="1" d="' +
    d +
    '"/></svg></div><div class="wait-text">' +
    '<h1 id="phase" role="status">' +
    T('正在准备视频', 'Preparing your video') +
    '</h1>' +
    '<div class="inline"><progress id="progress" max="1" aria-label="' +
    T('分析进度', 'Analysis progress') +
    '"></progress><b id="pct"></b></div><p id="process-detail" class="caption"></p>' +
    '<p>' +
    T('请让这个页面留在前面，屏幕保持亮着。视频只在本机处理。', 'Keep this page in front with the screen on. Your video is processed on this device only.') +
    '</p>' +
    '<button type="button" class="btn small" id="fast-restart" data-do="fast-restart" hidden>' +
    T('改用快一些的读取，重新开始', 'Restart with quicker sampling') +
    '</button> ' +
    button('cancel-job', T('取消', 'Cancel'), 'btn') +
    '</div></section>'
  )
}
