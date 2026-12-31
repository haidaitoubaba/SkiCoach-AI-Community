"""Shared evidence for 30 fps automatic reports. Stops are exclusive."""
import numpy as np
from scipy.ndimage import gaussian_filter1d


def bounds(text):
    if not isinstance(text, str) or len(text) > 3000:
        raise ValueError('边界格式错误 / Invalid boundaries')
    rows: list[tuple[int, int]] = []
    previous = 0.
    for line in text.splitlines():
        if not line.strip():
            continue
        try:
            start, stop = map(float, line.replace(',', ' ').split())
            a, b = round(30*start), round(30*stop)
        except (ValueError, OverflowError):
            raise ValueError('每行两个秒数 / Two times in seconds per line') from None
        if start < previous or stop-start < 1-1e-9 or b-a < 30:
            raise ValueError('每弯至少一秒，按顺序且不重叠 / Ordered non-overlapping turns of at least one second')
        rows.append((a, b))
        previous = stop
    return rows


def longest_gap(mask):
    indices = np.flatnonzero(np.r_[True, mask, True])
    return int(np.diff(indices).max()-1)


def visible_endpoints(visibility):
    """One visible leg cannot stand in for a hidden leg in a midpoint."""
    endpoints = visibility[:, [1, 2, 7, 8, 11, 12]]
    return (np.isfinite(endpoints).all(1) & (endpoints.min(1) > .35) &
            (visibility[:, 7:9].mean(1) > .4) & (visibility[:, 11:13].mean(1) > .38))


def visible_lean(data, visibility):
    return (data[:, 37] > 0) & np.isfinite(data[:, 31]) & visible_endpoints(visibility)


