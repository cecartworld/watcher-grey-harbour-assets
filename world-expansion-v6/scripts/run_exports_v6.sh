#!/bin/bash
# v6 exports, one Blender job at a time (nice 15, 2 threads)
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender; N="nice -n 15"; F="--factory-startup --python-exit-code 1"
mkdir -p work/logs
E() { $N $B -b $F harbour-world-v6.blend -t 2 -P scripts/export_v6.py -- "$@" 2>&1 | grep -E "EXPORT|Error|Traceback" ; }
[ -n "${ONLY:-}" ] || ONLY="world cols exp kit bureau"
for j in $ONLY; do case $j in
 world)  E "$PWD/harbour-world-v6.glb" Harbour,SetDressing,Landmarks,Expansion,V4,V5,V6 empties=1 ;;
 cols)   E "$PWD/harbour-world-v6-colliders.glb" V4_Colliders,V5_Colliders,V6_Colliders ;;
 exp)    E "$PWD/harbour-world-v6-expansion.glb" Expansion,V4_Fronts,V4_Paving,V4_BeachBooth,V4_Fixes,V5_Pier,V5_BeachFixes,V5_Bureau,V5_Slots,V6_Tavern,V6_Fixes,V61_Arcade,V61_PierShack empties=1 ;;
 kit)    E "$PWD/pier_kit_v6.glb" V5_PierKit_Library prefix=0 ;;
 bureau) mkdir -p bureau && E "$PWD/bureau/bureau_of_sand.glb" V5_Bureau prefix=0 relative=BUREAU_OF_SAND ;;   # v6.1: no colliders (the world colliders GLB is canonical)
esac; done
