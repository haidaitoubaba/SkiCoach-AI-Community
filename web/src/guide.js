import { T, h, icon, button, manualURL, singleFile } from './ui.js'

// The quick help panel and the searchable manual use the same instructions.
export function chapters() {
  const c = (id, title, lead, steps, tip) => ({ id, title, lead, steps, tip })
  return [
    c(
      'start',
      T('第一次怎么用？', 'How do I start?'),
      T('选一段滑雪视频，点“开始”，等一两分钟，就能看到诊断和最该练的几件事。没有视频时，可以先点首页的“先看官方示范”。', 'Choose a ski video, press Start, wait a minute or two and you get a diagnosis and the things most worth practising. Without a video, try Watch official demonstrations on the home page first.'),
      [
        T('选原速、没有中途剪切的双板滑雪视频。软件会自己找到在滑的人。画面里有两个人滑得差不多时，先暂停，点一下自己上衣的中央。', 'Choose an alpine ski video at original speed with no cuts. The app finds the skier by itself. If two people ski alike in the clip, pause and tap the middle of your own jacket first.'),
        T('点“开始”，保持页面在前台。不用选水平、方向、弯型或模型。', 'Press Start and keep the page in front. There is no level, direction, turn size or model to choose.'),
        T('结果页是一个视频加四个标签。“诊断”说你在哪个阶段、哪些做得好、最该练的最多 3 件事。“逐弯”点一个弯循环慢放。“角度”看具体的数字和画面标注。“对照”把两个弯左右并排比。', 'The result is one video with four tabs. Diagnosis gives your stage, what is going well and up to three things to practise. Turns loops any turn slowly. Angles shows the numbers and marks them on the picture. Compare puts two turns side by side.'),
        T('先看一眼画面上的线是不是一直跟着你。跟错了点“调整片段或选人”重新点选。', 'First check that the lines stay on you. If they follow someone else, use Adjust clip or skier and pick again.'),
        T('界面默认是英文。点页面右上角的“中文”就换成中文，再点“EN”换回来，选择会留在这台设备上。', 'The interface starts in English. Tap 中文 at the top right for Chinese and EN to come back. The choice stays on this device.'),
        T('一趟只带一件事上雪道。在“诊断”里点“跟的是我，保存这一趟”，下次同样条件再拍一趟，就能看到这几件事有没有变化。', 'Take one thing to the hill at a time. In Diagnosis tap That is me. Save this run. Film again under the same conditions and you can see how those things moved.')
      ],
      T(
        '用静止人物、单板、越野或多人混剪试程序，可能也会出现动作线。这些片段不适合双板训练判断。',
        'A still person, snowboarder, cross-country skier or montage may also produce a guide. Do not read these as alpine turns.'
      )
    ),
    c(
      'batch319',
      T('怎样一次分析多段视频？','How do I analyse a folder?'),
      T('首页 → 一次分析多段。选多段视频或文件夹，保持页面打开。','Home → Analyse several clips. Select clips or a folder and keep the page open.'),
      [T('每段 1–60 秒。需要画面时勾选无声回放。下载 ZIP 并解压，打开 index.html。','Use 1–60 second runs. Select silent replays for pictures. Unzip and open index.html.'),
       T('每趟含逐帧 CSV、关节和转弯数据。','Each run includes CSV, joints and turns.')],
      T('批量分析不自动写入雪季。ZIP 包含文件名，分享前检查。','Batch runs stay separate from season records. Check filenames before sharing.')
    ),
    c(
      'precision319',
      T('人很小或两腿靠在一起怎么办？','What if the skier is small or legs overlap?'),
      T('软件会从更多像素里读远处的人，并且只在腿部看得清时给出读数。人占画面高度不到八分之一时，膝盖和脚的位置把握不大，结果页会提醒你下次拍近一些。','The app reads a distant skier from more pixels and only reports legs it can see clearly. Below about an eighth of the picture height, knee and foot positions are uncertain and the result says so.'),
      [T('请拍摄的人站近一些，或跟在你后面拍，让你占到画面高度的四分之一以上。','Ask the person filming to stand closer or to follow you, so you fill at least a quarter of the picture height.'),
      T('如果双腿完全遮住，请换角度拍摄。画面中看不见的膝盖不能靠放大恢复。','If both legs overlap completely, film from another direction. Zoom cannot reveal a hidden knee.')],
      T('复测时尽量用同样的距离和方向拍。','Film retests from a similar distance and direction.')
    ),
    c(
      'film',
      T('怎样拍才容易看清？', 'How should I film?'),
      T(
        '优先拍 15–30 秒原速连续画面。让同一人从头盔到两只雪靴都清楚，尽量拍足 6–10 个弯。',
        'Aim for 15–30 continuous seconds at normal speed. Keep one skier visible from helmet to both boots for 6–10 turns if possible.'
      ),
      [
        T(
          '拍摄者在雪道边、能被上方看见且不妨碍通行的位置站稳。先约好路线，滑完停稳再看手机。',
          'Film from a stationary spot visible from above and clear of traffic. Agree on a route first. Stop safely before checking the phone.'
        ),
        T(
          '正面是滑向镜头，背面是滑离镜头。固定机位也能拍背面。拍过镜头后换成另一面，请分两段看。',
          'Front means skiing toward the camera. Back means skiing away. A fixed camera works for both. If you pass the camera, review each direction separately.'
        ),
        T(
          '手机尽量放平。即使还能认出同一弯，拍歪也会让起止时间变动。横竖屏都可以，人物尽量占画面高度三分之一以上。避免变焦、剧烈跟拍、雪雾、剪接或慢动作导出。',
          'Keep the phone level. Tilting the camera can shift the detected start and end of the same turn. Portrait and landscape both work. Aim for a skier at least one third of the image height. Avoid zooming, fast pans, spray, cuts and slow-motion exports.'
        ),
        T(
          '短弯多留头尾各一个弯。侧面和混合视角可回看，无法和正背面一起评估节奏。',
          'Leave an extra turn at each end, especially for short turns. Side and mixed views are for review, outside the timing comparison.'
        )
      ],
      T(
        '初学时拍得到几个弯就看几个。画面不足时可以只看一个时刻，不需要为了计数改变速度或路线。',
        'If you are learning, review as much as is visible. One moment can be useful. Never change speed or line just to meet a count.'
      )
    ),
    c(
      'profile',
      T('必须选滑法、方向和弯型吗？', 'Do I need to choose a style, view or turn size?'),
      T(
        '不用。默认根据视频给建议，不评等级。按肩髋位置估计方向，按节奏估计弯型。镜像或变速会影响判断。在结果页修改即可更新建议。',
        'No. Tips use your clip without grading you. Shoulder and hip positions suggest the view, rhythm suggests turn size. Mirroring or speed changes can mislead. Edit the result to refresh tips.'
      ),
      [
        T(
          '初学犁式适合雪板前端相对靠近的阶段。先看连续转向和雪靴在画面中的位置。',
          'Learning or wedge fits a V-shaped stance. Start with linking direction changes and finding the boots in the picture.'
        ),
        T(
          '基础平行弯适合能把两板大致平行地连续转弯。比较每弯用时和中间有没有停顿。',
          'Basic parallel fits linked turns with mostly parallel skis. Check each duration and any pauses.'
        ),
        T(
          '进阶平行弯先固定弯型、线路和速度。高手可看短弯节奏或大弯之间的重复性。',
          'Advanced skiers keep size, line and pace comparable. Experts can check short-turn cadence or repeatability in long turns.'
        ),
        T(
          '横跨雪道较多、每弯较长选大弯。紧凑连续换向选短弯，其余稳定节奏选中弯。弯型明显变化选混合，拿不准可保留自动。',
          'Long turns travel further across the slope. Choose short for quick linked changes and medium for regular turns between them. Choose mixed for changes, or leave automatic on if unsure.'
        )
      ],
      T(
        '选片后点开始即可，软件会自己找到在滑的人。更多设置里可以把读取密度从每秒 30 次调到 15 或 10 次，赶时间时用。测不到原片时间戳时最多 30 次。测量详情显示实际读取和缺测，读得更密不代表角度更准。',
        'Choose a clip and press Start. The app finds the skier by itself. Under More settings you can lower sampling from 30 per second to 15 or 10 when you are in a hurry. Without timestamps the ceiling is 30. See Measurement details for sampling and gaps. More samples do not make angles more accurate.'
      )
    ),
    c(
      'select',
      T('人太小或跟错了怎么办？', 'The wrong person is tracked. What helps?'),
      T(
        '把进度条拖到你比较近、没有被挡住的一刻，按住上衣位置，参考放大镜移动，松开选中。',
        'Scrub to a clear frame where you are close. Press your jacket, fine-tune with the magnifier and release to select.'
      ),
      [
        T(
          '最好点胸前或背部大块面料，避开头盔、雪杖、裤腿、边缘和身后的人。不点也可以，软件会自己找到在滑的人。分析后从头回看一遍，确认画面上的线一直跟着你。',
          'Aim for a broad patch of jacket on the chest or back. Avoid the helmet, poles, boots, edges and people behind. You can also skip the tap and let the app find the skier. After analysis, replay from the start and check that the lines stay on you.'
        ),
        T(
          '键盘可聚焦预览图，方向键调整，按住 Shift 加快，回车确定。点错直接再点，或清除选点。',
          'With a keyboard, focus the preview, use arrows or Shift + arrows to move, then press Enter. Tap again to replace the target or clear it.'
        ),
        T(
          '提示“画面突然变了”时，点时间慢放。若中间换人、换方向或剪接，请选一段连续画面重新分析。仅仅是晃动或光线变化，核实后再看整段。小范围换人、同一镜头中间删掉几秒，都可能没有提示。剪掉头尾可以，分析段中间请保持原速连续。',
          'If the scene changed, play each time shown. Select one continuous part when the skier, direction or shot changes. If only the lighting or camera moved, check before continuing. Switches and missing seconds within one shot can go undetected. Trim the ends if needed. Keep the section uncut and at original speed.'
        ),
        T(
          '如果只跟到一段，展开“未计入的画面”。点“先看”回放，找到自己再点“选这段”。核实起止位置和人物后重新分析。分析另一段后，仍可点“返回原结果”。保存前各段保持独立，每份原片只保存一条记录。',
          'When separate stretches were found, open the other sections. Preview one and use Select to review it separately. Check who is in view and adjust the range. After analysing another section, choose Back to original result to undo. Sections stay separate. Save one run per original file.'
        ),
        T(
          '跟错人时展开“修正跟踪”。点人物中心、填高度占比、记录位置。遮挡时标记起止时间，重新分析会跳过这段。',
          'Use Correct tracking. Tap the center, enter height and add a point. Mark obstructions to skip them when reanalyzing.'
        )
      ],
      T(
        '点选给出跟踪起点。它不会识别人脸，也无法保证全程都是同一人。发现换人应重新选择。',
        'Selection provides a starting point. There is no face identification or guarantee of identity. If the track switches, pick again.'
      )
    ),
    c(
      'read',
      T('画面上的线、度数和左右代表什么？', 'What do the lines, degrees and sides mean?'),
      T('青色的线是识别出来的骨架。在“诊断”和“逐弯”里，橙色的线连起两肩中点和两踝中点，旁边的度数是它偏离画面竖直方向多少。没有读数的时刻线会消失。', 'The teal lines are the skeleton that was detected. In Diagnosis and Turns the orange line joins the midpoint of the shoulders to the midpoint of the ankles, and the number beside it is how far that line leans from vertical in the picture. Where nothing can be read the lines disappear.'),
      [
        T('画面左、画面右始终跟着屏幕，和滑雪者自己的左右可能相反。正面、背面、自拍镜像和相机倾斜都会影响怎么解读。', 'Screen left and screen right always follow the picture, which can be the reverse of the skier’s own. Front and rear views, mirrored selfies and a tilted camera all change how to read them.'),
        T('软件用倾斜在两边交替的时间来分出一个个弯。在“逐弯”里点一个弯循环慢放。视频下面的按钮每次前进或后退 0.1 秒。', 'The app splits the run into turns from the lean swapping sides. In Turns, tap one to loop it slowly. The buttons under the video step 0.1 s at a time.'),
        T('“动作线”开关管骨架显不显示，“放大人物”把人放到画面中间。在“角度”和“对照”里，画面上还会标出你选的那个量，标注和标注文字各有自己的开关。', 'Guide shows or hides the skeleton and Zoom centres the skier. In Angles and Compare the picture also marks the measure you chose, and the marking and its labels each have their own switch.'),
        T('脚距是两踝的间距除以画面里的腿长，方便比较宽和窄的时刻。镜头远近变了，百分比也会跟着变。', 'Feet apart is the gap between the ankles divided by the leg length in the picture, to compare wide and narrow moments. It changes when the camera distance changes.')
      ],
      T(
        '这些数据无法直接测量真实刃角、雪板夹角、脚底压力、前后平衡或伤病风险。宽窄和度数没有统一的最佳值。',
        'These readings cannot measure true edge angle, the angle between the skis, pressure under the feet, fore-aft balance or injury risk. There is no single best width or angle.'
      )
    ),
    c(
      'official',
      T('怎样看官方示范？', 'How do I watch an official demonstration?'),
      T('结果页点“对照”标签，软件已经按你的阶段、弯型和拍摄方向选好一段官方示范，点“播放示范”。想换一段，展开“换一段示范”。首页的“先看官方示范”也能直接看。', 'Open the Compare tab on a result. The app has picked an official demonstration for your stage, turn size and camera direction. Tap Play the demonstration. Open Another demonstration to change it. Watch official demonstrations on the home page opens the same list.'),
      [
        T('示范来自加拿大 CSIA、美国 PSIA-AASI Central、英国 BASI 和新西兰 NZSIA 公开发布的视频。标题里的 L 是教练课程的级别，只说明视频出处，不是给你定级。', 'The demonstrations are public videos from CSIA in Canada, PSIA-AASI Central in the USA, BASI in the UK and NZSIA in New Zealand. The L in a title is the instructor course level the video comes from. It does not grade you.'),
        T('官方示范是外部视频，播放时才连接 YouTube 或 Vimeo，离线时放不了。软件读不到这些视频的画面，所以不能和它们对比骨架和数字。', 'Official demonstrations are outside videos. The app connects to YouTube or Vimeo only when you play one, and they do not play offline. The app cannot read their pictures, so it cannot compare skeletons or numbers with them.'),
        T('你自己的视频和分析结果始终留在这台设备上。', 'Your own video and results always stay on this device.')
      ],
      T('想比骨架和数字，用“对照”里的“本趟两个弯互比”或“用自己的视频当示范”。', 'To compare skeletons and numbers, use Two turns of this run or Use a video of mine as the demo in the Compare tab.')
    ),
    c(
      'angles',
      T('角度怎么看？', 'How do I read the angles?'),
      T('结果页点“角度”标签。上面 5 个数字是这一刻的脚距、下身减躯干、左膝、右膝和膝距比，点哪一个，视频上就标出这一个量，下面的曲线是它在整段里的变化。点“换这 5 个”可以换成你想对照的量，选择会留在这台设备上。', 'Open the Angles tab on a result. The five numbers are feet apart, lower body minus trunk, left knee, right knee and knees apart at this moment. Tap one to mark that measure on the video. The line below shows how it changes through the clip. Change these five swaps in the measures you want to compare, and the choice stays on this device.'),
      [
        T('画面上青色是骨架，黄色实线是被量的那条线，白色虚线是基准，橙色弧是夹角，角上是度数。骨架用视频下面的“动作线”开关，标注和标注上的文字各有一个开关，三个互不影响。', 'On the picture, teal is the skeleton, the yellow line is what is measured, the white dashed line is the baseline, the orange arc is the angle and the number sits in a corner. The skeleton uses the Guide switch under the video. The marking and its labels each have their own switch, and the three are independent.'),
        T('点曲线任意位置，视频跳到那一刻。曲线后面深浅相间的色块是一个个弯。', 'Tap anywhere on the line to jump there. The shaded blocks behind it are the turns.'),
        T('展开“全部 31 项，按用途分组”，31 个量按转弯倾斜、上下身分离、屈伸幅度、双板协调等 10 种用途排好，点一个就标在视频上。“导出、手量和全部标注”里可以把上面 5 个一起标出来、导出每一帧的数据，或者自己在画面上点两下量一条线，比如雪板。', 'Open All 31 measures, by purpose. The 31 measures are sorted into 10 uses such as turn lean, upper and lower body, bending and skis together. Tap one to mark it on the video. Export, hand measuring and every marking lets you mark all five at once, export the data for every frame, or tap two points in the picture to measure a line such as a ski.'),
        T('左右按画面里的雪靴排列，和滑雪者自己的左右可能相反。膝夹角取髋、膝、踝三点，髋夹角取肩、髋、膝三点，180° 表示在画面上接近一条直线。', 'Left and right follow the boots on screen, which can be the reverse of the skier’s own. A knee uses hip, knee and ankle. A hip uses shoulder, hip and knee. 180° means nearly straight in the picture.'),
        T('读数是画面上的投影。正面和背面会压缩屈伸，镜头角度、遮挡和识别误差都会改变它。只看变化和左右对比，没有统一的理想角度，也量不出立刃角和脚底受力。', 'Readings are projections in the picture. Front and rear views flatten bending, and camera angle, hidden joints and detection error all shift them. Use them for change and for left against right. There is no single ideal angle, and edge angle and pressure cannot be measured.')
      ],
      T(
        '在 15 段滑雪视频的 569 个人工标注膝角上，平均误差约 8.3°，人高于 150 像素时约 6.9°。这是参考值，不是个人误差上限。',
        'On 569 hand-labelled knee angles from 15 ski videos the average error was about 8.3°, or 6.9° for skiers taller than 150 pixels. Individual errors can be larger.'
      )
    ),
    c(
      'reference',
      T('怎样把两个弯并排比？', 'How do I compare two turns side by side?'),
      T('结果页点“对照”标签。选“本趟两个弯互比”，或者“用自己的视频当示范”再选一段视频，等它读完。', 'Open the Compare tab on a result. Choose Two turns of this run, or Use a video of mine as the demo and pick a video, then wait while it is read.'),
      [
        T('左边是你的弯，右边是另一个弯，两个画面一样大，人物按同样的比例取景。两边按弯的进度对齐：你的弯走到一半，另一个也停在它的一半，和各自用了多少秒无关。', 'Your turn is on the left and the other on the right. Both pictures are the same size and frame the skier the same way. Both are lined up by progress: when yours is halfway, so is the other, however long each took.'),
        T('两个下拉框分别换左边和右边的弯。两个弯方向相反时，右边的画面会左右翻转，方便直接比。', 'The two menus change the left and the right turn. When the turns go opposite ways, the right-hand picture is flipped left to right for a direct comparison.'),
        T('画面上方的一排按钮直接换要对比的量，点“全部 31 项”会弹出完整的列表，选一个或点右上角的关闭就收起，不用回到角度标签。表格里是同一时刻两边的数字和相差，点某一行也能换。', 'The row of buttons above the pictures changes the measure being compared, and All 31 measures opens the full list in a sheet that closes when you pick one or tap Close, without going back to Angles. The table shows both sides and the gap at the same moment, and tapping a row changes the measure too.')
      ],
      T('拍摄方向不同的两段视频，角度不能直接比。身材、线路和镜头都会影响角度，不必追某个度数。', 'Angles from videos filmed from different directions cannot be compared directly. Build, line and camera all affect angles, so do not chase a number.')
    ),
    c(
      'program',
      T('下一趟练什么？怎样复测？','What should I practise next?'),
      T('分析完，结果页最上面是诊断：你在哪个阶段、哪些做得好、最影响下一步的是什么。下面按顺序列出最多 3 个重点，点开有练习步骤、怎样算练成和太难时怎么退一步。弯线上圆点的数字对应第几个重点，点一下回看依据。上雪道时一趟只带一件事，从第 1 件开始。想换一个练习，展开诊断下面的「全部练习」。保存后，记录里会显示这 3 件事和上一趟相比有没有变化。','After analysis the result opens with a diagnosis: your stage, what is going well and what holds you back most. Below it are up to three priorities in order. Open one for the drill, how to tell it worked and an easier version. The number on each dot of the turn line matches a priority. Tap it to replay the evidence. Take one priority to the hill at a time, starting with the first. To swap the drill, open All drills below the diagnosis. Once saved, the record shows how these priorities moved since the last run.'),
      [
        T('诊断第一段说明你在从犁式到平行的哪一步、这一趟按用时算是短弯、中弯还是大弯、哪些做得好。', 'The first paragraph says where you are between snowplow and parallel, whether your turns are short, medium or long by time, and what is going well.'),
        T('每个重点点开有：看到了什么、练习的步骤、为什么练这个、怎样算练成、太难时怎么退一步。能看示范的会有“看示范视频”按钮，播放时才联网。', 'Each priority opens to what was seen, the steps of a drill, why it matters, how to tell it worked and an easier version. Where a demonstration exists there is a Watch a demonstration button, which connects only when you play it.'),
        T('视频看不出来的事，比如脚底踩得实不实，软件会问你的感觉，再按你的回答给一句提示。', 'Where video cannot show something, such as pressure under the feet, the app asks how it felt and answers with one tip.'),
        T('“全部练习”里有 9 个练习：轻内脚、鹳式转弯、腿部转向、侧滑与停稳、轮滑式转弯、踩单车、跟滑练圆弯、等节拍连续弯、点杖时机。想换一个练的时候用。', 'All drills holds nine: light inside ski, stork turns, braquage, sideslip and stop, rollerblade turns, pedalling, follow round turns, rhythm turns and pole timing. Use it when you want a different one.'),
        T('保存这一趟后，下次按同样条件再拍。打开那条记录，诊断下面会列出上一趟的 3 件事这次排在第几位、哪一件已经不在里面。', 'After saving, film again under the same conditions. Open that record and the diagnosis lists where each of last time’s priorities now stands, and which have dropped out.')
      ],
      T('在安全处停稳后再看，先确认练习适合自己。','Watch while stopped in a safe place. Check prerequisites first.')
    ),
    c(
      'gaps',
      T('为什么有些弯没有算？', 'Why were some turns left out?'),
      T(
        '有时能找到人，却看不清一次完整转弯。每一弯都可以回看理由。',
        'The skier may be visible even when a whole turn is unclear. Check the reason for each segment.'
      ),
      [
        T(
          '开头结尾只有半弯、两次换向不清楚、倾斜变化太小、时长异常或断点太长，默认不计时。',
          'An incomplete end, unclear transition, weak tilt, unusual duration or long gap keeps a segment out of timing.'
        ),
        T(
          '有短缺口的待复查弯，点“看缺口”。只有前后确为同一人在同一弯里、没有漏掉换向，才手动计入。证据不足就保留原样。',
          'For a short gap choose “See gap”. Include it only if the same skier continues the same turn and no transition is missing. Leave it out when unsure.'
        ),
        T(
          '可把跟错的人或多余片段移出计时。撤销会恢复上一次取舍。首尾不全或无法核实的片段不能强行计入自动结果。',
          'Exclude a wrong skier or extra segment. Undo restores your previous choice. Partial or unreliable segments cannot be forced into the automatic result.'
        )
      ],
      T(
        '读数覆盖比例只说明有多少采样时刻能画出动作线。它无法表示准确率或滑得好不好。',
        'Coverage is the share of samples with a guide. It measures neither accuracy nor skiing quality.'
      )
    ),
    c(
      'mark',
      T('怎样自己标记每个弯？', 'How do I time turns by hand?'),
      T(
        '从一次明确的换向开始。拖动到下一个换向再标一次，两点之间是一弯。连续标 5 次就有 4 个弯。',
        'Start at a clear direction change. Move to the next one and mark again. The interval is one turn. Five consecutive marks make four turns.'
      ),
      [
        T(
          '选第一段里肩相对双脚偏向画面哪边。之后左右自动交替。看不出方向、漏了一弯或中途换人，先撤销再来。',
          'Choose which way the shoulders lean relative to the feet in the first interval. Sides then alternate. Undo if you miss a turn, cannot tell the side or lose the skier.'
        ),
        T(
          '用 0.25 倍慢放，停在同一种换向事件。按 0.1 秒步进微调再标。每两个相邻标记之间需为 0.5–12 秒。',
          'Try 0.25× playback. Pause on the same kind of transition each time and step by 0.1 seconds to adjust. Consecutive marks must be 0.5–12 seconds apart.'
        ),
        T(
          '分析过的片段可能显示几个换向时间。点它只会暂停定位，不会自动记点。观察前后动作，别漏掉没有提示的换向。',
          'Analyzed clips may suggest change times. Tapping one only positions the playhead. Inspect the motion on both sides. Include real changes even if no hint appears.'
        ),
        T(
          '先做过本机分析再手动标记，角度会保留，逐弯对照取你标记时段的中点。直接选手动计时不会生成骨架。保存时只用当前计时方式，同一原片只能存一份记录。',
          'Hand marking after analysis retains angle samples at the marked intervals’ midpoints. Timing alone creates no pose. Save one timing method and one record per original.'
        )
      ],
      T(
        '手动计时带有人的反应误差。下一次也要用手动方式和同一种换向标记，混合方式不能复测。',
        'Manual timing includes human error. Use the same manual event next time. Different methods cannot be compared.'
      )
    ),
    c(
      'compare',
      T('怎样知道练习有没有效果？', 'How do I know the drill is working?'),
      T('保存两趟条件相同的滑行。打开新的一趟，诊断下面会列出上一趟最该练的几件事，这次排到第几位，或者已经不在里面。', 'Save two runs filmed under the same conditions. Open the newer one and, below the diagnosis, it lists the things you were to practise last time and where each now stands, or that it has dropped out.'),
      [
        T('保存时写真实的拍摄日期、坡度、雪况和拍摄方式。两趟要同一个方向、同一种弯型、同样的拍法，软件才会把它们连起来比。', 'When saving, enter the real date, slope, snow and how it was filmed. The app links two runs only when the direction, turn size and filming match.'),
        T('最好从上一趟的记录里点“再拍一趟复测”来选新视频，这样新的一趟只和那一趟比。直接选视频时，软件会找不晚于这次的最近一条可比记录。', 'It is best to start from the earlier record with Review another run, so the new run is compared with that one. When you choose a video directly, the app looks for the latest comparable record that is not later than this one.'),
        T('站定拍摄的两趟才比用时。跟拍会让画面倾斜跟着变，用时差不可靠，这时只看那几件事的排位变化。', 'Timing is compared only for runs filmed from a fixed spot. A following camera tilts with the skier and makes timing gaps unreliable, so then only the order of the priorities is compared.'),
        T('想直接比动作，用“对照”标签里的“用自己的视频当示范”，选上一趟的视频，两个弯会左右并排、按进度对齐。', 'To compare the movement itself, use Use a video of mine as the demo in the Compare tab and pick the earlier video. The two turns appear side by side, lined up by progress.'),
        T('完全相同的文件不能重复保存。裁剪、镜像或转码也可能被认出来。疑似重复时保留原记录，换一趟真正新的视频。', 'An identical file cannot be saved twice. Cropped, mirrored or re-encoded copies may be recognised too. On a suspected duplicate the original record is kept, so use a genuinely new run.'),
        T('旧版本保存的记录仍按当时的样子显示，包括当时的用时对照。', 'Records saved by earlier versions still show what was saved then, including their timing comparison.')
      ],
      T(
        '拍摄条件由你提供，程序无法确认地点、雪况、本人或两个画面是否同一次滑行。速度、坡面和拍法改变时请放弃比较。',
        'You provide the conditions. The app cannot verify the place, snow, skier or whether two clips are the same run. Skip the comparison if speed, terrain or filming changed.'
      )
    ),

    c(
      'range',
      T('两边差多少，范围怎么看？', 'How do I read the timing range?'),
      T(
        '先分别求画面左、右每弯的平均用时。两边相差的时间除以较短的一边，得到用时差百分比。',
        'Average the durations on each screen side. The difference divided by the shorter average gives the percentage gap.'
      ),
      [
        T(
          '例如一侧 2 秒，另一侧 2.5 秒，相差 0.5 秒，用时差是 25%。显示会四舍五入，计算使用原始数值。',
          'If one side takes 2 seconds and the other 2.5, the 0.5-second difference is 25%. Displayed values are rounded after calculation.'
        ),
        T(
          '自动计时尝试把画面竖直方向左右调整 1–3°，再留一个采样间隔。手动计时给每个弯的用时前后各留 0.4 秒。',
          'Automatic timing tests shifts of 1–3° in both directions and adds a sample interval. Manual timing allows 0.4 seconds either way for each turn.'
        ),
        T(
          '再看每侧最快和最慢的弯，以及少算一弯时的范围。换向边界不稳就暂停比较。两次的范围有重叠时，小变化仍可能存在。',
          'The range also considers each side’s fastest and slowest turns and leaving out a turn. Unstable boundaries block comparison. Small changes can hide in overlapping ranges.'
        ),
        T(
          '在复测结果展开“核对两边用时和关键一弯”，看上次和这次各侧的平均秒数。程序会试算本次每次略过一个弯，指出对用时差影响最大的一个。回放核对起止位置，记录保持原样。',
          'Expand Check each side and the key turn in a comparison. Review each side’s mean time. We try leaving out each turn in the latest run and point to the one that moves the gap most. Replay its boundaries. Your saved turns stay intact.'
        )
      ],
      T(
        '这是对假设变化的敏感范围，不能当统计置信区间。用时更接近，也可能只是改了路线。',
        'This is sensitivity to assumptions, not a statistical confidence interval. More even times can also come from a new line.'
      )
    ),
    c(
      'privacy',
      T('谁能看到我的视频？', 'Who sees my clip?'),
      T(
        '这款网页在本机读取视频和画面，不提交原片、截图、文件名或动作读数给分析服务器。从网址首次打开和下载算法需要网络。本地文件版已包含算法。',
        'This web app reads the clip on your device. It does not submit video, stills, filenames or motion readings to an analysis server. The hosted app needs an initial connection. The local file already contains the model.'
      ),
      [
        T(
          '网站会收到加载页面和静态文件所需的请求。系统相册里的云端原片，可能由相册先取回本机。',
          'The host receives requests for pages and static files. A cloud photo library may first retrieve your original to this device.'
        ),
        T(
          '不点保存就不写入雪季。保存的内容包括时间、角度、骨架坐标、练习、自评、条件和识别原片用的摘要。截图和原片分别勾选才保留。',
          'Nothing enters the season until you save. Records include timing, angles, pose coordinates, practice, self-checks, conditions and a file identifier. Stills and the video are separate opt-ins.'
        ),
        T(
          '共用设备上的同一浏览器资料可能被其他使用者看到。进雪季记录可逐条删除或清空。删一条也会解除以它为基准的关联。',
          'Anyone using the same browser profile might see saved runs. Delete one or all in Season. Removing a baseline also unlinks comparisons to it.'
        )
      ],
      T(
        '本机删除不会改动相册原片和你下载的备份。',
        'Deleting a record leaves your camera roll and downloaded backups alone.'
      )
    ),
    c(
      'save',
      T('换设备或重开后怎么找回来？', 'How can I reopen or move a season?'),
      T(
        '在同一浏览器、同一网址打开雪季记录。清除网站数据、隐私窗口结束、存储被回收或换网址，都可能让本机记录消失。',
        'Use Season in the same browser at the same address. Clearing site data, ending a private session, storage eviction or changing sites can make records unavailable.'
      ),
      [
        T(
          '超过 5 条时可以搜月份（如 2026-01）、正面、背面或练习，也能只看有用时对照或练习反馈的记录。连续关联至少 3 趟后，打开最新一条的“练习是怎样调整的？”查看每次调整。',
          'With more than 5 runs, search by month (like 2026-01), front, back or drill. Filter by timing comparisons or practice feedback. After linking 3 or more runs, open the latest and choose How has the drill changed?'
        ),
        T(
          '选择“导出记录”，把 JSON 文件放到自己选择的安全位置。包含计时、逐弯角度摘要、手标点杖和练习进度，不包含整段骨架、视频、截图或文件名。3.0 旧记录可点“选择原片补回角度”。用原设置分析，确认跟对人，再点“补回角度”。',
          'Use Export records and keep the JSON file somewhere you control. It contains timing, angle summaries, pole markers and progress without pose sequences, clips, stills or filenames. On a 3.0 run, choose the original and reanalyse with the saved settings. Check tracking and tap Add angles.'
        ),
        T(
          '在另一台设备打开同一应用，选“导入记录”，预览条数再合并。冲突会保留原数据。最多 500 条，每次导入不超过 20 MB。',
          'Open the app on your other device, choose Import, check the count and merge. Conflicts leave existing data intact. The limit is 500 entries and 20 MB per import.'
        ),
        T(
          '想回看某一弯时，可重选原片或用本机副本。补回角度要匹配原来的人物轨迹。转码后无法关联。',
          'Use the original file or local copy. Adding angles requires matching tracks. Re-encoded files cannot be linked.'
        )
      ],
      T(
        '记录用于个人复盘。请将原片和记录分别备份。上传到其他软件是你自己的选择。',
        'Keep your records and original videos backed up separately. Sharing with other applications is your choice.'
      )
    ),
    ...(singleFile
      ? [c(
          'offline',
          T('本地文件版怎么用？', 'How does this local copy work?'),
          T(
            '模型和手册都在这个 HTML 文件里。把它放在电脑上，用桌面浏览器直接打开。',
            'The model and manual are built into this HTML file. Keep it on your computer and open it in a desktop browser.'
          ),
          [
            T(
              '使用网址版时，请趁有网点页脚“离线使用”，准备好后断网重开该网址。电脑上的单文件版已内置模型。',
              'On the web, select Use offline in the footer while connected. Reopen the address offline before leaving. The desktop HTML file includes the model.'
            ),
            T(
              '先把视频下载到本机。无需联网、安装程序或启动服务器。',
              'Keep the original on your computer. You need no internet connection, app installation or server.'
            ),
            T(
              '浏览器可能限制本地文件的存储。建议每次用完在雪季记录中导出备份。',
              'Browsers can limit local file storage. Export a backup from Season after each session.'
            ),
            T(
              '切换文件位置、浏览器或网页版后，导入备份继续复盘。需要回放时重新选择原片。',
              'After moving the file, switching browsers or opening the hosted version, import your backup. Locate the original to replay it.'
            )
          ],
          T(
            '换版本前请备份。保留的视频或画面不会随记录迁移。',
            'Export before updating. Local videos and stills do not travel with your records.'
          )
        )]
      : [c(
          'homescreen',
          T('怎么放到手机桌面上？', 'How do I add this to my phone’s home screen?'),
          T(
            '添加一次，以后点图标就能打开，和普通 App 一样。',
            'Add it once. After that it opens from its own icon, like any other app.'
          ),
          [
            T(
              'iPhone：用 Safari 打开这个网址，点地址栏左边的按钮，再点共享。有的 iPhone 会直接显示共享按钮。点“查看更多”，再点“添加到主屏幕”。让“作为网页 App 打开”保持打开，最后点“添加”。',
              'iPhone: open this address in Safari. Tap the button left of the address, then Share. Some iPhones show the Share button directly. Tap View More, then Add to Home Screen. Keep Open as Web App switched on and tap Add.'
            ),
            T(
              '安卓手机：用 Chrome 打开这个网址，点右上角的“更多”，再点“安装并创建快捷方式”，然后点“安装”。',
              'Android: open this address in Chrome. Tap More at the top right, then Install and create shortcut, then Install.'
            ),
            T(
              'iPhone 的图标和 Safari 分开保存训练记录、设置和离线文件。请固定从图标打开。之前在 Safari 里存过记录的，先在“我的雪季”导出备份，再到图标里导入。',
              'On iPhone, the icon and Safari keep separate training records, settings and offline files. Always open it from the icon. If you already saved runs in Safari, export a backup from My season and import it after opening the icon.'
            )
          ],
          T(
            '在 iPhone 上删除图标，会同时删除存在里面的训练记录。删除前先导出备份。',
            'Deleting the icon on iPhone also deletes the training records stored in it. Export a backup first.'
          )
        ),
        c(
          'offline',
          T('雪场没网可以用吗？', 'Can I use this without a signal?'),
          T(
            '可以，要在有网时先准备好。手机上先添加到主屏幕，再从图标打开，滑到最下面点“离线使用”，再点“准备离线文件”。',
            'Yes, if you prepare while connected. On a phone, add it to the home screen first and open it from the icon. Scroll to the bottom, tap Use offline, then Prepare offline files.'
          ),
          [
            T(
              '看到“离线文件已准备”后，打开飞行模式，关掉再重新打开，选一段视频试一次。电脑上请用原来的浏览器和网址打开。',
              'When you see Offline files ready, turn on airplane mode, close it, open it again and try a video. On a computer, use the same browser and address.'
            ),
            T(
              'iPhone 上一定要从图标里准备。在 Safari 里准备的离线文件，图标用不了。',
              'On iPhone, prepare the files inside the app opened from the icon. Files prepared in Safari do not carry over to the icon.'
            ),
            T(
              '网页、手册和动作模型约占 75 MB。视频和训练记录与这份缓存分开。移除离线文件不删除训练记录。',
              'The page, manual and model take about 75 MB. This cache is separate from your clips and season. Removing offline files leaves your records intact.'
            ),
            T(
              '使用可用的 HTTPS 独立页面。应用内浏览器、嵌入页、隐私模式、登录验证或很小的存储空间可能让缓存失败。',
              'Use the full HTTPS page. In-app browsers, embedded pages, private mode, sign-in checks or limited space can prevent offline use.'
            ),
            T(
              '浏览器可能清理文件。出发前点“离线使用”逐项核对。如有缺失，请联网点“修复离线文件”。先把云端原片下载到手机。',
              'Browsers can clear files. Open Use offline to check each file. If needed, reconnect and select Repair offline files. Download cloud-only videos before leaving.'
            )
          ],
          T(
            '若浏览器阻止了离线功能，联网打开和本机分析仍可分开使用。',
            'If caching is unavailable, open the page while connected. The clip is still processed locally.'
          )
        )]),
    c(
      'trouble',
      T('打不开视频或分析停住了？', 'What if the clip or analysis fails?'),
      T(
        '先用系统浏览器单独打开网页。视频能播放、能精确取帧、能在本机保存是三个独立条件。',
        'Open the full page in a current browser. Video playback, accurate frame access and local storage depend on different capabilities.'
      ),
      [
        T(
          '从相册选片后没有预览？在 iPhone「照片」中点共享，把视频存到「我的 iPhone」，再从网页选择「选取文件」。建议 MP4、H.264、原速。MOV 和 HEVC 取决于系统。无法解码可用系统相册另存兼容副本。避免把隐私视频交给在线转换器。',
          'No preview from Photos? Save the clip to On My iPhone and use Choose File. Try a normal-speed MP4 with H.264. MOV and HEVC depend on the platform. Export a compatible copy with your device if needed. Avoid online converters for private footage.'
        ),
        T(
          '每次选取 1–60 秒。内存紧张时，先在本机裁出 10–20 秒、720p 或 1080p，再关闭多余标签。处理期间保持屏幕唤醒。',
          'Choose 1–60 seconds at a time. On a low-memory device, first trim a local 10–20 second clip at 720p or 1080p. Close extra tabs and keep the screen awake.'
        ),
        T(
          '离线已准备表示文件校验通过。分析时会自动选择引擎。D1 表示下载失败，E1 表示引擎未能启动，E2 表示模型未能启动。可用手动计时继续。浏览器只能用播放器估时的时候，仍可回放，但不会据此跨次判断。',
          'Offline readiness verifies files. The engine is selected at analysis time. D1 means a failed download, E1 an engine startup failure, and E2 a model startup failure. Manual timing is still available. Approximate player timing supports replay but is excluded from comparison.'
        ),
        T(
          '保存失败可取消保存原片和截图后重试。其他标签已修改记录时，重新读取并确认本次选择。',
          'If saving fails, turn off video and stills before retrying. If another tab changed your season, refresh it and check the new comparison.'
        )
      ],
      T(
        '高难度技术、疼痛或反复失控需要现场专业判断。先停稳再复盘，不要边滑边操作手机。',
        'Seek in-person help for difficult skills, pain or repeated loss of control. Review only after stopping safely.'
      )
    )
  ]
}
export const manualLink = (id = '', title = T('打开用户手册', 'Open user manual')) =>
  '<a class="text-link" href="' +
  manualURL +
  (id ? '#' + id : '') +
  '" target="_blank" rel="noopener">' +
  icon('book', 18) +
  h(title) +
  icon('external', 15) +
  '</a>'
