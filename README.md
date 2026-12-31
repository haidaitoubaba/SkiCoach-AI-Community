# SkiCoach AI Community

[简体中文](README.zh-CN.md) · [Web quick start](web/README.md) · [Mac manual](docs/user-manual.md) · [Mac setup](docs/setup.md) · [Reading measurements](docs/quick.md#reading-measurements) · [Changes](CHANGELOG.md)

## What should I try on my next run?

Open [**TurnPeek**](https://haidaitoubaba.github.io/turnpeek/) on your phone or laptop. Video analysis runs on your device without a login, installation, API key or paid subscription. The first analysis downloads 45 to 60 MB of recognition tools, so use Wi-Fi. [Build or serve a copy](web/README.md).

1. Choose one continuous 15–30 second run filmed from the front or back and press **Start**. The app finds the skier by itself. If two people ski alike, pause and tap your own jacket first.
2. Read the **Diagnosis**: your stage, what is going well and up to three things to practise, each with a drill. Check that the lines on the video follow you.
3. **Turns** loops any turn slowly. **Angles** marks a measure on the video and shows its curve. **Compare** puts two turns side by side, from this run or from another video of yours.
4. Tap **That is me. Save this run** to keep it in your season on this device. Film again under the same conditions to see how the priorities moved. See the [user manual](https://haidaitoubaba.github.io/turnpeek/manual.html).

The web app uses projected motion and timing. It cannot measure pressure, true edge angles or instructor levels, and it does not judge carving. A visible skier may have no reliably timed turns.

## Optional Mac workflow

This separate local preview runs on Apple silicon. Its storage and report files are independent of the web app.

1. **Open SkiCoach.** For the source package, extract it into a writable folder, install [uv](docs/setup.md) and double-click `SkiCoach.command`. The first setup needs internet access. Keep Terminal open. If you already have the separate Mac preview app, open it directly on macOS 15 or later.
2. **Choose ski video** and select **Start analysis**. Use one continuous MP4, MOV or M4V up to 1 GB. Select **Try a sample** to look around without a video.
3. **Open report** and watch the run. Check the skier and the turn boundaries. Skip uncertain turns. Under **Next run**, replay the evidence and save the practice card. If the view is unclear, check the filming tips.
4. **Log & compare** saves a checked run with its date and conditions. Film another run under similar conditions to check the practice. Return to **My season** to reopen your runs and back them up.

For side-by-side playback select **Compare with a demo** before analysis. For a correction select **Edit turn times** and mark the changes of direction on the video. See [how to review a run](docs/quick.md). With one camera, the app cannot measure true edge angles, exact edge changes or pressure under a foot.

The source launcher saves reports under `02_Video_Analysis/Auto`. Reports and video backups contain footage. Check what is visible before sharing.

## Optional reviewed journal

For coaching notes, training plans, illustrated movement cues and journal comparisons, follow the [review workflow](docs/workflow.md). This separate workflow requires tracking checks, turn and pole annotations and bilingual feedback. Ratings are informal coaching judgments. They do not confer a CSIA qualification.

## Try the synthetic example

With Python 3.12 and uv, run these commands from the checkout root. Open demo.html in your browser. Two illustrated turns include 11 deliberately offset ankle observations in turn two. Expand “Review sustained differences” to inspect them. No footage, model downloads or accounts are needed. This is a UI demonstration, not a model benchmark.

```sh
uv venv --python 3.12 06_Analysis_Engine/.venv
uv pip install --python 06_Analysis_Engine/.venv/bin/python -r 06_Analysis_Engine/requirements.txt
06_Analysis_Engine/.venv/bin/python examples/demo.py demo.html
```

## Developer checks and manual workflows on macOS

Use Python 3.12, [uv](https://docs.astral.sh/uv/) and Node.js for JavaScript checks. Run from the checkout root. The tested platform is Apple Silicon with the STHeiti Medium font. Set SKI_FONT to a compatible CJK font file if necessary.

```sh
E=06_Analysis_Engine
P="$E/.venv/bin/python"
"$P" init_workspace.py
"$P" -m unittest discover -s tests -v
"$P" "$E/coach.py" pending
```

Initialization downloads Google's Pose Landmarker Heavy v1 and checks its SHA-256. For offline initialization use `"$P" init_workspace.py --model /path/to/pose.task`. Tests use a generated clip and synthetic landmarks in a temporary directory. No footage or Cloudflare login is required.

## Archive a reviewed run

Put a short clip in `01_Original_Videos/`. An empty pending list is normal before adding a video. Follow the [command walkthrough](docs/workflow.md) or ask a Codex agent to follow [the included skill](skills/ski-coach/SKILL.md) in this checkout. Keep Python assertions enabled.

After archiving, open `00_Training_Dashboard.html` locally. Keep the journal folders together. Each run has its own full report, annotated MP4, portable ZIP and Markdown plan.

## Privacy and sharing

The engine runs locally. An agent that reads footage may process it through its own service. Sharing is optional. Review the ZIP before deployment, including audio, bystanders and coaching notes. A Workers link is accessible to anyone who receives it. Never commit footage, generated reports, share URLs or credentials. See [sharing instructions](docs/workflow.md#optional-sharing).

[MIT](LICENSE) for project code and documentation. See [third-party resources](THIRD_PARTY.md). This project is independent of CSIA.

## Compare two turns

After archiving a reviewed 30 fps run, use its identifier in place of YYYY-MM-DD.

```sh
06_Analysis_Engine/.venv/bin/python 06_Analysis_Engine/cycles.py YYYY-MM-DD
```

Open the new Turn-Cycles-YYYY-MM-DD.html locally. It embeds silent, cropped frames and annotations. Keep it private. Use `--root PATH` for a separate archive, `--output FILE.html` for a new filename, or `--reference ID` to add another run to B. Existing files are never overwritten. Pick comparable views. Only complete turns with all five phases qualify. Two turns are required for a comparison.

Each curve samples 101 positions including the last frame. Phase alignment stretches each stage to an equal fifth of the timeline, while whole-turn mode preserves elapsed proportions. Times and direction labels refer to the original footage even when B is mirrored. A reference shadow is another recorded posture, not a prescribed correction. Differences are screen-space offsets after hip alignment. Wrists and ankles use tracked height as the scale. The inside designation is an estimate from screen lean. No automatic proficiency score is inferred.


## Optional cross-check using an independent pose stream

The standard review and turn cycles use MediaPipe. For a separate trajectory report that compares two sets of landmarks, [supply an independent pose stream](docs/pose.md) and [build the trajectory report](docs/trajectory.md). No second inference engine or weights are bundled. The optional sharing command uses the standard report ZIP. Keep trajectory reports local. See [privacy guidance](SECURITY.md).
