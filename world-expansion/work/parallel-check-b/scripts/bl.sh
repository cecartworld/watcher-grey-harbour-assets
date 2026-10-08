#!/bin/bash
# Memory-safe headless Blender wrapper for this shared box (Godot, local LLM and TTS also run here).
#  - nice 10, 2 threads
#  - oom_score_adj=1000, so if RAM runs out the kernel kills THIS Blender instead of the LLM/TTS/Godot
#  - watchdog: kills Blender itself if MemAvailable drops below $GH_MIN_AVAIL_MB (default 450 MB)
#  - logs peak RSS
# Usage: scripts/bl.sh <blender args...>     (e.g. scripts/bl.sh harbour-world-v3.blend -P scripts/x.py -- args)
B=${BLENDER:-/workspace/tools/blender/current/blender}
MIN=${GH_MIN_AVAIL_MB:-450}
( echo 1000 > /proc/self/oom_score_adj; exec nice -n 10 "$B" -b -t 2 "$@" ) &
P=$!; PEAK=0
while kill -0 $P 2>/dev/null; do
  R=$(ps -o rss= -p $P 2>/dev/null | tr -d ' '); [ -n "$R" ] && [ "$R" -gt "$PEAK" ] && PEAK=$R
  A=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)
  if [ "$A" -lt "$MIN" ]; then echo "WATCHDOG: MemAvailable ${A} MB < ${MIN} MB, killing Blender (pid $P)"; kill -9 $P; fi
  sleep 0.5
done
wait $P; RC=$?
echo "BL_EXIT=$RC PEAK_RSS_MB=$((PEAK/1024))"
exit $RC
