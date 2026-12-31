"""Short-lived automatic analysis. Reuse verified tracking, never saved feedback."""
from pathlib import Path
import json
import tempfile

import auto_track
import track


class AnalysisSession:
    """One source and one optional reference, serialized by the launcher lock.

    A crop or timing revision is a new report, even when the pose observations
    can be reused. Workspaces are private temporary directories. No filenames,
    bookmarks or earlier reviews are used to identify a recording.
    """
    def __init__(self):
        self.slots: dict[int,tuple[tuple,tempfile.TemporaryDirectory[str]]] = {}

    def drop(self,slot):
        previous=self.slots.pop(slot,None)
        if previous:
            previous[1].cleanup()

    def close(self):
        for slot in list(self.slots):
            self.drop(slot)

    def prepare(self,slot,source,point,progress,stages,other_hash=None,*,window=None):
        start,scanned,located,finished=stages
        progress(start)
        checksum=track.digest(source)
        if checksum==other_hash:
            raise ValueError('Select two different clips.')
        import source_range
        window=source_range.validate(window)
        key=(checksum,tuple(point) if point is not None else None,window)
        old=self.slots.get(slot)
        if old and old[0]==key:
            folder=Path(old[1].name)/'review'
            needed=('source.json','Ski-Review.mp4','data.npy','raw.npz','poses/crops.zip')
            if all((folder/file).is_file() for file in needed):
                meta=json.loads((folder/'source.json').read_text())
                if meta.get('sha256')==checksum:
                    progress(finished)
                    return folder,meta
        self.drop(slot)
        temp=tempfile.TemporaryDirectory(prefix='ski-current-')
        folder=Path(temp.name)/'review'
        try:
            track.scan(source,folder,diagnostics=False,window=window)
            meta=json.loads((folder/'source.json').read_text())
            if meta['sha256']!=checksum:
                raise ValueError('Video changed during analysis. Select it again.')
            progress(scanned)
            local=source_range.selection(point,window,meta.get('sourceRange'))
            auto_track.locate(folder,point=local)
            # The locator may find repeated pictures after a phone export.
            meta=json.loads((folder/'source.json').read_text())
            progress(located)
            track.estimate(folder,lambda n:progress(located+int((finished-located)*n)),
                           retry=True,diagnostics=False)
            progress(finished)
        except BaseException:
            temp.cleanup()
            raise
        self.slots[slot]=(key,temp)
        return folder,meta
