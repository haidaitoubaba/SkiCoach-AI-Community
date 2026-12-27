# SkiCoach AI Community

[简体中文](README.zh-CN.md) · [Mac setup](docs/setup.md) · [Automatic reports](docs/quick.md) · [Changes](CHANGELOG.md)

## Analyze your own video on Mac

SkiCoach 2.1 follows a skier in your clip and saves a bilingual interactive HTML report. Use an Apple silicon Mac and **uv**. The first launch needs internet access to install Python, dependencies and the pose model. Analysis runs locally without Codex, an API key or a cloud account.

1. Extract the versioned source ZIP into its own writable folder. Keep earlier training folders separate.
2. Double-click `SkiCoach.command` and keep Terminal open. See [setup and recovery](docs/setup.md) if it does not start.
3. Choose a short MP4, MOV or M4V clip (up to 1 GB each). Add a demo clip if you want to compare turns. Select **Analyze and create report**.
4. Open the result or reopen its HTML file in `02_Video_Analysis/Auto`. The report embeds images from your footage. Check them before sharing.

**One clip** gives you an automatic replay with tracking, turn estimates and projected angles. **Two clips** let you compare turns by phase and adjust the reference overlay. Check the skier and turn matches. If needed, copy the turn list into **Edit turns in seconds**, adjust the boundaries and analyze again. When the view allows it, compare both shins, leg extension and the path through the turn. Occlusion and differences in viewpoint can hide turns or make angles unreliable. A single camera cannot measure actual edge angle, exact edge change or foot pressure.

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
