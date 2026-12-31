"""Optional excerpts. Editor positions are always on the original 30 Hz clock."""
from itertools import groupby
from pathlib import Path
import tempfile

import analysis_control
from turn_windows import bounds


def validate(window):
    if window is None:
        return None
    if isinstance(window,(list,tuple)) and len(window)==2 and all(type(v) is int for v in window):
        start,end=window
        if 0<=start<=end-30 and end<=30*86400:
            return start,end
    raise ValueError('Invalid excerpt. Choose at least one second of video.')


def pair(ranges,has_demo):
    if not isinstance(ranges,(list,tuple)) or len(ranges)!=2:
        raise ValueError('Invalid excerpt pair')
    first,second=map(validate,ranges)
    if second and not has_demo:
        raise ValueError('Unexpected demo excerpt')
    return first,second


def local(point,edits,window):
    """Make coordinates relative exactly once. Stop frames are exclusive."""
    if not window:
        return point,edits
    start,end=window
    if point is not None:
        time,x,y=point
        if not start/30<=time<end/30:
            raise ValueError('Skier outside excerpt')
        point=[time-start/30,x,y]
    translated=[]
    for a,b in bounds(edits):
        if not start<=a<b<=end:
            raise ValueError('Marked turn outside excerpt')
        # Two decimals round-trip every 30 Hz index without cumulative drift.
        translated.append(f'{(a-start)/30:.2f} {(b-start)/30:.2f}')
    return point,'\n'.join(translated)


def selection(point,requested,actual):
    """The paused preview can display the first picture before its timestamp."""
    if point is None or not actual:
        return point
    start=requested[0] if requested else 0
    if start/30<=point[0]<actual[0]/30:
        return [0.,point[1],point[2]]
    return local(point,'',actual)[0]


def original(ranges,windows):
    """The launcher reuses these marks on the original recording."""
    result=[]
    for turns,window in zip(ranges,windows,strict=True):
        offset=window[0] if window else 0
        result.append([[a+offset,b+offset] for a,b in turns])
    return result


def transcode(ff,source,work,window,diagnostics):
    """Preserve the phone's picture timestamps without inventing leading frames."""
    # The preview uses display pixels. A forced 1:1 tag alone stretches
    # anamorphic footage and changes the apparent lean.
    scale=("scale=w='min(1920,iw*if(gt(sar,0),sar,1))':h='min(1920,ih)':"
           "force_original_aspect_ratio=decrease:force_divisible_by=2:reset_sar=1")
    output=['-c:v','libx264','-crf','18','-preset','veryfast','-pix_fmt','yuv420p',
            '-g','15','-movflags','+faststart',str(work/'Ski-Review.mp4')]
    if diagnostics:
        # The separate manual workflow retains its own audio and review clock.
        analysis_control.media([ff,'-v','error','-i',str(source),'-map','0:v:0',
            '-map','0:a:0?','-vf','fps=30,'+scale,'-c:a','aac',*output],check=True)
        return 0,None,[]
    # Normalize before cutting, so VFR footage keeps the full run's grid.
    # Track the first *displayed* picture in the same pass. The first
    # compressed packet can be out of order or carry a negative timestamp.
    cut=f'trim=start_pts={window[0]}:end_pts={window[1]}' if window else 'trim=start_pts=0'
    filters=f'fps=30,{cut},setpts=PTS-STARTPTS,{scale}'
    with tempfile.TemporaryDirectory(dir=work) as tmp:
        stamp=Path(tmp)/'pictures.txt'
        analysis_control.media([ff,'-v','error','-copyts','-i',str(source),
            '-map','0:v:0','-an','-vf',filters,'-stats_enc_pre:v',str(stamp),
            '-stats_enc_pre_fmt:v','{ni} {ptsi} {tbi}',*output],check=True)
        with stamp.open() as times:
            return picture_clock(times,window)


def picture_clock(times,window):
    """Read source picture IDs and presentation times from the 30 Hz output."""
    lower=window[0] if window else 0
    first=None
    count=0
    holds=[]
    for row,group in groupby(times):
        # Each output frame keeps its decoded input ID. Equal neighbouring
        # rows mean one picture was held, regardless of how still a skier is.
        index,timestamp,base=row.split()
        num,den=map(int,base.split('/'))
        if int(index)<0 or num<=0 or den<=0:
            raise ValueError('Cannot identify the recording clock')
        # Same nearest-tick convention as the fps filter at nonnegative PTS.
        original=(int(timestamp)*num*60+den)//(2*den)
        if first is None:
            first=max(lower,original)
            if first>86400*30:
                raise ValueError('Unsupported recording clock')
        end=count+sum(1 for _ in group)
        # Normal 15/24 fps resampling is expected. At four or more repeated
        # ticks, keep only the observation, even if the cut starts mid-hold.
        repeat=max(count,original+1-first)
        if first+end-original>4 and repeat<end:
            holds.append([repeat,end])
        count=end
    if first is None:
        raise ValueError('Excerpt is outside the available video.' if window else 'No frames')
    return first,count,holds
