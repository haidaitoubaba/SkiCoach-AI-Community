# 从录像到归档

以下命令在项目根目录运行。每次 shell 调用重新设定 E、P 和保存下来的 W 路径。W 选一个尚不存在的本地工作目录，不能和已归档目录重合。用绝对路径设置 SRC。

```sh
E=06_Analysis_Engine
P="$E/.venv/bin/python"
W=".work-$(date +%Y%m%d-%H%M%S)"
export MPLCONFIGDIR="$PWD/$W/mpl"
"$P" "$E/track.py" scan "$W" "$SRC"
```

先按项目 README 初始化目录和依赖。引擎依赖 Python 3.12。如确实缺失虚拟环境或模型，在 E 下用 uv venv --python 3.12 .venv、uv pip install --python .venv/bin/python -r requirements.txt 恢复依赖。模型为 https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_heavy/float16/1/pose_landmarker_heavy.task ，存为 pose.task。核对 model.sha256。使用用户源片，本机运行。

## 跟踪和复核

scan 将工作副本转成按显示方向的 30 fps MP4，source.json 中 width、height、n 均指该副本。查看全部 scan-*.jpg，数字为零起始帧，网格从左上角开始每 200 个工作副本像素一格，缩略图长边 360。用 OpenCV 按需提取原分辨率局部。对同一人沿整段设定 W/track.json。anchors 行为 [帧号, 人体中心 x, 中心 y, 头盔至靴底像素高度]。首尾必须是 0 和 n−1，严格递增，通常每 10–15 帧一处，急移加密。不能用镜头画面中的水平移动直接当作弯型。exclude 填 [起帧, 终帧不含] 的遮挡、离画及误识别区间。

```sh
"$P" "$E/track.py" estimate "$W"
"$P" "$E/coach.py" draft "$W"
```

逐张核对 qa-*.jpg 和 metrics.csv。重点复核倾角尖峰、近景、换弯、摆杖、腿部交叠和所有遮挡。变更 anchors 后重跑 estimate，仅改 exclude 后用 track.py smooth "$W"。红线是无效帧的插值，数据分析必须过滤 valid=0。长时间失踪、错人或识别不足时优先修正跟踪，必要时裁分片段并标明时间映射，不能靠插值补出结论。原片中只有少数弯或不足以作定量判断时保留实际观察和可判读范围。

## 编写 W/review.json

draft 只创建空白输入文件。用 Python 或编辑器填入真实结果。可读现有 review.json 了解格式，源文件元数据在生成时自动并入。双语字段是简体中文、自然英文组成的二元素数组，只写文本，不写 HTML。所有帧号基于工作副本。阅读 `coach.py` 中 check 和 SKILLS 了解约束。

- id 用 YYYY-MM-DD 或 YYYY-MM-DD-02 之类不重名编号。date 是日期，date_basis 说明依据。task、view、terrain、level、summary、priority、previous 分别填任务、机位、环境、技术估计、证据、下次目标、上次目标复核。group 是可比较组标识，默认空。同任务同片速同机位且地形雪况足够相似才沿用已有非空组名，英文任务名称需一致。新建组时以可重复识别的条件命名。不要把缺信息的基准硬归组。
- levels 按 L1–4 分别填 4 对判断与依据。l3 依次为示范平行弯、黑道短弯、高级平行弯、蘑菇，0 未验证、1 部分展示、2 任务可观察，和是否合格分开。
- scores、rating_frames、targets 顺序为平衡、转向、立刃、压力、协调、分离、弯型、用杖、短弯、蘑菇。每项给 1–5 星和证据帧，未展示或无法判断时两者均 null。训练锚点依次为初现、偶现、能重复但仍有变化、稳定精准、跨挑战环境稳定。先描述观察再建议训练，缺项写需要补拍什么。targets 始终为十对双语提示。
- turns 是非空数组，每弯示例结构为 {"starts":[0,18,41,66,83],"peak":45,"side":1,"complete":false,"pole":[75,94],"pole_note":["中文","English"],"notes":[...],"fixes":[...]}。第一段从 0 开始，末段自动到 n。starts 为过渡、入弯、弯中、收弯、释放各阶段首帧，片尾可截断。若起滑已在弯中，裁到可完整判读的过渡，或调整模板映射并核对标注。side 为画面身体左倾 -1、右倾 +1。peak 选清楚有教学意义的帧，focus 选全片最清楚的 peak。complete 为完整可计时弯。pole 是可复看的摆杖窗口 [起, 终不含]，看不清填 null，pole_note 解释证据及不确定性。notes 和 fixes 各为与 starts 等长的双语观察和动作提示列表。若练习重点不同，改写 goals 五项，每项由标题双语对和提示双语对组成。核对模板橙色虚影调整方向和实际建议一致，无法支持时调整生成代码或隐藏对应示意。
- joint 只列近景偏侧面且髋膝踝可辨的 [起, 终不含]。axes 关键帧为 [i,x1,y1,x2,y2]，坐标按 W/poses/i.jpg 的 320 方图缩至 160 量取，x1<x2。不可见区间用 [i] 中断插值，全无则 []。身体倾角相对画面竖直，肩线和板轴相对水平，左右按画面排序。板轴投影不能换算立刃角。单机位不报告真实脚压、质心、速度、三维关节、实测半径或未经证实的点杖时刻。
- days 填六个训练日，每项 drill 是 drills.json 的零起始索引，range 为个人对照片段 [起, 终不含]，cue 双语说明为何练、观察什么。按短板排序，替换不适合的练习，用 exercise 内联完整同结构条目可覆盖默认动作。核实视频 ID 和标题，保证每项有对应示范，阶段验收可观察。保留训练量、步骤、常见问题、完成标准和 90 分钟分配。

## 出片和验证

```sh
"$P" "$E/coach.py" render "$W"
```

先看报告、标注 MP4 和 ZIP 中轻量页，核对中英文、各弯段、低可信帧、角度、骨架和虚影、训练跳转、视频链接、逐帧和循环。新机位或新任务需针对性验证，必要时修改后重渲染。无声原片不显示声音按钮。归档命令检查内容、解码、哈希及路径冲突，独立复制原片、成品和复现资料。不要用 python -O。

```sh
"$P" "$E/coach.py" archive "$W" "$SRC"
```

核实归档后的报告、计划、ZIP、进度 CSV、看板对照与所选日期。工作目录仅在确认已成功归档且没有用户文件时清理。若历史已写入而生成看板中断，先核对，再只执行 dashboard，不重复入档。
