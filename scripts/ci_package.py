"""Source-only packaging for the read-only shared workflow."""
import argparse
from pathlib import Path
import re
import subprocess

def git(*args: str) -> bytes:
    return subprocess.check_output(['git', *args])

def inputs(option: str) -> tuple[Path, str, str]:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--label', required=True)
    p.add_argument('--commit', required=True)
    p.add_argument(option, dest='folder', type=Path, required=True)
    a = p.parse_args()
    if not re.fullmatch(r'v\d+\.\d+\.\d+(-rc[1-9]\d*)?', a.label):
        p.error('Invalid label')
    if git('rev-parse','HEAD').decode().strip() != a.commit:
        p.error('Commit does not match HEAD')
    return a.folder, 'SkiCoach-AI-Community-'+a.label+'-source', a.commit

if __name__ == '__main__':
    folder, name, commit = inputs('--output-dir')
    folder.mkdir(parents=True, exist_ok=True)
    if any(folder.iterdir()):
        raise ValueError('Output directory must be empty')
    subprocess.run(['git','archive','--format=zip','--prefix='+name+'/',
                    '-o',folder/(name+'.zip'),commit], check=True)
