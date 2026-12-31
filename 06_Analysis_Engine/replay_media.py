"""Extract only playback data from the server's verified report bytes."""
import base64
import json

from report_index import DATA
from season_archive import MOVIE
from season_store import require


def read_report(content,folder,name):
    a=content.index(DATA)+len(DATA)
    info=json.loads(content[a:content.index(b'</script>',a)])
    start=content.index(MOVIE)+len(MOVIE)
    end=content.index(b'"',start)
    video=folder/name
    # Limit peak memory when a long local report is already in memory.
    with video.open('wb') as output:
        for i in range(start,end,1048576):
            block=base64.b64decode(content[i:min(end,i+1048576)],validate=True)
            if i==start:require(block[4:8]==b'ftyp')
            output.write(block)
    require(end>start)
    return info,video
