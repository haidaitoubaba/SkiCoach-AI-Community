import { check, empty } from './book.js'
import { issue } from './math.js'

const STORE = 'training',
  MEDIA = 'evidence'
let db
async function connect() {
  if (db) return db
  return new Promise((resolve, reject) => {
    const request = indexedDB.open('SkiCoach.Web.3', 1)
    request.onupgradeneeded = () => {
      request.result.createObjectStore(STORE)
      request.result.createObjectStore(MEDIA)
    }
    request.onsuccess = () => {
      const connection = request.result
      connection.onversionchange = () => {
        connection.close()
        db = null
      }
      connection.onclose = () => {
        db = null
      }
      db = connection
      resolve(db)
    }
    request.onerror = request.onblocked = () => reject(issue('storage'))
  })
}
function read(connection, key, store) {
  return new Promise((resolve, reject) => {
    const tx = connection.transaction(store, 'readonly')
    const q = tx.objectStore(store).get(key)
    tx.oncomplete = () => resolve(q.result)
    tx.onabort = () => reject(issue('storage'))
  })
}
export async function openBook() {
  const current = await read(await connect(), 'book', STORE)
  if (!current) return { rev: 0, book: empty() }
  check(current.book)
  return current
}
export async function getEvidence(id) {
  const data = await read(await connect(), id, MEDIA)
  if (!data) return null
  return {
    series: data.series || null,
    photos: data.photos.map((p) => ({
      t: p.t,
      image: p.image || new Blob([p.bytes], { type: 'image/jpeg' })
    })),
    video: data.video || (data.bytes ? new Blob([data.bytes], { type: data.type }) : null)
  }
}

// One transaction publishes a new revision AND its optional stills/movie.
// A stale tab or a full disk must not silently erase another run.
export async function writeBook(rev, book, { attachment, remove, clear = false } = {}) {
  check(book)
  const conn = await connect()
  const current = { rev: rev + 1, book }
  // Some private browser stores accept ArrayBuffers but reject File and
  // Blob. Keep the retry bounded, and retry only a fully aborted transaction.
  if (attachment) {
    const photos = await Promise.all(
      attachment.photos.map(async (p) => ({ t: p.t, bytes: await p.image.arrayBuffer() }))
    )
    attachment = { ...attachment, photos }
  }
  try {
    return await persist(conn, rev, current, attachment, remove, clear)
  } catch (error) {
    if (error.code !== 'storage' || !attachment?.video) throw error
    const { id, photos, video } = attachment
    if (video.size > 64 * 1024 * 1024) throw issue('large')
    const copy = { id, photos, series: attachment.series, type: video.type, bytes: await video.arrayBuffer() }
    return persist(conn, rev, current, copy, remove, clear)
  }
}
function persist(conn, rev, current, attachment, remove, clear) {
  return new Promise((resolve, reject) => {
    const tx = conn.transaction([STORE, MEDIA], 'readwrite')
    const days = tx.objectStore(STORE),
      media = tx.objectStore(MEDIA)
    let error
    tx.oncomplete = () => resolve(current)
    tx.onabort = () => reject(error || issue(tx.error?.name === 'QuotaExceededError' ? 'quota' : 'storage'))
    const q = days.get('book')
    q.onsuccess = () => {
      if ((q.result?.rev ?? 0) !== rev) {
        error = issue('stale')
        tx.abort()
        return
      }
      try {
        if (clear) media.clear()
        if (remove) media.delete(remove)
        if (attachment) media.put(attachment, attachment.id)
        days.put(current, 'book')
      } catch {
        error = issue('storage')
        tx.abort()
      }
    }
  })
}
export function downloadBook(book) {
  const url = URL.createObjectURL(new Blob([JSON.stringify(check(book))], { type: 'application/json' }))
  const a = document.createElement('a')
  a.href = url
  a.download = 'TurnPeek-3-' + new Date().toISOString().slice(0, 10) + '.json'
  document.body.append(a)
  a.click()
  a.remove()
  setTimeout(() => URL.revokeObjectURL(url), 60000)
}
export async function readBackup(file) {
  if (!file || file.size > 20 * 1024 * 1024) throw issue('backup')
  try {
    return check(JSON.parse(await file.text()))
  } catch {
    throw issue('backup')
  }
}
