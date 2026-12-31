# v3.4.0 · TurnPeek in the browser

- Open [TurnPeek](https://haidaitoubaba.github.io/turnpeek/) on a phone or computer, choose a ski video and press Start. It names your stage, says what is going well and ranks up to three things to practise, each with a drill. Videos stay on your device.
- The result is one video with four tabs: Diagnosis, Turns, Angles and Compare. Compare lines up two turns side by side with skeleton, marking and numbers.
- The interface starts in English in the browser and on the Mac. Switch to Chinese at the top right and the browser remembers it.
- The Mac launcher gains a guided start, an offline sample, turn time editing and a season log with backups. Reports skip turns it could not follow clearly.
- The earlier web preview address stays at 3.1 and is no longer updated. Export your records there and import them at the new address. [Web guide](web/README.md) · [Mac setup](docs/setup.md)

## v3.4.0 · 弯弯看网页版

- 在手机或电脑上打开[弯弯看](https://haidaitoubaba.github.io/turnpeek/)，选一段滑雪视频，点“开始”。它会告诉你在哪个阶段、哪些做得好，再排出最该练的最多 3 件事，每件配一个练习。视频不离开你的设备。
- 结果页是一个视频加四个标签：诊断、逐弯、角度、对照。对照把两个弯左右并排，都有骨架、标注和数字。
- 网页版和 Mac 版的界面默认是英文。点右上角换成中文，网页版会记住你的选择。
- Mac 启动器增加了上手引导、离线示例、调整转弯时间，以及可以备份的雪季记录。没有跟清楚的弯，报告会跳过。
- 以前的网页预览地址停在 3.1，不再更新。请在旧地址导出记录，再到新地址导入。[网页说明](web/README.md) · [Mac 安装](docs/setup.md)

# v2.1.0 · Local video analysis

- Launch a local review on Apple silicon with `SkiCoach.command`. Automatic analysis needs no Codex account. First setup downloads dependencies and a verified pose model.
- Review a single clip or compare turns against your own demo. Follow the same phase, edit turn boundaries, resize the skeleton overlay and check projected movement cues.
- Open saved HTML reports in `02_Video_Analysis/Auto`. Keep existing 2.0 journals in a separate folder. [Setup and recovery](docs/setup.md) · [Reading the estimates](docs/quick.md)

## v2.1.0 · 本机视频分析

- 在搭载 Apple 芯片的 Mac 上双击 `SkiCoach.command`。无需 Codex 账号即可自动分析。首次准备会下载依赖并校验姿态模型。
- 支持单片复盘，也可以加入自己的示范片对照转弯。逐阶段回放，修订转弯边界，缩放示范骨架，查看投影动作线索。
- 可在 `02_Video_Analysis/Auto` 重新打开 HTML。请单独保留 2.0 训练档案。[安装和恢复](docs/setup.md) · [如何理解测量结果](docs/quick.md)

# v2.0.0 · Community

First public source release. See README.md for installation, manual review steps and external pose data requirements.

社区版首次正式发布。安装方法、人工复核步骤及外部关键点要求见 README.zh-CN.md。

- Local bilingual reviews, tracking anchors, practice plans and turn cycles.
- Optional trajectory comparison using an independent external pose stream.
- Reproducible synthetic example with no camera footage or model files.
