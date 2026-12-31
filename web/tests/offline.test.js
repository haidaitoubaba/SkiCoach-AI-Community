import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { createHash, webcrypto } from 'node:crypto'
import { runInNewContext } from 'node:vm'

const worker = readFileSync(new URL('../src/offline.worker.js', import.meta.url), 'utf8')
const scope = 'https://ski.example/review/'
const files = { 'index.html': 'Example', 'scan.js': 'script', 'pose.tflite': 'model' }
const data = Object.fromEntries(
  Object.entries(files).map(([k, v]) => [k, createHash('sha256').update(v).digest('hex')])
)
function fixture() {
  const handlers = {},
    stores = new Map(),
    requests = []
  const network = { ...files }
  const self = {
    registration: { scope },
    addEventListener(name, fn) {
      handlers[name] = fn
    },
    async skipWaiting() {},
    clients: { async claim() {} }
  }
  const caches = {
    has: (key) => stores.has(key),
    keys: () => Array.from(stores.keys()),
    delete: (key) => stores.delete(key),
    async open(key) {
      if (!stores.has(key)) stores.set(key, new Map())
      const items = stores.get(key)
      return {
        match: (url) => items.get(url)?.clone(),
        put: (url, response) => items.set(url, response)
      }
    }
  }
  runInNewContext(worker, {
    Response,
    URL,
    crypto: webcrypto,
    self,
    caches,
    HASHES: data,
    BUILD: 'test',
    PAGES: { 'index.html': files['index.html'] },
    async fetch(url) {
      assert.ok(url.startsWith(scope))
      const file = url.slice(scope.length)
      requests.push(file)
      return new Response(network[file])
    }
  })
  async function dispatch(event, payload = {}) {
    let pending
    handlers[event]({
      ...payload,
      waitUntil: (task) => {
        pending = task
      }
    })
    await pending
  }
  async function check(repair = false) {
    let answer
    await dispatch('message', {
      source: { url: scope },
      data: { type: 'ski-check-offline', repair },
      ports: [
        {
          postMessage: (r) => {
            answer = r.ok
          },
          close() {}
        }
      ]
    })
    return answer
  }
  const key = 'ski-web-assets:' + scope + ':test'
  return {
    check,
    network,
    requests,
    stores,
    files: () => stores.get(key),
    install: () => dispatch('install')
  }
}

test('an offline check is local and can repair a missing model without fetching the rest', async () => {
  const f = fixture()
  await f.install()
  assert.deepEqual(f.requests, ['scan.js', 'pose.tflite'])
  assert.equal(await f.check(), true)
  f.files().delete(scope + 'pose.tflite')
  f.requests.length = 0
  assert.equal(await f.check(), false)
  assert.deepEqual(f.requests, [])
  assert.equal(await f.check(true), true)
  assert.deepEqual(f.requests, ['pose.tflite'])
  assert.equal(await f.check(), true)
})

test('invalid cached bytes and bad downloads never appear ready, even with the right file count', async () => {
  const f = fixture()
  await f.install()
  f.files().set(scope + 'pose.tflite', new Response('wrong'))
  assert.equal(f.files().size, 3)
  assert.equal(await f.check(), false)
  f.network['pose.tflite'] = 'not the model'
  assert.equal(await f.check(true), false)
  assert.equal(await f.check(), false)
  f.network['pose.tflite'] = files['pose.tflite']
  assert.equal(await f.check(true), true)
  f.stores.clear()
  assert.equal(await f.check(), false)
  assert.equal(f.stores.size, 0)
  assert.equal(await f.check(true), true)
  assert.equal(f.files().size, 3)
})

test('failed installation leaves a previous release and unrelated caches unchanged', async () => {
  const f = fixture()
  const old = new Map([['keep', 'previous']])
  f.stores.set('ski-web-assets:' + scope + ':prev', old)
  f.stores.set('other', new Map())
  f.network['pose.tflite'] = 'bad'
  await assert.rejects(f.install(), /Unexpected response/)
  assert.equal(f.files(), undefined)
  assert.equal(f.stores.size, 2)
  assert.equal(f.stores.get('ski-web-assets:' + scope + ':prev'), old)
  assert.equal(old.get('keep'), 'previous')
})
