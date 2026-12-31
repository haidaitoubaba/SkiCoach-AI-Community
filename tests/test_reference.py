import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / '06_Analysis_Engine'))
import reference_compare as ref


class ReferenceComparison(unittest.TestCase):
    def test_only_bounded_turns_with_continuous_tracking(self):
        data = np.zeros((360, 38))
        data[:, 37] = 1
        data[:, 31] = 30*np.sin((np.arange(360)-20)*np.pi/88)
        turns = ref.detect(data)
        self.assertEqual([side for _, _, side in turns], [1, -1, 1])
        for edges, peak, _ in turns:
            self.assertEqual(len(set(edges)), 6)
            self.assertTrue(edges[2] <= peak < edges[3])
        data[130:160, 37] = 0
        self.assertEqual([side for _, _, side in ref.detect(data)], [1, 1])

    def test_limited_tracking_does_not_replace_the_replay_frame(self):
        data = np.zeros((360, 38))
        data[:, 37] = 1
        data[:, 31] = 30*np.sin((np.arange(360)-20)*np.pi/88)
        with tempfile.TemporaryDirectory() as temp, patch.object(
            ref.cycles, 'extract', side_effect=lambda video, run, *args: run
        ), patch.object(ref.automatic_views, 'classify'):
            folder = Path(temp)
            np.save(folder/'data.npy', data)
            np.savez(folder/'raw.npz', points=np.ones((360, 13, 3)))
            meta = dict(width=640, height=480, sourceRange=[90, 450])
            full = ref.analyze_turns(folder, meta)
            self.assertNotIn('trackedSection', full)
            self.assertEqual(full['focus'], full['turns'][0]['peak'])
            section = dict(start=10, end=345, reason='jump')
            (folder/'track.json').write_text(json.dumps(dict(automatic=True, focus=section)))
            limited = ref.analyze_turns(folder, meta)
            self.assertEqual(limited['focus'], full['focus'])
            self.assertEqual(limited['trackedSection'], section)
            self.assertEqual(limited['sourceRange'], [90, 450])

    def test_missing_late_samples_are_not_zero(self):
        metrics = [[0, i] for i in range(100)]
        self.assertEqual(ref.observation(dict(metrics=metrics))['late'], 74.5)
        masked = [[0, None if i < 75 else i] for i in range(100)]
        self.assertIsNone(ref.observation(dict(metrics=masked))['late'])

    def test_reject_overlapping_windows(self):
        turn = ([0, 10, 20, 30, 40, 50], 26, 1)
        with self.assertRaisesRegex(ValueError, 'Invalid comparison'):
            ref.assemble(None, np.zeros((100, 38)), {}, [turn, turn])