export const chapterHTML = (c) =>
  '<p class="chapter-lead">' +
  h(c.lead) +
  '</p>' +
  (c.id === 'film' ? framingGuide() : '') +
  (c.id === 'angles'
    ? '<p class="caption"><a href="https://www.epfl.ch/labs/cvlab/data/ski-2dpose-dataset/" target="_blank" rel="noopener noreferrer">EPFL · Ski 2DPose ↗</a></p>'
    : '') +
  '<ol>' +
  c.steps.map((s) => '<li>' + h(s) + '</li>').join('') +
  '</ol><p class="tip">' +
  h(c.tip) +
  '</p>'
export function helpPanel(topic) {
  const sections = chapters()
  const selected = sections.find((c) => c.id === topic)
  if (selected)
    return {
      title: selected.title,
      body:
        chapterHTML(selected) +
        '<div class="actions">' +
        button('help', T('全部问题', 'All questions'), 'btn small', 'back') +
        manualLink(selected.id) +
        '</div>'
    }
  return {
    title: T('想了解什么？', 'How can we help?'),
    body:
      '<div class="faq">' +
      sections
        .map((c) =>
          button('help', h(c.title) + icon('next', 18), 'faq-link', null, 'data-topic="' + c.id + '"')
        )
        .join('') +
      '</div>' +
      manualLink()
  }
}

