"""Portable replay data. An archive contains JSON and silent videos, never code.

Check the log against its actual selected measurements before offering a
restore. No file from the archive becomes a page served on the app's origin.
"""
import base64
import hashlib
import json
import math
from pathlib import Path
import zipfile

from report_index import DATA
from season_store import require, timed_turns, validate_day, valid_chain
from turn_windows import phases

SCHEMA='ski-replays-1'
MOVIE=b'src="data:video/mp4;base64,'
MAX_PACK=64*1024**3
MAX_MOVIE=512*1024**2
MAX_INFO=48*1024**2
MAX_LIST=16*1024**2
TIMED={'ok','manual','candidate'}
UNTIMED={'short','missing','mixed','uncertain','partial'}


def encoded(obj):
    return json.dumps(obj,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()


def checksum(value):
    return hashlib.sha256(value).hexdigest()


def number(v):
    return type(v) in (float,int) and abs(v)<=1000000 and math.isfinite(v)


def whole(values):
    return all(type(v) is int and abs(v)<=10000000 for v in values)


def row(r,cols):
    return isinstance(r,list) and len(r)==cols


def validate_turns(info,day):
    turns=info['turns']
    frames=info['frames']
    require(isinstance(turns,list) and len(turns)<=5000)
    previous=0
    for index,t in enumerate(turns,1):
        require(isinstance(t,dict) and set(t)=={
            'number','a','b','p','gap','gaps','coverage','state','angle','side','edges','full','span'})
        require(whole(t[k] for k in ('number','a','b','p','gap','coverage','side')))
        a,b,p=t['a'],t['b'],t['p']
        state=t['state']
        require(previous<=a<=p<b<=len(frames) and t['number']==index and
                number(t['angle']) and t['side'] in (-1,1) and state in TIMED|UNTIMED)
        require(t['full'] is (state in {'ok','manual'}))
        require(t['edges']==(phases(a,b,p) if state in TIMED else None))
        span=t['span']
        require(span is None or (row(span,2) and whole(span) and 30<=span[0]<=b-a<=span[1]<=len(frames)))
        gaps: list[list[int]]=[]
        for i in range(a,b):
            if frames[i][3] is not None:
                continue
            if gaps and gaps[-1][1]==i:
                gaps[-1][1]=i+1
            else:
                gaps.append([i,i+1])
        missing=[y-x for x,y in gaps]
        require(t['gaps']==gaps and t['gap']==max(missing,default=0) and
                t['coverage']==(b-a-sum(missing))*100//(b-a))
        if state in TIMED:
            require(a+6<=p<=b-6 and frames[p][3] is not None)
            if 'focus' in info:
                require(info['focus']['start']<=a and b<=info['focus']['end'])
        previous=b
    # A portable log is a selection of the report, not a second measurement.
    chosen={r['num'] for r in day['turns']}
    require([r for r in timed_turns(info) if r['num'] in chosen]==day['turns'])


def validate_replay(info,day):
    validate_day(day)
    require(isinstance(info,dict) and set(info)-{'focus','sourceRange','framing','holds'}=={
        'frames','valid','width','height','turns','readings','previews','clip','method','signature'})
    require(all(info.get(k)==day.get(k) for k in ('clip','method','signature','framing')))
    n=day['frames']
    require(whole([info['width'],info['height'],info['valid']]) and
            0<info['width']<=32768 and 0<info['height']<=32768)
    if 'sourceRange' in info:
        v=info['sourceRange']
        require(row(v,2) and whole(v) and v[0]>=0 and v[1]-v[0]==n)
    if 'focus' in info:
        x=info['focus']
        require(isinstance(x,dict) and set(x)=={'start','end','a','b','reason','selected'})
        require(x['reason'] in ('jump','gap','cut','crossing') and type(x['selected']) is bool)
        require(whole(x[k] for k in ('start','end','a','b')) and
                0<=x['start']<x['end']<=n and 0<=x['a']<=x['b']<=n)
    require(row(info['frames'],n) and row(info['readings'],n))
    seen=0
    for f,m in zip(info['frames'],info['readings']):
        require(row(f,5) and whole(f[:3]))
        if f[3] is None:
            require(f[4] is None and m is None)
            continue
        seen+=1
        require(row(f[3],5) and number(f[3][0]) and all(v is None or number(v) for v in f[3]))
        require(row(f[4],13) and all(p is None or (row(p,2) and whole(p)) for p in f[4]))
        require(m is None or (row(m,6) and all(v is None or number(v) for v in m)))
    require(seen==info['valid'])
    holds=info.get('holds',[])
    require(isinstance(holds,list) and len(holds)<=n)
    previous=0
    for pair in holds:
        require(row(pair,2) and whole(pair))
        a,b=pair
        require(previous<=a<b<=n)
        require(all(info['frames'][i][3] is None for i in range(a,b)))
        previous=b
    validate_turns(info,day)
    shots=info['previews']
    require(isinstance(shots,dict))
    legal={str(t['number']):t for t in info['turns'] if t['edges']}
    for key,s in shots.items():
        require(key in legal and isinstance(s,dict) and set(s)=={'frame','image'})
        t=legal[key]
        require(whole([s['frame']]) and t['a']<=s['frame']<t['b'] and abs(s['frame']-t['p'])<=6)
        require(isinstance(s['image'],str) and len(s['image'])<=512*1024)
        raw=base64.b64decode(s['image'],validate=True)
        require(raw.startswith(b'\xff\xd8') and raw.endswith(b'\xff\xd9'))


def unpack_report(content,day):
    start=content.index(DATA)+len(DATA)
    info=json.loads(content[start:content.index(b'</script>',start)])
    require(isinstance(info,dict))
    info.pop('drills',None)
    validate_replay(info,day)
    i=content.index(MOVIE)+len(MOVIE)
    movie=base64.b64decode(content[i:content.index(b'"',i)],validate=True)
    require(movie[4:8]==b'ftyp')
    return encoded(info),movie


def pack(store,path,revision,notify=None):
    listing=store.listing()
    if revision!=listing['revision']:
        raise FileExistsError('Reload the season before exporting')
    require(not listing['unreadable'] and 0<len(listing['days'])<=366)
    runs=[]
    with zipfile.ZipFile(path,'x',compression=zipfile.ZIP_STORED) as output:
        for i,day in enumerate(listing['days'],1):
            if notify:notify(i,len(listing['days']))
            key=day['clip']
            meta,video=unpack_report(store.replay(key),day)
            require(len(meta)<=MAX_INFO and len(video)<=MAX_MOVIE)
            output.writestr(key+'.mp4',video)
            output.writestr(key+'.json',meta)
            # Each checksum binds a particular log to the corresponding replay.
            runs.append(dict(day=day,log=checksum(encoded(day)),measurements=checksum(meta),video=checksum(video)))
            del meta,video
        manifest=encoded(dict(schema=SCHEMA,runs=runs))
        require(len(manifest)<=MAX_LIST)
        output.writestr('season.json',manifest)
    require(path.stat().st_size<=MAX_PACK)
    if store.listing()['revision']!=revision:
        raise FileExistsError('Season changed during export')
    return listing['days']


def read_file(archive,name,limit):
    item=archive.getinfo(name)
    require(item.compress_type==zipfile.ZIP_STORED and 0<item.file_size<=limit and
            item.compress_size==item.file_size and not item.flag_bits&1)
    value=archive.read(item)
    require(len(value)==item.file_size)
    return value


def manifest(archive):
    names=archive.namelist()
    require(3<=len(names)<=733 and len(names)==len(set(names)))
    listing=json.loads(read_file(archive,'season.json',MAX_LIST))
    require(isinstance(listing,dict) and set(listing)=={'schema','runs'} and listing['schema']==SCHEMA)
    runs=listing['runs']
    require(isinstance(runs,list) and 0<len(runs)<=366)
    expected={'season.json'}
    records={}
    for r in runs:
        require(isinstance(r,dict) and set(r)=={'day','log','measurements','video'})
        day=r['day']
        validate_day(day)
        key=day['clip']
        require(checksum(encoded(day))==r['log'] and key not in records)
        records[key]=day
        expected.update((key+'.json',key+'.mp4'))
    require(set(names)==expected and all(valid_chain(d,records) for d in records.values()))
    return runs


def replay(archive,entry):
    """Read only known data members into memory, one replay at a time."""
    from quick import replay_html
    day=entry['day']
    key=day['clip']
    raw=read_file(archive,key+'.json',MAX_INFO)
    require(checksum(raw)==entry['measurements'])
    info=json.loads(raw)
    validate_replay(info,day)
    movie=read_file(archive,key+'.mp4',MAX_MOVIE)
    require(movie[4:8]==b'ftyp' and checksum(movie)==entry['video'])
    info['drills']=json.loads((Path(__file__).with_name('drills.json')).read_text())
    return replay_html(info,movie)
