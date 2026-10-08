#!/bin/bash
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; G=/workspace/tools/godot/godot; W=$I/work/run_when_free.sh; cd $I
$W $B -b -t 2 --factory-startup --python scripts/build_int_times.py > work/v3_build_times.log 2>&1; grep "TRIS\|DENSIFY" work/v3_build_times.log
TIM=("15.0,1.6,27.15,12.2,1.3,30.2 17 INT_TIMES_preview" "16.0,1.65,30.75,12.2,0.9,32.9 16 INT_TIMES_preview_b" "16.2,1.7,33.6,11.5,1.9,30.0 16 INT_TIMES_preview_c" "12.2,1.55,28.9,8.95,1.5,28.4 18 INT_TIMES_preview_d" "9.7,1.7,33.3,15.5,1.3,31.0 16 INT_TIMES_preview_e")
for c in "${TIM[@]}"; do set -- $c; $W $B -b -t 2 blend/INT_TIMES.blend --python scripts/render_interior_v6.py -- $I/glb/$3.png $1 $2 960 540 0.015 > /dev/null 2>&1; echo " $3"; done
T=$I/work/godot_int_test; cp glb/INT_TIMES.glb glb/INT_TIMES_atlas.png $T/assets/
cd $T; $W $G --headless --path . --import > import_v3.log 2>&1 || true
$W timeout 600 $G --headless --path . --script test_times_walker.gd > run_times_v3.log 2>&1 || true; grep -o '"pass":[a-z]*' times_walker_report.json | sort | uniq -c
cp times_walker_report.json $I/glb/INT_TIMES_walker_report.json
cd $I; python3 scripts/make_compare_sheets.py