def crossings(lean, valid):
    """Require movement on both sides of zero. Keep an unseen switch as a
    divider, never as a trusted boundary for either of its neighbours."""
    strong = np.flatnonzero(valid & (np.abs(lean) >= 2))
    if not len(strong):
        return []
    splits: np.ndarray = np.flatnonzero(np.diff(np.signbit(lean[strong])))+1
    runs: list[tuple[int, int]] = []
    for group in np.split(strong, splits):
        if len(group) < 4:
            continue
        left, right = int(group[0]), int(group[-1])
        if runs and np.signbit(lean[runs[-1][1]]) == np.signbit(lean[left]):
            left = runs.pop()[0]
        runs.append((left, right))
    # A barely tilted clip edge can cross the assumed vertical even when
    # no previous reversal was recorded. Keep the divider for inspection
    # but require four observed samples above the tilt test on each side.
    support = [np.sum(valid[a:b+1] & (np.abs(lean[a:b+1]) >= 4)) >= 4
               for a,b in runs]
    boundaries = []
    for k, ((_, lo), (hi, _)) in enumerate(zip(runs, runs[1:])):
        supported = bool(support[k] and support[k+1])
        section = valid[lo:hi+1]
        # Select the observed zero crossing closest to the middle of a
        # transition. A missing span has a location but no estimated reading.
        ids: np.ndarray = np.flatnonzero(section)+lo
        flips = np.flatnonzero(np.diff(np.signbit(lean[ids])))
        k = int(flips[len(flips)//2])
        i, j = int(ids[k]), int(ids[k+1])
        point = i if abs(lean[i]) < abs(lean[j]) else j
        if j-i > 4:
            point = (i+j+1)//2
        reliable = supported and hi-lo <= 30 and longest_gap(section) < 4
        boundaries.append((point, reliable))
    return boundaries


def phases(a, b, peak):
    """Estimated windows shared by the replay, overlays and paired metrics."""
    return [a, a+round((peak-a)*.34), a+round((peak-a)*.73),
            peak+round((b-peak)*.32), peak+round((b-peak)*.72), b]


def inspect_range(lean, raw, valid, a, b, initial):
    mask = valid[a:b]
    gaps = (np.flatnonzero(np.diff(np.r_[0, ~mask, 0])).reshape(-1, 2)+a).tolist()
    gap = max((y-x for x, y in gaps), default=0)
    coverage = mask.mean()
    peak = a+int(np.argmax(np.where(mask, abs(lean[a:b]), -1)))
    sign = 1 if lean[peak] > 0 else -1
    manual = initial == 'manual'
    support = np.sum(mask & (sign*raw[a:b] >= (4 if manual else 8)))
    angle = float(abs(lean[peak]))
    state = initial
    if not mask.any() or angle < (6 if manual else 12) or support < 10:
        state = 'shallow'
    elif initial != 'partial':
        if b-a < 30:
            state = 'short'
        elif coverage < .8 or gap > min(15, (b-a)*.15):
            state = 'missing'
        elif min(peak-a, b-peak) < 6 or np.mean(sign*lean[a:b][mask] > 0) < .88:
            state = 'mixed'
        elif any(y-x >= 4 and (x == a or y == b or
                 min(sign*lean[x-1], sign*lean[y]) < 4) for x, y in gaps):
            state = 'uncertain'
        elif initial != 'uncertain' and (gap >= 4 or coverage < .9):
            state = 'candidate'
    return dict(a=a, b=b, p=peak, side=sign, angle=round(angle, 1),
                full=state in ('ok', 'manual'), state=state, gap=gap,
                coverage=int(mask.sum())*100//len(mask), gaps=gaps,
                edges=phases(a, b, peak) if state in ('ok', 'manual', 'candidate') else None)


def segments(data, custom='', visible=None):
    valid = (data[:, 37] > 0) & np.isfinite(data[:, 31])
    if visible is not None:
        valid &= visible
    edits = bounds(custom)
    if edits and edits[-1][1] > len(data):
        raise ValueError('结束时间超出视频 / End time exceeds clip duration')
    if not len(data):
        return [], []
    raw = np.where(valid, data[:, 31], 0.)
    weights = gaussian_filter1d(valid.astype(float), 2)
    lean = gaussian_filter1d(raw, 2)/np.maximum(weights, 1e-6)
    if edits:
        intervals = [(a, b, 'manual') for a, b in edits]
    else:
        observed=np.flatnonzero(valid)
        if not len(observed):
            return [], []
        # A clipped track can end well before the video. Do not turn
        # the unmeasured tail into a many-second partial turn.
        start,end=int(observed[0]),int(observed[-1]+1)
        limits = [(start, False), *crossings(lean, valid), (end, False)]
        intervals = [(a, b, 'partial' if a == start or b == end else
                      'ok' if left and right else 'uncertain')
                     for (a, left), (b, right) in zip(limits, limits[1:]) if b > a]
    turns: list[dict] = []
    audit: list[dict] = []
    for a, b, initial in intervals:
        t = inspect_range(lean, raw, valid, a, b, initial)
        if t['state'] != 'shallow':
            t['number'] = len(turns)+1
            turns.append(t)
        if initial != 'partial':
            audit.append(dict(start=a, end=b, state=t['state'],
                              number=t['number'] if t['edges'] else None,
                              coverage=t['coverage'], gap=t['gap']))
    return turns, audit


def candidates(data, custom='', visible=None):
    turns, audit = segments(data, custom, visible)
    return [(t['edges'], t['p'], t['side']) for t in turns if t['edges']], audit


def timing_ranges(data, visible, turns, manual=False):
    """Stress test the assumed vertical, not the true 3D ski angle.

    Pin the original peak to an overlapping same-side arc. If a reversal
    disappears at any offset the recording cannot support a change claim.
    """
    attempts = []
    if not manual and any(t['edges'] for t in turns):
        shifted = data.astype(float, copy=True)
        for degrees in (-3, -2, -1, 1, 2, 3):
            shifted[:,31] = data[:,31]+degrees
            trials, _ = segments(shifted, visible=visible)
            attempts.append([t for t in trials if t['edges']])
    for t in turns:
        t['span'] = None
        if not t['edges']:
            continue
        length = t['b']-t['a']
        if manual:
            # Manually supplied endpoints are independent of lean zeroes.
            t['span'] = [length, length]
            continue
        durations = [length]
        for rows in attempts:
            other = next((r for r in rows if r['a']<=t['p']<r['b'] and r['side']==t['side']), None)
            if not other:
                break
            overlap = min(t['b'],other['b']) - max(t['a'],other['a'])
            union = max(t['b'],other['b']) - min(t['a'],other['a'])
            if overlap*2 < union:
                break
            durations.append(other['b']-other['a'])
        else:
            t['span'] = [min(durations),max(durations)]
