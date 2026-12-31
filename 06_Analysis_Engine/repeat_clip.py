"""Flag likely repeat recordings without retaining a video frame in the journal."""
import math


def similar(left, right):
    """Keep in sync with season_rules.tpl. A match is a warning, not proof of identity."""
    if left['clip'] == right['clip']:
        return True
    # Match the shorter recording to the longer one. Use a fixed tie-break for symmetry.
    a,b=sorted((left,right),key=lambda r:(r['frames'],r['clip']))
    u,v=a['signature'],b['signature']
    p,q=a.get('framing'),b.get('framing')
    k,h=len(u),len(v)
    if min(k,h)<20:
        return False
    if not p or not q:
        # Earlier exports carried the lean series only. Never search it for arbitrary offsets.
        if abs(a['frames']-b['frames'])>3 or k!=h:
            return False
        pairs=[(x,y) for x,y in zip(u,v) if x is not None and y is not None]
        n=len(pairs)
        return (n>=max(20,.5*k) and min(sum(abs(x) for x,_ in pairs),sum(abs(y) for _,y in pairs))>=8*n
                and min(sum(abs(x-sign*y) for x,y in pairs) for sign in (-1,1))<=2*n)

    ids=[i for i,x in enumerate(u) if x is not None]
    count=min(len(ids),sum(y is not None for y in v))
    minimum=max(20,math.ceil(.60*count),math.ceil(k*.25))
    if count<minimum:
        return False

    def aligned(step,lag):
        # Coarse lean and horizontal framing must agree with the same mirroring.
        n=close=flipped=0
        sx=sy=xx=yy=xy=sp=sq=pp=qq=pq=0.
        for i in ids:
            loc=min(h-1,max(0,(i+.5)*step+lag-.5))
            j=int(loc)
            frac=loc-j
            x,t=u[i],p[i]
            if frac>1e-7 and v[j] is not None and v[j+1] is not None:
                y=v[j]+frac*(v[j+1]-v[j])
                z=q[j]+frac*(q[j+1]-q[j])
            else:
                j+=int(frac>=.5)
                if v[j] is None:
                    continue
                y,z=v[j],q[j]
            n+=1
            sx+=x; sy+=y; xx+=x*x; yy+=y*y; xy+=x*y
            sp+=t; sq+=z; pp+=t*t; qq+=z*z; pq+=t*z
            close+=int(abs(t-z)<=1)
            flipped+=int(abs(t+z)<=1)
            if n in (8,18):
                error=(xx+yy)*n-sx*sx-sy*sy-2*abs(xy*n-sx*sy)
                if error>k*n*3.5**2:
                    return False
        if n<minimum:
            return False
        xvar,yvar,cross=xx*n-sx*sx,yy*n-sy*sy,xy*n-sx*sy
        sign=1 if cross>=0 else -1
        # Ignore a constant roll, never a change in the sequence of turns.
        if (min(xvar,yvar)<36*n*n or cross*cross<.935*xvar*yvar or
                abs(sx-sign*sy)>8*n or xvar+yvar-2*abs(cross)>3.5**2*n*n):
            return False
        # Small crops change horizontal scale. Bound the scale correction.
        pv,qv=max(0,pp*n-sp*sp),max(0,qq*n-sq*sq)
        diff=abs(math.sqrt(pv)-math.sqrt(qv))
        error=pv+qv-2*sign*(pq*n-sp*sq)-min(diff,.22*math.sqrt(min(pv,qv)))**2
        return abs(sp-sign*sq)<=13*n and (error<=1.5**2*n*n or (close if sign==1 else flipped)>=.85*n)

    if aligned(h/k,0):
        return True
    # Also test clips cut at the start, end or both. Bound work for long logs.
    extra=h*(1-a['frames']/b['frames'])
    if extra<.5 or extra>.40*h:
        return False
    steps=math.ceil(3*extra)
    return any(aligned((h-extra)/k,extra*j/steps) for j in range(steps+1))
