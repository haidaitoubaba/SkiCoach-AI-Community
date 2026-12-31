import {T} from './ui.js'
export const anchorHTML=()=>`<details class="lab-gloss"><summary>${T('跟错人或有遮挡？修正跟踪','Wrong skier or obstruction? Correct tracking')}</summary>
<p>${T('暂停后点身体中心，填人物占画面高度的百分比，记录位置。约每半秒补一个点。只修正附近取景，不补造关节。','Pause and tap the center of the skier. Enter height as a percentage of the frame. Add a point about every half second. This adjusts nearby crops only.')}</p>
<label>${T('人物高度 / 画面高度','Skier height / frame height')} <input type="number" min="3" max="90" value="25" id="anchor-size"> %</label>
<button type="button" class="btn small" id="anchor-add">${T('记录所点位置','Use selected point')}</button>
<p>${T('遮挡时拖到开始和结束处，各点一次。区间内不测量。','For an obstruction, mark its start and end. No measurements are made inside.')}</p>
<button type="button" class="btn small" id="omit">${T('标记遮挡开始','Start exclusion')}</button>
<div id="anchor-list"></div><p role="status" id="anchor-msg"></p></details>`
export function bindAnchors(s,player){
  const get=k=>document.getElementById(k),message=get('anchor-msg')
  s.anchors??=[];s.exclusions??=[]
  function refresh(){
    const list=get('anchor-list')
    list.replaceChildren()
    for(const arr of [s.anchors,s.exclusions])arr.forEach((a,j)=>{
      const el=document.createElement('button')
      el.className='text-link'
      el.textContent=(a.size?T('位置 ','Position ')+a.t.toFixed(2)+' s · '+Math.round(100*a.size)+'%':T('遮挡 ','Excluded ')+a[0].toFixed(2)+'–'+a[1].toFixed(2)+' s')+T(' · 移除',' · Remove')
      el.onclick=()=>{arr.splice(j,1);refresh()}
      list.append(el)
    })
  }
  get('anchor-add').onclick=()=>{
    const size=get('anchor-size').valueAsNumber/100
    if(!s.seed || !(size>=.03&&size<=.90)){message.textContent=T('点身体中心并填写 3–90%。','Tap the center and enter 3–90%.');return}
    s.anchors=s.anchors.filter(a=>Math.abs(a.t-s.seed.t)>.015)
    s.anchors.push({...s.seed,size});s.anchors.sort((a,b)=>a.t-b.t)
    s.seed=player.seed=null;player.draw();get('target').replaceChildren()
    message.textContent='';refresh()
  }
  let from=null
  const button=get('omit'),reset=button.textContent
  button.onclick=()=>{
    player.stop()
    if(from===null){from=player.time;button.textContent=T('标记遮挡结束','End exclusion');return}
    if(player.time>from)s.exclusions.push([from,player.time])
    else message.textContent=T('结束须晚于开始，请重选。','End must follow start. Try again.')
    from=null;button.textContent=reset;refresh()
  }
  refresh()
}
