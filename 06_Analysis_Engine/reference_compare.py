"""Local A/B comparison. Never import reference material into a training journal."""
import json

import numpy as np
import automatic_views
from turn_windows import candidates, visible_lean

import cycles
import track


def detect(data):
    windows, audit=candidates(data)
    return [w for w,r in zip(windows,[r for r in audit if r['number']]) if r['state']=='ok']


def observation(t):
    """Compare equal *elapsed* portions, independent of player alignment."""
    m=t['metrics']
    a,b=round(.7*len(m)),round(.8*len(m))
    values=[r[1] for r in m[a:b] if r[1] is not None]
    return dict(late=round(float(np.median(values)),1) if values and len(values)>=.7*(b-a) else None,
                coverage=100*sum(r[1] is not None for r in m)//len(m))


def assemble(video, data, meta, windows):
    if not windows:raise ValueError('No clear complete turns. Use a continuous view with several linked turns.')
    size=len(data)
    # Extract disjoint windows individually, without treating gaps as parts of a turn.
    items: list[dict]=[]
    for number,(edges,peak,side) in enumerate(windows,1):
        if len(edges)!=6 or (items and edges[0]<items[-1]["edges"][-1]) or min(np.diff(edges))<=0 or not 0<=edges[0]<=peak<edges[-1]<=size or side not in (-1,1):
            raise ValueError('Invalid comparison interval')
        items.append(dict(number=number,edges=edges,peak=peak,side=side,pole=None,
                          notes=[['',''] for _ in range(5)],fixes=None))
    r=dict(id='reference',width=meta['width'],height=meta['height'],n=size,fps=30,
           focus=items[0]['peak'],goals=json.loads((track.E/'goals.json').read_text()),
           view=['单机位','Single view'],task=['平行弯对照','Parallel turns'],
           turns=items,axes=[],joint=[])
    return cycles.extract(video,r,data,items,[])


def render(person,demo,out):
    for run in (person,demo):
        for t in run['turns']:t.update(observation(t))
    person['reference']=True
    if 'auditTurns' in person:automatic_views.summaries(person,demo)
    cycles.render([person,demo],out)


def analyze_turns(folder, meta, custom='', route=False):
    data=np.load(folder/'data.npy')
    vis=np.load(folder/'raw.npz')['points'][:,:,2]
    visible=visible_lean(data,vis)
    section=track.focus_info(folder,custom)
    windows,audit=candidates(data,custom,visible)
    if custom.strip() and any(not row['number'] for row in audit):
        bad=', '.join(str(i+1) for i,row in enumerate(audit) if not row['number'])
        raise ValueError('Check interval or missing frames on lines '+bad)
    data[~visible,37]=0
    if not windows:
        raise ValueError('未找到可比的完整弯，请检查边界或换用连续清晰的画面 / No usable complete turn. Check the intervals or choose a clearer clip.')
    run=assemble(folder/'Ski-Review.mp4',data,meta,windows)
    if 'sourceRange' in meta:
        run['sourceRange']=meta['sourceRange']
    # In cycle reports focus is the frame that opens the player.
    if section:
        run['trackedSection']=section['focus']
    run.update(auditTurns=audit,manual=bool(custom.strip()))
    for t,row in zip(run['turns'],[r for r in audit if r['number']]):
        t.update(number=row['number'],candidate=row['state']=='candidate')
        automatic_views.classify(t,data,vis,folder/'poses')
    if route:
        automatic_views.motion(run,data,folder)
    return run


def generate(source,reference,out,session,progress,point,edits=None,reference_point=None,*,windows=(None,None)):
    import source_range
    first=None
    runs=[]
    for k,clip in enumerate([source,reference]):
        try:
            stages=tuple(offset+48*k for offset in (2,6,8,44))
            folder,meta=session.prepare(k,clip,reference_point if k else point,progress,stages,first,window=windows[k])
            first=meta['sha256']
            _,custom=source_range.local(None,edits[k] if edits else '',meta.get('sourceRange'))
            runs.append(analyze_turns(folder,meta,custom,k==0))
        except ValueError as ex:
            raise ValueError(('B: ' if k else 'A: ')+str(ex)) from ex
    progress(96)
    render(runs[0],runs[1],out)
    progress(100)
    return dict(sourceRanges=[run.get('sourceRange') for run in runs],
                ranges=[[[t['edges'][0],t['edges'][-1]] for t in run['turns']] for run in runs])
