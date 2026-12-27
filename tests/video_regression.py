"""Optional private local footage checks (never part of CI).

Run from the project root using the installed project Python. Replace the
example paths and zero-based landmarks with your own. Times for --variant
refer to the input in seconds. All frame numbers refer to the resulting
30 fps working clip, with an exclusive end. --spot takes a frame and a
manually checked torso centre (x, y fractions of the working image).
A spot checks crop proximity at that instant, not full-run identity.

    python tests/video_regression.py run.mov --window 0 90 --spot 60 .5 .48
    python tests/video_regression.py run.mov --variant 2 4 24 640
    python tests/video_regression.py run.mov --variant 2 4 60 960
    python tests/video_regression.py run.mov --cache /path/to/local/scan

Use --expect-turns to check the retained comparison count (including
flagged candidates), and --min-percent for overall single-video coverage.
Repeat with a demo and an alternate angle. Include distant, side-on,
crowded, obscured and backlit samples. Check excluded spans against the
footage before interpreting coverage. --cache reads an existing matching
track.scan / locate / estimate directory, skipping inference. Omit it to
exercise the actual pipeline after tracking or model changes. Clips and
temporary frames stay local. Never commit inputs, outputs or caches.
"""
import argparse
import contextlib
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

import cv2 as cv
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / '06_Analysis_Engine'))
import auto_track
import quick
import track
import turn_windows


def variant(source, target, start, seconds, fps, width):
    if start < 0 or seconds <= 0 or not (1 <= fps <= 120 and 64 <= width <= 3840 and width % 2 == 0):
        raise ValueError('Check interval, frame rate and even width')
    subprocess.run([track.ff, '-v', 'error', '-ss', str(start), '-i', str(source),
                    '-t', str(seconds), '-an', '-vf', f'fps={fps},scale={width}:-2',
                    '-pix_fmt', 'yuv420p', '-c:v', 'libx264', str(target)], check=True)
    w, _, rate, count = properties(target)
    if w != width or abs(rate - fps) > .01 or abs(count - seconds * rate) > 1:
        raise ValueError('Unexpected variant format or truncated source interval')


def properties(path):
    video = cv.VideoCapture(str(path))
    try:
        if not video.isOpened():
            raise ValueError('Cannot decode clip')
        return [video.get(i) for i in (3, 4, 5, 7)]
    finally:
        video.release()


def coverage(mask, start, stop):
    if not 0 <= start < stop <= len(mask):
        raise ValueError('Window outside working clip')
    section = mask[start:stop]
    return dict(start=start, stop=stop, usable=int(section.sum()),
                percent=round(100*float(section.mean()), 1), longest_gap=turn_windows.longest_gap(section))


def audit(source, work, windows, spots):
    meta = json.loads((work/'source.json').read_text())
    if track.digest(source) != meta['sha256']:
        raise ValueError('Cache and source do not match')
    width, height, fps, n = properties(work/'Ski-Review.mp4')
    if [width, height, fps, n] != [meta['width'], meta['height'], 30, meta['n']]:
        raise ValueError('Working video and metadata differ')
    data = np.load(work/'data.npy', allow_pickle=False)
    with np.load(work/'raw.npz', allow_pickle=False) as raw:
        visibility = raw['points'][:, :, 2]
    if data.shape != (n, 38) or visibility.shape != (n, 13):
        raise ValueError('Pose arrays and video lengths differ')
    valid, turns = quick.measure(data, visibility)
    accepted, audit_rows = turn_windows.candidates(data, visible=valid)
    checks = []
    for frame, x, y in spots:
        i = int(frame)
        if i != frame or not (0 <= i < n and 0 <= x <= 1 and 0 <= y <= 1):
            raise ValueError('Expected a frame number and normalized spot position')
        u, v, h = data[i, :3]
        if not h > 0:
            raise ValueError('Invalid tracking height')
        error = float(np.hypot(u-x*width, v-y*height)/h)
        checks.append(dict(frame=i, offset_in_heights=round(error, 3),
                           near=error <= .5, usable=bool(valid[i])))
    return dict(input=properties(source), working=[width,height,fps,n],
                overall=coverage(valid, 0, len(data)),
                windows=[coverage(valid, a, b) for a, b in windows], spots=checks,
                comparison_turns=len(accepted), comparison_windows=audit_rows,
                single_video_candidates=len(turns),
                single_video_complete=sum(bool(t['full']) for t in turns))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('source', type=Path)
    group = parser.add_mutually_exclusive_group()
    group.add_argument('--cache', type=Path)
    group.add_argument('--variant', nargs=4, metavar=('START', 'SECONDS', 'FPS', 'WIDTH'))
    parser.add_argument('--window', nargs=2, action='append', type=int, default=[])
    parser.add_argument('--spot', nargs=3, action='append', type=float, default=[])
    parser.add_argument('--min-percent', type=float, default=0)
    parser.add_argument('--expect-turns', type=int)
    args = parser.parse_args()
    if not 0 <= args.min_percent <= 100:
        parser.error('Expected percentage in [0, 100]')
    source = args.source.resolve(strict=True)
    with TemporaryDirectory() as tmp:
        if args.variant:
            start, seconds, fps, width = args.variant
            copy = Path(tmp)/'variant.mp4'
            variant(source, copy, float(start), float(seconds), int(fps), int(width))
            source = copy
        work = args.cache or Path(tmp)/'scan'
        if not args.cache:
            with contextlib.redirect_stdout(sys.stderr):
                track.scan(source, work)
                auto_track.locate(work)
                track.estimate(work, retry=True)
        result = audit(source, work, args.window, args.spot)
    print(json.dumps(result, allow_nan=False))
    if args.expect_turns is not None and result['comparison_turns'] != args.expect_turns:
        raise SystemExit('Unexpected number of comparison turns')
    if result['overall']['percent'] < args.min_percent or any(not s['near'] for s in result['spots']):
        raise SystemExit('Coverage threshold or manual spot check failed')


if __name__ == '__main__':
    main()
