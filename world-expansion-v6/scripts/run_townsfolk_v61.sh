#!/bin/bash
# v6.1 townsfolk pass (Watcher fix 4 + v6 re-skin regression), one Blender job at a time (nice 15, 2 threads)
cd "$(dirname "$0")/.." || exit 1
B=/workspace/tools/blender/current/blender
for N in ${@:-GirlPinafore WomanBonnet GentlemanTopHat BoyCap DockWorker FishermanKnit FishermanOilskin SailorStriped}; do
  nice -n 15 $B -b work/src_v6/$N.blend -t 2 --factory-startup -P scripts/townsfolk_v61.py -- $N $PWD export=1 > work/logs/tf61_$N.log 2>&1
  nice -n 15 $B -b work/src/$N.blend -t 2 --factory-startup -P scripts/stretch_probe_v61.py -- $N 2>&1 | grep STRETCH >> work/logs/tf61_$N.log
  echo "$N $(grep -E '^EXPORTED|Traceback' work/logs/tf61_$N.log | cut -c1-200)"
done
