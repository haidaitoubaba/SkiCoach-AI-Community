"""Find nearly static intervals inside otherwise changing ski footage."""
import cv2 as cv
import numpy as np


class RepeatedPictures:
    """Catch pauses re-exported with a new timestamp on every picture.

    This complements the exact source timestamps. These thresholds are
    heuristics on 8-bit luminance, not a claim about why motion stopped.
    """
    def __init__(self):
        self.base: np.ndarray | None = None
        self.start = 0
        self.entry = (0., 0.)
        self.spans: list[list[int]] = []

    def add(self, i, picture):
        h, w = picture.shape[:2]
        size = (256, 144) if w > h else (144, 256)
        image = cv.cvtColor(cv.resize(picture, size), cv.COLOR_BGR2GRAY)
        if self.base is not None:
            # Compare with the beginning, not just the preceding frame.
            # A small movement in a slow turn accumulates over time.
            diff = cv.absdiff(image, self.base)
            mean = cv.mean(diff)[0]
            peak = cv.minMaxLoc(cv.blur(diff, (3, 3)))[1]
            if mean <= 1.6 and peak <= 12:
                return
            # Require changes at both ends, including one clear change
            # across the frame. A static intro or a trailing still is
            # ambiguous. Normal 15/24 Hz repeats last fewer than 5 ticks.
            if self.start and i - self.start >= 5:
                prior, high = self.entry
                if min(prior, mean) >= .15 and min(high, peak) >= 15 and max(prior, mean) >= 1:
                    self.spans.append([self.start + 1, i])
            self.entry = (mean, peak)
        self.base = image
        self.start = i

    def merge(self, held):
        """Return sorted, disjoint half-open intervals for the replay."""
        for start, end in self.spans:
            held[start:end] = True
        edges = np.flatnonzero(np.diff(held, prepend=False, append=False))
        return edges.reshape(-1, 2).tolist()
