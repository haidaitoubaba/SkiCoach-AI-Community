"""Local, opt-in training log for single reports. Only the server supplies measurements."""
from contextlib import contextmanager
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import tempfile
import threading

from track import digest
from repeat_clip import similar

REPORT = re.compile(r'SkiCoach-[0-9]{8}-[0-9]{6}-[a-f0-9]{6}\.html')
KEY = re.compile(r'[a-f0-9]{32}')
EXERCISES=('balance','change','simplify','repeat','retain','natural',
           'handReach','handShort','handRepeat','handChange','handNatural')
DRILLS=EXERCISES+('reshoot','level','match','checkRhythm','handCheck','handFilm','handInspect')
SETUP=('date','task','pitch','snow','view','method')
CHOICES = {
    'task': ('medium','long','short'),
    'pitch': ('gentle','moderate','steep'),
    'snow': ('groomed','firm','soft','mixed'),
    'view': ('toward','away','side','tracking'),
    'practice': ('new','tried','skipped','hard'),
}


def require(condition):
    if not condition:
        raise ValueError('Invalid season record')


def validate_conditions(fields):
    require(isinstance(fields['date'], str))
    date = datetime.date.fromisoformat(fields['date'])
    require(date.isoformat() == fields['date'] and 1900 <= date.year and date <= datetime.date.today())
    require(all(fields[k] in values or (fields.get('replayOnly') is True and
                k!='practice' and fields[k]=='unknown') for k,values in CHOICES.items()))


def validate_day(day):
    require(isinstance(day,dict) and set(day)-{'framing','replayOnly','drill','retestOf','hands','feedbackFor'}=={'clip','frames','method','signature','turns','date',*CHOICES})
    validate_conditions(day)
    require('replayOnly' not in day or day['replayOnly'] is True)
    require(isinstance(day['clip'],str) and KEY.fullmatch(day['clip']))
    require(day['method'] in ('manual','auto'))
    if 'drill' in day:
        require(not day.get('replayOnly') and day['drill'] in DRILLS)
    if 'feedbackFor' in day:
        binding=day['feedbackFor']
        require(not day.get('replayOnly') and day['practice']!='new')
        require(isinstance(binding,list) and len(binding)==2)
        source,exercise=binding
        require(isinstance(source,str) and KEY.fullmatch(source) and source!=day['clip'])
        require(exercise in EXERCISES and day.get('retestOf',source)==source)
    if 'retestOf' in day:
        ref=day['retestOf']
        require(not day.get('replayOnly') and isinstance(ref,str) and KEY.fullmatch(ref) and ref!=day['clip'])
    require(type(day['frames']) is int and 30 <= day['frames'] <= 2592000)
    sig = day['signature']
    require(isinstance(sig,list) and len(sig)<=120 and
            all(x is None or (type(x) is int and -180<=x<=180) for x in sig))
    if 'framing' in day:
        framing=day['framing']
        require(isinstance(framing,list) and len(framing)==len(sig) and all(
            (x is None and y is None) or (x is not None and type(y) is int and -50<=y<=50)
            for x,y in zip(sig,framing)))
    turns = day['turns']
    require(isinstance(turns,list) and len(turns)<=500 and (len(turns)>0 or day.get('replayOnly') is True))
    last, number = 0, 0
    for t in turns:
        require(isinstance(t,dict) and set(t)=={'num','a','b','p','side','gap','coverage','reviewed','span'})
        require(all(type(v) is int for k,v in t.items() if k not in ('reviewed','span')))
        length = t['b']-t['a']
        require(number<t['num']<=day['frames'] and length>=30 and last<=t['a'] and t['b']<=day['frames'])
        require(t['a']+6<=t['p']<=t['b']-6 and t['side'] in (-1,1))
        require(0<=t['gap']<=min(15,.15*length) and 80<=t['coverage']<=100)
        span=t['span']
        require(span is None or (isinstance(span,list) and len(span)==2 and
                all(type(v) is int for v in span) and 30<=span[0]<=length<=span[1]<=day['frames']))
        require(t['coverage']<=int(100*(length-t['gap'])/length+.5) and (t['gap'] or t['coverage']==100))
        require(type(t['reviewed']) is bool and (t['reviewed'] or (t['gap']<4 and t['coverage']>=90)))
        number,last=t['num'],t['b']
    if 'hands' in day:
        # A self-report belongs to the peak frame of a selected turn.
        # The UI cannot submit new coordinates, timestamps or a score.
        marks=day['hands']
        require(not day.get('replayOnly') and isinstance(marks,list) and 0<len(marks)<=len(turns))
        numbers={t['num'] for t in turns}
        last=0
        for item in marks:
            require(isinstance(item,list) and len(item)==2)
            num,value=item
            require(type(num) is int and num in numbers and num>last and value in ('apart','near','unclear'))
            last=num
    require(not day.get('drill','').startswith('hand') or 'hands' in day)


