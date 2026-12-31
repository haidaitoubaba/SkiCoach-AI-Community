import test from 'node:test'
import assert from 'node:assert/strict'
import { empty, validDate, validDay, check, add, removeDay, merge } from '../src/book.js'
import { coach, stamp, makeDay, previousRun, measure, limit, mostInfluential } from '../src/coaching.js'
import { manualTurns, similar } from '../src/evidence.js'
import { range } from '../src/math.js'
import { fileId } from '../src/file-id.js'

const id = (n) => n.toString(16).padStart(64, '0')
const profile = {
  level: 'parallel',
  view: 'front',
  line: 'medium',
  pitch: 'moderate',
  snow: 'groomed',
  camera: 'steady'
}
const uneven = [0.5, 1.5, 4.5, 5.5, 8.5]
const even = [0.5, 2.5, 4.5, 6.5, 8.5]
function day(n, times = even, options = {}) {
  return makeDay({
    id: id(n),
    date: '2024-01-' + String(n).padStart(2, '0'),
    profile: { ...profile, ...options },
    report: { start: 0, end: 10, records: [], fps: options.line === 'short' ? 15 : 10, readings: 0 },
    manual: true,
    turns: manualTurns(times, -1),
    changes: {}
  })
}
function store(d, history = [], attempt = 'first', against = history[0]?.id) {
  return stamp(d, coach(d, history, { confirmed: true, against, attempt }))
}
const base = store(day(1, uneven))
const better = store(day(2), [base], 'tried')
const later = store(day(3), [better, base], 'hard')
const history = { ...empty(), days: [later, better, base] }

