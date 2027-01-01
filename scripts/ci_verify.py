"""Verify the exact Git snapshot, archive paths and source-only inventory."""
import hashlib
import re
import zipfile
from ci_package import git, inputs

SHARE_PICTURE = 'd52653bec3a005248dfc06bc2934fa529dac03a09ba515335b7cba5006c3b71c'

def check_text(path: str, data: bytes) -> None:
    """Catch accidentally embedded output or credentials even in permitted files."""
    if re.fullmatch(r'web/icon-(?:180|512)\.png', path):
        # Besides the app icons, the source holds one reviewed picture, checked below.
        if not data.startswith(b'\x89PNG\r\n\x1a\n') or len(data) > 200_000:
            raise ValueError('Review app icon: '+path)
        return
    if path == 'web/share.jpg':
        # A photo of a person, approved for the link preview. Any other picture needs its own review.
        if hashlib.sha256(data).hexdigest() != SHARE_PICTURE:
            raise ValueError('Review the changed share picture, then update SHARE_PICTURE: '+path)
        return
    data.decode('utf-8')
    if b'\x00' in data or re.search(
            rb'/Users' rb'/[^/\s]+/|https://[\w.-]+\.workers\.dev/[A-Za-z0-9_-]{16,}'
            rb'|-----BEGIN (?:[A-Z0-9]+ )?PRIVATE KEY-----'
            rb'|\b(?:gh[pousr]_|github_pat_|sk-proj-)[A-Za-z0-9_-]{20,}'
            rb'|https?://[^/@\s]+:[^/\s]+@'
            rb'|[A-Za-z0-9+/]{1024,}', data):
        raise ValueError('Review private or embedded content: '+path)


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
                r'scripts/check_notes\.cjs|LICENSE|examples/demo.py|\.gitignore|[\w.-]+\.md|init_workspace\.py|SkiCoach\.command|'
                r'\.github/workflows/(?:ci|release)\.yml|(?:scripts|tests)/\w+\.py|'
                r'docs/[\w-]+\.md|skills/ski-coach/(?:SKILL\.md|agents/openai\.yaml|references/review\.md)|'
                r'web/(?:\.gitignore|README\.md|Apache-2\.0\.txt|(?:index|manual)\.html|app\.css|app\.webmanifest|'
                r'(?:mark|mark-night|icon)\.svg|icon-(?:180|512)\.png|share\.jpg|'
                r'package(?:-lock)?\.json|scripts/(?:build|portable|models)\.mjs|src/[a-z][a-z.-]*\.(?:js|tpl)|'
                r'tests/[a-z][a-z-]*(?:\.test)?\.js)|'
                r'06_Analysis_Engine/(?:\w+\.(?:py|tpl)|(?:drills|goals|words)\.json|requirements\.txt|model\.sha256)', path):
            raise ValueError('Review unexpected file: '+path)
        if path == 'SkiCoach.command' and meta.split()[0] != b'100755':
            raise ValueError('Mac launcher is not executable')
        data = git('show',commit+':'+path)
        check_text(path, data)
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
            if path == name+'/SkiCoach.command' and not ((entry.external_attr >> 16) & 0o100):
                raise ValueError('Missing launcher execute permission in source ZIP')
            content = expected.pop(path)
            if len(content) != entry.file_size or z.read(entry) != content:
                raise ValueError('Source mismatch: '+path)
        if expected:
            raise ValueError('Missing files')
    print(hashlib.sha256(archive.read_bytes()).hexdigest(),archive.name)

if __name__ == '__main__':
    verify()
