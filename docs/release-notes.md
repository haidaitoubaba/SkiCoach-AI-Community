[English](#user-content-english) · [简体中文](#user-content-chinese)

<a name="english"></a>

## SkiCoach AI Community v2.1.0 · English

Turn a ski clip into an interactive replay on your Apple silicon Mac. Follow the skier, pause on a turn or add your own demonstration clip to compare the same phase side by side. Analysis runs on your Mac without a Codex subscription or API key.

**[Download SkiCoach-AI-Community-v2.1.0-source.zip](https://github.com/haidaitoubaba/SkiCoach-AI-Community/releases/download/v2.1.0/SkiCoach-AI-Community-v2.1.0-source.zip)**

Choose the named ZIP above. It contains the source and a Mac launcher. You can skip the manifest, checksums and GitHub’s generic source archives. There is no standalone Mac installer.

### Start your first review

1. Extract the ZIP into a writable folder. If you use 2.0, keep your existing training folder and unpack 2.1 separately.
2. Install **uv** following the [Mac setup guide](https://github.com/haidaitoubaba/SkiCoach-AI-Community/blob/v2.1.0/docs/setup.md). Double-click `SkiCoach.command` and keep Terminal open. First setup needs internet access for Python, dependencies and the pose model.
3. In the local browser page, choose a short MP4, MOV or M4V clip (up to 1 GB per file). When several skiers appear, pause on a clear frame and click your skier. Optionally add a different demo clip with linked turns.
4. Select **Analyze and create report**. Open the result in your browser. You can reopen the HTML file in `02_Video_Analysis/Auto` after closing the launcher.

### What to check

In a comparison, check which turns were selected. You can adjust A and B turn boundaries in seconds and rerun the comparison. When the footage allows it, compare shin tilt, leg extension and turn shape. Camera views and pairings are estimates. Match camera views and turn sizes. Occlusion can hide turns or leave measurements blank. Shin tilt and leg extension are two-dimensional cues. A single camera cannot measure ski edge angle, exact edge change, speed on snow or foot pressure. Detailed coaching observations and journal entries require separate review.

Bring your own videos. Setup downloads the model separately. Reports embed images from your clips. Check for bystanders and permission to share the demo before forwarding a report.

[简体中文](#user-content-chinese)

---

<a name="chinese"></a>

## SkiCoach AI Community v2.1.0 · 简体中文

在搭载 Apple 芯片的 Mac 上，选一段滑雪录像就能生成可交互回看的报告。你可以跟踪滑雪者、暂停查看某个弯，也可以加入自己的示范片，逐阶段并排对照。分析在本机完成，无需 Codex 订阅或 API 密钥。

**[下载 SkiCoach-AI-Community-v2.1.0-source.zip](https://github.com/haidaitoubaba/SkiCoach-AI-Community/releases/download/v2.1.0/SkiCoach-AI-Community-v2.1.0-source.zip)**

选上面这个带版本号的 ZIP 即可。里面有源码和 Mac 启动器。普通用户可以跳过清单、校验文件和 GitHub 默认生成的源码压缩包。本版没有独立的 Mac 安装程序。

### 第一次使用

1. 将 ZIP 解压到可以写入的文件夹。已使用 2.0 的用户请保留原训练目录，将 2.1 解压到新目录。
2. 按[Mac 安装指南](https://github.com/haidaitoubaba/SkiCoach-AI-Community/blob/v2.1.0/docs/setup.md)准备好 **uv**。双击 `SkiCoach.command`，保持终端窗口开启。首次准备需要联网下载 Python、依赖和姿态模型。
3. 在浏览器打开的本机页面选择 MP4、MOV 或 M4V 短片，每个文件不超过 1 GB。多人同框时，先暂停到清晰的画面，再点选自己。也可以另选一段有连续转弯的示范片。
4. 点击**一键分析并生成报告**。在浏览器中打开结果。关闭启动器后，仍可到 `02_Video_Analysis/Auto` 重新打开 HTML 文件。

### 怎样看结果

对照时先核对选中的转弯。可以按秒调整 A 和 B 的转弯边界，重新分析。画面足够清晰时，可对比小腿倾斜、双腿伸展和弯形。视角和弯次配对为自动估计，尽量选择机位、弯幅相近的片段。遮挡可能导致漏弯或读数缺失。小腿倾斜和双腿伸展只能提供二维画面线索。单机位无法测出真实刃角、准确换刃时刻、雪面速度或脚底压力。详细教练评语和训练档案需另行复核。

请自备录像，启动器会单独下载模型。报告包含所选录像的画面。转发前请检查是否拍到旁人，并确认可以分享示范片。

[English](#user-content-english)
