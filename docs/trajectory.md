# Camera-compensated turn review

Run the [pose workflow](pose.md) first, keeping the same variables, source clip and cache. The following creates an offline HTML with trajectory and cycle views plus optional pose inspection. Optional --follow and --labels inputs are the same as in pose_compare.py. Omit --follow if the independent tracker was not run. Pick a fresh output path for each build.

```sh
"$P" "$E/camera.py" "$V" "$D" "$W/motion"
"$P" "$E/trajectory.py" "$ID" --root "$ROOT" --cache "$W/detections.npz" --motion "$W/motion" --output "$W/trajectory.html"
```

The cache and the generated HTML include the full field of view, people in the background and private annotations. Keep them local. The original review stays intact.

## What the plots measure

- The motion pass tracks corners outside the skier crop in both directions, rejects inconsistent matches, and estimates translation, rotation and uniform scale with RANSAC. It uses short keyframe intervals, reserving every fifth match for a residual check. If a continuous estimate cannot be obtained the report stops rather than connecting separate views.
- Each filtered Model B ankle midpoint and hip midpoint is moved into first-frame coordinates. Smoothing uses a four-frame Gaussian within continuous observations. Gaps stay blank. The video reprojects this path into each frame. The uncorrected layer follows the original screen coordinates. Map orientation follows the camera, not the fall line.
- The largest horizontal deviation from the linear start-to-end path selects the excursion side. The horizontal extreme on that side gives reversal time, expressed as a percentage of annotated duration. The highlighted interval extends within 2% of the lateral range. Incomplete, short, poorly covered and ambiguous turns are omitted from shape comparisons. The optional MediaPipe check uses the same transform and timing.
- Relative span divides lateral range by median projected tracking height. Course direction uses a centered displacement from six frames before to six frames after, with image-down as zero and the exit side positive. Redirect time counts the contiguous samples inside ±45° surrounding the reversal only when both threshold crossings are supported.
- Subjects, zoom, changing depth and non-planar terrain can bias projected geometry. These are image-based comparisons, not measurements of ski edge, actual radius, pressure, speed or carving quality. A small held-out residual is a local camera fit diagnostic, not a guarantee against cumulative drift.

## Phase feedback

The report evaluates cached model outputs locally. Cycles use the original coordinates only for joints supported by Model B. Trajectories still show the filtered external track. Inspection keeps both original overlays available. Use Back to review to restore the original view and frame.

A warning requires six consecutive 30 fps frames with the same shoulder, hip or ankle outside the 6% height tolerance. Occlusion and single-model frames interrupt the sequence. During playback only active intervals show a warning. A collapsed index links to the start of each interval.

On complete turns, phase medians use core-aligned frames whose leg, torso and differential angles each differ by at most 5° across models. Require at least six frames and 60% phase coverage. The inside-hand cue requires both models to show the inside wrist lower in at least 75% of accepted frames. These are review heuristics. Coaching prompts are practice suggestions, not validated diagnoses. No pressure, edge or certification inference.
