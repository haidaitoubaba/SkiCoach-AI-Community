import { T, icon, stampTime, sideName } from './ui.js'
import { channels, timeOf, asPercent } from './kinematics.js'
import { center } from './math.js'
import { LINKS } from './pose.js'
import { position } from './motion.js'
import { paintAngles } from './angle-labels.js'
import { PausedImages, frameAt } from './paused.js'
import { newVideo, loadVideo, seek, releaseVideo } from './media.js'

export const names = () => ({
  hipHeight: T('相对髋高', 'Hip height'),
  reachRatio: T('髋踝直距比', 'Hip–ankle reach'),
  hipLine: T('髋线倾斜', 'Hip line'),
  rollDifference: T('肩髋倾角差', 'Shoulder − hip'),
  convergence: T('小腿内收角', 'Shin convergence'),
  ankleSpan: T('踝间距比', 'Ankle spacing'),
  kneeSpan: T('膝间距比', 'Knee spacing'),
  outerShin: T('外小腿倾斜', 'Outside shin'),
  innerShin: T('内小腿倾斜', 'Inside shin'),
  shinMean: T('双小腿均倾角', 'Mean shin tilt'),
  innerKnee: T('内膝夹角', 'Inside knee'),
  outerKnee: T('外膝夹角', 'Outside knee'),
  kneeDifference: T('外膝减内膝', 'Outer − inner knee'),
  innerHip: T('内髋夹角', 'Inside hip'),
  outerHip: T('外髋夹角', 'Outside hip'),
  wristDrop: T('内手相对下落', 'Inside wrist drop'),
  body: T('整体倾斜', 'Whole body'),
  trunk: T('躯干倾斜', 'Trunk'),
  lower: T('下身倾斜', 'Lower body'),
  shoulder: T('肩线倾斜', 'Shoulder line'),
  break: T('下身减躯干', 'Lower − trunk'),
  kneeL: T('左膝夹角', 'L knee opening'),
  kneeR: T('右膝夹角', 'R knee opening'),
  hipL: T('左髋夹角', 'L hip opening'),
  hipR: T('右髋夹角', 'R hip opening'),
  shinL: T('左小腿倾斜', 'L shin tilt'),
  shinR: T('右小腿倾斜', 'R shin tilt'),
  inwardL: T('左小腿向内', 'L shin inward'),
  inwardR: T('右小腿向内', 'R shin inward'),
  lengthGap: T('伸展差 · 左减右', 'Leg reach · L − R'),
  outsideGap: T('推测外腿减内腿', 'Assumed outside − inside')
})
export const phaseNames = (byHand = false) =>
  byHand
    ? T(['起点', '前段', '时间中点', '后段', '终点前'], ['Start', 'Early', 'Middle', 'Late', 'End'])
    : T(['换向', '入弯', '倾斜峰值', '出弯', '近释放'], ['Change', 'Entry', 'Peak', 'Finish', 'Late'])
