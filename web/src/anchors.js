export function anchorAt(list,t,w,h){
  if(!list?.length)return null
  const k=list.findIndex(a=>a.t>=t)
  const left=k<=0?list[k<0?list.length-1:0]:list[k-1],right=k<0?left:list[k]
  const near=Math.abs(t-left.t)<Math.abs(right.t-t)?left:right
  if(Math.abs(t-near.t)>.55)return null
  const part=right.t-left.t
  const u=part>0&&part<=1.1?(t-left.t)/part:near===left?0:1
  const mix=key=>left[key]*(1-u)+right[key]*u
  return {box:[mix('x')*w,mix('y')*h,mix('size')*h],observed:true}
}
