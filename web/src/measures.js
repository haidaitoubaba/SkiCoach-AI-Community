import { channels } from './kinematics.js'

// The 31 measures by what they are used for, from the whole body down to one leg.
export const groups = [
  ['lean', '转弯倾斜', 'Turn lean', '身体相对双靴往哪边倒、倒多少。', 'Which way the body leans over the boots, and how far.', ['body', 'lower']],
  ['separation', '上下身分离', 'Upper and lower body', '上身和下身倾斜得是不是一样。', 'Whether the upper and lower body tilt alike.', ['break', 'rollDifference']],
  ['upper', '上身稳定', 'Upper body', '躯干、肩、髋和手有没有歪向一边。', 'Whether trunk, shoulders, hips and hands tip to one side.', ['trunk', 'shoulder', 'hipLine', 'wristDrop']],
  ['flex', '屈伸幅度', 'Bending', '膝和髋弯了多少。180° 表示在画面上接近伸直。', 'How far knees and hips bend. 180° is nearly straight in the picture.', ['kneeL', 'kneeR', 'hipL', 'hipR']],
  ['timing', '屈伸节奏', 'Rise and sink', '髋离双靴有多远，看沉和起。', 'How far the hips are from the boots, to see sinking and rising.', ['hipHeight', 'reachRatio']],
  ['legs', '双腿配合', 'Legs together', '两条腿一长一短差多少。', 'How much longer one leg reaches than the other.', ['lengthGap', 'kneeDifference']],
  ['skis', '双板协调', 'Skis together', '两脚、两膝离多远，小腿是不是一起动。', 'How far apart the feet and knees are, and whether the shins move together.', ['ankleSpan', 'kneeSpan', 'convergence', 'inwardL', 'inwardR']],
  ['edges', '立刃与换刃', 'Edging', '小腿往哪边倒。它不等于雪板的立刃角。', 'Which way the shins tip. This is not the edge angle of the ski.', ['shinMean', 'outerShin', 'innerShin', 'shinL', 'shinR']],
  ['outside', '外腿支撑', 'Outside leg', '推测的外腿伸得多直。视频看不出哪只脚受力。', 'How straight the inferred outside leg is. Video cannot show which foot bears weight.', ['outsideGap', 'outerKnee', 'outerHip']],
  ['inside', '内腿收屈', 'Inside leg', '推测的内腿收了多少。', 'How far the inferred inside leg folds.', ['innerKnee', 'innerHip']]
]
export const defaultTiles = ['ankleSpan', 'break', 'kneeL', 'kneeR', 'kneeSpan']
// Exactly five different measures, or the defaults.
export const validTiles = (list) =>
  Array.isArray(list) && list.length === 5 && new Set(list).size === 5 && list.every((k) => channels.includes(k)) ? list.slice() : defaultTiles.slice()
// Puts a measure in a slot. One that is already shown elsewhere trades places.
export function placeTile(tiles, slot, key) {
  const next = validTiles(tiles)
  if (!channels.includes(key) || !(slot >= 0 && slot < 5)) return next
  const at = next.indexOf(key)
  if (at >= 0) next[at] = next[slot]
  next[slot] = key
  return next
}
const store = 'ski.tiles'
export function readTiles() {
  try {
    return validTiles(JSON.parse(localStorage.getItem(store)))
  } catch {
    return defaultTiles.slice()
  }
}
export function writeTiles(list) {
  try {
    localStorage.setItem(store, JSON.stringify(validTiles(list)))
  } catch {}
}
