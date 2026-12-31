import { clamp, center, distance, median } from './math.js'
import { phaseIndex, stages, overlap, timeOf } from './kinematics.js'

export function bestMatch(a, options, sameFile) {
  if (!a) return
  const fraction = t => (t.peak - t.a) / (t.b - t.a)
  const cost = t => Math.abs(Math.log(t.duration / a.duration)) +
    Math.abs(fraction(t) - fraction(a)) + 2 * (1 - t.coverage/100) + (t.span ? 0 : 0.5)
  return options.filter(t=>t.side===a.side && (!sameFile || !overlap(a,t)))
    .sort((x,y)=>Number(!!y.span)-Number(!!x.span) || cost(x)-cost(y))[0]
}

// Same midpoint boundaries used by phaseStats. Keep the peak inside shaping.
export function edges(t) {
  const points = stages.map(f=>phaseIndex(t,f))
  return [t.a,...points.slice(1).map((v,j)=>clamp(Math.floor((v+points[j])/2)+1,t.a+j+1,t.b-4+j)),t.b]
}
export function mapping(t, phased = true) {
  const e = edges(t)
  for(let j=1;j<5;j++) e[j]=clamp(e[j],e[j-1]+1,t.b-5+j)
  const timed = t.b-t.a
  const parts = e.map((v,i)=>phased ? i/5 : (v-t.a)/timed)
  const part = p => clamp(parts.findLastIndex(x=>x<=p),0,4)
  function sample(p) {
    const j = part(p)
    return clamp(e[j] + (e[j+1]-e[j])*(p-parts[j])/(parts[j+1]-parts[j]), t.a, t.b-0.000001)
  }
  function progress(i) {
    if (i >= t.b) return 1
    const j = clamp(e.findLastIndex(v=>v<=i),0,4)
    return parts[j]+(i-e[j])/Math.max(1,e[j+1]-e[j])*(parts[j+1]-parts[j])
  }
  return {phased,e,parts,part,sample,progress,index:p=>Math.floor(sample(p)+1e-8)}
}

export function turnClock(turns, phased) {
  const maps = turns.map(t=>mapping(t,phased))
  const durations = Array.from({length:5},(_,i)=>phased ?
    Math.max(...turns.map((t,k)=>t.duration*(maps[k].e[i+1]-maps[k].e[i])/(t.b-t.a)),0.001)
    : Math.max(...turns.map(t=>t.duration))/5)
  const cumulative = [0]
  for (const v of durations) cumulative.push(cumulative.at(-1)+v)
  return { maps, duration:cumulative[5],
    seconds(p) {
      const j = clamp(Math.floor(p*5),0,4)
      return cumulative[j]+(p*5-j)*durations[j]
    },
    progress(sec) {
      const j=clamp(cumulative.findLastIndex(v=>v<=sec),0,4)
      return clamp((j+(sec-cumulative[j])/durations[j])/5,0,1)
    }
  }
}

export function markedTurns(text,r) {
  const lines=text.trim().split(/\n+/)
  if (!text.trim() || lines.length>200) throw Error('ranges')
  let end=r.start
  return lines.map((s,j)=>{
    const pair=s.trim().split(/[\s,，]+/).map(Number)
    const [start,stop]=pair
    if (pair.length!==2 || !pair.every(Number.isFinite) || start<end-0.00001 ||
        stop>r.end+0.00001 || stop-start<0.99999) throw Error('ranges')
    end=stop
    const at=time=>clamp(Math.ceil((time-r.start)*r.fps-1e-4),0,r.records.length)
    const a=at(start), b=at(stop), valid=[]
    let gap=0, lost=0
    for(let i=a;i<b;i++){
      const row=r.records[i]
      if(row.p && Number.isFinite(row.lean)) {valid.push(i); lost=0}
      else gap=Math.max(gap,++lost)
    }
    if (valid.length<5 || valid.length<(b-a)*.7 || gap>r.fps*.5) throw Error('visibility')
    const peak=valid.reduce((x,y)=>Math.abs(r.records[x].lean)>=Math.abs(r.records[y].lean)?x:y)
    const side=Math.sign(r.records[peak].lean)
    const clear=Math.abs(r.records[peak].lean)>=10 &&
      valid.filter(i=>side*r.records[i].lean>0).length>=valid.length*.75 && peak-a>=2 && b-peak>2
    return {number:j+1,a,b,peak,start,end:stop,side,duration:stop-start,coverage:Math.floor(valid.length*100/(b-a)),
      gap:gap/r.fps,state:'edited',span:clear && !gap ? [stop-start,stop-start] : null}
  })
}

export function onset(t,frames,key,threshold) {
  for(let i=t.a;i+2<t.b;i++) {
    if([0,1,2].every(n=>Number.isFinite(frames[i+n]?.[key]) && frames[i+n][key]>=threshold))
      return {index:i,bound:i===t.a || !Number.isFinite(frames[i-1]?.[key]),pct:100*(i-t.a)/(t.b-t.a)}
  }
}
export function localSize(d,i) {
  const sizes=[]
  for(const row of d.records.slice(Math.max(0,i-2),i+3)){
    if(!row.p || ![1,2,7,8,9,10,11,12].every(n=>row.p[n][2]>=.55))continue
    const p=row.p.map(([x,y])=>[x*d.width,y*d.height])
    const trunk=distance(center(p[1],p[2]),center(p[7],p[8]))
    sizes.push(trunk+(distance(p[7],p[9])+distance(p[8],p[10])+distance(p[9],p[11])+distance(p[10],p[12]))/2)
  }
  return median(sizes)
}
export function windowStats(t,frames,k,j) {
  const e=edges(t), start=e[j], n=e[j+1]-start
  const xs=frames.slice(start,start+n).map(row=>row[k]).filter(Number.isFinite)
  return {n,count:xs.length,median:xs.length>=Math.max(4,n*.7)?median(xs):null}
}
export function sessionDay(date,turns,frames,traces) {
  const metric=(t,k)=>{
    const e=edges(t),xs=frames.slice(e[2],e[3]).map(v=>v[k]).filter(Number.isFinite)
    return xs.length>=Math.max(4,.4*(e[3]-e[2])) ? median(xs) : null
  }
  return {schema:'ski-day-1',date,sides:[-1,1].map(side=>{
    const group=turns.filter(t=>t.span && t.side===side)
    return [t=>t.duration,t=>traces.get(t)?.pct,...['convergence','outsideGap','innerShin'].map(k=>t=>metric(t,k))]
      .map(fn=>{const xs=group.map(fn).filter(Number.isFinite);return {n:xs.length,v:xs.length>=2?+median(xs).toFixed(2):null}})
  })}
}
export function isDay(d) {
  return d?.schema==='ski-day-1' && typeof d.date==='string' && /^\d{4}-\d{2}-\d{2}$/.test(d.date) &&
    Number.isFinite(Date.parse(d.date)) && new Date(d.date).toISOString().slice(0,10)===d.date &&
    Array.isArray(d.sides) && d.sides.length===2 && d.sides.every(s=>Array.isArray(s)&&s.length===5 &&
    s.every(x=>Number.isInteger(x?.n)&&x.n>=0&&x.n<=10000&&(x.n<2?x.v===null:Number.isFinite(x.v)&&Math.abs(x.v)<1000)))
}
