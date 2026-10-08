#!/bin/bash
# Single, resumable render job for dialogue-v1: wait for >= 3 GB MemAvailable, run the batch script, retry on failure
# (raw takes already on disk are skipped, so a retry resumes).
VC=/workspace/watcher-grey-harbour/voice-commercial
LINES=/workspace/watcher-grey-harbour/godot-pier/dialogue/lines.json
OUT=$VC/dialogue-v1
NEED=3072
for attempt in $(seq 1 300); do
  while :; do
    avail=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
    if [ "$avail" -ge $NEED ]; then break; fi
    echo "[$(date '+%F %T')] MemAvailable ${avail} MB < $NEED MB, waiting 60 s"; sleep 60
  done
  echo "[$(date '+%F %T')] attempt $attempt start (MemAvailable ${avail} MB); raw done: $(ls $OUT/raw/*.wav 2>/dev/null | grep -vc tmp)"
  if "$VC/scripts/watcher_dialogue_batch.sh" "$LINES" "$OUT" 0.87; then echo "[$(date '+%F %T')] RENDERDONE"; exit 0; fi
  echo "[$(date '+%F %T')] attempt $attempt failed (rc $?), retrying in 180 s"; rm -f $OUT/raw/*.tmp.wav; NEED=3584; sleep 180
done
echo "RENDERFAILED"; exit 1
