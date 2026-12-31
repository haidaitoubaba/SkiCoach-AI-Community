'use strict'
// The post-release job has read access only. The owner's live run also calls
// the shared workstation verifier. Preview never requests a public release.
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const os = require('node:os')
const { createHash } = require('node:crypto')
const { execFileSync } = require('node:child_process')
const { chromium } = require(require.resolve('playwright-core', {
  paths: [__dirname, path.join(os.homedir(), '.local/share/weixi-ai/chrome-mcp')]
}))
const [version, digest, mode = '--live', fixture] = process.argv.slice(2)
assert(/^v\d+\.\d+\.\d+$/.test(version) && /^[a-f0-9]{64}$/.test(digest))
assert(['--live', '--ci', '--preview'].includes(mode))
const preview = mode === '--preview'
const repo = 'https://github.com/haidaitoubaba/SkiCoach-AI-Community'
const page = repo + '/releases/tag/' + version
const site = 'https://haidaitoubaba.github.io/turnpeek/'
const asset = repo + '/releases/download/' + version + '/SkiCoach-AI-Community-' + version + '-source.zip'
const help = repo + '/blob/' + version + '/docs/setup.md'
const selector = '[data-test-selector="body-content"]'
const languages = [['English', 'user-content-english'], ['简体中文', 'user-content-chinese']]

function previewPage() {
  const markdown = path.join(__dirname, '../docs/release-notes.md')
  const html = execFileSync('pandoc', ['-f', 'gfm', '-t', 'html', markdown], {encoding: 'utf8'})
  // Model GitHub's prefix in a local GFM rendering. The actual DOM must pass again on release.
  return '<meta charset="utf-8"><main data-test-selector="body-content" style="max-width:800px;margin:auto;line-height:1.5">' +
    html.replaceAll('<a name="', '<a name="user-content-') + '</main>'
}

async function checkPage(tab, width) {
  await tab.setViewportSize({width, height: 790})
  const response = await tab.goto(page, {waitUntil: 'domcontentloaded', timeout: 45000})
  assert(response.ok() && tab.url() === page, 'Wrong release URL or inaccessible release')
  const body = tab.locator(selector)
  await body.waitFor({state: 'visible'})
  const sections = await body.evaluate(root => {
    const sections = []
    for (const el of root.querySelectorAll('h2, a[href]')) {
      if (el.tagName === 'H2') sections.push({heading: el.innerText.trim(), urls: []})
      else if (sections.length && !el.hash) sections.at(-1).urls.push(el.href)
    }
    return sections
  })
  assert.deepEqual(sections, languages.map(([lang]) => ({
    heading: 'SkiCoach AI Community ' + version + ' · ' + lang, urls: [site, asset, help]
  })))
  for (const [label, id] of languages.slice().reverse()) {
    const links = body.getByRole('link', {name: label, exact: true})
    assert.equal(await links.count(), 2, 'Missing top or reciprocal link')
    const target = body.locator('[id="' + id + '"],[name="' + id + '"]')
    assert.equal(await target.count(), 1)
    for (const link of await links.all()) {
      await tab.evaluate(() => history.replaceState(null, '', location.pathname))
      await link.click({timeout: 10000})
      await tab.waitForFunction(id => {
        const anchor = document.getElementById(id) || document.getElementsByName(id)[0]
        const y = anchor.getBoundingClientRect().top
        return location.hash === '#' + id && y >= -70 && y < innerHeight * 0.85
      }, id, {timeout: 6000})
      assert.equal(tab.url(), page + '#' + id)
    }
    console.log(width, label, 'both destinations OK')
  }
}

async function run() {
  const browser = await chromium.launch({channel: 'chrome'})
  try {
    const ctx = await browser.newContext()
    if (preview) {
      console.log('LOCAL PREVIEW ONLY · simulated page and asset')
      const html = previewPage()
      await ctx.route('**/*', route => {
        if (route.request().url() === page) return route.fulfill({contentType: 'text/html', body: html})
        if (route.request().url() === asset) return route.fulfill({contentType:'application/zip', path:fixture})
        return route.abort()
      })
    }
    for (const width of [1280, 390]) {
      const tab = await ctx.newPage()
      await checkPage(tab, width)
      if (width === 1280) {
        let actual
        if (preview) {
          actual = await tab.evaluate(async url => {
            const r = await fetch(url)
            if (!r.ok) throw Error('Preview ZIP unavailable')
            const hash = await crypto.subtle.digest('SHA-256', await r.arrayBuffer())
            return Array.from(new Uint8Array(hash), n => n.toString(16).padStart(2,'0')).join('')
          }, asset)
        } else {
          const app = await ctx.request.get(site)
          assert(app.ok() && app.url() === site, 'Web app unavailable')
          const code = await (await ctx.request.get(site + 'app.js')).text()
          assert(code.includes(version.slice(1)), 'Web app is not at this version')
          const guide = await ctx.request.get(help)
          assert(guide.ok() && guide.url() === help, 'Versioned setup guide unavailable')
          const download = await ctx.request.get(asset, {timeout: 120000, maxRedirects: 8})
          assert(download.status() === 200 && download.url().startsWith('https:'))
          assert(!/text\/html/i.test(download.headers()['content-type'] || ''))
          actual = createHash('sha256').update(await download.body()).digest('hex')
        }
        assert.equal(actual, digest, 'ZIP digest differs from verified build')
        console.log('ZIP SHA-256 OK', digest)
      }
      await tab.close()
    }
  } finally {
    await browser.close()
  }
  if (mode === '--live') {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(),'ski-notes-'))
    const file = path.join(dir,'spec.json')
    try {
      fs.writeFileSync(file, JSON.stringify({page, assets: {[asset]: digest}}), {mode:0o600})
      const verifier = path.join(os.homedir(), '.local/share/weixi-ai/release-notes/verify.cjs')
      execFileSync(process.execPath, [verifier,file], {stdio:'inherit'})
    } finally {
      fs.rmSync(file,{force:true})
      fs.rmdirSync(dir)
    }
  }
}
run().catch(error => {console.error(error.message); process.exitCode = 1})