export const turnName = (t) => T('第 ' + t.number + ' 弯', 'Turn ' + t.number) + ' · ' + sideName(t.side)
export function value(num, key = 'body', signed = false) {
  return Number.isFinite(num)
    ? (signed && num > 0 ? '+' : '') + num.toFixed(1) + (asPercent(key) ? '%' : '°')
    : '—'
}
// Keep the stored channel order and CSV keys independent of the menu order.
const purposes = [
  ['rollDifference break', '上下身分离', 'Upper/lower separation',
    '看转弯时上身和下身的倾斜变化是否一致。', 'Compare upper and lower body tilt through the turn.'],
  ['convergence ankleSpan kneeSpan inwardL inwardR', '双板协调', 'Ski coordination',
    '看膝盖和靴子是否一起靠拢或分开。', 'Watch whether the knees and boots move closer together or apart.'],
  ['outsideGap outerKnee outerHip', '外腿支撑', 'Outside support',
    '看推测的外腿怎样伸屈。仅凭画面无法判断承重。', 'Watch the inferred outside leg bend and extend. Video cannot measure pressure.'],
  ['shinMean outerShin innerShin shinL shinR', '立刃与换刃', 'Edging',
    '看小腿何时向另一侧倾斜。小腿倾角不能直接测出板刃角。', 'Watch the shins change direction. Shin tilt does not measure edge angle.'],
  ['body lower', '转弯倾斜', 'Turn lean',
    '看身体相对双靴向哪边倾斜，比较左右弯的变化。', 'Compare how the body leans over the boots in each direction.'],
  ['trunk shoulder hipLine wristDrop', '上身稳定', 'Upper body control',
    '比较同一阶段的姿态，留意上身是否突然歪向一侧。', 'Compare the same phase and look for a sudden tip to one side.'],
  ['kneeL kneeR hipL hipR', '屈伸幅度', 'Flexion',
    '看关节何时弯曲或伸展。画面夹角越接近 180°，看起来越直。', 'Watch when the joint bends or extends. Closer to 180° looks straighter.'],
  ['hipHeight reachRatio', '屈伸节奏', 'Flexion timing',
    '对照入弯和出弯，观察髋部离双靴的距离怎样变化。', 'Compare hip distance from the boots at entry and finish.'],
  ['lengthGap kneeDifference', '双腿配合', 'Leg coordination',
    '看两腿的伸屈差怎样随换向变化。', 'Watch how the difference between the legs changes at transition.'],
  ['innerKnee innerHip', '内腿收屈', 'Inside flexion',
    '看推测的内腿何时弯曲，为转弯留出空间。', 'Watch when the inferred inside leg bends to make room in the turn.']
]
const purposeByKey = new Map(purposes.flatMap(([keys,...info]) => keys.split(' ').map(k=>[k,info])))
const special = {
  rollDifference: ['肩线倾角减髋线倾角。看肩和髋是否一起倾斜，无法据此判断身体旋转。','Shoulder tilt minus hip tilt. Watch how the lines differ. This does not measure rotation.'],
  convergence: ['正值表示两膝比双踝更靠拢。对照弯中和换向，看两条小腿是否同步。','Positive means the shins converge toward the knees. Compare mid-turn with transition.'],
  ankleSpan: ['看双靴间距何时变宽或变窄。用投影腿长作参照，和膝间距比一起看。','Watch when the boots widen or narrow. Compare with knee spacing, both relative to projected leg length.'],
  kneeSpan: ['看双膝间距是否随双靴一起变化。数值按投影腿长折算。','Check whether the knees follow the boots. Spacing is relative to projected leg length.'],
  outsideGap: ['正值表示推测的外腿比内腿伸得更长。不能据此判断哪只脚承重。','Positive means the inferred outside leg reaches farther. This does not show which foot bears weight.'],
  shinMean: ['看两条小腿平均向弯内倾斜多少。不能直接读出板刃角或准确换刃时刻。','Watch average inward shin tilt. This does not show the actual edge angle or exact edge change.'],
  break: ['下身倾角减躯干倾角。比较入弯和弯中，看两段身体如何分别倾斜。','Lower body minus trunk tilt. Compare entry and mid-turn to see how the two segments move.']
}
export function metricTitle(k) {
  const [zh,en] = purposeByKey.get(k)
  const short = k === 'outsideGap' ? T('伸展差','Reach gap') : k === 'shinMean' ? T('小腿均倾角','Mean shin tilt') : names()[k]
  return T(zh,en) + ' · ' + short
}
export function metricHint(k) {
  const [, ,zh,en] = purposeByKey.get(k)
  const hint = special[k] || [zh,en]
  return `<strong>${metricTitle(k)}</strong>${T(hint[0],hint[1])}`
}
const featured = ['body','rollDifference','convergence','ankleSpan','kneeSpan','outsideGap','shinMean']
export const selectMetric = (key) =>
  [...featured, ...channels.filter(k=>!featured.includes(k))]
    .map(k => `<option value="${k}" ${k===key ? 'selected' : ''}>${metricTitle(k)}</option>`).join('')
