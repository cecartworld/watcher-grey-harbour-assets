#!/bin/bash
# v6 TEMP sim: copies the v6 deliverables (routes, controller, townsfolk GLBs) in, imports, runs test_sim_v6.gd
# usage: run_sim_v6.sh <seconds> <out.json> <res://assets/colliders.glb> [flat|noflat]
cd "$(dirname "$0")" || exit 1
V6=../..
cp $V6/routes_v6.json townsfolk_v5/routes_v5.json 2>/dev/null || true
[ -d $V6/godot ] && for f in npc_controller.gd townsfolk_manager.gd; do [ -f $V6/godot/$f ] && cp $V6/godot/$f townsfolk_v5/godot/; done
for f in $V6/townsfolk/*.glb; do [ -f "$f" ] && { cmp -s "$f" townsfolk_v5/townsfolk/$(basename $f) || cp "$f" townsfolk_v5/townsfolk/; }; done
G=/workspace/tools/godot/godot
nice -n 15 $G --headless --path . --import > import_v6.log 2>&1
nice -n 15 $G --headless --path . --fixed-fps 60 -s test_sim_v6.gd -- $1 $2 $3 $4 > run_${2%.json}.log 2>&1
echo "exit $?"
