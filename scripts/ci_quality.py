"""Run with Python 3.12 on the shared Linux quality runner."""
import os
from pathlib import Path
import subprocess
import sys

engine = Path('06_Analysis_Engine')
deps = [s for s in (engine/'requirements.txt').read_text().splitlines()
        if s.partition('==')[0] in {'imageio-ffmpeg','numpy','opencv-contrib-python','pillow','scipy'}]
# Synthetic regression fixtures need no model downloads or GPU.
def run(*args):
    subprocess.run([sys.executable, *args], check=True)

run('-m', 'pip', 'install', '--only-binary=:all:', *deps, 'mypy==1.18.2')
run('-m', 'mypy', '--ignore-missing-imports', '--follow-imports=skip',
    '--check-untyped-defs', *sorted(engine.glob('*.py')), 'init_workspace.py', 'tests', 'scripts', 'examples')
if sys.platform.startswith('linux'):
    os.environ['SKI_FONT'] = subprocess.check_output(
        ['fc-match','-f','%{file}', 'sans:lang=zh-cn'], text=True).strip()
run('-m', 'unittest', 'discover', '-s', 'tests', '-v')
run('examples/demo.py', 'demo.html')

# Only Node built-ins and test fixtures. No browser, npm install or pose model.
web_tests = sorted(Path('web/tests').glob('*.test.js'))
if not web_tests:
    raise RuntimeError('Web unit tests missing')
subprocess.run(['node', '--test', *web_tests], check=True)
