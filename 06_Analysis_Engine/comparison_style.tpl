<style>
body{--a:var(--pine);--b:#a94e13;--sub:var(--muted);--line:var(--rule);--ink:#102f35;background:var(--paper);color:var(--ink);font:500 15px/1.55 var(--font)}
body,.card,.controls{font-variant-numeric:tabular-nums}
#cycles{max-width:1440px;padding:0 var(--gut)}
#cycles .intro{margin:23px 0 20px;gap:12px}
#cycles h1{font-size:clamp(25px,2.5vw,35px);font-weight:750;line-height:1.3}
#cycles .intro .sub{font-size:15px;color:var(--muted);margin-top:5px}
#cycles .tabs{background:var(--light);border-radius:8px;gap:0;padding:3px}
#cycles .tabs button{min-height:42px;color:var(--muted);font-weight:650;font-size:14px;border-radius:6px}
#cycles .tabs .on{color:var(--pine);background:white;box-shadow:none}
#cycles .grid{gap:20px;grid-template-columns:minmax(0,1.55fr) minmax(380px,1fr)}
#cycles .card{border-radius:12px;box-shadow:none;background:white;padding:20px}
#cycles #player{scroll-margin:10px;padding:15px 18px}
#modelControls:empty{display:none}
#cycles .sel{margin:0 0 10px;gap:8px}
#cycles .sel .pill{border-radius:5px;font-size:14px;line-height:1.2;min-width:28px;text-align:center;padding:6px}
#cycles .sel select,#cycles #speed,#cycles #measureBox select,#cycles #metric{
 color:var(--ink);border-radius:7px;border-color:var(--line);font:600 14px/1.4 var(--font);min-height:39px;
 min-width:0;margin:0;padding:5px 8px;text-overflow:ellipsis
}
#cycles .view{border-radius:8px}
#cycles .view canvas{max-height:none}
#cycles .meta{color:var(--sub);font-size:13px;flex-wrap:wrap;gap:0 6px;margin:7px 0 0}
#cycles .meta b{color:var(--ink)}
#cycles .stamp{font-size:12px;background:#0b282edb;letter-spacing:.15px}
#player .controls{gap:6px;margin:13px 0 10px}
#player .controls button,#quickReplay,#player #speed{display:inline-flex;justify-content:center;align-items:center;min-height:42px;padding:6px 10px;border:0;border-radius:7px;background:var(--light);color:var(--ink);gap:6px;font-weight:650;font-size:14px}
#player .controls button:hover,#quickReplay:hover{background:#d9e9e7}
#player .controls svg{height:15px;width:15px}
#player .controls #play{min-width:107px;background:var(--hot);color:white}
#player .controls #play:hover{background:var(--hot-hover)}
#player #speed{background:white;border:1px solid var(--line)}
#player #seek{accent-color:var(--pine);min-width:42px;height:36px;cursor:pointer}
#player #pct{font-size:14px}
#autoWarning{background:none;padding:0;color:var(--muted);font-size:14px;margin:3px 0 9px}
#autoWarning.blocked{padding:10px;background:#fff4e5;color:#743405}
#compareSequence{padding:15px 0 2px;border-top:1px solid var(--rule)}
#quickReplay{background:var(--ice);color:var(--pine)}
#sequence{margin-top:10px}
#sequence button{min-height:40px}
#player #measureBox{border-radius:8px;margin:12px 0;background:var(--paper);padding:14px}
#measureName,#zoomName{display:inline-block;min-width:67px;color:var(--muted)}
#player #measureBox .row{justify-content:flex-start;align-items:center}
#measureBox label{font-size:14px;min-height:35px;display:inline-flex;align-items:center}
#measureBox select{min-width:0}
#measureBox [for=zoom]{vertical-align:middle}
#measureBox input[type=checkbox],#player input[type=checkbox],#observe input[type=checkbox]{accent-color:var(--pine);width:17px;height:17px}
#measureBox p,#measureBox #key{font-size:14px;color:var(--muted)}
#options label,#observe .spread label{min-height:42px;cursor:pointer}
#dayDate{min-height:42px;font:inherit}
#options,#comparisonNumbers{border-top:1px solid var(--rule);padding-top:8px}
#options summary,#comparisonNumbers summary,.explainer summary,#cycles details.card summary{font:650 15px/1.5 var(--font);min-height:42px;color:var(--pine);padding:10px 0}
#comparisonNumbers summary:hover,.explainer summary:hover,#options summary:hover{color:var(--hot)}
#cycles #phaseReview{border:0;margin:0;padding:0}
#phaseReview #phaseTitle{font-size:21px;line-height:1.4}
#phasePick{gap:5px;margin-top:14px}
#phasePick button{min-height:41px;color:var(--ink);font:650 14px/1.3 var(--font);border:1px solid var(--rule);border-radius:6px}
#phasePick [aria-pressed=true]{color:white;background:var(--pine);border-color:var(--pine)}
#phaseHint,#limits{font-size:14px;margin:10px 0;color:var(--muted)}
#finding{font:650 16px/1.65 var(--font);margin:14px 0 10px}
#practice{color:var(--ink);background:#ecf6f3;border-radius:2px 8px 8px 2px;padding:12px 15px;font-size:15px}
#practice:empty,#limits:empty{display:none}
.curveHeading{border-top:1px solid var(--rule);padding-top:16px;margin-top:6px;gap:6px;flex-wrap:wrap}
#cycles .curveHeading h2{font-size:18px}
#metric{max-width:100%}
#cycles .readouts{margin:10px 0 8px}
#cycles .readouts div{border-radius:7px;min-width:0;padding:9px}
#cycles .chart{background:white}
#cycles .phases button{min-height:44px}
#cycles .wide{margin-top:20px}
#cycles summary{cursor:pointer}
#cycles #autoPanel{padding:9px 20px}
#autoPanel[open]{padding-bottom:20px}
#autoIntervals button{padding:10px;min-height:43px}
#autoIntervals textarea{padding:9px}
#cycles button:focus-visible{outline-offset:1px}
#cycles [aria-pressed=true]{font-weight:650}
@media(max-width:1140px){
 #cycles .grid{grid-template-columns:minmax(0,1.45fr) minmax(348px,1fr);gap:14px}
 #cycles .card{padding:14px}
 #cycles #player{padding:12px}
 #player .controls button{padding:5px 7px}
 #player .controls #play{min-width:95px}
}
@media(max-width:940px){
 #cycles .grid{grid-template-columns:minmax(0,1fr)}
 #cycles .view{max-height:none}
 #cycles .card{padding:18px}
 #cycles .intro{margin:15px 0}
}
@media(max-width:600px){
 #cycles{padding:0 12px}
 #cycles .intro{margin:16px 2px 12px;gap:10px}
 #cycles .intro .sub{font-size:14px}
 #cycles .tabs{display:flex;width:100%}
 #cycles .tabs button{flex:1;padding:6px 3px}
 #cycles .card,#cycles #player{padding:12px;border-radius:9px}
 #cycles .sel{gap:4px}
 #cycles .sel .pill{padding:4px 5px;font-size:12px;min-width:0}
 #cycles .sel select{font-size:13px;padding:4px 1px}
 #cycles .stamp{font-size:10px;padding:2px 4px}
 #cycles .meta{font-size:12px}
 #cycles .meta b{font-size:13px}
 #cycles .readAngle{font-size:11px;bottom:3px;right:3px;padding:2px 4px}
 #player .controls{display:grid;grid-template-columns:1.3fr 1fr 1fr auto;gap:4px;margin:7px 0}
 #player .controls button,#player #speed{font-size:13px;padding:5px;min-width:0;gap:2px;white-space:nowrap}
 #player .controls #play{min-width:0}
 html:lang(en) #player .controls button{white-space:normal;line-height:1.25;text-wrap:balance}
 html:lang(en) #player .controls button span{min-width:0}
 #player #seek{grid-column:1/4;grid-row:2;width:100%;margin:0}
 #player #pct{grid-column:4;grid-row:2;justify-self:end}
 #player #speed{grid-column:4;grid-row:1}
 #player .controls svg{display:none}
 #cycles #play svg{display:block}
 #player #measureBox{padding:10px}
 #quickLabel{font-size:13px}
 #compareSequence .row{row-gap:4px}
 #sequence{gap:3px}
 #phaseReview #phaseTitle{font-size:19px}
 #phasePick button{font-size:13px}
 #cycles #autoPanel{padding:8px 12px}
 #cycles .wide{margin-top:13px}
 #cycles .readouts b{font-size:18px}
 #cycles #player .actions label{font-size:13px}
}
@media(max-width:380px){
 #cycles .sel .pill{display:none}
 #cycles .card,#cycles #player{padding:9px}
 #cycles #play svg{display:none}
 #player .controls button{padding:5px 2px}
 #phasePick button{font-size:12px;overflow-wrap:anywhere}
 #cycles .readouts div{padding:5px}
 #player #speed{padding:3px}
}
#compareLegend{display:flex;align-items:center;gap:5px 16px;flex-wrap:wrap;font-size:14px;padding:6px 0 3px;color:var(--muted)}
#compareLegend .leg-out,#compareLegend .leg-in{display:inline-flex;align-items:center;gap:6px;font-weight:650;color:var(--ink)}
#compareLegend .leg-out:before,#compareLegend .leg-in:before{content:"";display:inline-block;width:18px;height:7px;border:2px solid #0b282e;background:#ffe355;border-radius:4px}
#compareLegend .leg-in:before{background:#40ffe2}
#keyframes summary{margin-top:7px;min-height:40px;padding:8px 0;color:var(--pine);font-weight:600;font-size:14px}
@media(max-width:600px){
 #compareLegend{font-size:13px;gap:3px 10px}
 #compareUnits{flex-basis:100%}
 #cycles .meta{display:block}
 #cycles .meta b{margin-right:5px}
}
@media(max-width:380px){
 #player .meta b,#player .meta span{display:block}
 #player .meta b{font-weight:650}
}
</style>
