import { T, h, button, icon, stampTime } from './ui.js'
import { midline } from './motion.js'
import { lessonKeys } from './lesson-keys.js'

const stages = () => ({
  wedge: T('犁式转弯', 'Snowplow turns'),
  bridge: T('从犁式走向平行', 'Snowplow to parallel'),
  basic: T('基础平行', 'Basic parallel'),
  parallel: T('平行转弯', 'Parallel turns')
})
const skills = () => ({
  balance: T('平衡', 'Balance'),
  edging: T('立刃', 'Edging'),
  pressure: T('压力控制', 'Pressure control'),
  timing: T('时机与协调', 'Timing and coordination'),
  rotary: T('转动', 'Pivoting')
})

// Each lesson: what was seen, the one change, a drill and how to tell it worked.
function copy(lesson) {
  const n = lesson.numbers
  const all = {
    match: {
      skill: 'balance',
      title: T('让内侧脚轻一点', 'Lighten the inside foot'),
      seen: T(
        `这一趟有 ${n.opens} 次，两脚先撑开成犁式再转过去，最宽时大约是最窄时的 ${n.times} 倍。圆点就是这几次，点一下回看。`,
        `${n.opens} times in this run the feet opened into a wide snowplow before the turn, about ${n.times} times wider than the narrowest stance. The dots mark them. Tap one to replay.`
      ),
      why: T(
        '两脚撑开时，内侧那块板在帮你刹车。体重一直分在两只脚上，内侧板就收不回来，弯和弯之间也接不顺。',
        'With the feet pushed apart the inside ski is braking. While weight stays on both feet that ski cannot come back alongside, so the turns do not link.'
      ),
      drill: T('点内侧板尾', 'Tap the inside tail'),
      cue: T('过了最陡那一下，点、点', 'Past the steepest point: tap, tap'),
      where: T('绿道，慢速', 'Green run, slow'),
      dose: T('3 趟，每趟 6 到 8 个弯', '3 runs of 6 to 8 turns'),
      steps: [
        T('用比平时小一点的犁式起弯。', 'Start the turn in a smaller snowplow than usual.'),
        T('板头朝下最陡的那一下过了以后，把内侧板的板尾轻轻抬起点两下，板头留在雪上。', 'Once the skis have passed the steepest point, lift the tail of the inside ski and tap it twice. Keep its tip on the snow.'),
        T('点完把内侧板放回外侧板旁边，一起滑向下一个弯。', 'Set it down beside the outside ski and glide to the next turn.')
      ],
      done: T('6 个弯里有 4 个点得起来，身体不晃。点得起来，说明体重已经在外侧脚上。', 'Four turns out of six with a clean tap and no wobble. If the tail lifts, your weight is on the outside foot.'),
      easier: T('点不起来就先不抬，只让内侧脚踩得轻一些，同时把犁式再收小一点。', 'If it will not lift, leave it down. Just press less on the inside foot and make the snowplow smaller.'),
      ask: {
        q: T('转弯时，哪只脚踩得更实？', 'Which foot feels heavier in the turn?'),
        options: [
          [T('外侧脚', 'Outside foot'), T('很好，照这个感觉点板尾，很快就能并过来。', 'Good. Keep that feeling while you tap and the ski will come alongside.')],
          [T('两只差不多', 'About the same'), T('先多练一步：每个弯里把外侧那只手按在外侧膝盖上，帮身体站到外侧脚。', 'Add one step first: in each turn rest the outside hand on the outside knee to bring your weight over that foot.')],
          [T('内侧脚或说不清', 'Inside, or not sure'), T('先在平地原地左右换脚踩，找到只站一只脚的感觉，再回雪道。', 'On the flat, step from one foot to the other until standing on one foot feels clear. Then go back to the slope.')]
        ]
      },
      demo: 0
    },
    smaller: {
      skill: 'rotary',
      title: T('把犁式收小一点', 'Make the snowplow smaller'),
      seen: T(`这一趟两脚几乎一直撑得很开，常见的脚距是身高参照的 ${n.usual}%。`, `The feet stayed wide for most of this run, around ${n.usual}% of the body reference.`),
      why: T('犁式开得大，刹得住，但两块板都在推雪，转起来费力，也滑不快。收小以后板子更容易转。', 'A big snowplow brakes well, but both skis push snow, so turning is hard work. A smaller one turns more easily.'),
      drill: T('大犁、小犁', 'Big plough, small plough'),
      cue: T('小犁转，大犁停', 'Small to turn, big to stop'),
      where: T('绿道，最缓的一段', 'The gentlest part of a green run'),
      dose: T('3 趟', '3 runs'),
      steps: [
        T('直滑时把犁式开大到能慢下来，再收小到快要平行，来回 4 次。', 'Going straight, open the snowplow until you slow down, then close it until the skis are nearly parallel. Repeat four times.'),
        T('用收小后的犁式做弯，只在想减速时才开大。', 'Turn in the small snowplow. Open it only when you want to slow down.'),
        T('每个弯结束时让两块板靠近一点再进下一个弯。', 'Let the skis come a little closer at the end of each turn before the next.')
      ],
      done: T('能用小犁式连续转 6 个弯，速度不越滑越快。', 'Six linked turns in the small snowplow without picking up speed.'),
      easier: T('觉得快就换更缓的坡，不要用开大犁式来硬撑。', 'If it feels fast, move to a gentler slope instead of forcing a big snowplow.'),
      demo: 6
    },
    together: {
      skill: 'edging',
      title: T('两只脚一起换边', 'Change edges with both feet together'),
      seen: T(
        `${n.turns} 个弯里有 ${n.opens} 个，换弯那一下两脚先撑开再并回来，脚距比弯中宽约 ${n.wider} 个百分点。圆点是最明显的几次。`,
        `In ${n.opens} of ${n.turns} turns the feet stepped apart at the change and closed again, about ${n.wider} points wider than mid-turn. The dots mark the clearest ones.`
      ),
      why: T('先迈开一只脚再转，是犁式留下的起弯习惯。两只脚同时换边，弯才接得上，速度越快越需要。', 'Stepping one foot out first is a leftover from the snowplow. Changing both edges at once is what links turns, more so as speed rises.'),
      drill: T('轮滑式小弯', 'Rollerblade turns'),
      cue: T('两个膝盖，一起倒', 'Both knees, same moment'),
      where: T('缓坡，雪面平整', 'Gentle, smooth slope'),
      dose: T('3 趟，每趟 10 个小弯', '3 runs of 10 small turns'),
      steps: [
        T('两脚与髋同宽直滑，不要拧脚。', 'Glide straight with the feet hip-width apart. Do not twist them.'),
        T('像穿着轮滑鞋那样，两只脚踝和两个膝盖一起向同一边倒，让板子自己划出小弧线。', 'As if on rollerblades, tip both ankles and both knees to the same side and let the skis draw a small arc.'),
        T('再一起倒向另一边。全程两脚间的距离不变。', 'Tip both to the other side. Keep the distance between the feet the same throughout.')
      ],
      done: T('雪上留下两条一样的细线，没有哪只脚先出去的痕迹。', 'Two matching thin lines in the snow, with no sign of one foot leaving first.'),
      easier: T('先在横滑里练：两个膝盖一起向山上倒、再放平，体会两块板同时立起来。', 'Try it in a traverse first: roll both knees uphill and flatten them again to feel both skis edge together.'),
      demo: 4
    },
    knees: {
      skill: 'edging',
      title: T('内侧膝盖也跟上', 'Bring the inside knee along'),
      seen: T(`弯里两个膝盖比两只脚靠得近，膝盖间距约为脚距的 ${n.share}%，内侧腿没有跟着倒过去。圆点是最明显的几个弯。`, `Mid-turn the knees sat closer than the feet, about ${n.share}% of the foot gap, so the inside leg was not tipping with the outside one. The dots mark the clearest turns.`),
      why: T('外侧腿已经在立刃，内侧腿还立着，内侧板就平平地拖在雪上，容易卡雪或把你带偏。', 'The outside leg is edging while the inside leg stays upright, so the inside ski drags flat and can catch or pull you off line.'),
      drill: T('内侧膝盖指路', 'Point with the inside knee'),
      cue: T('内膝先指路', 'Inside knee points the way'),
      where: T('熟悉的缓坡或蓝道', 'A familiar gentle or blue run'),
      dose: T('3 趟，每趟 8 个弯', '3 runs of 8 turns'),
      steps: [
        T('每个弯开始时，先把内侧膝盖朝要去的方向指过去。', 'At the start of each turn, point the inside knee where you want to go.'),
        T('外侧腿自然跟上，两条小腿保持差不多平行。', 'Let the outside leg follow so both shins stay roughly parallel.'),
        T('两脚保持与髋同宽，不要并死。', 'Keep the feet hip-width apart, not clamped together.')
      ],
      done: T('回看时两条小腿差不多平行，膝盖间距接近脚距。', 'On replay the shins look parallel and the knee gap is close to the foot gap.'),
      easier: T('先只做半个弯：从直滑转到横停，左右各 5 次。', 'Do half turns first: from straight to a stop across the hill, five each way.'),
      demo: 4
    },
    rhythm: {
      skill: 'timing',
      title: T('每个弯数一样的拍子', 'Give every turn the same count'),
      seen: T(`这一趟最长的弯用了 ${n.long} 秒，最短的 ${n.short} 秒。圆点是这两个弯的开头。`, `The longest turn took ${n.long} s and the shortest ${n.short} s. The dots mark where they start.`),
      why: T('弯有长有短，说明有的弯没滑完就急着换，有的又拖着不换。节奏稳了，速度和路线才稳。', 'Uneven turns mean some are cut short and others are held too long. A steady rhythm steadies speed and line.'),
      drill: T('数拍子连续弯', 'Counted turns'),
      cue: T('一、二、三，换', 'One, two, three, change'),
      where: T('宽度一致的雪道', 'A run of even width'),
      dose: T('3 趟，每趟 8 个弯', '3 runs of 8 turns'),
      steps: [
        T('出发前定好每个弯数到几，建议数到三。', 'Decide the count before you start. Three is a good one.'),
        T('每个弯都数到同一个数再换，左右一样。', 'Change only when you reach that number, the same on both sides.'),
        T('不要为了赶拍子加速，保持平时的弯幅。', 'Keep your usual turn size. Do not speed up to keep time.')
      ],
      done: T('连续 8 个弯都数到同一个数，雪道上的痕迹左右对称。', 'Eight turns in a row on the same count, with a symmetrical track.'),
      easier: T('先数到二，做小一点的弯。', 'Count to two and make smaller turns.'),
      demo: 7
    },
    flex: {
      skill: 'pressure',
      title: T('弯里沉下去，换弯站起来', 'Sink through the turn, rise to change'),
      seen: T(`从换弯到弯中，膝盖只多弯了约 ${n.sink}°，全程差不多一个高度。圆点是腿最直的几个弯。`, `From the change to mid-turn the knees bent only about ${n.sink}° more, so you stayed at one height. The dots mark the turns with the straightest legs.`),
      why: T('腿一直一个高度，弯里就压不住板，换弯时也松不开。弯的后半段容易抖，或者被甩出去。', 'At one height you cannot press the skis through the turn or release them at the change, so the second half chatters or runs wide.'),
      drill: T('数三拍下沉', 'Three-count sink'),
      cue: T('沉、二、三，起', 'Sink, two, three, up'),
      where: T('蓝道，中等弯', 'Blue run, medium turns'),
      dose: T('3 趟，每趟 6 个弯', '3 runs of 6 turns'),
      steps: [
        T('换弯时站高，脚踝和膝盖放松。', 'Stand tall at the change with ankles and knees loose.'),
        T('进弯后数三拍，脚踝、膝盖、髋一起慢慢弯，不要一下蹲到底。', 'Through the turn count to three while ankles, knees and hips bend together. Do not drop all at once.'),
        T('数完起身换弯，起得和沉得一样慢。', 'Rise into the change as slowly as you sank.')
      ],
      done: T('回看时弯中明显比换弯时矮，弯的后半段不再抖。', 'On replay you are clearly lower mid-turn than at the change, and the second half no longer chatters.'),
      easier: T('先在横滑里练慢慢蹲、慢慢起，左右各做一段。', 'Practise sinking and rising slowly in a traverse, once each way.'),
      note: T('正面或背面拍，膝盖弯了多少只能看到一部分。侧面再拍一趟会更有把握。', 'From the front or back only part of the knee bend shows. A side view would confirm it.'),
      ask: {
        q: T('弯的后半段，脚下是什么感觉？', 'How does the second half of the turn feel underfoot?'),
        options: [
          [T('稳，踩得住', 'Steady'), T('可以把弯做小一点、快一点，继续用三拍下沉。', 'Try smaller, quicker turns and keep the three-count sink.')],
          [T('板子抖或打滑', 'Skis chatter or skid'), T('下沉再慢一点，把三拍数满。', 'Sink more slowly and finish the full count.')],
          [T('被往外甩', 'Thrown to the outside'), T('先放慢速度，在更缓的坡上把三拍下沉做熟。', 'Slow down and learn the three-count sink on a gentler slope first.')]
        ]
      },
      demo: 5
    },
    round: {
      skill: 'timing',
      title: T('把每个弯滑完整', 'Finish every turn'),
      seen: T(`这一趟 ${n.turns} 个弯节奏稳定，每个约 ${n.pace} 秒，站姿前后一致。圆点是倾斜最大的几个弯。`, `${n.turns} turns at a steady ${n.pace} s each with a consistent stance. The dots mark the turns with the most lean.`),
      why: T('基础已经稳了。接下来靠把弯滑完整来管速度：板头转到略朝山上再换弯，就不用靠刹车。', 'The basics are steady. Next, control speed with turn shape: steer until the tips point slightly uphill before changing, so you need no braking.'),
      drill: T('看到雪道边再换', 'See the side, then change'),
      cue: T('转到看见雪道边', 'Turn until you see the side of the run'),
      where: T('蓝道', 'Blue run'),
      dose: T('3 趟，每趟 8 个弯', '3 runs of 8 turns'),
      steps: [
        T('每个弯一直转到视线扫到雪道的边，再开始下一个弯。', 'Keep steering each turn until your eyes reach the side of the run, then start the next.'),
        T('全程用同一个节奏，不在弯与弯之间直冲。', 'Hold one rhythm. Do not run straight between turns.'),
        T('感觉稳了，再换陡一点的坡重复。', 'When it feels steady, repeat on a slightly steeper slope.')
      ],
      done: T('从上到下速度基本不变，雪上的弯一个个都是圆的。', 'Speed stays about the same from top to bottom and the track is a chain of round arcs.'),
      easier: T('回到缓坡，把弯做大一些。', 'Go back to a gentle slope and make bigger turns.'),
      demo: 7
    },
    traverse: {
      skill: 'rotary',
      title: T('弯和弯之间，两块板并着滑一段', 'Between turns, run the skis side by side'),
      seen: T(`这一趟大约 ${n.narrow}% 的时间两脚是并着的。圆点是并得最好的时候，下一步是让这一段更长、更稳。`, `For about ${n.narrow}% of this run the feet were side by side. The dots show the best of it. The next step is to make that stretch longer and steadier.`),
      why: T('转完弯横着滑的那一段，是从犁式过渡到平行最容易的地方：速度慢，两块板本来就朝同一个方向。', 'The glide across the hill after a turn is the easiest place to move from snowplow to parallel: speed is low and both skis already point the same way.'),
      drill: T('并板横滑数三拍', 'Three-count parallel traverse'),
      cue: T('转完，并、二、三', 'After the turn: together, two, three'),
      where: T('绿道，宽一点的雪道', 'A wide green run'),
      dose: T('3 趟，每趟 6 个弯', '3 runs of 6 turns'),
      steps: [
        T('用小犁式转弯。', 'Turn in a small snowplow.'),
        T('转过来、身体横对着雪道以后，把山上那只脚滑到另一只旁边，两块板并着滑，心里数三拍。', 'Once you are across the hill, slide the uphill foot in beside the other and glide with the skis together for a count of three.'),
        T('数完再开小犁式进下一个弯。', 'Then open a small snowplow for the next turn.')
      ],
      done: T('每个弯之间都能并着滑满三拍，速度不变快。', 'A full count of three with the skis together between every turn, without speeding up.'),
      easier: T('先只数一拍，或者只在自己顺手的那一侧做。', 'Count one to begin with, or do it only on your easier side.'),
      demo: 6
    },
    shorter: {
      skill: 'timing',
      title: T('把弯做短一点', 'Make the turns shorter'),
      seen: T(`这一趟每个弯大约 ${n.pace} 秒，是很长的大弯。圆点是最长的几个弯的开头。`, `Each turn in this run took about ${n.pace} s, a long open arc. The dots mark where the longest ones begin.`),
      why: T('大弯滑稳了，接下来要会的是不同大小的弯。雪道窄、人多或者坡变陡时，靠的是短一些的弯来管速度。', 'With long turns steady, the next skill is varying their size. On narrow, busy or steeper runs, shorter turns are what control speed.'),
      drill: T('漏斗弯', 'Funnel turns'),
      cue: T('一弯比一弯小', 'Each turn smaller than the last'),
      where: T('熟悉的蓝道', 'A blue run you know'),
      dose: T('3 趟，每趟 8 到 10 个弯', '3 runs of 8 to 10 turns'),
      steps: [
        T('先做两个平时的大弯。', 'Start with two of your usual long turns.'),
        T('之后每个弯都比上一个小一点，像漏斗一样收窄，直到大约两秒一个弯。', 'Make each turn a little smaller than the last, narrowing like a funnel, down to about two seconds a turn.'),
        T('收到最小后保持 4 个弯，再慢慢放大。', 'Hold the smallest size for four turns, then open out again.')
      ],
      done: T('小弯时速度和大弯差不多，没有越滑越快。', 'Speed in the small turns stays close to the long ones and does not build.'),
      easier: T('只收到一半大小就保持，先求稳。', 'Stop at half the size and hold it there until it feels steady.'),
      demo: 7
    },
    link: {
      skill: 'timing',
      title: T('先连起来滑 6 个弯', 'Link six turns first'),
      seen: T('这段画面里连续的弯不到 3 个，还看不出规律。', 'This clip shows fewer than three linked turns, too few to see a pattern.'),
      why: T('建议要看重复出现的习惯，一两个弯说明不了问题。', 'Advice rests on habits that repeat. One or two turns do not show them.'),
      drill: T('再拍一趟', 'Film another run'),
      cue: T('左、右、左、右，不停', 'Left, right, left, right, no pause'),
      where: T('熟悉的缓坡', 'A gentle slope you know'),
      dose: T('1 趟', '1 run'),
      steps: [T('选一段能连续转 6 个弯的雪道。', 'Pick a stretch where you can link six turns.'), T('请同伴站在下方，把你从头盔到雪靴都拍进去。', 'Ask a friend below you to keep helmet to boots in view.'), T('原速拍 15 到 30 秒。', 'Film 15 to 30 seconds at normal speed.')],
      done: T('画面里有 6 个连续的弯。', 'Six linked turns in the picture.'),
      easier: T('弯可以做大、做慢。', 'Bigger, slower turns are fine.')
    },
    film: {
      skill: 'balance',
      title: T('这段还看不清，再拍一趟', 'Not enough to go on. Film one more run.'),
      seen: T(`整段只有 ${lesson.seconds} 秒能看清全身。`, `Only ${lesson.seconds} s of this clip show the whole body clearly.`),
      why: T('人太小、被挡住或只拍到一部分时，关节位置靠不住，给建议就是乱猜。', 'When the skier is tiny, hidden or cut off, joint positions cannot be trusted and advice would be a guess.'),
      drill: T('这样拍更清楚', 'How to film it'),
      cue: T('头盔到雪靴都在画面里', 'Helmet to boots in the picture'),
      where: T('光线好的雪道', 'A well-lit run'),
      dose: T('1 趟', '1 run'),
      steps: [T('拍的人站在下方，正对着你滑下来的方向。', 'The person filming stands below, facing the way you come down.'), T('让你占到画面高度的四分之一以上。', 'Fill at least a quarter of the picture height.'), T('原速拍，不要慢动作，中间不要剪。', 'Normal speed, no slow motion, no cuts.')],
      done: T('再分析时能看清的画面超过一半。', 'More than half the clip can be read next time.'),
      easier: T('也可以让同伴跟在你后面拍。', 'A friend can also follow behind you.')
    }
  }
  return all[lesson.key]
}

