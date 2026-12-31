import test from 'node:test'
import assert from 'node:assert/strict'

// The engine module pulls in the browser runtime, so only its file reader is tested here.
const { readPart } = await import('../src/engine.js').catch(() => ({}))

test('a file part is read whole whether or not the host compresses it', { skip: !readPart }, async () => {
  const data = new Uint8Array(5000).map((_, i) => i % 251)
  const seen = []
  const plain = await readPart(new Response(data), 'a', data.length, (name, n) => seen.push(n))
  assert.deepEqual(plain, data)
  assert.equal(seen.at(-1), data.length)
  // A compressed transfer: the body is already decoded and must not be locked before it is read.
  const packed = new Response(data, { headers: { 'content-encoding': 'gzip', 'content-length': '900' } })
  assert.deepEqual(await readPart(packed, 'b', data.length, () => {}), data)
  await assert.rejects(readPart(new Response(data.subarray(0, 100)), 'c', data.length, () => {}), { code: 'model' })
  await assert.rejects(readPart(new Response(data), 'd', 100, () => {}), { code: 'integrity' })
})
