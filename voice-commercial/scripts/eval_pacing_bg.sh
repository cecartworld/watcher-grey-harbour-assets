#!/bin/bash
# score the pace folders one at a time, retrying after OOM kills; waits for >4 GB available before each attempt
cd /workspace/watcher-grey-harbour/voice-commercial
for e in "$@"; do for t in $(seq 1 15); do
  for i in $(seq 1 60); do a=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo); [ $a -gt 3000 ] && break; sleep 10; done
  ASRS=${ASRS:-small.en:float32} THREADS=3 SKIP_DONE=1 scripts/guard.sh /workspace/tools/tts-commercial/eval-venv/bin/python scripts/eval_engines.py qwen-pacing/eval ${OUTJSON:-qwen-pacing/scores-final.json} $e >> logs/eval-pacing.log 2>&1 && { echo "$e done"; break; }
  echo "$e retry $t"; done; done
echo ALLDONE
