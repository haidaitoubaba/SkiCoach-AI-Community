<!doctype html>
<html lang="zh-CN"><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>SkiCoach · 分析滑雪视频</title>
<link rel="icon" href="data:,">
<!--design-->
<style>
*{box-sizing:border-box}
body{font:400 16px/1.64 var(--font);margin:0;background:var(--paper);color:var(--ink);-webkit-font-smoothing:antialiased}
main{max-width:1330px;margin:0 auto;padding:clamp(24px,6vh,84px) var(--gut) 10px}
h1,h2,h3,p{margin:0}
h1{font-size:clamp(30px,3.3vw,53px);letter-spacing:-.04em;line-height:1.19;font-weight:750;text-wrap:balance}
h2{font-size:22px;letter-spacing:-.02em;line-height:1.37}
:lang(en) h1{letter-spacing:-.047em}
button,a{font:inherit;line-height:1.45;color:inherit}
button{border:none;background:none;padding:0;cursor:pointer}
a{text-decoration:none}
button:disabled{opacity:.52;cursor:wait}
main small,main .muted{font-size:14px;color:var(--muted)}
#start{background:white;border:1px solid var(--rule);border-radius:14px;display:grid;grid-template-columns:minmax(0,1.02fr) minmax(0,1fr);overflow:hidden;min-height:clamp(470px,62vh,624px)}
#visual{position:relative;isolation:isolate;min-height:100%;overflow:hidden;background:#c7dfe1}
.sc-poster{position:absolute;inset:0;width:100%;height:100%;display:block}
#tools{align-self:center;padding:clamp(30px,4.4vw,65px);min-width:0}
#intro p{text-wrap:balance;font-size:clamp(16px,1.37vw,19px);line-height:1.65;color:var(--muted);margin:20px 0 30px;max-width:44ch}
.action{display:flex;align-items:center;justify-content:center;gap:10px;min-height:54px;width:100%;background:var(--hot);color:white;font-size:17px;font-weight:680;padding:13px 19px;line-height:1.45;border-radius:7px}
.action:hover{background:var(--hot-hover)}
.action .sc-icon{width:23px;height:23px}
#chooseFile{cursor:pointer}
#dropHint{display:block;margin-top:10px;text-align:center;font-size:13px}
#example{display:flex;flex-wrap:wrap;gap:3px 6px;align-items:center;justify-content:center;margin-top:23px;font-size:15px;color:var(--muted)}
#example a,.plain{display:inline-flex;gap:6px;align-items:center;color:var(--pine);font-weight:650;min-height:40px;font-size:15px;text-decoration:underline;text-underline-offset:4px;text-decoration-thickness:1px}
#example a:hover,.plain:hover{color:var(--hot)}
#example svg{width:15px}
#start.over{outline:3px dashed var(--pine);outline-offset:4px}
#start.over #tools{background:#eaf6f2}
#dropOverlay{position:absolute;inset:0;display:none;align-items:center;justify-content:center;color:var(--pine);font-weight:650;font-size:22px;background:#f2faf9ee}
#start.over #dropOverlay{display:flex}
#below{display:grid;grid-template-columns:1fr 1fr;gap:clamp(24px,5vw,72px);margin:32px 0 0;padding:0 5px}
#below>div{display:flex;align-items:flex-start;gap:15px}
#below h2{font-size:17px;line-height:1.5;margin-bottom:4px}
#below p{font-size:15px;color:var(--muted);line-height:1.65}
#below svg{width:25px;height:25px;stroke:var(--pine);margin-top:2px}
#below button{min-height:33px;font-size:14px;text-decoration:none}
#foot{gap:6px 18px}
#foot a{display:inline-flex;align-items:center;gap:5px;font-weight:600;color:var(--pine);padding:8px 0}
#foot a:hover{text-decoration:underline}
#foot svg{width:15px}
#visual:has(#chosen:not([hidden])){background:var(--deep)}
#chosen{position:absolute;inset:0;display:grid;background:var(--deep);grid-template-rows:minmax(0,1fr) auto;color:white}
#preview{width:100%;min-height:0;display:grid;place-items:center;position:relative}
#vid{display:block;cursor:crosshair;width:100%;height:100%;position:absolute;inset:0;object-fit:contain}
.pause-frame{display:block;position:absolute;inset:0;width:100%;height:100%;object-fit:contain;pointer-events:none}
#dot,#editorDot{position:absolute;box-sizing:content-box;width:24px;height:24px;transform:translate(-50%,-50%);pointer-events:none;border:3px solid white;outline:3px solid var(--hot);border-radius:50%;background:rgb(255 96 40/.28)}
.pick-lens{width:clamp(108px,32%,186px);aspect-ratio:1;position:absolute;pointer-events:none;inset:10px auto auto 10px;z-index:1;border-radius:50%;border:2px solid white;background:var(--deep)}
#scrub{display:flex;gap:15px;align-items:center;padding:5px 18px 7px;font-size:13px;background:var(--deep)}
#scrub output{font-family:var(--digits);font-size:13px;white-space:nowrap}
#scrub input{width:100%;min-width:0;accent-color:var(--marker);min-height:42px}
#chosenTitle:focus-visible{outline:none}
#selected h1{font-size:clamp(23px,2.5vw,34px)}
#fileLine,#refLine,#selection{display:flex;justify-content:space-between;gap:12px;align-items:center}
#fileLine{margin:10px 0 16px}
#fileLine>div{min-width:0}
#name,#refName{display:block;text-overflow:ellipsis;overflow:hidden;white-space:nowrap;min-width:0;font-weight:600}
#details{font-variant-numeric:tabular-nums}
#tools #reset,#tools #clear,#tools #removeRef{font-size:14px;flex-shrink:0}
#selection{padding:13px 15px;border-left:3px solid var(--pine);background:#eef5f4;align-items:flex-start}
#selection b{font-size:15px}
#selection p{font-size:14px;color:var(--muted);margin-top:2px}
#options{margin:20px 0 0;font-size:15px}
#optional{font-size:13px;margin:0 0 6px;color:var(--muted)}
#go{margin-top:16px}
#options>div,#options details{border-top:1px solid var(--rule)}
#options details{border-bottom:1px solid var(--rule)}
#options summary,#addRef{cursor:pointer;font-weight:610;min-height:47px;display:flex;gap:8px;align-items:center;list-style:none}
#options summary::-webkit-details-marker{display:none}
#options summary::before{content:"";width:8px;height:8px;border:solid currentColor;border-width:0 1.7px 1.7px 0;transform:rotate(-45deg);margin:0 7px 0 5px}
#options [open]>summary::before{transform:rotate(45deg);margin-bottom:4px}
#options summary:hover,#addRef:hover{color:var(--pine)}
#options details[open]{padding-bottom:10px}
#refLine{min-height:48px}
#options label{display:block;font-size:14px;margin-top:8px;font-weight:550}
#options textarea{display:block;width:100%;margin:5px 0 0;padding:9px;font:15px/1.5 var(--digits);outline-offset:1px;border:1px solid #91aeb3;border-radius:5px;resize:vertical;color:var(--ink)}
#rerun{margin-top:10px}
#editButtons{display:flex;flex-wrap:wrap;gap:7px 11px;margin:10px 0}
#editButtons button{font-size:14px;color:var(--pine);border:1px solid #adc6c6;padding:8px 12px;min-height:43px;font-weight:640;border-radius:6px}
#editButtons button:hover{background:var(--ice)}
#options #typed{border-bottom:0}
#options #typed summary{font-size:14px;font-weight:530;min-height:43px}
#options #pickRef,#options #trimDemo{font-size:14px;text-align:left;display:block}
#options #trimRun{font-size:15px;line-height:1.4;font-weight:610;text-align:left;min-height:47px;color:var(--ink);display:flex;align-items:center;gap:8px}
#trimRun svg{width:20px;height:20px;flex-shrink:0;stroke-width:1.6}
#options #trimRun:hover,#options #trimRun.chosen{color:var(--pine)}
#options #trimRun:hover{text-decoration:underline;text-underline-offset:3px}
#manualNote:not(:empty){display:block;font-size:14px;margin:10px 0 0;color:var(--pine);font-weight:600}
#stopRun{margin-top:6px;min-height:44px}
#bar{display:block;accent-color:var(--pine);width:100%;height:13px;border:0;margin:18px 0 9px}
#bar{appearance:none;border-radius:6px;overflow:hidden;background:#dbe8e6}
#bar::-webkit-progress-bar{background:#dbe8e6}
#bar::-webkit-progress-value{background:var(--pine)}
#bar::-moz-progress-bar{background:var(--pine)}
#notice{scroll-margin-block:16px}
#notice:has(.error){border-left:3px solid #ad471e;padding:2px 12px 8px;margin:10px 0;background:#fff3e8}
#fileLine+#notice:not([hidden]){margin:0 0 14px}
#status{color:var(--muted);font-size:15px;overflow-wrap:anywhere}
#status:not(:empty){margin:10px 0 4px}
#status.error{color:#983415}
#report{margin-top:13px}
#library{min-height:470px}
#libraryTop{display:flex;align-items:center;justify-content:space-between;gap:18px;margin-bottom:26px}
#libraryTop h1{font-size:clamp(28px,3vw,40px)}
#libraryTop p{color:var(--muted);margin-top:9px}
#libraryTop .action{width:auto;flex:none}
#savedPractice{background:#e1efed;border-radius:10px;color:var(--ink);padding:19px 25px 12px;margin:0 0 20px;scroll-margin-top:20px}
#savedPractice h2{font-size:14px;color:var(--pine);line-height:1.6}
#savedPractice h3{font-size:22px;line-height:1.35;margin:0 0 5px}
#savedPractice p{font-size:15px;line-height:1.6}
#savedPractice .plain{font-size:14px}
#savedPractice .practiceTop{display:flex;justify-content:space-between;align-items:center;gap:6px;flex-wrap:wrap}
#practiceBody{display:grid;grid-template-columns:minmax(0,1.52fr) minmax(0,1fr);gap:24px;margin-top:10px}
#practiceBody>div:last-child{padding-left:23px;border-left:1px solid #abc9c5}
#reminderSetup{font-weight:620;margin:1px 0 6px}
#reminderFacts{font-variant-numeric:tabular-nums}
#seasonHistory{border-top:1px solid #b8d2ce;margin:12px 0 0;padding-top:5px;font-variant-numeric:tabular-nums}
#seasonHistory summary{padding:9px 0;color:var(--pine);font-size:15px;font-weight:680;cursor:pointer}
#seasonHistory .historyContents{margin-top:6px;background:white;border-radius:6px;padding:clamp(14px,2vw,23px) clamp(12px,2.3vw,28px) 9px}
#seasonHistory .histTop{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:2px 10px;margin:15px 0 4px}
#seasonHistory h3{font-size:19px;margin:0}
.histPair time,.histRange{display:inline-block;white-space:nowrap}
.histPair .histPlan{border-top:1px solid #c8dcda;width:100%;text-decoration:none;padding:7px 0}
.histPair .histPlan:hover{text-decoration:underline}
#historyScope{max-width:82ch}
#seasonHistory .histLegend,#historyDetails p,#seasonHistory .histReading{font-size:14px;color:var(--muted)}
#historyChart{width:100%;height:222px;display:block;overflow:visible;font-size:13px;color:var(--muted)}
#historyChart[data-interactive]{cursor:pointer}
.histSelection{display:flex;align-items:center;gap:7px 16px;flex-wrap:wrap;margin-top:8px}
.histSelection label{font-size:15px;font-weight:650}
#historyEarlier{font:inherit;color:var(--ink);font-size:15px;min-width:0;max-width:100%;min-height:44px;border:1px solid #93b9b6;border-radius:6px;padding:7px 12px;background:white}
.histPair{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px;margin:16px 0}
.histPair>section{padding:14px 18px 7px;border-left:3px solid var(--pine);background:#f2f8f7}
.histPair>section:first-child{border-color:var(--hot);background:#fff5ef}
.histPair h4{font-size:15px;margin:0 0 6px}
.histPair .histValue{font-size:25px;font-weight:710;margin-right:10px;line-height:1.25}
.histPair .histClips{display:flex;flex-wrap:wrap;gap:1px 18px}
.histPair .plain{min-height:40px;text-align:left}
.histCheck{display:flex;align-items:flex-start;gap:10px;font-size:15px;padding:6px 0 13px;cursor:pointer}
.histCheck input{accent-color:var(--pine);flex:none;width:20px;height:20px;margin:2px 0 0;cursor:pointer}
#historyContrast:not(:empty){font-weight:610;line-height:1.66;padding:12px 16px;background:#e4f2ef;border-radius:6px;margin-bottom:11px}
#historyDetails{border-top:1px solid var(--rule);padding-top:3px;margin:4px 0 0}
#historyExclusions{list-style:none;margin:10px 0 0;padding:0}
#historyExclusions li{display:grid;grid-template-columns:160px minmax(0,1fr);gap:4px 15px;align-items:center;font-size:14px;padding:2px 0;border-top:1px solid var(--rule)}
#historyExclusions .plain{justify-self:start;text-align:left}
@media(max-width:720px){
 .histPair{grid-template-columns:1fr}
 .histPair>section{padding:11px 12px 5px}
 .histPair .histClips{gap:0 12px}
 #historyEarlier{width:100%}
 #historyExclusions li{display:block;padding:6px 0 12px}
 #historyExclusions span{display:block}
 #historyChart{height:176px}
}
#practiceFeedback{border-top:1px solid var(--rule);margin:0 0 14px}
#practiceFeedback summary{cursor:pointer;color:var(--pine);padding:13px 0;font-size:16px;font-weight:670}
#practiceFeedback p{color:var(--muted);font-size:14px;line-height:1.55;margin:3px 0 6px}
#responseList{list-style:none;margin:15px 0 0;padding:0}
#responseList li{display:grid;grid-template-columns:156px minmax(0,1fr);gap:12px;border-top:1px solid var(--rule);padding:16px 0 6px;scroll-margin-block:10px}
#responseList h3{font-size:16px;line-height:1.5;margin:0}
#responseList .answerWhen{font-size:14px;font-variant-numeric:tabular-nums}
#responseList strong{display:block;color:var(--pine);font-size:16px;margin-top:3px}
#responseList .answerLinks{display:flex;flex-wrap:wrap;gap:0 24px}
#responseList a.plain{font-size:14px;text-align:left;min-height:44px}
@media(max-width:700px){
 #responseList li{grid-template-columns:minmax(0,1fr);gap:6px}
 #responseList .answerWhen{display:flex;gap:12px;align-items:center;flex-wrap:wrap}
 #responseList strong{margin:0}
}
#whichPractice{margin:10px 0 8px}
#pickPracticeBox{display:flex;align-items:center;gap:11px;font-size:14px;margin:8px 0}
#pickPracticeBox span{flex:none}
#pickPractice{min-width:0;width:100%;max-width:565px;padding:9px;border-radius:5px;border:1px solid #91b6b3;background:white;color:var(--ink);font-size:15px;min-height:44px}
#libraryList .showSuggestion{display:block;text-align:left;white-space:normal;font-size:14px;padding:4px 0;min-height:36px}
@media(max-width:760px){
 #savedPractice{padding:15px 16px 10px}
 #savedPractice h3{font-size:19px}
 #practiceBody{display:block}
 #practiceBody>div:last-child{margin:3px 0 0;padding:9px 0 0;border:0;border-top:1px solid #abc9c5}
 #pickPracticeBox{display:grid;grid-template-columns:minmax(0,1fr);gap:3px}
 #libraryList .showSuggestion{min-height:42px}
}
#libraryList{border:1px solid var(--rule);border-radius:10px;background:white;padding:0 25px}
#libraryList:empty{display:none}
#libraryList article{display:grid;grid-template-columns:1fr 1.6fr 1.1fr auto;gap:16px;align-items:center;padding:20px 0;border-bottom:1px solid var(--rule)}
#libraryList article:last-child{border:0}
#libraryList time{font-weight:640;font-variant-numeric:tabular-nums}
#libraryList .empty{padding:clamp(60px,11vh,150px) 6px;text-align:center}
#libraryList .empty p{max-width:50ch;margin:10px auto 16px;color:var(--muted)}
#libraryList .empty .action{width:max-content;max-width:100%;margin:20px auto 0;font-size:16px}
#historyNote{padding-bottom:12px;font-size:15px;color:var(--muted)}
#historyNote:empty{display:none}
#lastReport{display:flex;justify-content:center;padding:15px 0 0;margin:12px auto 0;border-top:1px solid var(--rule);line-height:1.5}
#reportShelf{margin:0 0 20px;padding:15px 22px;background:#e5f0ee;border:1px solid #d4e4e1;border-radius:9px}
#reportShelf summary{color:var(--pine);cursor:pointer;font-weight:670}
#receiptNote{font-size:15px;color:var(--muted);margin:8px 0 4px}
#receiptList>div{display:grid;align-items:center;grid-template-columns:1.1fr 2fr auto;gap:8px 18px;padding:10px 0;border-top:1px solid #c8ddda}
#receiptList time{font-variant-numeric:tabular-nums}
#receiptList a{justify-self:start}
#receiptList span{color:var(--muted)}
#logTools,#filters{display:flex;align-items:center;gap:10px 14px;flex-wrap:wrap}
#logTools{margin:8px 0 16px}
#logTools strong{margin-right:auto}
#logTools select{font:inherit;font-size:15px;color:var(--ink);background:white;padding:8px 12px;border:1px solid #b8cdcd;border-radius:6px;min-height:42px}
#transferDialog{border:none;width:min(540px,calc(100% - 26px));max-height:90dvh;padding:clamp(18px,4vw,30px);border-radius:12px;color:var(--ink);font-size:15px;overflow:auto}
#transferDialog::backdrop{background:#072128a8}
#transferDialog p{margin:6px 0 12px;color:var(--muted)}
#transferDialog h3{font-size:18px;line-height:1.45;margin:0}
#transferDialog section{border-top:1px solid var(--rule);padding-top:16px;margin-top:16px}
#transferDialog header{display:flex;align-items:center;justify-content:space-between;gap:12px}
#transferDialog .plain{min-height:44px}
#transferDialog #fileOutcome:not(:empty),#transferIssue{margin-top:10px;background:#e3f3ef;color:#145654;border-radius:6px;padding:12px}
#transferDialog .action{font-size:16px;min-height:46px;padding-block:10px}
#checkBackup{width:100%;padding:10px 14px;min-height:46px;color:var(--pine);border:1px solid #72a19e;font-weight:650;border-radius:7px}
#checkBackup:hover{background:#e3f3ef}
#transferDialog #restoreTitle{margin-top:5px}
#transferDialog #backupDates{font-weight:680;font-size:14px;color:var(--pine)}
#transferDialog #discardBackup{display:flex;margin:5px auto 0}
#libraryList .condition strong{color:var(--pine)}
#moreDays{display:flex;justify-content:center;margin:10px auto 0}
#library>button[data-guide]{margin-top:12px}
@media (max-width:730px){
 #reportShelf{padding:12px}
 #receiptList>div{grid-template-columns:1fr auto;font-size:14px}
 #receiptList span{grid-column:1;grid-row:2}
 #receiptList a{grid-column:2;grid-row:1/3;font-size:14px}
 #logTools{gap:4px}
 #filters{width:100%;margin:8px 0;gap:6px}
 #filters select{flex:1;min-width:90px;max-width:100%;padding:6px}
 #libraryList article{gap:5px 9px}
}
@media(max-width:990px){
 main{padding-top:30px}
 #start{grid-template-columns:minmax(0,.92fr) minmax(0,1fr);min-height:465px}
 #tools{padding:30px}
 #below{gap:24px}
}
@media(max-width:750px){
 main{padding-top:17px}
 #start{display:block;min-height:0;border-radius:10px}
 #visual{min-height:0;height:clamp(184px,58vw,310px)}
 #visual:has(#chosen:not([hidden])){height:clamp(176px,30vh,320px)}
 #tools{padding:23px clamp(18px,5vw,36px)}
 #intro p{font-size:16px;margin:11px 0 18px;max-width:none}
 #example{margin-top:13px;font-size:14px}
 #dropHint{font-size:13px}
 #tools:has(#selected:not([hidden])){padding-block:16px}
 #chosenTitle:focus-visible{outline:none}
#selected h1{font-size:22px}
 #fileLine{margin:6px 0 10px}
 #selection{padding:9px 12px}
 #options{margin:12px 0 16px}
 #options summary,#addRef{min-height:44px;font-size:14px}
 #below{display:flex;flex-direction:column;gap:18px;margin-top:24px;padding:0}
 #below>div{gap:11px}
 #below p{font-size:14px}
 #foot{margin-top:20px}
 #libraryTop{display:block}
 #libraryTop .action{margin-top:18px}
 #libraryList{padding:0 14px}
 #libraryList article{grid-template-columns:1fr auto;gap:4px 10px;font-size:15px}
 #libraryList article .condition{grid-row:2;grid-column:1/-1}
 #libraryList a{justify-self:start}
 #libraryList article .duration{grid-column:2;grid-row:1}
}
@media(max-width:370px){h1{font-size:26px}#tools{padding:19px 15px}#example{font-size:13px}#dropHint{font-size:12px}}
</style>
</head>
<body>
<header class="sc-top">
 <div class="sc-shell">
  <!--brand-->
  <nav class="sc-nav">
   <button id="tabStart" aria-current="page" aria-controls="analysis" data-en="Analyze video">分析视频</button>
   <button id="tabHistory" aria-controls="library" data-en="My season">我的雪季</button>
  </nav>
  <div class="sc-tools"><!--help-action--><i class="divider"></i><button id="lang">English</button></div>
 </div>
</header>
<main>
 <div id="analysis">
  <article id="start">
   <div id="visual">
    <!--mountains-->
    <div id="chosen" hidden>
     <div id="preview"><video muted playsinline id="vid" preload="metadata"></video><i hidden id="dot"></i></div>
     <label id="scrub">
      <input type="range" id="slide" min="0" max="1" step=".001" value=".5"><output for="slide" id="time">—</output>
     </label>
    </div>
    <div id="dropOverlay" data-en="Drop your video here">松开即可选用此视频</div>
   </div>
   <section id="tools">
    <div id="intro">
     <h1 data-en="Review your ski turns">逐弯回看这趟滑行</h1>
     <p data-en="Choose a run filmed on your phone. Replay each turn and pick one thing to practice next.">选一段手机视频，逐弯回放。看清这趟滑得怎样，再决定下一趟练什么。</p>
     <div id="drop">
      <button class="action" id="chooseFile">
       <svg class="sc-icon" aria-hidden="true" viewBox="0 0 24 24"><path d="M3.5 19V6A1.5 1.5 0 0 1 5 4.5h9A1.5 1.5 0 0 1 15.5 6v12A1.5 1.5 0 0 1 14 19.5H5A1.5 1.5 0 0 1 3.5 18ZM16 10l5-3v10l-5-3"/></svg>
       <span data-en="Choose ski video">选择滑雪视频</span>
      </button>
      <small id="dropHint" data-en="Or drop MP4, MOV or M4V · Max 1 GB">或拖入文件 · MP4 / MOV / M4V · 最大 1 GB</small>
     </div>
     <div id="example"><span data-en="No clip handy?">手边没有视频？</span>
      <a id="trySample" href="sample.html" target="_blank" rel="noopener"><span data-en="Try a sample">先看示例</span>
       <svg class="sc-icon" aria-hidden="true" viewBox="0 0 24 24"><path d="M5 19 19 5M6 5h13v13"/></svg>
      </a>
     </div>
     <a id="lastReport" hidden class="plain" target="_blank" rel="noopener noreferrer"></a>
    </div>
    <input hidden type="file" accept=".mov,.mp4,.m4v" id="clip">
    <div id="selected" hidden>
     <h1 id="chosenTitle" tabindex="-1"></h1>
     <div id="fileLine"><div><span id="name"></span><small id="details"></small></div>
       <button class="plain" id="reset" data-en="Change video">换视频</button>
     </div>
     <div id="selection">
      <div><b id="personTitle"></b><p id="personTip"></p></div>
      <button class="plain" id="clear" hidden data-en="Clear">取消点选</button>
     </div>
     <p id="manualNote" aria-live="polite"></p>
     <button class="action" id="go" disabled data-en="Start analysis">开始分析</button>
     <div id="options">
      <p id="optional" data-en="Optional adjustments">可选调整</p>
      <div><button type="button" id="trimRun">
       <svg class="sc-icon" aria-hidden="true" viewBox="0 0 24 24"><circle cx="5" cy="6" r="3"/><circle cx="5" cy="18" r="3"/><path d="m7.1 8.1 13.2 12.4M7.1 15.9 20.3 3.5"/></svg>
       <span id="trimLabel"></span>
      </button></div>
      <div>
       <button id="addRef"><svg class="sc-icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h16M12 4v16"/></svg><span data-en="Compare with a demo">添加示范片对照</span></button>
       <input id="ref" type="file" accept=".mov,.mp4,.m4v" hidden>
       <div id="refLine" hidden><span id="refName"></span><button id="removeRef" class="plain" data-en="Remove demo">移除示范片</button></div>
       <button class="plain" id="pickRef" hidden></button>
       <button type="button" class="plain" id="trimDemo" hidden></button>
      </div>
      <details id="corrections">
       <summary data-en="Edit turn times">调整转弯时间</summary>
       <small data-en="Automatic by default. Mark starts and ends in the video. Editing times can reuse the last tracking.">默认自动识别。在画面上标记弯的起点和终点。只改时间可复用上次跟踪。</small>
       <div id="editButtons">
        <button id="editRun" data-en="Mark my turns">在我的视频上标弯</button>
        <button id="editDemo" hidden data-en="Mark demo turns">在示范片上标弯</button>
       </div>
       <details id="typed">
        <summary data-en="Enter or paste times in seconds">输入或粘贴起止秒数</summary>
        <label><span data-en="A · Your run, one turn per line">A · 你的滑行，每行一个弯</span><textarea id="editA" rows="3" placeholder="5.50 12.97"></textarea></label>
        <label hidden id="demoEdits"><span data-en="B · Demo, one turn per line">B · 示范片，每行一个弯</span><textarea id="editB" rows="3" placeholder="0.93 4.03"></textarea></label>
       </details>
       <button class="sc-context" data-guide="edit" data-en="How do I edit a turn?">怎样修正一个弯？</button>
      </details>
     </div>
    </div>
    <h1 id="resumeTitle" hidden></h1>
    <progress id="bar" value="0" max="100" hidden></progress>
    <div id="notice">
     <div role="status" id="status"></div>
     <button hidden class="sc-context" id="fixHint" data-guide="repair" data-en="How can I fix this?">怎么解决？</button>
    </div>
    <button id="stopRun" class="plain" hidden data-en="Stop analysis">停止分析</button>
    <a class="action" hidden id="report" target="_blank" rel="noopener" data-en="Open report">打开复盘报告</a>
    <button id="rerun" class="plain" hidden data-en="Change settings and analyze again">调整设置，重新分析</button>
   </section>
  </article>
  <section id="below">
   <div><svg class="sc-icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M8 3H3v5m13-5h5v5M3 16v5h5m8 0h5v-5M12 8a4 4 0 1 1 0 8 4 4 0 0 1 0-8"/></svg>
    <div><h2 data-en="Keep the whole skier in view">从头盔拍到雪靴</h2>
     <p data-en="Film six or more linked turns at normal speed. Leave room at both ends.">连续拍至少六个弯。保留原速，头尾各多留一弯。</p>
     <button data-guide="film" class="plain" data-en="How to film a run →">查看拍摄方法 →</button>
    </div>
   </div>
   <div><svg class="sc-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="4" width="18" height="13" rx="2"/><path d="M8 21h8m-4-4v4m-4-11 3 3 5-5"/></svg>
    <div><h2 data-en="Your video stays on this computer">视频只在这台电脑上处理</h2>
     <p data-en="Your report includes video. You decide which runs to save to your season.">复盘报告里带有视频。哪些滑行记入雪季，由你决定。</p>
     <button data-guide="save" class="plain" data-en="Where to find saved runs →">了解怎样保存和找回 →</button>
    </div>
   </div>
  </section>
 </div>
 <section id="library" hidden>
  <div id="libraryTop"><div><h1 data-en="My season">我的雪季</h1>
    <p id="libraryHint" data-en="Runs you saved on this computer. Choose Open replay to revisit a video.">这里列出你在这台电脑上保存的滑行。点击「打开回放」，重看当时的视频。</p>
   </div><button class="action" id="another" data-en="Analyze another run">分析新视频</button></div>
  <details id="reportShelf" hidden>
   <summary id="receiptTitle"></summary><p id="receiptNote"></p>
   <div id="receiptList"></div>
   <button id="moreReports" class="plain" hidden></button>
  </details>
  <div id="logTools" hidden>
   <strong id="runCount"></strong>
   <div id="filters" hidden><select id="month"></select><select id="logKind"></select></div>
   <button class="plain" id="transferOpen" data-en="Backup &amp; restore" aria-haspopup="dialog">备份与恢复</button>
  </div>
  <div id="historyNote" role="status"></div>
  <section id="savedPractice" aria-labelledby="practiceWhen" hidden>
   <div class="practiceTop"><h2 id="practiceWhen"></h2>
    <button id="returnLatest" class="plain" data-en="Back to most recent">回到最近一次</button></div>
   <label id="pickPracticeBox"><span data-en="Runs on this date">当天的滑行</span><select id="pickPractice"></select></label>
   <p id="whichPractice" data-en="Several runs have suggestions on this date. Choose one above or open a video below to check.">这一天有多趟滑行留下了建议。可以在上方选择，或先打开下方的录像核对。</p>
   <div id="practiceBody" aria-live="polite">
    <div><h3 id="reminderTitle" tabindex="-1"></h3><p id="reminderText"></p>
     <a id="reminderCard" target="_blank" rel="noopener noreferrer" class="plain"></a>
    </div>
    <div><p id="reminderSetup"></p><p id="reminderFacts"></p>
     <a id="reminderClip" target="_blank" rel="noopener noreferrer" class="plain"></a>
    </div>
   </div>
   <!--season-history-->
  </section>
  <details id="practiceFeedback" hidden>
   <summary id="responseSummary"></summary>
   <p data-en="Listed by the run where you gave feedback. Compare the replays before judging a drill.">按填写反馈的滑行日期排列。想判断练习有没有帮助，请对照两次回放。</p>
   <ol id="responseList"></ol>
   <button id="moreFeedback" class="plain" type="button"></button>
  </details>
  <div id="libraryList" aria-live="polite"></div>
  <button id="moreDays" class="plain" hidden></button>
  <button class="plain" data-guide="save" data-en="How do I save a run?">怎样把滑行存进我的雪季？</button>
 </section>
 <footer class="sc-foot" id="foot">
  <span data-en="SkiCoach · Season preview">SkiCoach · 雪季版预览</span>
  <a id="manual" href="manual.html" target="_blank" rel="noopener"><span data-en="User manual">用户手册</span>
   <svg class="sc-icon" aria-hidden="true" viewBox="0 0 24 24"><path d="m5 19 14-14M5 5h14v14"/></svg></a>
 </footer>
</main>
<dialog id="transferDialog" aria-labelledby="transferTitle">
 <header><h2 id="transferTitle" data-en="Backup &amp; restore">备份与恢复</h2>
  <button class="plain" id="transferClose" data-en="Close" autofocus>关闭</button></header>
 <div id="fileOutcome" role="status" aria-live="polite"></div>
 <p id="transferIssue" hidden data-en="Some local records could not be read. Check your training folder first.">本机有记录无法读取，请先检查训练文件夹。</p>
 <div id="transferOptions">
  <section id="backupOptions">
   <h3 id="transferCount"></h3>
   <p data-en="Keep your saved runs, practice notes and silent video replays together in a ZIP. Keep your phone originals separately.">把已保存的滑行、练习和无声回放放在一个 ZIP 文件里。手机原片请单独保留。</p>
   <button class="action" id="makeBackup" data-en="Back up runs and replays">备份记录和回放</button>
   <button class="plain" id="backupSeason" data-en="Export log only · JSON without video">仅导出记录 · JSON 不含视频</button>
  </section>
  <section>
   <h3 data-en="Check a backup or move computers">核对备份或换电脑</h3>
   <p data-en="Choose a SkiCoach ZIP to preview the dates and runs. You decide whether to add them. Existing runs stay as they are.">先选一份 SkiCoach 的 ZIP，核对日期和趟数，再决定是否恢复。本机已有记录会保留。</p>
   <button id="checkBackup" data-en="Choose a backup ZIP">选择 ZIP 备份</button>
   <input type="file" id="restoreFile" accept=".zip,application/zip" hidden>
  </section>
 </div>
 <section id="restorePreview" hidden>
   <p id="backupDates"></p><h3 tabindex="-1" id="restoreTitle"></h3>
   <p id="backupKept"></p>
   <button class="action" id="addRuns"></button><button class="plain" id="discardBackup"></button>
 </section>
 <section id="restoreComplete" hidden>
  <h3 tabindex="-1" id="restoredCount"></h3>
  <p data-en="Open any saved run to check the video, timing and practice.">打开保存的滑行，就能核对视频、用时和当时的练习。</p>
  <button class="action" id="seeRestored" data-en="View my season">查看我的雪季</button>
 </section>
</dialog>
<script>
const $=id=>document.getElementById(id), v=$('vid')
let file=null, demo=null, point=null, en=new URLSearchParams(location.hash.slice(1)).get('lang')==='en', busy=false, result='', lastMessage=null
let proposed=[[],[]], referencePoint=null, task=null
const excerpts=[null,null]
const tr=(a,b)=>en?b:a
const text=(id,s)=>$(id).textContent=s
function notify(a='',b='',topic='',near=''){
 lastMessage=[a,b,topic,near]
 // Keep the remedy next to the choice that needs attention.
 const anchor=busy||result||!file?$('bar'):near?$(near).closest('label')||$(near):
  topic==='compare'&&!demo?$('addRef'):$('fileLine')
 if(anchor.nextElementSibling!==$('notice'))anchor.after($('notice'))
 $('notice').hidden=!a
 text('status',tr(a,b))
 $('status').classList.toggle('error',!!topic)
 $('fixHint').hidden=!topic
 if(topic)$('fixHint').dataset.guide=topic
}
function tabs(history){
 $('analysis').hidden=history
 $('library').hidden=!history
 $('tabStart').setAttribute('aria-current',history?'false':'page')
 $('tabHistory').setAttribute('aria-current',history?'page':'false')
 if(history)showLibrary(true)
 window.scrollTo(0,0)
}
function person(){
 const touch=matchMedia('(pointer:coarse)').matches
 $('clear').hidden=!point
 text('personTitle',point?tr('已点选要跟踪的人','Skier selected'):tr('自动跟踪滑雪者','Automatic skier tracking'))
 text('personTip',point?tr('已记住 '+point[0].toFixed(2)+' 秒处的点选。想换人，直接点另一位。','Saved at '+point[0].toFixed(2)+' s. Click another skier to change.'):
  tr('画面只有你时，直接开始。多人同框时，拖到清晰画面，点自己的外套。','One skier? Start now. Several people? Drag to a clear frame and select your jacket.')+(touch?'':tr('鼠标悬停可放大。',' Hover to zoom.')))
}
function rangeLabel(i){
 const range=excerpts[i]
 if(!range)return i?tr('只分析示范片的一段','Use part of the demo'):tr('只分析一段','Choose part of the video')
 const [a,b]=range.map(f=>(f/30).toFixed(2))
 return (i?tr('示范片 ','Demo '):tr('已选 ','Selected '))+a+'–'+b+tr(' 秒 · 修改',' s · Edit')
}
// Select inside the same 30 Hz interval as the decoder. An exact boundary
// can still show the previous picture in a browser. Keep labels, picks and
// marks on the original integer frame, independent of the seek position.
function previewSeek(media,frame){
 media.currentTime=Math.min(media.duration,(Math.max(0,Math.round(frame))+.45)/30)
}
function previewFrame(media){
 return Math.round(media.currentTime*30)
}
function sourceSlider(){
 const [start,end]=excerpts[0]||[0,Math.round(v.duration*30)]
 if(!Number.isFinite(end)||end<=start)return
 $('slide').step=String(1/(end-start))
 const i=previewFrame(v)
 $('slide').value=(i-start)/(end-start)
 $('time').value=(i/30).toFixed(2)+tr(' 秒',' s')
 $('slide').setAttribute('aria-valuetext',$('time').value)
}
function manualNote(){
 const list=['A','B'].flatMap(k=>{
  const lines=$('edit'+k).value.trim()
  return lines?[tr(k==='A'?'我的视频':'示范片',k==='A'?'My run':'Demo')+' · '+lines.split(/\r?\n/).filter(r=>r.trim()).length+tr(' 个手动弯',' marked turns')]:[]
 })
 text('manualNote',list.join(' / '))
}
for(const field of ['editA','editB'])$(field).oninput=()=>{
 if(lastMessage?.[3]===field)notify()
 manualNote()
}
function render(){
 $('intro').hidden=!!file||busy||!!result
 $('resumeTitle').hidden=!!file||(!busy&&!result)
 text('resumeTitle',busy?tr('继续查看分析进度','Analysis in progress'):tr('报告已生成','Your report is ready'))
 text('rerun',file?tr('调整设置，重新分析','Change settings and analyze again'):tr('再选一段视频','Choose another video'))
 $('selected').hidden=$('chosen').hidden=!file
 document.querySelector('.sc-poster').style.display=file?'none':''
 $('report').hidden=$('rerun').hidden=!result
 $('refLine').hidden=$('demoEdits').hidden=!demo
 $('addRef').hidden=!!demo
 $('pickRef').hidden=$('editDemo').hidden=$('trimDemo').hidden=!demo
 text('trimLabel',rangeLabel(0))
 text('trimDemo',rangeLabel(1))
 $('trimRun').classList.toggle('chosen',!!excerpts[0])
 if(demo)text('pickRef',referencePoint?tr('示范片已选人 · 重新查看','Demo skier selected · Review'):tr('查看示范片并选人（可选）','Preview and select demo skier (optional)'))
 manualNote()
 $('go').hidden=busy||!!result
 $('go').disabled=!file||busy
 $('reset').hidden=$('scrub').hidden=busy
 $('bar').hidden=$('stopRun').hidden=!busy
 $('stopRun').disabled=!!task?.stopping
 $('refName').textContent=demo?tr('示范 · ','Demo · ')+demo.name:''
 $('manual').href=en?'manual-en.html':'manual.html'
 $('trySample').href='sample.html'+(en?'#lang=en':'')
 if(result)$('report').href=result+(en?'#lang=en':'')
 for(const k of ['slide','reset','clear','addRef','removeRef','editA','editB','editRun','editDemo','pickRef','ref','clip','trimRun','trimDemo'])$(k).disabled=busy
 $('slide').setAttribute('aria-label',tr('拖动选择人物所在画面','Find a frame to select your skier'))
 $('bar').setAttribute('aria-label',tr('分析进度','Analysis progress'))
 $('tabStart').textContent=busy?tr('分析中','Analyzing'):result?tr('查看报告','View report'):tr('分析视频','Analyze video')
 if(file){
  text('chosenTitle',busy?tr('正在分析滑行','Analyzing your run'):result?tr('报告已生成','Your report is ready'):demo?tr('对照两段滑行','Compare two runs'):tr('准备分析','Ready to analyze'))
  text('name',file.name)
  text('details',(file.size/1024**2).toFixed(1)+' MB'+(v.duration&&isFinite(v.duration)?'  ·  '+v.duration.toFixed(1)+tr(' 秒',' s'):''))
  $('selection').hidden=$('options').hidden=!!result||busy
  person()
  sourceSlider()
 }
 if(lastMessage)notify(...lastMessage)
}
function language(){
 document.documentElement.lang=tr('zh-CN','en')
 document.title=tr('SkiCoach · 分析滑雪视频','SkiCoach · Analyze ski video')
 document.querySelectorAll('[data-en]').forEach(el=>{
  el.dataset.zh??=el.textContent
  el.textContent=tr(el.dataset.zh,el.dataset.en)
 })
 text('lang',tr('English','简体中文'))
 render()
 if(!$('library').hidden)showLibrary()
 else library.receiptList()
}
$('lang').onclick=()=>{en=!en;language()}
$('tabStart').onclick=()=>tabs(false)
$('tabHistory').onclick=()=>tabs(true)
$('another').onclick=()=>{tabs(false);if(!busy)$('clip').click()}
function clearPoint(){
 point=null
 $('dot').hidden=true
 person()
}
function clearDemo(){
 demo=null;referencePoint=null;proposed[1]=[];excerpts[1]=null
 $('ref').value=$('editB').value=''
}
function allowed(f){return f&&/\.(mov|mp4|m4v)$/i.test(f.name)&&f.size>0&&f.size<=1024**3}
function choose(f){
 if(!f||busy)return
 if(!allowed(f)){
  notify('请选择不超过 1 GB 的 MP4、MOV 或 M4V 视频。','Choose an MP4, MOV or M4V up to 1 GB.','import')
  return
 }
 if(v.src)URL.revokeObjectURL(v.src)
 file=f;result='';clearPoint();clearDemo()
 proposed[0]=[];excerpts[0]=null
 $('editA').value='';$('typed').open=$('corrections').open=false
 $('time').value='—'
 notify()
 v.onloadedmetadata=()=>{
  if(Number.isFinite(v.duration))previewSeek(v,Math.floor(v.duration*15))
  $('slide').value=.5
  render()
 }
 v.onerror=()=>{if(!busy&&!result)notify('浏览器无法预览这个文件。可以先尝试自动分析。','No preview for this file. You can still try automatic analysis.','import')}
 v.src=URL.createObjectURL(f)
 render()
 $('chosenTitle').focus({preventScroll:true})
}
$('chooseFile').onclick=$('reset').onclick=()=>$('clip').click()
$('rerun').onclick=()=>{
 if(!file)return $('clip').click()
 result='';notify();render();$('go').focus()
}
$('clip').onchange=e=>{choose(e.target.files[0]);e.target.value=''}
document.ondragover=e=>{e.preventDefault();if(!busy)$('start').classList.add('over')}
document.ondragleave=e=>{if(!e.relatedTarget)$('start').classList.remove('over')}
document.ondrop=e=>{
 e.preventDefault();$('start').classList.remove('over')
 if(!busy&&!document.querySelector('dialog[open]')&&e.dataTransfer.files.length){tabs(false);choose(e.dataTransfer.files[0])}
}
$('slide').oninput=e=>{
 if(!v.duration||!isFinite(v.duration))return
 const [start,end]=excerpts[0]||[0,Math.round(v.duration*30)]
 previewSeek(v,Math.min(end-1,start+Math.round((end-start)*e.target.value)))
}
v.ontimeupdate=()=>{sourceSlider();mark()}
<!--paused-frame-->
const chosenStill=pausedFrame(v,at=>window.skiCoachStill?.(file,at))
function picture(v){
 const rect=v.getBoundingClientRect()
 const z=Math.min(rect.width/v.videoWidth,rect.height/v.videoHeight)
 const w=v.videoWidth*z,h=v.videoHeight*z
 return {rect,w,h,left:(rect.width-w)/2,top:(rect.height-h)/2}
}
function drawPick(video,dot,pick){
 dot.hidden=!pick||!video.videoWidth||previewFrame(video)!==Math.round(pick[0]*30)
 if(dot.hidden)return
 const {w,h,left,top}=picture(video)
 dot.style.left=left+pick[1]*w+'px'
 dot.style.top=top+pick[2]*h+'px'
}
function magnifier(video,allowed,still){
 const lens=document.createElement('canvas'), size=360
 lens.width=lens.height=size;lens.hidden=true;lens.className='pick-lens'
 lens.setAttribute('aria-hidden','true')
 video.parentElement.append(lens)
 const brush=lens.getContext('2d')
 if(!brush)return
 const hide=()=>{lens.hidden=true}
 for(const ev of ['pointerleave','pointerdown','play','seeking','emptied'])video.addEventListener(ev,hide)
 video.addEventListener('pointermove',e=>{
  if(e.pointerType!=='mouse'||!video.paused||!allowed()||video.readyState<2||video.seeking)return hide()
  const pick=pickAt(video,e)
  if(!pick)return hide()
  lens.hidden=false
  const {rect,w}=picture(video)
  const shown=still&&!still.hidden?still:video
  const width=shown===video?video.videoWidth:shown.width
  const height=shown===video?video.videoHeight:shown.height
  const span=lens.clientWidth*width/(4*w)
  const right=e.clientX<rect.x+rect.width/2
  lens.style.left=right?'auto':'10px'
  lens.style.right=right?'10px':'auto'
  brush.fillStyle='#0b282e'
  brush.fillRect(0,0,size,size)
  brush.drawImage(shown,pick[1]*width-span/2,pick[2]*height-span/2,span,span,0,0,size,size)
  brush.beginPath()
  brush.arc(size/2,size/2,13,0,Math.PI*2)
  brush.lineWidth=6;brush.strokeStyle='white';brush.stroke()
  brush.lineWidth=3;brush.strokeStyle='#c13812';brush.stroke()
 })
}
magnifier(v,()=>!busy&&!result,chosenStill)
function mark(){drawPick(v,$('dot'),point)}
function pickAt(video,e){
 const {rect,w,h,left,top}=picture(video)
 const x=(e.clientX-rect.x-left)/w,y=(e.clientY-rect.y-top)/h
 return x<0||y<0||x>1||y>1?null:[previewFrame(video)/30,x,y]
}
v.onclick=e=>{
 if(busy||result||!v.videoWidth||v.seeking)return
 const pick=pickAt(v,e)
 if(!pick)return notify('请点画面里的滑雪者躯干。','Click the skier’s torso inside the picture.','import')
 point=pick
 notify();mark();person()
}
new ResizeObserver(mark).observe($('preview'))
$('clear').onclick=()=>{clearPoint();notify()}
$('addRef').onclick=()=>$('ref').click()
$('ref').onchange=e=>{
 const f=e.target.files[0]
 if(!f||busy)return
 if(!allowed(f))return notify('示范片需要是 1 GB 以内的 MP4、MOV 或 M4V。','Choose a demo up to 1 GB.','compare')
 if(f.size===file.size&&f.lastModified===file.lastModified&&f.name===file.name){
  $('ref').value=''
  return notify('这与个人片是同一个文件。请选择另一段示范片。','Choose a different file for the demonstration.','compare')
 }
 referencePoint=null;proposed[1]=[];excerpts[1]=null;demo=f;$('editB').value='';notify();render()
}
$('removeRef').onclick=()=>{clearDemo();notify();render()}
function edits(){
 const turns=['editA','editB'].map(k=>$(k).value.trim().replaceAll('，',' ').replaceAll(',',' '))
 for(const [i,src] of turns.entries()){
  let end=0
  const lines=src.split(/\r?\n/)
  for(const [j,row] of lines.entries()){
   if(!row.trim())continue
   const parts=row.trim().split(/\s+/).map(Number)
   if(src.length>3000||!/^[0-9. \t]+$/.test(row)||parts.length!==2||parts.some(x=>!Number.isFinite(x))||parts[0]<end||parts[1]-parts[0]<1-1e-9||
     (!i&&Number.isFinite(v.duration)&&parts[1]>v.duration+.02)){
    const clip=i?'B':'A'
    $('typed').open=$('corrections').open=true
    $('edit'+clip).focus()
    notify(clip+' 第 '+(j+1)+' 行，请检查起止秒数。每弯至少一秒，按顺序填写且不能重叠或超出片长。',
      clip+', line '+(j+1)+'. Use ordered start and end times within the clip. At least one second per turn, no overlaps.','edit','edit'+clip)
    $('notice').scrollIntoView({block:'nearest'})
    return null
   }
   const range=excerpts[i]
   if(range&&(Math.round(parts[0]*30)<range[0]||Math.round(parts[1]*30)>range[1])){
    const clip=i?'B':'A'
    notify(clip+' 第 '+(j+1)+' 行超出选段。修改选段或转弯时间。',clip+', line '+(j+1)+' falls outside the selection. Adjust the section or its turn times.','excerpt',i?'trimDemo':'trimRun')
    $(i?'trimDemo':'trimRun').focus()
    return null
   }
   end=parts[1]
  }
 }
 return turns
}
function progress(n){
 const suffix=' · '+n+'%'
 const msg=task?.paired?
  n>=96?['生成对照报告','Building comparison']:n>=50?['跟踪示范滑行','Tracking demo']:['跟踪你的滑行','Tracking your run']:
  n<10?['整理视频','Preparing video']:n<20?['寻找滑雪者','Finding skier']:n<92?['逐帧查看你的动作','Analyzing your movements']:['生成复盘报告','Building report']
 $('bar').value=n
 notify(msg[0]+suffix,msg[1]+suffix)
}
function failure(message){
 const detail=String(message||'')
 const b=detail.startsWith('B: '), paired=b||detail.startsWith('A: ')
 const who=paired?(b?'示范片':'我的视频')+' · ':''
 const which=paired?(b?'Demo':'My run')+' · ':''
 if(/held picture/i.test(detail))return notify(who+'点选处的画面几乎不动。请拖到动作连续的地方，再点一次外套。',which+'The picture barely changes here. Move to a section with continuous motion and select the jacket again.','import')
 if(/excerpt/i.test(detail))return notify(who+'请重新选择视频范围。选人和手动转弯时间都要在这段内。',which+'Select a new section that includes your skier pick and marked turns.','excerpt')
 if(/different clips/i.test(detail))return notify('两段视频相同，请重新选择示范片。','Choose a different clip for the demo.','compare')
 if(/interval|boundar|time exceeds|起止|区间/i.test(detail)){
  const numbers=detail.match(/lines? ([\d, ]+)/i)?.[1]
  const at=numbers?'第 '+numbers+' 弯':'这组转弯'
  const target=numbers?'turns '+numbers:'the marked turns'
  return notify(who+at+'的时间或画面不够清楚。打开「调整转弯时间」，修改或移除后再分析。',which+'Review '+target+'. Check times and missing frames under Edit turn times, or remove the affected turns.','edit')
 }
 if(/skier|pose|crop|torso|主体|人物|全身/i.test(detail)){
  const action=b?'请在示范片下方重新选人，选择更清晰的画面。':'请拖到清晰画面，点一下躯干，或换用更近的录像。'
  const step=b?'Preview the demo and select its skier in a clear frame.':'Click the torso in a clear frame or use a closer clip.'
  return notify(who+'未能连续看清同一个人。'+action,which+'Could not follow one skier. '+step,'import')
 }
 if(/turn|arc|转弯|整弯/i.test(detail))return notify(who+'清晰的完整弯不足。换用连续转弯片段，或先移除示范片看单片。',which+'Too few complete turns. Try a continuous run or remove the demo to review one video.','missing')
 if(detail==='409')return notify('另一段视频正在分析中，请等它完成后再试。','Another analysis is running. Try again once it finishes.','repair')
 if(/fetch|network|server/i.test(detail))return notify('无法连接本机分析器。请保持 SkiCoach 打开，必要时重启后重新选片。','Local connection lost. Keep SkiCoach open or restart it and select the clip again.','repair')
 notify('分析未完成。请检查视频能否播放，以及本机是否有可用空间。','Analysis incomplete. Check the video and available disk space.','repair')
}
// This tab remembers only an opaque job ID and whether it has two clips.
// Refreshing never resends footage, stores a path or revives another tab's edits.
const jobKey='ski-progress:'+location.pathname
function rememberJob(value){
 try{
  if(value)sessionStorage.setItem(jobKey,JSON.stringify({id:value.id,paired:value.paired}))
  else sessionStorage.removeItem(jobKey)
 }catch{}
}
async function stopAnalysis(run){
 if(!run||run.sent||run!==task)return
 run.stopping=true
 $('stopRun').disabled=true
 if(!run.id){
  notify('本机正在读取文件，读完就停止。','Finishing the local file transfer, then stopping.')
  return
 }
 run.sent=true
 notify('正在停止分析…','Stopping analysis…')
 try{
  const reply=await fetch('cancel/'+run.id,{method:'POST'})
  if(!reply.ok)throw Error('server')
  const {stopping}=await reply.json()
  if(run!==task)return
  if(!stopping)notify('报告已完成，正在保存。','Analysis finished. Saving the report.')
 }catch{
  if(run!==task)return
  run.sent=run.stopping=false
  $('stopRun').disabled=false
  notify('没有收到停止确认。请重试。','No confirmation. Try stopping again.')
 }finally{run.wake?.()}
}
$('stopRun').onclick=()=>stopAnalysis(task)
async function follow(run){
 let retries=0
 while(true){
  let s
  try{
   const check=await fetch('status/'+run.id,{cache:'no-store'})
   if(check.status===404){rememberJob(null);throw Error('gone')}
   if(!check.ok)throw Error('server')
   s=await check.json()
   retries=0
  }catch(error){
   if(error.message==='gone'||++retries>4)throw Error('server')
   notify('正在重新连接本机分析器…','Reconnecting to the local analyzer…')
   await new Promise(done=>setTimeout(done,900))
   continue
  }
  if(s.progress<0||s.progress===100){
   rememberJob(null)
   if(s.cancelled){
    if(file)notify('已停止。当前选择已保留，可调整后再分析或换视频。','Stopped. Your choices are still here. Adjust them or change video.')
    else notify('已停止，未生成报告。请重新选择视频。','Stopped without creating a report. Choose a video to start again.')
    return
   }
   if(s.progress<0)throw Error(s.error)
    if(file)proposed=s.ranges||[[],[]]
    result=s.name
    if(s.indexed===false)
     notify('报告已生成。请现在打开并保存，关闭后可在训练文件夹中找到 HTML。','Open the report and save it now. After closing, look for its HTML file in the training folder.')
    else if(window.webkit?.messageHandlers?.language)
     notify('已保存在训练文件夹。要找回文件，用菜单「文件」中的「打开训练文件夹」。','Saved in your training folder. Choose File → Show training folder to find it.')
    else notify('已保存在 02_Video_Analysis/Auto。','Saved in 02_Video_Analysis/Auto.')
   return
  }
  if(!run.stopping)progress(s.progress)
  await new Promise(done=>{
   const timer=setTimeout(done,run.stopping?180:850)
   run.wake=()=>{clearTimeout(timer);done()}
  })
  run.wake=null
 }
}
function finishRun(){
 busy=false;task=null
 render()
 if(!$('analysis').hidden){
  $(result?'report':file?'go':'chooseFile').focus({preventScroll:true})
  if(innerWidth<760)$(result?'tools':file?'chosenTitle':'intro').scrollIntoView({block:'nearest'})
 }
}
$('go').onclick=async()=>{
 if(!file||busy)return
 const turns=edits()
 if(!turns)return
 const run=task={paired:!!demo}
 busy=true;result='';render();progress(0)
 $('stopRun').focus({preventScroll:true})
 if(innerWidth<760)$('tools').scrollIntoView({block:'nearest'})
 try{
  const response=await fetch('run',{method:'POST',body:demo?new Blob([file,demo]):file,
   headers:{'X-Source-Bytes':String(file.size),'Content-Type':'application/octet-stream',
            'X-Analysis-Ranges':JSON.stringify(excerpts),'X-Point':JSON.stringify(point),'X-Reference-Point':JSON.stringify(referencePoint),'X-Turns':JSON.stringify(turns)}})
  if(!response.ok)throw Error(String(response.status))
  const {job}=await response.json()
  run.id=job
  rememberJob(run)
  if(run.stopping)stopAnalysis(run)
  await follow(run)
 }catch(error){failure(error.message)}
 finally{finishRun()}
}
async function recoverAnalysis(){
 let saved
 try{saved=JSON.parse(sessionStorage.getItem(jobKey))}catch{return}
 if(!saved||!/^[0-9a-f]{24}$/.test(saved.id))return
 task={id:saved.id,paired:!!saved.paired}
 busy=true;render();progress(0)
 try{await follow(task)}
 catch(error){failure(error.message)}
 finally{finishRun()}
}
function label(day){
 const labels={
  gentle:['缓坡','Gentle'],moderate:['中坡','Moderate'],steep:['陡坡','Steep'],
  medium:['中弯','Medium turns'],short:['小弯','Short turns'],long:['大弯','Long turns'],
  toward:['正面迎来','Toward'],away:['背向滑远','Away'],side:['侧面','Side'],tracking:['跟拍','Following'],
  groomed:['压雪','Groomed'],firm:['硬雪','Firm'],soft:['软雪','Soft'],mixed:['混合雪','Mixed snow']
 }
 return [day.pitch,day.snow,day.task,day.view].map(key=>labels[key]?.[+en]).filter(Boolean).join(' · ')||tr('拍摄条件未记录','Conditions not recorded')
}
<!--library-->
library.fetchReceipts()
language()
recoverAnalysis()
</script>
<!--editor-->
<!--guide-->
</body></html>
