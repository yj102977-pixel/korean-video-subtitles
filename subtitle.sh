#!/usr/bin/env bash
# Korean video -> subtitle file (SRT) with WhisperX, then optional word fixes.
# 영상 -> 한국어 자막(SRT). WhisperX로 받아쓰고, 단어 목록으로 자주 틀리는 고유명사를 고칩니다.
#
# usage: ./subtitle.sh <video-or-folder> [output-folder]
# env:   WHISPERX_BIN (default: whisperx on PATH), MODEL (default: large-v3),
#        DEVICE (cuda|cpu, default: cuda), WORDS (default: ./words.txt if it exists)
set -euo pipefail

IN="${1:?usage: ./subtitle.sh <video-or-folder> [output-folder]}"
OUT="${2:-}"
BIN="${WHISPERX_BIN:-whisperx}"
MODEL="${MODEL:-large-v3}"
DEVICE="${DEVICE:-cuda}"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORDS="${WORDS:-$HERE/words.txt}"
if [ "$DEVICE" = "cpu" ]; then CT=int8; else CT=float16; fi

one() {
  local f="$1" out="${OUT:-$(dirname "$1")}" b tmp
  b="$(basename "${f%.*}")"; tmp="$(mktemp -d)"
  mkdir -p "$out"
  # Feed WhisperX a 16 kHz mono WAV: some builds cannot decode video containers directly
  # and then report "No active speech" for the whole file.
  ffmpeg -v error -y -i "$f" -ac 1 -ar 16000 "$tmp/a.wav"
  PYTHONIOENCODING=utf-8 PYTHONUTF8=1 "$BIN" "$tmp/a.wav" --language ko --model "$MODEL" \
    --device "$DEVICE" --compute_type "$CT" --output_dir "$tmp" --output_format srt > "$tmp/log.txt" 2>&1 \
    || { echo "whisperx failed for $f (see $tmp/log.txt)" >&2; return 1; }
  cp "$tmp/a.srt" "$out/$b.srt"
  if [ -f "$WORDS" ]; then python3 "$HERE/fix_words.py" "$out/$b.srt" "$WORDS"; fi
  rm -rf "$tmp"
  echo "$out/$b.srt"
}

if [ -d "$IN" ]; then
  shopt -s nullglob nocaseglob
  for f in "$IN"/*.{mp4,mov,mkv,m4a,mp3,wav}; do one "$f" || true; done
else
  one "$IN"
fi
