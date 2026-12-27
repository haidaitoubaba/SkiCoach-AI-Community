"""Auditable selection of full turns at 30 fps. Missing poses never become readings."""
import numpy as np
from scipy.ndimage import gaussian_filter1d


def bounds(text):
    if not isinstance(text, str) or len(text) > 3000:
        raise ValueError('边界格式错误 / Invalid boundaries')
    rows: list[tuple[int,int]] = []
    for line in text.splitlines():
        if not line.strip():
            continue
        try:
            a,b = [round(30*float(s)) for s in line.replace(',', ' ').split()]
        except (ValueError, OverflowError):
            raise ValueError('每行两个秒数 / Two times in seconds per line') from None
        if a < 0 or b-a < 30 or (rows and a < rows[-1][1]):
            raise ValueError('每弯至少一秒，按顺序且不重叠 / Ordered non-overlapping turns of at least one second')
        rows.append((a,b))
    return rows


def longest_gap(mask):
    indices = np.flatnonzero(np.r_[True, mask, True])
    return int(np.diff(indices).max()-1)


def candidates(data, custom='', visible=None):
    valid=data[:,37].astype(bool)
    if visible is not None:
        valid &= visible
    weights=gaussian_filter1d(valid.astype(float),3)
    lean=gaussian_filter1d(data[:,31]*valid,3)/np.maximum(weights,1e-6)
    boundaries: list[int]=[]
    i: int
    for i in (np.flatnonzero(np.diff(np.signbit(lean)))+1).tolist():
        if weights[i]<.5:
            continue
        if boundaries and i-boundaries[-1]<12:
            if abs(lean[i])<abs(lean[boundaries[-1]]):
                boundaries[-1]=i
        else:
            boundaries.append(i)
    edits=bounds(custom)
    if edits and edits[-1][1]>len(data):
        raise ValueError('结束时间超出视频 / End time exceeds clip duration')
    found, audit=[], []
    number=0
    for a,b in edits or zip(boundaries,boundaries[1:]):
        mask=valid[a:b]
        gap=longest_gap(mask)
        coverage=mask.mean()
        p=a+int(np.argmax(np.where(mask,abs(lean[a:b]),0)))
        sign=1 if lean[p]>0 else -1
        state='manual' if edits else 'ok'
        if b-a<30 or not mask.any() or abs(lean[p])<(6 if edits else 12):
            state='shallow'
        else:
            number+=1
            if coverage<.8 or gap>min(15,(b-a)*.15):
                state='missing'
            elif min(p-a,b-p)<6 or np.mean(sign*lean[a:b][mask]>0)<.88:
                state='mixed'
            elif gap:
                # A dropout is admissible only with visible, same-direction
                # support around it. Do not fill gaps over an unseen reversal.
                for x,y in np.flatnonzero(np.diff(np.r_[0,~mask,0])).reshape(-1,2):
                    if y-x>=4 and (not x or y==len(mask) or
                                   min(sign*lean[a+x-1],sign*lean[a+y])<4):
                        state='uncertain'
                        break
                if state!='uncertain' and (gap>=4 or coverage<.9):
                    state='candidate'
        keep=state in ('manual','ok','candidate')
        audit.append(dict(start=a,end=b,state=state,number=number if keep else None,
                          coverage=int(round(100*coverage)),gap=gap))
        if keep:
            starts=[a,a+round((p-a)*.34),a+round((p-a)*.73),
                    p+round((b-p)*.32),p+round((b-p)*.72)]
            found.append((starts+[b],p,sign))
    return found,audit
