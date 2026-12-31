<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>SkiCoach · 滑行回放</title><link rel="icon" href="data:,">
<!--design-->
<!--review_style-->
</head>
<body>
<header class="sc-top">
 <div class="sc-shell">
  <!--brand-->
  <nav class="sc-nav" id="reportTabs">
   <button id="tabReview" data-section="review" aria-controls="review" aria-current="page"></button>
   <button id="tabSeason" data-section="season" aria-controls="season"></button>
   <button id="tabPlan" data-section="plan" aria-controls="plan"></button>
  </nav>
  <div class="sc-tools"><!--help-action--><i class="divider"></i><button id="lang">English</button></div>
 </div>
</header>
<main>
 <div class="demoNotice" id="demoNotice" hidden>
  <span id="local"></span><span id="demoCaption"></span>
 </div>
 <article id="review" class="grid">
  <div class="left">
   <section class="player" aria-label="Video">
    <video id="v" preload="auto" playsinline muted src="data:video/mp4;base64,__VIDEO__"></video>
    <div id="screen">
     <canvas id="stage"></canvas>
     <button id="fromStart" type="button"></button>
    </div>
    <div id="transport">
     <div id="playPosition">
      <input type="range" min="0" step="1" value="0" id="seek">
      <span id="time"></span>
     </div>
     <div class="controls playRow">
      <button id="play" class="action"></button>
      <div class="slow"><button id="prev"></button><button id="next"></button></div>
      <label for="speed"><span id="speedLabel"></span>
       <select id="speed"><option value=".25">0.25×</option><option value=".5" selected>0.5×</option><option value="1">1×</option><option value="1.5">1.5×</option></select>
      </label>
     </div>
     <small id="sourceTime" hidden></small>
     <details id="viewOptions" open>
      <summary id="layerLabel"></summary>
      <div class="controls layers">
       <button id="zoom" class="active"></button><button id="bones" class="active"></button>
       <button id="angles"></button><button id="loop"></button>
       <button class="hint" data-guide="replay" id="howPlay"></button>
      </div>
      <div id="chartWrap">
       <div class="row"><small id="chart"></small><small id="lean"></small></div><canvas id="curve"></canvas>
      </div>
     </details>
    </div>
    <div id="returnControls" hidden><button id="backEvidence"></button></div>
   </section>
   <div id="playerMessage" role="status"></div>
  </div>
  <div class="readings">
   <section id="gapReview" hidden>
    <div class="row"><span class="eyebrow" id="gapLabel"></span><button class="link" id="closeGap"></button></div>
    <h2 id="gapQuestion"></h2><p id="gapPrompt"></p>
    <div class="controls" id="gapPlayback"><button id="repeatGap"></button><button id="gapBefore"></button><button id="gapAfter"></button></div>
    <div class="controls" id="gapChoices"><button id="gapYes" class="action"></button><button id="gapNo"></button></div>
    <small id="gapNote"></small>
   </section>
   <section id="nextRun">
    <div class="row"><span class="eyebrow" id="nextTag"></span><small id="evidenceCount"></small></div>
    <h1 id="objective"></h1><p id="nextInstruction"></p>
    <div class="controls" id="examples"></div>
    <small id="criterion"></small>
    <label class="check" hidden id="quickCheck"><input type="checkbox" id="checkHere"><span id="checkHereLabel"></span></label>
    <button type="button" class="link" data-level><span data-sc-zh>怎么检查镜头是否歪斜？</span><span data-sc-en>How can I check camera tilt?</span></button>
    <div class="controls nextButtons"><button id="goSeason" class="action"></button><button id="reviewQuality" class="link"></button></div>
    <div id="limitedEvidence" hidden>
     <strong id="whichSection"></strong>
     <p id="breakReason"></p>
     <button id="inspectBreak" class="link"></button>
     <button class="link" id="reselectHelp" data-guide="import"></button>
    </div>
   </section>
   <section class="panel" id="turnList">
    <div class="row"><h2 id="list"></h2><button data-guide="missing" class="sc-context" id="missingWhy"></button></div>
    <p class="helper" id="legend"></p><div id="turns"></div><small id="edge"></small>
    <details id="windowCheck"><summary id="evidenceHead"></summary>
     <p class="helper" id="evidenceHelp"></p><div id="windowChecks"></div>
     <button id="doneReview" class="action"></button>
     <details id="editWindows"><summary id="boundsLabel"></summary>
      <textarea id="bounds" rows="4" readonly aria-labelledby="boundsLabel"></textarea>
      <p class="helper" id="boundsHelp"></p>
      <button data-guide="edit" id="howEdit" class="sc-context"></button>
     </details>
    </details>
   </section>
   <section class="panel" id="inspect">
    <div class="row"><h2 id="current"></h2><small class="muted" id="state"></small></div>
    <div id="phase"></div><p class="helper" id="compare"></p>
    <details id="detailsNow">
     <summary id="anglesTitle"></summary>
     <div class="metrics" id="values"></div><small id="axis"></small>
     <div id="autoMeasures"><h3 id="measureHead"></h3><div class="metrics" id="projections"></div><p id="measureCue"></p><small id="measureHint"></small></div>
     <button data-guide="measures" class="sc-context" id="howMeasured"></button>
    </details>
   </section>
   <details class="panel" id="runOverview">
    <summary id="summary"></summary><div class="metrics" id="stats"></div><p id="note"></p><small id="quality"></small>
   </details>
  </div>
 </article>
 <!--season-->
 <article id="plan" class="workspace" hidden>
  <header class="articleHeader"><h1 id="planTitle"></h1><button data-guide="practice" class="sc-context" id="helpPractice"></button></header>
  <div id="goals" hidden>
   <strong id="goalLabel"></strong>
   <div role="group" aria-labelledby="goalLabel">
    <button type="button" id="goalTiming" aria-pressed="true"></button>
    <button type="button" id="goalHands" aria-pressed="false"></button>
   </div>
   <button data-guide="hands" id="helpHands" class="sc-context"></button>
  </div>
  <div class="columns" id="planColumns">
   <section class="panel" id="handPanel" hidden>
    <div class="row"><h2 id="handQuestion"></h2><strong id="handProgress"></strong></div>
    <p class="helper" id="handRule"></p>
    <div class="handMedia">
     <button type="button" id="handClip"><img id="handPhoto" alt=""><span id="handTime"></span></button>
     <div id="handButtons" role="group" aria-labelledby="handQuestion">
      <button type="button" id="handApart"></button>
      <button type="button" id="handNear"></button>
      <button type="button" id="handUnclear"></button>
     </div>
    </div>
    <div id="handTurns" role="group"></div>
    <p id="handStatus" class="helper" role="status"></p>
    <div class="row">
     <button type="button" id="backHand" class="link"></button>
     <button type="button" id="handResult" class="link"></button>
    </div>
   </section>
   <section class="panel planMain">
    <span class="eyebrow" id="planLabel"></span><h2 id="planObjective"></h2>
    <p id="planText"></p>
    <div id="handObservations" hidden>
     <p id="handSummary"></p><p id="handPrior"></p><p id="handCompare" class="helper"></p>
     <p class="helper" id="handConfidence"></p>
    </div>
    <div class="rule"></div>
    <h3 id="testHead"></h3><p id="planTest"></p>
    <div id="cardActions">
     <a id="priorHandFrame" hidden target="_blank" rel="noopener noreferrer"></a>
     <button id="saveCard" class="action" hidden></button>
     <button id="planAction" class="action"></button>
    </div>
    <button id="phoneReplay" class="link" hidden></button>
    <small id="cardNote" role="status"></small>
   </section>
   <section class="panel planSource">
    <h2 id="planSourceTitle"></h2>
    <p id="planWhy"></p>
    <p id="planCaution" class="helper"></p>
    <div id="planEvidence"></div>
    <p id="planEvidenceNote" class="helper"></p>
   </section>
  </div>
  <details class="panel" id="alternativeDrills"><summary id="training"></summary><p class="helper" id="focus"></p><div id="days"></div></details>
 </article>
 <footer class="sc-foot">
  <span id="foot"></span>
  <button data-guide="start"><span data-sc-zh>用户手册</span><span data-sc-en>User manual</span></button>
 </footer>
