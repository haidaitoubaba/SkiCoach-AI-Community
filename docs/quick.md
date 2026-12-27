# Ski Coach 2.1 · Local analysis

[简体中文](#本机分析) · [Mac setup and repair](setup.md)

Extract the ZIP into a writable folder on an Apple silicon Mac. Install uv and double-click **SkiCoach.command**. First use downloads Python, dependencies and the model. Keep Terminal open. Analysis needs no Codex account, API key or subscription.

1. Choose a continuous MP4, MOV or M4V up to 1 GB. If several people are visible, pause and click the skier’s torso. Check that the tracker stays with that person throughout. This point applies only to clip A.
2. Optionally add a different demo clip with linked turns. Select **Analyze and create report**. Keep the page open.
3. Open the result or reopen the saved HTML under `02_Video_Analysis/Auto`. Press Ctrl+C in Terminal to stop. Single reports contain the full silent scene. Comparisons embed cropped turns from both clips. Check both for bystanders before sharing. Drill links open external sites.

### Reviewing a run

Turn off Follow to check identity. Inspect the skeleton and the current-frame measurements. The single-clip player uses lean peaks and offers six days of practice. A duration spread above 18% of the median prioritizes rhythm. This is a coaching cue only.

The comparison player looks for complete arcs between lean reversals. Select A to match B by screen direction, duration, peak time and coverage. Opposite directions allow playback only. Switch between whole-turn and five-phase alignment. The optional hip-centered skeleton scales uniformly with projected body length. Adjust it visually for differences in perspective.

Expand **Turn selection** to check estimated boundaries. A star marks an interval with a short dropout. Unreliable frames remain blank. To correct, add or remove a turn, copy the entire list for that clip into **Edit turns in seconds** on the launcher. Enter one start and end per line, ordered, at least one second each, without overlaps. Rerun with the same clips. Leave either list empty for automatic selection. Edited intervals still require visible movement. The original report stays unchanged.

### Reading measurements

- Camera view is inferred from projected shoulder and hip widths, joint visibility and movement direction. Look at the actual frames before trusting side labels. Side views can show joint angles and fore–aft offsets along lines detected near the boots. Check the arrow visually. Negative hip offset alone cannot establish backseat skiing.
- Relative hip height uses the vertical hip–ankle drop divided by mean projected leg-chain length. Compare it to straight-line reach. The shoulder–hip angle gap measures lateral tilt, not axial rotation.
- In front views, compare shin convergence with knee and ankle spacing. Reach gap is outside minus inside projected hip–ankle distance divided by the mean. Yellow follows the outside shin and teal the inside. Tilt is measured from screen vertical. The 20°, 25° and 30° markers locate the first of three consecutive frames at or above that angle. ≤ means the threshold was already reached when tracking began or resumed. No true edge angles, edge-switch times or foot loads are implied.
- Phase medians generally need four usable frames and 70% coverage. Paired measurements use 20 time bins with at least five usable pairs and four distinct frames per clip. Less than 70% is partial. Whole-phase values can differ from paired medians. Gaps mean insufficient evidence.
- When camera registration allows, replay markers along the stabilized ankle trajectory. Orange indicates motion within 45° of screen down. Pixels per frame do not measure speed on snow. For side summaries, shaping measures require 40% coverage and each side needs two turns. Set a date and export local JSON to compare with another session under similar conditions.

Use the [review workflow](workflow.md) for human observations, verified ski directions, pole timing and journal entries.

# 本机分析

[Mac 安装与修复](setup.md)

在 Apple 芯片 Mac 上解压到可写目录，安装 uv，双击 **SkiCoach.command**。首次启动需要联网下载 Python、依赖和模型。保持终端打开。分析无需 Codex 订阅或 API 密钥。

1. 选择连续拍摄的 MP4、MOV 或 M4V，每段上限 1 GB。多人同框时，暂停并点选目标躯干。点选仅作用于 A，回看时需要确认跟踪对象。
2. 可选另一段连续转弯的示范片。点击「一键分析并生成报告」，等待完成。
3. 打开结果，或在 `02_Video_Analysis/Auto` 重开 HTML。结束时在终端按 Ctrl+C。单片报告含完整无声画面，对照报告含双方裁剪片段。分享前检查旁人画面。训练链接会打开外部网站。

### 回看和修订

单片关闭「跟随」可核对人物。逐帧看骨架、关节和体态指标。单片按侧倾峰值分段，生成六个雪日练习。时长极差超过中位数的 18% 时优先练节奏。

双片按侧倾过零筛选完整弯。选择 A 后，按画面倾向、用时、峰值时机和覆盖率匹配 B。方向不同时仅供回放。可切换整弯或五阶段对齐。示范虚影按投影身体长度等比缩放、髋部对齐，可再手动微调。

展开「转弯筛选与边界」。星号表示有短时缺口的候选弯，缺失帧不计入测量。要补弯或调整边界，把相应影片的整组秒数复制到启动页「手动补弯或调整边界」。每行写起止秒数，每弯至少一秒，按序且不重叠。保留原片重新运行。任一栏留空即自动识别。手动区间仍须满足可见性要求，旧报告保留。

### 如何读数

- 根据肩髋宽度、关节可见性和动作方向估计视角。请结合画面核对内外腿。偏侧片段可测关节角，并沿雪靴附近的线段估计前后位置。先核对箭头，髋在踝后不能单独证明后坐。
- 相对髋高为髋踝垂直落差除以两腿投影平均长度，结合髋踝直距比判断。肩髋倾角差只描述侧倾，无法测量水平旋转。
- 近正面看小腿内收角及膝踝间距。伸展差为外腿减内腿的髋踝投影直距差除以均值。黄色外腿，青色内腿。小腿倾角相对画面竖直线。20°、25°、30° 定位连续三帧达到该角度的首帧。≤ 表示开始或恢复可测时已达到。无法据此确定雪面刃角、换刃瞬间或足底压力。
- 普通阶段中位数至少需要四帧且覆盖 70%。配对指标分 20 个时点，要求至少 5 对，双方各有 4 个不同有效帧。覆盖不足 70% 仅代表局部。配对中位数和单独统计的整阶段数值可能不同。证据不足时留空。
- 背景稳定时，点轨迹标记回看。橙色表示移动方向在画面向下左右 45° 内。像素位移无法换算成真实滑速。左右统计每侧至少两弯，弯中指标覆盖至少 40%。填写日期导出本地 JSON，可在另一雪日导入。尽量匹配坡度、任务、机位和片速。

人工观察、板头方向复核、点杖和日志归档参见[详细复盘流程](workflow.md)。
