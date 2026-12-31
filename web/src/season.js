import { coverageHTML } from './knee-coverage.js'
import { T, h, icon, button, helpButton, select, radios, label, sec, stampTime, sideName } from './ui.js'
import { pairedMoments } from './retest.js'
import { moments } from './evidence.js'
import { historyHTML, practicePath } from './history.js'
import { dateKey, matchKeys } from './coaching.js'
import {
  profileLine,
  conditions,
  explain,
  planHTML,
  numbers,
  savedAdvice,
  compared,
  cueTitle,
  observation
} from './training.js'
import { focusTitle } from './focus.js'
import { lessonName, lessonHTML } from './lesson-view.js'
import { tabsHTML, drillShelf } from './tabs.js'
import { visualTimeline } from './kinematics.js'
import { playerHTML } from './player.js'

export function saveFields(s, d) {
  const { profile: p } = s
  const times = moments(d.chosen, d.day.feet, p.level)
  const toggle = (key, title, detail) =>
    '<label class="box opt"><input type="checkbox" id="' +
    key +
    '" ' +
    (s[key] ? 'checked' : '') +
    '><span><b>' +
    title +
    '</b><small>' +
    detail +
    '</small></span></label>'
  return (
    '<div id="save-fields">' +
    '<p class="caption">' +
    profileLine(p) +
    '</p><div class="two-fields"><label class="field"><span>' +
    T('拍摄日期', 'Filmed on') +
    '</span><input type="date" id="date" min="1900-01-01" max="' +
    dateKey() +
    '" value="' +
    h(s.date) +
    '" required></label>' +
    select('camera', p.camera) +
    select('pitch', p.pitch) +
    select('snow', p.snow) +
    '</div>' +
    '<div id="compare-preview"></div><div class="retain"><h3>' +
    T('在这台设备上保留什么？', 'What should this device keep?') +
    '</h3>' +
    '<p class="caption">' +
    T(
      '保存计时、角度、骨架坐标、练习和识别原片用的摘要。视频和截图由你另选。',
      'Keep timing, angles, pose coordinates, the drill and a file identifier. Images and video are optional.'
    ) +
    '</p>' +
    (times.length
      ? toggle(
          'photos',
          T(
            '另存 ' + times.length + ' 张关键画面',
            'Keep ' + times.length + (times.length === 1 ? ' still' : ' stills')
          ),
          T('下次不用原片也能看这些瞬间。', 'See these moments without the original.')
        )
      : '') +
    toggle(
      'movie',
      T('另存整段原片', 'Keep a copy of the entire file'),
      T('包括未截取的画面、声音和原有信息。', 'Includes unselected sections, sound and original metadata.') +
        ' ' +
        (s.file.size / 1e6).toFixed(1) +
        ' MB'
    ) +
    '</div><p class="problem" id="save-error" hidden role="alert"></p><div class="actions fixed-actions">' +
    button('write', T('保存到本机', 'Save locally'), 'btn primary', 'save') +
    button('dismiss', T('取消', 'Cancel'), 'btn') +
    '</div></div>'
  )
}

