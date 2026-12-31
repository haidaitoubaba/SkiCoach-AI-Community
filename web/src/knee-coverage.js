import { study } from './kinematics.js'
import { edges } from './pair-analysis.js'

// Count scheduled samples, including gaps, before turn selection or view filtering.
const both = f => Number.isFinite(f?.kneeL) && Number.isFinite(f?.kneeR)
export function kneeCoverage(frames, turn) {
  const rows = turn ? frames.slice(turn.a, turn.b) : frames
  const total = rows.length
  if (!total) return null
  const count = rows.filter(both).length
  const percent = Math.floor(100 * count / total)
  const band = percent >= 90 ? 'full' : percent >= 75 ? 'normal' : percent >= 50 ? 'partial' : 'limited'
  const gaps = []
  if (turn) {
    const e = edges(turn)
    for (let i = 0; i < 5; i++) {
      const block = frames.slice(e[i], e[i+1])
      const n = block.filter(both).length
      if (n < 2 || n < block.length * .6 || (i === 2 && !both(frames[turn.peak]))) gaps.push(i)
    }
  }
  return { count, total, percent, band, gaps }
}

export function coverageText(c, T, compact = false) {
  if (!c) return ''
  const title = T('双膝可测率', 'Both knees measurable')
  const label = {
    full: T('覆盖充分', 'High coverage'),
    normal: T('覆盖良好', 'Good coverage'),
    partial: T('局部分析', 'Partial analysis'),
    limited: T('优先看回放', 'Review video first')
  }[c.band]
  const phase = T(['转换','入弯','弯中','收弯','释放'], ['switch','entry','middle','finish','release'])
  const missing = c.gaps.length ? T('读数不足或关键点缺失：','Limited or missing readings at ') + c.gaps.map(i=>phase[i]).join(T('、',', ')) : ''
  const summary = title + ' ' + c.percent + '% · ' + label + ' (' + c.count + '/' + c.total + ')'
  if (compact) return summary + (missing ? ' · ' + missing : '')
  const tip = {
    full: T('可逐弯查看。判断动作前，先核对关键阶段是否清楚。','Review each turn. Check that key phases are visible before judging technique.'),
    normal: T('可正常分析。回放时跳过没有双膝读数的时点。','Review as usual. Skip gaps when comparing knees.'),
    partial: T('只比较两膝都看得清的片段，别推断整趟动作。','Compare only clear sections. Avoid drawing conclusions about the whole run.'),
    limited: T('保留可见读数。下次靠近些拍，让髋、膝和雪靴持续入镜。','Available readings are kept. Film closer with hips, knees and boots in view.')
  }[c.band]
  return '<div class="block knee-coverage" data-coverage="'+c.band+'"><b>'+summary+'</b><p>'+tip+'</p><small>'+
    T('按全部采样点统计。覆盖率不代表角度准确度或滑行水平。','Based on all samples. Coverage measures neither accuracy nor skill.')+'</small></div>'
}
export function coverageHTML(report, T) {
  if (!report?.records?.length || !report.width || !report.height) return ''
  return coverageText(kneeCoverage(study(report).frames), T)
}
