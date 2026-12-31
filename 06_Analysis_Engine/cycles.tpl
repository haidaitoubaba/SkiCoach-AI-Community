<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>SkiCoach · 转弯周期</title>
<style>
*{box-sizing:border-box}body{--a:#007b79;--b:#bc510a;--ink:#142d40;--sub:#536d7e;--line:#dae4ea;margin:0;background:#f1f5f8;color:var(--ink);font:14px/1.55 -apple-system,BlinkMacSystemFont,"PingFang SC",Arial,sans-serif;font-variant-numeric:tabular-nums}
header{background:#102d41;color:white}main,.wrap{max-width:1300px;margin:auto;padding:0 3%}.wrap,.row,.actions,label,.brand,nav{display:flex;align-items:center;gap:10px}.wrap,.row{justify-content:space-between;flex-wrap:wrap}.wrap{min-height:60px}.brand{font-weight:700;font-size:19px;letter-spacing:-.4px}.badge{font-size:11px;font-weight:650;letter-spacing:1px;color:#95eddd;border:1px solid #427274;border-radius:5px;padding:2px 7px}button,select{font:inherit;font-weight:550;cursor:pointer;border:1px solid var(--line);background:white;color:var(--ink);padding:7px 11px;border-radius:9px;min-height:34px;max-width:100%}button:hover,select:hover{border-color:var(--a);color:var(--a)}button:disabled{opacity:.5;cursor:default}button:focus-visible,select:focus-visible,input:focus-visible{outline:3px solid #50b9dc}header button{background:#244458;border-color:#466173;color:white;font-size:13px}header button:hover{color:#95eddd}a{color:var(--a)}
h1,h2,h3,p{margin:0}h1{font-size:26px;font-weight:720;letter-spacing:-.6px}h2{font-size:17px;letter-spacing:-.25px}h3{font-size:15px}small,.sub,footer{font-size:13px;color:var(--sub)}.intro{margin:19px 0 16px}.intro .sub{margin-top:2px}.tabs{background:#e1e9ef;padding:4px;border-radius:11px;gap:3px}.tabs button{border:0;background:none;color:var(--sub);font-size:13px}.tabs button.on{background:white;color:var(--a);box-shadow:0 1px 4px #1539481a}
.grid{display:grid;grid-template-columns:minmax(0,1.48fr) minmax(375px,1fr);gap:16px;align-items:start}.card{background:white;border:1px solid var(--line);border-radius:17px;box-shadow:0 3px 8px #15394805;min-width:0;padding:18px}.player{padding:14px}.pair{display:grid;grid-template-columns:1fr 1fr;gap:10px}.pair>*{min-width:0}.sel{display:flex;align-items:center;gap:6px;margin:0 0 10px}.sel select{flex:1;min-width:0;padding:6px;font-size:14px}.pill{font-size:13px;font-weight:750;border-radius:7px;padding:4px 9px;background:#d9f4f0;color:var(--a)}.orange{background:#ffebd9;color:var(--b)}
.view{position:relative;overflow:hidden;border-radius:11px;background:#132d3b}.view canvas{display:block;width:100%;aspect-ratio:1}.stamp,.flag{position:absolute;font-size:12px;font-weight:550;background:#112b41df;color:white;padding:4px 8px;border-radius:6px;left:9px;bottom:9px}.flag{bottom:auto;top:9px;background:#102d41c9}.flag:empty{display:none}.meta{display:flex;justify-content:space-between;align-items:center;gap:3px;flex-wrap:wrap;color:var(--sub);font-size:12px;margin:7px 1px}.meta b{color:var(--ink)}
.controls{margin:6px 0 11px;display:flex;gap:8px;align-items:center}.controls button{padding:6px;min-width:31px;display:grid;place-items:center}.controls select{padding:6px 4px}.controls svg{width:17px;height:17px;fill:currentColor}.controls #play{background:var(--a);color:white;min-width:39px;height:39px;border-radius:50%;border:0}.controls input{flex:1;min-width:20px;width:100%;accent-color:var(--a);cursor:pointer}.controls strong{font-size:13px;min-width:39px;text-align:right}.actions{flex-wrap:wrap;gap:8px 15px;font-size:13px}.actions label{cursor:pointer;gap:5px}input[type=checkbox]{margin:0;accent-color:var(--a);width:15px;height:15px}.tools{border-top:1px solid var(--line);padding-top:13px}.tools .sub{font-size:12px;margin-top:8px}
.readouts{display:flex;margin:14px 0;gap:8px}.readouts div{padding:10px;flex:1;background:#f1f5f8;border-radius:10px}.readouts div:first-child{background:#e5f6f3;color:var(--a)}.readouts div:nth-child(2){background:#fff2e7;color:var(--b)}.readouts b{display:block;font-size:23px;line-height:1.35}.readouts span{font-size:12px;font-weight:620}.chart{position:relative;cursor:crosshair;touch-action:none}.chart canvas{width:100%;height:188px;display:block}#metric{max-width:62%;font-size:13px}.phases{display:grid;grid-template-columns:repeat(5,1fr);gap:4px;margin:6px 0 10px}.phases button{padding:6px 1px;font-weight:550;font-size:12px;border-radius:7px;background:#f3f6f9;border:1px solid transparent}.phases button.on{color:#00615d;background:#dcf5ef;border-color:#86cfc0}.note{display:flex;gap:9px;align-items:flex-start;margin-top:12px;font-size:13px}.note .pill{line-height:1.2}.hint{border-top:1px solid var(--line);margin-top:12px;padding-top:11px;font-size:12px;color:var(--sub)}
.wide{margin-top:16px}.analysis{display:grid;grid-template-columns:1.2fr 1fr;gap:26px;margin-top:12px}.summary{display:flex;gap:24px;flex-wrap:wrap;margin-top:8px}.summary b{display:block;font-size:23px}.summary div{font-size:13px}.tip{margin-top:12px;background:#edf6f7;border-left:3px solid var(--a);padding:12px;border-radius:0 10px 10px 0}.tip p{margin-top:5px}.phaseRow{display:grid;width:100%;grid-template-columns:1fr 1.4fr 1.4fr .8fr;gap:9px;align-items:center;text-align:left;font-size:13px;border:1px solid transparent;padding:7px 5px}.phaseRow span:last-child{text-align:right}.phaseRow.hot{background:#eef6f7}.track{display:flex;align-items:center;gap:6px}.track i{height:6px;background:#298e90;display:block;border-radius:5px}.track+.track i{background:#ed904c}.track em{font-style:normal;min-width:32px}.phaseRow small{font-size:12px}
#turns{display:grid;grid-template-columns:repeat(auto-fit,minmax(154px,1fr));gap:12px;margin-top:12px}.turn{padding:10px;border:1px solid var(--line);border-radius:12px}.turn img{width:100%;aspect-ratio:1.6;object-fit:cover;border-radius:7px;display:block;margin-bottom:8px}.turn button{font-size:12px;padding:5px 8px;flex:1}.turn .row{gap:6px}.turn p{font-size:13px;margin:5px 0 9px;color:var(--sub)}.turn .a{color:var(--a);background:#e5f6f3}.turn .b{color:var(--b);background:#fff2e7}.tip b{color:#086962}summary{cursor:pointer;font-size:15px;font-weight:650}details p{margin:9px 0 0}footer{padding:18px 0 32px}#guide{margin:10px 0 0}.smallbtn{font-size:12px;padding:6px 10px}
@media(max-width:940px){.grid,.analysis{grid-template-columns:1fr}.analysis{gap:10px}.chart canvas{height:200px}.view{max-height:380px}.view canvas{max-height:380px;object-fit:contain}}
@media(max-width:600px){main,.wrap{padding:0 10px}.card{padding:12px}.player{padding:9px}.wrap{min-height:52px}.intro{margin:13px 2px}.pair{gap:6px}.sel{gap:3px}.sel select{font-size:12px;padding:6px 1px}.pill{padding:4px 6px}.stamp,.flag{font-size:10px;left:5px;padding:3px 5px}.stamp{bottom:5px}.flag{top:5px}.actions{font-size:12px;gap:9px}.meta{font-size:11px}.controls{gap:4px}.controls #play{min-width:34px;height:34px}.controls button{min-width:26px;padding:3px}.controls strong{min-width:33px}.controls select{font-size:12px}.grid{gap:11px}.summary{gap:16px}.summary b{font-size:20px}.readouts b{font-size:20px}.readouts div{padding:9px}.phaseRow{gap:3px;font-size:12px}.track{gap:2px}.brand{font-size:17px}.badge{font-size:10px}.tabs{width:100%}.tabs button{flex:1}.phases button{font-size:11px}.chart canvas{height:164px}h1{font-size:23px}h2{font-size:16px}.sub,small{font-size:12px}#turns{grid-template-columns:repeat(2,minmax(0,1fr))}.turn{padding:7px}.wide{margin-top:11px}}
.spread{display:flex;gap:6px 12px;align-items:center;justify-content:space-between;color:var(--sub);font-size:12px;background:#f2f6f8;padding:7px 8px;margin-top:9px;border-radius:8px;flex-wrap:wrap}
.spread label{cursor:pointer;gap:5px}.phases button span{display:block;font-size:10px;color:var(--sub);font-weight:450;letter-spacing:-.1px}
@media(max-width:500px){.actions{display:grid;grid-template-columns:repeat(3,1fr)}.phases button span{font-size:9px}.actions label{font-size:11px}}

#pair.single{grid-template-columns:1fr;max-width:480px;margin:auto}
#pair.single .view,#pair.single canvas{max-height:none}
#zoom{border:1px solid #b3cdd3;border-radius:8px;padding:5px;font-size:12px}
#measureBox{margin-bottom:12px;background:#edf5f6;border-radius:12px;padding:10px 12px}
#measureBox[hidden]{display:none}
#measureBox .row{gap:6px;flex-wrap:wrap}
#measureBox label{display:flex;gap:5px;align-items:center;font-size:13px;cursor:pointer}
#measureBox p{margin:7px 0 0;font-size:13px;line-height:1.5;color:#23445a}
#measureBox select{max-width:100%;font-weight:650;background:white}
#measureBox #key{font-size:12px;color:#415967}
.readAngle{position:absolute;right:5px;bottom:5px;color:#fff885;background:#10273bf2;border-radius:6px;font-size:clamp(12px,1.35vw,17px);font-weight:700;padding:3px 6px}
.readAngle:empty{display:none}
#cycles.measuring .stamp{bottom:auto;top:5px;left:5px}
#cycles.measuring .flag{top:auto;bottom:5px;left:4px;max-width:54%;font-size:10px}

#fitBox,#phaseReview{border-top:1px solid var(--line);margin-top:10px;padding:10px 0 0}
#fitBox .row{flex-wrap:wrap;gap:6px}#fine{min-width:70px;flex:1;width:100px;accent-color:var(--a)}
#fitBox label{font-weight:650}#fitBox p,#phaseHint{font-size:12px;color:var(--sub);margin:4px 0}
#phasePick{display:grid;grid-template-columns:repeat(5,1fr);gap:3px;margin:8px 0}
#phasePick button{padding:7px 1px;font-size:12px}
#phasePick [aria-pressed=true]{background:#116e6c;color:white}
#medians>*{display:grid;grid-template-columns:1.6fr 1fr 1fr 1fr;align-items:center;gap:3px;width:100%;padding:6px;text-align:right;font-size:13px;background:white;border:0;border-bottom:1px solid var(--line);border-radius:0}
#medians span:first-child{text-align:left}#medians span:nth-child(2){color:var(--a)}#medians span:nth-child(3){color:var(--b)}
#medians [aria-pressed=true]{background:#e4f5f1;font-weight:700}
#finding{margin-top:10px;font-weight:600}#practice{margin-top:7px}#scaleRead{font-size:13px}
#extrema>div{margin:8px 0;font-size:13px}
#extrema button,#sideJump{padding:6px;font-size:12px;margin:4px 4px 0 0;color:#09655f;background:#f1f9f7}
#extrema small{display:block;margin:5px 0}
#phaseReview #phaseTitle{font-size:16px}
#medians button[data-phase]{grid-template-columns:1.6fr 1fr 1fr 1fr}
@media(max-width:440px){#medians>*{font-size:12px;padding:6px 2px}.readouts b{font-size:18px}}
#steerSummary,#balanceSummary{padding:12px 14px;margin:8px 0 14px;border-left:4px solid #087972;background:#e2f3f1;border-radius:10px;font-size:14px}
#steerSummary button,#balanceSummary button{margin:6px 6px 0 0;padding:6px 9px;font-size:12px}
#extrema .balanceGrid>*{display:grid;grid-template-columns:1.5fr 1fr 1fr;width:100%;text-align:right;margin:0;padding:7px;background:white;border:0;border-bottom:1px solid #dbe6eb;border-radius:0;font-size:13px}
#extrema .balanceGrid span:first-child{text-align:left}
#releaseRows>*{display:grid;grid-template-columns:1.3fr 1fr 1fr 1fr 1fr;padding:9px 3px;width:100%;border:0;border-bottom:1px solid var(--line);font-size:13px;align-items:center;text-align:center;background:white;border-radius:0}
#releaseRows [aria-pressed=true]{background:#e5f6f3;color:#006d66}
#medians .steerNote{display:block;text-align:left;padding:9px;font-size:14px;background:#eef8f7;border-radius:8px;margin:7px 0}
#medians .steerNote+ .steerNote{background:#fff5eb}
#medians .steerNote strong{color:var(--a)}
#medians .steerNote+ .steerNote strong{color:var(--b)}
#sequence{display:grid;grid-template-columns:repeat(3,1fr);gap:5px;margin:8px 0}
#sequence button{padding:2px;font-size:12px;min-width:0;color:var(--a)}
#sequence button:nth-child(n+4){color:var(--b)}
#sequence img{width:100%;display:block;border-radius:6px;margin-bottom:3px}
#quickReplay{border:0;background:#076b68;color:white;font-size:13px;padding:8px 11px}
#compareSequence{margin:10px 0}
#edgeSummary,#supportSummary,#skiSummary{padding:12px 14px;margin:8px 0 14px;border-left:4px solid #087972;background:#e2f3f1;border-radius:10px;font-size:14px}
#edgeSummary button,#supportSummary button,#skiSummary button{margin:6px 5px 0 0;padding:6px;font-size:12px}
#edgeRows>*,#supportRows>*,#skiRows>*{display:grid;grid-template-columns:repeat(5,1fr);padding:8px 1px;width:100%;border:0;border-bottom:1px solid var(--line);font-size:12px;text-align:center;background:white;border-radius:0}
#edgeRows [aria-pressed=true],#degrees [aria-pressed=true],#supportRows [aria-pressed=true],#skiRows [aria-pressed=true]{background:#e5f6f3;color:#006d66}
.tipPair{display:grid;grid-template-columns:1fr 1fr;gap:6px;margin:6px 0}
.tipPair button{padding:2px;font-size:12px;min-width:0}
.tipPair canvas{width:100%;display:block;border-radius:6px}
#skiFrames{margin:10px 0}
#phaseReview #extrema p{background:#f1f7fa;margin:5px 0;padding:8px;border-radius:6px}
#edgeGrid button,#dayPanel button,#returnEdge{font-size:12px;padding:7px;margin:3px 2px}
#edgeRows button{margin:0;padding:9px 0}
#dayRows div{display:grid;grid-template-columns:1.5fr 1fr 1fr .85fr;font-size:13px;padding:7px 0;border-bottom:1px solid var(--line);text-align:right}
#dayRows div span:first-child{text-align:left}
#dayRows b{display:block;margin-top:14px;color:#087570}
#pace{display:grid;grid-template-columns:repeat(5,1fr)}
#pace button{min-width:0;padding:7px 0}#pace b{display:block;background:#078580;height:6px;border-radius:5px;margin:6px 0}
#pathView svg{background:#edf6f9;border-radius:12px}#dayDate{max-width:100%}
#autoIntervals{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,310px),1fr));gap:12px}
#autoIntervals :is(button,p,textarea){display:block;font-size:13px;width:100%;text-align:left;margin:5px 0;padding:6px}
#autoIntervals label{display:block;margin-top:14px;font-size:14px;color:var(--muted)}
#autoIntervals textarea{border:1px solid var(--line);border-radius:8px}
#pairedLimits,#autoWarning{font-size:13px;color:#75421c;padding:6px;background:#fff3e0;border-radius:8px}
</style>
<!--design-->
<!--comparison-style-->
</head>
<body>
<header class="sc-top"><div class="sc-shell">
 <!--brand-->
 <div class="sc-tools"><!--help-action--><span class="divider"></span><button id="language">English</button></div>
</div></header>
<main id="cycles"><div class="row intro"><div><h1 id="title"></h1><p class="sub" id="session"></p></div><nav class="tabs" id="matchMode"><button id="phase"></button><button id="whole"></button></nav></div>
<div class="grid">
<section class="card player" id="player"><div id="modelControls"></div>
<div class="pair" id="pair"></div>
<div class="controls">
<button id="play"></button>
<button id="back"><svg viewBox="0 0 20 20"><path d="M3 3h2v14H3zm14 0L6 10l11 7z"/></svg><span id="prevText"></span></button>
<button id="next"><svg viewBox="0 0 20 20"><path d="M15 3h2v14h-2zM3 3l11 7-11 7z"/></svg><span id="nextText"></span></button>
<input id="seek" type="range" min="0" max="100" step="any" value="50">
<strong id="pct"></strong>
<select id="speed" aria-label="Speed"><option>0.25×</option><option selected>0.5×</option><option>1×</option><option>1.5×</option></select>
</div>
<div id="compareLegend" hidden>
 <span class="leg-out" id="yellowLeg"></span><span class="leg-in" id="tealLeg"></span><span id="compareUnits"></span>
</div>
<p id="pairedRanges" hidden class="sub"></p>
<p id="pairedLimits" hidden></p>
<p id="autoWarning" hidden></p>
<div id="compareSequence" hidden><div class="row"><button id="quickReplay"></button><span class="sub" id="quickLabel"></span></div><details id="keyframes"><summary id="keyframesLabel"></summary><div id="sequence"></div></details></div>
<div id="measureBox" hidden><div class="row"><label for="pickMeasure" id="measureName"></label><select id="pickMeasure"></select><label><input type="checkbox" id="drawMeasure" checked><span id="drawText"></span></label></div><div style="margin-top:6px"><label for="zoom" id="zoomName"></label><select id="zoom"></select></div><button id="returnEdge" hidden></button><button id="returnSupport" hidden></button><details class="explainer"><summary id="measureHelp"></summary><p id="location"></p><p id="key"></p></details><button hidden id="sideJump"></button></div>
<details id="options"><summary id="videoSettings"></summary><div class="tools"><div id="tools" class="actions"></div><div id="fitBox" hidden><div class="row"><label><input type="checkbox" id="overlay"><span id="fitLabel"></span></label><strong id="scaleRead"></strong></div>
<div id="fitDetails" hidden><div class="row"><label for="fine" id="fineLabel"></label><input type="range" id="fine" min="75" max="125" value="100"><output id="fineRead"></output><button id="resetFit"></button></div><p id="fitHelp"></p></div></div><p class="sub" id="alignStatus"></p><p class="sub" id="help"></p></div></details>
</section>
<section class="card" id="observe"><section hidden id="phaseReview"><h2 id="phaseTitle"></h2><nav id="phasePick" aria-labelledby="phaseTitle"></nav><p id="phaseHint"></p><p id="finding"></p><p class="tip" id="practice"></p><p class="sub" id="limits"></p><details id="comparisonNumbers"><summary id="numberLabel"></summary>
<div id="medians"></div><div id="extrema" hidden></div><div id="skiFrames" hidden></div></details></section><div class="row curveHeading"><h2 id="chartTitle"></h2><select id="metric"></select></div>
<div class="readouts" id="readouts"></div>
<div class="chart" id="chart"><canvas id="plot"></canvas></div>
<nav class="phases" id="phases"></nav>
<p class="sub" id="legend"></p>
<div class="spread"><label><input type="checkbox" id="all"><span id="allLabel"></span></label><span id="spread"></span></div>
<div id="notes"></div><p class="hint" id="definition"></p>
</section></div>
<details class="card wide" id="autoPanel" hidden><summary id="autoHead"></summary><p id="autoTag"></p><p class="sub" id="autoHelp"></p><div id="autoIntervals"></div></details>
<div id="edgeSummary" hidden></div><div id="supportSummary" hidden></div><div id="skiSummary" hidden></div><div id="steerSummary" hidden></div><div id="balanceSummary" hidden></div><div class="sub" id="demoInfo"></div>
<section class="card wide" hidden id="edgeGrid"><h2 id="edgeTitle"></h2><p class="sub" id="edgeTip"></p><div id="degrees"></div><div id="edgeRows"></div><p class="tip" id="edgeDrill"></p>
<div id="flow" hidden><h2 id="flowTitle"></h2><p class="sub" id="flowIntro"></p><div id="pathView"></div><div id="pace"></div><p class="sub" id="paceHint"></p></div></section>
<section class="card wide" id="dayPanel" hidden><h2 id="daysTitle"></h2><p class="sub" id="dayIntro"></p><div id="dayRows"></div><p id="dayHint" class="tip"></p><label><span id="dayLabel"></span> <input id="dayDate" type="date"></label><button id="daySave"></button><button id="dayOpen"></button><button id="dayClear"></button><input type="file" hidden id="dayFile" accept=".json,application/json"></section>
<section class="card wide" id="supportGrid" hidden><h2 id="supportTitle"></h2><p class="sub" id="supportIntro"></p><div id="supportRows"></div><div class="tip"><b id="supportDrillTitle"></b><p id="supportDrill"></p></div></section>
<section class="card wide" hidden id="skiGrid"><h2 id="skiTitle"></h2><p id="skiIntro" class="sub"></p><div id="skiRows"></div><div id="skiNotes" class="tip"></div></section><section class="card wide" hidden id="releaseSummary"><h2 id="releaseTitle"></h2><p id="releaseCaption" class="sub"></p><div id="releaseRows"></div></section>
<section id="comparisonCard" class="card wide"><div class="row"><h2 id="comparison"></h2><button class="smallbtn" id="release"></button></div>
<div class="analysis"><div><div id="stats" class="summary"></div><p class="sub" id="sample"></p><div class="tip" id="why"></div></div>
<div id="table"></div></div></section>
<section class="card wide"><div class="row"><h2 id="turnTitle"></h2><span class="sub" id="turnHelp"></span></div><div id="turns"></div>
<div class="tip" id="guide"></div></section>
<details class="card wide"><summary id="method"></summary><div id="explain"></div></details>
<footer id="footer"></footer></main>
<script type="application/json" id="data">@@runs@@</script>
<script>
'use strict';
const $=id=>document.getElementById(id), runs=JSON.parse($('data').textContent), run=runs[0], list=runs.flatMap((r,j)=>r.turns.map(t=>({...t,run:j,n:t.frames.length})))
const txt=(id,s)=>$(id).textContent=s, fill=(id,s)=>$(id).innerHTML=s
let en=location.hash==="#lang=en", phased=true, playing=false, progress=.45, metric=1, anim=0, last=0
const tr=(zh,eng)=>en?eng:zh, lang=pair=>pair[+en], fmt=v=>v==null?'—':v.toFixed(2), choose=k=>list[index[k]]
let a=run.turns.findIndex(t=>t.peak===run.focus)
if(a<0)a=Math.floor(run.turns.length/2)
if(run.reference&&run.balanceReview)a=Math.max(0,run.turns.findIndex(t=>t.number===run.balanceReview.turn))
if(run.reference&&run.separationReview)a=Math.max(0,run.turns.findIndex(t=>t.number===run.separationReview.turn))
if(run.reference&&run.coordination)a=Math.max(0,run.turns.findIndex(t=>t.number===run.coordination.turn))
if(run.reference&&run.support)a=Math.max(0,run.turns.findIndex(t=>t.number===run.support.turn))
const index=[a,list.findIndex((t,i)=>i>a&&t.side!==list[a].side)]
if(index[1]<0)index[1]=a===0?1:0
const stages=()=>tr(['转换','入弯','弯中','收弯','释放'],['Switch','Initiate','Shape','Finish','Release'])
const side=t=>t.side===1?tr('右倾','Right'):tr('左倾','Left')
const name=t=>(t.candidate?'* ':'')+tr('第 '+t.number+' 弯','Turn '+t.number), duration=t=>(t.n/30).toFixed(2)+' s'
const colors=['#007b79','#c8550b'], bones=[[1,2],[1,3],[3,5],[2,4],[4,6],[1,7],[2,8],[7,8],[7,9],[9,11],[8,10],[10,12]]
const span=t=>t.edges.slice(1).map((v,i)=>v-t.edges[i])
const demo=!!run.reference
const sourceName=k=>k?lang(runs[k].label||['示范','Demo']):tr('我的滑行','My run')
// Automatic runs keep measured cues separate from human observations.
const replayOnly=(a,b)=>!!run.autoComparison&&(a.side!==b.side||a.candidate||b.candidate)
function bestReference(a,k){
 const score=t=>{
  const timing=Math.abs(Math.log(t.n/a.n))
  const phase=Math.abs((t.peak-t.edges[0])/t.n-(a.peak-a.edges[0])/a.n)
  return timing+phase+2*(1-(t.coverage??0)/100)
 }
 return list.filter(t=>t.run===k&&t.side===a.side).sort((u,v)=>Number(!!u.candidate)-Number(!!v.candidate)||score(u)-score(v))[0]
}
function automaticOptions(){
 return metrics().map((label,m)=>{
  if(!run.autoComparison)return new Option(label,m)
  const ok=[0,1].every(k=>choose(k).metrics.filter(r=>Number.isFinite(r[m])).length>=4)
  if(!ok&&m!==metric)return null
  return new Option(label+(ok?'':tr(' · 缺片段',' · unavailable')),m)
 }).filter(Boolean)
}
function pairedCue(a,b,j,m){
 if(replayOnly(a,b))return tr('只看回放，换成同方向且画面连续的弯再比较。','Replay only. Choose two clear turns in the same direction.')
 const pair=pairedBalance(a,b,j,m),x=pair.med(0,m),y=pair.med(1,m)
 if(pair.rows.length<14||!Number.isFinite(x)||!Number.isFinite(y))return tr('可对照的画面太少。先看慢放，或换一个弯。','Too few matching frames. Replay slowly or choose another turn.')
 const d=x-y,mag=Math.abs(d).toFixed(1)
 const intro=tr('与示范相比，','Compared with the demo, ')
 if(m===18)return intro+tr('肩髋侧倾差相差 '+mag+'°。回看双手是否先于双腿摆动，单机位无法确认带转或反拧。','the roll gap differs by '+mag+'°. Watch hand movement relative to the legs. Yaw is unresolved.')
 if(m===22)return intro+tr('外内腿伸展差'+(Math.abs(d)<3?'相近。':(d<0?'小':'大')+mag+' 个百分点。')+(d< -3?'留意内腿是否及时回收，避免蹬直外膝。':'结合内收角看内膝是否随脚倾斜。'),'the reach gap '+(Math.abs(d)<3?'is similar. ':'is '+mag+' pp '+(d<0?'smaller. ':'larger. '))+(d< -3?'Review inside-leg shortening without locking the outside knee. ':'Check how the inside knee follows the foot. '))
 const inside=pairedBalance(a,b,j,25),left=inside.med(0,25),right=inside.med(1,25)
 const diff=Number.isFinite(left)&&Number.isFinite(right)?left-right:null
 if(d>=3&&diff!=null&&diff< -3)return tr('这一阶段，你的内侧小腿比示范少倾斜约 '+Math.abs(diff).toFixed(1)+'°。慢放时留意内脚是否稍晚跟上。','In this phase your inside shin tilts about '+Math.abs(diff).toFixed(1)+'° less than the demo. Check the timing of your inside foot in slow motion.')
 if(d<=-3)return tr('你的小腿向膝部收拢的幅度比示范小。慢放观察两脚开始倾斜的先后。','Your shins converge less than in the demo. Replay the onset of both movements.')
 return d>=3?tr('你的膝盖比示范更靠拢。慢放看看，两脚是否一起转向新弯。','Your knees appear closer together than in the demo. Replay to see if both feet tip together.'):
 tr('两边的小腿方向差别不明显。慢放看看两脚是否一起转向新弯。','The shins show a similar pattern. Replay to check whether both feet tip together.')
}
function autoObservation(t,j,steer=false){
 const rows=t.metrics.slice(t.edges[j]-t.edges[0],t.edges[j+1]-t.edges[0])
 const id=steer?18:j===1||j===2?19:j===0?6:15
 const v=rows.map(r=>r[id]).filter(Number.isFinite)
 if(v.length<4||v.length<rows.length*.25)return tr('视角或关节可见性不足，跳过判断。','View or visibility insufficient. No inference.')
 return tr('单片阶段中位数 · ','Individual phase median · ')+metrics()[id]+' '+median(v).toFixed(1)+([15,6].includes(id)?'%':'°')+' · '+v.length+'/'+rows.length+tr(' 帧',' frames')
}
function autoPanel(){
 if(!run.autoComparison)return
 const a=choose(0),b=choose(1)
 $('autoPanel').hidden=false
 txt('autoHead',tr('哪些弯被跳过了？查看和修正起止时间','Which turns were skipped? Review and edit timing'))
 txt('autoTag',tr('A 保留 '+run.turns.length+' 弯，B 保留 '+runs[1].turns.length+' 弯。星号为待核对候选。按同向、时长、峰值时机和覆盖率配对。','Kept '+run.turns.length+' A turns and '+runs[1].turns.length+' B turns. * Review candidate. Matched by direction, duration, peak timing and coverage.'))
 txt('autoHelp',tr('只列出两次换向之间的区间或手动标记的弯。缺口是最长连续缺失帧数。要调整起止时间，回到启动页点「调整选人或转弯时间，重新分析」，再在视频上标出要保留的弯。','Only intervals between reversals and manual turns are listed. Gap is the longest stretch of missing frames. To edit times, go back to the launcher, choose Change settings and analyze again, and mark the turns you want in the video.'))
 const reasons=tr({ok:'保留',candidate:'候选 · 有缺口',missing:'覆盖不足或长缺口',mixed:'方向不稳或峰值靠边',short:'少于一秒',shallow:'过短或倾角不足',uncertain:'换向或边界证据不足',manual:'自选'},
 {ok:'Kept',candidate:'Check dropout',missing:'Missing frames',mixed:'Unstable or peak near end',short:'Under one second',shallow:'Short or shallow',uncertain:'Unclear reversal',manual:'Edited'})
 const root=$('autoIntervals');root.replaceChildren()
 for(const [k,r] of runs.entries()){
  const section=document.createElement('section'),title=document.createElement('strong')
  title.textContent=sourceName(k)+(r.manual?tr(' · 手动',' · Edited'):'')
  section.append(title)
  for(const row of r.auditTurns){
   const line=document.createElement(row.number?'button':'p')
   line.textContent=(row.start/30).toFixed(2)+'–'+(row.end/30).toFixed(2)+' s · '+(row.number?'T'+row.number+' · ':'')+reasons[row.state]+' · '+row.coverage+'% · '+row.gap+' f'
   if(row.number)line.onclick=()=>{select(k,list.findIndex(t=>t.run===k&&t.number===row.number));compareStage(1)}
   section.append(line)
  }
  const box=document.createElement('textarea')
  const caption=document.createElement('label'),offset=r.sourceRange?.[0]||0
  caption.textContent=tr('点选下方原片秒数，再复制到启动页','Select the original times (s) to copy to the launcher')
  box.rows=4;box.readOnly=true;box.setAttribute('aria-label',title.textContent+' · '+caption.textContent)
  box.value=r.turns.map(t=>[t.edges[0],t.edges[5]].map(n=>((n+offset)/30).toFixed(3)).join(' ')).join('\n')
  box.onclick=()=>box.select()
  caption.append(box);section.append(caption);root.append(section)
 }
 const blocked=replayOnly(a,b)
 $('comparisonCard').hidden=blocked
 $('comparisonNumbers').hidden=blocked
 $('guide').hidden=blocked
 const warning=a.side!==b.side?tr('方向不同，仅供回放。已关闭差值解读。','Different directions. Replay only. No comparison.'):
 a.candidate||b.candidate?tr('带 * 的弯中途看不清。换一个没有星号的同向弯再比较。','A turn marked * has a gap. Pick two unstarred turns in the same direction to compare.'):tr('先核对视角。拍摄角度不同时，只观察动作顺序。','Check both views first. Different perspectives can change the angles.')
 txt('session',tr('选你的一个弯，跟示范同步慢放。','Choose one of your turns and replay it alongside the demo.'))
 $('autoWarning').classList.toggle('blocked',!!blocked)
 txt('autoWarning',warning)
 if(a.side!==b.side){
  txt('comparison',tr('方向不同 · 请另选示范','Different directions · Choose another demo'))
  for(const id of ['why','table','sample'])txt(id,'')
 }
 if(metric===23&&!a.trace) $('edgeDrill').append(tr(' 本弯未找到可靠的背景轨迹。',' No reliable stabilized path in this turn.'))
 $('autoWarning').hidden=false
 if(metric>=7)txt('definition',tr('视角来自肩髋宽度、关节可见性与转向估计。只在可信片段显示，内外腿按画面方向推定。角度是二维投影，不能反推雪面刃角、压力或真实旋转。','Views inferred from projected widths, visibility and turn direction. Sides follow image direction. Screen angles do not measure ski edging, pressure or yaw.'))
 if(metric>=15&&metric<=17)txt('key',tr('沿靴下检测到的线段估计前向。箭头朝推定板头，以踝为零。请对照实拍核对方向。','Estimated from lines near the boots, with origin at the ankles. Check the arrow against the tips.'))
 else if(metric>=19)txt('key',tr('仅在自动筛选的近正面片段测量。膝踝投影无法确认板刃、换刃瞬间或压力。','Estimated frontal views only. Shin projections cannot establish edge angle, timing or pressure.'))
 else if(metric>=7&&metric<=13)txt('key',tr('仅在自动筛选的偏侧片段显示，关节重叠时留空。','Estimated oblique views only. Overlapping joints are omitted.'))
 txt('turnHelp',tr('点击转弯，自动匹配同方向示范。若缺同向示范，仅供镜像回看。','Choose a turn. Opposite directions are for mirrored replay only.'))
}

function matchDemo(k){
 if(run.autoComparison&&k){
  const best=bestReference(choose(0),k)
  if(best)return list.indexOf(best)
 }
 let i=list.findIndex(t=>t.run===k&&t.side===choose(0).side)
 if(i<0)i=list.findIndex(t=>t.run===k)
 return i
}
if(demo){index[1]=matchDemo(1);phased=true;metric=run.edging?23:run.support?22:run.coordination?19:run.separationReview?18:run.balanceReview?15:6}
const switches={mirror:choose(0).side!==choose(1).side,bones:!demo,axis:false,ghost:false,diff:false,loop:true}
const panel=k=>`<div><div class="sel"><span class="pill ${k?'orange':''}">${'AB'[k]}</span><select id="sel${k}" aria-label="${'AB'[k]}"></select></div><div class="view"><canvas width="620" height="620" id="video${k}"></canvas><span class="flag" id="flag${k}"></span><span class="readAngle" id="reading${k}"></span><span class="stamp" id="time${k}"></span></div><div class="meta"><b id="stage${k}"></b><span id="status${k}"></span></div></div>`
fill('pair',panel(0)+panel(1))
const clamp=x=>Math.max(0,Math.min(1,x))
function stage(t,i){return Math.min(4,t.edges.findLastIndex(v=>v<=t.edges[0]+i))}
function frame(t,p){
 if(!phased)return Math.min(t.n-1,Math.floor(p*t.n+1e-8))
 const j=Math.min(4,Math.floor(p*5+1e-8)),start=t.edges[j],n=t.edges[j+1]-start
 return start-t.edges[0]+Math.min(n-1,Math.floor((p*5-j)*n+1e-8))
}
function position(t,i){
 if(!phased)return i/t.n
 const j=stage(t,i)
 return (j+(i+t.edges[0]-t.edges[j])/(t.edges[j+1]-t.edges[j]))/5
}
function mark(t,j){return phased?j/5:(t.edges[j]-t.edges[0])/t.n}
function unit(){if(metric===23)return "°";if(demo&&metric>=20)return '%';if(demo&&metric>=15&&metric<18)return '%';return metric===4||metric===5||(demo&&heightMetric(metric))?'%':'°'}
function value(t,i){return t.metrics[i][metric]}
function format(v){return v==null?'—':v.toFixed(1)+unit()}
const cache=new Map()
function image(k,i){
 const key=index[k]+'-'+i
 if(!cache.has(key)){
  const img=new Image()
  img.onload=()=>{if(key===index[k]+'-'+frame(choose(k),progress))paint(k)}
  img.src='data:image/webp;base64,'+choose(k).frames[i]
  cache.set(key,img)
  if(cache.size>72)cache.delete(cache.keys().next().value)
 }
 return cache.get(key)
}
function points(t,i,flip){
 const p=t.poses[i]
 if(!p)return null
 return Array.from({length:13},(_,j)=>p[2*j]==null?null:[310+(p[2*j]-160)*620/302.4*(flip?-1:1),310+(p[2*j+1]-148)*620/302.4])
}
const midpoint=(a,b)=>a&&b?[(a[0]+b[0])/2,(a[1]+b[1])/2]:null
const distance=(a,b)=>Math.hypot(a[0]-b[0],a[1]-b[1])
// Retain only the direction of a projected segment. Never transfer body dimensions.
function project(origin,length,from,to){
 if(!from||!to||distance(from,to)<20||length<20)return null
 return origin.map((v,j)=>v+length*(to[j]-from[j])/distance(from,to))
}
function guideGeometry(p,m){
 if(!p)return null
 const shoulder=midpoint(p[1],p[2]),hip=midpoint(p[7],p[8]),ankle=midpoint(p[11],p[12])
 let [a,b]=[[hip,shoulder],[ankle,hip],[hip,shoulder],[p[1],p[2]],[p[5],p[6]],[p[11],p[12]]][m]
 if(!a||!b||(m<4&&distance(a,b)<20))return null
 if(m===3&&a[0]>b[0])[a,b]=[b,a]
 const ref=m===2?project(a,120,ankle,hip):m===3?[a[0]+145,a[1]]:[a[0],a[1]-165]
 if(!ref)return null
 return {a,b,ref,ankle}
}
function drawMeasurement(ctx,p,k,stroke){
 if(demo&&metric===23)return drawEdge(ctx,p,choose(k),frame(choose(k),progress),stroke)
 if(demo&&metric===22){
  const t=choose(k)
  drawReach(ctx,p,t,frame(t,progress),stroke)
  return
 }
 if(demo&&metric>=19){
  const t=choose(k)
  drawCoordination(ctx,p,t,frame(t,progress),stroke)
  return
 }
 if(demo&&metric===18){
  const t=choose(k)
  drawSeparation(ctx,p,t,frame(t,progress),stroke)
  return
 }
 if(demo&&metric>=15){
  const t=choose(k),i=frame(t,progress)
  if(value(t,i)!=null)drawBalance(ctx,p,t,i,k===1&&switches.mirror,stroke)
  return
 }
 if(demo&&metric>=6){
  const turn=choose(k)
  if(value(turn,frame(turn,progress))!=null)drawFlex(ctx,p,turn,stroke)
  return
 }
 const t=choose(k),i=frame(t,progress),v=value(t,i),g=guideGeometry(p,metric)
 if(!g||v==null)return
 const {a,b,ref,ankle}=g
 const yellow='#ffec47',ink='#0a2337'
 ctx.save()
 function line(u,w,c,dash=[]){
  ctx.setLineDash(dash);stroke(u,w,ink,12);stroke(u,w,c,6);ctx.setLineDash([])
 }
 function dot(pt){
  ctx.beginPath();ctx.arc(...pt,9,0,2*Math.PI);ctx.fillStyle=yellow;ctx.fill();ctx.lineWidth=4;ctx.strokeStyle=ink;ctx.stroke()
 }
 function tag(pt,title,dir){
  ctx.font=en?'bold 33px system-ui':'bold 42px system-ui'
  const width=ctx.measureText(title).width+16
  const x=Math.max(5,Math.min(615-width,pt[0]+(dir>0?54:-54-width))),y=Math.max(80,Math.min(532,pt[1]))
  stroke(pt,[dir>0?x:x+width,y],ink,4)
  ctx.fillStyle=ink;ctx.fillRect(x,y-27,width,54);ctx.fillStyle='white';ctx.fillText(title,x+8,y+15)
 }
 if(metric<4){
  if(metric===2)line(ankle,a,'white')
  line(a,ref,'white',[14,12]);line(a,b,yellow)
  const angle=w=>Math.atan2(w[1]-a[1],w[0]-a[0])
  const start=angle(ref),end=angle(b),r=Math.min(72,distance(a,b)*.78)
  ctx.beginPath();ctx.moveTo(...a);ctx.arc(...a,r,start,end,end<start);ctx.closePath()
  ctx.fillStyle='#ffdd0080';ctx.fill()
  ctx.beginPath();ctx.arc(...a,r,start,end,end<start)
  ctx.strokeStyle=ink;ctx.lineWidth=12;ctx.stroke();ctx.strokeStyle='#ff963b';ctx.lineWidth=7;ctx.stroke()
  if(k===0&&switches.ghost){
   const other=choose(1),j=frame(other,progress)
   const h=guideGeometry(points(other,j,switches.mirror),metric)
   if(h&&value(other,j)!=null&&t.side===other.side*(switches.mirror?-1:1)){
    const endB=project(a,distance(a,b),h.a,h.b)
    if(endB){line(a,endB,'#ff80da',[15,12]);if(metric===2)line(a,project(a,120,h.a,h.ref),'#ff80da',[8,12])
     $('alignStatus').textContent=tr('粉色虚线只显示 B 的方向，起点和长度取自 A。','Pink dashes show B directions using A’s origin and lengths.')}
   }
  }
  const labels=tr([['髋','肩'],['踝','髋'],['髋','肩'],['肩','肩']],[['Hip','Shoulder'],['Ankle','Hip'],['Hip','Shoulder'],['Shoulder','Shoulder']])[metric]
  tag(a,labels[0],a[0]<b[0]?-1:1);tag(b,labels[1],a[0]<b[0]?1:-1)
  if(metric===2){tag(ankle,tr('踝','Ankle'),ankle[0]<a[0]?-1:1);dot(ankle)}
 }else{
  const offset=metric===4?Math.min(575,Math.max(a[0],b[0])+40):Math.min(535,Math.max(a[1],b[1])+45)
  const foot=u=>metric===4?[offset,u[1]]:[u[0],offset]
  for(const u of [a,b])line(u,foot(u),'white',[12,10])
  line(foot(a),foot(b),yellow)
 }
 dot(a);dot(b);ctx.restore()
}
function median(xs){
 const v=xs.filter(Number.isFinite).sort((a,b)=>a-b),n=v.length
 return n?(v[(n-1)>>1]+v[n>>1])/2:null
}
// Uniform zoom preserves segment angles and relative proportions. Smooth scale, not pose.
function bodyLength(p){
 if(!p||[1,2,7,8,9,10,11,12].some(j=>!p[j]))return null
 const trunk=distance(midpoint(p[1],p[2]),midpoint(p[7],p[8]))
 const legs=[7,8].map(j=>distance(p[j],p[j+2])+distance(p[j+2],p[j+4]))
 return trunk>25&&Math.min(...legs)>45?trunk+median(legs):null
}
// The tracked crop changes scale. Normalize in the same frame, using both projected leg chains.
const flexIds=[6,14,7,8,11,9,10,12,13]
const heightMetric=m=>m===6||m===14
function flexGeometry(p,side){
 if(!p||[7,8,9,10,11,12].some(i=>!p[i]))return null
 const hip=midpoint(p[7],p[8]),ankle=midpoint(p[11],p[12])
 const segments=[7,8,9,10].map(i=>distance(p[i],p[i+2]))
 if(Math.min(...segments)<18||ankle[1]<=hip[1])return null
 const length=segments.reduce((a,b)=>a+b,0)/2
 const limbs=[side>0?1:0,side>0?0:1].map(j=>[p[1+j],p[7+j],p[9+j],p[11+j]])
 return {hip,ankle,length,limbs}
}
function bend(a,b,c){
 if(!a||!b||!c||Math.min(distance(a,b),distance(b,c))<18)return null
 const deg=q=>Math.atan2(q[1]-b[1],q[0]-b[0])
 return Math.abs(Math.atan2(Math.sin(deg(a)-deg(c)),Math.cos(deg(a)-deg(c))))*180/Math.PI
}
function flexValues(t,i){
 const row=t.metrics[i],g=flexGeometry(points(t,i,false),t.side)
 const reviewed=t.sideFrames?.some(([a,b])=>i+t.edges[0]>=a&&i+t.edges[0]<b)??(row[7]!=null&&row[8]!=null)
 for(const m of flexIds)row[m]=null
 if(!g)return
 const {hip,ankle,length,limbs}=g
 row[6]=100*(ankle[1]-hip[1])/length
 row[14]=100*distance(hip,ankle)/length
 if(!reviewed||[1,2,3].some(j=>distance(limbs[0][j],limbs[1][j])<.045*length))return
 limbs.forEach(([s,h,k,a],j)=>{
  row[7+j]=bend(h,k,a)
  row[9+j]=bend(s,h,k)
  row[12+j]=bend(k,a,[a[0],a[1]-100])
 })
 if(row[7]!=null&&row[8]!=null)row[11]=row[8]-row[7]
}
function drawFlex(ctx,p,t,stroke){
 const g=flexGeometry(p,t.side)
 if(!g)return
 const {hip,ankle,limbs}=g
 ctx.save()
 function segment(a,b,c,dash=[]){
  ctx.setLineDash(dash);stroke(a,b,'#102537',12);stroke(a,b,c,6);ctx.setLineDash([])
 }
 function point(a,c){
  ctx.beginPath();ctx.arc(...a,9,0,2*Math.PI);ctx.fillStyle=c;ctx.fill();ctx.strokeStyle='#102537';ctx.lineWidth=4;ctx.stroke()
 }
 const gold='#ffeb46'
 if(heightMetric(metric)){
  const x=hip[0]<310?Math.max(36,Math.min(ankle[0],hip[0])-90):Math.min(584,Math.max(ankle[0],hip[0])+90)
  for(const v of [hip,ankle])segment(v,[x,v[1]],'white',[12,10])
  segment([x,hip[1]],[x,ankle[1]],metric===6?gold:'white')
  for(let n=0;n<=5;n++){
   const y=hip[1]+n*(ankle[1]-hip[1])/5
   segment([x-10,y],[x+10,y],'white')
  }
  segment(hip,ankle,metric===14?gold:'#5af8ff',[15,8])
  point(hip,gold);point(ankle,gold)
 }else{
  for(let j=0;j<2;j++){
   if(metric!==11&&j!==([7,9,12].includes(metric)?0:1))continue
   const [s,h,k,a]=limbs[j],c=metric===11&&j===1?'#60ffed':gold
   const [u,v,w]=metric>=12?[k,a,[a[0],a[1]-105]]:metric===9||metric===10?[s,h,k]:[h,k,a]
   segment(v,u,c);segment(v,w,metric>=12?'white':c,metric>=12?[12,10]:[])
   const theta=q=>Math.atan2(q[1]-v[1],q[0]-v[0])
   const start=theta(u),diff=theta(w)-start,arc=Math.atan2(Math.sin(diff),Math.cos(diff))
   ctx.beginPath();ctx.arc(...v,Math.min(43,distance(v,u)*.65,distance(v,w)*.65),start,start+arc,arc<0)
   ctx.strokeStyle='#122735';ctx.lineWidth=12;ctx.stroke();ctx.strokeStyle='#ff8825';ctx.lineWidth=7;ctx.stroke()
   point(v,c)
  }
 }
 ctx.restore()
}
function flexText(m){
 return tr([
 '髋中点到双踝中点的竖直落差，除以当帧两腿平均投影长度（大腿加小腿）。越低表示髋在画面里越接近踝的高度。侧倾也会降低读数。',
 '内腿髋–膝–踝夹角。越小表示画面中膝弯曲越多，接近 180° 表示较直。',
 '外腿髋–膝–踝夹角。观察收弯时旧外腿何时开始缩短。',
 '内侧肩–髋–膝夹角。越小表示画面中躯干与大腿越靠近。',
 '外侧肩–髋–膝夹角。结合膝角观察髋部折叠与腿部屈伸。',
 '外膝角减内膝角。正值表示内膝在画面中弯得更多。黄色为内腿，青色为外腿。',
 '内腿踝到膝与画面竖直线的无符号夹角。无法确定真实前倾方向或踝关节角。',
 '外腿踝到膝与画面竖直线的无符号夹角。无法确定真实前倾方向或踝关节角。',
 '髋踝中点直线距离除以当帧两腿平均投影长度。若髋高下降但此值稳定，先看侧倾。脚距和透视也会改变此值。'
 ],[
 'Vertical hip-to-ankle midpoint drop divided by mean projected thigh plus shin length in this frame. Lean also lowers this ratio.',
 'Inside hip–knee–ankle angle. Smaller is more bent in projection. Near 180° is straighter.',
 'Outside hip–knee–ankle angle. Watch when the old outside leg begins to shorten.',
 'Inside shoulder–hip–knee angle. A smaller angle brings the torso and thigh closer in projection.',
 'Outside shoulder–hip–knee angle. Read it with knee flexion.',
 'Outside minus inside knee angle. Positive means more projected bend inside. Yellow inside, teal outside.',
 'Inside ankle-to-knee line from screen vertical. Unsigned, not ankle flexion or true forward lean.',
 'Outside ankle-to-knee line from screen vertical. Unsigned, not ankle flexion or true forward lean.',
 'Hip-to-ankle midpoint distance over mean projected leg length. If vertical height falls while this stays steady, check lean. Stance and perspective matter too.'
 ])[m-6]
}
function flexReview(j){
 const m=metric,a=choose(0),b=choose(1)
 const fmtFlex=v=>v==null?'—':v.toFixed(1)+unit()
 const delta=d=>d==null?'—':(d>=.05?'+':'')+(Math.abs(d)<.05?0:d).toFixed(1)+(heightMetric(m)?tr(' 点',' pp'):'°')
 const rows=stages().map((s,k)=>{
  const x=a.windows[k][m],y=b.windows[k][m],d=x==null||y==null?null:x-y
  return {s,x,y,d}
 })
 txt('phaseTitle',tr('屈伸与身体高度','Flexion & height')+' · '+metrics()[m])
 txt('phaseHint',stage(b,frame(b,progress))!==j?tr('两侧画面当前阶段不同。表格按同阶段配对，点行同步。','Frames are in different phases. Tap a row to align.'):tr('下表是同阶段中位数。点行跳转，视频显示单帧值。','Phase medians below. Tap a row to align. Video shows frame values.'))
 const cells=v=>v.map(s=>'<span>'+s+'</span>').join('')
 fill('medians','<div>'+cells([tr('阶段','Phase'),'A','B','A − B'])+'</div>'+rows.map(({s,x,y,d},k)=>'<button data-phase="'+k+'" aria-pressed="'+(j===k)+'">'+cells([s,fmtFlex(x),fmtFlex(y),delta(d)])+'</button>').join(''))
 const {d}=rows[j]
 let reason
 if(d==null)reason=tr('这一阶段缺少可比帧。切换到相对髋高，或点下方有效片段复核。','Insufficient paired frames. Try relative height or jump to a usable sample below.')
 else if(heightMetric(m)){
  const dh=a.windows[j][6]-b.windows[j][6],dl=a.windows[j][14]-b.windows[j][14]
  reason=tr('髋高差 '+delta(dh)+'，髋踝直距比差 '+delta(dl)+'。','Height gap '+delta(dh)+', reach gap '+delta(dl)+'. ')
  reason+=Math.abs(dh-dl)>Math.abs(dl)?tr('竖直高度差更多体现在连线方向上。先看下肢侧倾，不能据此判断谁蹲得更深。','Orientation accounts for more of the vertical gap. Check leg lean before judging flexion.'):tr('再核对膝角与髋角。脚距、腿部投影和镜头都会改变读数。','Cross-check knees and hips. Stance and perspective affect these values.')
 }else if(Math.abs(d)<3)reason=tr('这项投影差异小于 3°，优先看屈伸时机。','Projected gap below 3°. Inspect movement timing.')
 else if(m===11)reason=d>0?tr('你的外膝减内膝角差更大。检查内腿回收与外腿伸展的配合。','Your outside-minus-inside gap is larger. Check leg coordination.'):tr('你的外膝减内膝角差更小。检查两腿是否同时屈伸。','Your outside-minus-inside gap is smaller. Check if both legs flex together.')
 else if(m>=12)reason=d>0?tr('你的小腿在画面里更偏离竖直。先核对拍摄方向。','Your shin tilts farther from vertical. Check the camera view.'):tr('你的小腿在画面里更竖直。单凭此项无法判断后坐。','Your shin appears more upright. This alone cannot establish backseat balance.')
 else reason=tr('你的'+metrics()[m]+'在画面中'+(d>0?'更开放，屈曲较少。':'更闭合，屈曲较多。'),'Your projected '+metrics()[m].toLowerCase()+(d>0?' is more open.':' is more flexed.'))
 txt('finding',stages()[j]+' · '+reason)
 txt('practice',tr(['换弯时让两脚从髋下平顺通过，观察髋高变化是否突然。','脚踝保持弹性，内腿渐收，观察髋是否突然下沉。','保持相似弯幅，比较髋高和髋踝直距比，别只靠弯腰压低上身。','逐渐放松旧外腿。慢放看膝角变化能否连续衔接下一弯。','让双腿回到身下，观察是否突然站直或停顿。'],['Let the feet pass under your hips. Watch for an abrupt height change.','Keep ankles supple and shorten the inside leg gradually. Check for a sudden drop.','Compare height and reach at similar radii. Avoid folding only at the waist.','Soften the old outside leg gradually. Check for continuous knee movement.','Let the feet return beneath you. Look for an abrupt rise or pause.'])[j])
 txt('limits',tr('每阶段至少 4 帧且覆盖 ≥70%。差值用未取整数据计算，点为百分点。内外侧按画面倾向推定。','At least 4 valid frames and 70% coverage per phase. Gaps use unrounded values. Sides inferred from image lean.'))
 const items=[a,b].map((t,k)=>{
  const valid=t.metrics.map((r,i)=>({v:r[m],i})).filter(r=>r.v!=null)
  if(valid.length<4)return '<p>'+ 'AB'[k]+tr(' · 缺少可用片段',' · No usable interval')+'</p>'
  const sorted=valid.sort((a,b)=>a.v-b.v),lo=sorted[0],hi=sorted.at(-1)
  const jump=(r,label)=>'<button data-run="'+k+'" data-frame="'+r.i+'">'+label+' '+fmtFlex(r.v)+' · '+((t.edges[0]+r.i)/30).toFixed(2)+' s · '+stages()[stage(t,r.i)]+'</button>'
  return '<div><b>'+'AB'[k]+tr(' · 有效帧极差 ',' · Observed range ')+delta(hi.v-lo.v)+'</b> · '+valid.length+'/'+t.n+'<div>'+jump(lo,tr('最低','Min'))+jump(hi,tr('最高','Max'))+'</div></div>'
 })
 fill('extrema',items.join('')+'<small>'+tr('仅统计可测帧，极值可能受跟踪抖动影响。点击时间回看。','Valid frames only. Extremes can reflect tracking noise. Tap to replay.')+'</small>')
}

// Forward direction is reviewed independently of lean. Use the projected ski line,
// not screen horizontal or the slope of an unreviewed frame.
function skiVector(t,i){
 const n=t.edges[0]+i
 if(![1,-1].includes(t.forward)||!t.sideFrames?.some(([a,b])=>a<=n&&n<b))return null
 const axis=t.axes?.[i],keys=t.slopeKeys
 let slope
 if(axis&&Math.abs(axis[2]-axis[0])>10)slope=(axis[3]-axis[1])/(axis[2]-axis[0])
 else if(keys?.length){
  const j=keys.findIndex(k=>k[0]>=n)
  if(j<0||(!j&&keys[j][0]!==n))return null
  const [b,y]=keys[j]
  if(b===n)slope=y
  else{
   const [a,x]=keys[j-1]
   slope=x+(y-x)*(n-a)/(b-a)
  }
 }
 if(!Number.isFinite(slope))return null
 const u=t.forward/Math.hypot(1,slope)
 return [u,u*slope]
}
function balanceValues(t,i){
 const row=t.metrics[i],p=points(t,i,false),g=flexGeometry(p,t.side),axis=skiVector(t,i)
 row[15]=row[16]=row[17]=null
 if(!g||!axis)return
 const {hip,ankle,length}=g
 ;[hip,midpoint(p[9],p[10]),midpoint(p[1],p[2])].forEach((v,m)=>{
  if(v)row[m+15]=100*((v[0]-ankle[0])*axis[0]+(v[1]-ankle[1])*axis[1])/length
 })
}
function drawBalance(ctx,p,t,i,flip,stroke){
 const u=skiVector(t,i)
 if(!u)return
 if(flip)u[0]*=-1
 const normal=[u[1]*t.forward*(flip?-1:1),-Math.abs(u[0])]
 const origin=midpoint(p[11],p[12]),j=[7,9,1][metric-15],target=midpoint(p[j],p[j+1])
 if(!origin||!target)return
 const along=(p,d,v=u)=>p.map((x,k)=>x+d*v[k])
 const length=(target[0]-origin[0])*u[0]+(target[1]-origin[1])*u[1]
 const base=along(target,-length),tip=along(origin,179)
 ctx.save()
 function line(a,b,c,dash=[]){
  ctx.setLineDash(dash);stroke(a,b,'#10283b',12);stroke(a,b,c,6);ctx.setLineDash([])
 }
 line(along(origin,-100),tip,'#4affec')
 for(const d of [-18,18])line(tip,along(along(tip,-26),d,normal),'#4affec')
 line(origin,along(origin,Math.min(360,distance(origin,base)+50),normal),'white',[13,11])
 line(base,target,'#ffdf35')
 for(const [point,c] of [[origin,'#39ffed'],[target,'#ffdf35']]){
  ctx.beginPath();ctx.arc(...point,10,0,Math.PI*2);ctx.fillStyle=c;ctx.fill();ctx.strokeStyle='#10283b';ctx.lineWidth=4;ctx.stroke()
 }
 ctx.restore()
}
// Compare the same fractions of each phase. Do not pair a late side view with an entire phase.
function pairedBalance(a,b,j,m){
 const rows=[]
 for(let n=0;n<20;n++){
  const f=(n+.5)/20
  const pair=[a,b].map(t=>{
   const i=t.edges[j]-t.edges[0]+Math.floor(f*(t.edges[j+1]-t.edges[j]))
   return {i,v:t.metrics[i]}
  })
  if(pair.every(x=>Number.isFinite(x.v[m])))rows.push({pair,f})
 }
 const enough=rows.length>=5&&[0,1].every(k=>new Set(rows.map(r=>r.pair[k].i)).size>=4)
 const med=(k,id)=>{
  const vs=rows.map(r=>r.pair[k].v[id]).filter(Number.isFinite)
  return enough&&vs.length>=.7*rows.length?median(vs):null
 }
 return {rows,enough,med}
}
function releaseOverview(){
 $('releaseSummary').hidden=false
 txt('releaseTitle',tr('释放阶段 · 逐弯核对','Release · Check each turn'))
 txt('releaseCaption',tr('每弯匹配同方向示范。髋位置以踝为零，膝和髋高显示 A 的数值。均为投影腿长百分比。点行回看，* 仅覆盖局部。','Same-direction demo per turn. Hip offsets start at the ankles. Knee offset and height are for A. All in percent of projected leg length. Tap to replay. * Partial.'))
 const cells=xs=>xs.map(x=>'<span>'+x+'</span>').join('')
 const rows=run.turns.map((_,i)=>{
  const a=list[i],b=bestReference(a,1)
  if(!b)return ''
  const r=pairedBalance(a,b,4,15)
  const fmt=(k,m)=>r.med(k,m)==null?'—':r.med(k,m).toFixed(1)+'%'
  return '<button data-turn="'+i+'" aria-pressed="'+(index[0]===i)+'">'+cells([name(a)+(r.rows.length<14?'*':''),fmt(0,15),fmt(1,15),fmt(0,16),fmt(0,6)])+'</button>'
 })
 fill('releaseRows','<div>'+cells(tr(['我的弯','A 髋','B 髋','A 膝','A 髋高'],['Turn','A hip','B hip','A knee','Height']))+'</div>'+rows.join(''))
 $('releaseRows').onclick=e=>{
  const btn=e.target.closest('button')
  if(!btn)return
  metric=15;$('drawMeasure').checked=true
  select(0,+btn.dataset.turn);compareStage(4)
 }
}
function balanceReview(j){
 const a=choose(0),b=choose(1)
 const data=stages().map((s,k)=>pairedBalance(a,b,k,metric))
 const {rows,enough,med}=data[j]
 const signed=x=>x==null?'—':(x>=.05?'+':'')+(Math.abs(x)<.05?0:x).toFixed(1)+'%'
 const cells=v=>v.map(s=>'<span>'+s+'</span>').join('')
 txt('phaseTitle',tr('前后平衡 · ','Fore–aft · ')+metrics()[metric])
 txt('phaseHint',tr('同阶段配对中位数。末列显示双方可比的阶段比例。点行回看。','Paired phase medians. Last column shows matched coverage. Tap a row to replay.'))
 fill('medians','<div>'+cells([tr('阶段','Phase'),'A','B',tr('覆盖','Paired')])+'</div>'+data.map((r,k)=>'<button data-phase="'+k+'" aria-pressed="'+(k===j)+'">'+cells([stages()[k],signed(r.med(0,metric)),signed(r.med(1,metric)),r.rows.length*5+'%'])+'</button>').join(''))
 const cues=tr([
 '换弯时保持脚踝灵活，观察双脚经过身下时髋部是否跟着移动。',
 '让双脚逐渐倾向新弯，别用上身猛扑去找板头。',
 '保持弯幅相近，观察髋部降低时膝盖与脚踝是否也有变化。',
 '逐渐放松旧外腿。让双脚自然回到髋下，观察小腿和雪靴前部的接触是否突然消失。',
 '缓坡连续做四个圆弯。释放时保持脚踝柔软，让双脚回到髋下。若脚跟持续受力、板头难以引导，试着轻收双脚，避免只弯腰或猛压靴舌。'
 ],[
 'Keep your ankles mobile and let your hips travel as your feet pass beneath you.',
 'Tip the feet into the new turn without lunging for the ski tips.',
 'Use similar arcs. Watch the knees and ankles as the hips lower.',
 'Gradually soften the old outside leg. Notice any sudden loss of shin contact with the boot cuff.',
 'Link four round turns on a gentle slope. Keep ankles mobile. If heel loading persists and the tips feel hard to guide, draw the feet gently back under the hips without folding at the waist or forcing cuff pressure.'
 ])
 const full=rows.length>=14
 let note=tr('缺少足够的共同侧视画面，无法据此判断后坐。可切换到相对髋高看屈伸。','Insufficient paired side views. No backseat inference. Switch to hip height for flexion.')
 if(enough){
  const x=med(0,15),k=med(0,16),s=med(0,17)
  note=(full?'':tr('仅比较局部片段。','Partial interval only. '))+
   (x<0?tr('髋投影在踝后。','Hips project behind the ankles. '):tr('髋投影在踝前或附近。','Hips project at or ahead of the ankles. '))+
   (x<0&&k>0&&s>0?tr('膝与肩仍在踝前，屈膝时也能出现这种组合。','Knees and shoulders remain ahead, which can occur in flexion. '):'')+
   (med(1,15)<0?tr('示范髋部也有靠后投影。','The demo also shows a rearward hip projection. '):'')+
   tr('不能凭此认定后坐。','This does not establish backseat skiing.')
 }
 if(stage(b,frame(b,progress))!==j)note=tr('画面阶段不同，请点上表同步。','Tap a row to align the views. ')+note
 txt('finding',stages()[j]+' · '+note)
 txt('practice',cues[j])
 txt('limits',tr('每阶段等分 20 格，至少 5 格且双方各有 4 个不同有效帧才列数值。低于 70% 只代表局部。机位、板轴误差和侧倾会改变正负号。','20 bins per phase. Requires 5 paired bins and 4 distinct frames each. Below 70% is partial. Perspective, ski-line error and lean can change signs.'))
 const names=metrics()
 const lines=[15,16,17,6,7,8].map(m=>{
  const val=k=>{
   const x=med(k,m)
   return x==null?'—':m>=15?signed(x):x.toFixed(1)+(m===6?'%':'°')
  }
  return '<button data-detail="'+m+'">'+cells([names[m],val(0),val(1)])+'</button>'
 }).join('')
 fill('extrema',enough?'<div class="balanceGrid"><div>'+cells([tr('同一片段','Same window'),'A','B'])+'</div>'+lines+'</div>':'')
 if(enough){
  const times=[0,1].map(k=>[rows[0],rows.at(-1)].map(r=>(([a,b][k].edges[0]+r.pair[k].i)/30).toFixed(2)).join('–')+' s')
  $('extrema').insertAdjacentHTML('beforeend','<small>A '+times[0]+' · B '+times[1]+'</small>')
 }
}

// This is image-plane roll only. Facing direction is reviewed separately from footage.
function shoulderPelvis(t,i){
 const p=t.poses[i],roll=t.metrics[i][3]
 if(!p||roll==null||![14,15,16,17].every(j=>Number.isFinite(p[j])))return null
 const width=p[16]-p[14]
 if(width<10||t.sideFrames?.some(([a,b])=>a<=t.edges[0]+i&&t.edges[0]+i<b))return null
 return roll-t.side*Math.atan2(p[17]-p[15],width)*180/Math.PI
}
function drawSeparation(ctx,p,t,i,stroke){
 if(t.metrics[i][18]==null)return
 ctx.save()
 for(const [idx,c] of [[1,'#ffe344'],[7,'#52fff1']]){
  const a=p[idx],b=p[idx+1],mid=midpoint(a,b)
  if(!mid)continue
  const left=a[0]<b[0]?a:b,right=a[0]<b[0]?b:a
  const dy=(right[1]-left[1])/(right[0]-left[0])
  const width=Math.min(115,Math.max(distance(a,b)/2,68))/Math.hypot(1,dy)
  const u=[mid[0]-width,mid[1]-width*dy],v=[mid[0]+width,mid[1]+width*dy]
  stroke(u,v,'#102635',12);stroke(u,v,c,6)
  for(const pt of [a,b]){
   ctx.beginPath();ctx.arc(...pt,8,0,Math.PI*2);ctx.fillStyle=c;ctx.fill();ctx.strokeStyle='#102635';ctx.lineWidth=3;ctx.stroke()
  }
 }
 ctx.restore()
}
function steeringReview(j){
 const a=choose(0),b=choose(1)
 const tips=tr([
 '双手保持在视野里，让双脚从身下穿过。观察是否有一只手突然横扫过胸口。',
 '在缓坡做四个圆弯，双手像托着托盘。先从脚踝和双腿启动，允许胸口自然跟随。',
 '让大腿在髋关节里转动。检查内手是否突然下探、外手是否横过胸口，无需把双肩硬摆平。',
 '继续用双腿引导板头完成弧线，让胸口顺势跟进，别把肩向反方向锁住。',
 '逐渐放松旧外腿，双手向前准备下一弯。若必须猛扭回来，下一趟减少刻意反拧。'
 ],[
 'Keep the hands visible as the feet pass under you. Watch for a hand sweeping across your chest.',
 'On a gentle pitch link four round turns with hands as if carrying a tray. Start with ankles and legs. Let the torso follow.',
 'Turn the thighs in their sockets. Watch for a diving inside hand or outside hand crossing the chest. Avoid forcing level shoulders.',
 'Guide the ski tips through the arc with your legs. Let the chest follow instead of locking the shoulders against the turn.',
 'Soften the old outside leg and prepare the hands. If you have to unwind abruptly, use less deliberate counter next run.'
 ])
 txt('phaseTitle',tr('上下身分离 · ','Upper/lower separation · ')+stages()[j])
 txt('phaseHint',tr('先看板尖，再看胸口和双手。缩略图和评语沿用原画面方向。','Watch the tips, then the jacket zipper and hands. Notes use the original, unmirrored directions.'))
 const panel=$('medians')
 panel.replaceChildren()
 for(const [k,t] of [a,b].entries()){
  const line=document.createElement('p')
  line.className='steerNote'
  const title=document.createElement('strong')
  title.textContent='AB'[k]+' · '+name(t)+'　'
  line.append(title,(run.autoComparison?autoObservation(t,j,true):lang(t.steering[j])))
  panel.append(line)
 }
 const same=stage(b,frame(b,progress))===j
 txt('finding',!same?tr('当前画面阶段不同，点阶段按钮同步。','Tap a phase to align the frames.'):tr([
 '胸口较早回中，也可能是准备换弯。只有肩先猛转、随后板头被带走，才值得怀疑带转。',
 '对照双手有没有先横扫，再看板头。现有画面不足以认定你靠甩肩起弯。',
 '胸口仍可见、板头已转横，提示双腿有独立转向。手和肩一高一低不能证明反拧。',
 '检查肩与板是否持续向相反方向旋转。转为侧视或出现遮挡时，无法判断反拧幅度。',
 '留意是否要突然把肩扭回来。现有侧视不足以确认或排除短暂反拧。'
 ],[
 'Early recentering can prepare the next turn. Look for a sudden shoulder swing followed by the skis.',
 'Compare hand sweep against the tips. The footage does not establish a shoulder-led start.',
 'A visible chest as tips turn across suggests some independent steering. Uneven hands or shoulders do not establish counter-rotation.',
 'Look for sustained opposite movements. Oblique views and occlusions limit judgments of counter-rotation.',
 'Check for abrupt unwinding. The side view cannot establish or rule out a brief twist.'
 ])[j])
 if(same&&j===1&&a.windows[j][2]!=null&&b.windows[j][2]!=null){
  const diff=a.windows[j][2]-b.windows[j][2]
  const gap=Math.abs(diff).toFixed(1)+'°'
  $('finding').append(tr(' 你的下肢与躯干侧倾差比示范'+(diff<0?'小':'大')+gap+'。这说明侧倾配合有差异，不能证明肩带转。',' Your legs-minus-torso tilt is '+gap+(diff<0?' smaller':' larger')+' than the demo. This describes lateral movement only.'))
 }
 if(run.autoComparison)txt('finding',pairedCue(a,b,j,18))
 else if(same&&j===2&&a.side<0&&b.side<0){
  txt('finding',tr('双方的内手都随侧倾降低。重点看手有没有横扫过胸前或突然往后甩，不能只凭手低判断反拧。','Both inside hands lower with lean. Look for a sweep across the chest or a sudden backward pull. Hand height alone cannot establish counter-rotation.'))
 }
 txt('practice',tips[j])
 txt('limits',tr('下表是阶段中位数，至少 4 帧且覆盖 70% 才显示。侧倾差不能换算成水平旋转角。','Phase medians require four frames and 70% coverage. Image-plane tilts do not measure yaw.'))
 const cells=v=>v.map(s=>'<span>'+s+'</span>').join('')
 const degree=x=>x==null?'—':x.toFixed(1)+'°'
 fill('extrema','<div class="balanceGrid"><div>'+cells([tr('侧倾对照','Tilt comparison'),'A','B'])+'</div>'+[18,3,2].map(m=>'<button data-detail="'+m+'">'+cells([m===18?tr('肩髋倾角差','Roll gap'):metrics()[m],degree(a.windows[j][m]),degree(b.windows[j][m])])+'</button>').join('')+'</div>')
}
function startReview(item,m){
 const i=list.findIndex(t=>!t.run&&t.number===item.turn)
 if(i<0)return
 $('zoom').value='0';$('zoom').onchange()
 phased=true;metric=m;$('drawMeasure').checked=true
 select(0,i)
 progress=position(choose(0),item.frame-choose(0).edges[0]);refresh()
 $('player').scrollIntoView()
}
function setupSteering(){
 const review=run.separationReview
 if(!review)return
 $('steerSummary').hidden=false
 const h=document.createElement('strong'),p=document.createElement('p')
 h.textContent=lang(review.title);p.textContent=lang(review.note)
 $('steerSummary').replaceChildren(h,p)
 for(const item of review.jumps){
  const b=document.createElement('button')
  b.textContent=lang(item.label);b.onclick=()=>startReview(item,18)
  $('steerSummary').append(b)
 }
 $('compareSequence').hidden=metric!==18
 if(metric!==18)return
 txt('quickReplay',tr('慢放本阶段 · 0.25×','Replay phase · 0.25×'))
 txt('quickLabel',tr('点选起段、中段、末段核对动作先后','Tap early, middle or late frames to check the order'))
 txt('location',tr('黄线连双肩，青线连双髋。读数为肩线倾角减髋线倾角，正值表示内肩相对更低。','Yellow shoulders and teal hips. Shoulder tilt minus hip tilt. Positive means more inside drop at the shoulders.'))
 txt('key',tr('旋转看连续画面，数值只表示侧倾。偏侧或遮挡时不显示。','Review rotation in motion. Numbers show tilt only. Side views and unclear points are masked.'))
 txt('definition',tr('肩线、髋线相对水平测量，向弯内降低为正。画面中的线不能还原胸口、骨盆或雪板的三维朝向。','Tilt is measured from horizontal, positive down toward the inside. These lines cannot resolve 3D heading.'))
}
let stripKey='',phaseEnd=null
function updateStrip(j){
 const key=[j,en,...index].join('/')
 if(stripKey===key)return
 stripKey=key
 const strip=$('sequence')
 strip.replaceChildren()
 for(const k of [0,1]){
  const t=choose(k)
  for(const [r,f] of [.15,.5,.85].entries()){
   const i=t.edges[j]-t.edges[0]+Math.floor(f*(t.edges[j+1]-t.edges[j]))
   const btn=document.createElement('button'),img=document.createElement('img')
   img.src='data:image/webp;base64,'+t.frames[i]
   img.alt='AB'[k]+' '+stages()[j]+' '+tr(['起段','中段','末段'],['early','middle','late'])[r]
   btn.append(img,'AB'[k]+' '+((i+t.edges[0])/30).toFixed(2)+' s')
   btn.onclick=()=>{pause();phased=true;progress=(j+f)/5;refresh()}
   strip.append(btn)
  }
 }
}
$('quickReplay').onclick=()=>{
 const j=stage(choose(0),frame(choose(0),progress))
 pause();phased=true;progress=j/5;phaseEnd=(j+1)/5
 $('speed').value='0.25×';refresh();toggle()
}

// Work perpendicular to the mean shin, not across screen x. These are NOT ski axes.
function shinGeometry(p){
 if(!p||[9,10,11,12].some(j=>!p[j]))return null
 const shins=[9,10].map(j=>[p[j][0]-p[j+2][0],p[j][1]-p[j+2][1]])
 const x=shins[0][0]+shins[1][0],y=shins[0][1]+shins[1][1],n=Math.hypot(x,y)
 if(n<40||shins.some(s=>s[1]>=-10))return null
 const cross=[-y/n,x/n],along=[x/n,y/n]
 const gap=j=>(p[j+1][0]-p[j][0])*cross[0]+(p[j+1][1]-p[j][1])*cross[1]
 const angle=shins.map(([dx,dy])=>Math.atan2(dx,-dy)*180/Math.PI)
 return {cross,along,ankles:gap(11),knees:gap(9),inward:angle[0]-angle[1]}
}
function coordinationValues(t,i){
 const row=t.metrics[i],n=t.edges[0]+i
 row[19]=row[20]=row[21]=null
 if(!t.front||n<t.front[0]||n>=t.front[1]||(t.frontFrames&&!t.frontFrames.some(([x,y])=>x<=n&&n<y)))return
 const p=points(t,i,false),s=shinGeometry(p),g=flexGeometry(p,t.side)
 if(!s||!g||s.ankles<.10*g.length||s.knees<.045*g.length)return
 row[19]=s.inward
 row[20]=100*s.ankles/g.length
 row[21]=100*s.knees/g.length
}
function drawCoordination(ctx,p,t,i,stroke){
 if(!Number.isFinite(t.metrics[i][metric]))return
 const s=shinGeometry(p)
 if(!s)return
 ctx.save()
 function line(a,b,c,dash=[]){
  ctx.setLineDash(dash);stroke(a,b,'#102537',12);stroke(a,b,c,6);ctx.setLineDash([])
 }
 const shift=(pt,d)=>pt.map((x,k)=>x+d*s.along[k])
 for(let j of [9,10]){
  const color=j===9?'#ffeb4a':'#47fff0'
  line(p[j],p[j+2],color)
  for(const pt of [p[j],p[j+2]]){
   ctx.beginPath();ctx.arc(...pt,8,0,Math.PI*2);ctx.fillStyle=color;ctx.fill();ctx.strokeStyle='#112537';ctx.lineWidth=4;ctx.stroke()
  }
 }
 for(const j of [9,11]){
  if(metric===20&&j===9||metric===21&&j===11)continue
  const mid=midpoint(p[j],p[j+1])
  const ends=[p[j],p[j+1]].map(v=>shift(v,(j===9?20:-20)+(mid[0]-v[0])*s.along[0]+(mid[1]-v[1])*s.along[1]))
  for(let k=0;k<2;k++)line(p[j+k],ends[k],'white',[5,8])
  line(ends[0],ends[1],'#ffa3d5')
 }
 ctx.restore()
}
function setupCoordination(){
 const r=run.coordination
 if(!r)return
 const box=$('skiSummary')
 box.hidden=false;box.replaceChildren()
 const heading=document.createElement('strong'),note=document.createElement('p')
 heading.textContent=lang(r.title);note.textContent=lang(r.note)
 box.append(heading,note)
 for(const item of r.jumps){
  const b=document.createElement('button')
  b.textContent=lang(item.label);b.onclick=()=>startReview(item,19)
  box.append(b)
 }
 $('skiGrid').hidden=metric<19||metric>=22
 if(metric<19||metric>=22)return
 txt('location',tr([
 '黄线和青线连接两侧膝与踝。正值越大，画面中两条小腿向膝部靠拢越明显。负值表示向膝部分开。',
 '粉线是垂直于两小腿平均方向的踝间距，按画面腿长归一化。用它观察站距变化，无法换算成板距厘米数。',
 '粉线是垂直于两小腿平均方向的膝间距。结合踝间距查看双膝是否相对靠近。'
 ],[
 'Yellow and teal connect knees to ankles. Positive means the projected shins converge toward the knees. Negative means they diverge.',
 'Pink shows the ankle gap across the mean shin direction, normalized to projected leg length. It is a stance proxy, not ski spacing in cm.',
 'Pink shows the knee gap across the mean shin direction. Compare with ankle spacing to check for inward convergence.'
 ])[metric-19])
 txt('key',tr('仅在复核的近正面片段测量。小腿夹角与雪板夹角是不同的量。','Reviewed near-frontal intervals only. Shin convergence and ski divergence are different measures.'))
 txt('definition',tr('膝、踝间距除以两腿平均投影长度。只比同阶段、相近机位。转向、衣物与膝部遮挡会改变读数。','Knee and ankle gaps use average projected leg length. Compare similar views. Steering, clothing and occlusion affect estimates.'))
 txt('quickReplay',tr('慢放本阶段 · 0.25×','Replay phase · 0.25×'))
 txt('quickLabel',tr('先看膝踝，再看两个板头','Compare knees and ankles, then both tips'))
 $('compareSequence').hidden=false
 txt('skiTitle',tr('逐弯核对 · 入弯与弯中','Turn review · Initiation and shaping'))
 txt('skiIntro',tr('同方向配对。点行回看小腿内收角。星号表示共同可测部分不足阶段的 70%。','Same-direction pairs. Tap a row to see shin convergence. * Less than 70% of the phase paired.'))
 const cells=xs=>xs.map(x=>'<span>'+x+'</span>').join('')
 const rows=run.turns.map((_,i)=>{
  const a=list[i],b=bestReference(a,1)
  if(!b)return ''
  const values=[1,2].flatMap(j=>{
   const pair=pairedBalance(a,b,j,19)
   return [0,1].map(k=>pair.enough?pair.med(k,19).toFixed(1)+'°'+(pair.rows.length<14?'*':''):'—')
  })
  return '<button data-ski="'+i+'" aria-pressed="'+(i===index[0])+'">'+cells([name(a),...values])+'</button>'
 })
 fill('skiRows','<div>'+cells(tr(['弯次','A 入弯','B 入弯','A 弯中','B 弯中'],['Turn','A entry','B entry','A mid','B mid']))+'</div>'+rows.join(''))
 $('skiRows').onclick=e=>{
  const btn=e.target.closest('button')
  if(!btn)return
  metric=19;select(0,+btn.dataset.ski);compareStage(1)
 }
}
function tipFrames(j){
 const root=$('skiFrames')
 root.replaceChildren()
 const heading=document.createElement('strong')
 heading.textContent=tr('板头放大 · 同阶段选帧','Tip close-ups · Same phase')
 root.append(heading)
 const holder=document.createElement('div');holder.className='tipPair'
 for(let k=0;k<2;k++){
  const t=choose(k),mark=t.skiShots[j],n=mark[0],i=n-t.edges[0]
  const btn=document.createElement('button'),canvas=document.createElement('canvas')
  canvas.width=400;canvas.height=220
  const img=new Image()
  img.onload=()=>{
   const ctx=canvas.getContext('2d')
   ctx.drawImage(img,0,-161,400,400)
   for(let z=1;z<mark.length;z+=2){
    ctx.beginPath();ctx.arc(mark[z],mark[z+1]-161,12,0,2*Math.PI)
    ctx.lineWidth=6;ctx.strokeStyle='#10283b';ctx.stroke()
    ctx.lineWidth=3;ctx.strokeStyle='#ffed56';ctx.stroke()
   }
  }
  img.src='data:image/webp;base64,'+t.frames[i]
  btn.append(canvas,'AB'[k]+' · '+(n/30).toFixed(2)+' s')
  btn.onclick=()=>{pause();phased=true;progress=position(t,i);refresh();$('player').scrollIntoView()}
  holder.append(btn)
 }
 root.append(holder)
 const sub=document.createElement('small')
 sub.textContent=tr('原方向，独立选帧。黄圈标出可辨的板头，重叠或不清时不标。点图回看，不用圈距估算前后差。','Original views, independently sampled. Rings indicate discernible tips only. Tap to replay. Ring spacing cannot measure tip lead.')
 if(run.autoComparison)sub.textContent=tr('自动选取阶段中点，点图回看，未定位板头。','Phase midpoint. Tap to replay. Tips not tracked.')
 root.append(sub)
}
function coordinationReview(j){
 const a=choose(0),b=choose(1),pair=pairedBalance(a,b,j,metric)
 txt('phaseTitle',tr('双板协调 · ','Ski coordination · ')+stages()[j])
 txt('phaseHint',tr('同阶段配对中位数。点指标切换曲线和画面标注。','Paired phase medians. Tap a measure to update the chart and guides.'))
 const cells=xs=>xs.map(x=>'<span>'+x+'</span>').join('')
 const labels=tr(['小腿内收角','踝间距比','膝间距比'],['Shin gap angle','Ankle gap','Knee gap'])
 fill('medians','<div>'+cells([tr('投影','Projected'),'A','B','A − B'])+'</div>'+[19,20,21].map((m,k)=>{
  const x=pair.med(0,m),y=pair.med(1,m),unit=m===19?'°':'%'
  const fm=v=>v==null?'—':v.toFixed(1)+unit
  const d=x==null||y==null?'—':(x-y).toFixed(1)+(m===19?'°':tr(' 点',' pp'))
  return '<button data-angle="'+m+'" aria-pressed="'+(metric===m)+'">'+cells([labels[k],fm(x),fm(y),d])+'</button>'
 }).join(''))
 const entry=pairedBalance(a,b,1,20),mid=pairedBalance(a,b,2,20)
 const summary=$('skiNotes')
 summary.replaceChildren()
 const gaps=k=>[entry,mid].map(r=>r.enough?r.med(k,20).toFixed(1)+'%':'—').join(' → ')
 const items=tr([
 name(a)+' · 踝间距比（入弯 → 弯中）　A '+gaps(0)+'　B '+gaps(1),
 '粉色标尺表示膝间距或踝间距，占投影腿长的比例。朝向变化也会改变投影，别为追求恒定读数而夹板。',
 '双板平行性　可辨画面中两板大致同向。板尾被雪雾或另一块板挡住时，无法排除短暂开合，也无法可靠量出夹角。',
 '板头前后差　对照第 4 弯收弯和释放，两段都能看到板头错开。留意内脚是否持续向前跑，优先保持脚踝灵活，避免强行把板头拉齐。'
 ],[
 name(a)+' · Ankle gap (entry → shaping)   A '+gaps(0)+'   B '+gaps(1),
 'Pink bars show knee or ankle gaps as percentages of projected leg length. Perspective changes them. Avoid squeezing skis to hold a number.',
 'Parallelism · Both skis generally point the same way where visible. Overlapping tails and spray mask brief divergence and prevent reliable ski angle measurements.',
 'Tip lead · At turn 4 finish and release both clips show some stagger. Watch for an inside foot that rushes ahead. Keep ankles supple without forcing the tips even.'
 ])
 if(run.autoComparison)items.splice(2,2,tr('自动分析不标板头，板尖错位与平行性请在慢放中核对。','Review tip lead and parallelism visually. No automatic tip labels.'))
 for(const item of items){const p=document.createElement('p');p.textContent=item;summary.append(p)}
 const notes=$('extrema');notes.replaceChildren()
 for(const [k,t] of [a,b].entries()){
  const p=document.createElement('p')
  p.textContent='AB'[k]+' · '+(run.autoComparison?autoObservation(t,j):lang(t.coordination[j]));notes.append(p)
 }
 const diff=pair.med(0,19)!=null&&pair.med(1,19)!=null?pair.med(0,19)-pair.med(1,19):null
 const text=diff==null?tr('没有足够的共同正面帧，改看板头与板尾走向。','Not enough paired frontal views. Check tip and tail direction visually.'):
 Math.abs(diff)<3?tr('两侧小腿夹角的阶段差值较小，先观察两脚是否同步换边。','The shin angles are similar. Check how the feet tip together.'):
 diff>0?tr('你的小腿比示范更向膝部靠拢。留意内腿是否仍偏直、外膝是否先向内压。仅凭此项无法判断双板是否平行。','Your shins converge more. Check for a straighter inside leg or the outside knee pressing inward first. This cannot establish ski parallelism.'):
 tr('示范的小腿投影更向内靠拢。请结合转向和机位判断。','The demo shows more projected convergence. Check turn direction and camera angle.')
 txt('finding',(stage(b,frame(b,progress))!==j?tr('当前帧阶段不同，点阶段名同步。','Tap a phase to align. '):'')+text)
 const cues=tr([
 '双脚保持自然间距，松开旧外腿。看换边时是否突然并脚或把一只板尾蹬出去。',
 '在缓坡做四个圆弯。两脚一起换边，感受内脚向小趾侧倾，内膝随脚移动。别把外膝单独往里压。',
 '逐渐收短内腿，给内膝留空间。不要硬掰双膝或刻意夹紧雪板。复拍看两条小腿是否更同步。',
 '让两板沿圆弧继续走。若内脚持续冲到前面，试着轻轻收回内脚，保留自然错位。',
 '慢放换弯前后，检查双脚是否顺畅通过身下。不要为了板头齐平而强行推拉双脚。'
 ],[
 'Use a comfortable stance. Soften the old outside leg and check for abrupt narrowing or a tail pushed outward.',
 'Link four round turns on a gentle pitch. Tip both feet together, letting the inside foot roll toward its little-toe edge. Avoid pressing only the outside knee inward.',
 'Shorten the inside leg progressively. Leave room for its knee without forcing knees apart or squeezing skis together.',
 'Guide both skis around the arc. If the inside foot keeps rushing ahead, gently draw it back while allowing natural lead.',
 'Check for a smooth passage underneath. Avoid pushing or pulling the feet to make tips even.'
 ])
 txt('practice',cues[j])
 txt('limits',tr('共同可测 '+pair.rows.length*5+'%。每阶段采样 20 格，至少 5 格且双方各 4 帧。低于 70% 仅代表局部。差值用未取整数值计算。','Paired coverage '+pair.rows.length*5+'%. At least 5 of 20 bins and 4 frames each. Below 70% is partial.'))
 tipFrames(j)
}

// Signed projected reach, never a force estimate. Only the reviewed front
// interval of entry and shaping has an unambiguous leg assignment here.
function legReach(t,i){
 const n=t.edges[0]+i
 if(!t.front||n<t.front[0]||n>=t.front[1]||n<t.edges[1]||n>=t.edges[3]||
    !Number.isFinite(t.metrics[i][19])||![1,-1].includes(t.side))return null
 const p=points(t,i,false),g=flexGeometry(p,t.side)
 if(!g||p[8][0]-p[7][0]<.07*g.length)return null
 const [inside,outside]=g.limbs.map(([,hip,,ankle])=>distance(hip,ankle))
 if(Math.min(inside,outside)<.45*g.length)return null
 return 200*(outside-inside)/(outside+inside)
}
function drawReach(ctx,p,t,i,stroke){
 if(!Number.isFinite(t.metrics[i][22]))return
 const g=flexGeometry(p,t.side)
 if(!g)return
 ctx.save()
 g.limbs.forEach(([,h,k,a],side)=>{
  const col=side?'#ffe046':'#42ffe0',ink='#0c2337'
  for(const [u,v] of [[h,k],[k,a]]){
   stroke(u,v,ink,12);stroke(u,v,col,6)
  }
  ctx.setLineDash([10,9]);stroke(h,a,ink,6);stroke(h,a,'white',3);ctx.setLineDash([])
  for(const pt of [h,k,a]){
   ctx.beginPath();ctx.arc(...pt,8,0,2*Math.PI);ctx.fillStyle=col;ctx.fill();ctx.lineWidth=4;ctx.strokeStyle=ink;ctx.stroke()
  }
  const dir=k[0]<g.limbs[1-side][2][0]?-1:1
  const x=Math.max(55,Math.min(565,k[0]+dir*102)),y=Math.min(505,Math.max(87,k[1]-10))
  stroke(k,[x,y],ink,4)
  ctx.font=en?'bold 32px system-ui':'bold 40px system-ui'
  ctx.textAlign='center';ctx.fillStyle=ink;ctx.fillRect(x-45,y-27,90,54);ctx.fillStyle=col
  ctx.fillText(side?tr('外','OUT'):tr('内','IN'),x,y+13)
 })
 ctx.restore()
}
function setupSupport(){
 $('returnSupport').hidden=!run.support||metric===22
 txt('returnSupport',tr('回到外腿支撑','Back to outside support'))
 $('returnSupport').onclick=()=>{pause();metric=22;refresh()}
 const box=$('supportSummary')
 box.hidden=$('supportGrid').hidden=metric!==22
 if(metric!==22)return
 box.replaceChildren()
 const h=document.createElement('strong'),p=document.createElement('p')
 h.textContent=lang(run.support.title);p.textContent=lang(run.support.note)
 box.append(h,p)
 for(const item of run.support.jumps){
  const btn=document.createElement('button')
  btn.textContent=lang(item.label);btn.onclick=()=>startReview(item,22);box.append(btn)
 }
 txt('quickReplay',tr('慢放本阶段 · 0.25×','Replay phase · 0.25×'))
 txt('quickLabel',tr('先看外腿，再看内腿如何收短','Watch the outside leg, then the inside leg'))
 $('compareSequence').hidden=false
 txt('location',tr('黄色为外腿，青色为内腿。白虚线连接髋与踝。正值表示外腿在画面中伸得更长。','Yellow outside leg, teal inside leg. White dashes connect hip to ankle. Positive means greater projected outside reach.'))
 txt('key',tr('读数是两条髋踝连线的长度差，除以两者均长。不能换算成承重比例。','Difference in hip-to-ankle spans divided by their mean. This does not measure load.'))
 txt('definition',tr('仅用复核过的近正面入弯、弯中片段。按弯的倾向和画面位置推定内外腿。机位、腿部前后错位和遮挡都会影响投影。曲线断开表示证据不足。','Reviewed frontal entry and shaping only. Leg identity follows turn side and image position. Viewpoint, stagger and occlusion affect projected reach. Gaps are withheld.'))
 txt('supportTitle',tr('五个弯 · 外腿与内腿的伸展差','Projected reach gap across turns'))
 txt('supportIntro',tr('每行与同向示范配对。点行回看弯中。* 表示可比片段不足该阶段 70%。','Each turn uses a matching demo. Tap to review shaping. * Less than 70% paired coverage.'))
 const cells=xs=>xs.map(x=>'<span>'+x+'</span>').join('')
 const rows=run.turns.map((_,i)=>{
  const a=list[i],b=bestReference(a,1)
  if(!b)return ''
  const values=[1,2].flatMap(j=>{
   const pair=pairedBalance(a,b,j,22)
   return [0,1].map(k=>pair.enough?pair.med(k,22).toFixed(1)+'%'+(pair.rows.length<14?'*':''):'—')
  })
  return '<button data-turn="'+i+'" aria-pressed="'+(index[0]===i)+'">'+cells([name(a),...values])+'</button>'
 })
 fill('supportRows','<div>'+cells(tr(['弯次','A 入弯','B 入弯','A 弯中','B 弯中'],['Turn','A entry','B entry','A mid','B mid']))+'</div>'+rows.join(''))
 $('supportRows').onclick=e=>{
  const btn=e.target.closest('button')
  if(btn){select(0,+btn.dataset.turn);compareStage(2)}
 }
 txt('supportDrillTitle',tr('雪上自检 · 两板都留在雪面','On-snow check · Keep both skis on the snow'))
 txt('supportDrill',tr('在熟悉的缓坡上，用相近速度做两组各四个圆弯。第一组照常滑，留意弯中哪只脚更有支撑感。第二组换边后逐渐放松新内腿，让内板轻贴雪面，感受外脚支撑是否自然增加。若必须把肩甩向外侧、锁直外膝或蹬开板尾，先减小倾斜，回到自然站姿。','On a familiar gentle pitch, make two sets of four round turns at similar speed. First notice which foot feels more supported. Next soften the new inside leg after transition while keeping both skis on the snow. Feel whether support builds gradually under the outside foot. If you swing your shoulders, lock the knee or push out the tail, reduce the tilt and reset.'))
}
function supportReview(j){
 const a=choose(0),b=choose(1)
 const front=j===1||j===2
 const pair=pairedBalance(a,b,j,front?22:6)
 const cells=xs=>xs.map(x=>'<span>'+x+'</span>').join('')
 const ids=front?[22,19,20,21,6]:j===0?[6,14,1]:[6,14,7,8]
 const labels=tr({22:'外内腿伸展差',19:'小腿内收角',20:'踝间距比',21:'膝间距比',6:'相对髋高',14:'髋踝直距比',1:'下肢倾角',7:'内膝角',8:'外膝角'},
 {22:'Reach gap',19:'Convergence',20:'Ankle gap',21:'Knee gap',6:'Hip height',14:'Hip reach',1:'Leg lean',7:'Inside knee',8:'Outside knee'})
 txt('phaseTitle',tr('外腿支撑 · ','Outside support · ')+stages()[j])
 txt('phaseHint',front?tr('用同一批配对画面看伸展、A 字腿和髋高。点行可切换指标。','Reach, shin alignment and height use the same paired samples. Tap a measure to switch.'):tr('本阶段不估算内外腿长差。用髋高和可辨的屈伸动作复核。','No leg reach comparison in this phase. Check hip height and visible flexion.'))
 const rows=ids.map(m=>{
  const samples=m===7||m===8?pairedBalance(a,b,j,m):pair
  const x=samples.med(0,m),y=samples.med(1,m),angle=[1,7,8,19].includes(m)
  const val=v=>v==null?'—':v.toFixed(1)+(angle?'°':'%')
  const gap=x==null||y==null?'—':(x-y).toFixed(1)+(angle?'°':tr(' 点',' pp'))
  return '<button data-angle="'+m+'" aria-pressed="'+(m===22)+'">'+cells([labels[m],val(x),val(y),gap])+'</button>'
 })
 fill('medians','<div>'+cells([tr('配对中位数','Medians'),'A','B','A − B'])+'</div>'+rows.join(''))
 const why=tr([
  '旧外腿正在变轻，新外腿开始接手。只看身体升降，无法断定换脚是否完成。',
  '观察膝盖靠近时外腿是否仍在伸展。膝踝排列和承重是两个问题。',
  '外腿较长可与外腿支撑相容，也可能受髋部位置和视角影响。不能据此认定内脚承重过多。',
  '外腿开始弯曲可能是自然释放。看它是否突然缩短、同时弯形中断。',
  '观察双脚是否平顺回到身下。旧外腿在这里变轻，不能据此认定弯中支撑不足。'
 ],[
  'The old outside leg unloads as the new one takes over. Height alone cannot confirm the transfer.',
  'Check whether the outside leg still extends as knees converge. Knee alignment and load are distinct.',
  'Longer projected outside reach can accompany support. Pelvis position and perspective also affect it. It cannot establish excess inside load.',
  'Bending the outside leg may be a normal release. Check for sudden shortening combined with a break in the arc.',
  'Watch the feet return underneath. Releasing the old outside ski here cannot establish inadequate support earlier.'
 ])[j]
 const cues=tr([
  '先放松旧外腿，让双脚从髋下通过，别急着蹬直新外腿。',
  '两脚协调换边，让新内脚向小趾侧轻轻倾斜。内膝随脚移动，避免只把外膝压向内侧。',
  '内腿逐渐收短，内板轻贴雪面。外膝保持弹性，感受外脚能否稳定引导圆弧。',
  '保持板头沿弧线走，渐渐放松旧外腿。别为了显得腿长而锁膝。',
  '让双脚回到身下，感觉两脚间的支撑平顺交接，避免突然站起再换脚。'
 ],[
  'Soften the old outside leg. Let the feet pass underneath without pushing the new outside leg straight.',
  'Tip both feet together toward the new turn. Let the inside knee follow its foot instead of pressing just the outside knee inward.',
  'Shorten the inside leg progressively. Keep its ski brushing the snow. Maintain a supple outside knee and feel for steady support.',
  'Guide the tips around the arc while easing off the old outside leg. Avoid locking the knee.',
  'Let the feet come underneath. Feel support transfer smoothly without a sudden rise.'
 ])[j]
 const matched=b.side===a.side
 let comparison=matched&&front&&pair.enough?(run.autoComparison?pairedCue(a,b,j,22):lang(a.support[j-1]))+' ':''
 if(matched&&!front&&pair.med(0,6)!=null&&pair.med(1,6)!=null){
  const delta=pair.med(0,6)-pair.med(1,6),d=Math.abs(delta).toFixed(1)
  comparison=Math.abs(delta)<.05?tr('相对髋高与示范相近。','Relative hip height matches the demo. '):
   tr('你的相对髋高比示范'+(delta>0?'高':'低')+d+' 个百分点。','Your relative hip height is '+d+' percentage points '+(delta>0?'higher':'lower')+' than the demo. ')
 }
 if(!pair.enough)comparison=tr('可比帧不足，先看慢放。','Too few paired frames. Review the slow replay. ')
 const mismatch=stage(b,frame(b,progress))!==j?tr('当前画面阶段不同，点阶段名同步。','Tap the phase to align. '):''
 txt('finding',mismatch+comparison+why)
 txt('practice',cues)
 const pct=pair.rows.length*5
 const coverage=front?tr('伸展差','Reach'):tr('髋高','Height')
 const knee=j>=3?tr(' 膝角配对覆盖 ',' Knee coverage ')+pairedBalance(a,b,j,8).rows.length*5+tr('%。','%.'):''
 txt('limits',coverage+tr('配对覆盖 ',' coverage ')+pct+tr('%。','%.')+knee+tr(' 每阶段取 20 格，至少 5 格且双方各 4 帧。低于 70% 仅代表局部。',' 20 bins per phase. Minimum 5 bins and 4 frames each. Under 70% is partial.'))
 const holder=$('extrema');holder.replaceChildren()
 for(const [k,t] of [a,b].entries()){
  const line=document.createElement('p')
  line.textContent='AB'[k]+' · '+name(t)+'　'+(run.autoComparison?autoObservation(t,j):lang(t.coordination[j]))
  holder.append(line)
 }
 if(!matched)txt('limits',tr('当前选择为不同方向，请先匹配同方向示范。','Different turn directions selected. Match directions before comparing.')+' '+$('limits').textContent)
}

let threshold=25,previous=null,sessionDate=null
function edgeValues(t,i){
 const r=t.metrics[i]
 r[23]=r[24]=r[25]=null
 if(!Number.isFinite(r[19])||![1,-1].includes(t.side))return
 const p=points(t,i,false)
 const angles=[9,10].map(j=>t.side*Math.atan2(p[j][0]-p[j+2][0],p[j+2][1]-p[j][1])*180/Math.PI)
 if(t.side<0)angles.reverse()
 r[23]=(angles[0]+angles[1])/2
 ;[r[24],r[25]]=angles
}
function onset(t,m,deg){
 const valid=i=>Number.isFinite(t.metrics[i]?.[m])
 for(let i=0;i+2<t.metrics.length;i++){
  if([i,i+1,i+2].every(n=>valid(n)&&t.metrics[n][m]>=deg))
   return {i,bound:!valid(i-1),pct:100*i/t.metrics.length}
 }
 return null
}
function drawEdge(ctx,p,t,i,stroke){
 const row=t.metrics[i]
 if(row[23]==null)return
 ctx.save()
 for(let k=0;k<2;k++){
  const j=9+(t.side>0?k:1-k),u=p[j],v=p[j+2],r=distance(u,v)
  const col=k?'#40ffe2':'#ffe355',ink='#092339',z=[v[0],v[1]-r]
  ctx.setLineDash([9,9]);stroke(v,z,ink,7);stroke(v,z,'white',4);ctx.setLineDash([])
  stroke(v,u,ink,13);stroke(v,u,col,7)
  const a=Math.atan2(u[1]-v[1],u[0]-v[0])
  ctx.beginPath();ctx.arc(...v,r*.46,-Math.PI/2,a,a< -Math.PI/2);ctx.strokeStyle=col;ctx.lineWidth=6;ctx.stroke()
  const x=Math.max(68,Math.min(552,u[0]+(u[0]<p[19-j][0]?-118:118))),y=Math.min(490,u[1]-10)
  stroke(u,[x,y],ink,4);ctx.fillStyle=ink;ctx.fillRect(x-62,y-27,124,54)
  ctx.fillStyle=col;ctx.font='bold 39px system-ui';ctx.textAlign='center';ctx.fillText(Math.round(row[24+k])+'°',x,y+14)
 }
 ctx.restore()
}
const edgeCells=xs=>xs.map(v=>'<span>'+v+'</span>').join('')
function edgeTimes(t){
 return [24,25].map(m=>{
  const o=onset(t,m,threshold)
  return o?(o.bound?'≤':'')+o.pct.toFixed(1)+'%':'—'
 })
}
function edgeSetup(){
 const active=metric===23
 $('edgeGrid').hidden=$('edgeSummary').hidden=!active
 $('returnEdge').hidden=!run.edging||active
 txt('returnEdge',tr('回到立刃分析','Back to edging'))
 $('returnEdge').onclick=()=>{pause();metric=23;refresh()}
 if(!active)return
 $('compareSequence').hidden=false
 txt('quickReplay',tr('慢放本阶段 · 0.25×','Replay phase · 0.25×'))
 txt('quickLabel',tr('观察两脚是否一起倾斜','Watch whether both feet tip together'))
 txt('location',tr('黄线为外腿，青线为内腿。弧线量踝到膝与画面竖直虚线的夹角。向弯内为正，右下角显示两腿均值。','Yellow outside, teal inside. Arcs show ankle-to-knee tilt from screen vertical. Inward is positive. The badge shows the mean.'))
 txt('key',tr('小腿倾斜是立刃线索。看不到板底与雪面的夹角，不能确定真实刃角或换刃瞬间。','Shin tilt is a cue only. The ski base and snow plane are unresolved, so edge angle and edge change remain unknown.'))
 txt('definition',tr('只在复核过的近正面画面测量。前屈、机位和坡向都会改变读数。请比较动作顺序，勿追求示范角度。','Reviewed frontal views only. Flexion, camera angle and slope affect these projections. Compare sequence without chasing a target angle.'))
 fill('edgeSummary','<strong>'+lang(run.edging.title)+'</strong><p>'+lang(run.edging.note)+'</p>')
 for(const [j,label] of stages().entries()){
  const el=document.createElement('button');el.textContent=label;el.onclick=()=>compareStage(j);$('edgeSummary').append(el)
 }
 for(const [id,label] of [['edgeGrid',tr('双腿时机','Timing')],['flow',tr('弯形与控速','Turn shape')],['dayPanel',tr('左右弯与雪日','Training days')]]){
  if(id==='flow'&&!choose(0).trace)continue
  const btn=document.createElement('button');btn.textContent=label;btn.onclick=()=>$(id).scrollIntoView();$('edgeSummary').append(btn)
 }
 txt('edgeTitle',tr('双腿何时倾向新弯？','When do the shins tip into the new turn?'))
 txt('edgeTip',tr('选一个观察角度。表中为连续 3 帧达到该角度的起点，占整弯时间的比例。≤ 表示首个可测画面已经达到，实际可能更早。点行跳到 A 内腿达标片段。','Pick a reference. Values show the first of three consecutive frames at or above it, as a percentage of turn time. ≤ means already there when visible. Tap a row to see A’s inside shin.'))
 fill('degrees',[20,25,30].map(d=>'<button data-deg="'+d+'" aria-pressed="'+(threshold===d)+'">'+d+'°</button>').join(''))
 $('degrees').onclick=e=>{if(e.target.dataset.deg){pause();threshold=+e.target.dataset.deg;refresh()}}
 const rows=run.turns.map((_,i)=>{
  const t=list[i],b=bestReference(t,1)
  if(!b)return ''
  return '<button data-turn="'+i+'" aria-pressed="'+(index[0]===i)+'">'+edgeCells([name(t),...edgeTimes(t),...edgeTimes(b)])+'</button>'
 })
 fill('edgeRows','<div>'+edgeCells(tr(['弯次','A 外','A 内','B 外','B 内'],['Turn','A out','A in','B out','B in']))+'</div>'+rows.join(''))
 $('edgeRows').onclick=e=>{
  const btn=e.target.closest('button');if(!btn)return
  const t=list[+btn.dataset.turn],o=onset(t,25,threshold)
  if(o)startReview({turn:t.number,frame:o.i+t.edges[0]},23)
  else {select(0,+btn.dataset.turn);compareStage(1)}
 }
 txt('edgeDrill',tr('角度仅用来定位画面。若切换角度后先后差变化很大，别把它换算成换刃延误。练习时在熟悉的缓坡滑两组四个圆弯。先观察两脚何时放平，再让新内脚向小趾侧轻倾，外腿保持弹性。','These are replay markers. If the gap varies with the reference, it cannot quantify delay. On familiar gentle terrain, ski two sets of four round turns. First feel both skis flatten. Then tip the new inside foot toward its little toe while keeping the outside leg supple.'))
}
function edgeReview(j){
 const a=choose(0),b=choose(1),pair=pairedBalance(a,b,j,23)
 const front=j===1||j===2
 txt('phaseTitle',stages()[j]+tr('时看哪里？',' · What to watch'))
 txt('phaseHint',front?tr('看两条小腿。点击上面的阶段，视频会跳到对应位置。','Watch both shins. Choose a phase above to jump to it in both videos.'):tr('侧视时用髋高和画面顺序辅助复核。','Use hip height and the frame sequence in oblique views.'))
 const labels=tr({23:'双腿均倾角',24:'外小腿',25:'内小腿',19:'小腿内收角',22:'伸展差',6:'相对髋高',1:'下肢倾角'},{23:'Mean tilt',24:'Outside',25:'Inside',19:'Convergence',22:'Reach gap',6:'Hip height',1:'Leg lean'})
 const ids=front?[24,25,23,19,22]:[6,1]
 const rows=ids.map(m=>{
  const s=front?pair:pairedBalance(a,b,j,m),x=s.med(0,m),y=s.med(1,m),pct=m===22||m===6
  const f=v=>v==null?'—':v.toFixed(1)+(pct?'%':'°')
  const diff=x==null||y==null?'—':(x-y).toFixed(1)+(pct?tr(' 点',' pp'):'°')
  const tag=m>=23?'div':'button'
  return '<'+tag+' data-angle="'+m+'">'+edgeCells([labels[m],f(x),f(y),diff])+'</'+tag+'>'
 })
 fill('medians','<div>'+edgeCells([tr('配对中位数','Medians'),'A','B','A − B'])+'</div>'+rows.join(''))
 const same=a.side===b.side&&b.run===1&&runs[1].turns.filter(t=>t.side===a.side).length===1
 const finding=tr(['放平板底的瞬间被视角遮住。回看旧外腿是否逐渐放松，不能用阶段起点代替换刃。','观察内脚是否和外脚一起倾向新弯。','两腿投影差异可能与膝部靠拢有关。','看板尖是否连续转过弧线。侧视下不能用小腿前倾判定立刃不足。','观察两脚回到髋下的过程。无法确认旧刃离雪时刻。'],
 ['The base is obscured. Check for gradual release of the old outside leg. The phase boundary is not the edge change.','Check whether both feet tip together.','A difference in tilt may reflect converging knees.','Watch the tips travel around the arc. Forward lean in profile cannot establish under-edging.','Watch the feet return underneath. Exact edge release is hidden.'])[j]
 const mismatch=stage(b,frame(b,progress))!==j?tr('画面阶段不同，点阶段同步。','Tap a phase to align the frames. '):''
 const heights=pairedBalance(a,b,j,6)
 const height=!front&&heights.enough?tr('相对髋高 ','Hip height ')+heights.med(0,6).toFixed(1)+'% vs '+heights.med(1,6).toFixed(1)+'%. ':''
 txt('finding',mismatch+height+(front&&run.autoComparison?pairedCue(a,b,j,19):front&&same&&pair.enough?lang(a.edging[j-1]):finding))
 txt('practice',tr(['先柔和放松旧外腿，让两脚从身下通过。','想象两只脚同时滚向新弯，内膝随脚走，别单独往里压外膝。','内腿渐收，内板贴雪，感受外脚支撑。别靠倒肩或锁膝增加角度。','继续引导板头走圆，逐渐减小倾斜，观察有无突然横推板尾。','保持踝膝灵活，连续换边，避免起身后停顿。'],
 ['Soften the old outside leg as both feet move underneath.','Roll both feet toward the new turn. Follow the inside foot with its knee. Avoid pushing the outside knee in.','Shorten the inside leg with ski contact and feel the outside foot. Avoid dropping the shoulder or locking the knee.','Round the finish, ease tilt gradually and check for an abrupt tail push.','Keep ankles and knees supple and change sides without a pause.'])[j])
 if(run.autoComparison&&front&&(!pair.enough||pair.rows.length<14))txt('practice','')
 txt('limits',front?tr('本阶段选取 20 个时点，双方可见 '+pair.rows.length+' 个。','Both views visible at '+pair.rows.length+' of 20 sampled moments in this phase.'):tr('侧视画面只能看动作顺序。','Use side views to check the order of movements.'))
 $('extrema').replaceChildren()
 for(const [k,t] of [a,b].entries()){
  const p=document.createElement('p')
  p.textContent='AB'[k]+' · '+name(t)+'　'+(run.autoComparison?autoObservation(t,j):lang(t.coordination[j]));$('extrema').append(p)
 }
}
function rhythm(t){
 const r=t.trace
 if(!r)return []
 return t.edges.slice(0,5).map((n,j)=>{
  const path=r.xy.slice(n-t.edges[0],t.edges[j+1]-t.edges[0])
  const steps=path.slice(1).map((p,i)=>p&&path[i]?distance(p,path[i]):null).filter(Number.isFinite)
  return steps.length>=.7*(path.length-1)?median(steps):null
 })
}
function routeSetup(){
 const t=choose(0),r=t.trace
 $('flow').hidden=!r
 if(!r)return
 txt('flowTitle',name(t)+tr(' · 弯形与控速复核',' · Shape and speed control'))
 txt('flowIntro',tr('点标记回看。青线为消除镜头移动后的双踝轨迹，断线处缺帧。橙色表示轨迹接近画面朝下方向，只作为落线参照。','Tap markers to replay. Teal tracks the camera-stabilized ankle midpoint. Gaps are missing data. Orange marks a downward screen heading, a visual fall-line cue only.'))
 const xy=r.xy.filter(Boolean),xs=xy.map(p=>p[0]),ys=xy.map(p=>p[1])
 const w=Math.max(...xs)-Math.min(...xs),h=Math.max(...ys)-Math.min(...ys)
 const scale=Math.min(308/w,130/h)
 const pt=([x,y])=>[170+(x-Math.min(...xs)-w/2)*scale,82+(y-Math.min(...ys)-h/2)*scale]
 const draw=(i,j)=>r.xy.slice(i,j).map((p,k)=>p?((k&&r.xy[i+k-1]?'L':'M')+pt(p).join(',')):'').join(' ')
 const events=[onset(t,24,threshold)?.i,onset(t,25,threshold)?.i,r.window?.[0],r.index,t.edges[3]-t.edges[0]]
 const captions=tr(['外腿','内腿','向下段','横向折返','收弯'],['Outside','Inside','Downward','Reversal','Finish'])
 let html='<svg viewBox="0 0 340 166" style="width:100%;max-width:640px;display:block;margin:auto" fill="none"><path stroke="#067c75" stroke-width="4" d="'+draw(0,t.n)+'"/>'
 if(r.window)html+='<path stroke="#d26a1e" stroke-width="5" d="'+draw(r.window[0],r.window[1]+1)+'"/>'
 const buttons=[],placed=[]
 events.forEach((i,k)=>{
  if(i==null)return
  const label=(k+1)+' · '+captions[k]+(k<2?' '+threshold+'°':'')+' · '+((i+t.edges[0])/30).toFixed(2)+' s'
  buttons.push('<button data-at="'+i+'">'+label+'</button>')
  if(!r.xy[i])return
  const [x,y]=pt(r.xy[i])
  const candidates=[22,-22,47,-47,72,-72].flatMap(dy=>[0,-24,24,-48,48].map(dx=>[x+dx,y+(k%2?-dy:dy)]))
  const [X,Y]=candidates.find(([u,v])=>u>=11&&u<=329&&v>=11&&v<=155&&placed.every(([a,b])=>Math.hypot(u-a,v-b)>23))||[x,y]
  placed.push([X,Y])
  html+='<g data-at="'+i+'" style="cursor:pointer"><path stroke="#14334a" d="M'+x+' '+y+'L'+X+' '+Y+'"/><circle fill="#14334a" cx="'+X+'" cy="'+Y+'" r="10"/><text x="'+X+'" y="'+(Y+4)+'" fill="white" font-size="12" text-anchor="middle">'+(k+1)+'</text></g>'
 })
 fill('pathView',html+'<circle id="tracker" r="6" fill="#c9385c" stroke="white" stroke-width="2"/></svg>'+buttons.join(''))
 $('pathView').onclick=e=>{const el=e.target.closest('[data-at]');if(el)startReview({turn:t.number,frame:t.edges[0]+Number(el.dataset.at)},23)}
 const speed=rhythm(t)
 fill('pace',speed.map((v,j)=>'<button data-phase="'+j+'">'+stages()[j]+'<b style="width:'+(v?95*v/Math.max(...speed):0)+'%"></b>'+(v==null?'—':v.toFixed(1))+'</button>').join(''))
 $('pace').onclick=e=>{const el=e.target.closest('button');if(el)compareStage(+el.dataset.phase)}
 txt('paceHint',tr('每阶段画面移动量中位数（像素/帧）。透视会压缩朝镜头的移动量，不能从柱高判定加速或急刹。回看收弯时板尾是否突然横移，再试着让板头更早带出圆弧。','Median image travel in pixels/frame. Foreshortening hides motion toward the camera. Bars cannot establish acceleration or braking. Check for a tail push at the finish and try guiding the tips earlier.'))
 r.screen=pt
}
function trackDot(){
 const t=choose(0),dot=$('tracker')
 if(!dot||!t.trace)return
 const p=t.trace.xy[frame(t,progress)]
 dot.setAttribute('visibility',p?'visible':'hidden')
 if(p){const [x,y]=t.trace.screen(p);dot.setAttribute('cx',x);dot.setAttribute('cy',y)}
}
function daySummary(turns){
 return [-1,1].map(side=>{
  const group=turns.filter(t=>t.side===side&&!t.candidate)
  const mid=(t,m)=>{
   const vs=t.metrics.slice(t.edges[2]-t.edges[0],t.edges[3]-t.edges[0]).map(r=>r[m]).filter(Number.isFinite)
   return vs.length>=Math.max(4,(t.edges[3]-t.edges[2])*.4)?median(vs):null
  }
  const series=[t=>t.n/30,t=>t.trace?100*t.trace.index/t.n:null,t=>mid(t,19),t=>mid(t,22),t=>mid(t,25)]
  return series.map(fn=>{
   const xs=group.map(fn).filter(Number.isFinite)
   return {n:xs.length,v:xs.length>=2?Number(median(xs).toFixed(2)):null}
  })
 })
}
function validDay(d){
 return d?.schema==='ski-day-1'&&typeof d.date==='string'&&/^\d{4}-\d\d-\d\d$/.test(d.date)&&Number.isFinite(Date.parse(d.date))&&new Date(d.date).toISOString().slice(0,10)===d.date&&
 Array.isArray(d.sides)&&d.sides.length===2&&d.sides.every(row=>Array.isArray(row)&&row.length===5&&row.every(({n,v})=>Number.isInteger(n)&&n>=0&&n<=10000&&(n<2?v===null:Number.isFinite(v)&&Math.abs(v)<1000)))
}
function daysSetup(){
 const day={schema:'ski-day-1',date:run.id,sides:daySummary(list.slice(0,run.turns.length))}
 const labels=tr(['整弯时间 s','折返点 %','小腿内收 °','伸展差 %','内腿倾斜 °'],['Duration s','Reversal %','Convergence °','Reach gap %','Inside tilt °'])
 txt('daysTitle',tr('左右弯一致性与雪日对比','Symmetry and training days'))
 txt('dayIntro',tr('按画面倾向分组，显示中位数和弯数。星号候选弯不计入雪日统计。角度和伸展差取弯中可见帧，覆盖至少 40%。每侧至少两弯；横向折返点按整弯时间计。','Medians by screen lean with counts. Starred candidates are excluded from day statistics. Shaping angles and reach require 40% coverage. At least two turns per side. Reversal is a percentage of turn time.'))
 const render=(d,ref)=>{
  const fmt=({v,n})=>v==null?'—':v.toFixed(1)+' ('+n+')'
  const diff=(a,b)=>a==null||b==null?'—':(a>b?'+':'')+(a-b).toFixed(1)
  const row=(label,i)=>{
   const [l,r]=d.sides.map(s=>s[i])
   return '<div>'+edgeCells([label,fmt(l),fmt(r),diff(l.v,r.v)])+'</div>'
  }
  let html='<b>'+d.date+'</b><div>'+edgeCells(tr(['指标','左倾','右倾','左 − 右'],['Measure','Left','Right','L − R']))+'</div>'+labels.map(row).join('')
  if(ref)html+='<b>'+d.date+' − '+ref.date+'</b>'+labels.map((label,i)=>'<div>'+edgeCells([label,...d.sides.map((s,k)=>diff(s[i].v,ref.sides[k][i].v)),''])+'</div>').join('')
  return html
 }
 const valid=validDay(day)
 $('dayDate').value=sessionDate??(valid?day.date:'')
 txt('dayLabel',tr('本次雪日','Session date'))
 txt('daySave',tr('导出本日数据','Save session'))
 txt('dayOpen',tr('导入另一雪日','Load session'))
 txt('dayClear',tr('清除对照','Clear'))
 const update=()=>{
  day.date=sessionDate=$('dayDate').value
  const other=previous&&validDay(day)&&previous.date!==day.date?previous:null
  fill('dayRows',render(day,other)+(other?render(other):''))
  $('dayClear').hidden=!previous
  txt('dayHint',previous&&!other?tr('日期相同，未做跨日比较。','Same date. No comparison.'):other?tr('差值为本日减导入日。只比较相似坡度、任务、机位与片速，差值不代表评分。','Current minus imported. Match pitch, task, viewpoint and playback speed. Differences are not scores.'):tr('当前仅显示本日基线。下次在新报告中导入保存的 JSON。仅含日期和统计量，文件只在浏览器内读取。','Baseline only. Load this JSON in your next report. Date and aggregates only. Files stay in your browser.'))
 }
 $('dayDate').onchange=update
 $('daySave').onclick=()=>{
  if(!validDay(day)){txt('dayHint',tr('请先填写雪日。','Enter the session date.'));return}
  const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(day)],{type:'application/json'}))
  a.download='SkiCoach-'+day.date+'.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),30000)
 }
 $('dayOpen').onclick=()=>$('dayFile').click()
 $('dayFile').onchange=async e=>{
  const file=e.target.files[0];if(!file)return
  e.target.value=''
  try{
   if(file.size>16384)throw Error()
   const d=JSON.parse(await file.text())
   if(!validDay(d)||!validDay(day))throw Error()
   previous=d;update()
  }catch{txt('dayHint',tr('请核对本日日期和 Ski Coach 雪日文件。','Check the current date and the Ski Coach session file.'))}
 }
 $('dayClear').onclick=()=>{previous=null;update()}
 update()
}

function prepareTurn(t){
 t.metrics.forEach((_,i)=>{flexValues(t,i);balanceValues(t,i);t.metrics[i][18]=shoulderPelvis(t,i);coordinationValues(t,i);t.metrics[i][22]=legReach(t,i);if(run.edging)edgeValues(t,i)})
 const lengths=t.poses.map((_,i)=>bodyLength(points(t,i,false)))
 t.sizes=lengths.map((v,i)=>{
  const neighborhood=lengths.slice(Math.max(0,i-7),i+8).filter(Number.isFinite)
  return v&&neighborhood.length>=5?median(neighborhood):null
 })
 t.windows=t.edges.slice(0,5).map((start,j)=>{
  const rows=t.metrics.slice(start-t.edges[0],t.edges[j+1]-t.edges[0])
  return Array.from({length:19},(_,m)=>{
   const values=rows.map(r=>r[m]).filter(Number.isFinite)
   return values.length>=Math.max(4,.7*rows.length)?median(values):null
  })
 })
}
if(demo)list.forEach(prepareTurn)
if(run.autoComparison&&![0,1].every(k=>choose(k).metrics.filter(r=>Number.isFinite(r[23])).length>=4))metric=6
function fitSkeleton(a,b,ia,ib,mirror,trim){
 if(a.side!==b.side*(mirror?-1:1)||!a.sizes[ia]||!b.sizes[ib])return null
 const p=points(a,ia,false),q=points(b,ib,mirror)
 const auto=a.sizes[ia]/b.sizes[ib]
 if(auto<.5||auto>2)return null
 const origin=midpoint(p[7],p[8]),pivot=midpoint(q[7],q[8]),scale=auto*trim
 return {scale,pose:q.map(pt=>pt&&pt.map((v,k)=>origin[k]+(v-pivot[k])*scale))}
}
function updateFit(){
 const a=choose(0),b=choose(1),ia=frame(a,progress),ib=frame(b,progress)
 const fit=fitSkeleton(a,b,ia,ib,switches.mirror,+$('fine').value/100)
 txt('scaleRead',fit?tr('B 缩放 ','B scale ')+Math.round(fit.scale*100)+'%':tr('方向不符或跟踪不足，暂停叠加','Hidden · check direction or tracking'))
 return fit
}
const focusMetric=[0,2,1,1,1]
function phaseAdvice(j,m,d){
 const close=Math.abs(d)<3
 if(close)return [tr('这一项的阶段中位数相差不到 3°。先看动作是否连贯，机位变化也会带来小差异。','The medians differ by less than 3°. Check continuity first. Viewpoint alone can cause small differences.'),lang(run.goals[j][1])]
 const greater=d>0
 const meanings=tr([
 ['你的躯干更偏向弯内，留意肩是否先于脚带动转弯。','你的躯干更靠弯外，检查上身是否停在旧弯一侧。'],
 ['你的下肢更偏向弯内，检查腿部倾斜是否过早或保持过久。','你的下肢更靠弯外，检查双腿开始倾斜或回正的时机。'],
 ['你的下肢相对躯干更向弯内。检查上身是否被刻意固定。','与示范相比，你的躯干相对双腿更向弯内。留意肩是否跟着双腿一起倒向弯内。'],
 ['你的内肩相对更低。检查内手是否同时下落。','你的内肩相对更高。先看双手是否自然稳定，无需刻意压低肩膀。']
 ],[
 ['Your torso points farther inward. Check whether your shoulders lead the feet.','Your torso points farther outward. Check for lingering over the old turn.'],
 ['Your legs point farther inward. Check how early the tilt starts and how long it lasts.','Your legs point farther outward. Check when the tilt starts or unwinds.'],
 ['Your legs point farther inward relative to the torso. Check for a rigid upper body.','Your torso points farther inward relative to the legs. Check if the shoulders tip with the legs.'],
 ['Your inside shoulder is relatively lower. Check for a dropping inside hand.','Your inside shoulder is relatively higher. Keep your hands steady without forcing that shoulder down.']
 ])
 const drills=tr([
 ['换弯时让双脚从髋下穿过，双手留在视野内，等脚先转再跟上胸口。','松开旧外腿，让髋随双脚平顺移向新弯，避免上身留在山上。'],
 ['入弯时放松髋部，允许胸口随滑行方向移动，检查肩线有没有突然反向。','在缓坡用脚踝带动双板逐渐倾斜，内腿稍收，胸口保持安静。'],
 ['弯中试着把倾斜建立得更渐进，保持弯形圆顺，观察是否需要突然扶正。','在同样弯幅下逐渐收短内腿，给双脚留出横向移动空间，避免用肩去凑角度。'],
 ['过弯中后逐渐放松旧外腿，让脚回到髋下。慢放检查膝部是否连续回收。','收弯时继续引导板头沿圆弧走，逐渐回收双脚，避免突然站直。'],
 ['旧外腿逐渐变轻，两脚同步回到身下，检查进入下一弯前有没有停顿。','放缓换边节奏，保持脚踝有弹性，观察双脚能否连续通过髋下。']
 ],[
 ['Let the feet pass under the hips. Keep hands visible and let the feet lead.','Soften the old outside leg and let the hips travel with the feet into the new turn.'],
 ['Relax the hips and allow the chest to follow the line. Watch for abrupt counter-rotation.','On a gentle slope, tip both skis gradually from the ankles. Shorten the inside leg slightly and keep the chest quiet.'],
 ['Build tilt progressively through a round arc. Check for a sudden recovery movement.','For a similar radius, shorten the inside leg gradually. Give the feet room without tipping the shoulders to chase an angle.'],
 ['After shaping, soften the old outside leg progressively. Watch the feet return under the hips in slow motion.','Keep guiding the tips through a round finish. Bring the feet back smoothly without popping up.'],
 ['Ease off the old outside leg. Let both feet come underneath without a pause.','Slow the transition and keep the ankles supple. Watch the feet pass under the hips continuously.']
 ])
 let cue=drills[j][greater?0:1]
 if(m!==focusMetric[j])cue=m===3?tr('双手保持在视野内，连续滑四个弯，观察内手与内肩是否一起突然下落。','Keep both hands visible for four turns. Watch for the inside hand and shoulder dropping together.'):lang(run.goals[j][1])
 let meaning=meanings[m][greater?0:1]
 if(m===1&&j>=3)meaning=greater?tr('你的双腿仍较偏向旧弯内侧。检查双脚回到髋下的过程是否开始得较晚。','Your legs still point farther into the old turn. Check whether the feet start returning later.'):tr('你的双腿更偏向下一弯。检查是否较早结束了旧弯。','Your legs point farther toward the next turn. Check for an early finish.')
 if(m===1&&j===2)meaning=greater?tr('弯中你的脚相对髋向外伸得更多。先核对弯幅是否相近。','Your feet reach farther out relative to your hips. Check for a similar turn radius.'):tr('弯中你的脚相对髋向外伸得较少。弯幅、速度和机位都可能造成差异。','The feet reach less far out relative to your hips. Radius, speed and camera position all matter.')
 return [meaning,cue]
}
let coachKey='',inspectMetric=null,inspectedPhase=-1
function inspectSelection(){
 if(!demo)return
 if(phaseEnd!=null)pause()
 inspectedPhase=stage(choose(0),frame(choose(0),progress))
 inspectMetric=metric<4?metric:null
}
function phaseCoach(j){
 const a=choose(0),b=choose(1),otherStage=stage(b,frame(b,progress))
 if(j!==inspectedPhase)inspectMetric=null
 const key=[...index,j,otherStage,en,inspectMetric,phased,metric].join('/')
 if(key===coachKey)return
 coachKey=key
 const rows=a.windows[j].slice(0,4).map((x,m)=>{
  const y=b.windows[j][m]
  return {x,y,d:x==null||y==null?null:x-y}
 })
 const m=inspectMetric??focusMetric[j],row=rows[m]
 const deg=n=>n==null?'—':n.toFixed(1)+'°'
 txt('phaseTitle',stages()[j]+tr(' · 同阶段中位数',' · Phase medians'))
 txt('phaseHint',otherStage!==j?tr('两侧当前帧处于不同阶段。点阶段名同步到该阶段中点。','Frames are in different phases. Tap a phase to align its midpoint.'):tr('点阶段同步回看，点角度看解释。画面数字为单帧值。','Tap a phase to align or a row to inspect. Video labels show a single frame.'))
 fill('phasePick',stages().map((v,i)=>'<button data-stage="'+i+'" aria-pressed="'+(i===j)+'">'+v+'</button>').join(''))
 $('extrema').hidden=metric<6
 $('skiFrames').hidden=metric<19||metric>=22
 if(replayOnly(a,b)){
  txt('phaseTitle',stages()[j])
  txt('phaseHint',tr('选择两个同方向、没有星号的弯。','Choose two turns in the same direction without asterisks.'))
  for(const id of ['medians','extrema','limits','practice','skiFrames'])txt(id,'')
  txt('finding',tr('仅作画面回放，不评价技术差距。','Replay only. No technique comparison.'))
  updateStrip(j);return
 }
 if(metric===23){updateStrip(j);return edgeReview(j)}
 if(metric===22){updateStrip(j);return supportReview(j)}
 if(metric>=19){updateStrip(j);return coordinationReview(j)}
 if(metric===18){updateStrip(j);return steeringReview(j)}
 if(metric>=15)return balanceReview(j)
 if(metric>=6)return flexReview(j)
 const cells=v=>v.map(s=>'<span>'+s+'</span>').join('')
 fill('medians','<div>'+cells([tr('投影角度','Projection'),'A','B','A − B'])+'</div>'+rows.map(({x,y,d},i)=>'<button data-angle="'+i+'" aria-pressed="'+(i===m)+'">'+cells([metrics()[i],deg(x),deg(y),(d>=.05?'+':'')+deg(d)])+'</button>').join(''))
 const [why,how]=row.d==null?[tr('有效帧不足，暂不判断这项差异。','Too few usable frames to interpret this measure.'),tr('换一个弯，或并排慢放观察动作顺序。','Try a different turn or compare movement order in slow motion.')]:phaseAdvice(j,m,row.d)
 txt('finding',metrics()[m]+' · '+why)
 txt('practice',tr('试一试　','Try this · ')+how)
}

function paint(k){
 const t=choose(k),i=frame(t,progress),img=image(k,i),flip=k===1&&switches.mirror
 const ctx=$('video'+k).getContext('2d')
 if(!img.complete||!img.naturalWidth){ctx.clearRect(0,0,620,620);return}
 ctx.save();if(flip){ctx.translate(620,0);ctx.scale(-1,1)}ctx.drawImage(img,0,0,620,620);ctx.restore()
 const p=points(t,i,flip)
 if(!p)return
 function stroke(u,v,color,width){
  ctx.strokeStyle=color;ctx.lineWidth=width;ctx.lineCap='round';ctx.beginPath();ctx.moveTo(...u);ctx.lineTo(...v);ctx.stroke()
 }
 function skeleton(arr,color,ghost){
  if(ghost)ctx.setLineDash([8,7])
  for(const [u,v] of bones){if(!arr[u]||!arr[v])continue;stroke(arr[u],arr[v],'#0b213a9e',7);stroke(arr[u],arr[v],color,3.5)}
  ctx.setLineDash([])
  for(const pt of arr.slice(1)){if(!pt)continue;ctx.beginPath();ctx.arc(...pt,5,0,Math.PI*2);ctx.fillStyle=color;ctx.fill();ctx.strokeStyle='#142d40';ctx.lineWidth=2;ctx.stroke()}
 }
 if(switches.bones)skeleton(p,k?'#ffac48':'#51feea',false)
 if(switches.axis&&t.axes[i]){
  const z=t.axes[i],xy=j=>[310+(z[j]*2-160)*620/302.4*(flip?-1:1),310+(z[j+1]*2-148)*620/302.4]
  stroke(xy(0),xy(2),'#243653',9);stroke(xy(0),xy(2),'#fbf985',5)
 }
 if(demo){
  if(k===0&&$('overlay').checked){
   const fit=updateFit()
   if(fit)skeleton(fit.pose,'#ffab46',true)
  }
  if($('drawMeasure').checked)drawMeasurement(ctx,p,k,stroke)
  return
 }
 if(k===0&&(switches.ghost||switches.diff)){
  const b=choose(1),q=points(b,frame(b,progress),switches.mirror)
  if(!q||!q[7]||!q[8]||!p[7]||!p[8])return
  const offset=[0,1].map(j=>(p[7][j]+p[8][j]-q[7][j]-q[8][j])/2)
  const aligned=q.map((_,j)=>{const v=q[switches.mirror&&j?j+(j%2?1:-1):j];return v&&[v[0]+offset[0],v[1]+offset[1]]})
  if(switches.ghost)skeleton(aligned,'#ffab46',true)
  if(switches.diff)for(const j of [1,2,5,6,9,10,11,12]){
   if(p[j]&&aligned[j]&&Math.hypot(...aligned[j].map((x,n)=>x-p[j][n]))>620*.05){
    stroke(p[j],aligned[j],'#612852',6);stroke(p[j],aligned[j],'#ff8bce',3)
    ctx.beginPath();ctx.arc(...p[j],9,0,Math.PI*2);ctx.stroke()
   }
  }
 }
}
const metrics=()=>demo?tr(['躯干倾角','下肢倾角','下肢 − 躯干','肩线倾角','内外手高度差','双踝横向间距','相对髋高','内侧膝角','外侧膝角','内侧髋角','外侧髋角','外膝 − 内膝','内侧小腿倾角','外侧小腿倾角','髋踝直距比','髋前后位置','膝前后位置','肩前后位置','上下身分离 · 肩髋倾角差','双板协调 · 小腿内收角','双板协调 · 踝间距比','双板协调 · 膝间距比','外腿支撑 · 伸展差','立刃与换刃 · 小腿均倾角'],['Torso lean','Leg lean','Legs − torso','Shoulder line','Wrist drop','Ankle spacing','Relative hip height','Inside knee','Outside knee','Inside hip','Outside hip','Knee difference','Inside shin tilt','Outside shin tilt','Hip–ankle reach','Hip offset','Knee offset','Shoulder offset','Separation · shoulder–hip tilt','Shin convergence','Ankle gap ratio','Knee gap ratio','Outside support · reach gap','Edging · mean shin tilt']).slice(0,run.edging?24:run.support?23:run.coordination?22:run.separationReview?19:run.turns.some(t=>t.forward)?18:15):tr(['躯干倾角','下肢倾角','下肢 − 躯干','肩线倾角','内外手高度差','双踝横向间距','板轴投影','内侧膝角','外侧膝角','内侧髋角','外侧髋角'],['Torso lean','Leg lean','Legs − torso','Shoulder line','Wrist drop','Ankle spacing','Ski axis','Inside knee','Outside knee','Inside hip','Outside hip'])
function buildSeries(){
 return list.map((_,k)=>{
  const t=list[k]
  return Array.from({length:101},(_,n)=>{
   const i=frame(t,n/100),prev=frame(t,Math.max(0,n-1)/100)
   return {i,v:value(t,i),gap:t.metrics.slice(prev,i+1).some(a=>a[metric]==null)}
  })
 })
}
let series,allSeries,chartW
function plot(){
 const c=$('plot'),w=c.clientWidth,h=c.clientHeight,ratio=Math.min(devicePixelRatio||1,3)
 if(!w)return
 if(c.width!==Math.round(w*ratio)||c.height!==Math.round(h*ratio)){c.width=Math.round(w*ratio);c.height=Math.round(h*ratio)}
 const g=c.getContext('2d');g.setTransform(ratio,0,0,ratio,0,0);g.clearRect(0,0,w,h)
 const left=42,W=w-left-15,H=h-36,x=n=>left+n*W
 chartW=W
 const outside=$('all').checked?allSeries.slice(0,run.turns.length).filter((_,i)=>!index.includes(i)):[]
 const vs=[...series,...outside].flat().map(s=>s.v).filter(v=>v!=null)
 const hi=Math.ceil(Math.max(5,...vs)/5)*5,lo=demo&&metric>=6&&vs.length?Math.min(hi-5,Math.floor(Math.min(...vs)/5)*5):Math.floor(Math.min(0,...vs)/5)*5
 const step=Math.ceil((hi-lo)/4),y=v=>11+H-H*(v-lo)/(4*step)
 function line(x0,y0,x1,y1,col,l=1){
  g.strokeStyle=col;g.lineWidth=l;g.beginPath();g.moveTo(x0,y0);g.lineTo(x1,y1);g.stroke()
 }
 const t=choose(0),j=stage(t,frame(t,progress))
 g.fillStyle='#ebf7f5';g.fillRect(x(mark(t,j)),11,W*(mark(t,j+1)-mark(t,j)),H)
 g.font='11px system-ui';g.fillStyle='#536d7e';g.textAlign='right'
 for(let i=0;i<=4;i++){let v=lo+step*i;line(left,y(v),left+W,y(v),v===0?'#a6b8c1':'#dce5eb');g.fillText(v+unit(),left-5,y(v)+4)}
 g.textAlign='center'
 for(let n=0;n<=5;n++){g.fillText(20*n+'%',x(n/5),h-5);line(x(mark(t,n)),11,x(mark(t,n)),H+11,'#d8e3e8')}
 ;[...outside,...series].forEach((s,i)=>{
  const k=i-outside.length
  g.strokeStyle=k<0?'#899eb6':colors[k];g.lineWidth=k<0?1.2:2.4;g.lineJoin='round';g.beginPath()
  s.forEach(({v,gap},i)=>{if(v!=null){if(!i||gap||s[i-1].v==null)g.moveTo(x(i/100),y(v));else g.lineTo(x(i/100),y(v))}})
  g.stroke()
 })
 line(x(progress),6,x(progress),H+14,'#2d4b5b',1.3)
 for(let k=0;k<2;k++){
  const t=choose(k),v=value(t,frame(t,progress))
  if(v==null)continue
  g.beginPath();g.arc(x(progress),y(v),4.8,0,Math.PI*2);g.fillStyle=colors[k];g.fill();g.lineWidth=2;g.strokeStyle='white';g.stroke()
 }
 if(!vs.length){g.fillStyle='#526675';g.fillText(tr('所选弯没有可信测量','No usable samples'),w/2,h/2)}
}
function show(){
 if(demo){
  if($('overlay').checked)updateFit()
  $('alignStatus').textContent=switches.ghost&&metric<4&&$('drawMeasure').checked?tr('方向不同或关键点不足，暂不叠加。','Overlay hidden for opposite directions or missing points.'):''
 }
 const vals=[]
 const samples=list.slice(0,run.turns.length).filter(t=>!t.candidate).map(t=>value(t,frame(t,progress))).filter(v=>v!=null)
 const range=samples.length>=2?format(Math.min(...samples))+' – '+format(Math.max(...samples)):'—'
 txt('spread',tr('本次范围 ','Run range ')+range+' · n='+samples.length)
 for(let k=0;k<2;k++){
  const t=choose(k),i=frame(t,progress),j=stage(t,i),n=t.edges[0]+i
  const pole=t.pole&&n>=t.pole[0]&&n<t.pole[1]
  vals.push(value(t,i))
  if(demo)txt('reading'+k,$('drawMeasure').checked?(vals[k]==null&&metric===22?tr('不测伸展差','No reach data'):vals[k]==null&&metric>=19?tr('正面不足','View unclear'):vals[k]==null&&metric===18?tr('角度不清','Unclear'):vals[k]==null&&metric>=7&&metric!==14?tr('侧视不足','No side view'):(metric===23?tr('均值 ','Mean '):'')+format(vals[k])):'')
  txt('time'+k,(n/30).toFixed(2)+tr(' 秒',' s'))
  $('time'+k).title=tr('第 '+n+' 帧','Frame '+n)
  txt('flag'+k,[k&&switches.mirror?tr('镜像','Mirror'):'',pole?tr('摆杖窗口','Pole swing'):'',!t.poses[i]?tr('遮挡 / 低可信','Low confidence'):t.poses[i].slice(2).includes(null)?tr('部分关节隐藏','Partial pose'):''].filter(Boolean).join(' · '))
  txt('stage'+k,stages()[j])
  txt('status'+k,side(t)+' · '+tr('整弯 ','Turn ')+duration(t))
  txt('note'+k,lang(t.notes[j])||sourceName(t.run)+' · '+stages()[j])
  paint(k)
  for(let m=1;m<=5&&i+m<t.n;m++)image(k,i+m)
 }
 const currentStages=index.map((_,k)=>stage(choose(k),frame(choose(k),progress)))
 const delta=!vals.every(Number.isFinite)||replayOnly(choose(0),choose(1))||
  (run.autoComparison&&currentStages[0]!==currentStages[1])?null:
  Math.abs(Number(vals[0].toFixed(1))-Number(vals[1].toFixed(1)))
 ;[...vals,delta].forEach((v,i)=>txt('val'+i,format(v)))
 if(demo&&(heightMetric(metric)||(metric>=20&&metric<=22)||(metric>=15&&metric<18))&&delta!=null)txt('val2',delta.toFixed(1)+tr(' 点',' pp'))
 $('seek').value=progress*100;txt('pct',Math.round(progress*100)+'%')
 const j=stage(choose(0),frame(choose(0),progress))
 Array.from($('phases').children).forEach((b,i)=>b.classList.toggle('on',i===j))
 if(demo)phaseCoach(j)
 if(metric===23)trackDot()
 const goal=runs[0].goals[j]
 txt('goal',lang(goal[0]));txt('cue',lang(choose(0).fixes?.[j]||goal[1]))
 if(run.route) $('cycles').dispatchEvent(new Event('cycleframe'))
 plot()
}
function icon(){
 const label=playing?tr('暂停','Pause'):tr('同步播放','Play together')
 $('play').title=label;$('play').setAttribute('aria-label',label)
 fill('play','<svg aria-hidden="true" viewBox="0 0 20 20"><path d="'+(playing?'M4 3h4v14H4zm8 0h4v14h-4z':'M5 2l13 8-13 8z')+'"/></svg><span>'+label+'</span>')
}
function pause(){phaseEnd=null;playing=false;cancelAnimationFrame(anim);icon()}
function seek(p){pause();progress=clamp(p);show()}
function tick(now){
 const elapsed=(now-last)/1000*parseFloat($('speed').value)
 last=now
 // Normalized time follows the longer sample in each interval.
 const lengths=phased?span(choose(0)).map((n,i)=>Math.max(n,span(choose(1))[i])):[Math.max(choose(0).n,choose(1).n)]
 let remain=elapsed*30
 while(remain>0&&progress<1){
  const j=Math.min(lengths.length-1,Math.floor(progress*lengths.length+1e-8)),end=(j+1)/lengths.length
  const take=Math.max(0,(end-progress)*lengths.length*lengths[j])
  if(remain<take){progress+=remain/lengths[j]/lengths.length;break}
  remain-=take;progress=end
 }
 if(phaseEnd!=null&&progress>=phaseEnd){progress=phaseEnd-.00001;pause();show();return}
 if(progress>=1){if(switches.loop)progress=0;else pause()}
 show();if(playing)anim=requestAnimationFrame(tick)
}
function toggle(){
 if(playing)return pause()
 if(progress>=1)progress=0
 playing=true;last=performance.now();icon();anim=requestAnimationFrame(tick)
}
function step(dir){
 const t=choose(0),i=frame(t,progress)+dir
 seek(i<=0?0:i>=t.n-1?1:position(t,i))
}
function goPhase(j){
 seek(mark(choose(0),j))
}
function mode(v){
 const t=choose(0),i=frame(t,progress)
 pause();phased=v;progress=position(t,i);refresh()
}
function select(k,i,peak=false){
 pause()
 if(i===index[1-k]){
  if(i>=run.turns.length||index[k]>=run.turns.length){if(k===1&&run.turns.length>1)index[0]=i===0?1:0;else return}
  else index[1-k]=index[k]
 }
 index[k]=i
 if(demo){$('fine').value=100;inspectMetric=null}
 if(demo&&k===0)index[1]=matchDemo(choose(1).run)
 switches.mirror=choose(0).side!==choose(1).side
 if(demo&&metric===22){phased=true;progress=.46}
 else if(demo&&metric>=19){phased=true;progress=.30}
 else if(demo&&metric===18){phased=true;progress=.50}
 else if(demo&&metric>=15){phased=true;progress=.90}
 else if(peak)progress=position(list[i],list[i].peak-list[i].edges[0])
 refresh()
}
function compareStage(j){
 if(demo){pause();inspectMetric=null;if(metric<6)metric=focusMetric[j];phased=true;progress=(j+.5)/5
 if(metric>=19||(metric>=15&&metric<18)){
  const {rows}=pairedBalance(choose(0),choose(1),j,metric)
  if(rows.length)progress=(j+rows[Math.floor(rows.length/2)].f)/5
 }
 refresh();$('player').scrollIntoView({block:'start'});return}
 if(choose(0).side===choose(1).side||choose(1).run!==0){
  const opposite=run.turns.findIndex(t=>t.side!==choose(0).side)
  if(opposite>=0)select(1,opposite)
 }
 switches.mirror=choose(0).side!==choose(1).side
 phased=true;progress=j/5;pause();refresh();$('player').scrollIntoView({block:'start'})
}
function demoStats(){
 txt('demoInfo',runs[1].description?lang(runs[1].description):'')
 const x=choose(0),y=choose(1)
 txt('comparison',tr('收弯时，双腿何时回到身下？','When do your legs return beneath you?'))
 const stat=t=>'<div>'+sourceName(t.run)+' · '+name(t)+'<b>'+duration(t)+'</b><small>'+tr('有效姿态 ','Usable ')+t.coverage+'%</small></div>'
 fill('stats',stat(x)+stat(y))
 const late=t=>t.late==null?'—':t.late.toFixed(1)+'°'
 txt('sample',tr('整弯进度 70–80% 的下肢倾角中位数。向弯内为正，缺失较多时不显示。','Median leg lean at 70–80% of elapsed turn time. Positive points inward. Gaps are withheld.'))
 txt('why','A '+late(x)+'　/　B '+late(y)+'　'+tr('观察踝中点和髋中点的横向距离怎样缩短。这个角度受拍摄方向影响，不能据此判断立刃或压力。','Watch how the ankle midpoint moves under the hips. Camera direction affects the angle. It cannot measure edge angle or pressure.'))
 txt('release',tr('看整弯 75% ↗','See 75% ↗'))
 $('release').onclick=()=>{pause();phased=false;progress=.75;metric=1;refresh();$('player').scrollIntoView()}
 if(run.practice){
  const box=document.createElement('p')
  box.style.cssText='margin-top:10px;font-weight:600'
  box.textContent=lang(run.practice)
  $('why').append(box)
 }
 fill('table','<div class="phaseRow sub"><span>'+tr('阶段','Phase')+'</span><span>A · s</span><span>B · s</span><span>A − B</span></div>'+stages().map((stage,j)=>{
 const a=span(x)[j]/30,b=span(y)[j]/30
 return '<button class="phaseRow" data-j="'+j+'"><span>'+stage+'</span><span>'+fmt(a)+'</span><span>'+fmt(b)+'</span><span>'+fmt(a-b)+'</span></button>'
 }).join(''))
 $('table').onclick=e=>{const b=e.target.closest('button');if(b)compareStage(+b.dataset.j)}
}
function stats(){
 if(demo)return demoStats()
 const [right,left]=run.stats.groups, gap=run.stats.gap
 let summary=''
 for(const [i,g] of [right,left].entries()){
  if(!g)continue
  summary+='<div>'+tr(i?'左倾均时':'右倾均时',i?'Left mean':'Right mean')+' · n='+g.n+'<b>'+fmt(g.mean)+' s</b><small>CV '+(g.cv==null?'—':g.cv.toFixed(1)+'%')+'</small></div>'
 }
 summary+='<div>'+tr('相对时差','Timing gap')+'<b>'+(gap==null?'—':gap.toFixed(1)+'%')+'</b></div>'
 fill('stats',summary)
 txt('sample',tr('按原画面倾向分组。仅统计本次完整弯，样本少，不能据此判断惯用侧。','Grouped by original screen lean. Few complete turns, so avoid inferring a dominant side.'))
 const delta=stages().map((_,i)=>right&&left?right.phase[i]-left.phase[i]:0)
 const largest=delta.map(Math.abs).indexOf(Math.max(...delta.map(Math.abs)))
 const max=Math.max(...(right?.phase||[]),...(left?.phase||[]))
 const bar=v=>v==null?'<span>—</span>':'<span class="track"><em>'+fmt(v)+'</em><i style="width:'+v/max*57+'%"></i></span>'
 fill('table','<div class="phaseRow sub"><span>'+tr('阶段','Phase')+'</span><span>'+tr('右倾 / 秒','Right / s')+'</span><span>'+tr('左倾 / 秒','Left / s')+'</span><span>'+tr('右 − 左','R − L')+'</span></div>'+stages().map((s,j)=>'<button class="phaseRow '+(j===largest&&gap!=null?'hot':'')+'" data-j="'+j+'"><span>'+s+'</span>'+bar(right?.phase[j])+bar(left?.phase[j])+'<span>'+(right&&left?((delta[j]>0?'+':'')+fmt(delta[j])):'—')+'</span></button>').join(''))
 const d=delta[largest]
 txt('why',gap!=null&&d?tr(stages()[largest]+'阶段的平均时差最大。'+(d>0?'右倾':'左倾')+'弯多用 '+fmt(Math.abs(d))+' 秒。点选表格中的阶段，对照双腿和躯干的动作顺序。均值来自整组，回放显示选中的两个弯。',stages()[largest]+' has the largest gap. '+(d>0?'Right':'Left')+' takes '+fmt(Math.abs(d))+' s longer. Select a row to compare movement order. Means cover all complete turns, playback shows the selected pair.'):tr('每侧至少需要两个完整弯才能比较相对时差。','The relative gap requires at least two complete turns on each side.'))
 txt('release',tr('回看'+stages()[largest]+'阶段 ↗','Inspect '+stages()[largest]+' ↗'))
 $('release').onclick=()=>compareStage(largest)
 $('table').onclick=e=>{const b=e.target.closest('button');if(b)compareStage(+b.dataset.j)}
}
function refresh(){
 coachKey=""
 document.documentElement.lang=en?'en':'zh-CN';txt('language',tr('English','中文'))
 document.title='SkiCoach · '+tr('转弯周期','Turn cycles')+' · '+run.id
 txt('title',demo?tr('示范对照','Compare with a demo'):tr('转弯周期分析','Turn cycle analysis'))
 txt('session',[run.id,lang(run.task),lang(run.view),tr(run.turns.length+' / '+run.count+' 个完整弯',run.turns.length+' of '+run.count+' turns complete')].join('   /   '))
 $('matchMode').setAttribute('aria-label',tr('两段视频如何对齐','How to align the two turns'))
 $('phases').setAttribute('aria-label',tr('按转弯阶段跳转','Jump to a turn phase'))
 txt('phase',tr('按阶段看动作','Match phases'));txt('whole',tr('按整弯看节奏','Match whole turns'))
 $('phase').setAttribute('aria-pressed',phased);$('whole').setAttribute('aria-pressed',!phased)
 txt('prevText',tr('上一帧','Previous frame'));txt('nextText',tr('下一帧','Next frame'))
 txt('videoSettings',demo?tr('骨架、叠图与循环播放','Skeleton, overlays and looping'):tr('显示辅助线与循环播放','Guides and looping'))
 txt('measureName',tr('对比什么','Measure'));txt('zoomName',tr('画面范围','View'))
 txt('measureHelp',tr('怎么看画面标注？','How to read the guides'))
 txt('numberLabel',tr('查看本阶段数据和证据','Inspect phase data and evidence'))
 $('speed').setAttribute('aria-label',tr('播放速度','Playback speed'))

 $('phase').classList.toggle('on',phased);$('whole').classList.toggle('on',!phased)
 for(let k=0;k<2;k++){
  const sel=$('sel'+k);sel.replaceChildren()
  list.forEach((t,i)=>{
   if((k===0&&t.run)||(demo&&k===1&&!t.run))return
   const label=demo?(k?tr('示范','Demo'):tr('我','Me'))+' · ':t.run?runs[t.run].id+' · ':''
   const option=new Option(label+name(t)+(demo?'':' · '+side(t)),i)
   option.disabled=i===index[1-k]&&run.turns.length===1
   sel.add(option)
  })
  sel.setAttribute('aria-label',demo?sourceName(k):tr('选择转弯 ','Select turn ')+'AB'[k])
  sel.value=index[k];sel.onchange=()=>select(k,+sel.value)
 }
 fill('tools',Object.keys(switches).map((key,i)=>'<label><input type="checkbox" id="'+key+'" '+(switches[key]?'checked':'')+'>'+tr(['镜像 B','骨架','板轴','B 参考虚影','差异高亮','循环'],['Mirror B','Skeleton','Ski axis','B shadow','Differences','Loop'])[i]+'</label>').join(''))
 for(const key of Object.keys(switches))$(key).onchange=()=>{switches[key]=$(key).checked;show();help()}
 function help(){
  txt('help',demo?tr('仅测画面中的二维投影。角度和曲线沿用原弯方向，镜像只翻转画面。','2D projections only. Mirroring the view preserves turn-relative signs.') :switches.diff||switches.ghost?tr('B 按髋中点叠到 A。粉线标记投影偏移超过画宽 5% 的关节，不代表动作错误。','B aligns to A at the hips. Pink lines show offsets over 5% of the frame width, not technical faults.'):tr('方向键逐帧看 A，空格同步播放。计时和左右标签沿用原画面。','Arrows step A. Space plays both. Times and sides refer to the source.'))
 }
 help();icon()
 for(const [key,label] of Object.entries({next:tr('下一帧','Next frame')+' · '+(demo?sourceName(0):'A'),back:tr('上一帧','Previous frame')+' · '+(demo?sourceName(0):'A'),seek:tr('周期进度','Cycle progress'),metric:tr('分析指标','Metric')})){
  $(key).title=label;$(key).setAttribute('aria-label',label)
 }
 txt('chartTitle',metric===23?tr('小腿平均倾角','Mean shin tilt'):tr('动作曲线','Motion curves'))
 $('compareLegend').hidden=!demo||metric!==23||!$('drawMeasure').checked
 txt('yellowLeg',tr('黄线 · 外腿','Yellow · outside'))
 txt('tealLeg',tr('青线 · 内腿','Teal · inside'))
 txt('compareUnits',tr('相对画面竖直线的倾角','Tilt from screen vertical'))
 txt('keyframesLabel',tr('逐张查看这个阶段的画面','Inspect frames in this phase'))
 $('metric').replaceChildren(...automaticOptions());$('metric').value=metric
 fill('readouts',[0,1,2].map(i=>'<div><span>'+(i===2?tr('绝对差','Abs. gap'):'AB'[i]+' · '+name(choose(i)))+'</span><b id="val'+i+'"></b></div>').join(''))
 const phaseTime=(t,j)=>((t.edges[j+1]-t.edges[j])/30).toFixed(2)
 fill('phases',stages().map((s,j)=>'<button data-j="'+j+'">'+s+'<span>'+phaseTime(choose(0),j)+' / '+phaseTime(choose(1),j)+'</span></button>').join(''))
 txt('legend',tr('下标为 A / B 秒数。','Labels show A / B seconds. ')+(phased?tr('各阶段等宽，点击曲线或阶段跳转。断线表示不可测。','Equal-width phases. Tap to seek. Gaps indicate unavailable data.'):tr('横轴为各弯实际用时占比，底色和分界线跟随 A。','Actual elapsed fraction of each turn. Shading and phase lines follow A.')))
 fill('notes',[0,1].map(k=>'<div class="note"><span class="pill '+(k?'orange':'')+'">'+'AB'[k]+'</span><p id="note'+k+'"></p></div>').join(''))
 txt('definition',metric>=7?tr('只在已复核的侧视区间显示。内外侧按倾向和画面位置推定。','Only reviewed side views. Inside and outside follow projected lean.'):tr(['髋到肩相对画面竖直的倾角，向弯内为正。','双踝中点至髋中点相对画面竖直的倾角，向弯内为正。','下肢与躯干投影倾角之差，不能等同于三维折角。','肩线相对水平，向弯内降低为正。','内手腕低于外手腕为正，单位为跟踪身高的百分比。','画面中双踝的水平距离，占跟踪身高的百分比。','板轴相对水平的投影，向弯内降低为正。不是立刃角。'],['Hips to shoulders from vertical, inward positive.','Ankles to hips from vertical, inward positive.','Projected leg lean minus torso lean. Not 3D angulation.','Shoulders from horizontal, inside lower is positive.','Positive when inside wrist is lower. Percent of tracked height.','Horizontal ankle gap as a percentage of tracked height.','Projected ski line from horizontal, inside lower positive. Not edge angle.'])[metric])
 txt('comparison',tr('左右弯用时与一致性','Timing and consistency'));stats()
 txt('turnTitle',tr('选择对照弯','Pick a reference'))
 txt('turnHelp',tr('选 B 作为个人参考，点击缩略图查看代表帧。','Set B as your reference. Tap a thumbnail to inspect the key frame.'))
 fill('turns',run.turns.map((t,i)=>{
  const good=t.poses.filter(p=>p&&[1,2,7,8,11,12].every(j=>p[j*2]!=null)).length
  return '<div class="turn"><button style="border:0;padding:0;width:100%" data-pick="'+i+'" aria-label="'+name(t)+'"><img src="data:image/webp;base64,'+t.frames[t.peak-t.edges[0]]+'" alt=""></button><div class="row"><b>'+name(t)+' · '+side(t)+'</b>'+duration(list[i])+'</div><p>'+tr('姿态有效 ','Pose coverage ')+(100*good/t.poses.length).toFixed(1)+'%</p><div class="row">'+[0,1].map(k=>'<button data-pick="'+i+'" data-k="'+k+'" class="'+(index[k]===i?'ab'[k]:'')+'">'+(index[k]===i?tr('当前 ','Current '):tr('选为 ','Set '))+'AB'[k]+'</button>').join('')+'</div></div>'
 }).join(''))
 fill('guide','<b id="goal"></b><p id="cue"></p>')
 const clips=runs.flatMap((item,i)=>item.sourceRange?
   [(demo?sourceName(i):'AB'[i])+' · '+item.sourceRange.map(f=>(f/30).toFixed(2)).join('–')+tr(' 秒',' s')]:[])
 $('pairedRanges').hidden=!clips.length
 if(clips.length)txt('pairedRanges',tr('画面从各自片段的开头计时。对应原片时间为 ','Each clock starts at the beginning of its clip. Original times for ')+clips.join(' / '))
 const sections=runs.flatMap((item,i)=>{
  const f=item.trackedSection
  if(!f)return []
  const times=(f.start/30).toFixed(2)+'–'+(f.end/30).toFixed(2)
  return [sourceName(i)+' · '+times+tr(' 秒',' s')]
 })
 $('pairedLimits').hidden=!sections.length
 if(sections.length)txt('pairedLimits',tr('有一段可能跟丢了人。对比只用以下时间内的弯。','Tracking was interrupted. Only turns in the listed intervals are compared. ')+sections.join(' / '))
 txt('method',tr('读图说明与测量边界','How to read the data'))
 const explanations=tr([
 '时间以 30 fps 工作副本为准。每弯取 101 个进度点，取该时刻所在帧，100% 停在本弯末帧。分阶段模式把每段分配到 20% 横轴，整弯模式保留原始时间比例。同步播放按较长的一段定速，短段会放慢。',
 '仅使用标为完整且五阶段齐全的弯。相对时差为两组平均用时之差的绝对值除以较短均时。CV 为同侧时长总体标准差除以平均值，只描述片内节奏波动。时差不直接说明技术原因。',
 '本次范围取同一进度下本片所有可测弯的最小值和最大值，n 为有效弯数。灰线代表其他弯。镜像只改变 B 画面。曲线已按原倾向统一朝向，角度为二维投影。画面左右不等于解剖侧，交叉、遮挡或机位变化会影响比较。摆杖窗口不等于杖尖触雪时刻。',
 '虚影取自你选中的 B 弯，按跟踪尺度与髋中点配准，仅用于相似视角。缺失姿态隐藏骨架与数值，板轴在人工关键帧之间插值。有效帧占比不表示识别准确率。'
 ],[
 'At 30 fps we sample 101 positions, using the last frame at 100%. Phase alignment gives each phase 20% of the chart. Whole-turn alignment keeps original time fractions. Playback follows the longer interval and stretches the shorter one.',
 'Only complete five-phase turns count. Relative gap divides the absolute mean difference by the shorter mean. CV divides population standard deviation by mean time within one side. Timing alone does not establish cause.',
 'Run range spans all valid turns in this run at this progress. Gray lines are other turns. Mirroring affects B visually. Signs follow original lean. Angles are 2D projections. Screen sides are not anatomical sides. Occlusion and perspective affect comparisons. Pole windows indicate swing, not snow contact.',
 'The selected B turn provides the hip-aligned shadow at tracked scale. Compare similar views. Missing poses hide skeletons and values. Ski axes interpolate between annotations. Coverage does not measure accuracy.'
 ])
 $('explain').replaceChildren(...explanations.map(s=>{const p=document.createElement('p');p.textContent=s;return p}))
 txt('footer',tr('仅本地回放 · 姿态与阶段沿用原始复核记录 · 训练参考','Local replay · Uses archived pose estimates and reviewed phases · Training reference'))
 txt('allLabel',tr('显示其余弯','Other turns'))
 if(demo){
 if(run.dateLabel)txt('title',metric===23?tr('立刃与换刃','Edging')+' · '+run.dateLabel:metric===22?tr('外腿支撑','Outside support')+' · '+run.dateLabel:metric>=19?tr('双板协调','Ski coordination')+' · '+run.dateLabel:metric===18?tr('上下身分离','Upper/lower separation')+' · '+run.dateLabel:tr('示范对照','Compare with a demo')+' · '+run.dateLabel)
 document.title=tr('示范对照','Reference comparison')+' · Ski Coach'
 txt('session',tr('A 我的滑行 · B 示范　/　整弯看节奏，五阶段看动作。画面下方可切换测量指标。','A My run · B Demo　/　Compare rhythm by whole turn or movement by phase. Select a measure below the clips.'))
 txt('turnTitle',tr('选择我的弯','Choose my turn'))
 txt('turnHelp',tr('点下方缩略图匹配同方向示范。也可在 B 菜单切换。','Select a thumbnail to match screen direction when possible. Change the demo in B.'))
 $('turns').querySelectorAll('[data-k="1"]').forEach(e=>e.remove())
 $('axis').parentElement.style.display='none'
 $('diff').parentElement.hidden=true
 $('diff').parentElement.style.display='none'
 $('ghost').parentElement.lastChild.textContent=tr('B 方向线','B directions')
 $('ghost').parentElement.style.display=metric<4&&$('zoom').value!=='2'?'':'none'
 $('measureBox').hidden=false
 $('phaseReview').hidden=false
 txt('limits',tr('每项至少 4 帧且覆盖该阶段 70% 才显示。阶段边界与机位会影响差值。3° 仅用于提示小差异，不作评分。','At least four frames and 70% coverage per phase. Timing and perspective affect differences. 3° is a display cue only.'))
 $('phasePick').onclick=e=>{const el=e.target.closest('button');if(el)compareStage(+el.dataset.stage)}
 $('medians').onclick=e=>{const el=e.target.closest('button');if(el?.dataset.phase!=null)return compareStage(+el.dataset.phase);if(el){pause();inspectedPhase=stage(choose(0),frame(choose(0),progress));inspectMetric=metric=+el.dataset.angle;$('drawMeasure').checked=true;refresh()}}
 $('fitBox').hidden=$('zoom').value==='2'
 $('fitDetails').hidden=!$('overlay').checked
 $('bones').disabled=$('overlay').checked
 $('key').hidden=$('location').hidden=!$('drawMeasure').checked
 txt('fitLabel',tr('叠加 B 骨架 · 自动缩放','Overlay B skeleton · auto scale'))
 txt('fineLabel',tr('微调','Trim'))
 txt('resetFit',tr('重置','Reset'))
 txt('fitHelp',tr('青色实线是 A，橙色虚线是 B。以髋中心对齐，按躯干和双腿总长的邻帧中位数等比缩放。可关闭画面标注，放大 A 看重叠。','A is solid teal. B is dashed orange. Hip centers align and a local median of torso plus leg length sets uniform scale. Enlarge A and hide guides for a clearer view.'))
 const trimRead=()=>txt('fineRead',($('fine').value-100>0?'+':'')+($('fine').value-100)+'%')
 trimRead()
 if(!$('overlay').checked)txt('scaleRead','')
 $('fine').oninput=()=>{trimRead();show()}
 $('resetFit').onclick=()=>{$('fine').value=100;trimRead();show()}
 $('overlay').onchange=()=>{if($('overlay').checked){switches.bones=true;switches.mirror=choose(0).side!==choose(1).side;switches.ghost=false;mode(true);return};refresh()}
 const zoom=$('zoom'),modeId=zoom.value||'0'
 zoom.setAttribute('aria-label',tr('画面布局','View'))
 zoom.replaceChildren(...tr(['双画面','放大 A · 我的滑行','放大 B · 示范'],['Side by side','Enlarge A · My run','Enlarge B · Demo']).map((m,i)=>new Option(m,i)))
 zoom.value=modeId
 zoom.onchange=()=>{
  $('pair').classList.toggle('single',zoom.value!=='0')
  Array.from($('pair').children).forEach((el,i)=>el.hidden=+zoom.value!==0&&+zoom.value!==i+1)
  if(zoom.value==='2'){switches.ghost=false;$('overlay').checked=false}
  refresh()
 }
 $('pickMeasure').replaceChildren(...automaticOptions())
 $('pickMeasure').value=metric
 $('pickMeasure').setAttribute('aria-label',tr('画面测量','On-screen measure'))
 $('pickMeasure').onchange=()=>{metric=+$('pickMeasure').value;inspectSelection();refresh()}
 $('drawMeasure').onchange=()=>{if(!$('drawMeasure').checked)switches.ghost=false;refresh()}
 $('ghost').onchange=()=>{switches.ghost=$('ghost').checked;if(switches.ghost)$('drawMeasure').checked=true;refresh()}
 $('cycles').classList.toggle('measuring',$('drawMeasure').checked)
 txt('drawText',tr('画面标注','Guides'))
 txt('location',tr([
 '从髋中点向上看双肩中点。黄线偏离竖直虚线多少，躯干就倾斜多少。',
 '从双踝中点向上看髋中点。黄线与竖直虚线的夹角表示整条下肢的侧倾，不是膝盖弯曲角。',
 '在髋部看两条线。白虚线延长踝到髋的方向，黄线指向双肩中点。正值表示下肢比躯干更向弯内倾。',
 '看两肩连线与水平虚线的夹角。靠弯内的肩较低时为正。',
 '看两只手腕之间的垂直落差。内手较低时为正，黄线长度按跟踪身高换算为百分比。',
 '看两个脚踝之间的水平间距。黄线长度按跟踪身高换算为百分比，机位会影响读数。'
 ],[
 'From the hip midpoint to the shoulder midpoint, measured from vertical.',
 'From the ankle midpoint to the hip midpoint. This measures leg lean from vertical, not knee flexion.',
 'At the hips, compare the white extension of the leg line with the yellow torso line. Positive means the legs lean farther inward.',
 'The shoulder line against horizontal. Positive when the inside shoulder is lower.',
 'Vertical wrist difference as a percentage of tracked height. Positive when the inside hand is lower.',
 'Horizontal ankle spacing as a percentage of tracked height. Viewpoint affects the reading.'
 ])[metric])
 txt('key',metric<4?tr('黄线为测量线，白虚线为基准，橙弧为夹角。','Yellow segment · dashed white reference · orange angle arc.')+(metric<2?tr('向弯内为正，向弯外为负。',' Inward positive, outward negative.'):''):tr('黄点标记关节，白虚线引出测量位置。','Yellow dots mark joints. Dashed lines show the projection.'))

 if(run.balanceReview){
  releaseOverview()
  const review=run.balanceReview
  $('balanceSummary').hidden=false
  $('balanceSummary').replaceChildren()
  const heading=document.createElement('strong'),detail=document.createElement('p')
  heading.textContent=lang(review.title);detail.textContent=lang(review.note)
  $('balanceSummary').append(heading,detail)
  for(const item of review.jumps){
   const button=document.createElement('button')
   button.textContent=lang(item.label)
   button.onclick=()=>startReview(item,15)
   $('balanceSummary').append(button)
  }
 }
 $('extrema').onclick=e=>{
  const btn=e.target.closest('button')
  if(!btn)return
  if(btn.dataset.detail!=null){
   pause();metric=+btn.dataset.detail;$('drawMeasure').checked=true;refresh()
  }else seek(position(choose(+btn.dataset.run),+btn.dataset.frame))
  $('player').scrollIntoView()
 }
 $('sideJump').hidden=metric<7||metric===14||metric>=18
 setupSteering()
 setupCoordination()
 setupSupport()
 edgeSetup()
 if(metric===23)routeSetup()
 $('dayPanel').hidden=false
 daysSetup()
 if(run.coordination){
  $('balanceSummary').hidden=metric<15||metric>17
  $('steerSummary').hidden=metric!==18
  $('skiSummary').hidden=metric<19||metric>=22
  $('releaseSummary').hidden=metric>=19
 }
 if(metric>=6&&metric<18){
  txt('location',flexText(metric))
  txt('definition',flexText(metric))
  txt('key',heightMetric(metric)?tr('竖尺量高度，斜虚线量直距。黄色为当前指标。','Ruler for height, dashed line for reach. Yellow marks the selection.'):tr('仅显示复核过且关节可分辨的偏侧画面。内外腿按画面位置推定。','Reviewed oblique views with separated joints only. Leg identity inferred from screen position.'))
  if(metric>=15){
   const label=metrics()[metric]
   txt('location',label+tr('沿板头箭头量取。以双踝中点为零，正值朝板头，负值朝板尾，单位为投影腿长的百分比。',' along the ski arrow from the ankle midpoint. Positive toward tips, negative toward tails, as a percentage of projected leg length.'))
   txt('key',tr('黄点是所选关节中点，白虚线经过双踝中点并垂直于板轴。只读复核过的偏侧画面。','Yellow marks the selected midpoint. The white line is perpendicular to the ski axis through the ankle midpoint. Reviewed oblique views only.'))
   txt('definition',tr('A 使用已标注板轴，B 在人工选取的板轴关键帧间插值。双踝中点是雪靴附近的参考点，无法直接测量固定器中心、重心或足底压力。','A uses annotated ski axes. B interpolates reviewed ski directions. The ankle midpoint approximates boot position. Binding center, center of mass and foot pressure are not measured.'))
  }
  if(!heightMetric(metric)){
   if(![0,1].every(k=>choose(k).metrics.some(r=>r[metric]!=null)))txt('key',tr('本组缺少已复核的偏侧镜头。请切换到相对髋高或髋踝直距比。','No reviewed side view for this pair. Choose relative height or hip–ankle reach.'))
   const samples=Array.from({length:250},(_,n)=>(n+.5)/250).filter(f=>[0,1].every(k=>value(choose(k),frame(choose(k),f))!=null))
   $('sideJump').disabled=!samples.length
   txt('sideJump',samples.length?tr('看双方可测片段 ↗','View paired sample ↗'):tr('没有同时可测的画面','No simultaneous samples'))
   $('sideJump').onclick=()=>{if(samples.length)seek(samples[Math.floor(samples.length/2)])}
  }
 }
 if(!run.dateLabel)txt('session',tr('自动筛选完整弯 · 请核对目标人物及机位。A 个人，B 示范。','Auto-selected turns. Check identity and camera view. A is your run, B the demo.'))
 txt('footer',tr('本机对照 · 阶段为估计窗口 · 机位、弯幅与播放速度可能不同 · 不作技术评分','Local comparison · Estimated phases · View, radius and playback speed may differ. No proficiency score.'))
 $('explain').children[1].textContent=tr('整弯时间取自片段，不等于实际滑行速度。自动阶段按侧倾峰值前后划分，不代表实测换刃时间。','Durations reflect the clips, not speed on snow. Estimated phases use lean peaks, not measured edge changes.')
 $('explain').lastElementChild.textContent=tr('B 方向线仅借用方向。完整虚影按髋中心等比缩放，保留示范姿态。机位不同时关节不必重合。','Direction lines transfer orientation only. The full overlay preserves B’s angles at a uniform hip-centered scale. Perspective may differ.')
 }
 if(run.autoComparison)autoPanel()
 allSeries=buildSeries();series=index.map(i=>allSeries[i]);show()
}
$('turns').onclick=e=>{const el=e.target.closest('[data-pick]');if(!el)return;select(+(el.dataset.k||0),+el.dataset.pick,true);$('player').scrollIntoView({block:'start'})}
$('all').onchange=plot
$('language').onclick=()=>{en=!en;refresh()}
$('metric').onchange=()=>{metric=+$('metric').value;inspectSelection();refresh()}
$('phases').onclick=e=>{const btn=e.target.closest('button');if(btn){if(demo){compareStage(+btn.dataset.j)}else goPhase(+btn.dataset.j)}}
$('phase').onclick=()=>mode(true);$('whole').onclick=()=>mode(false)
$('play').onclick=toggle;$('back').onclick=()=>step(-1);$('next').onclick=()=>step(1)
$('seek').oninput=()=>seek(+$('seek').value/100)
function scrub(e){seek((e.clientX-$('plot').getBoundingClientRect().left-42)/chartW)}
$('chart').onpointerdown=e=>{$('chart').setPointerCapture(e.pointerId);scrub(e)}
$('chart').onpointermove=e=>{if($('chart').hasPointerCapture(e.pointerId))scrub(e)}
document.onkeydown=e=>{
 if($('cycles').hidden)return
 if(e.target.closest('input,select,dialog,textarea,summary')||e.altKey||e.metaKey||e.ctrlKey)return
 if(e.target.matches('button')&&e.code==='Space'&&e.target.matches(':focus-visible'))return
 if(e.code==='Space'){e.preventDefault();toggle()}
 if(e.key==='ArrowRight'||e.key==='ArrowLeft'){e.preventDefault();step(e.key==='ArrowRight'?1:-1)}
}
document.addEventListener('skicoach-help',pause)
window.onresize=plot
document.onvisibilitychange=()=>{if(document.hidden)pause()}
const anchor=choose(0).peak-choose(0).edges[0]
const nearest=Math.round(position(choose(0),anchor+0.5)*100)/100
progress=demo&&run.edging?position(choose(0),run.edging.frame-choose(0).edges[0]):demo&&run.support?position(choose(0),run.support.frame-choose(0).edges[0]):demo&&run.coordination?position(choose(0),run.coordination.frame-choose(0).edges[0]):demo&&run.separationReview?position(choose(0),run.separationReview.frame-choose(0).edges[0]):demo&&run.balanceReview?position(choose(0),run.balanceReview.frame-choose(0).edges[0]):frame(choose(0),nearest)===anchor?nearest:position(choose(0),anchor)
refresh()
</script>
<!--pose-panel-->
<!--guide-->
</body></html>