export function previewHTML(s, d, days) {
  const { advice: a, day } = d
  const found = a.state === 'confirm' || a.matched
  const prev = a.previous
  const last = days.find((t) => t.date <= day.date)
  const mismatch =
    a.state === 'different' && last
      ? (day.model!==last.model?[...matchKeys,'model']:matchKeys)
          .filter((k) => day[k] !== last[k])
          .map((k) => (k==='model'?({pose2:T('3.3 识别','3.3 engine')}[last.model]||last.model||'Full'):k === 'fps' ? last.fps + ' Hz' : label(k, last[k])))
          .join(' · ')
      : ''
  const tip = a.feedback
    ? '<h3>' +
      T('记录上次的练习感受', 'Follow up on the last drill') +
      '</h3>' +
      '<p>' +
      prev.date +
      ' · ' +
      cueTitle(prev.cue) +
      '</p>' +
      '<p class="caption">' +
      explain(a.state) +
      ' ' +
      T(
        '可以用感受调整练习，不比较两趟用时。',
        'Feedback can shape your next drill without comparing times.'
      ) +
      '</p>' +
      '<label class="box opt"><input id="feedback" type="checkbox" ' +
      (a.journal ? 'checked' : '') +
      '><span>' +
      T('这两趟都是我滑的，我想记录练习感受。', 'Both runs were mine. I want to record how the drill felt.') +
      '</span></label>' +
      (a.journal
        ? radios('attempt', a.answer) +
          (a.follow ? '<p><b>' + T('下次练习', 'Next drill') + '</b>　' + cueTitle(a.cue) + '</p>' : '')
        : '')
    : found
      ? '<h3>' +
        T('可与 ', 'Compare with ') +
        prev.date +
        T(' 对照', '') +
        '</h3><p class="caption">' +
        profileLine(prev) +
        ' · ' +
        conditions(prev) +
        '</p>' +
        '<p>' +
        T('上次练习', 'Last drill') +
        '　<b>' +
        cueTitle(prev.cue) +
        '</b></p>' +
        '<p class="caption">' +
        T(
          '建议用同一浏览器，先核对两趟计入的弯。',
          'Use the same browser if possible and check the turns counted in both runs.'
        ) +
        '</p>' +
        '<label class="box opt"><input type="checkbox" id="match" ' +
        (a.matched ? 'checked' : '') +
        '><span>' +
        T(
          '是同一个人的另一次滑行，线路和拍摄条件相近。',
          'This is another run by the same skier, with similar line and filming conditions.'
        ) +
        '</span></label>' +
        (a.matched
          ? radios('attempt', a.answer) +
            compared(day, a) +
            '<p><b>' +
            T('调整后的练习', 'Updated drill') +
            '</b>　' +
            cueTitle(a.cue) +
            '</p>'
          : '<p class="caption">' +
            T('未勾选时只存这次。', 'Leave unchecked to save just this run.') +
            '</p>')
      : '<h3>' +
        (['baseline', 'different'].includes(a.state)
          ? T('先留一个起点', 'Keep a baseline')
          : T('这次单独记录', 'Save separately')) +
        '</h3><p>' +
        explain(a.state) +
        '</p>' +
        (mismatch
          ? '<p class="caption">' +
            T('最近记录中不同的条件', 'Differences in the latest record') +
            '　' +
            mismatch +
            '</p>'
          : '')
  return (
    '<section class="match-box">' +
    tip +
    helpButton('compare', T('比较需要哪些条件？', 'What needs to match?')) +
    '</section>'
  )
}

