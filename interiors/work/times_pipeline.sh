#!/bin/bash
set -e
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; G=/workspace/tools/godot/godot; W=$I/work/run_when_free.sh
cd $I
echo "[$(date +%T)] build"; $W $B -b -t 2 --factory-startup --python scripts/build_int_times.py > work/times_build.log 2>&1; grep TRIS work/times_build.log
echo "[$(date +%T)] doorcheck"; $W $B -b -t 2 blend/INT_TIMES.blend --python scripts/door_check_times.py > work/times_doorcheck.log 2>&1; grep -c DOORCHECK work/times_doorcheck.log
T=$I/work/godot_int_test; cp glb/INT_TIMES.glb glb/INT_TIMES_atlas.png $T/assets/
cd $T; echo "[$(date +%T)] import"; $W $G --headless --path . --import > import_times.log 2>&1 || true
echo "[$(date +%T)] walker"; $W timeout 600 $G --headless --path . --script test_times_walker.gd > run_times.log 2>&1 || true
grep -o '"pass":[a-z]*' run_times.log | sort | uniq -c
cp times_walker_report.json $I/glb/INT_TIMES_walker_report.json
echo "[$(date +%T)] done"
