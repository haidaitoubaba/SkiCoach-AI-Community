// Optional desktop fallback. The HTTPS deployment uses the normal dist files.
// No service worker, server, URL parameters containing data or CDN needed.
import { createHash } from 'node:crypto'
import { readFile, writeFile, mkdir, readdir } from 'node:fs/promises'
import { resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const web = fileURLToPath(new URL('../', import.meta.url))
const target = resolve(process.argv[2] ?? resolve(web, 'portable'))
const read = (name) => readFile(resolve(web, 'dist', name))
const base64 = async (name) => (await read(name)).toString('base64')
const text = async (name) => (await read(name)).toString('utf8')
const data = {}
const engineFiles = (await readdir(resolve(web, 'dist'))).filter((n) => /^(engine|cpu|pose|person)(-[a-h])?\.(wasm|onnx)$/.test(n))
if (engineFiles.length < 3) throw Error('Build the site first')
for (const name of [...engineFiles, 'scan.js', 'licenses.txt']) {
  data[name] = await base64(name)
}
data.engineFiles = engineFiles
const script = await text('app.js')
const manual = await text('manual.js')
const css = await text('app.css')
const mark = await base64('mark.svg')
const markNight = await base64('mark-night.svg')

// This function is serialized into the standalone document. Create large model
// blobs only when the user chooses automatic analysis. The exact standard worker
// source is reused with a private URL resolver for the four packaged resources.
function prepare() {
  const assets = JSON.parse(document.getElementById('ski-package').textContent)
  document.getElementById('ski-package').remove()
  function bytes(name) {
    const s = assets[name]
    delete assets[name]
    if (typeof Uint8Array.fromBase64 === 'function') return Uint8Array.fromBase64(s)
    const raw = atob(s),
      out = new Uint8Array(raw.length)
    for (let i = 0; i < raw.length; i++) out[i] = raw.charCodeAt(i)
    return out
  }
  const blob = (parts, type) => URL.createObjectURL(new Blob(parts, { type }))
  const license = blob([bytes('licenses.txt')], 'text/plain;charset=utf-8')
  let url
  // Some browsers cannot read a File transferred to a blob worker from a
  // file: page. Request bounded byte ranges over a dedicated local port.
  // The original remains in the window. There is no server or full-file copy.
  function localSource(file) {
    const { port1, port2 } = new MessageChannel()
    port1.onmessage = async ({ data: { id, start, end } }) => {
      try {
        if (
          !Number.isSafeInteger(start) ||
          !Number.isSafeInteger(end) ||
          start < 0 ||
          end < start ||
          end > file.size
        )
          throw Error('Invalid range')
        const buffer = await file.slice(start, end).arrayBuffer()
        port1.postMessage({ id, buffer }, [buffer])
      } catch {
        port1.postMessage({ id, error: true })
      }
    }
    return { size: file.size, port: port2, close: () => port1.close() }
  }
  function attachFile() {
    const analyze = self.onmessage
    self.onmessage = (event) => {
      const data = event.data
      if (data?.event === 'start' && data.port) {
        const port = data.port
        let id = 0
        const pending = new Map()
        port.onmessage = ({ data: r }) => {
          const op = pending.get(r.id)
          if (!op) return
          pending.delete(r.id)
          if (r.error) op.reject(Error('Read failed'))
          else op.resolve(r.buffer)
        }
        const read = (start, end) =>
          new Promise((resolve, reject) => {
            pending.set(++id, { resolve, reject })
            port.postMessage({ id, start, end })
          })
        class LocalFile extends Blob {
          get size() {
            return data.size
          }
          slice(first = 0, stop = data.size) {
            const end = Math.min(stop, data.size)
            return {
              arrayBuffer: () => read(first, end),
              stream: () =>
                new ReadableStream({
                  async pull(controller) {
                    if (first >= end) {
                      controller.close()
                      return
                    }
                    const next = Math.min(first + 256 * 1024, end)
                    controller.enqueue(new Uint8Array(await read(first, next)))
                    first = next
                  }
                })
            }
          }
        }
        data.file = new LocalFile()
      }
      return analyze(event)
    }
  }
  function worker() {
    if (url) return url
    const js = 'text/javascript'
    // File documents have opaque origins in several engines. Keep the model
    // bytes inside the worker itself instead of fetching cross-origin blobs.
    const files = {}
    for (const name of assets.engineFiles) {
      files[name] = assets[name]
      delete assets[name]
    }
    const prefix = [
      '(()=>{',
      'const assets=' + JSON.stringify(files) + ';',
      bytes.toString() + ';',
      'const NativeURL=globalThis.URL;',
      'class URL extends NativeURL {constructor(file,base){',
      'super(file,base===location.href?"file:///packaged/":base);',
      '}}',
      'URL.createObjectURL=NativeURL.createObjectURL.bind(NativeURL);URL.revokeObjectURL=NativeURL.revokeObjectURL.bind(NativeURL);',
      'const fetch=async input=>{ const url=new URL(input);',
      'const name=url.pathname.slice("/packaged/".length);',
      'if(url.href!=="file:///packaged/"+name || !Object.hasOwn(assets,name)) throw Error("Unknown local asset");',
      'return new Response(bytes(name)); };\n'
    ].join('')
    url = blob([prefix, bytes('scan.js'), '\n;(', attachFile.toString(), ')();\n})();'], js)
    return url
  }
  const picture = (name) => 'data:image/svg+xml;base64,' + document.getElementById(name).textContent
  globalThis.skiBundle = { worker, license, localSource, mark: picture('ski-mark'), markNight: picture('ski-mark-night') }
}
async function standalone(template, file, body, assets) {
  if (/<\/script/i.test(body) || /<\/style/i.test(css)) throw Error('Unsafe closing tag in assembled code')
  const digest = createHash('sha256').update(body).digest('base64')
  const executable = template === 'index' ? " blob: 'wasm-unsafe-eval'" : ''
  const policy =
    "default-src 'none'; script-src 'sha256-" +
    digest +
    "'" +
    executable +
    "; style-src 'unsafe-inline'; img-src blob: data:; media-src blob:; worker-src blob:; connect-src blob:; base-uri 'none'; form-action 'none'; object-src 'none'; frame-src https://www.youtube-nocookie.com https://player.vimeo.com"
  const index = (await text(template + '.html'))
    .replace(/content="default-src [^"]+"/, () => 'content="' + policy + '"')
    .replace('href="./mark.svg"', 'href="data:image/svg+xml;base64,' + mark + '"')
    .replace(/\s*<link rel="(apple-touch-icon|manifest)"[^>]*>/g, '')
    .replace(/<link rel="stylesheet" href="\.\/app\.css"\s*\/?>/, () => '<style>' + css + '</style>')
    .replace(/<script src="\.\/(?:app|manual)\.js" defer><\/script>/, '')
    .replace(
      '</body>',
      () =>
        '<script id="ski-mark" type="text/plain">' + mark + '</script><script id="ski-mark-night" type="text/plain">' + markNight + '</script>' +
        '<script id="ski-package" type="application/json">' +
        JSON.stringify(assets) +
        '</script>\n<script>' +
        body +
        '</script>\n</body>'
    )
  if (
    index.includes('src="./') ||
    index.includes('href="./app.css"') ||
    !index.includes('<style>') ||
    !index.includes('id="ski-package"')
  )
    throw Error('Review standalone template')
  await writeFile(resolve(target, file), index)
  console.log('Wrote ' + file + ' • ' + Buffer.byteLength(index) + ' bytes')
}
await mkdir(target, { recursive: true })
const body =
  '(' +
  prepare.toString() +
  ')();\nif(location.search==="?manual"){\n' +
  manual +
  '\n}else{\n' +
  script +
  '\n}\n'
await standalone('index', 'TurnPeek-3.4.html', body, data)
// The independent manual has no analysis engine, video or tracking data.
function prepareManual() {
  const tag = document.getElementById('ski-package')
  const bytes = Uint8Array.from(atob(JSON.parse(tag.textContent)), (c) => c.charCodeAt(0))
  tag.remove()
  const license = URL.createObjectURL(new Blob([bytes], { type: 'text/plain;charset=utf-8' }))
  globalThis.skiBundle = { license, app: './TurnPeek-3.4.html' }
}
await standalone(
  'manual',
  'TurnPeek-Manual.html',
  '(' + prepareManual.toString() + ')();\n' + manual + '\n',
  data['licenses.txt']
)
