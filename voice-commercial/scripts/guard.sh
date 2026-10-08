#!/bin/bash
# Run a heavy job politely: lowest OOM priority goes to US (oom_score_adj=1000, so the kernel kills this job
# before the OmniVoice server / Ollama), nice 10, and a watchdog that kills only this job if MemAvailable < 700 MB.
echo 1000 > /proc/self/oom_score_adj
nice -n 10 "$@" &
JOB=$!
( while kill -0 $JOB 2>/dev/null; do
    avail=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
    if [ "$avail" -lt 700 ]; then echo "[guard] MemAvailable ${avail} MB < 700 MB: killing job $JOB" >&2; pkill -TERM -P $JOB; kill -TERM $JOB; sleep 3; kill -KILL $JOB 2>/dev/null; fi
    sleep 2
  done ) &
wait $JOB; rc=$?
echo "[guard] exit $rc peak: see /usr/bin/time if used" >&2
exit $rc
