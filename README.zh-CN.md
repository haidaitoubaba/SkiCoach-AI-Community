# SkiCoach AI Community · 双板滑雪复盘

[English](README.md) · [网页上手](web/README.md) · [Mac 手册](docs/user-manual-zh.md) · [Mac 安装](docs/setup.md) · [如何读数](docs/quick.md#如何读数) · [版本记录](CHANGELOG.md)

## 下一趟练什么？

在手机或电脑浏览器打开[**弯弯看 TurnPeek**](https://haidaitoubaba.github.io/turnpeek/)。视频在本机分析，无需登录、安装、API 密钥或付费订阅。第一次分析要下载 45 到 60 MB 的识别工具，建议连 Wi-Fi。见[网页运行和构建说明](web/README.md)。

1. 选一段 15–30 秒、从正面或背面连续拍摄的录像，点**开始**。软件会自己找到在滑的人。有两个人滑得差不多时，先暂停，点一下自己的上衣。
2. 看**诊断**：你在哪个阶段、哪些做得好、最该练的最多 3 件事，每件配一个练习。看一眼画面上的线是不是一直跟着你。
3. **逐弯**可以循环慢放任意一个弯。**角度**把选中的量标在视频上，并画出曲线。**对照**把两个弯左右并排，可以是本趟的两个弯，也可以是你另一段视频里的弯。
4. 点**跟的是我，保存这一趟**，存进这台设备上的雪季记录。下次按同样条件再拍，就能看到这几件事有没有变化。详见[用户手册](https://haidaitoubaba.github.io/turnpeek/manual.html)。

网页使用二维画面和时间，无法测出真实刃角、脚底压力或技术等级，也不判断是不是 carving。看得到人也可能没有足够清楚的计时弯。

## 可选的 Mac 流程

这份单独的本机预览在 Apple 芯片 Mac 上运行。它的存储和报告与网页版相互独立。

1. **打开 SkiCoach**。源码包请解压到可写文件夹，按[安装说明](docs/setup.md)准备 uv，双击 `SkiCoach.command`。首次准备需要联网，保持终端打开。如果已有单独的 Mac 预览应用，可以在 macOS 15 或更新版本直接打开它。
2. 点**选择滑雪视频**，选一段连续拍摄的 MP4、MOV 或 M4V，单片上限 1 GB。点**开始分析**。没有视频可以点**先看示例**。
3. 点**打开复盘报告**，从头回看，确认跟对人、分对弯，跳过不确定的弯。在**下一趟练什么**查看对应画面并保存练习卡。如果画面看不清，先看补拍提示。
4. 在**记录与对比**填入日期和实际条件，保存这一趟。练完后在相近条件下另拍一趟，看看有什么变化。以后可以在**我的雪季**重开和备份记录。

想看对照，在分析前点**添加示范片对照**。分弯有出入时，展开**调整转弯时间**，对着视频标记换向时刻。参见[复盘步骤](docs/quick.md#本机分析)。单一机位无法测量真实刃角、准确换刃时刻或脚底压力。

源码启动器把报告存放在 `02_Video_Analysis/Auto`。报告和视频备份含录像画面，分享前请检查。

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
