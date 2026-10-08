#!/bin/bash
# v3 brightness pass: rebuild both interiors, before (v2 tavern / v1 times blends) + after previews at the same cameras, walkers
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; G=/workspace/tools/godot/godot; W=$I/work/run_when_free.sh; cd $I
mkdir -p glb/compare
echo "[$(date +%T)] build tavern"; $W $B -b -t 2 --factory-startup --python scripts/build_int_tavern.py > work/v3_build_tavern.log 2>&1; grep "TRIS\|DENSIFY" work/v3_build_tavern.log
echo "[$(date +%T)] build times"; $W $B -b -t 2 --factory-startup --python scripts/build_int_times.py > work/v3_build_times.log 2>&1; grep "TRIS\|DENSIFY" work/v3_build_times.log
TAV=("INT_TAVERN_Cam_Entrance 17 INT_TAVERN_preview" "-1.5,1.6,36.0,4.5,1.2,37.6 17 INT_TAVERN_preview_b" "0.3,1.6,39.3,-0.4,1.3,34.5 16 INT_TAVERN_preview_c")
TIM=("15.0,1.6,27.15,12.2,1.3,30.2 17 INT_TIMES_preview" "16.0,1.65,30.75,12.2,0.9,32.9 16 INT_TIMES_preview_b" "16.2,1.7,33.6,11.5,1.9,30.0 16 INT_TIMES_preview_c" "12.2,1.55,28.9,8.95,1.5,28.4 18 INT_TIMES_preview_d" "9.7,1.7,33.3,15.5,1.3,31.0 16 INT_TIMES_preview_e")
r(){ $W $B -b -t 2 $1 --python scripts/render_interior_v6.py -- $2 $3 $4 960 540 0.015 > /dev/null 2>&1; echo "  $(basename $2)"; }
echo "[$(date +%T)] previews"
for c in "${TAV[@]}"; do set -- $c; r blend/INT_TAVERN.blend $I/glb/$3.png $1 $2; done
for c in "${TIM[@]}"; do set -- $c; r blend/INT_TIMES.blend $I/glb/$3.png $1 $2; done
echo "[$(date +%T)] walkers"
T=$I/work/godot_int_test; cp glb/INT_TAVERN.glb glb/INT_TAVERN_signs_atlas.png glb/INT_TIMES.glb glb/INT_TIMES_atlas.png $T/assets/
cd $T; $W $G --headless --path . --import > import_v3.log 2>&1 || true
$W timeout 600 $G --headless --path . --script test_tavern_walker.gd > run_tav_v3.log 2>&1 || true; python3 -c "import json;d=json.load(open('tavern_walker_report.json'));print(sum(1 for v in d.values() if isinstance(v,dict) and v['pass']),'/',sum(1 for v in d.values() if isinstance(v,dict)))" | sort | uniq -c
$W timeout 600 $G --headless --path . --script test_times_walker.gd > run_times_v3.log 2>&1 || true; python3 -c "import json;d=json.load(open('times_walker_report.json'));print(sum(1 for v in d.values() if isinstance(v,dict) and v['pass']),'/',sum(1 for v in d.values() if isinstance(v,dict)))" | sort | uniq -c
cp tavern_walker_report.json $I/glb/INT_TAVERN_walker_report.json; cp times_walker_report.json $I/glb/INT_TIMES_walker_report.json
echo "[$(date +%T)] done"
