import { distance, median } from './math.js'

// Similarity from current image to a previous keyframe. Hold out every
// fifth correspondence, including when selecting the consensus set.
export function applyFit([a,b,x,y],[u,v]){
  return [a*u-b*v+x,b*u+a*v+y]
}
export function compose([a,b,x,y],[c,d,u,v]){
  return [a*c-b*d,a*d+b*c,a*u-b*v+x,b*u+a*v+y]
}
function fit(points){
  const means=[0,1,2,3].map(k=>points.reduce((s,p)=>s+p[k],0)/points.length)
  const [u,v,x,y]=means
  let a=0,b=0,total=0
  for(const [r,s,i,j] of points){
    a+=(r-u)*(i-x)+(s-v)*(j-y)
    b+=(r-u)*(j-y)-(s-v)*(i-x)
    total+=(r-u)**2+(s-v)**2
  }
  if(total<100)return null
  a/=total;b/=total
  return [a,b,x-a*u+b*v,y-b*u-a*v]
}
export function consensus(points){
  if(points.length<10)return null
  const hold=points.filter((_,i)=>i%5===0),train=points.filter((_,i)=>i%5!==0)
  const error=(m,p)=>distance(applyFit(m,p),p.slice(2))
  let best=[]
  for(let i=0;i<Math.min(train.length*3,150);i++){
    const m=fit([train[i%train.length],train[(i*23+7+Math.floor(i/train.length))%train.length]])
    if(!m)continue
    const good=train.filter(p=>error(m,p)<1.6)
    if(good.length>best.length)best=good
  }
  if(best.length<6 || best.length<.7*train.length)return null
  const model=fit(best)
  if(!model || Math.abs(Math.hypot(...model.slice(0,2))-1)>.12 || Math.abs(model[1])>.15)return null
  const errors=hold.map(p=>error(model,p))
  if(median(errors)>1.4 || errors.filter(x=>x<2).length<.7*errors.length)return null
  return {model,residual:median(errors)}
}
function search(a,b,w,h,x,y,r){
  let best=Infinity,second=Infinity,match
  for(let j=Math.max(3,y-r);j<=Math.min(h-4,y+r);j++)
    for(let i=Math.max(3,x-r);i<=Math.min(w-4,x+r);i++){
      let score=0
      for(let v=-2;v<=2&&score<second;v++)for(let u=-2;u<=2;u++)
        score+=Math.abs(a[(y+v)*w+x+u]-b[(j+v)*w+i+u])
      if(score<best){second=best;best=score;match=[i,j]}else second=Math.min(second,score)
    }
  return best<430 && best<second*.9 ? match:null
}
export function register(a,b,w,h,omit,r=10){
  const pairs=[]
  for(let y=6;y<h-6;y+=9)for(let x=6;x<w-6;x+=9){
    if(omit && (Array.isArray(omit[0])?omit:[omit]).some(o=>Math.abs(x-o[0])<o[2]*.75 && Math.abs(y-o[1])<o[2]))continue
    const p=y*w+x
    if(Math.abs(a[p-2]-a[p+2])+Math.abs(a[p-2*w]-a[p+2*w])<32)continue
    const q=search(a,b,w,h,x,y,r)
    if(!q)continue
    const back=search(b,a,w,h,...q,r)
    if(back&&distance(back,[x,y])<=1.4)pairs.push([...q,x,y])
  }
  return consensus(pairs)
}
