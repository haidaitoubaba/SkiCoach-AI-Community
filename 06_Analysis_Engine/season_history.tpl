<details id="seasonHistory" hidden>
 <summary id="historySummary"></summary>
 <div class="historyContents">
  <p id="historyScope"></p>
  <section id="historyComparison" aria-labelledby="historyHeading">
   <div class="histTop">
    <h3 id="historyHeading" data-en="Gap between average turn times">左右平均用时差</h3>
    <button id="historyRange" type="button" class="plain" aria-controls="historyChart historyEarlier" hidden></button>
   </div>
   <p class="histLegend" data-en="One dot per ski day. The vertical lines show how much the gap can vary with the selection and timing.">每点一个雪日。竖线表示换弯或调整计时后，差值可能变动的范围。</p>
   <svg id="historyChart" role="img" aria-labelledby="historyHeading" aria-describedby="historyScope"></svg>
   <div class="histSelection">
    <label for="historyEarlier" data-en="Compare with">想和哪一天对照？</label>
    <select id="historyEarlier"></select>
   </div>
   <div class="histPair" id="historyPair"></div>
   <label class="histCheck"><input id="historyConfirm" type="checkbox">
    <span data-en="I checked both runs. Same skier, different runs, comparable slope sections, viewpoints and playback speeds.">我看过两段录像，确认是同一人、不同趟，坡段、机位和片速可比。</span>
   </label>
   <p id="historyContrast" role="status"></p>
  </section>
  <details id="historyDetails">
   <summary id="historyReasons"></summary>
   <p data-en="One run per day. After a paired practice, only the after run can count. Among other candidates we use the one with the most timed turns.">每天最多一趟。练前练后已配对时，排除练前那趟。其余候选里优先使用计时弯多的一趟。</p>
   <ul id="historyExclusions"></ul>
   <button id="moreExclusions" type="button" class="plain"></button>
  </details>
  <button class="plain" data-guide="progress" data-en="When can I trust a change?">怎样判断变化是否可靠？</button>
 </div>
</details>
