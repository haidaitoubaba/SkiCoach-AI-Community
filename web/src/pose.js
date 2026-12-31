import { center, distance, projection, round } from './math.js'

export const LINKS = [
  [1, 2],
  [1, 3],
  [3, 5],
  [2, 4],
  [4, 6],
  [1, 7],
  [2, 8],
  [7, 8],
  [7, 9],
  [9, 11],
  [8, 10],
  [10, 12]
]

// The working coordinates are pixels, so portrait and landscape footage use
// exactly the same angle definition. `points` are the 13 replay joints.
export function body(points, width, height) {
  if (!points || points.length !== 13 || points.some((p) => !p.every(Number.isFinite))) return null
  const [head, ls, rs, , , , , lh, rh, , , la, ra] = points
  const top = center(ls, rs),
    hips = center(lh, rh),
    boots = center(la, ra)
  if (
    head[2] < 0.4 ||
    [ls, rs, lh, rh, la, ra].some((p) => p[2] <= 0.35) ||
    lh[2] + rh[2] <= 0.8 ||
    la[2] + ra[2] <= 0.76
  )
    return null
  if ([head, ls, rs, lh, rh, la, ra].some((p) => p[0] < 0 || p[0] >= width || p[1] < 0 || p[1] >= height))
    return null
  const size = distance(head, boots) * 1.16
  const pos = center(head, boots)
  const lean = projection(top, boots)
  if (
    size < 16 ||
    size > 0.97 * height ||
    head[1] < size * 0.03 ||
    Math.max(la[1], ra[1]) > height - 0.02 * size ||
    Math.abs(lean) > 78 ||
    distance(top, boots) < 0.4 * size ||
    distance(hips, boots) < 0.18 * size ||
    distance(lh, rh) > 0.65 * size ||
    distance(ls, rs) > 0.75 * size
  )
    return null
  return { points, box: [pos[0], pos[1], size], lean, top, boots, hips }
}

export function normalizedPose(pose, width, height) {
  return {
    p: pose.points.map(([x, y, v]) => [round(x / width, 5), round(y / height, 5), round(v, 2)]),
    lean: round(pose.lean, 2)
  }
}
