import { issue } from './math.js'

// Hash every byte in bounded chunks. Do not use the file's name, date or
// location to associate an old turn with a newly selected video.
export async function fileId(file, signal) {
  if (!file?.size || !crypto.subtle) throw issue('identify')
  const step = 4 * 1024 * 1024
  const hashes = new Uint8Array(32 * Math.ceil(file.size / step))
  for (let i = 0; i * step < file.size; i++) {
    signal?.throwIfAborted()
    const bytes = await file.slice(i * step, (i + 1) * step).arrayBuffer()
    const hash = await crypto.subtle.digest('SHA-256', bytes)
    hashes.set(new Uint8Array(hash), i * 32)
  }
  const result = await crypto.subtle.digest('SHA-256', hashes)
  return Array.from(new Uint8Array(result), (x) => x.toString(16).padStart(2, '0')).join('')
}
