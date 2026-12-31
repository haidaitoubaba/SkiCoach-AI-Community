import test from 'node:test'
import assert from 'node:assert/strict'
import { groups, defaultTiles, validTiles, placeTile } from '../src/measures.js'
import { channels } from '../src/kinematics.js'

test('the groups hold each of the 31 measures exactly once', () => {
  const listed = groups.flatMap((g) => g[5])
  assert.equal(listed.length, 31)
  assert.deepEqual(listed.slice().sort(), channels.slice().sort())
})
test('the fixed five start with lower minus trunk in place of whole-body lean', () => {
  assert.deepEqual(defaultTiles, ['ankleSpan', 'break', 'kneeL', 'kneeR', 'kneeSpan'])
})
test('a saved choice must be five different known measures', () => {
  assert.deepEqual(validTiles(['body', 'trunk', 'lower', 'kneeL', 'kneeR']), ['body', 'trunk', 'lower', 'kneeL', 'kneeR'])
  for (const bad of [null, 'x', ['body'], ['body', 'body', 'lower', 'kneeL', 'kneeR'], ['body', 'trunk', 'lower', 'kneeL', 'nope']])
    assert.deepEqual(validTiles(bad), defaultTiles)
})
test('placing a measure that is already shown trades the two places', () => {
  assert.deepEqual(placeTile(defaultTiles, 1, 'body'), ['ankleSpan', 'body', 'kneeL', 'kneeR', 'kneeSpan'])
  assert.deepEqual(placeTile(defaultTiles, 0, 'kneeSpan'), ['kneeSpan', 'break', 'kneeL', 'kneeR', 'ankleSpan'])
  assert.deepEqual(placeTile(defaultTiles, 7, 'body'), defaultTiles)
})
