import { T, h, get, icon, button, helpButton, singleFile } from './ui.js'

export function message(code) {
  const map = {
    format: T(
      '这里打不开这段视频。请在相册确认原片能播放，或另存原速 H.264 的 MP4 副本再试。',
      'This video could not play. Check the original in your library or try a normal-speed MP4 with H.264.'
    ),
    size: T(
      '画面尺寸无法处理。请在设备上另存 720p 或 1080p 副本。',
      'The frame size is unsupported. Try a local 720p or 1080p copy.'
    ),
    duration: T(
      '请选 1–60 秒的连续画面，结束时间需要在开始之后。',
      'Choose a continuous section of 1–60 seconds. The end must follow the start.'
    ),
    point: T(
      '没有持续跟上这个人。试试更清楚的一帧，点上衣中间，或清除选点重试。',
      'We lost this skier. Tap the middle of the jacket in a clearer frame or clear the point and retry.'
    ),
    seed: T(
      '选中的人不在当前时段。请扩大时段、重新点选或清除选点。',
      'Your selection falls outside this clip. Extend the range, choose again or clear the point.'
    ),
    model: singleFile
      ? T(
          '内置模型未能启动。请用新版电脑浏览器重新打开完整文件，或手动计时。',
          'The built-in model could not start. Reopen the entire file in a current desktop browser or use manual timing.'
        )
      : T(
          '动作模型下载失败（D1）。请联网重试，或在页底「离线使用」检查文件。',
          'Model download failed (D1). Retry online or check files under Use offline.'
        ),
    runtime: T(
      '分析引擎未能启动（E1）。到页底「离线使用」检查更新，再重新打开网页。如果文件已准备，可先手动计时。',
      'The analysis engine could not start (E1). Check for updates under Use offline and reopen the page. If files are ready, try manual timing.'
    ),
    compile: T(
      '模型已下载，手机或电脑未能启动它（E2）。关闭多余标签页后重试，或先手动计时。无需再下载。',
      'The model downloaded but could not start (E2). Close other tabs and retry or mark turns manually. No new download is needed.'
    ),
    integrity: T(
      '模型文件不完整。请重新加载页面或更新离线文件。',
      'Model files did not pass verification. Reload or update the offline files.'
    ),
    browser: T(
      '浏览器无法运行本地模型。请用新版浏览器单独打开网页，或改用手动计时。',
      'Local analysis is unavailable. Try the full page in a current browser or use manual timing.'
    ),
    decode: T(
      '这一段无法连续读取。缩短时段或换用原速 MP4 视频，也可以手动计时。',
      'This section did not decode consistently. Trim it, try an MP4 or mark turns by hand.'
    ),
    timeout: T(
      '处理没有继续。缩短到 10–20 秒并保持网页在前台，或用手动计时。',
      'Analysis stalled. Try 10–20 seconds with this tab active or use manual timing.'
    ),
    readings: T(
      '无法完成本次读数。请改选单一机位的短片，或手动标记。',
      'We could not finish reading the clip. Try a short single view or mark turns by hand.'
    ),
    identify: T(
      '本机无法核对文件。请在独立的 HTTPS 页面使用原片。',
      'This browser cannot identify the file. Open the original clip on a standalone HTTPS page.'
    ),
    relink: T(
      '这份文件与记录不一致。请选原始文件，剪辑版或转码版不能关联。',
      'The file does not match. Choose the exact original, without trims or re-encoding.'
    ),
    date: T('请填写真实拍摄日期，最晚为今天。', 'Choose a valid filming date up to today.'),
    large: T(
      '此浏览器无法留存大文件。取消勾选整段原片，保留计时或关键画面。',
      'This browser cannot keep this large file. Deselect the full clip and keep timing or stills.'
    ),
    storage: T(
      '这次未能读写本机记录。请检查浏览器存储，或取消保存原片再试。',
      'Local storage is unavailable. Check browser storage or retry without saving the video.'
    ),
    stale: T(
      '另一页更新了雪季记录。本次还没保存。请刷新记录再核对。',
      'Another tab changed this season. This change was not saved. Refresh the records and check again.'
    ),
    quota: T(
      '本机空间不足。取消勾选截图和原片，再只保存数据。',
      'Not enough storage. Deselect stills and video to save just the data.'
    ),
    photo: T(
      '关键画面没有保存。请取消勾选截图再试。',
      'Could not save stills. Try again with stills turned off.'
    ),
    card: T(
      '练习卡没有导出。可先截图保存练习文字。',
      'The card could not be exported. You can take a screenshot of the drill.'
    ),
    backup: T(
      '数据格式或内容无法核实。请用网页版 3.0 到 3.4 导出的完整 JSON，最多 20 MB。现有记录不变。',
      'Data could not be verified. Choose a complete Web 3.0 to 3.4 JSON export up to 20 MB. Existing records are unchanged.'
    ),
    conflict: T(
      '同一原片已有不同记录。未覆盖任何内容，请核对备份。',
      'This original already has a different record. Check the backup. Nothing was overwritten.'
    ),
    duplicate: T(
      '疑似重复滑行，未保存。请选另一趟录像。',
      'Possible duplicate. Choose a different run. No changes were saved.'
    ),
    full: T(
      '本机已到 500 条上限。先导出备份，再整理记录。',
      'This browser has reached 500 entries. Back up before removing any.'
    ),
    offline: T(
      '没能确认离线文件。请在联网时用系统浏览器单独打开此网址，确认有存储空间后再试。',
      'Offline files could not be verified. Open this address directly in your browser while online and check storage.'
    ),
    failed: T(
      '操作没有完成。请检查原片或浏览器设置后重试。',
      'This action did not finish. Check the clip and browser settings, then retry.'
    )
  }
  return map[code] || map.failed
}
export const overlay = document.createElement('dialog')
overlay.setAttribute('aria-labelledby', 'modal-title')
overlay.className = 'overlay'
const flash = document.createElement('div')
flash.className = 'flash'
flash.setAttribute('role', 'status')
flash.hidden = true
document.body.append(overlay, flash)
let timer, returnFocus
export function clearNotice() {
  clearTimeout(timer)
  flash.hidden = true
  flash.textContent = ''
}
export function notice(msg) {
  clearNotice()
  flash.hidden = false
  flash.textContent = msg
  timer = setTimeout(clearNotice, 5000)
}
export function dismiss() {
  if (overlay.open) overlay.close()
}
export function pop({ title, body, kind = 'normal', locked = false }) {
  if (!overlay.open) returnFocus = document.activeElement
  overlay.dataset.kind = kind
  overlay.dataset.locked = String(locked)
  overlay.innerHTML =
    '<div class="dialog-head"><h2 id="modal-title" tabindex="-1">' +
    h(title) +
    '</h2>' +
    (locked
      ? ''
      : button('dismiss', icon('close', 23), 'close', null, 'aria-label="' + T('关闭', 'Close') + '"')) +
    '</div><div class="dialog-body">' +
    body +
    '</div>'
  if (!overlay.open) overlay.showModal()
  overlay.scrollTop = 0
  get('#modal-title').focus({ preventScroll: true })
}
overlay.addEventListener('cancel', (e) => {
  if (overlay.dataset.locked === 'true') e.preventDefault()
})
overlay.addEventListener('click', (e) => {
  if (e.target !== overlay || overlay.dataset.locked === 'true') return
  const r = overlay.getBoundingClientRect()
  if (e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom) dismiss()
})
overlay.addEventListener('close', () => {
  if (overlay.open) return
  overlay.innerHTML = ''
  if (returnFocus?.isConnected) returnFocus.focus({ preventScroll: true })
  returnFocus = null
})
export function errorPanel(code) {
  pop({
    title: T('未能完成', 'Could not finish'),
    body:
      '<p>' +
      h(message(code)) +
      '</p><div class="actions">' +
      button('dismiss', T('返回', 'Go back'), 'btn') +
      (code === 'stale'
        ? button('refresh', T('刷新记录', 'Refresh records'), 'btn primary', 'repeat')
        : helpButton(code === 'backup' ? 'save' : 'trouble', T('查看帮助', 'See help'))) +
      '</div>'
  })
}
