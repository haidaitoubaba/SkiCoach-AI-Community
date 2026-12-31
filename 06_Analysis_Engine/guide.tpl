<style id="sc-guide-css">
.sc-help{
 --guide-line:var(--rule);
 background:var(--sheet);color:var(--ink);font:500 16px/1.6 var(--font);
 text-align:left;padding:0;max-width:none;overflow:hidden;letter-spacing:0;
 font-variant-numeric:tabular-nums;isolation:isolate
}
dialog.sc-help{
 margin:auto;border:none;border-radius:13px;width:min(980px,94vw);
 height:min(760px,91vh);height:min(760px,91dvh);max-height:none
}
dialog.sc-help::backdrop{background:rgb(4 27 35/.54)}
html:has(dialog.sc-help[open]){overflow:hidden}
main.sc-help{width:min(1220px,100%);margin:0 auto;height:100vh;height:100dvh;display:block}
.sc-help :is(h1,h2,h3,h4,p,ol,ul,li){color:inherit;padding:0;margin:0;letter-spacing:normal}
.sc-help :is(button,a,input){font:inherit;line-height:1.4;letter-spacing:inherit;color:inherit;text-decoration:none;border:0;border-radius:0;box-shadow:none;margin:0;text-align:left;text-transform:none;min-width:0}
.sc-help :is(button,a){cursor:pointer;padding:0;background:none}
.sc-help :is(button,a):hover{color:var(--hot)}
.sc-help button:focus-visible,.sc-help a:focus-visible{outline-offset:0}
.sc-help .sc-guide-app{height:100%;display:grid;grid-template-rows:auto auto minmax(0,1fr);grid-template-columns:100%;text-size-adjust:100%;-webkit-text-size-adjust:100%}
.sc-help .sc-head{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:15px 24px;border-bottom:1px solid var(--rule)}
.sc-help .sc-head .sc-wordmark{font-size:23px}
.sc-help .sc-head .sc-wordmark svg{width:34px}
.sc-help .sc-head-tools{display:flex;align-items:center;gap:14px;font-size:14px;color:var(--muted);font-weight:650}
.sc-help .sc-head-tools :is(button,a){display:flex;align-items:center;min-height:42px;gap:6px;padding:3px 5px}
.sc-help .sc-head-tools .sc-close{width:42px;height:42px;justify-content:center;font-size:18px;border:1px solid var(--rule);border-radius:50%}
.sc-help .sc-head-tools .sc-close:hover{background:var(--paper)}
.sc-help .sc-search{position:relative;display:flex;align-items:center;justify-content:space-between;padding:19px 26px;gap:18px;border-bottom:1px solid var(--rule)}
.sc-help .sc-search h1{font-size:20px;font-weight:720;line-height:1.35;color:var(--ink)}
.sc-help .sc-search label{display:flex;align-items:center;gap:11px;padding:0 14px;background:var(--paper);border-radius:6px;flex:0 1 62%;min-width:0;color:var(--muted);border:1px solid var(--rule)}
.sc-help .sc-search label:focus-within{outline:2px solid var(--pine)}
.sc-help input[type=search]{width:100%;padding:11px 0;font-size:16px;background:transparent;outline:none}
.sc-help .sc-layout{min-height:0;display:grid;grid-template-columns:minmax(255px,32%) minmax(0,1fr)}
.sc-help .sc-rail{min-width:0;padding:19px 12px 32px;background:#f3f6f5;overflow:auto;overscroll-behavior:contain;scrollbar-width:thin}
.sc-help .sc-rail p{font-size:13px;color:var(--muted);font-weight:700;margin:23px 12px 8px}
.sc-help .sc-rail p:first-child{margin-top:2px}
.sc-help .sc-match{display:block;width:100%;font-size:14px;font-weight:500;padding:10px 12px;line-height:1.55;border-inline-start:3px solid transparent;border-radius:0 4px 4px 0;min-height:43px;white-space:normal;overflow-wrap:anywhere;color:var(--ink)}
.sc-help .sc-match[aria-current="true"]{border-color:var(--hot);background:var(--sheet);font-weight:680}
.sc-help .sc-match:hover{background:#e4edeb;color:var(--ink)}
.sc-help .sc-reader{min-width:0;padding:clamp(22px,4vw,44px);overflow:auto;overscroll-behavior:contain;scrollbar-width:thin}
.sc-help .sc-reader>*{max-width:44rem;margin-left:auto;margin-right:auto}
.sc-help .sc-reader .sc-kicker{color:var(--hot);font-size:14px;font-weight:680;margin-bottom:10px}
.sc-help .sc-reader h2,.sc-help .sc-print h2{font-size:clamp(23px,2.8vw,32px);font-weight:720;letter-spacing:-.025em;line-height:1.3;margin:0 auto 19px}
.sc-help .sc-copy :is(ol,ul,p){margin:1em 0 0;line-height:1.75;font-size:16px;overflow-wrap:anywhere;color:#29464c;font-weight:400}
.sc-help .sc-copy ol,.sc-help .sc-copy ul{padding-inline-start:1.42em}
.sc-help .sc-copy li{padding-inline-start:.32em;margin-bottom:.7em}
.sc-help .sc-copy li::marker{color:var(--pine);font-weight:700}
.sc-help .sc-siblings{margin-top:30px;padding-top:18px;border-top:1px solid var(--rule);display:flex;align-items:flex-start;justify-content:space-between;gap:20px}
.sc-help .sc-siblings button{font-size:14px;color:var(--pine);font-weight:650;max-width:49%;padding:4px 0}
.sc-help .sc-siblings span{display:block;color:var(--muted);font-size:12px;font-weight:500;margin-bottom:4px}
.sc-help .sc-siblings button:last-child:not(:first-child){text-align:right}
.sc-help .sc-backindex,.sc-help .sc-print-only{display:none}
.sc-help .sc-match small{margin-top:3px;font-size:13px;font-weight:450;color:var(--muted);line-height:1.5;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden}
.sc-help .sc-fast{border-inline-start:3px solid var(--pine);margin-top:14px;padding:12px 15px;background:#e6f2f0;line-height:1.55;font-size:16px;font-weight:520}
.sc-help .sc-fast button{display:block;color:var(--pine);font-size:15px;font-weight:670;min-height:42px;margin:5px 0 -5px;text-decoration:underline;text-underline-offset:5px}
.sc-help .sc-fast button:hover{color:var(--hot)}
html .sc-help .sc-reader h2:focus-visible{outline-color:var(--pine);outline-offset:3px}
html .sc-located:focus{outline:3px solid var(--hot);outline-offset:4px}
.sc-help .sc-empty{padding:12px;font-size:15px;color:var(--muted);line-height:1.7}
.sc-help .sc-empty button{display:block;margin-top:12px;font-size:15px;font-weight:650;color:var(--pine)}
.sc-help .sc-spoken{position:absolute;left:-10000px;width:1px;height:1px;overflow:hidden}
main.sc-help .sc-close,.sc-help .sc-retry{display:none}
@media(min-width:701px){
 .sc-help .sc-reader.sc-no-result>:not(.sc-retry){display:none}
 .sc-help .sc-reader.sc-no-result .sc-retry{display:block;padding:20px;background:#e1efed;border-radius:8px}
 .sc-help .sc-retry h3{margin-bottom:8px;font-size:21px}
 .sc-help .sc-retry p{font-size:16px;line-height:1.6}
}
.sc-help .sc-groups{display:grid;grid-template-columns:1fr 1fr;gap:6px;margin:0 0 16px}
.sc-help .sc-groups button,.sc-help .sc-return{font-size:14px;line-height:1.3;min-height:43px;border:1px solid #b9d0cf;border-radius:6px;color:var(--pine);font-weight:650;padding:7px 4px;white-space:normal;text-align:center;background:#fff}
.sc-help .sc-groups button:hover,.sc-help .sc-return:hover{background:#e3efed}
.sc-help .sc-return{display:block;width:100%;margin-top:2px}
.sc-help .sc-rail .sc-category{margin:4px 10px 11px;font-weight:700;color:var(--pine)}
.sc-help .sc-rail .sc-resultcount{display:flex;align-items:center;justify-content:space-between;gap:6px;margin:0 6px 5px 10px}
.sc-help .sc-resultcount button{font-weight:650;min-height:42px;padding:4px;color:var(--pine);font-size:14px;text-decoration:underline;text-underline-offset:3px}
.sc-help .sc-rail .sc-resultcount p{margin:0}
.sc-help .sc-more{display:block;text-align:left;margin:6px 8px 12px;color:var(--pine);min-height:44px;font-size:14px;font-weight:600;line-height:1.5;text-decoration:underline;text-underline-offset:4px}
.sc-help .sc-more:focus-visible,.sc-help .sc-match:focus-visible,.sc-help .sc-return:focus-visible,.sc-help .sc-groups button:focus-visible{outline:3px solid var(--pine);outline-offset:-3px}
@media(max-width:700px){
 dialog.sc-help{width:100vw;max-width:100vw;height:100vh;height:100dvh;border-radius:0;max-height:100dvh}
 .sc-help .sc-head{padding:9px 14px;gap:4px}
 .sc-help .sc-head .sc-wordmark{font-size:19px;gap:4px}
 .sc-help .sc-head .sc-wordmark svg{width:26px}
 .sc-help .sc-head-tools{gap:5px;font-size:13px}
 .sc-help .sc-head-tools .sc-print-button{display:none}
 .sc-help .sc-head-tools .sc-close{height:37px;width:37px;min-height:37px}
 .sc-help .sc-search{display:grid;grid-template-columns:1fr auto;gap:6px;padding:9px 16px 14px}
 .sc-help .sc-search label{grid-column:1/-1}
 .sc-help .sc-search h1{font-size:17px}
 .sc-help .sc-backindex{display:block;color:var(--pine);font-size:14px;font-weight:650;min-height:38px}
 .sc-help .sc-layout{display:flex;flex-direction:column}
 .sc-help .sc-rail,.sc-help .sc-reader{flex:1;min-height:0}
 .sc-help .sc-layout:not(.browse) .sc-rail,.sc-help .sc-layout.browse .sc-reader{display:none}
 .sc-help .sc-reader{padding:22px 20px 40px}
 .sc-help .sc-copy :is(p,ol,ul){font-size:16px}
 .sc-help .sc-match{font-size:16px}
}
@media(max-width:380px){
 .sc-help .sc-head-tools{gap:2px}
 .sc-help .sc-head .sc-wordmark span{display:none}
 .sc-help .sc-head-tools :is(a,button){padding:3px 6px}
}
@media print{
 main.sc-help{display:block;overflow:visible;width:auto;height:auto}
 .sc-help .sc-guide-app{display:none}
 .sc-help .sc-print-only{display:block;max-width:none}
 .sc-help .sc-print-only h1{font-size:26px;margin-bottom:20px}
 .sc-help .sc-print-only h2{font-size:19px;break-after:avoid;margin-top:20px}
 .sc-help .sc-print-only h3{font-size:15px;break-after:avoid;margin:18px 0 8px}
 .sc-help .sc-print-only .sc-copy :is(p,ul,ol){font-size:11pt;line-height:1.55;margin-top:7px}
 .sc-help .sc-print-only li{margin:0 0 4px}
}
</style>
<@@tag@@ id="scGuide" class="sc-help" aria-labelledby="scGuideTitle" data-start="@@start@@"></@@tag@@>
<template id="sc-guide-view">
 <div class="sc-guide-app">
  <div class="sc-head">
   <!--brand-->
   <div class="sc-head-tools">
    <button type="button" data-action="language"></button>
    <button type="button" class="sc-print-button" data-action="print"></button>
    <a data-action="download" download="SkiCoach-User-Manual.html"></a>
    <button type="button" data-action="close" class="sc-close">
     <svg aria-hidden="true" class="sc-icon" viewBox="0 0 24 24"><path d="m6 6 12 12M18 6 6 18"/></svg>
    </button>
   </div>
  </div>
  <div class="sc-search">
   <h1 id="scGuideTitle"></h1>
   <button type="button" class="sc-backindex" data-action="index"></button>
   <label>
    <svg class="sc-icon" viewBox="0 0 24 24" aria-hidden="true"><circle cx="10" cy="10" r="7"/><path d="m15 15 6 6"/></svg>
    <input type="search" autocomplete="off" maxlength="100" aria-controls="scMatches">
   </label>
   <span class="sc-spoken" role="status" aria-live="polite"></span>
  </div>
  <div class="sc-layout">
   <div class="sc-rail" id="scMatches" role="navigation"></div>
   <div class="sc-reader" tabindex="0">
    <div class="sc-retry"><h3></h3><p></p></div>
    <div class="sc-kicker"></div>
    <h2 tabindex="-1"></h2>
    <div class="sc-fast"><p></p><button type="button" data-action="locate" hidden></button></div>
    <div class="sc-copy"></div>
    <div class="sc-siblings"></div>
   </div>
  </div>
 </div>
 <div class="sc-print-only"></div>
</template>
<script type="application/json" id="sc-guide-data">@@data@@</script>
<script id="sc-guide-js">
(()=>{
 'use strict'
 const root=document.getElementById('scGuide'), standalone=root.tagName==='MAIN'
 const rows=JSON.parse(document.getElementById('sc-guide-data').textContent)
 root.append(document.getElementById('sc-guide-view').content.cloneNode(true))
 const find=s=>root.querySelector(s), action=k=>find('[data-action="'+k+'"]')
 const search=find('input'), rail=find('.sc-rail'), reader=find('.sc-reader'), layout=find('.sc-layout')
 const byKey=key=>rows.find(row=>row.key===key)
 const initial=()=>standalone && byKey(location.hash.slice(1)) || byKey(root.dataset.start) || rows[0]
 let en=document.documentElement.lang==='en', current=initial(), exportURL=''
 const copy=(zh,english)=>en?english:zh
 const item=row=>en?row.en:row.zh
 const node=(tag,txt,cls='')=>{
   const el=document.createElement(tag)
   if(txt)el.textContent=txt
   if(cls)el.className=cls
   return el
 }
 <!--guide-search-->
 <!--guide-routes-->
 const searchGuide=buildManualSearch(rows)
 const sections=[...new Set(rows.map(r=>r.zh.section))]
 let group=''
 const queuedLinks=[]
 function showGroups(focus=false){
   group=''
   search.value=''
   results()
   rail.scrollTop=0
   showIndex(true)
   if(focus)rail.querySelector('.sc-groups button')?.focus()
 }
 function content(row,dest,omit=-1){
   dest.replaceChildren()
   let list
   for(const [index,[type,value]] of item(row).body.entries()){
     if(index===omit&&type!=='step')continue
     if(type==='p'){dest.append(node('p',value));list=null;continue}
     const tag=type==='step'?'ol':'ul'
     if(!list||list.localName!==tag){list=node(tag);dest.append(list)}
     list.append(node('li',value))
   }
 }
 function showIndex(visible){
   layout.classList.toggle('browse',visible)
   action('index').textContent=visible?copy('返回正文','Read article'):copy('全部目录','All topics')
   action('index').setAttribute('aria-expanded',String(visible))
 }
 let answers=new Map(),moreResults=false
 function hint(row){
   const t=item(row), index=answers.get(row)
   return Number.isInteger(index)?t.body[index][1]:t.tip
 }
 function results(){
   const query=/[\p{L}\p{N}]/u.test(search.value)?search.value.trim():''
   const allMatches=searchGuide(query).filter(({row})=>!group||row.zh.section===group)
   const matches=moreResults?allMatches:allMatches.filter(hit=>!hit.weak)
   const rest=allMatches.length-matches.length
   answers=new Map(matches.map(({row,answer})=>[row,answer]))
   if(!query&&document.getElementById('stopRun')?.getClientRects().length){
     const stop=searchGuide('stop analysis').find(hit=>hit.row.key==='repair')
     if(stop)answers.set(stop.row,stop.answer)
   }
   rail.replaceChildren()
   reader.classList.toggle('sc-no-result',!matches.length)
   find('.sc-retry h3').textContent=copy('试试选一个操作','Try choosing a task')
   find('.sc-retry p').textContent=copy('不用记住功能名称。点击左边的一项，查看相关的四个问题。','Choose a task on the left for four common questions. You don’t need to remember the name of a feature.')
   const count=matches.length+copy(' 个结果',matches.length===1?' result':' results')
   find('.sc-spoken').textContent=query||group?count:''
   const all=node('button')
   all.onclick=()=>showGroups(true)
   if(query&&matches.length){
     const header=node('div','','sc-resultcount')
     all.textContent=copy('按操作查找','Browse by task')
     header.append(node('p',count),all)
     rail.append(header)
   }else if(group){
     all.className='sc-return'
     all.textContent=copy('← 查看全部分类','← All tasks')
     rail.append(all)
   }else{
     if(query)rail.append(node('div',copy('没找到匹配的问题。选下面的操作，或换个短词试试。','No match. Pick a task below or try a shorter search.'),'sc-empty'))
     else rail.append(node('p',copy('你要做什么？','What are you trying to do?'),'sc-category'))
     const groups=node('div','','sc-groups')
     for(const name of sections){
       const first=rows.find(r=>r.zh.section===name)
       const button=node('button',item(first).section)
       button.type='button'
       button.onclick=()=>{
         group=name
         search.value=''
         results()
         openChapter(first,false,true)
         rail.scrollTop=0
         showIndex(true)
         rail.querySelector('.sc-match')?.focus({preventScroll:true})
       }
       groups.append(button)
     }
     rail.append(groups)
   }
   let section=''
   for(const {row} of matches){
     const t=item(row)
     if(!query && section!==t.section){section=t.section;rail.append(node('p',section))}
     const b=node('button',t.title,'sc-match')
     b.type='button'
     b.dataset.key=row.key
     if((query||group)&&t.tip)b.append(node('small',hint(row)))
     if(row===current)b.setAttribute('aria-current','true')
     b.onclick=()=>openChapter(row,true)
     rail.append(b)
   }
   if(rest){
     const more=node('button',copy('再看 '+rest+' 条部分匹配的问题','Show '+rest+' more partial '+(rest===1?'match':'matches')),'sc-more')
     more.type='button'
     more.onclick=()=>{
       moreResults=true
       results()
       rail.querySelectorAll('.sc-match')[matches.length]?.focus()
     }
     rail.append(more)
   }
 }
 function focusIndex(){
   const selected=rail.querySelector('[aria-current]')
   if(selected)rail.scrollTop=Math.max(0,selected.offsetTop-rail.offsetTop-72)
 }
 function openChapter(row,focus=false,preview=false){
   current=row
   reader.classList.remove('sc-no-result')
   const i=rows.indexOf(row), t=item(row)
   showIndex(false)
   root.dataset.chapter=row.key
   reader.querySelector('.sc-kicker').textContent=t.section+'  /  '+String(i+1).padStart(2,'0')
   const title=reader.querySelector('h2')
   title.textContent=t.title
   find('.sc-fast p').textContent=hint(row)||''
   find('.sc-fast').hidden=!t.tip
   offerHelpLink(row.key)
   content(row,find('.sc-copy'),answers.get(row))
   const siblings=find('.sc-siblings')
   siblings.replaceChildren()
   for(const inc of [-1,1]){
     const next=rows[i+inc]
     if(!next)continue
     const b=node('button',item(next).title)
     b.prepend(node('span',inc>0?copy('下一篇 →','Next →'):copy('← 上一篇','← Previous')))
     b.onclick=()=>{group='';search.value='';results();openChapter(next,true);focusIndex()}
     siblings.append(b)
   }
   for(const b of rail.querySelectorAll('.sc-match')){
     if(b.dataset.key===row.key)b.setAttribute('aria-current','true')
     else b.removeAttribute('aria-current')
   }
   reader.scrollTop=0
   if(focus)title.focus({preventScroll:true})
   if(standalone){
     document.title=copy('SkiCoach 用户手册','SkiCoach User Manual')+' · '+t.title
     if(!preview&&location.hash!=='#'+row.key && (location.hash||focus)){
       queuedLinks.push('#'+row.key)
       location.hash=row.key
     }
   }
 }
 function forPrint(){
   const out=find('.sc-print-only')
   out.replaceChildren(node('h1',copy('SkiCoach 用户手册','SkiCoach User Manual')))
   let section=''
   for(const row of rows){
     const t=item(row)
     if(t.section!==section){section=t.section;out.append(node('h2',section))}
     const body=node('div','','sc-copy')
     content(row,body)
     out.append(node('h3',t.title))
     if(t.tip)out.append(node('p',t.tip))
     out.append(body)
   }
 }
 function exportManual(){
   // Whitelist only these static manual nodes. Never copy report data, URLs or video.
   const source=id=>document.getElementById(id).outerHTML
   const page='<!doctype html><html lang="'+copy('zh-CN','en')+'"><head><meta charset="utf-8">'+
     '<meta name="viewport" content="width=device-width,initial-scale=1"><title>SkiCoach · User Manual</title>'+
     source('sc-design')+source('sc-guide-css')+'</head><body style="margin:0;background:var(--paper)">'+
     '<main id="scGuide" class="sc-help" aria-labelledby="scGuideTitle" data-start="start"></main>'+
     source('sc-guide-view')+source('sc-guide-data')+source('sc-guide-js')+'</body></html>'
   if(exportURL)URL.revokeObjectURL(exportURL)
   exportURL=URL.createObjectURL(new Blob([page],{type:'text/html;charset=utf-8'}))
   action('download').href=exportURL
 }
 function render(){
   if(standalone)document.documentElement.lang=copy('zh-CN','en')
   root.lang=copy('zh-CN','en')
   action('language').textContent=copy('English','简体中文')
   action('download').textContent=copy('下载手册','Download manual')
   action('close').setAttribute('aria-label',copy('关闭帮助','Close help'))
   action('print').hidden=!standalone
   action('print').textContent=copy('打印','Print')
   find('h1').textContent=standalone?copy('用户手册','User manual'):copy('帮助与用户手册','Help & manual')
   search.placeholder=copy('搜索功能或问题，例如“缺口”','Search topics, e.g. “gap”')
   search.setAttribute('aria-label',copy('搜索帮助和用户手册','Search help and manual'))
   rail.setAttribute('aria-label',copy('手册目录','Manual contents'))
   results()
   if(!reader.classList.contains('sc-no-result'))openChapter(current)
   focusIndex()
   exportManual()
 }
 search.oninput=()=>{
   moreResults=false
   group=''
   results()
   rail.scrollTop=0
   const first=rail.querySelector('.sc-match')
   if(/[\p{L}\p{N}]/u.test(search.value)&&first&&innerWidth>700)openChapter(byKey(first.dataset.key),false,true)
   showIndex(true)
 }
 search.onkeydown=event=>{
   if(event.isComposing)return
   const first=rail.querySelector('.sc-match')
   if(first && event.key==='Enter'){event.preventDefault();first.click()}
   if(first && event.key==='ArrowDown'){event.preventDefault();showIndex(true);first.focus()}
 }
 action('index').onclick=()=>{
   if(layout.classList.contains('browse'))showIndex(false)
   else showGroups()
 }
 action('language').onclick=()=>{
   const browse=layout.classList.contains('browse')
   en=!en
   render()
   showIndex(browse)
 }
 if(standalone){
   render()
   window.addEventListener('hashchange',event=>{
     // The click already rendered this article. Its delayed fragment
     // event must not replace a newer search preview.
     const hash=new URL(event.newURL).hash
     if(queuedLinks[0]===hash){queuedLinks.shift();return}
     if(location.hash!==hash)return
     group='';search.value=''
     results();openChapter(initial());focusIndex()
   })
   action('print').onclick=()=>window.print()
   window.addEventListener('beforeprint',forPrint)
 }else{
   const close=()=>root.close()
   action('close').onclick=close
   root.addEventListener('click',event=>{
     const r=root.getBoundingClientRect()
     if(event.target===root && (event.clientX<r.left||event.clientX>r.right||event.clientY<r.top||event.clientY>r.bottom))close()
   })
   document.addEventListener('click',event=>{
     const target=event.target.closest('[data-guide]')
     if(!target)return
     event.preventDefault()
     document.dispatchEvent(new Event('skicoach-help'))
     en=document.documentElement.lang==='en'
     group=''
     moreResults=false
     current=byKey(helpHere(target))||initial()
     search.value=''
     root.showModal()
     render()
     if(innerWidth>700)search.focus({preventScroll:true})
     else action('close').focus({preventScroll:true})
   })
 }
})()
</script>
