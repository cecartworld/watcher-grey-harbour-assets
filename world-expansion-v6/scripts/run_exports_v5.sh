#!/bin/bash
# v5 exports, one Blender job at a time (nice 15, 2 threads)
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender; N="nice -n 15"; F="--factory-startup --python-exit-code 1"
mkdir -p work/logs
E() { $N $B -b $F harbour-world-v5.blend -t 2 -P scripts/export_v5.py -- "$@" 2>&1 | grep -E "EXPORT|Error|Traceback" ; }
E "$PWD/harbour-world-v5.glb" Harbour,SetDressing,Landmarks,Expansion,V4,V5 empties=1
E "$PWD/harbour-world-v5-colliders.glb" V4_Colliders,V5_Colliders
E "$PWD/harbour-world-v5-expansion.glb" Expansion,V4_Fronts,V4_Paving,V4_BeachBooth,V4_Fixes,V5_Pier,V5_BeachFixes,V5_Bureau,V5_Slots empties=1
E "$PWD/pier_kit_v5.glb" V5_PierKit_Library prefix=0
E "$PWD/bureau/bureau_of_sand.glb" V5_Bureau prefix=0 relative=BUREAU_OF_SAND names=COL_V5_Bureau