// The run as one line: time runs down, lean moves the line sideways.
export function turnLine(report, lesson) {
  // Room for every turn: about 14 pixels per second of skiing.
  const tall = Math.round(Math.min(760, Math.max(380, 14 * (report.records.length / report.fps))))
  const wide = 96,
    fps = report.fps
  const half = Math.max(1, Math.round(0.5 * fps))
  const raw = report.records.map((r) => (Number.isFinite(r.lean) ? r.lean : null))
  const soft = raw.map((v, i) => {
    if (v == null) return null
    let sum = 0,
      n = 0
    for (let j = Math.max(0, i - half); j <= Math.min(raw.length - 1, i + half); j++)
      if (raw[j] != null) {
        sum += raw[j]
        n++
      }
    return sum / n
  })
  const base = midline(soft)
  const lean = soft.map((v, i) => (v == null ? null : v - base[i]))
  const most = Math.max(12, ...lean.map((v) => Math.abs(v ?? 0)))
  const step = Math.max(1, Math.round(fps / 10))
  const x = (v) => wide / 2 + (v / most) * (wide / 2 - 12)
  const y = (i) => 10 + ((tall - 20) * i) / Math.max(1, lean.length - 1)
  const paths = []
  let d = ''
  for (let i = 0; i < lean.length; i += step) {
    if (lean[i] == null) {
      if (d) paths.push(d)
      d = ''
    } else d += (d ? 'L' : 'M') + x(lean[i]).toFixed(1) + ' ' + y(i).toFixed(1)
  }
  if (d) paths.push(d)
  const dots = lesson.moments
    .map((m, k) => {
      const i = Math.min(lean.length - 1, Math.max(0, Math.round((m.t - report.records[0].t) * fps)))
      const cx = x(lean[i] ?? 0),
        cy = y(i)
      return `<button type="button" class="turn-dot" data-do="moment" data-t="${m.t}" style="left:${((100 * cx) / wide).toFixed(1)}%;top:${((100 * cy) / tall).toFixed(1)}%" aria-label="${h(T('回看 ', 'Replay ') + stampTime(m.t))}"><i>${m.n ?? k + 1}</i></button>`
    })
    .join('')
  return (
    `<div class="turn-line" style="height:${tall}px"><svg viewBox="0 0 ${wide} ${tall}" preserveAspectRatio="none" aria-hidden="true"><defs><linearGradient id="turn-ink" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="var(--line-a)"/><stop offset="1" stop-color="var(--line-b)"/></linearGradient></defs>` +
    paths.map((p) => `<path d="${p}" fill="none" stroke="url(#turn-ink)" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"/>`).join('') +
    `</svg>${dots}<span class="turn-now" id="turn-now" hidden></span></div>`
  )
}

