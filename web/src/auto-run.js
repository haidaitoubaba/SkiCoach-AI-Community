import { median } from './math.js'

// Shoulder and hip order in the picture votes for the facing direction.
// Discard foreshortened views and contradictory tracks. This cannot recover
// a camera mirror reliably, so the suggested view is always editable.
export function suggestedView({records, width, height}) {
  let front = 0, back = 0, valid = 0
  const halves=[[0,0],[0,0]]
  for (const [i,{p}] of records.entries()) {
    const votesHere=halves[i<records.length/2?0:1]
    if (!p || ![0, 1, 2, 7, 8, 11, 12].every(i => p[i]?.[2] >= 0.55)) continue
    const size = Math.hypot(
      (p[0][0] - (p[11][0] + p[12][0]) / 2) * width,
      (p[0][1] - (p[11][1] + p[12][1]) / 2) * height
    )
    if (!(size >= 45)) continue
    valid++
    const shoulder = (p[1][0] - p[2][0]) * width / size
    const hip = (p[7][0] - p[8][0]) * width / size
    if (shoulder > 0.12 && hip > 0.055) {front++;votesHere[0]++}
    if (shoulder < -0.12 && hip < -0.055) {back++;votesHere[1]++}
  }
  const votes = front + back
  if (votes < 10 || votes < valid * 0.64 || votes < records.length * 0.35 ||
      Math.min(front, back) > votes * 0.06) return 'unknown'
  // A skier passing the camera can become too small to observe on exit.
  // Never extrapolate the first confident stretch to an unseen half.
  if(halves.some(v=>v[front>back?0:1]<Math.max(2,.05*records.length)))return 'unknown'
  return front > back ? 'front' : 'back'
}

// Timing suggests a turn size. No physical turn radius can be established
// from an uncalibrated clip. Prefer no suggestion over guessing from a gap.
export function suggestedLine(turns) {
  const clean = turns.filter(t => t.state === 'timed' && t.span && t.end > t.start)
  if (clean.length < 3 || new Set(clean.map(t => t.side)).size !== 2) return 'unknown'
  const times = clean.map(t => t.end - t.start)
  const typical = median(times)
  if (median(times.map(t => Math.abs(t - typical))) > 0.23 * typical) return 'mixed'
  if (typical <= 1.3) return 'short'
  if (typical >= 3.2) return 'open'
  if (typical >= 1.55 && typical <= 2.85) return 'medium'
  return 'unknown'
}

export function resolveRun(input, report, interrupted = false) {
  const view = input.view === 'unknown' && !interrupted ? suggestedView(report) : input.view
  const line = input.line === 'unknown' && !interrupted ? suggestedLine(report.turns) : input.line
  const result = { ...input, view, line }
  const estimated = []
  for (const key of ['view', 'line']) {
    if (result[key] === 'unclear') result[key] = 'unknown'
    if (input[key] === 'unknown' && result[key] !== 'unknown') estimated.push(key)
  }
  if (estimated.length) result.estimated = estimated
  return result
}
