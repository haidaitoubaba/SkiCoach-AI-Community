// An explicit user opt-in registers this worker. Never put a user-selected
// movie, account, history or other page into the application cache.
/* global HASHES, BUILD, PAGES */
const prefix = 'ski-web-assets:' + self.registration.scope + ':'
const key = prefix + BUILD
const urls = new Map(Object.keys(HASHES).map((name) => [new URL(name, self.registration.scope).href, name]))

// Some static hosts redirect documents to these equivalent paths.
const root = self.registration.scope
const aliases = new Map([
  [root, 'index.html'],
  [new URL('manual', root).href, 'manual.html']
])
// The public host can decorate HTML per request. Cache the exact two
// documents shipped with this worker, never a login or personalized page.
// The same manifest check still covers every offline response.
async function fetchAsset(url, name) {
  if (Object.hasOwn(PAGES, name)) {
    return new Response(PAGES[name], {
      headers: { 'Content-Type': 'text/html; charset=utf-8', 'Referrer-Policy': 'no-referrer' }
    })
  }
  return fetch(url, { cache: 'reload', redirect: 'error', mode: 'same-origin' })
}
async function valid(response, name) {
  if (!response?.ok) return false
  const digest = await crypto.subtle.digest('SHA-256', await response.arrayBuffer())
  const hex = Array.from(new Uint8Array(digest), (x) => x.toString(16).padStart(2, '0')).join('')
  return hex === HASHES[name]
}

async function putAsset(store, url, name) {
  const fresh = await fetchAsset(url, name)
  if (!(await valid(fresh.clone(), name))) throw Error('Unexpected response for ' + name)
  await store.put(url, fresh)
}

async function populate() {
  const store = await caches.open(key)
  try {
    for (const [url, name] of urls) await putAsset(store, url, name)
    await self.skipWaiting()
  } catch (e) {
    await caches.delete(key)
    throw e
  }
}

// A worker can outlive its cache. The active worker owns the list and
// hashes for its exact build. No user-supplied URL or file is accepted.
async function inspect(repair) {
  if (!repair && !(await caches.has(key))) return false
  const store = await caches.open(key)
  const matches = async (url, name) => {
    try {
      return await valid(await store.match(url, { ignoreVary: true }), name)
    } catch {
      return false
    }
  }
  for (const [url, name] of urls) {
    if (await matches(url, name)) continue
    if (!repair) return false
    await putAsset(store, url, name)
    if (!(await matches(url, name))) return false
  }
  return await caches.has(key)
}
self.addEventListener('message', (event) => {
  const port = event.ports[0]
  if (!port || event.data?.type !== 'ski-check-offline' || !event.source?.url?.startsWith(root)) return
  event.waitUntil(
    inspect(event.data.repair === true)
      .catch(() => false)
      .then((ok) => {
        port.postMessage({ ok })
        port.close()
      })
  )
})
self.addEventListener('install', (e) => e.waitUntil(populate()))
self.addEventListener('activate', (e) =>
  e.waitUntil(
    (async () => {
      for (const name of await caches.keys())
        if (name.startsWith(prefix) && name !== key) await caches.delete(name)
      await self.clients.claim()
    })()
  )
)
self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET') return
  const url = new URL(e.request.url)
  if (url.origin !== self.location.origin) return
  url.hash = ''
  if (e.request.mode === 'navigate') url.search = ''
  const alias = aliases.get(url.href)
  const name = alias ? new URL(alias, root).href : url.href
  if (urls.has(name))
    e.respondWith(
      (async () => {
        const cached = await (await caches.open(key)).match(name, { ignoreVary: true })
        return cached || fetch(e.request)
      })()
    )
})
