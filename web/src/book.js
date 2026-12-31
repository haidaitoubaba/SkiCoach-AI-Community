import { lessonKeys } from './lesson-keys.js'
import {validFocus} from './focus.js'
import { choices, cues, dateKey, matchKeys, coach, stamp } from './coaching.js'
import { similar } from './evidence.js'
import { channels, plausible } from './kinematics.js'
import { issue } from './math.js'

import {rates as supportedRates} from './sampling.js'
export const schema = 'skicoach-local-3'
export const empty = () => ({ schema, days: [] })
export const maxDays = 500
const keys = (obj, list) =>
  obj &&
  typeof obj === 'object' &&
  !Array.isArray(obj) &&
  Object.keys(obj).length === list.length &&
  list.every((k) => Object.hasOwn(obj, k))
const finite = (x, lo, hi) => Number.isFinite(x) && x >= lo && x <= hi
const int = (x, lo, hi) => Number.isSafeInteger(x) && finite(x, lo, hi)
const hash = (x) => typeof x === 'string' && /^[0-9a-f]{64}$/.test(x)
export const validDate = (date, today = dateKey()) =>
  typeof date === 'string' &&
  /^\d{4}-\d\d-\d\d$/.test(date) &&
  date >= '1900-01-01' &&
  date <= today &&
  Number.isFinite(Date.parse(date)) &&
  new Date(date).toISOString().slice(0, 10) === date

function validFeet(foot, day) {
  const names = ['narrow', 'typical', 'wide']
  if (!keys(foot, ['count', ...names]) || !int(foot.count, 15, day.readings)) return false
  if (
    !names.every(
      (k) =>
        keys(foot[k], ['time', 'value']) &&
        finite(foot[k].time, day.start - 0.16, day.end + 0.0001) &&
        finite(foot[k].value, 0, 1.25)
    )
  )
    return false
  return foot.narrow.value <= foot.typical.value && foot.typical.value <= foot.wide.value
}

const turnKeys = ['number', 'start', 'end', 'time', 'side', 'angle', 'span', 'gap', 'coverage', 'reviewed']
function validTurns(day) {
  const manual = day.method === 'manual'
  let previous = day.start,
    last = 0
  if (!Array.isArray(day.turns) || day.turns.length > 120) return false
  for (const t of day.turns) {
    if (
      !keys(t, turnKeys) ||
      !int(t.number, last + 1, 1000) ||
      ![-1, 1].includes(t.side) ||
      !finite(t.start, previous, day.end) ||
      !finite(t.end, t.start, day.end + 0.0001) ||
      !finite(t.time, t.start - 0.16, t.end + 0.001) ||
      typeof t.reviewed !== 'boolean'
    )
      return false
    const d = t.end - t.start
    if (!finite(d, 0.499, 12.001) || !finite(t.gap, 0, Math.min(0.501, 0.16 * d + 0.001))) return false
    if (
      t.span !== null &&
      (!Array.isArray(t.span) ||
        t.span.length !== 2 ||
        !finite(t.span[0], 0.001, d + 0.001) ||
        !finite(t.span[1], d - 0.001, 13))
    )
      return false
    if (manual) {
      if (t.angle !== null || t.gap !== 0 || t.coverage !== null || t.reviewed) return false
      if (t.span && (Math.abs(t.span[0] - d + 0.4) > 0.0011 || Math.abs(t.span[1] - d - 0.4) > 0.0011))
        return false
    } else {
      if (!day.readings || !finite(t.angle, 12, 78) || !int(t.coverage, 80, 100)) return false
      if (!t.reviewed && (t.coverage < 90 || t.gap >= 0.15)) return false
      if (t.span && (t.span[0] > d - 1 / day.fps + 0.002 || t.span[1] < d + 1 / day.fps - 0.002)) return false
    }
    previous = t.end
    last = t.number
  }
  return true
}
const dayKeys = [
  'id',
  'date',
  ...matchKeys,
  'start',
  'end',
  'readings',
  'total',
  'feet',
  'turns',
  'trace',
  'attempt',
  'cue',
  'against',
  'oldCue'
]
// Optional 3.1 fields. Old records keep their original shape. Only numbers
// and bounded, dated self-reports cross a backup boundary. No poses or images.
function extraFields(day, today) {
  if (
    'poles' in day &&
    (!Array.isArray(day.poles) ||
      day.poles.length > 120 ||
      !day.poles.every(
        (t, i, list) =>
          finite(t, Math.max(0, day.start - 0.16), day.end + 0.001) && (!i || t - list[i - 1] >= 0.049)
      ))
  )
    return false
  const summary = day.peaks || day.centers
  if (
    ('peaks' in day || 'centers' in day) &&
    (('peaks' in day && day.method === 'manual') ||
      ('centers' in day && (day.method !== 'manual' || !day.readings)) ||
      !Array.isArray(summary) ||
      summary.length !== day.turns.length ||
      !summary.every(
        (r, i) =>
          Array.isArray(r) &&
          r.length === channels.length + 1 &&
          r[0] === day.turns[i].number &&
          r.slice(1).every((v, j) => plausible(channels[j], v, day.level))
      ))
  )
    return false
  if (
    'course' in day &&
    (!Array.isArray(day.course) ||
      day.course.length !== 6 ||
      new Set(day.course).size !== 6 ||
      !day.course.every((k) => int(k, 0, 5)))
  )
    return false
  if (
    'practice' in day &&
    (!Array.isArray(day.practice) ||
      day.practice.length !== 6 ||
      !day.practice.every(
        (entry) =>
          entry === null ||
          (Array.isArray(entry) &&
            entry.length === 2 &&
            ['done', 'again', 'hard'].includes(entry[0]) &&
            validDate(entry[1], today))
      ))
  )
    return false
  return true
}
export function validDay(day, today = dateKey()) {
  const optional = ['lesson','areas','focus','model','follow', 'peaks', 'centers', 'practice', 'course', 'poles', 'estimated'].filter(
    (k) => day && Object.hasOwn(day, k)
  )
  if (
    !keys(day, [...dayKeys, ...optional]) ||
    (optional.includes('focus')&&(!Array.isArray(day.turns)||!validFocus(day.focus,day))) ||
    ('model' in day && (!['heavy','dual','precision','pose2'].includes(day.model)||day.method==='manual')) ||
    (optional.includes('lesson') && !lessonKeys.includes(day.lesson)) ||
    (optional.includes('areas') && !(Array.isArray(day.areas) && day.areas.length >= 1 && day.areas.length <= 3 &&
      new Set(day.areas).size === day.areas.length && day.areas.every((k) => lessonKeys.includes(k)) && day.areas[0] === day.lesson)) ||
    (optional.includes('follow') && !day.follow) ||
    (optional.includes('estimated') && (
      !Array.isArray(day.estimated) || !day.estimated.length || day.estimated.length > 2 ||
      new Set(day.estimated).size !== day.estimated.length ||
      !day.estimated.every(k => ['view', 'line'].includes(k) && day[k] !== 'unknown')
    )) ||
    !hash(day.id) ||
    !validDate(day.date, today) ||
    !Object.keys(choices).every((k) => choices[k].includes(day[k])) ||
    !cues.includes(day.cue) ||
    day.view === 'other' ||
    !['manual', 'seek', 'auto'].includes(day.method) ||
    !(day.method === 'manual' ? day.fps === 0 : supportedRates.includes(day.fps)) ||
    !finite(day.start, 0, 86400 * 7) ||
    !finite(day.end, day.start + 0.999, day.start + 60.001) ||
    !int(day.total, 0, 3601) ||
    !int(day.readings, 0, day.total) ||
    (day.method === 'manual' ? !day.turns?.length : !day.readings) ||
    !validTurns(day) ||
    !extraFields(day, today)
  )
    return false
  // A correction after analysis never changes the captured sample grid.
  const rates = day.method === 'manual' ? supportedRates : [day.fps]
  if (day.total && !rates.some(rate => Math.abs(day.total - (day.end - day.start) * rate) <= 1.001))
    return false
  if (day.feet !== null && !validFeet(day.feet, day)) return false
  if (
    !Array.isArray(day.trace) ||
    day.trace.length > 180 ||
    (day.readings
      ? Math.abs(day.trace.length - Math.min(180, Math.floor((day.end - day.start) * 6))) > 1
      : day.trace.length !== 0) ||
    !day.trace.every(
      (p) =>
        p === null ||
        (Array.isArray(p) &&
          p.length === 3 &&
          finite(p[0], -78, 78) &&
          finite(p[1], -50, 50) &&
          finite(p[2], 0, 150))
    )
  )
    return false
  if (day.follow)
    return (
      hash(day.follow) &&
      day.follow !== day.id &&
      day.against === null &&
      day.attempt !== 'first' &&
      cues.includes(day.oldCue)
    )
  if (day.against === null) return day.attempt === 'first' && day.oldCue === null
  return hash(day.against) && day.against !== day.id && cues.includes(day.oldCue)
}

