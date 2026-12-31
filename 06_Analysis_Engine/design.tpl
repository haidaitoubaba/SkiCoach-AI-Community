<style id="sc-design">
:root {
  --paper:#f3f6f5;
  --sheet:#fff;
  --ink:#102f35;
  --muted:#4c666b;
  --dim:#60797b;
  --rule:#d7e1e1;
  --light:#e9f0ef;
  --pine:#125c5b;
  --ice:#d1ece6;
  --hot:#c13812;
  --hot-hover:#a82f0c;
  --marker:#ff673e;
  --deep:#0b282e;
  --font:"Avenir Next","PingFang SC","Hiragino Sans GB","Microsoft YaHei","Trebuchet MS",sans-serif;
  --digits:"SF Mono","Cascadia Mono",Menlo,Consolas,monospace;
  --gut:clamp(16px,3.4vw,62px);
}
.sc-wordmark{
 display:inline-flex;gap:7px;align-items:center;color:var(--ink);line-height:1;
 white-space:nowrap;font:850 26px/1 "Avenir Next","Trebuchet MS",sans-serif;
 letter-spacing:-1.25px;vertical-align:middle
}
.sc-wordmark>span{transform:skewX(-8deg)}
.sc-wordmark svg{width:39px;height:auto;display:block}
.sc-icon{width:1.3em;height:1.3em;flex:none;vertical-align:middle;fill:none;stroke:currentColor;stroke-linecap:round;stroke-linejoin:round;stroke-width:1.8}
.sc-top,.sc-top *,.sc-help,.sc-help *{box-sizing:border-box}
.sc-top{width:100%;background:var(--sheet);color:var(--ink);border-bottom:1px solid var(--rule);font:500 15px/1.4 var(--font);position:relative;margin:0;padding:0;z-index:5}
.sc-shell{max-width:1440px;margin:auto;display:flex;align-items:center;gap:clamp(14px,4vw,62px);min-height:76px;padding:0 var(--gut)}
.sc-tools,.sc-nav{display:flex;align-items:center;gap:10px}
.sc-tools{margin-left:auto;gap:6px}
.sc-nav{gap:clamp(14px,2vw,36px);align-self:stretch}
.sc-top .sc-tools button,.sc-top .sc-nav button,.sc-top .sc-nav a,.sc-foot button,button.sc-context{
 font:600 14px/1.4 var(--font);letter-spacing:0;color:var(--muted);text-decoration:none;
 display:inline-flex;gap:7px;align-items:center;justify-content:center;white-space:nowrap;
 background:none;box-shadow:none;border:0;padding:10px 8px;cursor:pointer;border-radius:5px;margin:0;min-height:42px
}
.sc-top .sc-nav button,.sc-top .sc-nav a{padding:0 1px;min-height:100%;align-self:stretch;position:relative;border-radius:0;font-size:15px}
.sc-top .sc-nav :is([aria-current="page"],[aria-current="true"]){color:var(--ink)}
.sc-top .sc-nav :is([aria-current="page"],[aria-current="true"])::after{content:"";height:3px;position:absolute;bottom:-1px;left:0;right:0;background:var(--hot)}
.sc-top .sc-tools button:hover,.sc-foot button:hover,button.sc-context:hover{background:var(--light);color:var(--ink)}
.sc-top .sc-nav :is(button,a):hover{color:var(--hot)}
.sc-tools .divider{height:16px;width:1px;background:var(--rule)}
.sc-foot{font:500 13px/1.55 var(--font);color:var(--muted);display:flex;align-items:center;gap:4px 14px;flex-wrap:wrap;justify-content:space-between;padding:18px 0;border-top:1px solid var(--rule);margin-top:30px}
.sc-foot button{font-size:13px;color:var(--pine);padding:8px 3px}
button.sc-context{color:var(--pine);font-size:14px;padding:7px 3px;background:transparent;min-height:38px}
.sc-help-label{display:inline-flex;align-items:center;gap:.4em}
html[lang|="zh"] [data-sc-en],html[lang|="en"] [data-sc-zh]{display:none!important}
html [hidden]{display:none!important}
html :is(a,button,input,select,summary,textarea,[tabindex]):focus-visible{outline:3px solid #cd471c;outline-offset:4px}
html :is(button,a,select,summary,label,input){-webkit-tap-highlight-color:transparent}
html :is(a,button,summary){touch-action:manipulation}
html :is(button,a,summary){transition:background-color .15s ease,color .15s ease,border-color .15s ease}
@media(max-width:800px){
 .sc-top .sc-shell{min-height:62px;gap:0 5px;flex-wrap:wrap;padding-top:5px}
 .sc-nav{order:3;width:100%;justify-content:flex-start;gap:clamp(20px,6vw,52px);overflow:auto}
 .sc-top .sc-nav button,.sc-top .sc-nav a{min-height:47px;font-size:14px}
 .sc-top .sc-nav :is([aria-current="page"],[aria-current="true"])::after{bottom:0}
 .sc-tools{gap:2px;padding:4px 0}
 .sc-top .sc-tools button{padding:8px;font-size:14px}
 .sc-wordmark{font-size:22px;gap:5px;letter-spacing:-1px}
 .sc-wordmark svg{width:32px}
 .sc-foot{align-items:flex-start;flex-direction:column}
}
@media(max-width:372px){.sc-tools .divider{display:none}.sc-top .sc-tools button{padding:7px 5px}.sc-wordmark{font-size:20px}.sc-wordmark svg{width:28px}}
@media(prefers-reduced-motion:reduce){*,*:before,*:after{animation:none!important;transition:none!important;scroll-behavior:auto!important}}
</style>