test('local measurements are mean durations and gap is relative to the shorter side', () => {
  const t = measure(base)
  assert.equal(t.left.mean, 1)
  assert.equal(t.right.mean, 3)
  assert.equal(t.gap, 200)
  assert.equal(t.longer, 1)
  assert.ok(t.low > 80 && t.high > 300)
  const small = measure(day(1, [0.5, 2.4, 4.5, 6.4, 8.5]))
  assert.equal(small.longer, 0)
  assert.equal(small.low, 0)
})
test('a single anomalous turn cannot establish which side is longer', () => {
  const t = measure(day(1, [0, 1, 2, 3, 8]))
  assert.equal(t.gap, 200)
  assert.equal(t.longer, 0)
  assert.equal(t.low, 0)
})
test('two full turns per side with stable timing bounds are necessary', () => {
  assert.equal(limit(day(3, [0, 1, 2, 3])), 'count')
  assert.equal(limit(day(4, [0, 0.5, 2, 3, 4])), 'unstable')
  assert.equal(limit({ ...base, method: 'seek' }), 'seek')
  for (const [k, v] of Object.entries({
    view: 'other',
    camera: 'moving',
    pitch: 'unknown',
    snow: 'unknown',
    line: 'mixed'
  })) {
    assert.ok(limit({ ...base, [k]: v }))
  }
})
test('two different takes, matching context, similar pace, and explicit confirmation are required', () => {
  const next = day(2)
  assert.equal(previousRun(next, [base]).state, 'confirm')
  assert.equal(coach(next, [base]).matched, false)
  assert.equal(coach(next, [base], { confirmed: true, against: id(3) }).matched, false)
  assert.equal(previousRun(day(2, [0, 2.6, 5.2, 7.8, 10]), [base]).state, 'pace')
  assert.equal(previousRun({ ...next, date: '2023-12-04' }, [base]).state, 'baseline')
  for (const [key, value] of Object.entries({
    level: 'advanced',
    pitch: 'gentle',
    snow: 'soft',
    view: 'back',
    line: 'short',
    method: 'auto',
    fps: 15
  })) {
    assert.equal(previousRun({ ...next, [key]: value }, [base]).state, 'different')
  }
  assert.equal(previousRun({ ...next, date: base.date }, [base]).state, 'confirm')
  assert.equal(previousRun({ ...next, id: base.id }, [base]).state, 'saved')
})
test('an explicit retest uses that actual record and cannot fall back silently', () => {
  assert.equal(previousRun(day(4), history.days).previous.id, later.id)
  assert.equal(previousRun(day(4), history.days, base.id).previous.id, base.id)
  assert.equal(previousRun(day(4), history.days, id(7)).state, 'reference')
  assert.equal(previousRun({ ...day(4), view: 'back' }, history.days, base.id).state, 'reference')
})
test('overlap prompts review, a narrower gap prompts a repeat, and difficulty scales down', () => {
  assert.equal(base.cue, 'even')
  assert.equal(better.cue, 'retain')
  assert.equal(later.cue, 'simplify')
  assert.equal(store(day(4), history.days, 'hard').cue, 'pause')
  assert.equal(store(day(4), history.days, 'tried').cue, 'review')
  assert.equal(store(day(4, uneven), history.days, 'tried').cue, 'simplify')
  const skip = store(day(4), history.days, 'skipped')
  assert.equal(skip.cue, 'simplify')
  assert.equal(store(day(5), [skip, ...history.days], 'skipped').cue, skip.cue)
  assert.equal(check(history), history)
})
test('the supported level changes the cue and never overrides the measured evidence', () => {
  for (const [level, cue] of Object.entries({
    wedge: 'link',
    parallel: 'even',
    advanced: 'even',
    expert: 'even'
  })) {
    const run = day(3, uneven, { level })
    assert.equal(coach(run, []).cue, cue)
    assert.equal(measure(run).gap, 200)
  }
  const noTiming = { ...day(3, even, { level: 'wedge' }), turns: [], feet: { count: 25 }, readings: 25 }
  assert.equal(coach(noTiming, []).cue, 'width')
  assert.equal(coach({ ...noTiming, feet: null, readings: 0 }, []).cue, 'frame')
  assert.equal(coach({ ...noTiming, view: 'other' }, []).cue, 'frame')
  assert.equal(coach(day(3, even, { level: 'expert', line: 'short' }), []).cue, 'shorten')
})
test('deleting a baseline updates dependent drills and never fabricates a replacement link', () => {
  const two = removeDay(history, base.id)
  assert.equal(two.days.length, 2)
  assert.equal(two.days[1].against, null)
  assert.equal(two.days[1].cue, 'hold')
  assert.equal(two.days[0].oldCue, 'hold')
  const middle = removeDay(history, better.id)
  assert.equal(middle.days[0].against, null)
  assert.equal(middle.days[0].attempt, 'first')
  assert.equal(middle.days[0].cue, 'hold')
  assert.equal(history.days[0].against, better.id)
})
test('bad dates and injected or inconsistent backup fields are refused', () => {
  assert.ok(validDate('2024-02-29', '2025-01-01'))
  assert.ok(!validDate('2023-02-29', '2025-01-01'))
  assert.ok(!validDate('2026-01-01', '2025-01-01'))
  assert.ok(validDay(base))
  for (const edit of [
    (b) => (b.schema = 'other'),
    (b) => b.days.reverse(),
    (b) => b.days.push(b.days[0]),
    (b) => (b.days[0].html = '<script>'),
    (b) => (b.days[0].turns[0].angle = 24),
    (b) => (b.days[0].turns[1].end = 90),
    (b) => (b.days[1].turns[0].span = [1, 12]),
    (b) => (b.days[0].cue = 'retain'),
    (b) => (b.days[1].against = id(16)),
    (b) => (b.days[1].oldCue = 'width'),
    (b) => (b.days[1].camera = 'moving'),
    (b) => (b.days[1].view = 'back'),
    (b) => (b.days[0].readings = 13),
    (b) => (b.days[0].trace = [null])
  ]) {
    const incoming = structuredClone(history)
    edit(incoming)
    assert.throws(() => check(incoming), { code: 'backup' })
  }
})
test('merging is idempotent, rejects conflicting or duplicate records, and preserves existing runs', () => {
  const first = add(empty(), base)
  assert.deepEqual(merge(first, history), history)
  assert.deepEqual(merge(history, history), history)
  assert.throws(() => add(first, base), { code: 'duplicate' })
  assert.throws(() => merge(first, { ...empty(), days: [{ ...base, date: '2023-08-20' }] }), {
    code: 'conflict'
  })
  assert.equal(first.days.length, 1)
})
test('a re-encode or mirror is not an independent observation; a stationary trace alone cannot identify a run', () => {
  const track = range(60).map((i) => [18 * Math.sin(0.48 * i), 10 * Math.cos(0.43 * i), 32])
  const d = { ...base, trace: track, readings: 100, total: 100 }
  const mirror = { ...d, id: id(6), trace: track.map(([a, b, c]) => [-a, -b, c]) }
  const trim = { ...d, id: id(7), trace: track.slice(12, 54), start: 0, end: 7 }
  const still = { ...d, id: id(8), trace: track.map(() => [0, 1, 20]) }
  assert.ok(similar(d, mirror) && similar(d, trim))
  assert.ok(!similar(still, { ...still, id: id(9) }))
  assert.ok(!similar(d, still))
  assert.throws(() => merge(empty(), { ...empty(), days: [d, mirror] }), { code: 'duplicate' })
})
test('byte identity ignores file names and includes bytes near the end of a multi-chunk clip', async () => {
  const middle = new Uint8Array(4 * 1024 * 1024)
  const clip = (last) => new Blob([middle, Uint8Array.of(last)])
  assert.equal(await fileId(clip(7)), await fileId(clip(7)))
  assert.notEqual(await fileId(clip(7)), await fileId(clip(8)))
  const controller = new AbortController()
  controller.abort()
  await assert.rejects(fileId(clip(7), controller.signal), { name: 'AbortError' })
})

