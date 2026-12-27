# SkiCoach AI Community · 双板滑雪复盘

[English](README.md) · [Mac 安装](docs/setup.md) · [自动报告](docs/quick.md) · [版本记录](CHANGELOG.md)

## 在 Mac 上分析自己的录像

SkiCoach 2.1 可以自动跟踪滑雪者，生成中英文交互式 HTML 报告。请准备搭载 Apple 芯片的 Mac 和 **uv**。首次启动需要联网安装 Python、依赖和姿态模型。分析在本机完成，无需 Codex、API 密钥或云账号。

1. 将带版本号的源码 ZIP 解压到单独的可写目录，保留之前的训练文件夹。
2. 双击 `SkiCoach.command`，保持终端窗口开启。如遇问题，请看[安装和恢复指南](docs/setup.md)。
3. 选择一段 MP4、MOV 或 M4V 短片，每个文件不超过 1 GB。需要逐弯对照时，另选一段示范片。点击**一键分析并生成报告**。
4. 打开结果，或到 `02_Video_Analysis/Auto` 重新打开 HTML。报告包含录像画面，分享前请检查。

**单片分析**可自动跟踪、估计转弯并显示投影角度。**双片对照**可以逐阶段回放和调整示范骨架叠加。请核对跟踪对象和配对的弯次。如有遗漏，复制报告中的弯次列表到「手动补弯或调整边界」，按秒修改后重新分析。机位合适时可对比小腿倾斜、双腿伸展和弯形。遮挡与机位差异可能导致漏弯或读数不可靠。单机位无法测量真实刃角、准确换刃时刻或脚底压力。

## 可选的人工复核和训练档案

如需详细评语、训练计划、练习虚影和训练档案对比，请使用[独立的复核流程](skills/ski-coach/references/review.md)。需要检查跟踪、标注阶段和点杖窗口、填写双语评价。星级仅供复盘，不用于 CSIA 认证。

## 先试合成示例

无需上传视频、下载模型或登录账号。安装 Python 3.12 和 uv 后，在项目根目录执行下列命令。生成的 HTML 可在浏览器本地打开。示意图模拟两个弯，第二弯故意加入 11 帧脚踝偏差。展开「回看持续分歧」即可检查。不用于评价真实滑行。

```sh
uv venv --python 3.12 06_Analysis_Engine/.venv
uv pip install --python 06_Analysis_Engine/.venv/bin/python -r 06_Analysis_Engine/requirements.txt
06_Analysis_Engine/.venv/bin/python examples/demo.py demo.html
```

## 在 Mac 上运行开发检查及人工复核

准备 Python 3.12、[uv](https://docs.astral.sh/uv/) 和用于脚本检查的 Node.js。在仓库根目录执行以下命令。已在 Apple Silicon 和系统黑体 STHeiti Medium 环境验证。缺少该字体时可将 SKI_FONT 设置为支持中文的字体文件路径。

```sh
E=06_Analysis_Engine
P="$E/.venv/bin/python"
"$P" init_workspace.py
"$P" -m unittest discover -s tests -v
"$P" "$E/coach.py" pending
```

初始化会下载 Google Pose Landmarker Heavy v1 并核验 SHA-256。已有模型时可改用 `"$P" init_workspace.py --model /path/to/pose.task`。测试使用临时生成的视频和合成关键点，无需个人录像或云账号。

## 归档人工复核记录

将短片放到 `01_Original_Videos/`，再次运行 pending。首次没有视频时命令无输出。可以让 Codex 在当前项目按 [SKILL.md](skills/ski-coach/SKILL.md) 操作，也可以手动按[跟踪与复核说明](skills/ski-coach/references/review.md)执行。不要用 python -O。

归档后打开 `00_Training_Dashboard.html`，保留同目录的历史文件夹。逐帧报告位于 02_Video_Analysis，训练计划位于 03_Training_Plans，标注 MP4 和便携 ZIP 位于 05_Sharing。

## 分享与隐私

引擎在本地处理视频。使用智能助手查看画面时，画面可能由相应服务处理。对外分享默认关闭。如需[发布单片报告](docs/workflow.md#optional-sharing)，先检查画面、音频、旁人和评语。完整网址可被转发，持链接者无需登录。不要提交个人录像、生成报告、分享网址或凭据。

项目代码与说明采用 [MIT](LICENSE)。模型、依赖和示范资源见[第三方说明](THIRD_PARTY.md)。本项目独立于 CSIA。

## 转弯周期

归档后，将下方 YYYY-MM-DD 换为实际记录编号。

```sh
06_Analysis_Engine/.venv/bin/python 06_Analysis_Engine/cycles.py YYYY-MM-DD
```

在本地打开新生成的 Turn-Cycles-YYYY-MM-DD.html。单文件含无声跟踪画面和评语。使用 `--root 路径` 指定其他档案目录，`--output 新文件.html` 指定新文件名，`--reference 编号` 增加另一条记录供 B 对照。已有文件不会被覆盖。至少需要两个有完整五阶段标注的弯，建议采用相近机位。

整弯对齐保留实际时间占比，分阶段对齐将五段各分配 20%。每条曲线采样 101 点。镜像不改变原方向标签和计时。B 虚影来自所选参考弯，差异为髋中点对齐后的画面偏移。手腕与双踝指标以跟踪身高为尺度，内外侧按画面倾向推定。仅描述片内波动，不自动生成等级分。


## 外部关键点与轨迹

基础复盘和转弯周期使用 MediaPipe。若要另做一份两套关键点交叉验证的轨迹报告，请按[数据格式](docs/pose.md)提供独立的第二套关键点，再[生成轨迹报告](docs/trajectory.md)。社区版不附第二套推理引擎或权重。分享工具适用于基础报告压缩包。轨迹报告默认仅在本地查看。请阅读[隐私说明](SECURITY.md)。
