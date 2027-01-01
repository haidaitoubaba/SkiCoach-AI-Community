import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'

// Social sites ignore relative picture addresses and show a bare link instead.
test('each page names a full-size picture for link previews', () => {
  const jpg = readFileSync(new URL('../share.jpg', import.meta.url))
  assert.ok(jpg.length < 600000, 'Keep share.jpg under 600 KB so every site accepts it.')
  for (const page of ['index.html', 'manual.html']) {
    const html = readFileSync(new URL('../' + page, import.meta.url), 'utf8')
    assert.match(html, /property="og:image" content="https:\/\/[^"]+\/share\.jpg"/, page + ' needs og:image with the full https address.')
    assert.match(html, /name="twitter:card" content="summary_large_image"/, page + ' needs the large picture card.')
  }
})