const goods = () => ({
  glide: T('转完弯能把板并回来', 'you bring the skis back together after a turn'),
  rhythm: T('节奏稳定', 'your rhythm is steady'),
  edges: T('两只脚一起换边', 'both feet change edges together'),
  legs: T('两条腿一起倒', 'both legs tip together'),
  flex: T('弯里有明显的沉和起', 'you sink and rise through the turn')
})
// What the run shows as a whole, before any advice.
function diagnosis(lesson) {
  const stage = lesson.stage ? stages()[lesson.stage] : null
  const n = lesson.numbers
  const parts = []
  if (lesson.key === 'film') return { head: T('这段还看不清', 'Not enough to go on'), text: copy(lesson).seen + T('', ' ') + copy(lesson).why }
  const size = { short: T('短弯', 'short turns'), shortish: T('短到中弯', 'short to medium turns'), medium: T('中弯', 'medium turns'), large: T('大弯', 'long turns') }[lesson.size]
  const pace = lesson.pace ?? lesson.areas.find((a) => a.numbers.pace)?.numbers.pace
  if (n.turns >= 3)
    parts.push(
      T(
        `这一趟读到 ${n.turns} 个完整的弯，每个约 ${pace ?? '—'} 秒${size ? '，按用时算是' + size : ''}。`,
        `This run shows ${n.turns} complete turns of about ${pace ?? '—'} s each${size ? ', which by time makes them ' + size : ''}.`
      )
    )
  else if (lesson.stage === 'bridge' || lesson.stage === 'wedge')
    parts.push(T(`这一趟主要用犁式转弯，脚距在身高参照的 ${n.low}% 到 ${n.high}% 之间变化。`, `This run is mostly snowplow turns, with the feet between ${n.low}% and ${n.high}% of the body reference apart.`))
  const well = lesson.good.map((k) => goods()[k]).filter(Boolean)
  if (well.length) parts.push(T('做得好的：' + well.join('、') + '。', 'Going well: ' + well.join(', ') + '.'))
  const names = lesson.areas.map((a) => copy(a).title)
  parts.push(
    lesson.areas.length > 1
      ? T(`最影响下一步的是“${names[0]}”，其次是下面另外 ${lesson.areas.length - 1} 件。`, `What holds you back most is “${names[0]}”, followed by the ${lesson.areas.length === 2 ? 'one' : 'two'} below.`)
      : T(`基础是稳的，下一步可以练“${names[0]}”。`, `The basics hold. The next step is “${names[0]}”.`)
  )
  return { head: stage ? T('你现在在：', 'You are at: ') + stage : T('这一趟', 'This run'), text: parts.join(T('', ' ')) }
}

