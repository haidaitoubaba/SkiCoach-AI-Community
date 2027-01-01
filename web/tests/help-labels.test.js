import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync, readdirSync } from 'node:fs'

// The help and the user manual are both built from guide.js. Every button or
// heading they name in quotes must exist in the app, in both languages, so a
// renamed or removed control cannot stay in the help unnoticed.
// When this fails: update the wording in src/guide.js to match the app, or,
// if the quoted words are not a control, add them to `notControls` below.
const dir = new URL('../src/', import.meta.url)
const guide = readFileSync(new URL('guide.js', dir), 'utf8')
const app = readdirSync(dir)
  .filter((f) => /\.(js|tpl)$/.test(f) && f !== 'guide.js')
  .map((f) => readFileSync(new URL(f, dir), 'utf8'))
  .join('\n')
// Names from the phone's own system, and words quoted for another reason.
const notControls = new Set(['照片', '我的 iPhone', '选取文件', '查看更多', '添加到主屏幕', '作为网页 App 打开', '添加', '更多', '安装并创建快捷方式', '安装'])
const quoted = (text, open, close) => [...text.matchAll(new RegExp(open + '([^' + open + close + ']{2,24})' + close, 'g'))].map((m) => m[1])

test('every control the help names in quotes exists in the app', () => {
  const names = new Set([...quoted(guide, '“', '”'), ...quoted(guide, '「', '」')])
  assert.ok(names.size > 20, 'Too few quoted controls were found, so this check is not reading the help correctly.')
  const missing = [...names].filter((n) => !notControls.has(n) && !app.includes(n))
  assert.deepEqual(missing, [], 'The help names controls the app no longer has: ' + missing.join(' / '))
})
test('the help does not describe tools that were removed', () => {
  for (const gone of ['详细数据和工具', '详细角度', '示范对照', '练习库', '六日计划', '复盘档案', '导出回放', '第二套关节', '更多工具', '查看真人示范', '练习卡', 'pose.json', 'Details and tools', 'More tools', 'six-day', 'review archive'])
    assert.ok(!guide.includes(gone), 'The help still mentions “' + gone + '”, which the app no longer has.')
})
test('the help covers each of the four result tabs', () => {
  for (const tab of ['诊断', '逐弯', '角度', '对照', 'Diagnosis', 'Turns', 'Angles', 'Compare']) assert.ok(guide.includes(tab), 'The help never mentions the ' + tab + ' tab.')
})
