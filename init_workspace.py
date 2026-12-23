"""Initialize a checkout and verify the separately distributed pose model."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
ENGINE = ROOT / '06_Analysis_Engine'
URL = ('https://storage.googleapis.com/mediapipe-models/pose_landmarker/'
       'pose_landmarker_heavy/float16/1/pose_landmarker_heavy.task')


def initialize(root):
    for directory in ['01_Original_Videos', '02_Video_Analysis', '03_Training_Plans',
                      '04_Progress_History', '05_Sharing']:
        (root / directory).mkdir(exist_ok=True)


def model(source):
    target = ENGINE / 'pose.task'
    expected = (ENGINE / 'model.sha256').read_text().split()[0]
    with tempfile.TemporaryDirectory(dir=ENGINE) as folder:
        temp = Path(folder) / target.name
        if target.exists():
            temp = target
        elif source:
            shutil.copyfile(source, temp)
        else:
            subprocess.run(['curl', '-q', '-fsSL', '--retry', '2', '-o', temp, URL], check=True)
        with temp.open('rb') as handle:
            if hashlib.file_digest(handle, 'sha256').hexdigest() != expected:
                raise SystemExit('Model checksum mismatch. Inspect the file before continuing.')
        if temp != target:
            temp.replace(target)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--model', type=Path, help='Use a local Pose Landmarker Heavy v1 file')
    args = parser.parse_args()
    initialize(ROOT)
    model(args.model)
    print('Workspace ready. Pose model checksum verified.')