test('a beginner can follow up on a visible stance without a timed turn or an invented change', () => {
  const run = (n) => ({
    ...day(n, even, { level: 'wedge', camera: 'moving' }),
    method: 'auto',
    fps: 10,
    turns: [],
    trace: range(60).map(() => [2, 4, 15]),
    readings: 100,
    total: 100,
    feet: {
      count: 90,
      narrow: { time: 2, value: 0.22 },
      typical: { time: 3, value: 0.27 },
      wide: { time: 7, value: 0.35 }
    }
  })
  const first = store(run(1))
  const next = run(2)
  const idle = coach(next, [first])
  assert.equal(first.cue, 'width')
  assert.equal(idle.feedback, true)
  assert.equal(idle.journal, false)
  assert.equal(idle.matched, false)
  assert.equal(idle.now.gap, null)
  assert.equal(idle.before, null)
  assert.equal(store(next, [first]).follow, undefined)
  for (const [attempt, cue] of [
    ['worked', 'link'],
    ['skipped', 'width'],
    ['hard', 'simplify'],
    ['tried', 'width']
  ]) {
    const result = store(next, [first], attempt)
    assert.equal(result.against, null)
    assert.equal(result.follow, first.id)
    assert.equal(result.cue, cue)
    const saved = add(add(empty(), first), result)
    assert.deepEqual(merge(empty(), saved), saved)
    const without = removeDay(saved, first.id)
    assert.equal(without.days[0].follow, undefined)
    assert.equal(without.days[0].cue, 'width')
  }
  assert.ok(!coach({ ...next, view: 'back' }, [first], { reference: first.id }).feedback)
  assert.ok(!coach({ ...next, feet: null }, [first], { reference: first.id }).feedback)
  const tampered = store(next, [first], 'worked')
  tampered.against = tampered.follow
  delete tampered.follow
  assert.throws(() => add(add(empty(), first), tampered), { code: 'backup' })
})

test('a feedback link cannot become a timing comparison after changing context', () => {
  const changed = day(3, even, { pitch: 'gentle' })
  const reply = coach(changed, [base], {
    reference: base.id,
    confirmed: true,
    against: base.id,
    attempt: 'hard'
  })
  assert.equal(reply.matched, false)
  assert.equal(reply.follow, base.id)
  assert.equal(reply.binding, null)
  assert.equal(reply.cue, 'simplify')
  const recorded = stamp(changed, reply)
  assert.ok(add(add(empty(), base), recorded))
  assert.throws(() => add(add(empty(), base), { ...recorded, pitch: 'moderate' }), { code: 'backup' })
})

test('sensitivity identifies a single influential turn without silently excluding it', () => {
  const item = day(4, [0, 2, 4, 6, 8, 11, 13])
  const snapshot = structuredClone(item)
  const found = mostInfluential(item)
  assert.equal(found.turn.number, 5)
  assert.equal(found.swing, 16.666667)
  assert.equal(found.without, 0)
  assert.deepEqual(item, snapshot)
  assert.equal(mostInfluential(day(5, even)), null)
  assert.equal(mostInfluential(day(6, [0, 1, 2])), null)
})

test('the 20 percent pace boundary is inclusive despite floating-point error', () => {
  const reference = store(day(1, [0, 1.5, 3, 4.5, 6]))
  const next = day(2, [0, 1.8, 3.6, 5.4, 7.2])
  assert.equal(previousRun(next, [reference]).state, 'confirm')
  assert.equal(previousRun(day(2, [0, 1.801, 3.602, 5.403, 7.204]), [reference]).state, 'pace')
  const journal = {
    ...next,
    against: null,
    follow: reference.id,
    attempt: 'hard',
    cue: 'simplify',
    oldCue: reference.cue
  }
  assert.doesNotThrow(() => add(add(empty(), reference), journal))
  assert.equal(previousRun(journal, [reference]).state, 'pace')
})
