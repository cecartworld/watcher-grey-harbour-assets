#!/bin/bash
# Build all 8 v5 townsfolk ONE Blender job at a time (nice 15, 2 threads), then a workbench clip sheet of each.
cd "$(dirname "$0")/.." || exit 1
B=/workspace/tools/blender/current/blender
NAMES=${@:-"FishermanOilskin FishermanKnit SailorStriped DockWorker GentlemanTopHat WomanBonnet GirlPinafore BoyCap"}
for N in $NAMES; do
  nice -n 15 $B -b ../world-expansion-v4/work/townsfolk_src/$N.blend -t 2 --factory-startup --python-exit-code 1 -P scripts/build_townsfolk_v5.py -- $N $PWD > work/logs/build_$N.log 2>&1
  echo "$N build exit $? $(grep -E '^EXPORTED' work/logs/build_$N.log | cut -c1-220)"
  nice -n 15 $B -b work/src/$N.blend -t 2 --factory-startup -P scripts/check_clips.py -- $PWD/work/test/cc_$N.png "" 6 > work/logs/cc_$N.log 2>&1
  python3 scripts/stitch_sheet.py work/test/cc_$N.png.json > /dev/null
done
