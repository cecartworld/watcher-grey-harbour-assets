#!/bin/bash
# TEMP harness (not godot-pier): copies the v6 gull/whale deliverables in, imports, runs a test script.
# usage: run.sh <script.gd> [args...]
cd "$(dirname "$0")" || exit 1
V6=../..
cp $V6/harbour-world-v6-colliders.glb assets/ 2>/dev/null
cp $V6/gulls/seagull_v6.glb $V6/gulls/gull_food_v6.glb $V6/gull_spots.json gulls/
[ -f $V6/whale/whale_v6.glb ] && cp $V6/whale/whale_v6.glb $V6/whale_band.json gulls/ 2>/dev/null
cp $V6/piers_berths.json gulls/
cp $V6/godot/*.gd godot/
G=/workspace/tools/godot/godot
nice -n 15 $G --headless --path . --import > import.log 2>&1
S=$1; shift
nice -n 15 $G --headless --path . --fixed-fps 60 -s $S -- "$@" > run_${S%.gd}.log 2>&1
echo "exit $?"
