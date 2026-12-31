// Ski boots, bulky trousers and a bent stance pull a general pose model's
// hips, knees and ankles off the joint in a repeatable way. This linear map
// moves the three leg joints using the rest of the body as reference. It was
// fitted on 569 hand-labelled knee angles from 15 ski videos. With each video
// held out in turn the mean knee-angle error fell from 9.5 to 8.3 degrees
// (6.9 for skiers taller than 150 pixels).
const X = [[-0.02694, -0.03988, 0.0, 0.00608, -0.01349, 0.02398, 0.04284, 0.00962, 0.0, -0.03173, 0.02975, 0.00739, 0.0, 0.0571, -0.00305, 0.02605, 0.00909, -0.02668, 0.0, -0.00048], [0.02102, 0.02057, 0.0, 0.01573, -0.021, 0.01616, 0.00976, -0.00741, 0.0, -0.03152, 0.01939, -0.00631, 0.0, 0.02147, 0.01343, 0.00054, 0.03657, -0.02444, 0.0, 0.01626], [-0.02184, 0.01362, 0.0, 0.0546, -0.01264, 0.01435, -0.03615, 0.03849, 0.0, -0.02458, -0.00055, 0.01242, 0.0, 0.01896, 0.01224, 0.00501, -0.02626, 0.01458, 0.0, -0.00151]]
const Y = [[-0.00074, -0.00913, 0.0, 0.00303, -0.01092, -0.00635, 0.04968, 0.01757, 0.00051, -0.03289, 0.00904, -0.01613, 0.0, -0.01016, -0.00089, -0.00225, 0.01265, -0.02197, 0.00637, -0.00433], [-0.01639, -0.02054, 0.0, 0.00356, 0.00699, 0.06094, -0.01159, 0.00771, -0.00646, -0.01926, 0.0048, 0.01271, 0.0, -0.00585, 0.00777, 0.03679, -0.00763, -0.00562, 0.01241, 0.00773], [-0.03806, 0.00161, 0.0, 0.00092, -0.03561, 0.03029, -0.01488, 0.05728, 0.01654, 0.05308, -0.04906, 0.02342, 0.0, 0.00193, -0.03843, 0.03528, -0.02226, 0.00948, -0.02776, 0.00242]]

// points: the 13 replay joints as [x, y, visibility] in pixels. Returns a copy.
export function fitLegs(points) {
  const out = points.map((p) => p.slice())
  for (const j of [0, 1]) {
    const knee = points[9 + j]
    const size = Math.hypot(points[1 + j][0] - points[11 + j][0], points[1 + j][1] - points[11 + j][1])
    if (!(size > 30 && size < 2000)) continue
    const ids = [1 + j, 7 + j, 9 + j, 11 + j, 2 - j, 8 - j, 10 - j, 12 - j]
    const base = [...ids.map((k) => [points[k][0] - knee[0], points[k][1] - knee[1]]), [0, size], [points[0][0] - knee[0], points[0][1] - knee[1]]].map(([x, y]) => [x / size, y / size])
    const near = Math.min(2, 125 / size)
    const v = [...base, ...base.map(([x, y]) => [x * near, y * near])]
    ;[7 + j, 9 + j, 11 + j].forEach((k, row) => {
      let dx = 0,
        dy = 0
      for (let f = 0; f < 20; f++) {
        dx += v[f][0] * X[row][f]
        dy += v[f][1] * Y[row][f]
      }
      out[k][0] += dx * size
      out[k][1] += dy * size
    })
  }
  return out
}
