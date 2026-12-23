"""Verify the exact Git snapshot, archive paths and source-only inventory."""
import hashlib
import re
import zipfile
from ci_package import git, inputs

def verify():
    folder,name,commit = inputs('--directory')
    archive = folder/(name+'.zip')
    if list(folder.iterdir()) != [archive] or archive.is_symlink():
        raise ValueError('Unexpected package inventory')
    expected = {}
    for record in git('ls-tree','-rz',commit).split(b'\0')[:-1]:
        meta,raw = record.split(b'\t',1)
        path = raw.decode()
        if meta.split()[0] not in (b'100644',b'100755') or not re.fullmatch(
                r'LICENSE|examples/demo.py|\.gitignore|[\w.-]+\.md|init_workspace\.py|'
                r'\.github/workflows/(?:ci|release)\.yml|(?:scripts|tests)/\w+\.py|'
                r'docs/[\w-]+\.md|skills/ski-coach/(?:SKILL\.md|agents/openai\.yaml|references/review\.md)|'
                r'06_Analysis_Engine/(?:\w+\.(?:py|tpl)|(?:drills|goals|words)\.json|requirements\.txt|model\.sha256)', path):
            raise ValueError('Review unexpected file: '+path)
        data = git('show',commit+':'+path)
        if re.search(rb'/Users' rb'/[^/\s]+/|https://[\w.-]+\.workers\.dev/[a-f0-9]{40}|-----BEGIN [A-Z ]*PRIVATE KEY-----',data):
            raise ValueError('Review private content: '+path)
        expected[name+'/'+path] = data
    with zipfile.ZipFile(archive) as z:
        if z.comment != commit.encode() or len(set(z.namelist())) != len(z.namelist()):
            raise ValueError('Wrong commit or duplicate paths')
        allowed_dirs = {p[:i+1] for p in expected for i,c in enumerate(p) if c=='/'}
        for entry in z.infolist():
            path = entry.filename
            if entry.is_dir() and path in allowed_dirs:
                continue
            if (entry.external_attr >> 28) == 10 or path not in expected:
                raise ValueError('Unexpected archive member: '+path)
            content = expected.pop(path)
            if len(content) != entry.file_size or z.read(entry) != content:
                raise ValueError('Source mismatch: '+path)
        if expected:
            raise ValueError('Missing files')
    print(hashlib.sha256(archive.read_bytes()).hexdigest(),archive.name)

if __name__ == '__main__':
    verify()
