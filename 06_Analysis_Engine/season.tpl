<article class="workspace" id="season" hidden>
 <header class="articleHeader">
  <h1 id="journalTitle"></h1>
  <button data-guide="save" class="sc-context" id="helpSave"></button>
 </header>
 <p class="helper" id="checkingRecord" role="status" hidden></p>
 <div class="columns">
  <div class="stack">
   <section class="panel">
    <h2 id="conditionsHeading"></h2>
    <p class="helper" id="seasonGuide"></p>
    <div class="controls importLine">
     <input hidden id="journalFile" type="file" accept=".json,application/json">
     <button id="tryDemo" class="action" hidden></button><button id="loadMac" hidden></button>
     <button id="loadBook"></button><button id="clearBook" hidden></button>
    </div>
    <small id="bookStatus"></small>
    <div class="dateEntry">
     <label for="runDate" id="dateLabel"></label>
     <input id="runDate" type="date" required>
     <button id="useToday"></button>
    </div>
    <div id="tiltWarning" role="status" hidden>
     <p id="tiltAlert"></p><button type="button" class="link" id="clearTilt"></button>
    </div>
    <label class="check" id="archiveChoice"><input type="checkbox" id="justReplay"><span id="archiveText"></span></label>
    <div id="useLastBox" hidden>
     <button id="useLast" class="link"></button>
     <small id="lastSettings"></small>
    </div>
    <div id="sessionFields">
     <label><span id="taskLabel"></span><select id="task"></select></label>
     <label><span id="pitchLabel"></span><select id="pitch"></select></label>
     <label><span id="snowLabel"></span><select id="snow"></select></label>
     <label><span id="viewLabel"></span><select id="view"></select></label>
     <div id="retestBox" hidden>
      <label for="beforeRun" id="beforeLabel"></label>
      <select id="beforeRun" aria-describedby="beforeNote"></select>
      <small id="beforeNote"></small>
     </div>
     <div id="previousAdvice" hidden>
      <span id="suggested"></span>
      <a id="beforeVideo" target="_blank" rel="noopener noreferrer" hidden></a>
     </div>
     <label id="practiceChoice" hidden><span id="practiceLabel"></span><select id="practice"></select></label>
     <button type="button" class="link" id="followDrill" hidden></button>
    </div>
    <div class="rule"></div>
    <div class="row"><h3 id="verifyTitle"></h3><button id="goEvidence" class="link"></button></div>
    <label class="check"><input id="identity" type="checkbox"><span id="identityText"></span></label>
    <button type="button" class="link" id="checkTiltForLog" data-level><span data-sc-zh>怎么检查镜头是否歪斜？</span><span data-sc-en>How can I check camera tilt?</span></button>
    <label class="check" hidden id="comparableCheck"><input id="comparable" type="checkbox"><span id="comparableText"></span></label>
   </section>
   <details class="panel" hidden id="timelineBox"><summary id="timelineTitle"></summary><div id="timeline" role="region" tabindex="0" aria-labelledby="timelineTitle"></div></details>
  </div>
  <div class="stack">
   <section class="panel" id="sessionResult">
    <div aria-live="polite">
     <span class="eyebrow" id="resultLabel"></span>
     <h2 id="resultTitle"></h2>
     <div id="sideBars"></div>
     <p id="daySummary"></p>
     <div id="dayChart" hidden>
      <h3 id="chartTitle"></h3><div id="chartRows"></div>
     </div>
     <p id="change"></p>
     <details id="thirdDay" hidden>
      <summary id="thirdTitle"></summary>
      <p id="thirdHint"></p>
      <a id="thirdVideo" target="_blank" rel="noopener noreferrer" hidden></a>
      <label class="check"><input type="checkbox" id="thirdConfirm"><span id="thirdCheckText"></span></label>
      <p id="thirdResult"></p>
     </details>
     <button id="phoneCompare" class="link" hidden></button>
     <p id="savedHands" hidden></p>
     <div class="brief"><h3 id="adviceLabel"></h3><p id="assignment"></p><button class="link" id="seePractice"></button></div>
    </div>
    <details id="repeatEvidence" hidden>
     <summary id="repeatTitle"></summary>
     <small id="repeatWhy"></small>
     <div class="matchTimes" id="repeatTimes"></div>
     <div class="matchPictures">
      <button id="repeatThis"><img alt=""><span></span></button>
      <a id="repeatPrior" target="_blank" rel="noopener noreferrer"><img alt=""><span></span></a>
     </div>
    </details>
    <p id="correctionNote" hidden aria-live="polite"></p>
    <div class="controls saveLine">
     <button id="saveMac" class="action" hidden></button>
     <button id="updateMac" class="action" hidden></button>
     <button id="cancelUpdate" hidden></button>
     <button id="saveBook" class="action"></button>
    </div>
    <small id="saveHint" role="status"></small>
    <button type="button" id="showBefore" class="link" hidden></button>
    <div id="journalNotice" role="status"></div>
    <button id="undoUpdate" class="link" hidden></button>
    <a id="openOriginal" hidden class="sc-context" target="_blank" rel="noopener"></a>
    <button class="sc-context" id="fileHelp" data-guide="portable"></button>
   </section>
   <details class="panel" id="measureMethod"><summary id="methodTitle"></summary>
    <p id="selectionNote"></p><p id="sensitivity"></p>
    <div id="spreadReview" hidden>
     <p id="spreadInstruction"></p>
     <div class="controls" id="spreadTurns"></div>
    </div>
    <p id="measureNote"></p><p class="helper" id="methodBody"></p>
    <button data-guide="timing" class="sc-context" id="howTiming"></button>
    <small id="privacy"></small>
   </details>
  </div>
 </div>
</article>