// A schematic made of inline shapes also works in the manual and the
// offline file. The two guide lines divide the visible picture into thirds.
function framingGuide() {
  const panel = (front) => {
    const head = front
      ? '<path fill="#fcac70" d="M86 40q11 11 22 0l-3 8-6 2-9-3Z"/><path fill="#7ae2de" d="m84 37 26-2-3 8-5 1-4-3-4 4-7-1Z"/><path fill="#e9fffe" d="m91 37 5-.4-5 6-4 .2Z"/>'
      : '<path fill="#507481" d="m85 36 25-1-1 3-22 2Z"/><path fill="#ffb77f" d="m93 45 10-1v3l-9 1Z"/>'
    const jacket = front
      ? '<path d="m97 50 10 29" stroke="#722c21" stroke-width="2.5"/><path d="m90 64 7 4-5 3m23-12-4 5 6 3" fill="none" stroke="#fca265" stroke-width="2"/>'
      : '<path d="m83 61 7-10 9-2 14 3 7 6-18 8Z" fill="#9f3616"/><path d="m89 55 11 5 15-6" fill="none" stroke="#ffd39f" stroke-width="3"/><path d="m95 72 20-4 5 9-23 4Z" fill="#b94213"/>'
    const trail = front
      ? '<path d="M65 47C45 69 124 82 109 122M79 47C59 69 138 82 123 122" stroke="#abcfd7" stroke-width="2" fill="none"/>'
      : '<path d="M112 118Q114 135 64 162M126 118Q128 135 78 162" stroke="#abcfd7" stroke-width="3" fill="none"/>'
    return (
      '<div><svg viewBox="0 0 210 162" aria-hidden="true" focusable="false">' +
      '<path fill="#d5e9eb" d="M0 0h210v162H0z"/><path fill="#94b7be" d="M0 13 37 44 76 10l33 22 46-29 55 39v46H0Z"/><path fill="#fff" d="M40 42 76 10l33 22 46-29 39 28-36-15-7 13-6-9-27 17-23-2-19-17-7 12-7-2Z"/><path fill="#f7fbfb" d="M0 62Q58 44 118 56T210 48v114H0Z"/>' +
      '<path fill="#35636a" d="m0 63 13-32 9 21h-4l7 11ZM24 60l7-20 8 19ZM169 58l10-22 9 19Zm18-3 12-33 11 31Z"/><path d="m0 78 103-11L0 115Zm210-16v20l-72-8Z" fill="#e0eef0"/>' +
      trail +
      '<path d="M0 54h210M0 108h210" stroke="#345b66" stroke-width="1.6" stroke-dasharray="5 5"/>' +
      '<path d="M91 137h29l35-14-32 3Z" fill="#bddadc"/><g stroke-linecap="round" stroke-linejoin="round" fill="none">' +
      '<path stroke="#26535d" stroke-width="4" d="m149 122-51 12-4-2m45-16-51 12-4-2"/>' +
      '<path stroke="#112f3a" stroke-width="12" d="M99 78l17 18-8 24m6-44 19 23-10 25"/><path stroke="#376775" stroke-width="3" d="m120 79 17 19-8 19"/>' +
      '<path stroke="#172f34" stroke-width="8" d="m112 113-3 8-6 2m24-5-3 8-8 2"/><path stroke="#f87937" stroke-width="3" d="m105 114 10 3m4 2 11 4"/>' +
      '<path stroke="#29444b" stroke-width="2.7" d="m59 67-18 58m108-55 20 46"/>' +
      '<path stroke="#df4a17" stroke-width="12" d="M95 56 80 75l-18-6m43-14 20 13 21 4"/>' +
      '<path stroke="#0c2934" stroke-width="11" d="m60 67 3 1m81 4 4 1"/></g>' +
      '<path fill="#f36322" d="m84 57 9-10 12-1 13 10 4 22-29 6Z"/>' +
      jacket +
      '<path fill="#0c303b" d="M84 38a13 13 0 1 1 26 0l-4 10-12 2-9-6Z"/>' +
      head +
      '<path fill="#597b82" d="M85 34q4-12 16-9l-8 3Z"/>' +
      '</svg><b>' +
      (front ? T('正面', 'Front') : T('背面', 'Back')) +
      '</b><span>' +
      (front ? T('滑向镜头', 'Toward the camera') : T('滑离镜头', 'Away from the camera')) +
      '</span></div>'
    )
  }
  return (
    '<figure class="frame-guide"><div>' +
    panel(true) +
    panel(false) +
    '</div><figcaption>' +
    T(
      '两条虚线把画面分成三格。头盔到雪靴尽量比一格高，头顶和脚下都留点空间。',
      'Use the dashed lines as a guide. Aim for a skier taller than one third of the frame, with space above the helmet and below the boots.'
    ) +
    '</figcaption></figure>'
  )
}
