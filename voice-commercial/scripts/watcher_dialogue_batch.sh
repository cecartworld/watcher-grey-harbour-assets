#!/bin/bash
# Render game dialogue in the Watcher voice (Qwen3-TTS 1.7B clone) and pace it. One heavy job at a time.
# usage: scripts/watcher_dialogue_batch.sh <lines.json> <out_dir> [tempo=0.87]
#   lines.json: [{"id": "watcher_001", "text": "..."}, ...]   -> <out_dir>/raw/<id>.wav (raw takes, resumable)
#                                                             -> <out_dir>/<id>.wav + .mp3 (paced, -18 LUFS)
set -euo pipefail
VC=/workspace/watcher-grey-harbour/voice-commercial; T=/workspace/tools/tts-commercial
LINES=$1; OUT=$2; TEMPO=${3:-0.87}
"$VC/scripts/guard.sh" "$T/qwen3tts-venv/bin/python" "$VC/scripts/qwen_render_batch.py" --lines "$LINES" --raw-dir "$OUT/raw"
"$VC/scripts/guard.sh" "$T/eval-venv/bin/python" "$VC/scripts/qwen_pace.py" --in-dir "$OUT/raw" --lines "$LINES" \
  --tempo "$TEMPO" --stretch atempo --stop-gap 0.58 --comma-gap 0.45 --lead 0.12 --tail 0.30 --lufs -18 --tp -1.5 \
  --out-dir "$OUT" --mp3
