import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'

// The interface starts in English. Chinese is a choice the person makes.
const load = async (stored, tag) => {
  Object.defineProperty(globalThis, 'localStorage', { configurable: true, value: { getItem: () => stored, setItem() {} } })
  return import('../src/ui.js?language=' + tag)
}
test('the first visit is in English and a saved choice of Chinese is kept', async () => {
  assert.equal((await load(null, 'first')).T('中', 'en'), 'en')
  assert.equal((await load('en', 'english')).T('中', 'en'), 'en')
  assert.equal((await load('zh', 'chinese')).T('中', 'en'), '中')
})
test('the pages declare English before any script runs', () => {
  for (const page of ['index.html', 'manual.html']) assert.match(readFileSync(new URL('../' + page, import.meta.url), 'utf8'), /<html lang="en">/)
})
test('sentences of the English diagnosis are separated by a space', () => {
  const view = readFileSync(new URL('../src/lesson-view.js', import.meta.url), 'utf8')
  assert.ok(!view.includes("parts.join('')"), 'Join the diagnosis sentences with a space in English: parts.join(T(\'\', \' \')).')
})
