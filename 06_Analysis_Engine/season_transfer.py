"""Two-step transfer of local replays. Preview before adding any bookmarks."""
from contextlib import ExitStack
import datetime
import os
from pathlib import Path
import secrets
import shutil
from tempfile import TemporaryDirectory
import threading
import zipfile

from repeat_clip import similar
from season_archive import MAX_PACK, encoded, manifest, pack, replay
from season_store import require, valid_chain
from track import digest


class Conflict(ValueError):
    """Existing evidence cannot be reconciled without changing a saved run."""


def write_file(path,data):
    with path.open('xb') as f:
        f.write(data)
        f.flush()
        os.fsync(f.fileno())


def intact(store,row):
    report=store.reports/row['name']
    return report.is_file() and not report.is_symlink() and digest(report)==row['sha256']


def ordered(rows):
    """A partially copied season can always resume with intact retest links."""
    pending={r['day']['clip']:r for r in rows}
    while pending:
        keys=[key for key,r in pending.items() if r['day'].get('retestOf') not in pending]
        require(keys)
        for key in keys:
            yield pending.pop(key)


def describe(days):
    dates=sorted({day['date'] for day in days})
    return dict(runs=len(days),dates=len(dates),first=dates[0],last=dates[-1])


class Transfer:
    """At most one staged backup per local launcher. Never accept client paths."""

    def __init__(self):
        self.lock=threading.Lock()
        self.stack=ExitStack()
        self.ticket=''
        self.progress: dict[str,int]={}
        self.archive: Path | None=None
        self.rows: list[dict]=[]
        self.repairs: dict[str,dict]={}

    def close(self):
        self.ticket=''
        self.stack.close()
        self.archive=None
        self.rows=[]
        self.repairs={}
        self.progress={}

    def notify(self,current,total):
        self.progress=dict(current=current,total=total)

    def temporary(self,folder=None):
        if folder:
            folder.mkdir(parents=True,mode=0o700,exist_ok=True)
            require(not folder.is_symlink())
        return Path(self.stack.enter_context(TemporaryDirectory(prefix='.ski-transfer-',dir=folder)))

    def export(self,store,revision):
        self.close()
        self.archive=self.temporary()/'export.zip'
        days=pack(store,self.archive,revision,self.notify)
        self.ticket=secrets.token_hex(16)
        return dict(**describe(days),ticket=self.ticket,size=self.archive.stat().st_size)

    def send(self,ticket,stream,headers):
        require(self.archive and self.ticket and ticket==self.ticket)
        assert self.archive is not None
        with self.archive.open('rb') as source:
            headers(self.archive.stat().st_size)
            shutil.copyfileobj(source,stream,1024**2)
        self.close()

    def inspect(self,store,stream,length):
        self.close()
        require(0<length<=MAX_PACK)
        current=store.listing()
        require(not current['unreadable'])
        self.revision=current['revision']
        old={d['clip']:d for d in current['days']}
        self.folder=self.temporary(store.folder.parent)
        self.reports=self.temporary(store.reports.parent)
        with TemporaryDirectory(prefix='ski-archive-') as tmp:
            path=Path(tmp)/'archive.zip'
            with path.open('xb') as f:
                while length:
                    part=stream.read(min(1024**2,length))
                    require(part)
                    length-=len(part)
                    f.write(part)
            with zipfile.ZipFile(path) as z:
                runs=manifest(z)
                new={r['day']['clip']:r['day'] for r in runs}
                records={**new,**old}
                if len(records)>366 or not all(valid_chain(d,records) for d in records.values()):
                    raise Conflict()
                # Check new timings against both the existing season and each
                # other. Replay-only recordings do not influence comparisons.
                checked=[d for d in old.values() if not d.get('replayOnly')]
                kept=changed=0
                for i,entry in enumerate(ordered(runs),1):
                    self.notify(i,len(runs))
                    day=entry['day']
                    key=day['clip']
                    if key not in old and not day.get('replayOnly'):
                        if any(similar(day,d) for d in checked):
                            raise Conflict()
                        checked.append(day)
                    html=replay(z,entry)
                    if key in old:
                        # Keep local revisions, including a later practice choice.
                        kept+=1
                        changed+=int(old[key]!=day)
                        existing=store._read(key)
                        if intact(store,existing):
                            del html
                            continue
                        # Never attach different evidence to a local correction.
                        fields=('clip','frames','turns','signature','framing','method')
                        if any(old[key].get(k)!=day.get(k) for k in fields):
                            raise Conflict()
                        self.repairs[key]=existing
                        day=old[key]
                    stamp=datetime.datetime.now().strftime('SkiCoach-%Y%m%d-%H%M%S-')
                    name=stamp+secrets.token_hex(3)+'.html'
                    report=self.reports/name
                    write_file(report,html.encode('utf8'))
                    del html
                    row=dict(day=day,name=name,sha256=digest(report))
                    write_file(self.folder/(key+'.json'),encoded(row))
                    self.rows.append(row)
        self.ticket=secrets.token_hex(16)
        return dict(**describe(list(new.values())),add=len(new)-kept,kept=kept,
                    changed=changed,repair=len(self.repairs),ticket=self.ticket)

    def apply(self,store,ticket):
        require(self.rows and self.ticket and ticket==self.ticket and not self.archive)
        links=[]
        replacements=[]
        additions=len(self.rows)-len(self.repairs)
        with store.lock,store._publication_lock():
            current=store.listing()
            if current['unreadable'] or current['revision']!=self.revision:
                raise FileExistsError('Season changed. Check the backup again.')
            store.reports.mkdir(parents=True,mode=0o700,exist_ok=True)
            require(not store.reports.is_symlink())
            try:
                for r in self.rows:
                    name=r['name']
                    key=r['day']['clip']+'.json'
                    require(digest(self.reports/name)==r['sha256'] and
                            (self.folder/key).read_bytes()==encoded(r))
                    report=store.reports/name
                    os.link(self.reports/name,report)
                    links.append((self.reports/name,report))
                    path=store.folder/key
                    previous=self.repairs.get(r['day']['clip'])
                    if previous:
                        if intact(store,previous):
                            raise FileExistsError('Local replay was recovered while checking')
                        version=store.keep_version(r['day']['clip'])
                        rollback=self.folder/('previous-'+key)
                        os.link(version,rollback)
                        os.replace(self.folder/key,path)
                        replacements.append((rollback,path))
                    else:
                        os.link(self.folder/key,path)
                        links.append((self.folder/key,path))
                final=store.listing()
                require(not final['unreadable'] and len(final['days'])==len(current['days'])+additions)
            except Exception:
                for rollback,path in reversed(replacements):
                    os.replace(rollback,path)
                for source,dest in reversed(links):
                    if dest.exists() and not dest.is_symlink() and dest.samefile(source):
                        dest.unlink()
                raise
        result=dict(added=additions,repaired=len(self.repairs))
        self.close()
        return result
