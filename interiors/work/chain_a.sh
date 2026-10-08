#!/bin/bash
V6=/workspace/watcher-grey-harbour/world-expansion-v6; I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; G=/workspace/tools/godot/godot; W=$I/work/run_when_free.sh
$I/work/v3_pipeline.sh > $I/work/v3_pipeline.log 2>&1
echo "[$(date +%T)] nipper bake"
cd $V6; $W $B -b --factory-startup -t 2 -P scripts/nipper_scale_v62.py > work/nipper62/bake.log 2>&1; grep "ARM\|ACTIONS\|NLA\|ROOT\|dims\|KEYS\|NIPPER62\|Error" work/nipper62/bake.log | cut -c1-600
cp bureau/crabs/BureauCrab_Nipper.glb work/nipper62/proj/crabs/
cd work/nipper62/proj; $W $G --headless --path . --import > import.log 2>&1 || true; $W timeout 300 $G --headless --path . --script test_lunch.gd > run.log 2>&1 || true; grep NIPPER62 run.log
echo "[$(date +%T)] psy render"
cd $V6/work/psy62/proj; $W $G --headless --path . --import > import.log 2>&1 || true
$W timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" $G --rendering-driver opengl3 --path . --script render_test.gd > run.log 2>&1 || true; grep "PSY62\|ERROR" run.log | head -5
echo "[$(date +%T)] done"
