// Static build. Runtime assets are local files, never public CDN requests.
import { build } from 'esbuild'
import { createHash } from 'node:crypto'
import { mkdir, readFile, writeFile, readdir, lstat } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import path from 'node:path'

const root = fileURLToPath(new URL('../', import.meta.url))
const read = (name) => readFile(path.resolve(root, name))
const sha = (bytes) => createHash('sha256').update(bytes).digest('hex')
const files = new Map()
const put = (name, bytes) => files.set(name, bytes)
import { weights, url } from './models.mjs'

// Static hosts cap single files, so large assets are served in parts and
// reassembled and checked in the browser before use.
const PART = 14000000
const engine = {}
function parts(id, name, type, data) {
  const list = []
  for (let at = 0, n = 0; at < data.length; at += PART, n++) {
    const piece = data.subarray(at, at + PART)
    const file = name + (data.length > PART ? '-' + 'abcdefgh'[n] : '') + '.' + type
    put(file, piece)
    list.push([file, piece.length])
  }
  engine[id] = { parts: list, bytes: data.length, sha: sha(data) }
}
const runtime = await read('node_modules/onnxruntime-web/dist/ort-wasm-simd-threaded.asyncify.wasm')
if (sha(runtime) !== 'ca319e9539cd0f1e291cf56074760121eaf39650f5dbf84b6e52c07f4b2944ec')
  throw Error('Review changed runtime')
parts('runtime', 'engine', 'wasm', runtime)
// Safari's engine needs several gigabytes for the graphics-processor build,
// enough for a phone to reload the page. It gets the plain build instead.
const plain = await read('node_modules/onnxruntime-web/dist/ort-wasm-simd-threaded.wasm')
if (sha(plain) !== '4b884c203b0fa48d057be3332c65513ff85aa3c5bddd6946acc0fab7ecda001d') throw Error('Review changed runtime')
parts('plain', 'cpu', 'wasm', plain)
const pose = await weights('pose'),
  person = await weights('person')
if (sha(pose) !== '0499f525cb3bb39b471c588b686174ec93d776ccb19a910554b9ef77d6ebeb5a') throw Error('Unexpected pose weights')
if (sha(person) !== '82eb11270c423a0df2aaf7bb6bcb0e5411912ca286776e6cc721046e390098af') throw Error('Unexpected person weights')
parts('pose', 'pose', 'onnx', pose)
parts('person', 'person', 'onnx', person)
const result = await build({
  define:{'globalThis.__ENGINE__':JSON.stringify(engine)},
  absWorkingDir: root,
  entryPoints: { app: 'src/app.js', scan: 'src/scan.worker.js', manual: 'src/manual.js' },
  platform: 'browser',
  bundle: true,
  write: false,
  target: 'es2022',
  format: 'iife',
  outdir: 'dist',
  minify: true,
  legalComments: 'inline',
  loader: { '.tpl': 'text' }
})
for (const file of result.outputFiles) put(path.basename(file.path), file.contents)
for (const name of ['index.html', 'manual.html', 'app.css', 'mark.svg', 'mark-night.svg', 'icon.svg', 'icon-180.png', 'icon-512.png', 'app.webmanifest']) put(name, await read(name))
const notices = [
  await read('../LICENSE'),
  'ONNX Runtime Web v1.31.1, Microsoft Corporation. MIT License. https://github.com/microsoft/onnxruntime',
  await read('node_modules/onnxruntime-web/LICENSE').catch(() => ''),
  'RTMPose-m (body7, 256x192) and RTMDet-nano person detector, OpenMMLab MMPose project. Apache License 2.0. Original files from ' + url('pose') + ' and ' + url('person') + '. Weights are stored here as half floats.',
  await read('Apache-2.0.txt'),
  'Mediabunny v1.66.8 by Vanilagy. Unmodified source is available under MPL 2.0 at https://registry.npmjs.org/mediabunny/-/mediabunny-1.66.8.tgz',
  await read('node_modules/mediabunny/LICENSE')
]
put('licenses.txt', notices.join('\n\n'))
const manifest = Object.fromEntries([...files].map(([k, v]) => [k, sha(v)]))
// Only link previews on other sites read this picture, so it is added after the
// offline list is made and is not stored on the visitor's device.
put('share.jpg', await read('share.jpg'))
const worker = await read('src/offline.worker.js')
const pages = Object.fromEntries(
  ['index.html', 'manual.html'].map((name) => [name, files.get(name).toString('utf8')])
)
const cache = sha(JSON.stringify(manifest) + '\n' + worker).slice(0, 16)
put(
  'offline.js',
  'const HASHES=' +
    JSON.stringify(manifest) +
    ',BUILD="' +
    cache +
    '",PAGES=' +
    JSON.stringify(pages) +
    '\n' +
    worker
)
const dir = path.join(root, 'dist')
await mkdir(dir, { recursive: true })
if ((await lstat(dir)).isSymbolicLink()) throw Error('Use a local dist directory')
for (const entry of await readdir(dir, { withFileTypes: true })) {
  if (!entry.isFile() || !files.has(entry.name)) throw Error('Unexpected file in dist: ' + entry.name)
}
for (const [name, data] of files) await writeFile(path.join(dir, name), data)
console.log(
  'TurnPeek Web 3.4.0 • ' +
    cache +
    ' • ' +
    files.size +
    ' files • ' +
    [...files.values()].reduce((n, s) => n + Buffer.byteLength(s), 0) +
    ' bytes'
)
