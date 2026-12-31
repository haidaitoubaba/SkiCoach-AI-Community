"""Build a standalone, local turn comparison from an archived 30 fps run."""
import argparse
import base64
import json
import re
from pathlib import Path

import cv2
import numpy as np

import experience

ENGINE = Path(__file__).resolve().parent
SIZE = 448


def turns(review):
    result = []
    for i, t in enumerate(review['turns']):
        end = (review['turns'][i+1]['starts'][0]
               if i+1 < len(review['turns']) else review['n'])
        edges = t['starts'] + [end]
        if not t['complete'] or len(edges) != 6:
            continue
        if (not 0 <= edges[0] <= t['peak'] < end <= review['n']
                or min(np.diff(edges)) <= 0 or t['side'] not in (-1, 1)):
            raise ValueError(f'Invalid boundaries in turn {i+1}')
        result.append(dict(number=i+1, edges=edges, side=t['side'], peak=t['peak'],
                           pole=t['pole'], notes=t['notes'], fixes=t.get('fixes')))
    return result


def summary(items):
    groups: list[dict | None] = []
    for side in (1, -1):
        spans = [np.diff(t['edges']) for t in items if t['side'] == side]
        if not spans:
            groups.append(None)
            continue
        durations = np.array(spans)/30
        full = durations.sum(axis=1)
        groups.append(dict(n=len(full), mean=float(full.mean()),
                           phase=durations.mean(axis=0).tolist(),
                           cv=float(full.std()/full.mean()*100) if len(full)>1 else None))
    gap = None
    if all(g and g['n'] >= 2 for g in groups):
        a, b = [g['mean'] for g in groups if g is not None]
        gap = abs(a-b)/min(a,b)*100
    return dict(groups=groups, gap=gap)


def ski_axes(anchors):
    out = {}
    for i, a in enumerate(anchors):
        if len(a) != 5:
            continue
        out[a[0]] = a[1:]
        if i+1 < len(anchors) and len(anchors[i+1]) == 5:
            b = anchors[i+1]
            for j in range(a[0]+1,b[0]):
                u = (j-a[0])/(b[0]-a[0])
                out[j] = [x+(y-x)*u for x,y in zip(a[1:], b[1:])]
    return out


def measure(d, side, joint, axis):
    # Mirror signed projections into a common inward-positive convention.
    if not d[37]:
        return [None]*11
    inner, outer = (1,0) if side == 1 else (0,1)
    stable = abs(d[32]) < 45 and abs(d[7]-d[5]) > 15
    wrist = d[14+2*inner] - d[14+2*outer]
    values = [side*d[29], side*d[30], side*(d[30]-d[29]),
              side*d[32] if stable else None, wrist/168*100 if stable else None,
              abs(d[25]-d[27])/168*100,
              side*np.degrees(np.arctan2(axis[3]-axis[1], axis[2]-axis[0])) if axis else None]
    values.extend([d[j+k] if joint else None for j in (33,35) for k in (inner,outer)])
    return [None if v is None or not np.isfinite(v) else round(float(v),2) for v in values]


def load_run(root, tag, include_partial=False):
    if not re.fullmatch(r'\d{4}-\d{2}-\d{2}(-[A-Za-z0-9_-]+)?',tag):
        raise ValueError('Invalid run ID')
    folder = root/'04_Progress_History'/tag
    r = json.loads((folder/'review.json').read_text())
    data = np.load(folder/'data.npy', allow_pickle=False)
    video_path = root/'02_Video_Analysis'/tag/'Ski-Review.mp4'
    items = turns(r)
    if not items or r['id'] != tag or data.shape != (r['n'],38) or r['fps'] != 30:
        raise ValueError('Expected a reviewed 30 fps archive with complete five-phase turns')
    extra = []
    if include_partial:
        if r['turns'][0]['starts'][0] != 0:
            raise ValueError('The pose comparison requires the complete clip')
        included = {t['number'] for t in items}
        for j, t in enumerate(r['turns']):
            if j+1 not in included:
                end = r['turns'][j+1]['starts'][0] if j+1 < len(r['turns']) else r['n']
                extra.append(dict(number=j+1, edges=t['starts']+[end], side=t['side']))
    return extract(video_path,r,data,items,extra)


def extract(video_path,r,data,items,extra):
    tag=r['id']
    axes = ski_axes(r['axes'])
    video = cv2.VideoCapture(str(video_path))
    try:
        props = [video.get(k) for k in (3,4,5,7)]
        if not video.isOpened() or not np.allclose(props,[r['width'],r['height'],30,r['n']]):
            raise ValueError('Video size, frame rate or count differs from review')
        by_frame = {i:t for t in items+extra for i in range(t['edges'][0],t['edges'][-1])}
        for t in items+extra:
            t.update(frames=[], poses=[], metrics=[], axes=[])
        for i, d in enumerate(data):
            if not video.grab():
                raise ValueError(f'Missing frame {i}')
            if i not in by_frame:
                continue
            ok, image = video.retrieve()
            if not ok or d[2] <= 0:
                raise ValueError(f'Unusable frame {i}')
            t = by_frame[i]
            z = SIZE/(1.8*d[2])
            mat = np.float32([[z,0,SIZE/2-z*d[0]],[0,z,SIZE/2-z*d[1]]])
            patch = cv2.warpAffine(image,mat,(SIZE,SIZE),borderMode=cv2.BORDER_REPLICATE)
            ok, buf = cv2.imencode('.webp',patch,[cv2.IMWRITE_WEBP_QUALITY,83])
            if not ok:
                raise ValueError('WebP encoding failed')
            t['frames'].append(base64.b64encode(buf).decode())
            t['poses'].append(d[3:29].tolist() if d[37] else None)
            t['axes'].append(axes.get(i) if d[37] else None)
            joint = any(a<=i<b for a,b in r['joint'])
            t['metrics'].append(measure(d,t['side'],joint,axes.get(i)))
    finally:
        video.release()
    return dict(id=tag, focus=r["focus"], task=r['task'], view=r['view'], goals=r['goals'], turns=items,
                count=len(r['turns']), stats=summary(items), extra=extra)


def render(runs, output):
    if not runs or not runs[0]['turns'] or sum(len(r['turns']) for r in runs) < 2:
        raise ValueError('Two complete turns or a reference run are required')
    payload = json.dumps(runs, ensure_ascii=False, allow_nan=False, separators=(',',':'))
    page = experience.assemble(experience.load('cycles'),'compare' if runs[0].get('reference') else 'replay')
    page = page.replace('<!--comparison-style-->',experience.load('comparison_style'))
    if runs[0].get('audit'):
        page = page.replace('<!--pose-panel-->',(ENGINE/'pose.tpl').read_text())
    page = page.replace('<!--trajectory-panel-->', (ENGINE/'trajectory.tpl').read_text().replace('<!--coach-->', (ENGINE/'coach.tpl').read_text()) if runs[0].get('route') else '')
    with output.open('x',encoding='utf-8') as f:
        f.write(page.replace('@@runs@@',payload.replace('<',r'\u003c')))
    print(output.resolve())


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('id')
    parser.add_argument('--root', type=Path, default=ENGINE.parent)
    parser.add_argument('--reference',help='Optional second archived ID for manual comparison')
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    run = load_run(args.root,args.id)
    runs = [run]
    if args.reference and args.reference != args.id:
        runs.append(load_run(args.root,args.reference))
    if len(run['turns']) < 2 and len(runs)==1:
        parser.error('Two complete turns or a reference run are required')
    render(runs,args.output or args.root/f'Turn-Cycles-{args.id}.html')