export const field = (label, inside) => `<label class="lab-field"><span>${label}</span>${inside}</label>`
export const action = (id, title, symbol = '', cls = 'btn small', extra = '') =>
  `<button type="button" data-lab="${id}" class="${cls}" ${extra}>${icon(symbol, 17)}${title}</button>`
export const timeBtn = (t, text = stampTime(t)) =>
  action('seek', text, 'play', 'text-link', 'data-time="' + t + '"')
export const saveBlob = (blob, file) => {
  if (!blob) return
  const url = URL.createObjectURL(blob),
    a = document.createElement('a')
  a.href = url
  a.download = file
  document.body.append(a)
  a.click()
  a.remove()
  setTimeout(() => URL.revokeObjectURL(url), 60000)
}
export const glossary =
  () => `<details class="lab-gloss"><summary>${T('读懂正负号、夹角和空白', 'Signs, joint openings and missing values')}</summary>
<ul><li>${T('左右按画面里的雪靴排列，和滑雪者自身左右可能相反。整体取双肩到双踝，躯干取肩到髋，下身取髋到踝，小腿取膝到踝。各线相对画面竖直，上端偏右为正。肩线向右下斜为正。', 'Sides follow the boots on screen. Body connects shoulders to ankles, trunk to hips, lower body from hips to ankles, shins from knees to ankles. Positive means the top tilts right of vertical. Shoulder slope is positive down to the right.')}</li>
<li>${T('髋夹角取肩、髋、膝三点。膝夹角取髋、膝、踝三点。画面上拉直约为 180°。正背面会压缩屈伸，无法据此判断真实关节屈曲或前后平衡。', 'Hip uses shoulder–hip–knee. Knee uses hip–knee–ankle. Straight in the picture is 180°. Front and rear views hide depth. These projections cannot measure true flexion or fore–aft balance.')}</li>
<li>${T('小腿向内为正，指膝比同侧脚踝靠近两脚之间。伸展差为两侧髋踝直线长度之差除以两侧均值。假设整体倾斜反侧是外腿，仅在指定平行弯或高手、倾斜达到 10° 且下身同向时列出。', 'Inward is positive when the knee leans toward the other boot. Reach difference divides projected hip–ankle length difference by the mean. The assumed outer leg is opposite body tilt, only for an explicit parallel or expert focus at ≥10° with matching lower-body direction.')}</li>
<li>${T('髋高取髋踝中点的竖直距离，直距比取两中点的直线距离，两者都除以大腿加小腿的平均投影长度。踝、膝间距按垂直于双小腿平均方向量取，也按腿长折算。', 'Hip height uses vertical separation of hip and ankle midpoints. Reach uses direct distance. Spacing is measured perpendicular to the mean shin axis. All use projected thigh plus shin length as the scale.')}</li>
<li>${T('小腿内收角为左小腿减右小腿。内外小腿以向弯内为正。肩髋倾角差为肩线减髋线，只反映画面侧倾。内手比外手低为正，以肩踝连线长度为基准。内外关系都是推测。', 'Convergence is left minus right shin. Inside and outside shin tilts are positive toward the turn. Shoulder minus hip line measures projected roll. Inside wrist drop is relative to shoulder–ankle length. Inside and outside are inferred.')}</li>
<li>${T('只看变化和重复性。画面倾斜、遮挡、透视和识别误差都会改变读数。— 表示证据不够或不适用。没有统一的理想角度，也不能测出立刃角、压力或真实受力。', 'Look for repetition. Camera roll, occlusion, perspective and tracking affect readings. A dash means unavailable or inapplicable. There is no universal target and no measurement of ski edge angle, pressure or load.')}</li></ul></details>`
export const phasesNote = (byHand = false) =>
  byHand
    ? T(
        '手动计时按你标记的两次换向均分时间，中点不能当作倾斜峰值。',
        'Hand-timed turns divide the marked interval evenly. The midpoint is not a tilt peak.'
      )
    : T(
        '五个位置按时间划分，峰值取平滑后整体倾斜的极值。它们是回放定位点，不能确定真正换刃或卸力时刻。',
        'Five time landmarks use the peak of smoothed body tilt. They locate frames, not actual edge change or release of pressure.'
      )
