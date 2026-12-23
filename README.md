# SkiCoach AI Community

[简体中文](README.zh-CN.md) · [Review workflow](docs/workflow.md) · [Changes](CHANGELOG.md)

Review an alpine ski run one turn at a time. The bilingual HTML player connects each coach observation to the frames behind it. Toggle skeletons, a suggested movement overlay, ski axes and projected angles. Compare runs in a local training journal and revisit a six-day practice plan.

**What needs a reviewer?** Select the skier, mark tracking anchors, check unreliable frames, identify turns and pole windows, and write feedback in Chinese and English. MediaPipe estimates body landmarks. The program computes projected angles, renders the report and archives the run. The overlay is illustrative. The ratings are informal coaching judgments. A single camera cannot establish edge angle, foot pressure or a CSIA qualification.

## Try the synthetic example

With Python 3.12 and uv, run these commands from the checkout root. Open demo.html in your browser. Two illustrated turns include 11 deliberately offset ankle observations in turn two. Expand “Review sustained differences” to inspect them. No footage, model downloads or accounts are needed. This is a UI demonstration, not a model benchmark.

```sh
uv venv --python 3.12 06_Analysis_Engine/.venv
uv pip install --python 06_Analysis_Engine/.venv/bin/python -r 06_Analysis_Engine/requirements.txt
06_Analysis_Engine/.venv/bin/python examples/demo.py demo.html
```

## Start on macOS

Use Python 3.12, [uv](https://docs.astral.sh/uv/) and Node.js for JavaScript checks. Run from the checkout root. The tested platform is Apple Silicon with the STHeiti Medium font. Set SKI_FONT to a compatible CJK font file if necessary.

```sh
E=06_Analysis_Engine
P="$E/.venv/bin/python"
"$P" init_workspace.py
"$P" -m unittest discover -s tests -v
"$P" "$E/coach.py" pending
```

Initialization downloads Google's Pose Landmarker Heavy v1 and checks its SHA-256. For offline initialization use `"$P" init_workspace.py --model /path/to/pose.task`. Tests use a generated clip and synthetic landmarks in a temporary directory. No footage or Cloudflare login is required.

## Review your first run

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


## Optional comparison and trajectories

The standard review and turn cycles use MediaPipe. To inspect agreement and trajectories, [supply an independent pose stream](docs/pose.md) and [build the trajectory report](docs/trajectory.md). No second inference engine or weights are bundled. The optional sharing command uses the standard report ZIP. Keep trajectory reports local. See [privacy guidance](SECURITY.md).
