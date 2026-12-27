"""Prepare a local workspace. Stage repairs before replacing any installed file."""
import argparse
import hashlib
from importlib import metadata
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent
ENGINE = ROOT / '06_Analysis_Engine'
URL = ('https://storage.googleapis.com/mediapipe-models/pose_landmarker/'
       'pose_landmarker_heavy/float16/1/pose_landmarker_heavy.task')


def initialize(root):
    for directory in ['01_Original_Videos', '02_Video_Analysis', '03_Training_Plans',
                      '04_Progress_History', '05_Sharing']:
        (root / directory).mkdir(exist_ok=True)


def check_runtime():
    if sys.version_info[:2] != (3, 12):
        raise RuntimeError('需要 Python 3.12 / Python 3.12 required')
    for line in (ENGINE / 'requirements.txt').read_text().splitlines():
        name, version = line.split('==')
        if metadata.version(name) != version:
            raise RuntimeError(f'版本不匹配 / Version mismatch: {name} {version}')
    # A package can have intact metadata even if an extension failed to load.
    import cv2
    import imageio_ffmpeg
    import mediapipe
    from scipy import ndimage, signal
    if not all(map(callable, (cv2.VideoCapture, mediapipe.tasks.vision.PoseLandmarker,
                              signal.find_peaks, ndimage.gaussian_filter1d))):
        raise RuntimeError('依赖不完整 / Incomplete dependencies')
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), '-version'],
                   check=True, timeout=15, stdout=subprocess.DEVNULL)


def install_verified(staged: Path, target: Path):
    """Keep the previous copy and restore it if installation fails."""
    previous = None
    if target.exists() or target.is_symlink():
        previous = Path(tempfile.mkdtemp(prefix='.work-previous-', dir=target.parent)) / target.name
        target.rename(previous)
        print(f'已保留原文件 / Previous copy saved at {previous}', flush=True)
    try:
        staged.rename(target)
    except OSError:
        if previous is not None:
            previous.rename(target)
        raise


def repair_runtime():
    print('准备 Python 3.12 和依赖 / Preparing Python 3.12 and dependencies', flush=True)
    with tempfile.TemporaryDirectory(prefix='.work-setup-', dir=ENGINE) as folder:
        env = Path(folder) / '.venv'
        python = env / 'bin/python'
        subprocess.run(['uv', 'venv', '--relocatable', '--python', sys.executable, env], check=True)
        subprocess.run(['uv', 'pip', 'install', '--only-binary', ':all:', '--python', python,
                        '-r', ENGINE / 'requirements.txt'], check=True)
        subprocess.run([python, ROOT / 'init_workspace.py', '--check-runtime'], check=True)
        install_verified(env, ENGINE / '.venv')


def checksum(path):
    with path.open('rb') as handle:
        return hashlib.file_digest(handle, 'sha256').hexdigest()


def model(source, offline=False):
    target = ENGINE / 'pose.task'
    expected = (ENGINE / 'model.sha256').read_text().split()[0]
    if target.is_file() and checksum(target) == expected:
        return
    if target.exists():
        print('现有模型校验失败，将保留原件。 / Existing model failed verification. Keeping the original.',
              flush=True)
    if offline and not source:
        raise RuntimeError('离线模式缺少有效模型。请指定 --model 或联网重试。 / '
                           'No verified model offline. Use --model or retry online.')
    with tempfile.TemporaryDirectory(prefix='.work-model-', dir=ENGINE) as folder:
        temp = Path(folder) / target.name
        if source:
            shutil.copyfile(source, temp)
        else:
            print('下载姿态模型（约 31 MB） / Downloading pose model (about 31 MB)', flush=True)
            try:
                subprocess.run(['curl', '-q', '--fail', '--location', '--proto', '=https',
                                '--progress-bar', '--connect-timeout', '15', '--max-time', '240',
                                '--retry', '2', '-o', temp, URL], check=True)
            except subprocess.CalledProcessError as exc:
                raise RuntimeError('模型下载失败。请检查网络后重试，或使用 --model 指定本地模型。 / '
                                   'Model download failed. Reconnect and retry or supply --model.') from exc
        if checksum(temp) != expected:
            raise RuntimeError('新模型校验失败，未安装。请重试或选择正确的模型。 / '
                               'Model checksum mismatch. Retry or choose Pose Landmarker Heavy v1.')
        install_verified(temp, target)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--model', type=Path, help='Use a local Pose Landmarker Heavy v1 file')
    parser.add_argument('--offline', action='store_true', help='Do not download a model')
    action = parser.add_mutually_exclusive_group()
    action.add_argument('--check-runtime', action='store_true')
    action.add_argument('--repair-runtime', action='store_true')
    args = parser.parse_args()
    if args.check_runtime:
        check_runtime()
        return
    if args.repair_runtime:
        repair_runtime()
        return
    initialize(ROOT)
    model(args.model, args.offline)
    print('准备完成，模型校验通过。 / Workspace ready. Pose model checksum verified.')


if __name__ == '__main__':
    try:
        main()
    except (OSError, RuntimeError, ImportError, AttributeError, subprocess.SubprocessError) as exc:
        raise SystemExit(f'准备未完成 / Setup incomplete. {exc}\n请查看 / See docs/setup.md') from None