export const gapText = (v, row) => {
  if (row?.reason) return T('这一帧未可靠跟到人，保留空白。', 'Tracking was lost. No values filled in.')
  return (
    {
      small: T('人物较小，部分关节无法量取。', 'Skier is too small for some readings.'),
      weak: T('关键点不够清楚。', 'Key points are uncertain.'),
      overlap: T('两脚在画面里太近，无法可靠区分左右。', 'Boots are too close to separate sides.'),
      partial: T('部分关节重叠、被遮挡或在画面外。', 'Some joints overlap, are obscured or are out of frame.')
    }[v?.why] || ''
  )
}
export const noPhoto = () =>
  T('骨架回放 · 重新选择原片可看视频', 'Pose replay · Relink the original for video')
const line = (ctx, a, b, color, w, dashed = false) => {
  ctx.strokeStyle = color
  ctx.lineWidth = w
  ctx.setLineDash(dashed ? [9, 7] : [])
  ctx.beginPath()
  ctx.moveTo(...a)
  ctx.lineTo(...b)
  ctx.stroke()
  ctx.setLineDash([])
}
function bones(ctx, p, color, alpha = 1, ghost = false, natural = false) {
  ctx.save()
  ctx.globalAlpha = alpha
  ctx.lineCap = 'round'
  for (const [i, j] of LINKS)
    if (p[i][2] >= 0.55 && p[j][2] >= 0.55) {
      line(ctx, p[i], p[j], natural?'#0b2938aa':'#062936', natural?8.2:8, ghost)
      line(ctx, p[i], p[j], natural?(j>8?'#ffc765':'#4dfbd9'):color, natural?4.8:4, ghost)
    }
  for (const [x, y, v] of natural ? p : p.slice(1)) {
    if (v < 0.55) continue
    ctx.fillStyle = natural?'white':color
    ctx.strokeStyle = natural?'#0b293850':'#102f36'
    ctx.lineWidth = 2
    ctx.beginPath()
    ctx.arc(x, y, natural?6:5, 0, Math.PI * 2)
    ctx.fill()
    ctx.stroke()
  }
  ctx.restore()
}
function highlight(ctx, p, k) {
  const l = p[11][0] < p[12][0] ? 0 : 1
  const inside = p[1][0] + p[2][0] > p[11][0] + p[12][0] ? 1 - l : l
  const n = k.startsWith('inner') ? inside : k.startsWith('outer') ? 1 - inside : k.endsWith('L') ? l : 1 - l
  const a = center(p[1], p[2]),
    b = center(p[7], p[8]),
    c = center(p[11], p[12])
  const legs = [p[7 + n], p[9 + n], p[11 + n]]
  const routes =
    k === 'hipLine'
      ? [[p[7], p[8]]]
      : k === 'hipHeight'
        ? [[b, [b[0], c[1]]]]
        : k === 'rollDifference'
          ? [
              [p[1], p[2]],
              [p[7], p[8]]
            ]
          : k === 'ankleSpan'
            ? [[p[11], p[12]]]
            : k === 'kneeSpan'
              ? [[p[9], p[10]]]
              : k === 'kneeDifference'
                ? [
                    [p[7], p[9], p[11]],
                    [p[8], p[10], p[12]]
                  ]
                : k === 'wristDrop'
                  ? [[p[5], p[6]]]
                  : k === 'convergence' || k === 'shinMean'
                    ? [
                        [p[9], p[11]],
                        [p[10], p[12]]
                      ]
                    : k.startsWith('hip') || k.endsWith('Hip')
                      ? [[p[1 + n], ...legs.slice(0, 2)]]
                      : k.startsWith('knee') || k.endsWith('Knee')
                        ? [legs]
                        : /^(shin|inward)/.test(k) || k.endsWith('Shin')
                          ? [legs.slice(1)]
                          : k.endsWith('Gap')
                            ? [
                                [p[7], p[11]],
                                [p[8], p[12]]
                              ]
                            : k === 'shoulder'
                              ? [[p[1], p[2]]]
                              : k === 'lower' || k === 'reachRatio'
                                ? [[b, c]]
                                : k === 'trunk'
                                  ? [[a, b]]
                                  : k === 'break'
                                    ? [[a, b, c]]
                                    : [[a, c]]
  for (const points of routes) {
    for (let j = 1; j < points.length; j++) {
      line(ctx, points[j - 1], points[j], '#fff', 10)
      line(ctx, points[j - 1], points[j], '#ce4115', 6)
    }
    for (const p of points) {
      ctx.fillStyle = '#f55721'
      ctx.strokeStyle = '#fff'
      ctx.lineWidth = 3
      ctx.beginPath()
      ctx.arc(p[0], p[1], 7, 0, Math.PI * 2)
      ctx.fill()
      ctx.stroke()
    }
  }
}
// Fit the same world rectangle along both axes. Registered poses use an
// ankle origin and a single scale, never rotation or nonuniform warping.
export function poseCanvas(canvas, report, row, image, opts = {}) {
  const w = report.width,
    h = report.height,
    cw = canvas.width,
    ch = canvas.height
  const ctx = canvas.getContext('2d')
  ctx.save()
  ctx.fillStyle = '#102f36'
  ctx.fillRect(0, 0, cw, ch)
  const pos = row?.p ? position(row.p, w, h) : null
  const focus = opts.full ? null : opts.camera === undefined ? pos : opts.camera
  const strength = focus ? (focus.strength ?? 1) : 0
  const fit = Math.min(cw / w, ch / h)
  const close = focus ? Math.min(ch / (focus.size * 1.95), cw / (focus.size * 1.75)) * (opts.zoom ?? 1) : fit
  const scale = fit + (close - fit) * strength
  const [x, y] = focus ? focus.origin : [w / 2, h / 2]
  const dx = cw / 2 - scale * (w / 2 + (x - w / 2) * strength),
    dy = ch * (0.5 + 0.05 * strength) - scale * (h / 2 + (y - h / 2) * strength)
  if (opts.mirror) { ctx.translate(cw,0);ctx.scale(-1,1) }
  if (image) ctx.drawImage(image, dx, dy, w * scale, h * scale)
  const point = ([x, y, v = 1]) => [dx + scale * x, dy + scale * y, v]
  if(pos && opts.locate)opts.locate(row.p.slice(11,13).map(([x,y,v])=>point([x*w,y*h,v])),scale*pos.size)
  if (pos && (opts.skeleton !== false || opts.metric || opts.ghost || opts.external)) {
    const p = row.p.map(([x, y, v]) => point([x * w, y * h, v]))
    if(opts.skeleton !== false) bones(ctx, p, '#58f4df',1,false,opts.natural)
    if(opts.external)bones(ctx,opts.external.map(([x,y,v])=>point([x*w,y*h,v])),'#c58aff',.9,true)
    const top = point(pos.top),
      boots = point(pos.boots)
    if (!opts.natural && opts.skeleton !== false && [1, 2, 11, 12].every((i) => p[i][2] >= 0.55)) {
      line(ctx, boots, [boots[0], top[1] - 24], '#fff', 3, true)
      if (!opts.metric || opts.metric === 'body') {
        line(ctx, top, boots, '#fff', 8)
        line(ctx, top, boots, '#f05b23', 5)
      }
    }
    if (opts.metric && opts.measurable && (!opts.natural || opts.metric!=='body')) {
      highlight(ctx,p,opts.metric)
      if(opts.compare && ['shinMean','innerShin','outerShin','convergence','outsideGap'].includes(opts.metric)){
        const inside = (top[0]>boots[0]) === (p[11][0]<p[12][0]) ? 1 : 0
        for(const k of [0,1]) {
          const from=p[11+k],to=p[opts.metric==='outsideGap'?7+k:9+k]
          const color=k===inside?'#4ff5ea':'#ffcf4c'
          line(ctx,from,to,color,7)
          if(opts.metric!=='outsideGap'){
            line(ctx,from,[from[0],from[1]-135],'white',3,true)
            const end=Math.atan2(to[1]-from[1],to[0]-from[0])
            ctx.beginPath();ctx.arc(from[0],from[1],52,-Math.PI/2,end,end < -Math.PI/2)
            ctx.strokeStyle=color;ctx.lineWidth=5;ctx.stroke()
          }
        }
      }
    }
    if (opts.ghost?.row?.p) {
      const { row: r, report: d, zoom = 1, x = 0, y = 0, opacity = 0.8 } = opts.ghost
      const ref = position(r.p, d.width, d.height)
      const fit = opts.ghost
      const z = (fit.ratio || pos.size / ref.size) * zoom
      const pivot = (points,w,h) => {
        const hip = center(points[7],points[8])
        return [hip[0]*w,hip[1]*h]
      }
      const anchor = fit.hip ? pivot(row.p,w,h) : pos.boots
      const origin = fit.hip ? pivot(r.p,d.width,d.height) : ref.boots
      const overlay = r.p.map(([a,b,v]) => point([
        anchor[0] + (a*d.width-origin[0])*z*(fit.flip?-1:1) + x*pos.size/100,
        anchor[1] + (b*d.height-origin[1])*z + y*pos.size/100,v]))
      if(fit.visible !== false) bones(ctx,overlay,'#ffda57',opacity,true)
      for(const k of [1,7,9,11]) {
        if(fit.offsets) for(const n of [k,k+1]){
          const m=fit.flip?(n===k?k+1:k):n
          if(p[n][2]>=.55 && overlay[m][2]>=.55)line(ctx,p[n],overlay[m],'#ff658a',4,true)
        }
        if(fit.directions && [k,k+1].every(n=>p[n][2]>=.55 && overlay[n][2]>=.55)){
          const mid=center(p[k],p[k+1])
          const angle=Math.atan2(overlay[k+1][1]-overlay[k][1],overlay[k+1][0]-overlay[k][0])
          const ends=[-1,1].map(sign=>[mid[0]+sign*90*Math.cos(angle),mid[1]+sign*90*Math.sin(angle)])
          line(ctx,...ends,'#ffda57',5,true)
        }
      }
    }
  }
  if(opts.axis)line(ctx,...opts.axis,'#ffcb38',6)
  if (opts.mirror) { ctx.scale(-1,1);ctx.translate(-cw,0) }
  if (!row?.p && !image && !report.demo) {
    ctx.fillStyle = '#fff'
    ctx.textAlign = 'center'
    ctx.font = '26px sans-serif'
    ctx.fillText(T('此处没有读数', 'No reading'), cw / 2, ch / 2)
  }
  if (opts.angles) {
    const pts = row?.p?.map(([x, y, v]) => point([x * w, y * h, v]))
    paintAngles(ctx, pts, opts.angles)
  }
  if (opts.line?.length) {
    for (const [x, y] of opts.line) {
      ctx.fillStyle = '#ffcf3b'
      ctx.beginPath()
      ctx.arc(x, y, 7, 0, Math.PI * 2)
      ctx.fill()
      ctx.strokeStyle = '#163342'
      ctx.lineWidth = 2
      ctx.stroke()
    }
    for (let i = 1; i < opts.line.length; i++) {
      line(ctx, opts.line[i - 1], opts.line[i], '#183340', 8)
      line(ctx, opts.line[i - 1], opts.line[i], '#ffcf3b', 5)
    }
  }
  if (opts.measurement) {
    ctx.font = 'bold 25px system-ui'
    ctx.fillStyle = '#102f36'
    ctx.fillRect(0, 0, cw, 47)
    ctx.fillStyle = '#ffda57'
    ctx.fillText(opts.measurement, 14, 32, cw - 28)
  }
  if (opts.stamp) {
    ctx.font = 'bold 22px system-ui'
    const label = opts.stamp
    ctx.fillStyle = 'rgba(5,30,37,.86)'
    ctx.fillRect(0, ch - 43, cw, 43)
    ctx.fillStyle = 'white'
    ctx.fillText(label, 14, ch - 14, cw - 28)
  }
  ctx.restore()
}