</main>
<dialog id="pocketDialog" aria-labelledby="pocketTitle">
 <header>
  <h2 id="pocketTitle"></h2>
  <button id="pocketClose" class="link" autofocus></button>
 </header>
 <div class="pocketBody">
  <div class="pocketMedia">
   <div class="pocketStage">
    <video id="pocketPlayer" playsinline muted preload="auto" hidden></video>
    <p id="pocketStatus" role="status"></p>
   </div>
   <div id="pocketControls" hidden>
    <button id="pocketPlay" class="link"></button>
    <input type="range" id="pocketScrub" min="0" step="0.066666667" value="0">
    <span id="pocketTime"></span>
   </div>
  </div>
  <div class="pocketCopy">
   <label id="pocketChoice" hidden><span id="pocketChoiceText"></span><select id="pocketMode"></select></label>
   <strong id="pocketPair"></strong>
   <p id="pocketHow"></p>
   <section>
    <a id="pocketDownload" hidden></a>
    <button id="pocketRetry" class="action" hidden></button>
    <p id="pocketPrivacy" class="helper"></p>
   </section>
  </div>
 </div>
</dialog>
<script type="application/json" id="sc-replay-v1">__DATA__</script>
<script>
<!--review_player-->
</script>
<!--level-->
<!--guide-->
</body></html>
