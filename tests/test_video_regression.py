"""Synthetic transfer checks. No recordings, model or remote services needed."""
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import video_regression as reg


class VideoRegression(unittest.TestCase):
    def test_gap_before_and_after_occlusion(self):
        mask = np.array([False, False, True, False, False, False, True, False])
        self.assertEqual(reg.coverage(mask, 0, len(mask))['longest_gap'], 3)
        self.assertEqual(reg.coverage(mask, 0, 2)['longest_gap'], 2)
        self.assertEqual(reg.coverage(mask, 6, 7)['longest_gap'], 0)
        with self.assertRaises(ValueError):
            reg.coverage(mask, 0, len(mask) + 1)

    def test_bystander_during_short_occlusion(self):
        # Foreground spectator crosses the skier's horizontal position but is taller.
        rows = []
        for i in range(36):
            candidates = [(180 - 3*i, 161, 116, 1.4)]
            if i not in (14, 15, 16):
                candidates.append((100 + 2*i, 122, 38, 2.1))
            rows.append(candidates)
        path = reg.auto_track.path(rows, (12, 124, 122))
        np.testing.assert_array_equal(path[:, 0], [i for i in range(36) if i not in (14, 15, 16)])
        np.testing.assert_array_equal(path[:, 1], 100 + 2*path[:, 0])

    def test_frame_rate_and_aspect_ratio(self):
        # Exercise the actual decoder, rate normalizer and frame counter.
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            for width, height, fps in [(160, 96, 24), (96, 160, 60)]:
                with self.subTest(fps=fps):
                    clip = root / f'{fps}.mp4'
                    work = root / str(fps)
                    subprocess.run([reg.track.ff, '-v', 'error', '-f', 'lavfi', '-i',
                                    f'testsrc2=size={width}x{height}:rate={fps}:duration=1',
                                    '-c:v', 'libx264', str(clip)], check=True)
                    reg.track.scan(clip, work)
                    self.assertEqual(reg.properties(work/'Ski-Review.mp4'), [width, height, 30, 30])
                    compact=root/f'automatic-{fps}'
                    reg.track.scan(clip,compact,diagnostics=False)
                    self.assertEqual(reg.properties(compact/'Ski-Review.mp4'),[width,height,30,30])
                    self.assertEqual((compact/'source.json').read_bytes(),(work/'source.json').read_bytes())
                    self.assertTrue(list(work.glob('scan-*.jpg')))
                    self.assertFalse(list(compact.glob('scan-*.jpg')))
