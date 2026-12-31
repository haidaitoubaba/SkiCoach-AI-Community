# SkiCoach season preview

[简体中文](#本机分析) · [User manual](user-manual.md) · [Mac setup and repair](setup.md)

With the source package, install uv on an Apple silicon Mac, extract to a writable folder and open **SkiCoach.command**. First setup downloads Python, dependencies and a model. Keep Terminal open and press Control+C when finished. The separate local preview app includes the model and needs macOS 15 or later.

1. Choose a continuous MP4, MOV or M4V up to 1 GB. Pause and click your torso if more than one person is visible. Try a sample if you have no recording.
2. Select **Start analysis**, then **Open report**. On **Replay**, watch from the start. Check who the box follows, the start and end of each complete turn and any missing frames. Leave uncertain turns out.
3. Confirm your checks. Open **Next run** to see one practice or a filming tip. Save the practice card for the hill. Under **Log & compare**, save the date and conditions for a later comparison.
4. Film a new run at normal speed. Reopen the earlier practice in **My season**. Record what you tried when the app asks. Same-day checks and changes across days are shown separately. A second edit of the same footage adds no evidence.

### Correct a turn or compare a demonstration

From the launcher, expand **Edit turn times** and choose **Mark my turns**. Tap at each change of direction. Select a time to fine-tune it or paste the whole list of intervals. Use ordered, non-overlapping turns of at least one second. Analyze again to create a separate report. Clear marks to restore automatic timing.

For side-by-side playback choose **Compare with a demo** before analysis. Check the person in each clip. Select a turn in A to match one in B by screen direction, duration, peak time and coverage. Opposite directions allow playback only. Switch between whole-turn and five-phase alignment. The optional hip-centered skeleton scales with projected body length. Adjust it visually for differences in perspective.

The source launcher saves HTML under `02_Video_Analysis/Auto`. Single-run reports embed the silent scene and comparison reports include cropped turns from both videos. Check for bystanders before sharing. Drill links open external sites.

### Reading measurements

- Camera view is inferred from projected shoulder and hip widths, joint visibility and movement direction. Look at the actual frames before trusting side labels. Side views can show joint angles and fore–aft offsets along lines detected near the boots. Check the arrow visually. Negative hip offset alone cannot establish backseat skiing.
- Relative hip height uses the vertical hip–ankle drop divided by mean projected leg-chain length. Compare it to straight-line reach. The shoulder–hip angle gap measures lateral tilt, not axial rotation.
- In front views, compare shin convergence with knee and ankle spacing. Reach gap is outside minus inside projected hip–ankle distance divided by the mean. Yellow follows the outside shin and teal the inside. Tilt is measured from screen vertical. The 20°, 25° and 30° markers locate the first of three consecutive frames at or above that angle. ≤ means the threshold was already reached when tracking began or resumed. No true edge angles, edge-switch times or foot loads are implied.
- Phase medians generally need four usable frames and 70% coverage. Paired measurements use 20 time bins with at least five usable pairs and four distinct frames per clip. Less than 70% is partial. Whole-phase values can differ from paired medians. Gaps mean insufficient evidence.
- When camera registration allows, replay markers along the stabilized ankle trajectory. Orange indicates motion within 45° of screen down. Pixels per frame do not measure speed on snow. For side summaries, shaping measures require 40% coverage and each side needs two turns. Set a date and export local JSON to compare with another session under similar conditions.

Use the [review workflow](workflow.md) for human observations, verified ski directions, pole timing and journal entries.

# 本机分析

[English](#skicoach-season-preview) · [用户手册](user-manual-zh.md) · [Mac 安装与修复](setup.md)

源码包请在 Apple 芯片 Mac 上解压到可写目录，安装 uv，双击 **SkiCoach.command**。首次准备需联网下载 Python、依赖和模型。保持终端打开，用完按 Control+C 退出。单独的本机预览应用已包含模型，需要 macOS 15 或更新版本。

1. 选一段连续拍摄的 MP4、MOV 或 M4V，每段上限 1 GB。多人同框时，暂停并点选自己的躯干。没有视频可点「先看示例」。
2. 点「开始分析」，再点「打开复盘报告」。在「看回放」从头看，确认跟对人、每个完整弯的起止位置合理，检查画面中断的地方。拿不准的弯先跳过。
3. 核对后勾选确认框。在「下一趟练什么」查看一个练习或补拍建议。可把练习卡带到雪场。在「记录与对比」填入日期和实际条件并保存。
4. 用原速另拍一趟。在「我的雪季」重开上次的练习。看到提示时，记录自己试了什么。同一天看练习前后，跨天看多次变化。同一趟换个剪法不能验证效果。

### 调整分弯或对照示范

在启动页展开「调整转弯时间」，点「在我的视频上标弯」。对着视频，在每次换向时点一下。选中时间可以微调，也可粘贴整组起止秒数。每弯至少一秒，按序且不重叠。再次分析会生成新报告。清除标记可恢复自动分弯。

想对照示范，在分析前点「添加示范片对照」，分别核对两段片里的滑雪者。选择 A 后，按画面倾向、用时、峰值时机和覆盖率匹配 B。方向不同时仅供回放。可切换整弯或五阶段对齐。示范骨架按投影身体长度等比缩放、髋部对齐，可再手动微调。

源码启动器把 HTML 存在 `02_Video_Analysis/Auto`。单片报告含无声画面，对照报告含双方裁剪片段。分享前检查旁人画面。训练链接会打开外部网站。

### 如何读数

- 根据肩髋宽度、关节可见性和动作方向估计视角。请结合画面核对内外腿。偏侧片段可测关节角，并沿雪靴附近的线段估计前后位置。先核对箭头，髋在踝后不能单独证明后坐。
- 相对髋高为髋踝垂直落差除以两腿投影平均长度，结合髋踝直距比判断。肩髋倾角差只描述侧倾，无法测量水平旋转。
- 近正面看小腿内收角及膝踝间距。伸展差为外腿减内腿的髋踝投影直距差除以均值。黄色外腿，青色内腿。小腿倾角相对画面竖直线。20°、25°、30° 定位连续三帧达到该角度的首帧。≤ 表示开始或恢复可测时已达到。无法据此确定雪面刃角、换刃瞬间或足底压力。
- 普通阶段中位数至少需要四帧且覆盖 70%。配对指标分 20 个时点，要求至少 5 对，双方各有 4 个不同有效帧。覆盖不足 70% 仅代表局部。配对中位数和单独统计的整阶段数值可能不同。证据不足时留空。
- 背景稳定时，点轨迹标记回看。橙色表示移动方向在画面向下左右 45° 内。像素位移无法换算成真实滑速。左右统计每侧至少两弯，弯中指标覆盖至少 40%。填写日期导出本地 JSON，可在另一雪日导入。尽量匹配坡度、任务、机位和片速。

人工观察、板头方向复核、点杖和日志归档参见[详细复盘流程](workflow.md)。