const idData = (d) => 'data-id="' + d.id + '"'
export function seasonPage(state) {
  const {
    book: { days },
    available,
    current
  } = state
  const n = new Set(days.map((d) => d.date)).size
  const comparisons = days.filter((d) => d.against).length
  const last = days[0]
  const back = current ? button('resume', T('回到当前视频', 'Resume current clip'), 'btn small', 'back') : ''
  return (
    '<div class="page-head"><div><small>' +
    icon('lock', 15) +
    T('仅当前浏览器', 'This browser only') +
    '</small><h1>' +
    T('雪季记录', 'Your season') +
    '</h1></div><div class="inline">' +
    back +
    (available ? button('refresh', T('刷新', 'Refresh'), 'text-link', 'repeat') : '') +
    '</div></div>' +
    (!available
      ? '<div class="note">' +
        T(
          '无法打开浏览器存储。视频仍能在本机回看和分析。',
          'Local storage is unavailable. You can still review clips.'
        ) +
        ' ' +
        button('refresh', T('重试', 'Retry'), 'btn small', 'repeat') +
        '</div>'
      : '') +
    (last
      ? '<div class="season-summary"><div><small>' +
        T('上次练习', 'Last drill') +
        ' · ' +
        last.date +
        '</small><h2>' +
        (lessonName(last.lesson)||focusTitle(last.focus?.key, T)||cueTitle(last.cue)) +
        '</h2><p>' +
        profileLine(last) +
        '</p>' +
        button('retest', T('照上次条件复测', 'Repeat the setup'), 'btn primary', 'repeat', idData(last)) +
        '</div>' +
        '<div class="season-numbers"><div><b>' +
        n +
        '</b>' +
        T('个拍摄日', 'Days') +
        '</div><div><b>' +
        days.length +
        '</b>' +
        T('趟滑行', 'Runs') +
        '</div><div><b>' +
        comparisons +
        '</b>' +
        T('组对照', 'Pairs') +
        '</div></div></div>' +
        '<div class="list-head"><h2>' +
        T('每一趟', 'All runs') +
        '</h2>' +
        helpButton('compare', T('怎样复测', 'Compare runs')) +
        '</div>' +
        historyHTML(state)
      : '<section class="panel no-runs">' +
        icon('archive', 34) +
        '<h2>' +
        T('从第一段滑行开始', 'Start with one run') +
        '</h2><p>' +
        T(
          '回看一段视频，确认跟对了人，再选择“保存与复测”。',
          'Review a clip, confirm the skier, then choose Save & compare.'
        ) +
        '</p>' +
        (back || button('choose', T('选择滑雪视频', 'Choose a ski video'), 'btn primary', 'film')) +
        '</section>') +
    (available
      ? '<section class="manage block"><div><h2>' +
        T('备份和恢复', 'Backup and restore') +
        '</h2><p>' +
        T(
          '清理浏览器可能会丢失记录。备份只含数据，原片和截图请另存。',
          'Clearing browser data can erase this season. Backups contain data only. Keep original clips and stills separately.'
        ) +
        '</p>' +
        helpButton('save', T('换设备怎么办', 'Moving devices')) +
        '</div><div class="actions">' +
        (last ? button('export', T('导出记录', 'Export records'), 'btn small', 'download') : '') +
        button('import', T('导入记录', 'Import records'), 'btn small', 'archive') +
        (last ? button('clear', T('清空本机记录', 'Clear local records'), 'text-link danger', 'trash') : '') +
        '</div></section>'
      : '')
  )
}

function stillGallery(s) {
  if (!s.images.length) return ''
  return (
    '<section class="block saved-pictures"><h2>' +
    T('保留的关键画面', 'Saved moments') +
    '</h2><div class="still-grid">' +
    s.images
      .map(({ t, url }, i) => {
        const label = T('查看画面 ', 'See moment ') + stampTime(t)
        return button(
          'photo',
          '<img src="' +
            h(url) +
            '" alt="' +
            label +
            '"><span>' +
            stampTime(t) +
            icon('zoom', 16) +
            '</span>',
          'picture',
          null,
          'data-index="' + i + '"'
        )
      })
      .join('') +
    '</div></section>'
  )
}

