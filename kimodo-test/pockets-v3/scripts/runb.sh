#!/bin/bash
# Run ONE Blender job at a time on the shared box: waits while any blender process exists,
# then runs blender with the given args and records peak RSS (sampled every 0.5 s) + wall time.
# usage: runb.sh <label> <blender args...>
B=/workspace/tools/blender/blender-4.5.14-linux-x64/blender
LABEL=$1; shift
LOG=/workspace/watcher-grey-harbour/kimodo-test/pockets-v3/work/runs.tsv
while pgrep -x blender >/dev/null || pgrep -f "blender-4.5.14-linux-x64/blender" >/dev/null; do
  echo "[runb] another blender is running, waiting..."; sleep 15; done
T0=$(date +%s.%N)
"$B" "$@" &
PID=$!
PEAK=0
while kill -0 $PID 2>/dev/null; do
  R=$(awk '/VmRSS/{print $2}' /proc/$PID/status 2>/dev/null)
  [ -n "$R" ] && [ "$R" -gt "$PEAK" ] && PEAK=$R
  sleep 0.5
done
wait $PID; RC=$?
T1=$(date +%s.%N)
W=$(awk "BEGIN{print $T1 - $T0}")
printf "%s\t%s\trc=%s\twall_s=%.1f\tpeak_rss_MB=%d\n" "$(date +%H:%M:%S)" "$LABEL" "$RC" "$W" $((PEAK/1024)) | tee -a $LOG
exit $RC
