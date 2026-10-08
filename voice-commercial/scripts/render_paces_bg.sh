#!/bin/bash
cd /workspace/watcher-grey-harbour/voice-commercial
for p in "A-0.92 0.92" "B-0.87 0.87" "C-0.82 0.82"; do set -- $p
  for i in $(seq 1 60); do a=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo); [ $a -gt 3000 ] && break; sleep 10; done
  rm -rf qwen-pacing/pace-$1
  scripts/guard.sh /workspace/tools/tts-commercial/eval-venv/bin/python scripts/qwen_pace.py --in-dir samples/qwen3tts-1.7b --lines lines.json --tempo $2 --out-dir qwen-pacing/pace-$1 --mp3 --pitch-check
done
echo RENDERDONE
