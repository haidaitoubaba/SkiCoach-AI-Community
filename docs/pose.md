# Independent pose data · 外部关键点

The standard review and cycle player work with MediaPipe alone. The optional comparison and trajectory pages require a second set of independently estimated landmarks. This project accepts local NumPy data without requiring a particular detector. It does not generate the external estimates. Never duplicate the archive and present it as independent evidence.

常规复盘和转弯周期只需 MediaPipe。姿态对照与轨迹页还需要用户提供独立来源的第二套关键点。请勿用同一份数据复制后作为交叉验证。合成例子用于检查页面行为，不能用于评估识别准确率。

## Input format

Start with a reviewed 30 fps run with at least two complete turns. Set ID to its archive directory. Use a new work folder and run from the checkout root.

```sh
ID=YYYY-MM-DD
ROOT="$PWD"
E=06_Analysis_Engine
P="$E/.venv/bin/python"
W=".work-pose-$ID"
V="$ROOT/02_Video_Analysis/$ID/Ski-Review.mp4"
D="$ROOT/04_Progress_History/$ID/data.npy"
mkdir "$W"
```

Write `$W/detections.npz` with `numpy.savez`. Use the same frame order and count as the normalized video. N is the frame count and K is a fixed maximum number of candidates per frame. Only open trusted input.

| Field | Shape | Contents |
| --- | --- | --- |
| digest | scalar string | Lowercase SHA-256 hex of the exact data.npy file |
| boxes | N × K × 5 | x1, y1, x2, y2, confidence |
| poses | N × K × 13 × 3 | x, y, confidence for nose, then paired shoulders, elbows, wrists, hips, knees, ankles |

Use finite numbers and confidence in [0,1]. Pad unused detections with zeros. Pairs are sorted by image x during import. For frame row d, convert a video point to crop pixels with `([x,y]-d[:2])*168/d[2]+[160,148]`. The crop is 320 × 320. Box height must be between 90 and 250 pixels. See [the synthetic generator](../examples/demo.py) for a complete input fixture.

```sh
"$P" "$E/pose_compare.py" "$ID" --root "$ROOT" --cache "$W/detections.npz" --output "$W/pose.html"
```

Continue to [trajectory analysis](trajectory.md) with these variables. Private archives, detector outputs and reports should stay outside commits.
