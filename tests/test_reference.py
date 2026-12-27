import sys
import unittest
from pathlib import Path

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

    def test_missing_late_samples_are_not_zero(self):
        metrics = [[0, i] for i in range(100)]
        self.assertEqual(ref.observation(dict(metrics=metrics))['late'], 74.5)
        masked = [[0, None if i < 75 else i] for i in range(100)]
        self.assertIsNone(ref.observation(dict(metrics=masked))['late'])

    def test_reject_overlapping_windows(self):
        turn = ([0, 10, 20, 30, 40, 50], 26, 1)
        with self.assertRaisesRegex(ValueError, 'Invalid comparison'):
            ref.assemble(None, np.zeros((100, 38)), {}, [turn, turn])