export function lessonHTML(report, lesson, answers = {}, open = lesson.areas[0].key) {
  const d = diagnosis(lesson)
  // Dots carry the number of the area they belong to.
  // A moment shared by two areas keeps the number of the more important one.
  const marks = []
  lesson.areas.forEach((a, k) => {
    for (const m of a.moments) if (marks.every((x) => Math.abs(x.t - m.t) > 0.6)) marks.push({ ...m, n: k + 1 })
  })
  const cards = lesson.areas
    .map((area, k) => {
      const c = copy({ ...area, seconds: lesson.seconds })
      const answer = answers[area.key] ?? null
      const ask = c.ask
        ? `<div class="lesson-ask"><p>${c.ask.q}</p><div class="chips">${c.ask.options
            .map(([label], j) => `<button type="button" class="chip" data-do="lesson-feel" data-key="${area.key}" data-n="${j}" aria-pressed="${answer === j}">${label}</button>`)
            .join('')}</div>${answer != null ? `<p class="lesson-tip" role="status">${c.ask.options[answer][1]}</p>` : ''}</div>`
        : ''
      const replay = area.moments.length
        ? `<div class="chips area-moments">${area.moments.map((m) => `<button type="button" class="chip" data-do="moment" data-t="${m.t}">${icon('play', 14)}${stampTime(m.t)}</button>`).join('')}</div>`
        : ''
      return (
        `<details class="area" data-key="${area.key}"${area.key === open ? ' open' : ''}><summary><i>${k + 1}</i><span><b>${c.title}</b><small>${c.cue}</small></span></summary><div class="area-body">` +
        `<p class="lesson-seen">${c.seen}</p>${replay}` +
        `<div class="drill-card"><b>${c.drill}</b><span>${c.where} · ${c.dose}</span></div>` +
        `<ol>${c.steps.map((x) => `<li>${x}</li>`).join('')}</ol>` +
        `<dl><dt>${T('为什么练这个', 'Why this')}</dt><dd>${c.why}</dd><dt>${T('怎样算练成', 'You have it when')}</dt><dd>${c.done}</dd><dt>${T('太难的话', 'If it is too hard')}</dt><dd>${c.easier}</dd></dl>` +
        (c.note ? `<p class="caption">${c.note}</p>` : '') +
        (c.demo != null ? button('drill-demo', T('看示范视频', 'Watch a demonstration'), 'btn', 'play', 'data-n="' + c.demo + '" data-key="' + area.key + '"') + '<div class="lesson-film"></div>' : '') +
        ask +
        `<p class="caption lesson-basis">${T('CSIA 技能：', 'CSIA skill: ')}${skills()[c.skill]}</p></div></details>`
      )
    })
    .join('')
  const far =
    lesson.far && lesson.key !== 'film'
      ? `<p class="lesson-far">${
          lesson.coarse
            ? T('这段视频清晰度偏低，下面的判断把握不大。下次用 1080p 或更高的设置拍。', 'This video is low resolution, so the readings below are less certain. Film at 1080p or higher next time.')
            : T('人在画面里偏小，下面的判断把握不大。下次拍近一些，让人占到画面高度的四分之一以上。', 'The skier is small in the picture, so the readings below are less certain. Next time fill at least a quarter of the picture height.')
        }</p>`
      : ''
  const count = lesson.areas.length
  return (
    `<div class="lesson-main">${turnLine(report, { moments: marks })}<div class="lesson-text">` +
    `<p class="lesson-eyebrow">${T('诊断', 'Diagnosis')}</p><h2 id="lesson-title">${d.head}</h2><p class="lesson-seen">${d.text}</p>${far}` +
    (lesson.key === 'film'
      ? ''
      : `<h3 class="areas-title">${count > 1 ? T(`最该练的 ${count} 件事`, `Your ${count} priorities`) : T('下一步', 'Your next step')}</h3>`) +
    `<div class="areas">${cards}</div>` +
    (lesson.key === 'film'
      ? ''
      : `<p class="caption lesson-basis">${T('一趟只带一件事上雪道，从第 1 件开始，练成了再换下一件。视频看不出脚底受力和雪板立刃角，所以不对这两项下结论。', 'Take one thing to the hill at a time, starting with number 1, and move on when you have it. A video cannot show pressure under the feet or the edge angle of the skis, so neither is judged here.')}</p>`) +
    `</div></div>`
  )
}
// The title of a saved lesson, from its key alone.
export const lessonName = (key) => (lessonKeys.includes(key) ? copy({ key, numbers: {}, moments: [] }).title : null)
export const lessonTitle = (lesson) => copy(lesson).title
export const lessonCue = (lesson) => copy(lesson).cue
