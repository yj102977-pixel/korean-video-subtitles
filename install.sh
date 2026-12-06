#!/usr/bin/env bash
# Install WhisperX in its own virtual environment (needs uv: https://docs.astral.sh/uv/).
# WhisperX 전용 가상환경 설치. NVIDIA GPU가 있으면 CUDA 버전 PyTorch로 바꿔 줍니다.
set -euo pipefail
DIR="${1:-.venv-whisperx}"
uv venv --python 3.11 "$DIR"
PY="$DIR/bin/python"; [ -x "$PY" ] || PY="$DIR/Scripts/python.exe"
uv pip install --python "$PY" whisperx
if command -v nvidia-smi >/dev/null 2>&1 && ! "$PY" -c "import torch,sys; sys.exit(0 if torch.cuda.is_available() else 1)"; then
  TV=$("$PY" -c "import torch;print(torch.__version__.split('+')[0])")
  TA=$("$PY" -c "import torchaudio;print(torchaudio.__version__.split('+')[0])")
  uv pip install --python "$PY" --reinstall "torch==$TV" "torchaudio==$TA" --index-url https://download.pytorch.org/whl/cu128
fi
"$PY" -c "import torch,whisperx; print('whisperx ok, cuda =', torch.cuda.is_available())"
BIN="$DIR/bin/whisperx"; [ -x "$BIN" ] || BIN="$DIR/Scripts/whisperx.exe"
echo "Done. Use:  WHISPERX_BIN=$BIN ./subtitle.sh my_video.mp4"