// A saved run that still has its readings can fill the four tabs.
export function savedView(record) {
  const day = record.day
  if (day.method === 'manual' || !record.report?.records?.some((r) => r.p)) return null
  record.view ??= { report: visualTimeline(record.report, day), profile: day, day, saved: day, file: record.file, tab: 'lesson' }
  return record.view
}
// The lesson of a saved run, with how its priorities moved since the last comparable run.
export function savedLesson(day, view, previous) {
  const now = view.lesson.areas.map((x) => x.key)
  let moved = ''
  if (previous?.areas?.length) {
    const rows = previous.areas.map((k, i) => {
      const at = now.indexOf(k)
      const text =
        at < 0
          ? T('这次已经不在最该练的事里', 'no longer among your priorities')
          : at > i
            ? T('这次排到第 ' + (at + 1) + ' 位，往后退了', 'now number ' + (at + 1) + ', further down')
            : at < i
              ? T('这次排到第 ' + (at + 1) + ' 位，更靠前了', 'now number ' + (at + 1) + ', higher up')
              : T('这次还在第 ' + (at + 1) + ' 位', 'still number ' + (at + 1))
      return '<li><b>' + lessonName(k) + '</b><span>' + text + '</span></li>'
    })
    const fresh = now.filter((k) => !previous.areas.includes(k)).map((k) => '<li><b>' + lessonName(k) + '</b><span>' + T('这次新出现', 'new this time') + '</span></li>')
    moved =
      '<div class="block moved"><h3>' +
      T('和上一趟（' + previous.date + '）比', 'Since the last run (' + previous.date + ')') +
      '</h3><ul>' +
      rows.join('') +
      fresh.join('') +
      '</ul>' +
      button('open-record', T('打开上一趟', 'Open the last run'), 'text-link', 'back', idData(previous)) +
      '</div>'
  }
  const then =
    day.lesson && day.lesson !== now[0]
      ? '<p class="caption">' + T('保存时排第 1 的是“' + lessonName(day.lesson) + '”。', 'When saved, number 1 was “' + lessonName(day.lesson) + '”.') + '</p>'
      : ''
  return lessonHTML(view.report, view.lesson, {}) + then + moved
}
function richDay(record, days) {
  const day = record.day,
    has = !!record.video
  const view = savedView(record)
  return (
    '<div class="page-head"><div>' +
    button('season', T('所有记录', 'All runs'), 'text-link', 'back') +
    '<h1>' +
    day.date +
    '</h1></div><div class="inline">' +
    button('retest', T('再拍一趟复测', 'Review another run'), 'btn primary', 'repeat', idData(day)) +
    '</div></div>' +
    '<div class="work report-work"><section class="viewer"><div id="player-here">' +
    playerHTML({ measured: true }) +
    '<div id="watching" hidden role="status"></div></div>' +
    (has
      ? ''
      : '<p class="caption">' +
        T('这条记录没有保存视频，这里放的是当时读到的骨架。', 'No video was saved with this run, so this shows the skeleton that was read.') +
        ' ' +
        button('relink', T('选回原视频', 'Locate the original'), 'text-link', 'film') +
        '</p>') +
    '</section><section class="pane">' +
    tabsHTML(view, {
      lesson: '<section class="lesson" id="lesson" aria-labelledby="lesson-title"></section>' + drillShelf(),
      turns:
        '<div id="turn-rows"></div><details class="fold"><summary>' +
        T('这条记录', 'This record') +
        '</summary><p>' +
        profileLine(day) +
        '</p><p class="caption">' +
        conditions(day) +
        '</p>' +
        coverageHTML(record.report, T) +
        stillGallery(record) +
        '<div class="between">' +
        button('remove', T('删除这条记录', 'Delete run'), 'text-link danger', 'trash', idData(day)) +
        '</div></details>',
      angles: '',
      compare: ''
    }) +
    '</section></div>'
  )
}