// Derive recommendations from measurements and the linked prior evidence.
// Deleting the baseline severs that comparison and updates dependent drills.
function rebuildDay(day, past) {
  const base = past.get(day.against || day.follow)
  const advice = coach(day, base ? [base] : [], {
    confirmed: !!base,
    against: base?.id,
    attempt: day.attempt,
    reference: base?.id
  })
  return stamp(day, advice)
}

export function check(book, today = dateKey()) {
  if (
    !keys(book, ['schema', 'days']) ||
    book.schema !== schema ||
    !Array.isArray(book.days) ||
    book.days.length > maxDays
  )
    throw issue('backup')
  // Newest days first. A same-day link must point to an older saved item.
  const past = new Map()
  let oldest = ''
  for (const day of [...book.days].reverse()) {
    if (!validDay(day, today) || past.has(day.id) || day.date < oldest) throw issue('backup')
    const expected = rebuildDay(day, past)
    if (
      expected.cue !== day.cue ||
      expected.against !== day.against ||
      expected.oldCue !== day.oldCue ||
      expected.follow !== day.follow
    )
      throw issue('backup')
    oldest = day.date
    past.set(day.id, day)
  }
  return book
}
export function add(book, day) {
  if (book.days.length >= maxDays) throw issue('full')
  if (book.days.some((d) => similar(d, day))) throw issue('duplicate')
  return check({ schema, days: [day, ...book.days].sort((a, b) => b.date.localeCompare(a.date)) })
}
export function removeDay(book, id) {
  const past = new Map()
  for (const day of [...book.days].reverse()) if (day.id !== id) past.set(day.id, rebuildDay(day, past))
  return check({ schema, days: [...past.values()].reverse() })
}
export function merge(book, other) {
  check(other)
  const index = new Map(book.days.map((d) => [d.id, d]))
  const incoming = []
  for (const d of other.days) {
    if (index.has(d.id)) {
      if (JSON.stringify(d) !== JSON.stringify(index.get(d.id))) throw issue('conflict')
    } else {
      if (book.days.some((b) => similar(d, b)) || incoming.some((b) => similar(d, b)))
        throw issue('duplicate')
      incoming.push(d)
    }
  }
  if (incoming.length + book.days.length > maxDays) throw issue('full')
  return check({ schema, days: [...incoming, ...book.days].sort((a, b) => b.date.localeCompare(a.date)) })
}
