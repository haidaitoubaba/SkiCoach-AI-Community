# Review a run

Use the [setup commands](../README.md) first. Keep the same terminal variables throughout. Use only trusted, locally authored annotation files. Pick a short clip with an identifiable subject. All frame numbers refer to the normalized 30 fps working video. Intervals include the first frame and exclude the last.

## Track

```sh
SRC="$PWD/01_Original_Videos/run.mov"
W=".work-$(date +%Y%m%d-%H%M%S)"
"$P" "$E/track.py" scan "$W" "$SRC"
```

Replace run.mov with your filename. Inspect the scan sheets and source.json. Write track.json inside W. Each anchor gives frame index, center x, center y and helmet-to-boot height in working video pixels. Start at 0 and finish at n−1. Mark every 10–15 frames or more frequently through quick movements. Exclude occlusions and identity switches. Example for 31 frames only:

```json
{"anchors":[[0,250,400,140],[10,270,410,155],[20,310,420,160],[30,350,430,165]],"exclude":[[7,9]]}
```

```sh
"$P" "$E/track.py" estimate "$W"
"$P" "$E/coach.py" draft "$W"
```

Inspect qa images and metrics.csv. Ignore interpolated rows with valid=0. Rerun estimate for new anchors or smooth for changed exclusions. Draft creates review.json once.

## Annotate

Use plain-text pairs [Chinese, English]. See [validation and field order](../06_Analysis_Engine/coach.py) and the [synthetic fixture](../tests/test_pipeline.py).

- Set id to YYYY-MM-DD with an optional unique suffix such as -02. Set date, date_basis and bilingual task, terrain, view, level, priority, previous and summary. Leave group empty unless conditions are comparable.
- Write four levels of observations. For l3, use 0 unseen, 1 partially seen, 2 observable for demonstration parallel, black-run short turns, advanced parallel and bumps. Record ten targets in SKILLS order. Use 1–5 stars with evidence frame indices or null for both score and frame.
- For each turn mark starts for transition, initiation, shaping, finish and release. Start the first turn at frame zero. Use side 1 for screen-right inclination or -1 for left. Set peak, complete, pole interval or null, pole_note, and one notes and fixes pair per phase. Set focus to a clear peak.
- Mark joint intervals only when joints are visible. Use axes entries [frame,x1,y1,x2,y2] on a 160×160 version of the pose crop. Insert [frame] to break interpolation. Leave axes empty when unclear.
- For each of six days, choose a zero-based drill from drills.json, set range to a relevant clip interval and write a cue pair. Check that demonstrations and goals match the evidence.

## Render and archive

```sh
"$P" "$E/coach.py" render "$W"
```

Review both languages, overlays, phase jumps, drill clips, MP4 and extracted ZIP before archiving. The archive keeps a copy of the source. Avoid reusing identifiers.

```sh
"$P" "$E/coach.py" archive "$W" "$SRC"
```

Open 00_Training_Dashboard.html. If only dashboard generation failed, run coach.py dashboard after confirming the archive exists.

## Optional sharing

Use the current main branch. Install Node.js and curl. Run the following offline check with the archived ID:

```sh
ID=2000-01-01
"$P" "$E/share.py" prepare "$ID"
```

Only the standard Ski-Share.zip is supported. Trajectory and external pose reports remain local. To publish, put Wrangler on PATH, sign in to the intended Cloudflare account and substitute its actual Workers domain below. The publish command uploads the individual interactive page including its audio, replay chunks and annotated MP4. The URL is unlisted and transferable. The QR image contains the same link.

```sh
export SKI_WORKERS_DOMAIN=example.workers.dev
"$P" "$E/share.py" publish "$ID"
"$P" "$E/share.py" link "$ID"
```

Keep .worker.json private. Following a failed deployment, rerunning publish checks the recorded address without creating a second Worker. Inspect the account before resetting a failed deployment record. To withdraw a report, remove its Worker in Cloudflare, then move the local share receipt and QR outside the journal and rebuild the dashboard. Removing a local file alone does not withdraw a hosted page.
