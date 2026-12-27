"""Attach reviewed coaching and optional frame-aligned motion to a comparison."""
from math import isfinite


def attach_edges(person, demo, review, observations, route=None):
    """Keep only relative ankle coordinates for the approved comparison clips."""
    turns = person['turns']
    if not person.get('support') or not turns or len(turns) != len(observations):
        raise ValueError('Expected one reviewed entry and shaping note per supported turn')
    focus = next(t for t in turns if t['number'] == person['support']['turn'])
    if not focus['edges'][0] <= review['frame'] < focus['edges'][-1]:
        raise ValueError('Review frame outside selected turn')
    for t in turns + demo['turns']:
        a, b = t['edges'][0], t['edges'][-1]
        if not t.get('front') or not a <= t['front'][0] < t['front'][1] <= b:
            raise ValueError('Check frontal view windows')
        if t['side'] not in (1, -1) or len(t['frames']) != b-a:
            raise ValueError('Check turn side and frame alignment')
    additions = []
    for t, notes in zip(turns, observations):
        if len(notes) != 2 or any(len(pair) != 2 for pair in notes):
            raise ValueError('Expected bilingual notes')
        if not any(q['side'] == t['side'] for q in demo['turns']):
            raise ValueError('Missing matching reference')
        update = dict(edging=notes)
        if route is not None:
            item = next((q for q in route['turns'] if q['number'] == t['number']), None)
            if not item or item['edges'] != t['edges']:
                raise ValueError('Motion and turn boundaries differ')
            v = item['stats']
            xy = route['feet'][t['edges'][0]:t['edges'][-1]]
            if v and len(xy) == len(t['frames']) and xy[0] and 0 <= v['index'] < len(xy):
                x, y = xy[0]
                path = [[round(u[0]-x, 2), round(u[1]-y, 2)]
                        if u and all(map(isfinite, u)) else None for u in xy]
                update['trace'] = dict(xy=path, index=v['index'], window=v['window'])
        additions.append(update)
    for t, addition in zip(turns, additions):
        t.pop('trace', None)
        t.update(addition)
    person['edging'] = review
