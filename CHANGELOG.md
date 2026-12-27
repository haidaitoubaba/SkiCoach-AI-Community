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
