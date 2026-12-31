<style>
*{box-sizing:border-box}
body{font:400 16px/1.62 var(--font);margin:0;background:var(--paper);color:var(--ink);-webkit-font-smoothing:antialiased;font-variant-numeric:tabular-nums}
main{max-width:1440px;margin:auto;padding:clamp(18px,3vw,36px) var(--gut) 10px}
button,input,select,textarea{font:inherit;color:inherit;margin:0}
button,a,summary{cursor:pointer}
button{border:0;background:none;padding:0}
a{text-underline-offset:4px;color:var(--pine)}
h1,h2,h3,p,ol{margin:0;padding:0}
main h1{font-size:clamp(26px,3vw,40px);line-height:1.23;letter-spacing:-.035em;text-wrap:balance}
main h2{font-size:20px;line-height:1.4;letter-spacing:-.018em}
main h3{font-size:16px;line-height:1.55}
main p{margin-top:10px}
main small,.muted,.helper{display:block;color:var(--muted);font-size:14px;line-height:1.58}
main small:empty,main p:empty,.controls:empty{display:none}
main .helper{margin-top:6px}
main .eyebrow{font-size:14px;font-weight:680;line-height:1.4;color:var(--hot)}
main .rule{width:100%;height:1px;background:var(--rule);margin:20px 0}
.row,.line,.controls,.articleHeader{display:flex;gap:8px;align-items:center;flex-wrap:wrap}
.row,.articleHeader{justify-content:space-between}
button:disabled{cursor:default}
.controls button,button.action,button.link,.slow button,#fromStart,#backEvidence{
 font-size:14px;min-height:42px;line-height:1.4;font-weight:600;padding:9px 13px;
 color:var(--ink);background:var(--light);border-radius:6px;display:inline-flex;justify-content:center;align-items:center;gap:7px
}
.controls button:enabled:hover{background:#d8e8e6}
button.link,.controls button.link{color:var(--pine);padding:7px 3px;background:none}
button.link:hover,.controls button.link:enabled:hover{color:var(--hot);text-decoration:underline;text-underline-offset:4px;background:none}
button.action,.controls button.action{background:var(--hot);color:white;font-size:15px;min-height:45px;padding:11px 18px}
button.action:enabled:hover,.controls button.action:enabled:hover{background:var(--hot-hover)}
.controls button:disabled,button.action:disabled,button.link:disabled{background:#e3eaeb;color:#627579;text-decoration:none}
.grid{display:grid;grid-template-columns:minmax(0,1.34fr) minmax(365px,1fr);gap:clamp(18px,2.2vw,34px);align-items:start}
.left{position:sticky;top:14px;min-width:0}
.player{background:var(--deep);color:white;border-radius:11px;overflow:hidden;font-variant-numeric:tabular-nums}
#screen{position:relative;background:#091f25}
#v{position:absolute;inset:auto auto auto -1px;width:1px;height:1px;opacity:0;pointer-events:none}
#stage,#curve{display:block;width:100%;height:clamp(290px,57vh,680px);cursor:pointer}
#curve{height:60px;border-radius:4px;background:#15363d}
#transport{padding:0 18px 15px}
#playPosition{display:flex;gap:10px;align-items:center}
#seek{min-width:0;width:100%;height:36px;display:block;accent-color:var(--marker);cursor:pointer;margin:1px 0}
#transport .controls{gap:8px}
#transport button,#transport select{color:#e8f2f1;background:#204148;min-height:41px;font-size:14px;font-weight:580;border-radius:6px}
#transport #play{background:#f4fbf9;color:#0d3437;font-weight:700}
#transport button.active{background:#bce9e2;color:#103a3b}
#transport button:not(.active):hover{background:#345861}
#transport button.active:hover{background:#ddf5f0}
#transport #play:hover{background:#d4f1ef}
#transport button:disabled{opacity:.55;cursor:default}
#transport select{border:1px solid #48676c;padding:6px 9px;cursor:pointer}
.playRow{flex-wrap:nowrap}
.playRow label{margin-left:auto;display:flex;align-items:center;gap:8px;font-size:13px;color:#dae5e3}
#time{margin-left:auto;font:500 13px/1.4 var(--digits);font-variant-numeric:tabular-nums;white-space:nowrap}
.slow{display:flex;align-items:center;gap:1px}
#transport .slow button:first-child{border-radius:6px 0 0 6px}
#transport .slow button:last-child{border-radius:0 6px 6px 0}
#layerLabel{display:none}
#transport .layers button:not(.hint)::before{content:"";width:14px;height:14px;display:grid;place-items:center;border:1.5px solid #a1bbbd;border-radius:3px;flex-shrink:0}
#transport .layers button.active::before{content:"✓";color:white;background:#0e5856;border-color:#0e5856;font-size:12px;line-height:1;font-weight:750}
.layers{margin:13px 0 12px;padding-top:13px;border-top:1px solid #355259}
#transport .hint{margin-left:auto;color:#e2efed;background:transparent;padding:7px 2px;font-size:13px}
#transport .hint:hover{text-decoration:underline;background:transparent}
.player small{color:#d9e9e8;font-size:13px;line-height:1.6}
#chartWrap .row{margin-bottom:6px}
#lean{font:600 14px/1.4 var(--digits)}
#fromStart{position:absolute;right:12px;top:12px;min-height:38px;background:#0b2b31ed;color:white;padding:7px 11px;font-size:13px}
#fromStart:hover{background:#0a464b}
#returnControls{padding:0 18px 16px}
#backEvidence{width:100%;background:var(--ice);color:var(--ink)}
#playerMessage:not(:empty){font-size:15px;color:var(--pine);padding:12px 2px}
.readings,.stack{min-width:0;display:grid;grid-template-columns:minmax(0,1fr);align-items:start;gap:17px}
.panel,#nextRun,#gapReview{border:1px solid var(--rule);border-radius:10px;background:white;padding:clamp(17px,2vw,27px)}
#nextRun{background:#e3efed;border-color:#cedeDC}
#gapReview{background:#fff9f3;border-color:#e7d6bf}
#gapReview h2{font-size:23px;margin-top:7px}
#gapReview p{margin-bottom:16px}
#gapReview small{margin-top:11px}
#limitedEvidence{margin-top:16px;padding-top:14px;border-top:1px solid #b7d2ce}
#limitedEvidence strong{color:#704010;font-size:16px}
#limitedEvidence p{margin-top:5px;font-size:15px}
#limitedEvidence button{margin-right:12px}
#gapChoices{border-top:1px solid #e9dccb;margin-top:16px;padding-top:15px}
#nextRun h1{font-size:clamp(22px,2vw,28px);margin-top:11px}
#nextRun .eyebrow{color:var(--pine)}
#nextInstruction{margin-top:10px;color:#24474c;line-height:1.61}
#examples:not(:empty){margin-top:12px}
#examples button{color:var(--pine);border:1px solid #bed8d3;background:#f5fbfa;padding:7px 10px;font-size:14px;min-height:39px}
#examples button:hover{background:var(--sheet)}
#criterion{margin-top:9px}
.nextButtons{margin-top:16px;gap:8px 19px}
#nextRun #reviewQuality{font-size:15px}
#turnList h2{margin:0}
#turns{margin:13px -6px 8px}
.turn{width:100%;display:grid;align-items:center;grid-template-columns:62px minmax(40px,1fr) 69px minmax(76px,auto);gap:10px;border-radius:6px;min-height:50px;padding:6px 9px;text-align:left;font-size:14px;border:2px solid transparent}
.turn b,.turn i{font:600 14px/1.4 var(--font);font-variant-numeric:tabular-nums}
.turn .duration{text-align:right;font:500 14px/1.4 var(--digits)}
.turn em{font:500 13px/1.4 var(--font);text-align:right;color:var(--muted)}
.turn .bar{height:7px;background:var(--pine);border-radius:2px}
.turn:hover{background:var(--paper)}
.turn.active{background:#e9f3f2;color:var(--ink);border-color:var(--pine)}
.turn.incomplete .bar{background:#b8c9cb}
.turn.pending .bar{background:#d6632c}
.turn.pending em,.warn{color:#9c370d}
#edge{margin-top:8px}
#windowCheck,#detailsNow,#editWindows,#days details{border-top:1px solid var(--rule);margin-top:16px}
main summary{list-style:none;font-size:16px;display:flex;align-items:center;justify-content:space-between;gap:14px;min-height:45px;padding-block:12px;font-weight:620;line-height:1.5;cursor:pointer;color:var(--ink)}
main summary::-webkit-details-marker{display:none}
main summary:after{content:"";flex:0 0 auto;width:8px;height:8px;margin:0 4px 4px 0;border-bottom:2px solid currentColor;border-right:2px solid currentColor;transform:rotate(45deg)}
main details[open]>summary:after{transform:rotate(225deg);margin:4px 4px 0 0}
main summary:hover{color:var(--pine)}
main details.panel{padding-block:8px}
main details.panel[open]{padding-bottom:22px}
main #editWindows{margin-bottom:0}
#windowCheck,#windowChecks>div{scroll-margin-top:12px}
#windowChecks>div{padding:15px 0;border-top:1px solid var(--rule);margin-top:12px}
#windowChecks b{display:block;margin-bottom:5px}
#windowChecks .controls{margin:11px 0 5px}
#windowChecks button{min-height:39px;font-size:14px;padding:8px 10px}
#bounds{display:block;color:var(--ink);font:14px/1.6 var(--digits);width:100%;padding:12px;border:1px solid #a9bfc3;border-radius:4px}
.check{display:flex;align-items:flex-start;gap:10px;font-weight:500;font-size:15px;cursor:pointer;line-height:1.6;padding-block:10px}
.check input{margin-top:2px;width:20px;height:20px;accent-color:var(--pine);flex-shrink:0}
#doneReview{width:100%}
#current{font-size:18px}
#phase{margin-top:13px;padding:13px;background:var(--paper);font-size:15px;border-left:3px solid var(--pine)}
#phase b{display:block;margin-bottom:4px}
#autoMeasures h3{margin-top:15px}
.metrics{display:grid;grid-template-columns:repeat(auto-fit,minmax(105px,1fr));gap:13px;margin:10px 0}
.metrics>div{min-width:0}
.metrics b{display:block;font:650 17px/1.45 var(--font);margin-top:2px}
#measureCue,#runOverview p{font-size:15px;margin-bottom:12px}
.workspace{max-width:1180px;margin:auto}
.articleHeader{margin-bottom:24px;align-items:center}
.columns{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);align-items:start;gap:22px}
.importLine{margin:13px 0 5px}
#bookStatus:not(:empty){margin:8px 0 10px}
#sessionFields{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px 14px;margin:20px 0 16px}
.dateEntry{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:5px 12px;align-items:center;margin:13px 0 10px}
.dateEntry label{grid-column:1/-1;font-size:14px;font-weight:610}
#useToday{min-height:44px;color:var(--pine);font-weight:640;font-size:15px;text-decoration:underline;text-underline-offset:4px}
#useLastBox button{text-decoration:underline;text-underline-offset:4px}
#retestBox,#previousAdvice,#practiceChoice,#followDrill{grid-column:1/-1;min-width:0}
#retestBox{padding:13px 14px;background:#edf4f3;border-radius:8px}
#retestBox label,#retestBox small{display:block}
#retestBox label{margin-bottom:5px}
#retestBox small{margin-top:6px}
#followDrill{justify-self:start;text-align:left}
#previousAdvice{display:flex;flex-wrap:wrap;align-items:baseline;gap:8px 16px;font-size:15px}
#previousAdvice a,#thirdVideo{color:var(--pine);font-weight:650;text-underline-offset:3px}
#archiveChoice{margin:8px 0 0}
#quickCheck{margin:14px 0 4px}
#useLastBox{background:var(--paper);border-left:3px solid #80b2aa;padding:6px 14px 12px;margin:14px 0}
#useLastBox small{margin:0}
#repeatEvidence{margin-top:14px;border-block:1px solid var(--rule)}
.matchTimes{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:4px;margin:12px 0 10px}
.matchTimes button{min-height:44px;padding:6px;font-variant-numeric:tabular-nums}
.matchTimes [aria-pressed=true]{background:var(--ink);color:white}
.matchPictures{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px;margin-bottom:14px}
.matchPictures button,.matchPictures a{display:grid;gap:8px;align-content:start;padding:0 0 8px;font-size:14px;line-height:1.45;border-radius:9px;background:#eff5f5;color:#125451;font-weight:600;text-align:center;border:1px solid var(--rule);overflow:hidden}
.matchPictures img{height:clamp(112px,27vw,196px);width:100%;object-fit:contain;background:#102b34}
.matchPictures span{display:block;overflow-wrap:anywhere;padding:0 6px;text-decoration:underline;text-underline-offset:3px}
#thirdDay{margin:6px 0 12px;border-left:3px solid var(--rule);padding-left:13px}
#thirdDay summary{font-size:15px;color:var(--pine);font-weight:650;min-height:44px;line-height:1.5;padding-block:10px}
#thirdDay p{font-size:14px;color:var(--muted);margin-block:0 6px}
#thirdVideo{display:inline-block;min-height:40px;padding-block:8px}
#dayChart{border-top:1px solid var(--rule);margin-top:16px;padding-top:13px}
#chartTitle{font-size:15px}
#chartRows>div{display:grid;grid-template-columns:92px minmax(5px,1fr) 77px;font-size:14px;gap:12px;align-items:center;min-height:31px;font-variant-numeric:tabular-nums}
#chartRows time{color:var(--muted)}
#chartRows output{text-align:right}
#chartRows .range{height:11px;background:var(--light);position:relative;border-radius:2px}
#chartRows .range b{position:absolute;display:block;min-width:2px;height:100%;background:#7ea6a5;border-radius:2px}
#chartRows>div:last-child .range b{background:var(--pine)}
#chartRows>div:last-child time,#chartRows>div:last-child output{font-weight:680;color:var(--ink)}
#selectionNote:empty,#sensitivity:empty{display:none}
@media(max-width:415px){
 #chartRows>div{grid-template-columns:82px minmax(5px,1fr) 59px;font-size:13px;gap:7px}
}
#sessionFields label{min-width:0;font-size:14px;font-weight:600}
#sessionFields label>span{display:block}
#runDate,#sessionFields select{width:100%;max-width:100%;min-width:0;border:1px solid #a2b8bc;border-radius:6px;background-color:white;padding:9px 10px;margin-top:5px;font-size:16px;min-height:47px;line-height:1.5;font-weight:500}
#runDate[type=date]{appearance:none}
#runDate::-webkit-date-and-time-value{text-align:left;min-height:1.4em}
#sessionResult h2{margin-top:5px;font-size:clamp(21px,2vw,26px)}
#daySummary{line-height:1.65;font-weight:540;font-size:15px}
#change{font-size:14px;color:var(--muted)}
#measureMethod p{font-size:15px;line-height:1.7}
.brief{background:#e8f3f1;border-radius:6px;margin:18px 0;padding:17px}
.brief h3{color:var(--pine)}
.brief p{margin-top:5px}
#sideBars{display:grid;gap:12px;margin-top:20px}
#sideBars:empty{display:none}
#sideBars>div{display:grid;align-items:center;grid-template-columns:100px minmax(5px,1fr) 90px;gap:8px;font-size:14px}
#sideBars b{display:block;height:10px;background:#126563;border-radius:2px}
#sideBars .barTrack{height:10px;background:#e4eeee}
#sideBars output{text-align:right;font-size:15px;font-weight:650}
#sideBars>div:last-child b{background:#438b86}
.saveLine{gap:12px;margin:9px 0}
/* Swapping primary and secondary colours can briefly make text unreadable. */
.saveLine button,.nextButtons button{transition:none}
#correctionNote{padding:11px 14px;color:var(--ink);font-size:15px;line-height:1.65;background:#fff2de;border-radius:6px;overflow-wrap:anywhere}
#undoUpdate,#openOriginal{margin-right:16px;min-height:44px}
#journalNotice:not(:empty){margin:13px 0;border-left:3px solid var(--pine);background:var(--paper);padding:10px 13px;font-size:15px}
#timeline{max-height:440px;overflow:auto}
#timeline article{border-top:1px solid var(--rule);font-size:14px;padding-block:16px;line-height:1.7}
#timeline .line{margin-bottom:4px}
#timeline time{font-weight:700}
#timeline a{display:inline-flex;color:var(--pine);background:var(--light);padding:6px 9px;margin:5px 6px 0 0;font-size:13px;border-radius:4px;text-decoration:none}
#timeline a:hover{text-decoration:underline}
.planMain h2{font-size:24px;margin:9px 0 12px}
#planTest{margin-bottom:20px}
#planText + #cardActions{margin-top:16px}
#cardActions ~ #planTest{margin-bottom:0}
#planEvidence:not(:empty){margin-top:14px}
#planWhy{margin-top:10px;font-size:15px}
#planEvidence{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px}
#planEvidence button{font:inherit;border:0;display:flex;flex-direction:column;row-gap:4px;text-align:left;padding:0;border-radius:7px;background:none;align-items:stretch;min-width:0}
#planEvidence .snapshot{aspect-ratio:1.25;display:block;position:relative;background:#e2eeec;border-radius:7px;overflow:hidden}
#planEvidence img{display:block;width:100%;height:100%;object-fit:contain;background:#19363a}
#planEvidence .snapshot::after{content:"";position:absolute;bottom:9px;left:10px;width:32px;height:32px;border-radius:50%;background:#0b282ed9}
#planEvidence .snapshot::before{content:"";position:absolute;bottom:19px;left:22px;border-style:solid;border-width:6px 0 6px 10px;border-color:transparent transparent transparent white;z-index:1}
#planEvidence b{color:var(--pine);font-weight:680;font-size:15px;margin-top:4px}
#planEvidence button:hover b{text-decoration:underline}
#planEvidence small{font-size:14px;font-variant-numeric:tabular-nums}
#planEvidenceNote{font-size:14px;margin-top:12px;line-height:1.55}
#priorHandFrame{display:inline-flex;align-items:center;background:var(--hot);color:#fff;font-size:15px;line-height:1.4;padding:11px 18px;border-radius:8px;font-weight:600;min-height:45px;text-decoration:none}
#priorHandFrame:hover{background:var(--hot-hover)}
#cardActions{display:flex;flex-wrap:wrap;align-items:center;gap:9px 17px}
#cardNote:not(:empty){display:block;margin-top:12px;max-width:46ch}
#alternativeDrills{margin-top:21px;padding-block:9px}
#alternativeDrills>summary{font-size:16px;font-weight:650;padding-block:13px}
#alternativeDrills[open]{padding-bottom:20px}
#planEvidence:empty,#planEvidenceNote:empty{display:none}
@media(max-width:490px){#planEvidence{gap:10px}#planEvidence b{font-size:14px}#planEvidence small{font-size:13px}}
#days details{margin-top:9px}
#days details p,#days details ol{font-size:15px;color:#36555b;margin:8px 0 12px}
#days ol{padding-left:22px}
#days li{margin-bottom:6px}
#days a{display:inline-block;font-weight:630;font-size:15px;line-height:2.4}
#foot{max-width:80ch}
.demoNotice:not([hidden]){display:flex;align-items:center;gap:8px 18px;flex-wrap:wrap;margin:0 0 20px;padding:5px 15px;border-left:3px solid var(--pine);background:#e1efec;color:var(--pine);font-size:14px;line-height:1.5}
#local{font-weight:680}
#goals{display:flex;align-items:center;flex-wrap:wrap;gap:8px 16px;margin:-4px 0 20px}
#goals div{padding:4px;display:flex;gap:4px;background:#dfecea;border-radius:8px;max-width:100%}
#goals [aria-pressed]{padding:8px 18px;min-height:42px;color:var(--pine);font-weight:650;font-size:15px;border-radius:5px;line-height:1.3}
#goals [aria-pressed=true],#handButtons [aria-pressed=true]{background:var(--pine);color:white}
#goals button:hover,#handPanel button:hover{text-decoration:underline;text-underline-offset:4px}
#helpHands{margin-left:auto}
#handPanel h2{font-size:20px}
#handProgress{color:var(--pine);font-size:14px;font-variant-numeric:tabular-nums}
.handMedia{display:grid;grid-template-columns:minmax(0,1.4fr) minmax(0,1fr);align-items:center;gap:16px;margin:16px 0}
#handButtons{display:grid;gap:8px}
#handButtons button,#handTurns button{min-height:45px;font-size:15px;padding:8px 10px;line-height:1.4;font-weight:600;border-radius:6px;background:var(--light)}
#handButtons button{border:1px solid #c8dcdb}
#handClip{display:block;width:100%;overflow:hidden;background:var(--ink);border-radius:7px}
#handClip img{display:block;width:100%;aspect-ratio:1.24;object-fit:contain}
#handClip span{display:block;padding:7px 5px;color:white;font-size:14px;line-height:1.45}
#handTurns{position:relative;display:flex;gap:7px;overflow:auto;padding:5px;margin:0 -5px}
#handTurns button{border:1px solid var(--rule);white-space:nowrap;background:white;text-align:left;font-size:14px;flex:1}
#handTurns [aria-current=true]{border-color:var(--pine);box-shadow:inset 0 -3px var(--pine)}
#handTurns small{font-size:13px;color:var(--muted);font-weight:500}
#handButtons [aria-disabled=true]{opacity:.55;cursor:wait}
#handTurns button:focus-visible{outline-offset:0}
#handObservations,#savedHands{background:var(--light);border-radius:6px;padding:12px 16px;font-size:15px;margin-top:14px}
#handObservations p:first-child{margin-top:0;font-weight:650}
#handPanel .row:last-child{margin-top:5px}
@media(max-width:1160px) and (min-width:831px),(max-width:560px){
 .handMedia{grid-template-columns:1fr}
 #handButtons{grid-template-columns:repeat(3,minmax(0,1fr));gap:6px}
 #handButtons button{font-size:14px;padding-inline:6px}
 #handClip img{max-height:30vh}
 #handClip{max-width:366px;margin:auto}
}
@media(max-width:680px){
 #goals{gap:4px 10px;margin-bottom:14px}
 #goals div{order:3;width:100%}
 #goals [aria-pressed]{flex:1;padding-inline:5px}
 #goals strong,#helpHands{font-size:14px}
 #handPanel h2{font-size:18px}
 .handMedia{gap:10px;margin:10px 0}
}
@media(max-width:1100px){
 .grid{grid-template-columns:minmax(0,1.18fr) minmax(364px,1fr)}
 #transport .controls{gap:6px}
 #transport .playRow button{font-size:13px;padding-inline:9px}
 .layers{flex-wrap:wrap}
 #transport .layers button{font-size:13px;padding-inline:8px}
 #speedLabel{display:none}
 #transport{padding-inline:13px}
 #time{font-size:12px}
 .turn{grid-template-columns:60px minmax(30px,1fr) 60px minmax(66px,auto);gap:7px}
}
@media(min-width:831px) and (max-width:1150px){
 #transport .layers{display:grid;grid-template-columns:repeat(2,minmax(0,1fr))}
 #transport .layers button{justify-content:flex-start}
 #transport .hint{display:none}
}
@media(max-width:965px){
 .grid{grid-template-columns:minmax(0,1fr) minmax(339px,1fr)}
 #transport .playRow{flex-wrap:wrap}
 #transport .hint{display:none}
 .columns{gap:16px}
}
@media(max-width:830px){
 main{padding-top:16px}
 .grid,.columns{display:grid;grid-template-columns:minmax(0,1fr);gap:16px}
 .left{position:static}
 #stage{height:clamp(248px,40vh,510px)}
 #transport{padding-bottom:4px}
 #viewOptions[open]{padding-bottom:10px}
 #transport #layerLabel{display:flex;color:#d6efef;font-size:14px;font-weight:550;min-height:44px;padding:7px 3px}
 #transport #layerLabel:hover{color:white}
 #nextRun.first-look{padding:16px}
 #nextRun.first-look #nextTag{display:none}
 #nextRun.first-look>.row{float:right;margin-left:12px}
 #nextRun.first-look h1{margin:0}
 #nextRun.first-look p{margin-top:6px}
 #nextRun.first-look .nextButtons{margin-top:10px}
 #nextRun.first-look .nextButtons button{width:auto}
 .articleHeader{margin:6px 0 16px}
 .stack,.readings{gap:15px}
 #nextRun h1{font-size:23px}
 #curve{height:52px}
 #conditionsHeading,#turnList h2{font-size:19px}
 .demoNotice:not([hidden]){gap:2px 12px;margin-bottom:14px}
 .demoNotice #demoCaption{display:none}
 .turn{grid-template-columns:62px minmax(30px,1fr) 64px minmax(76px,auto);gap:8px}
 #sessionFields{margin:15px 0 10px}
}
@media(max-width:580px){
 .sc-top .sc-shell .sc-nav{justify-content:space-between;gap:12px}
 .sc-nav button{flex-shrink:0}
 .sc-top .sc-shell #reportTabs button{font-size:14px}
 #stage{height:clamp(192px,35vh,400px)}
 #transport{padding:0 11px 2px}
 #transport #layerLabel{font-size:13px}
 #nextRun.first-look>.row{display:none}
 #nextRun.first-look h1{font-size:21px}
 #nextRun.first-look p{font-size:15px;line-height:1.5}
 #nextRun.first-look .nextButtons{gap:8px 14px}
 #nextRun.first-look .nextButtons button{font-size:14px;padding-inline:8px}
 #nextRun.first-look .nextButtons button.action{padding-inline:14px}
 #transport .playRow{display:grid;grid-template-columns:auto minmax(0,1fr) auto;gap:4px 8px;align-items:center}
 #transport .playRow button,#transport select{font-size:13px;min-height:41px;padding:7px 10px}
 #transport .slow{justify-self:center}
 #transport #time{font-size:12px;line-height:1.2}
 #transport #seek{margin:0 0 2px}

 #transport .playRow label{margin:0}
 #transport .layers{border-top:0;margin:3px 0 10px;padding-top:0;display:grid;grid-template-columns:1fr 1fr;gap:6px}
 #transport .layers button:not(.hint){padding:8px;min-height:44px;justify-content:flex-start;white-space:nowrap}
 #transport .controls{gap:6px}
 .player small{font-size:12px}
 #curve{height:43px}
 .turn{padding-inline:6px;grid-template-columns:55px minmax(18px,1fr) 59px minmax(65px,auto);gap:6px}
 .turn .duration,.turn em,.turn b{font-size:13px}
 .panel,#nextRun,#gapReview{padding:16px}
 .nextButtons{gap:9px 12px}
 .articleHeader h1{font-size:26px}
 #sessionFields{gap:11px 8px}
 #runDate,#sessionFields select{padding:8px}
 #sessionFields label>span{font-size:14px}
 #runDate[type=date]{font-size:15px}
 #sideBars>div{grid-template-columns:86px minmax(14px,1fr) 65px;font-size:13px}
 #sideBars output{font-size:14px}
 .demoNotice:not([hidden]){font-size:13px;padding:5px 9px;line-height:1.4}
 #fromStart{min-height:35px;font-size:12px;padding:6px 9px;top:9px;right:9px}
}
@media(max-width:392px){
 #transport .layers button:not(.hint){font-size:12px;padding:7px 6px;gap:6px}
 #transport .playRow button,#transport select{padding:7px 8px}
 .nextButtons button,.saveLine button{width:100%}
 #sessionFields{grid-template-columns:1fr}
 #transport .layers{gap:4px}
 #transport .playRow{gap:4px}
 .sc-top .sc-shell #reportTabs button{font-size:13px}
 .sc-top .sc-shell #reportTabs{gap:9px}
 #transport .slow button{font-size:12px;padding:7px 5px}
}
@media(max-height:790px) and (min-width:831px){
 #stage{height:clamp(252px,calc(100vh - 315px),465px)}
 #curve{height:45px}
 #transport .layers{margin-block:8px;padding-top:8px}
}
@media(max-height:700px) and (max-width:580px){
 .sc-top .sc-shell{padding-top:0}
 .sc-top .sc-tools{padding:0}
 .sc-top .sc-shell .sc-nav button{min-height:43px}
 main{padding-top:9px}
 .demoNotice:not([hidden]){padding-block:3px;margin-bottom:7px}
 .grid{gap:9px}
 #nextRun.first-look{padding:11px 14px}
 #nextRun.first-look .nextButtons{margin-top:6px}
 #nextRun.first-look #quickCheck{margin:3px 0 0;padding-block:6px;font-size:14px;line-height:1.4}
 #nextRun.first-look p{font-size:14px;line-height:1.45}
 #stage{height:clamp(163px,30vh,210px)}
}
@media(min-width:530px) and (max-width:830px) and (max-height:465px){
 #review:not(.checking){grid-template-columns:minmax(0,1fr) minmax(243px,1fr);gap:10px}
 #nextRun.first-look>.row{display:none}
 #nextRun.first-look{padding:10px 12px}
 #nextRun.first-look h1{font-size:20px}
 #nextRun.first-look p{font-size:14px;line-height:1.45}
 #nextRun.first-look .nextButtons{margin-top:8px}
 #nextRun.first-look .nextButtons button{font-size:14px}
 #review .left{position:sticky;top:4px}
 #review:not(.checking) #stage{height:clamp(145px,45vh,210px)}
 #transport .playRow button,#transport select{font-size:12px;min-height:38px;padding:7px}
 #transport .layers{display:grid;grid-template-columns:1fr 1fr;gap:6px}
 #transport .layers button{padding-inline:4px;font-size:12px}
 #turnList .turn{grid-template-columns:48px minmax(5px,1fr) 55px auto;gap:4px}
}
#review.checking #transport,#review.checking #returnControls{display:none}
#review.checking .player{background:var(--deep)}
#gapReview[hidden]{display:none}
@media(max-width:830px){
 #review.checking #stage{height:clamp(185px,37vh,395px)}
 #review.checking{gap:10px}
 #review.checking #gapReview{padding:10px 15px 14px}
 #gapReview h2{font-size:19px}
 #gapReview p{margin:6px 0 10px;font-size:15px}
 #gapReview .controls{gap:6px}
 #gapReview .controls button{font-size:14px;padding:8px 10px}
 #gapReview #gapChoices{margin-top:11px;padding-top:11px}
}
@media(max-width:360px){
 #gapReview .controls button{font-size:13px;padding:8px}
 #gapReview h2{font-size:17px}
 #gapReview label{font-size:13px}
 #review.checking #stage{height:clamp(173px,32vh,260px)}
}
#sourceTime{display:block;font-size:13px;line-height:1.55;color:#c4e2dc;margin:4px 0 0;font-variant-numeric:tabular-nums}
#phoneReplay,#phoneCompare{margin:5px 0 0;font-size:15px;text-align:left}
#planCaution:not(:empty){border-left:3px solid #d59953;padding-left:10px;margin:12px 0 16px;color:#684922}
#pocketDialog{border:0;padding:0;color:var(--ink);border-radius:16px;background:var(--sheet);width:min(688px,94vw);max-width:96vw;max-height:94vh;max-height:94dvh;overflow:auto;overscroll-behavior:contain}
#pocketDialog::backdrop{background:rgb(4 27 35/.67)}
html:has(#pocketDialog[open]){overflow:hidden}
#pocketDialog header{padding:8px 22px;display:flex;align-items:center;justify-content:space-between;gap:12px;border-bottom:1px solid var(--rule);position:sticky;top:0;background:var(--sheet);z-index:2}
#pocketTitle{letter-spacing:-.02em;font-size:20px}
#pocketDialog header button{font-size:15px;min-width:54px;min-height:44px}
.pocketBody{display:grid;grid-template-columns:minmax(215px,.89fr) minmax(0,1fr);gap:clamp(16px,3vw,30px);padding:22px;align-items:center}
.pocketMedia{min-width:0}
#pocketControls{display:flex;align-items:center;gap:10px;min-height:46px}
#pocketPlay{min-width:48px;min-height:44px}
#pocketScrub{flex:1;min-width:52px;width:0;height:42px;accent-color:var(--pine);cursor:pointer}
#pocketTime{font-size:13px;font-weight:580;font-variant-numeric:tabular-nums;white-space:nowrap}
.pocketStage{display:grid;place-items:center;position:relative;isolation:isolate;min-width:0;border-radius:8px;overflow:hidden;background:var(--deep);height:clamp(300px,64vh,510px);height:clamp(300px,64dvh,510px)}
#pocketPlayer{cursor:pointer;grid-area:1/1;width:100%;height:100%;object-fit:contain;min-height:0;min-width:0}
.pocketStage canvas.pause-frame{grid-area:1/1;display:block;width:100%;height:100%;min-width:0;min-height:0;object-fit:contain;z-index:1;pointer-events:none}
#pocketStatus{z-index:2;position:absolute;inset:0;display:grid;place-items:center;color:#ecfcff;background:var(--deep);padding:18px;text-align:center;font-size:15px}
.pocketCopy{display:grid;gap:12px;min-width:0;font-size:15px}
#pocketChoice{font-weight:620}
#pocketMode{display:block;width:100%;margin:6px 0 8px;border:1px solid #718c8e;background:var(--sheet);padding:8px 10px;min-height:46px;border-radius:6px;font:500 16px/1.45 var(--font)}
#pocketPair{color:var(--pine);font-size:16px;white-space:pre-line}
#pocketDownload{display:flex;min-height:46px;justify-content:center;align-items:center;text-align:center;color:white;font-weight:640;background:var(--hot);text-decoration:none;border-radius:7px;padding:10px 12px}
#pocketDownload:hover{background:var(--hot-hover)}
#pocketPrivacy{margin-top:12px}
@media(max-width:610px){
 #pocketDialog{width:100vw;max-width:100vw;max-height:100dvh;border-radius:0}
 .pocketBody{grid-template-columns:1fr;gap:6px;padding:12px 18px 24px}
 .pocketStage{height:clamp(215px,43dvh,440px)}
 .pocketCopy{gap:9px}
 #pocketDialog header{padding:5px 14px 5px 18px}
 #pocketMode{margin:3px 0 5px}
}
</style>
