import {T} from './ui.js'
import {attachClip} from './clip-loop.js'
import {sourceLinks} from './international.js'

export function drills(){
 const items=[
 ['REI','2meM_g2BY-8',48,54,T('轻内脚','Light inside ski'),T('能稳定平行转弯，再尝试。弯中让内脚轻一点，两板留在雪面，换向后换脚。','For comfortable parallel turns. Soften the inside foot through the arc, skim the snow with both skis, then switch feet.')],
 ['PSIA-AASI Central','1127677454',22,36,T('鹳式转弯','Stork turns'),T('适合已能单脚平衡的进阶者。只抬内板板尾，板尖贴雪，换弯前放回。','Advanced balance. Keep the inside tip down, lift the tail and put it down before changing turns.'),'10d9457280',['NZSIA','RSfK6s74mjk',10,18]],
 ['CSIA · Consolidation','ylu4kEyr60k',47,57,T('腿部转向','Braquage'),T('已能双向侧滑时再练。保持胸口相对稳定，双脚带板一起转向另一侧。','For confident side slippers. Keep the chest quiet while turning both legs together.')],
 ['PSIA-AASI Central','1127677278',12,23,T('侧滑与停稳','Sideslip and stop'),T('仅限会侧滑且能随时停稳。横板一起松刃，短滑后一起立刃停住，换侧重复。','Only if you can stop on demand. Release both edges, slip briefly, set both edges to stop and repeat on the other side.'),'754d6f0a09'],
 ['skiracecoach','fksWaTn9OzU',2,14,T('轮滑式转弯','Rollerblade turns'),T('适合能稳定控速的进阶者。看小腿一起向另一侧倾斜，不必模仿低蹲。','For confident speed control. Roll both lower legs together. Skip the low tuck.')],
 ['Graham Bell · Decathlon','XKQRJvtxpCM',13,20,T('踩单车','Pedalling'),T('平行弯中一腿逐渐收短，另一腿逐渐伸长，换弯时左右交换。','In parallel turns, shorten one leg while lengthening the other. Reverse roles at the next turn.')],
 ['TDK Skiracing','XAzTOvZ3kR0',48,55,T('跟滑练圆弯（犁式）','Follow round wedge turns'),T('有同伴且能独立停稳时，保持充足距离，看前面的人在哪里开始转，再沿弧线跟上。','With a partner and reliable stopping, leave ample room. Watch where the leader turns and follow the arc.')],
 ['Tom Gellie · Carv','ZcgSSv9W-MY',47,53,T('等节拍连续弯','Rhythm turns'),T('每次换弯数一拍，“一、二”交替。保持熟悉的弯幅，不要为赶拍加速。','Count one, two at successive changes. Keep your usual turn shape and speed.')],
 ['PSIA-AASI','6FR7I9hvJ2k',32,39,T('点杖时机','Pole timing'),T('适合已有点杖基础的雪友。看杖尖何时触雪，再看下一次换向，左右轻点。','For those already using poles. Watch the touch relative to the next transition and alternate gentle touches.')]
 ]
 return items.map(([org,id,start,end,name,cue,hash,backup],i)=>({org,id,start,end,name,cue,hash,number:i+1,platform:hash?'Vimeo':'YouTube',backup}))
}
export function playDrill(node,index,second=false){
 const item=drills()[index]
 if(!item)return
 const [org,id,start,end]=second?item.backup:[item.org,item.id,item.start,item.end]
 const c=second?{org,id,start,end,platform:'YouTube'}:item
 const {embed,original}=sourceLinks(c)
 node.innerHTML=`<section class="movie"><div class="lab-split"><strong>#${String(item.number).padStart(2,'0')} · ${item.name}</strong><button class="btn small" data-close>${T('关闭','Close')}</button></div>
 <p>${item.cue}</p><div class="film"></div>
 <div class="lab-actions"><button class="btn small" data-toggle></button><button class="btn small" data-loop aria-pressed="true"></button>
 <button class="btn small" data-again>${T('从头重看','Restart')}</button>
 ${item.backup?'<button class="btn small" data-other>'+T('换个角度','Other view')+'</button>':''}</div>
 <small role="status"></small>
 <p class="caption">${org} · ${start}–${end} s · <a target="_blank" rel="noopener noreferrer" href="${original}">${T('原片（需手动暂停）','Original · pause manually')}</a></p></section>`
 const $=q=>node.querySelector(q)
 let stop,dispose,closed=false,cleanup
 const close=()=>{if(closed){dispose?.();return}closed=true;stop?.();cleanup?.();dispose?.();node.replaceChildren()}
 const replace=alt=>{close();dispose=playDrill(node,index,alt)}
 $('[data-close]').onclick=close
 $('[data-again]').onclick=()=>replace(second)
 if(item.backup)$('[data-other]').onclick=()=>replace(!second)
 const fail=()=>{
   if(closed)return
   if(item.backup&&!second&&navigator.onLine)return replace(true)
   $('small').textContent=T('暂时无法播放，请联网重试或打开原片。','Playback unavailable. Reconnect, retry or use the original.')
 }
 if(!navigator.onLine){$('[data-toggle]').hidden=$('[data-loop]').hidden=true;fail();return close}
 const frame=document.createElement('iframe')
 frame.title=item.name;frame.allow='autoplay; fullscreen; picture-in-picture';frame.allowFullscreen=true
 frame.src=embed;frame.referrerPolicy='origin'
 const msg=e=>{
   if(e.source!==frame.contentWindow||e.origin!==new URL(embed).origin)return
   let d=e.data
   try{if(typeof d==='string')d=JSON.parse(d)}catch{return}
   if(d?.event==='onError'||d?.event==='error')queueMicrotask(fail)
 }
 window.addEventListener('message',msg)
 cleanup=()=>window.removeEventListener('message',msg)
 stop=attachClip(frame,c,node,T)
 $('.film').append(frame)
 return close
}