// One pending frame at a time. Never overlay a newly selected pose on the
// previous still. An independent decoder leaves the main player untouched.
export function makeViewer(source, canvas, caption, onState = () => {}) {
  const { report, file } = source
  let wanted = null,
    raw = null,
    options = {},
    revision = 0,
    video = null,
    url = null,
    load = null,
    waiting = false
  const abort = new AbortController()
  const draw = () => {
    if (!wanted || abort.signal.aborted) return
    if(!waiting || !canvas.dataset.ready) poseCanvas(canvas, report, options.displayRow || wanted, raw, options)
    canvas.dataset.ready = waiting ? 'waiting' : raw || report.demo ? 'frame' : 'pose'
    if (caption)
      caption.textContent = waiting
        ? T('正在定位画面…', 'Finding frame…')
        : !report.demo && !raw
          ? file
            ? T('仅显示骨架', 'Pose only')
            : noPhoto()
          : ''
    onState(canvas.dataset.ready)
  }
  const show = async (image) => {
    if (abort.signal.aborted || !wanted) return
    const request = revision
    if (image) raw = image.canvas
    else if (file) {
      try {
        if (!video) {
          video = newVideo()
          url = URL.createObjectURL(file)
          load = loadVideo(video, url, abort.signal)
        }
        await load
        if (request !== revision || abort.signal.aborted) return
        await seek(video, options.time ?? timeOf(wanted), abort.signal)
        if (request !== revision || abort.signal.aborted) return
        raw = video
      } catch {
        if (request !== revision) return
      }
    }
    if (request !== revision || abort.signal.aborted) return
    waiting = false
    draw()
  }
  const reader = file && !report.demo ? new PausedImages(file, source.info || report, show) : null
  return {
    async adjacent(direction) {
      if (!reader || waiting || options.time==null) return
      const n=revision, time=options.time
      const decoder=await reader.source
      if(!decoder || n!==revision)return
      const current=await frameAt(decoder,time,640)
      if(!current?.duration || n!==revision)return
      const target=direction<0 ? current.pts-.001 : current.pts+current.duration+.0001
      if(target<0)return
      const next=await frameAt(decoder,target,640)
      if(n===revision && next && (next.pts-current.pts)*direction>.00001)return next.pts
    },
    live(row,image,opts) {
      options=opts
      revision++
      reader?.skip()
      wanted=null
      raw=null
      waiting=false
      poseCanvas(canvas,report,row,image,opts)
      canvas.dataset.ready=image||report.demo?'frame':'pose'
      if(caption) caption.textContent=image||report.demo?'':noPhoto()
      if(canvas.dataset.wasWaiting){delete canvas.dataset.wasWaiting;onState(canvas.dataset.ready)}
    },
    set(row, opts = {}) {
      const same=opts.time===options.time
      options = opts
      if (row === wanted && same) {
        draw()
        return
      }
      revision++
      wanted = row
      raw = null
      waiting = !!reader
      if(waiting)canvas.dataset.wasWaiting='1'
      draw()
      reader?.select(opts.time ?? timeOf(row))
    },
    close() {
      revision++
      abort.abort()
      reader?.close()
      if (video) releaseVideo(video)
      if (url) URL.revokeObjectURL(url)
    }
  }
}
