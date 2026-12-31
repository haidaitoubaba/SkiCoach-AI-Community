"""Exercise the actual local browser UI with the built-in synthetic skier.

Optional developer check. Run with the analysis Python, Node, Playwright and
Chrome available. Set SKICOACH_TEST_CHANNEL=chromium for Playwright Chromium.
The app and the normal unit tests do not require any browser tooling.
"""
from pathlib import Path
import subprocess
import sys
import tempfile
import threading

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / '06_Analysis_Engine'))
import local_app as app

# Send the browser script over stdin. Keep test profiles and reports temporary.
CHECK = r"""
const assert = require('node:assert/strict')
const fs = require('node:fs/promises')
const { chromium } = require('playwright')
const root = process.argv[2]
const problems = []

async function fits(page) {
  const duplicate = await page.evaluate(() => {
    const ids = Array.from(document.querySelectorAll('[id]'), e => e.id)
    return ids.filter((id,i) => ids.indexOf(id) !== i)
  })
  assert.deepEqual(duplicate, [], 'Duplicate IDs can relabel unrelated controls')
  const overflow = await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)
  assert.ok(overflow <= 1, 'Unexpected horizontal scrolling by ' + overflow + 'px')
}

// A decoder may supply no pixels for a moment after seeking. A transparent
// canvas exercises that case without needing a movie or a particular codec.
async function pausedPicture(home) {
  const pixels = await home.evaluate(() => {
    const source = Object.assign(document.createElement('canvas'), {
      width: 8, height: 8, videoWidth: 8, videoHeight: 8, paused: true, readyState: 4
    })
    document.createElement('div').append(source)
    pausedFrame(source)
    const frame = source.nextElementSibling
    const ink = source.getContext('2d')
    const alpha = () => {
      source.dispatchEvent(new Event('seeked'))
      return frame.hidden ? 0 : frame.getContext('2d').getImageData(3,3,1,1).data[3]
    }
    ink.fillRect(0,0,8,8)
    const first = alpha()
    ink.clearRect(0,0,8,8)
    const empty = alpha()
    ink.fillRect(0,0,8,8)
    return [first, empty, alpha()]
  })
  assert.deepEqual(pixels, [255,0,255], 'Old skier remained visible during a seek')
}

// Test the day picker with a long synthetic archive. Only this tab's
// read endpoint is stubbed. No example can be written to a personal log.
async function historyTest(home, example) {
  const days = Array.from({length: 12}, (_, i) => ({
    ...example,
    clip: (i + 1).toString(16).padStart(32, '0'),
    date: '2025-01-' + String(i + 1).padStart(2, '0'),
    drill: 'repeat', practice: 'new', signature: [], framing: []
  }))
  let revision = 1
  await home.route(root + 'season', route => route.fulfill({
    json: {days, unreadable: 0, revision: String(revision).repeat(64)}
  }))
  await home.click('#tabHistory')
  await home.click('#historySummary')
  await home.waitForSelector('#historyChart circle')
  const earlier = home.locator('#historyEarlier')
  const check = home.locator('#historyConfirm')
  assert.equal(await earlier.locator('option').count(), 11)
  await check.check()
  assert.match(await home.innerText('#historyContrast'), /overlap|重叠/)
  await earlier.selectOption({index: 3})
  assert.equal(await check.isChecked(), false)
  await check.check()
  const selected = await earlier.inputValue()
  const response = home.waitForResponse(r => r.url() === root + 'season')
  await home.click('#lang')
  await response
  await home.waitForFunction(() => !document.querySelector('#historyNote').textContent)
  assert.equal(await earlier.inputValue(), selected)
  assert.equal(await check.isChecked(), true)
  await home.click('#historyRange')
  assert.equal(await earlier.locator('option').count(), 5)
  assert.equal(await check.isChecked(), false)
  await fits(home)
  await check.check()
  revision++
  await home.click('#lang')
  await home.waitForFunction(() => !document.querySelector('#seasonHistory').open)
  assert.equal(await check.isChecked(), false)
}

// Exercise the real controls with one missing interval in the synthetic
// sample. The mock is local to this tab. It cannot register a personal run.
async function walkBack(ctx, sample, en) {
  const source = await (await ctx.request.get(sample.url())).text()
  const key = '<script type="application/json" id="sc-replay-v1">'
  const start = source.indexOf(key) + key.length, end = source.indexOf('</script>', start)
  const run = JSON.parse(source.slice(start,end))
  assert.ok(run.synthetic)
  delete run.synthetic
  const turn = run.turns.find(t => t.full)
  const a = turn.a + 10
  Object.assign(turn, {state:'candidate', full:false, gap:6, gaps:[[a,a+6]],
                        coverage:Math.round(100 * (1-6/(turn.b-turn.a)))})
  for (const row of run.frames.slice(a,a+6)) { row[3] = null; row[4] = null }
  run.valid -= 6
  const page = await ctx.newPage()
  const body = source.slice(0,start) + JSON.stringify(run).replaceAll('<','\\u003c') + source.slice(end)
  await page.route(root+'check-gap.html', route => route.fulfill({contentType:'text/html; charset=utf-8', body}))
  await page.goto(root+'check-gap.html'+(en?'#lang=en':''))
  await page.waitForFunction(() => document.getElementById('v').readyState >= 2)
  const inspect = async () => {
    await page.click('#reviewQuality')
    if (!await page.isVisible('#gapYes')) {
      await page.locator('#windowChecks').getByRole('button', {name: en ? /Check Turn .* slowly/ : /慢放核对/}).click()
    }
  }
  await inspect()
  await page.click('#gapYes')
  await page.check('#checkHere')
  assert.ok(await page.isChecked('#identity'))
  await inspect()
  await page.click('#gapNo')
  assert.ok(!await page.isChecked('#checkHere'))
  assert.ok(!await page.isChecked('#identity'))
  assert.equal(await page.locator('#windowChecks input:checked').count(), run.turns.filter(t => t.full).length)
  await page.close()
}

async function visit(browser, width, en) {
  const ctx = await browser.newContext({viewport: {width, height: 820}, serviceWorkers: 'block'})
  ctx.setDefaultTimeout(15000)
  ctx.on('page', page => page.on('pageerror', error => problems.push(error.message)))
  await ctx.route('**/*', route => {
    const href = route.request().url()
    if (href.startsWith(root) || /^(data|blob):/.test(href)) return route.continue()
    problems.push('Unexpected outbound request')
    return route.abort()
  })
  try {
    const home = await ctx.newPage()
    await home.goto(root)
    if (width === 1280 && !en) await pausedPicture(home)
    if (en) await home.click('#lang')
    const choose = home.getByRole('button', {name: en ? 'Choose ski video' : '选择滑雪视频', exact: true})
    assert.ok(await choose.evaluate(b => b.getBoundingClientRect().bottom <= innerHeight))
    await fits(home)
    await home.click('.sc-tools [data-guide]')
    const help = home.locator('#scGuide')
    await help.getByRole('searchbox').fill(en ? 'filming' : '拍摄')
    await help.locator('#scMatches button[data-key]').first().click()
    assert.equal(await help.getAttribute('data-chapter'), 'film')
    await fits(home)
    await home.keyboard.press('Escape')
    await help.waitFor({state:'hidden'})
    const sampleReady = ctx.waitForEvent('page')
    await home.getByRole('link', {name: en ? 'Try a sample' : '先看示例'}).click()
    const sample = await sampleReady
    await sample.waitForFunction(() => document.querySelector('#v')?.readyState >= 2)
    await sample.waitForFunction(() => +document.querySelector('#seek')?.value > 0)
    assert.match(await sample.innerText('#local'), en ? /synthetic/i : /合成/)
    await fits(sample)
    await sample.click('#tabSeason')
    assert.ok(await sample.isDisabled('#saveBook'))
    if (width < 500) {
      // A first-time skier may head straight to the exercise.
      await sample.click('#tabPlan')
      const compare = sample.locator('#planAction')
      assert.equal(await compare.innerText(), en ? 'Compare three runs' : '对比三次滑行')
      assert.ok(await compare.evaluate(b => b.getBoundingClientRect().bottom <= innerHeight))
      await compare.click()
      assert.ok(await sample.isVisible('#season'))
    } else {
      await sample.click('#tryDemo')
    }
    const title = () => sample.innerText('#resultTitle')
    const three = en ? /Both gaps/i : /两次用时差都比/
    assert.doesNotMatch(await title(), three)
    await sample.click('#thirdTitle')
    assert.ok(await sample.isHidden('#thirdVideo'))
    await sample.check('#thirdConfirm')
    assert.match(await title(), three)
    await fits(sample)
    // The current run joins the two earlier examples on export.
    assert.equal(await sample.locator('#timeline article').count(), 2)
    await sample.selectOption('#practice', 'hard')
    assert.match(await sample.innerText('#assignment'), en ? /shorten/i : /缩短/)
    await sample.selectOption('#pitch', 'moderate')
    assert.match(await title(), en ? /No earlier/ : /没有更早/)
    assert.equal(await sample.inputValue('#practice'), 'new')
    assert.ok(!await sample.isChecked('#thirdConfirm'))
    await sample.click('#lang')
    assert.equal(await sample.inputValue('#pitch'), 'moderate')
    await sample.selectOption('#pitch', 'gentle')
    await sample.check('#comparable')
    assert.doesNotMatch(await sample.innerText('#assignment'), /shorten|缩短/i)
    const ready = sample.waitForEvent('download')
    await sample.click('#saveBook')
    const log = JSON.parse(await fs.readFile(await (await ready).path(), 'utf8'))
    assert.equal(log.schema, 'ski-season-demo-1')
    assert.equal(log.days.length, 3)
    await fits(sample)
    await sample.click('#tabReview')
    const frame = Number(await sample.inputValue('#seek'))
    await sample.click('#next')
    await sample.waitForFunction(t => Number(document.querySelector('#seek').value) === t, frame + 1)
    if (width < 500) await walkBack(ctx, sample, en)
    await sample.close()
    await home.click('#tabHistory')
    await home.waitForSelector('#libraryList .empty')
    await fits(home)
    await historyTest(home, log.days[0])
    assert.deepEqual(problems, [])
    console.log(width, en ? 'English' : 'Chinese', 'PASS')
  } finally {
    await ctx.close()
  }
}

async function main() {
  const browser = await chromium.launch({channel: process.env.SKICOACH_TEST_CHANNEL || 'chrome'})
  try {
    for (const width of [1280, 320]) for (const en of [false, true]) {
      await visit(browser, width, en)
    }
  } finally {
    await browser.close()
  }
}
main().catch(error => { console.error(error, problems); process.exitCode = 1 })
"""


def main() -> int:
    with tempfile.TemporaryDirectory(prefix='skicoach-ui-') as tmp:
        app.OUTPUT = Path(tmp) / 'reports'
        app.season = app.SeasonStore(Path(tmp) / 'archive', app.OUTPUT)
        with app.ThreadingHTTPServer(('127.0.0.1', 0), app.Handler) as host:
            worker = threading.Thread(target=host.serve_forever, daemon=True)
            worker.start()
            try:
                url = f'http://127.0.0.1:{host.server_port}/{app.token}/'
                return subprocess.run(['node', '-', url], input=CHECK, text=True).returncode
            finally:
                host.shutdown()
                worker.join()


if __name__ == '__main__':
    raise SystemExit(main())
