#!/bin/bash
# v6 townsfolk pass, one Blender job at a time (nice 15, 2 threads)
cd "$(dirname "$0")/.." || exit 1
B=/workspace/tools/blender/current/blender; V5=../world-expansion-v5-townsfolk
for N in ${@:-FishermanOilskin FishermanKnit SailorStriped DockWorker GentlemanTopHat WomanBonnet GirlPinafore BoyCap}; do
  nice -n 15 $B -b $V5/work/src/$N.blend -t 2 --factory-startup -P scripts/townsfolk_v6.py -- $N $PWD > work/logs/tf_$N.log 2>&1
  echo "$N $(grep -E '^EXPORTED|Traceback' work/logs/tf_$N.log | cut -c1-200)"
done
