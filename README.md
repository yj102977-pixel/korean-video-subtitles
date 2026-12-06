# korean-video-subtitles

영상 하나 넣으면 한국어 자막(SRT)이 나오는 작은 도구입니다.
A small tool that turns a Korean video into an SRT subtitle file, with a word list to fix names that speech recognition gets wrong.

1인 영상 제작 스튜디오 [FRAMEFORM](https://frameform.pages.dev)에서 유튜브 리뷰·쇼츠 편집에 매일 쓰는 걸 정리해서 공개합니다.

## 무엇을 하나요 / What it does

1. 영상(mp4·mov·mkv)이나 음성을 16kHz WAV로 바꾸고
2. [WhisperX](https://github.com/m-bain/whisperX) large-v3로 한국어를 받아써서 SRT를 만들고
3. `words.txt`에 적어 둔 규칙으로 자주 틀리는 단어(작품 이름, 고유명사)를 고칩니다 (예: `듐 => 듄`)

폴더를 넣으면 안의 영상을 전부 처리합니다.

## 설치 / Install

필요한 것: `ffmpeg`, `python3`, [uv](https://docs.astral.sh/uv/). NVIDIA GPU가 있으면 빠르고, 없으면 `DEVICE=cpu`로 돌릴 수 있습니다(느림).

```bash
./install.sh            # .venv-whisperx 에 WhisperX 설치 (GPU면 CUDA PyTorch로 자동 교체)
cp words.example.txt words.txt
```

## 사용 / Usage

```bash
WHISPERX_BIN=.venv-whisperx/bin/whisperx ./subtitle.sh my_video.mp4
WHISPERX_BIN=.venv-whisperx/bin/whisperx ./subtitle.sh ./recordings ./subs   # 폴더 전체
DEVICE=cpu MODEL=medium ./subtitle.sh my_video.mp4                            # GPU 없을 때
```

Windows(Git Bash)에서는 `WHISPERX_BIN=.venv-whisperx/Scripts/whisperx.exe` 입니다.

단어만 다시 고치고 싶으면:

```bash
python3 fix_words.py my_video.srt words.txt
```

## 알아두면 좋은 점 / Notes

- 영상 파일을 WhisperX에 바로 넣으면 일부 환경에서 소리를 못 읽고 "No active speech"가 나옵니다. 그래서 항상 WAV로 먼저 바꿉니다.
- 같은 말을 여러 번 반복한 구간은 한 줄로 길게 묶일 수 있어서 편집할 때 나눠 쓰는 게 좋습니다.
- 노래(배경음악) 가사 받아쓰기는 정확도가 떨어집니다.

## License

MIT
