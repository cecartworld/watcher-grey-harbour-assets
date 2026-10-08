#!/bin/bash
# copy the deliverables into the TEMP project (layout = res://townsfolk_v5/ as for godot-pier), import, simulate
cd "$(dirname "$0")" || exit 1
V5=../..
cp $V5/routes_v5.json $V5/personalities.json townsfolk_v5/
cp $V5/godot/*.gd townsfolk_v5/godot/
[ -f $V5/godot/townsfolk_example.tscn ] && cp $V5/godot/townsfolk_example.tscn townsfolk_v5/godot/
for f in $V5/townsfolk/*.glb; do cmp -s "$f" townsfolk_v5/townsfolk/$(basename $f) || cp "$f" townsfolk_v5/townsfolk/; done
G=/workspace/tools/godot/godot
nice -n 15 $G --headless --path . --import > import.log 2>&1
SIM=${1:-300}; OUT=${2:-sim_report.json}
nice -n 15 $G --headless --path . --fixed-fps 60 -s test_sim.gd -- $SIM $OUT $3 > run_${OUT%.json}.log 2>&1
echo "exit $?"
