import { T, label, helpButton } from './ui.js'
import { choices } from './coaching.js'

export function correctionTitle(s) {
  return s.profile.view === 'unknown'
    ? T('补充拍摄方向（可选）', 'Add camera view (optional)')
    : T('修改方向、弯型或练习', 'Correct view, turns or focus')
}

export function runOptions(s, review = false) {
  const input = review ? s.inputs : s.profile
  const titles = {
    view: T('拍摄方向', 'Camera view'),
    line: T('弯型', 'Turn size'),
    level: T('想练的滑法', 'Practice focus')
  }
  const rows = Object.keys(titles).map(key => {
    const items = choices[key].filter(k => !review || k !== 'other')
    if (review && key !== 'level') items.push('unclear')
    const options = items.map(k => {
      let name = label(key, k)
      if (k === 'unknown') name = T('自动判断', 'Automatic')
      if (k === 'unclear') name = key === 'view'
        ? T('侧面、混合或不确定', 'Side, mixed or unsure')
        : T('不确定', 'Unsure')
      return '<option value="' + k + '"' + (input[key] === k ? ' selected' : '') + '>' + name + '</option>'
    }).join('')
    return '<label class="field"><span>' + titles[key] + '</span><select data-field="' + key + '">' + options + '</select></label>'
  }).join('')
  const title = review
    ? correctionTitle(s)
    : T('调整分析设置（可选）', 'Analysis settings (optional)')
  const hint = review
    ? T('方向参考肩和髋的位置，弯型按节奏估计。镜像或变速可能影响判断。修改后立即更新，无需再分析。', 'View uses shoulder and hip positions. Turn size is estimated from rhythm. Mirroring or speed changes can mislead. Edits apply instantly.')
    : T('留在自动模式即可。想练某个动作时，再指定滑法。', 'Leave these on automatic, or pick a specific practice focus.')
  return '<details class="run-options' + (review ? ' review-options' : '') + '"><summary>' + title + '</summary><p class="caption">' +
    hint + '</p>' + rows + helpButton('profile', T('怎么选', 'How to choose')) + '</details>'
}

export function runSummary(s) {
  return ['view', 'line', 'level'].filter(k => s.profile[k] !== 'general').map(key => {
    const v = s.profile[key]
    const name = key === 'view' && v !== 'unknown' ? label(key, v).split(' · ')[0] : label(key, v)
    return name + (s.profile.estimated?.includes(key) ? T('（估计）', ' (est.)') : '')
  }).join(' · ') +
    (s.report?.stats?.recovered?T(' · 已重新找人，请核对是否跟对了人',' · Reacquired subject. Check the skier.'):'') +
    (s.report?.requestedFps>s.report?.fps?T(' · 已按原片或设备限制降至 ',' · Limited by source or device to ')+s.report.fps+T(' 帧/秒',' fps'):'')
}
