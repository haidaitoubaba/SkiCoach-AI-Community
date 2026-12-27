# Set up Ski Coach on an Apple Silicon Mac

[简体中文](#在-apple-芯片-mac-上准备-ski-coach) · [Use the analyzer](quick.md)

1. Extract the full source ZIP to a writable folder on your Mac. Keep the files together. Install [uv](https://docs.astral.sh/uv/getting-started/installation/) if you do not have it.
2. Connect to the internet and double-click **SkiCoach.command**. A Terminal window checks Python 3.12 and the required libraries, then verifies the Google pose model. The first launch may download Python, dependencies and the 31 MB model. The first font cache may take a little time. No Codex account, API key or footage upload is needed.
3. Keep Terminal open. If the browser does not appear, copy the local address printed at step 3 into the browser on the same Mac. Choose a video and run the analysis. Open the saved HTML in `02_Video_Analysis/Auto`. Press Control+C in Terminal to stop the app.

### Troubleshooting

- **The launcher cannot open.** Confirm that you extracted the full project and trust its source. Check your Mac's security prompt or ask the administrator of a managed device. If the launcher lost its executable permission, open Terminal in the extracted folder and run `zsh SkiCoach.command`.
- **Python or library installation failed.** Check available disk space, connectivity and your uv installation. Reopen the launcher. It checks package versions, loads the key libraries and runs FFmpeg. Any replacement is tested in a separate folder first.
- **Model download or verification failed.** Check connectivity and retry. You can also supply a local copy of Pose Landmarker Heavy v1. The checksum in `06_Analysis_Engine/model.sha256` must match. A valid installed copy is reused. If a repair succeeds, the previous files remain in hidden `.work-previous-*` folders inside `06_Analysis_Engine`. Your videos and reports are unaffected.
- **Working offline.** After setup, open the same folder again. The local analyzer can run offline while the runtime and model are present. External links and sharing still require a connection.

Optional commands from the extracted folder, in order of purpose — prepare without starting the browser, launch offline, or prepare with an existing model and cached dependencies.

```sh
./SkiCoach.command --setup-only
./SkiCoach.command --offline
./SkiCoach.command --offline --setup-only --model "/path/to/pose.task"
```

## 在 Apple 芯片 Mac 上准备 Ski Coach

[English](#set-up-ski-coach-on-an-apple-silicon-mac) · [分析操作说明](quick.md)

1. 将整个源码压缩包解压到 Mac 上可写的文件夹，保持目录结构。如果尚未安装 [uv](https://docs.astral.sh/uv/getting-started/installation/)，请先安装。
2. 首次联网双击 **SkiCoach.command**。终端会检查 Python 3.12 和所需依赖，再校验 Google 姿态模型。首次启动可能需要下载 Python、依赖和约 31 MB 的模型。第一次准备字体缓存可能需要一些时间。无需 Codex 账号、API 密钥或上传录像。
3. 保持终端打开。若浏览器没有自动打开，请把第 3 步显示的本机网址复制到同一台 Mac 的浏览器。选择视频，运行分析后即可在 `02_Video_Analysis/Auto` 打开已保存的 HTML。完成后回到终端按 Control+C 退出。

### 常见问题

- **启动器打不开。** 确认已解压全部文件并核实下载来源。查看系统安全提示，受管理的设备请咨询管理员。若解压时丢失执行权限，可在解压目录打开终端，运行 `zsh SkiCoach.command`。
- **Python 或依赖安装失败。** 检查磁盘空间、网络和 uv 安装，再次打开启动器。程序会检查依赖版本，加载关键组件并试运行 FFmpeg。需要修复时，会先在独立目录里安装并验证。
- **模型下载或校验失败。** 检查网络并重试，也可以指定已有的 Pose Landmarker Heavy v1 文件。校验值必须与 `06_Analysis_Engine/model.sha256` 一致。已安装的有效模型会直接复用。修复成功后，旧文件保留在 `06_Analysis_Engine` 下的隐藏目录 `.work-previous-*` 内。录像与报告不受影响。
- **离线使用。** 完成准备后从原文件夹启动，只要运行环境和模型仍有效，就可以离线分析。外部链接与分享仍需联网。

在解压目录中按需选择下面一条命令。三条命令依次用于仅准备环境、离线启动、使用本地模型及缓存依赖离线准备。

```sh
./SkiCoach.command --setup-only
./SkiCoach.command --offline
./SkiCoach.command --offline --setup-only --model "/path/to/pose.task"
```
