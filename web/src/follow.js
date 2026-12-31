import { clamp, distance } from './math.js'
import { position } from './motion.js'
import { nearestIndex, timeOf } from './kinematics.js'

const mix = (a, b, u) => a + (b - a) * u
const blend = (a, b, u) => ({
  origin: a.origin.map((v, j) => mix(v, b.origin[j], u)),
  size: mix(a.size, b.size, u)
})

// Smooth only the virtual camera. A symmetric filter avoids tracking lag,
// and deterministic lookups give the same framing after a seek or a loop.
export function followTrack({ records, width, height, fps }) {
  const raw = records.map(r => {
    if (!r.p) return null
    const p = position(r.p, width, height)
    return p.size >= 12 ? p : null
  })
  const track = raw.slice()
  let prev = -1
  for (let i = 0; i <= raw.length; i++) {
    if (i < raw.length && !raw[i]) continue
    const a = raw[prev], b = raw[i]
    for (let j = prev + 1; j < i; j++) {
      if (a && b && i - prev <= fps * 0.6)
        track[j] = blend(a, b, (j - prev) / (i - prev))
      else if (a && j - prev <= fps * 0.3) track[j] = a
      else if (b && i - j <= fps * 0.3) track[j] = b
    }
    prev = i
  }
  const radius = Math.ceil(fps * 0.55)
  const camera = track.map((_, i) => {
    let x = 0, y = 0, size = 0, panWeight = 0, zoomWeight = 0
    for (let j = Math.max(0, i - radius); j <= Math.min(track.length - 1, i + radius); j++) {
      const p = track[j]
      if (!p) continue
      const dt = (i - j) / fps
      const pan = Math.exp(-0.5 * (dt / 0.095) ** 2)
      const zoom = Math.exp(-0.5 * (dt / 0.22) ** 2)
      x += p.origin[0] * pan
      y += p.origin[1] * pan
      size += p.size * zoom
      panWeight += pan
      zoomWeight += zoom
    }
    if (!panWeight) return null
    return { origin: [x / panWeight, y / panWeight], size: size / zoomWeight,
      strength: Math.min(1, panWeight / (fps * 0.115)) }
  })

  // Work in body-relative coordinates so the camera pan never delays the pose.
  let filtered
  function soften() {
    return records.map((r,i)=>{
      if(!raw[i] || !raw[i-1] || !raw[i+1]) return r
      const group=[i-1,i,i+1]
      const side=n=>Math.sign(records[n].p[11][0]-records[n].p[12][0])
      if(group.some(n=>side(n)!==side(i) || Math.abs(timeOf(records[n])-timeOf(r))>1.55/fps ||
          distance(raw[i].origin,raw[n].origin)>raw[i].size*.75))return r
      const w=Math.exp(-.5/(fps*.061)**2)
      const p=r.p.map((pt,j)=>{
        if(group.some(n=>records[n].p[j][2]<.55))return pt
        const smooth=(k,dim)=>{
          const [a,b,c]=group.map(n=>(records[n].p[j][k]*dim-raw[n].origin[k])/raw[n].size)
          if(Math.max(Math.abs(a-b),Math.abs(c-b))>.24)return pt[k]
          const mid=clamp(b,Math.min(a,c),Math.max(a,c))
          const v=(w*(a+c)+.55*b+.45*mid)/(1+2*w)
          return (raw[i].origin[k]+(b+clamp(v-b,-.035,.035))*raw[i].size)/dim
        }
        return [smooth(0,width),smooth(1,height),pt[2]]
      })
      return {...r,p}
    })
  }
  return (t, index, natural=false) => {
    if(natural && !filtered) filtered=soften()
    const display=natural?filtered:records
    const near = nearestIndex(records, t)
    const l = clamp(timeOf(records[near]) > t ? near - 1 : near, 0, records.length - 1)
    const h = Math.min(l + 1, records.length - 1)
    const a = display[l], b = display[h], gap = timeOf(b) - timeOf(a)
    const u = gap > 0 ? clamp((t - timeOf(a)) / gap, 0, 1) : 0
    const left = camera[l], right = camera[h]
    const frame = left && right ? blend(left, right, u) : left || right ? { ...(left || right) } : null
    if (left || right) frame.strength = mix(left?.strength || 0, right?.strength || 0, u)
    const row = display[index ?? near]
    // Move the overlay with the source frame, never generate readings or
    // bridge a missing pose, a large discontinuity or a clamped sample.
    if (!row.p || !raw[l] || !raw[h] || (index != null && index !== near) || u === 0 || u === 1 ||
        gap > 1.6 / fps || distance(raw[l].origin, raw[h].origin) > Math.max(raw[l].size, raw[h].size))
      return { frame, row }
    const p = row.p.map((pt,j) => {
      const x = a.p[j], y = b.p[j]
      if (x[2] < 0.55 || y[2] < 0.55 || (a.p[11][0]-a.p[12][0])*(b.p[11][0]-b.p[12][0])<0) return pt
      return [mix(x[0], y[0], u), mix(x[1], y[1], u), pt[2]]
    })
    return { frame, row: { ...row, p } }
  }
}