def supported(day):
    turns=day['turns']
    return (not day.get('replayOnly') and all(t['span'] for t in turns)
            and all(sum(t['side']==sign for t in turns)>=2 for sign in (-1,1)))


def valid_chain(day,records):
    """No chronological assumptions from filenames, folder order or upload time."""
    seen={day['clip']}
    while 'retestOf' in day:
        ref=day['retestOf']
        if ref in seen or ref not in records:
            return False
        prior=records[ref]
        if not supported(day) or not supported(prior) or any(day[k]!=prior[k] for k in SETUP):
            return False
        seen.add(ref)
        day=prior
    return True


def timed_turns(data):
    return [dict(num=t['number'],a=t['a'],b=t['b'],p=t['p'],side=t['side'],
                 gap=t['gap'],coverage=t['coverage'],span=t['span'],reviewed=t['state']=='candidate')
            for t in data['turns'] if t['state'] in ('ok','manual','candidate')]


class SeasonStore:
    def __init__(self,folder: Path,reports: Path):
        self.folder=folder
        self.reports=reports
        self.active: dict[str,dict]={}
        self._sections: dict[tuple[str,str],dict|None]={}
        self.lock=threading.Lock()

    def register(self,name,data,*,verified=None):
        """Keep only small in-memory references. Do not persist unconfirmed sessions."""
        require(REPORT.fullmatch(name) and not data.get('synthetic'))
        require(KEY.fullmatch(data['clip']))
        report=self.reports/name
        require(report.is_file() and not report.is_symlink())
        info=dict(name=name,sha256=verified or digest(report),clip=data['clip'],frames=len(data['frames']),
                  method=data['method'],signature=data['signature'],turns=timed_turns(data))
        if 'framing' in data:
            info['framing']=data['framing']
        with self.lock:
            self.active[name]=info
        return info["sha256"]

    def _read(self,key):
        require(KEY.fullmatch(key))
        path=self.folder/(key+'.json')
        require(not path.is_symlink() and path.stat().st_size<=131072)
        row=json.loads(path.read_text(encoding='utf8'))
        require(isinstance(row,dict) and set(row)=={'name','sha256','day'})
        require(isinstance(row['name'],str) and REPORT.fullmatch(row['name']))
        require(isinstance(row['sha256'],str) and re.fullmatch('[0-9a-f]{64}',row['sha256']))
        validate_day(row['day'])
        require(row['day']['clip']==key)
        return row

    def listing(self):
        days=[]
        revision=hashlib.sha256()
        unreadable=0
        for path in sorted(self.folder.glob('*.json')):
            try:
                row=self._read(path.stem)
                # Bind each writer to the complete reviewed snapshot, including
                # corrections that keep the same number of ski runs.
                revision.update(json.dumps(row,sort_keys=True,separators=(',',':')).encode())
                days.append(row['day'])
            except (ValueError, OSError, RecursionError):
                unreadable+=1
        records={d['clip']:d for d in days}
        days=[d for d in days if valid_chain(d,records)]
        unreadable+=len(records)-len(days)
        days.sort(key=lambda d:d['date'])
        return dict(schema='ski-season-1',days=days,unreadable=unreadable,revision=revision.hexdigest())

    def for_report(self,name):
        """Ask about overlap only for a replay already open on this Mac."""
        with self.lock:
            lookup=re.fullmatch(r'saved-([a-f0-9]{32})\.html',name)
            if lookup:
                name=self._read(lookup[1])['name']
            require(name in self.active)
            history=self.listing()
            history['overlap']=self._overlap(self.active[name],history)
            return history

    def _overlap(self,info,history):
        """Call under self.lock. Bind a short-lived result to both inputs."""
        if (not info.get('framing') or not history['days'] or
                any(day['clip']==info['clip'] and not day.get('replayOnly')
                    for day in history['days'])):
            return None
        key=info['sha256'],history['revision']
        if key not in self._sections:
            from section_match import find
            result=find(self,info,history['days'])
            if len(self._sections)>=4:
                del self._sections[next(iter(self._sections))]
            self._sections[key]=result
        return self._sections[key]

    def replay(self,key):
        row=self._read(key)
        return self.verified_report(row['name'],row['sha256'])

    def verified_report(self,name,checksum):
        require(REPORT.fullmatch(name))
        path=self.reports/name
        require(path.is_file() and not path.is_symlink())
        content=path.read_bytes()
        require(hashlib.sha256(content).hexdigest()==checksum)
        return content

    @contextmanager
    def _publication_lock(self):
        """Separate launcher windows must serialize the revision check and file creation."""
        self.folder.mkdir(parents=True,exist_ok=True,mode=0o700)
        if os.name!='posix':
            yield
            return
        import fcntl
        descriptor=os.open(self.folder,os.O_RDONLY)
        try:
            fcntl.flock(descriptor,fcntl.LOCK_EX)
            yield
        finally:
            os.close(descriptor)

    def keep_version(self,key):
        require(KEY.fullmatch(key))
        path=self.folder/(key+'.json')
        versions=self.folder/'.versions'
        require(not versions.is_symlink())
        versions.mkdir(mode=0o700,exist_ok=True)
        backup=versions/(key+'-'+digest(path)+'.json')
        if backup.exists():
            require(backup.is_file() and not backup.is_symlink() and digest(backup)==digest(path))
        else:
            os.link(path,backup)
        return backup

    def save(self,name,fields):
        return self.publish(name,fields)[0]

    def publish(self,name,fields,*,correct=False):
        """Write a verified selection. Corrections retain the prior version
        and may only change the logged settings and selected evidence.
        """
        require(isinstance(fields,dict) and set(fields)-{'replayOnly','retestOf','drill','hands','feedbackFor'}=={'date','verified','revision','ids','confirmed',*CHOICES})
        require('replayOnly' not in fields or fields['replayOnly'] is True)
        revision=fields['revision']
        legacy=type(revision) is int and not correct
        require(type(fields['verified']) is bool)
        require(legacy or (isinstance(revision,str) and re.fullmatch('[a-f0-9]{64}',revision)))
        require(fields['verified'] or fields.get('replayOnly') is True)
        validate_conditions(fields)
        for k in ('ids','confirmed'):
            ids=fields[k]
            require(isinstance(ids,list) and len(ids)<=500 and all(type(i) is int for i in ids))
            require(ids==sorted(set(ids)))
        with self.lock:
            if correct:
                lookup=re.fullmatch(r'saved-([a-f0-9]{32})\.html',name)
                if lookup:
                    name=self._read(lookup[1])['name']
            require(name in self.active)
            info=self.active[name]
            wanted=set(fields['ids'])
            turns=[t for t in info['turns'] if t['num'] in wanted]
            require(len(turns)==len(wanted) and fields['confirmed']==[t['num'] for t in turns if t['reviewed']])
            day={k:info[k] for k in ('clip','frames','signature','method')}
            if 'framing' in info:
                day['framing']=info['framing']
            day.update({k:fields[k] for k in ('date',*CHOICES)})
            day['turns']=turns
            for field in ('replayOnly','retestOf','drill','hands','feedbackFor'):
                if field in fields:
                    day[field]=fields[field]
            validate_day(day)
            target=self.reports/info['name']
            require(not target.is_symlink() and target.is_file() and digest(target)==info['sha256'])
            with self._publication_lock():
                current=self.listing()
                require(not current['unreadable'] and (correct or len(current['days'])<366))
                rows={d['clip']:d for d in current['days']}
                key=day['clip']
                versions=self.folder/'.versions'
                # Older reports submit a count only. It is unambiguous until
                # the very first edit. After that a complete revision is required.
                expected=len(rows) if legacy and not versions.exists() else current['revision']
                if revision!=expected or correct!=(key in rows):
                    raise FileExistsError('Changed history or repeat video')
                previous=None
                if correct:
                    previous=self._read(key)
                    require(previous['name']==name and previous['sha256']==info['sha256'])
                    require(day!=previous['day'])
                if not day.get('replayOnly') and any(
                        old['clip']!=key and not old.get('replayOnly') and similar(old,day)
                        for old in rows.values()):
                    raise FileExistsError('Similar recording. Check the earlier replay.')
                if not day.get('replayOnly') and self._overlap(info,current):
                    raise FileExistsError('Overlapping footage. Save as replay only.')
                if 'feedbackFor' in day:
                    # Preserve historical feedback if an earlier record was
                    # corrected later. Validate any new answer against the
                    # actual suggestion shown for the selected run.
                    unchanged=(previous and all(day.get(k)==previous['day'].get(k)
                                for k in (*SETUP,'feedbackFor','practice','retestOf')))
                    if not unchanged:
                        source,exercise=day['feedbackFor']
                        require(source in rows)
                        prior=rows[source]
                        require(prior.get('drill')==exercise)
                        require(prior['date']<day['date'] or day.get('retestOf')==source)
                        require(all(day[k]==prior[k] for k in SETUP if k!='date'))
                rows[key]=day
                require(all(valid_chain(record,rows) for record in rows.values()))
                payload=dict(day=day,name=name,sha256=info['sha256'])
                with tempfile.TemporaryDirectory(dir=self.folder) as staging:
                    staged=Path(staging)/'day.json'
                    with staged.open('x',encoding='utf8') as fp:
                        json.dump(payload,fp,allow_nan=False,separators=(',',':'))
                        fp.flush()
                        os.fsync(fp.fileno())
                    path=self.folder/(key+'.json')
                    if previous is None:
                        # A hard link never replaces another window's save.
                        os.link(staged,path)
                    else:
                        # Preserve a copy before atomic replacement. A correction
                        # cannot change the associated video or arbitrary numbers.
                        self.keep_version(key)
                        os.replace(staged,path)
                return day,self.listing()['revision']
