#!/bin/zsh
set -eu
cd "${0:A:h}"
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"
E=06_Analysis_Engine
P="$E/.venv/bin/python"
setup_only=0
typeset -a args
args=()
while (( $# )); do
  case "$1" in
    --setup-only) setup_only=1 ;;
    --offline) export UV_OFFLINE=1; args+=(--offline) ;;
    --model)
      if (( $# < 2 )); then
        echo '请指定模型路径。 / Provide the pose.task file path.' >&2
        exit 2
      fi
      args+=(--model "$2")
      shift ;;
    *) echo 'SkiCoach.command [--setup-only] [--offline] [--model /path/to/pose.task]' >&2; exit 2 ;;
  esac
  shift
done

echo 'Ski Coach 2.1  ·  本机视频分析 / Local video analysis'
echo '1/3  检查运行环境 / Checking the runtime'
if [[ "$(uname -m)" != arm64 ]]; then
  echo '请在 Apple 芯片 Mac 上以原生模式启动终端。 / Use a native Terminal on an Apple Silicon Mac.' >&2
  exit 1
fi
if [[ ! -w . || ! -w "$E" || ! -f init_workspace.py || ! -f "$E/local_app.py" || ! -f "$E/requirements.txt" || ! -f "$E/model.sha256" ]]; then
  echo '请将整个压缩包解压到可写文件夹，保留文件夹结构。 / Extract the entire ZIP to a writable folder and keep its structure.' >&2
  exit 1
fi
if ! [[ -x "$P" ]] || ! "$P" init_workspace.py --check-runtime; then
  echo '首次安装或修复会准备 Python 3.12 与依赖。请保持联网。 / Initial setup or repair may need internet for Python 3.12 and dependencies.'
  if ! command -v uv >/dev/null; then
    echo '请先安装 uv，然后重新打开 SkiCoach.command。 / Install uv, then reopen SkiCoach.command.' >&2
    echo 'https://docs.astral.sh/uv/getting-started/installation/' >&2
    exit 1
  fi
  if ! uv run --no-project --python 3.12 init_workspace.py --repair-runtime; then
    echo '请检查网络、磁盘空间和 uv 版本后重试。 / Check internet access, disk space and your uv version, then retry. See docs/setup.md.' >&2
    exit 1
  fi
fi
echo '2/3  检查姿态模型 / Checking the pose model'
"$P" init_workspace.py "${args[@]}"
if (( setup_only )); then
  echo '3/3  已就绪。双击启动。 / Ready. Double-click SkiCoach.command to start.'
  exit 0
fi
echo '3/3  请保持此窗口打开。浏览器未打开时，复制下方本机网址。按 Ctrl+C 退出。'
echo 'Keep this window open. If the browser does not open, copy the local URL below. Press Ctrl+C to quit.'
exec "$P" "$E/local_app.py"
