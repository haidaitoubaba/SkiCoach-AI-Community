export const clamp = (x, a, b) => Math.min(b, Math.max(a, x))
export const round = (x, places = 3) => Math.round(x * 10 ** places) / 10 ** places
export const mean = (xs) => (xs.length ? xs.reduce((a, b) => a + b, 0) / xs.length : null)
export const median = (xs) => {
  if (!xs.length) return null
  const sorted = [...xs].sort((a, b) => a - b)
  const i = Math.floor(sorted.length / 2)
  return sorted.length % 2 ? sorted[i] : (sorted[i - 1] + sorted[i]) / 2
}
export const range = (n) => Array.from({ length: n }, (_, i) => i)
export function spans(rows, test) {
  const out = []
  let start = -1
  for (let i = 0; i <= rows.length; i++) {
    if (i < rows.length && test(rows[i], i)) {
      if (start < 0) start = i
    } else if (start >= 0) {
      out.push([start, i])
      start = -1
    }
  }
  return out
}
export const maxGap = (gaps) => gaps.reduce((n, [a, b]) => Math.max(n, b - a), 0)
export const pairs = (xs) => xs.slice(1).map((x, i) => [xs[i], x])
export function issue(code) {
  return Object.assign(new Error(code), { code })
}
export function fit(width, height, size) {
  const ratio = Math.min(1, size / Math.max(width, height))
  return { width: Math.max(1, Math.round(width * ratio)), height: Math.max(1, Math.round(height * ratio)) }
}
export const center = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]
export const distance = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1])
export const projection = (top, boots) => (Math.atan2(top[0] - boots[0], boots[1] - top[1]) * 180) / Math.PI
