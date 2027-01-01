import { T, button } from './ui.js'
import { issue } from './math.js'

// Only Safari on iPhone and iPad reports false here: a page that is not running from a home-screen icon.
const inMobileSafari = navigator.standalone === false && navigator.maxTouchPoints > 0
const scope = new URL('./', location.href).href
const file = new URL('offline.js', scope).href
const ours = (reg) =>
  reg?.scope === scope && [reg.installing, reg.waiting, reg.active].some((w) => w?.scriptURL === file)
// Ask the active worker about its own build, never the newest cache name.
// A previous worker can still serve a complete version during an update.
function inspectWorker(worker, repair = false) {
  if (worker?.scriptURL !== file) return Promise.resolve(false)
  return new Promise((resolve) => {
    const { port1, port2 } = new MessageChannel()
    const finish = (ok) => {
      clearTimeout(timer)
      port1.close()
      resolve(ok)
    }
    const timer = setTimeout(() => finish(false), repair ? 150000 : 8000)
    port1.onmessage = (e) => finish(e.data?.ok === true)
    port1.onmessageerror = () => finish(false)
    try {
      worker.postMessage({ type: 'ski-check-offline', repair }, [port2])
    } catch {
      finish(false)
    }
  })
}
export async function offlinePanel() {
  if (!isSecureContext || !navigator.serviceWorker || !window.caches) throw issue('offline')
  const registration = await navigator.serviceWorker.getRegistration(scope)
  if (registration?.scope === scope && !ours(registration)) throw issue('offline')
  const registered = registration?.active?.scriptURL === file
  const ready = registered && (await inspectWorker(registration.active))
  const incomplete = registered && !ready
  const title = incomplete
    ? T('离线文件不完整或未能核实', 'Offline files need checking')
    : ready
      ? T('已准备离线文件', 'Offline files are ready')
      : T('离线使用', 'Use offline')
  const info = incomplete
    ? T(
        '请联网后点“修复离线文件”，再断网重新打开试一次。已保存的训练记录不会被替换。',
        'Reconnect and choose Repair offline files. Test again without a connection. Saved runs will stay in place.'
      )
    : ready
      ? T(
          '出发前先打开飞行模式，关掉再重新打开，确认能用。清除浏览器数据会移除离线文件。',
          'Before leaving, turn on airplane mode, close this and open it again to check. Clearing browser data will remove offline files.'
        )
      : T(
          '联网时把网页、手册和分析模型存到本机，约 75 MB。以后用同样的方式打开。视频要提前下载到本机。',
          'While connected, store the page, manual and model on this device, about 75 MB. Open it the same way later, and download your videos to this device first.'
        )
  return {
    title,
    body:
      '<p>' +
      info +
      '</p>' +
      (inMobileSafari
        ? '<p>' +
          T(
            '想从主屏幕图标使用，请先添加图标，再从图标里准备。图标和 Safari 的离线文件是分开的。',
            'To use the home screen icon, add it first and prepare the files there. The icon and Safari keep separate offline files.'
          ) +
          '</p>'
        : '') +
      '<p class="caption">' +
      T('离线文件不含你的视频和训练记录。', 'Your recordings and training history are separate.') +
      '</p><div class="actions">' +
      button(
        'install',
        incomplete
          ? T('修复离线文件', 'Repair offline files')
          : ready
            ? T('检查并更新', 'Check for updates')
            : T('准备离线文件', 'Prepare offline files'),
        'btn primary',
        'download'
      ) +
      (registered ? button('uninstall', T('移除离线文件', 'Remove offline files'), 'btn', 'trash') : '') +
      '</div>'
  }
}
export async function cacheOffline() {
  try {
    const reg = await navigator.serviceWorker.register(file, { scope, updateViaCache: 'none' })
    if (!ours(reg)) throw issue('offline')
    if (!reg.installing && !reg.waiting && reg.active) await reg.update()
    const worker = reg.installing || reg.waiting || reg.active
    if (!worker) throw issue('offline')
    await new Promise((resolve, reject) => {
      const finish = (ok) => {
        clearTimeout(timer)
        worker.removeEventListener('statechange', check)
        if (ok) resolve()
        else reject(issue('offline'))
      }
      const check = () => {
        if (worker.state === 'activated') finish(true)
        if (worker.state === 'redundant') finish(false)
      }
      const timer = setTimeout(() => finish(false), 150000)
      worker.addEventListener('statechange', check)
      check()
    })
    if (!(await inspectWorker(worker, true))) throw issue('offline')
  } catch {
    throw issue('offline')
  }
}
export async function removeOffline() {
  try {
    const reg = await navigator.serviceWorker.getRegistration(scope)
    if (!ours(reg) || !(await reg.unregister())) throw issue('offline')
    for (const name of await caches.keys())
      if (name.startsWith('ski-web-assets:' + scope + ':')) await caches.delete(name)
  } catch {
    throw issue('offline')
  }
}
