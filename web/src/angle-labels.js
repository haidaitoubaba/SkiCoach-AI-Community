import { clamp } from './math.js'

// Use the same screen ordering as projected(): order by boot, not by knee.
// Label payloads are the measured values also used for CSV and the live tiles.
export function jointTags(points, values, width, height, selected) {
  if (!points || !values) return []
  const left = points[11][0] < points[12][0] ? 0 : 1
  const tags = []
  for (const [j, side, sign] of [[left,'L',-1],[1-left,'R',1]]) {
    let lastY = 20
    for (const [part, id] of [['hip',7+j],['knee',9+j]]) {
      const key = part + side
      const [x,y] = points[id]
      if (!Number.isFinite(values[key]) || x < 0 || x > width || y < 0 || y > height) continue
      const anchor = sign < 0 ? Math.min(points[9][0],points[10][0],points[7][0],points[8][0])
        : Math.max(points[9][0],points[10][0],points[7][0],points[8][0])
      const u = clamp(anchor + sign * 119, 88, width - 88)
      const v = clamp(y, lastY + 66, height - (part === 'hip' ? 150 : 83))
      lastY = v
      tags.push({key, part, x, y, u, v, selected:key === selected, degrees:values[key]})
    }
  }
  // In full view a skier near a border may leave no room on that side.
  // Stack colliding labels, preserving a leader back to each joint.
  for (let i = 0; i < tags.length; i++) {
    const t = tags[i]
    const taken = y => tags.slice(0,i).some(p => Math.abs(p.u-t.u)<170 && Math.abs(p.v-y)<63)
    if (taken(t.v)) {
      for (let shift = 65; shift < height; shift += 65) {
        const y = [t.v-shift,t.v+shift].find(b=>b>95 && b<height-80 && !taken(b))
        if (y != null) {t.v = y;break}
      }
    }
  }
  return tags
}

export function paintAngles(g, points, model) {
  const {values, labels, metric, turn, lean, show} = model
  if (!show) return
  const w = g.canvas.width, h = g.canvas.height
  g.save()
  g.font = 'bold 29px system-ui, sans-serif'
  g.textBaseline = 'middle'
  const badge = (text,x,y,width,color='#ffffff',reversed=false) => {
    g.fillStyle = reversed ? '#ffce70' : 'rgba(6,34,45,.92)'
    g.beginPath()
    if (g.roundRect) g.roundRect(x,y,width,54,11)
    else g.rect(x,y,width,54)
    g.fill()
    g.fillStyle = reversed ? '#06222d' : color
    g.textAlign = 'center'
    g.fillText(text,x+width/2,y+27,width-17)
  }
  badge(lean,14,14,Math.min(322,g.measureText(lean).width+34))
  if (turn) {
    const size = Math.min(380,g.measureText(turn).width+34)
    badge(turn,w-size-14,14,size,'#ffdf9b')
  }
  const tags = jointTags(points, values, w, h, metric)
  if(model.natural) {
    for (const t of tags.filter(t=>t.part==='knee')) {
      const left=t.key==='kneeL'
      badge(Math.round(t.degrees)+'°',clamp(t.x+(left?-130:20),5,w-115),clamp(t.y-30,76,h-60),110)
    }
    g.restore()
    return
  }
  for (const t of tags) {
    g.beginPath()
    g.moveTo(t.x,t.y)
    g.lineTo(t.u,t.v)
    g.strokeStyle='#0a2535'
    g.lineWidth=6
    g.stroke()
    g.strokeStyle=t.part==='knee'?'#ffd078':'#90f3eb'
    g.lineWidth=3
    g.stroke()
  }
  for (const t of tags) {
    badge(labels[t.part]+' '+t.degrees.toFixed(1)+'°',t.u-81,t.v-27,162,
      t.part==='knee'?'#ffda87':'#9df9ed',t.selected)
  }
  g.restore()
}
