---
name: ski-coach
description: Analyze personal alpine skiing videos in the Ski training workspace. Use for 双板滑雪视频逐弯分析、CSIA 训练评估、双语回放、六日计划、跨雪日进步对比、滑雪报告分享网址和二维码 or adding ski footage to the training journal.
---

# Ski Coach

以含有 06_Analysis_Engine 的项目目录为根目录。引擎在 `06_Analysis_Engine`。先检查目录、用户指定的视频及项目指令。默认用用户语言沟通，报告中英双语。先回答本次问题。仅咨询、复盘旧片或查进度时直接读现有记录，不创建新记录。

## 新录像

1. 在根目录执行以下命令。若工作区不在该目录，用工具的 workdir 指定目录。尊重文件系统授权边界。
   ```sh
   E=06_Analysis_Engine
   P="$E/.venv/bin/python"
   "$P" "$E/coach.py" pending
   ```
   pending 只列根目录和 01_Original_Videos 顶层未登记的源片。也处理明确指定的其它路径。不要把标注版、转码副本当新训练。多个片段分开建档。检查 SHA-256、片段内容、实际日期、机位及目标身份。缺少拍摄日期可用分析日，标明依据。多人时先看缩略图，只有无法识别主角才询问。无新片就说明，不用旧片制造进步。
2. 读取 [复核与生成说明](references/review.md)，用其中的流程完成分析、生成、验证与本地归档。不要只给计划。引擎负责计算，执行者需逐段看画面并填入本片独立的教练判断。对照最近的 `04_Progress_History/<id>/review.json`、角度和计划，核实上次目标是否能在新片验证。报告不能复制基准的评分、帧号、部位或时机。
3. 结合 CSIA L1–4 公开滑行任务解释优势、证据、短板、下一步，区分动作证据、练习假设和未展示项目。涉及当前标准、个人安全或新的示范资料时，查官方来源并给链接。原报告引用的 CSIA 指南位于 https://csia.snowpro.com/ServicesServlet/telechargement/document/ 下的 L1CG-EN.pdf、L2SCG-EN.pdf、L3CG-EN.pdf 和 L4CG-EN-25.pdf。训练星级和二维虚影仅用于个人复盘，勿声称是考官或给出通过率。
4. 新录像逐条归档并核验后，仅在用户已明确要求分享时执行下方发布步骤。要求仅本地、不发布时跳过。不批量补发历史记录，不向第三人发送消息。
5. 发布成功后先给可直接打开的完整网址和二维码 PNG 链接，说明持完整链接者可免登录查看和转发。再给看板、逐帧 HTML、分享 MP4、ZIP 和计划的绝对路径链接，指出证据最清楚的时段、下一次一两条练习口令、与前次可比的变化及缺失证据。

## 单片网址与二维码

在项目根目录使用上面的 E 和 P。ID 取本片 review.json 的 id。同日多条也逐条处理。

```sh
"$P" "$E/share.py" publish "$ID"
```

仅将单片双语互动报告、回放帧和标注 MP4 托管到 Cloudflare Workers 的 自有子域名（用 SKI_WORKERS_DOMAIN 设置，例如 example.workers.dev），每条新记录使用独立 Worker 和随机路径。原始文件、全局看板、其他记录和 ZIP 保留本地。确认发布内容仅涉及本次分享范围。使用本机已登录的 Wrangler。成功后核对 05_Sharing/<id>/Share-Link.txt、Share-QR.png 和看板。只做本地构建测试可用 prepare 替代 publish。

问“网址在哪里”时直接用 `"$P" "$E/share.py" link "$ID"`，不上传。已有链接复用原网址。若发布中断，保留 .worker.json，重跑 publish 仅核验该地址。若确定部署未发生，先核对 Cloudflare 端状态和失败原因，再移走该次失败记录重试。验证失败时交付本地结果并说明原因，不给未验证网址。

## 历史与比较

看板是 `00_Training_Dashboard.html`，需要原目录中的 `04_Progress_History`。每条记录有 review.json、angles.csv、data.npy、poses.js 和图片集。汇总 CSV 与看板由 `"$P" "$E/coach.py" dashboard` 从 review.json 重建，不直接修改汇总文件。

判断进步前先匹配任务、方向、坡度、机位、雪况和片速。不明时可以并排看动作，保留 group 为空，避免跨条件定量结论。计时使用完整弯，左右各至少两个，差值除以较短的平均时间。观察趋势优先使用相同阶段多弯表现。看板勾选为浏览器内自评，不能推断成已完成训练或自动升星。用户提供训练完成信息时在下一次 previous 中区分自评和视频验证。若用户要求修订已有记录，定位具体源数据，另存修订版、验证并维护历史，不覆盖无关原片或旧档。