export function dayPage(record, days) {
  if (savedView(record)) return richDay(record, days)
  const day = record.day,
    a = savedAdvice(day, days)
  const has = !!record.video
  return (
    '<div class="page-head"><div>' +
    button('season', T('所有记录', 'All runs'), 'text-link', 'back') +
    '<h1>' +
    day.date +
    '</h1></div>' +
    '<div class="inline">' +
    button('retest', T('再拍一趟复测', 'Review another run'), 'btn primary', 'repeat', idData(day)) +
    '</div></div>' +
    coverageHTML(record.report, T) +
    (!record.report && day.readings && !day.peaks && !day.centers
      ? '<div class="block"><b>' +
        T('这趟还没有详细角度', 'Add angles to this run') +
        '</b><p>' +
        T(
          '选回同一份原片，再跑一次本机分析。确认跟对人后，点“补回角度”即可保留原来的记录。',
          'Reanalyse the same original. Confirm tracking and choose Add angles to keep the old record.'
        ) +
        '</p>' +
        button(
          has ? 'reanalyze' : 'link-angles',
          has
            ? T('用原片重新分析', 'Reanalyse original')
            : T('选择原片补回角度', 'Choose original for angles'),
          'btn',
          'film'
        ) +
        '</div>'
      : '') +
    '<div class="work saved-work"><div class="viewer">' +
    (has
      ? '<div id="player-here">' + playerHTML({}) + '<div id="watching" hidden role="status"></div></div>'
      : '') +
    stillGallery(record) +
    (!has
      ? '<div class="block reattach"><h2>' +
        T('回到原片', 'Replay the original') +
        '</h2><p>' +
        T(
          '选择同一份原始视频即可跳到每一弯。临时打开，不另保存。',
          'Choose the same original file to jump to each turn. It opens temporarily.'
        ) +
        '</p>' +
        button('relink', T('重新选择原片', 'Locate original clip'), 'btn', 'film') +
        '</div>'
      : '') +
    (day.turns.length
      ? '<div class="block"><h2>' +
        T('已计时的弯', 'Timed turns') +
        '</h2><ol class="saved-turns">' +
        day.turns
          .map(
            (t) =>
              '<li><span><b>' +
              T('第 ' + t.number + ' 弯', 'Turn ' + t.number) +
              ' · ' +
              sideName(t.side) +
              '</b><small>' +
              stampTime(t.start) +
              ' – ' +
              stampTime(t.end) +
              (t.reviewed ? T(' · 手动计入', ' · Reviewed') : '') +
              '</small></span><b>' +
              sec(t.end - t.start) +
              '</b>' +
              (has
                ? button('turn', T('回放', 'Replay'), 'btn small', 'play', 'data-n="' + t.number + '"')
                : '') +
              '</li>'
          )
          .join('') +
        '</ol></div>'
      : '') +
    '</div>' +
    '<div class="outcome"><section class="panel overview"><h2>' +
    profileLine(day) +
    '</h2><p class="caption">' +
    conditions(day) +
    '</p><p>' +
    observation(day, a.now) +
    '</p>' +
    numbers(day, a.now) +
    (day.feet
      ? '<p class="caption">' +
        T('较窄和较宽的两个时刻', 'Narrower and wider moments') +
        '　' +
        [day.feet.narrow, day.feet.wide]
          .map((v) =>
            has
              ? button('moment', stampTime(v.time), 'text-link', null, 'data-t="' + v.time + '"')
              : stampTime(v.time)
          )
          .join(' · ') +
        '</p>'
      : '') +
    (a.state && !a.matched ? '<p class="caption">' + explain(a.state) + '</p>' : '') +
    '</section>' +
    compared(day, a, has) +
    (pairedMoments(a.previous, day).length
      ? button('run-pair', T('并排看两趟', 'Compare the two runs'), 'btn wide', 'compare')
      : '') +
    (a.previous && a.matched
      ? '<p class="caption">' +
        T('上次', 'Last drill') +
        ' · ' +
        cueTitle(day.oldCue) +
        ' · ' +
        label('attempt', day.attempt) +
        '　' +
        button('open-record', T('上次记录', 'Earlier run'), 'text-link', 'back', idData(a.previous)) +
        '</p>'
      : '') +
    (a.follow
      ? button('open-record', T('回看上次练习', 'See prior drill'), 'text-link', 'back', idData(a.previous))
      : '') +
    practicePath(day, days) +
    '<div class="between">' +
    button('card', T('下载练习卡', 'Download drill card'), 'text-link', 'download') +
    button('remove', T('删除这条记录', 'Delete run'), 'text-link danger', 'trash', idData(day)) +
    '</div></div></div>'
  )
}
