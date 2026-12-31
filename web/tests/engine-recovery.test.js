import assert from 'node:assert/strict'
import test from 'node:test'
import { scan } from '../src/media.js'

test('engine and playback retries are independent and bounded', async (t) => {
  const requests = []
  const failures = []
  const finished = []
  class Worker {
    postMessage({ playback, compatible, file }) {
      requests.push([playback, compatible, !!file])
      const code = failures.shift()
      queueMicrotask(() => this.onmessage({ data: code
        ? { event: 'failure', code }
        : { event: 'done', report: 'complete' } }))
    }
    terminate() { finished.push(this) }
  }
  const previous = { Worker: globalThis.Worker, document: globalThis.document }
  t.after(() => Object.assign(globalThis, previous))
  Object.assign(globalThis, { Worker, document: { createElement: () => ({ getContext: () => ({}) }) } })
  const analyze = () => scan({ file: new Blob(), selection: {} }, new AbortController().signal, () => {})
  failures.push('runtime', 'native')
  assert.equal(await analyze(), 'complete')
  assert.deepEqual(requests, [[false,false,true],[false,true,true],[true,true,false]])
  failures.push('compile', 'compile')
  await assert.rejects(analyze(), { code: 'compile' })
  assert.equal(requests.length, 5)
  for (const code of ['model','integrity','cancel']) {
    failures.push(code)
    await assert.rejects(analyze(), { code })
  }
  assert.equal(requests.length, 8)
  assert.equal(new Set(finished).size, requests.length)
})
