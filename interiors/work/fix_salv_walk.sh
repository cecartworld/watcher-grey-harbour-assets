#!/bin/bash
set -e
I=/workspace/watcher-grey-harbour/interiors; B=/workspace/tools/blender/current/blender; G=/workspace/tools/godot/godot; W=$I/work/run_when_free.sh
cd $I
echo "[$(TZ=America/Los_Angeles date +%H:%M)] salv rebuild"
$W $B -b -t 2 --factory-startup --python scripts/build_salvoltar_figure.py > work/salv_v3.log 2>&1
grep -E "TRIS|Error|Traceback|bones|SALV|tris" work/salv_v3.log | tail -10
# arcade re-imports figure if build_int_arcade embeds path - check if arcade just references the figure GLB
# Re-run face previews from existing arcade blend after updating figure GLB on disk — need to re-link or rebuild arcade
echo "[$(TZ=America/Los_Angeles date +%H:%M)] arcade rebuild (figure)"
$W $B -b -t 2 --factory-startup --python scripts/build_int_arcade.py > work/arcade_build_oct8b.log 2>&1
grep -E "TRIS|FIG|Error|Traceback" work/arcade_build_oct8b.log | tail -6
$W python3 scripts/write_int_arcade_json.py >/dev/null 2>&1 || true
echo "[$(TZ=America/Los_Angeles date +%H:%M)] arcade face previews"
ANIM='Salvoltar_Figure_PLACEHOLDER:Salvoltar_Gaze:30' $W $B -b -t 2 blend/INT_ARCADE.blend --python scripts/render_interior_v6.py -- $I/glb/INT_ARCADE_preview_salvoltar_face.png -15.215,1.62,33.15,-15.215,1.55,34.0 26 960 540 0.015 > work/arc_face.log 2>&1
ANIM='Salvoltar_Figure_PLACEHOLDER:Salvoltar_Idle:0' $W $B -b -t 2 blend/INT_ARCADE.blend --python scripts/render_interior_v6.py -- $I/glb/INT_ARCADE_preview_f.png -15.215,1.7,32.5,-15.215,1.45,34.0 24 960 540 0.015 > work/arc_f.log 2>&1
$W $B -b -t 2 blend/INT_ARCADE.blend --python scripts/render_interior_v6.py -- $I/glb/INT_ARCADE_preview_playfields.png -12.9,1.75,28.9,-12.9,0.85,30.4 18 960 540 0.015 > work/arc_pf.log 2>&1
ls glb/INT_ARCADE_preview_salvoltar_face.png glb/INT_ARCADE_preview_playfields.png
T=$I/work/godot_int_test
cp -f glb/INT_ARCADE.glb glb/INT_ARCADE_atlas.png glb/INT_ARCADE_Salvoltar_Cabinet.glb glb/Salvoltar_Figure_PLACEHOLDER.glb $T/assets/
cp -f glb/INT_TAVERN.glb glb/INT_TAVERN_signs_atlas.png $T/assets/
cp -f glb/chars/*.glb $T/assets/chars/
cd $T
$W $G --headless --path . --import > import_oct8b.log 2>&1 || true
echo "[$(TZ=America/Los_Angeles date +%H:%M)] tavern walker v4"
$W timeout 900 $G --headless --path . --script test_tavern_walker_v4.gd > run_tav_v4.log 2>&1 || true
grep -E "TAVWALK4|Error|SCRIPT ERROR" run_tav_v4.log | tail -15
cp -f tavern_walker_report.json $I/glb/INT_TAVERN_walker_report.json || true
python3 -c "import json;d=json.load(open('tavern_walker_report.json'));print('default',d.get('default',{}).get('_summary'));print('event',d.get('event',{}).get('_summary'));print('all',d.get('all_pass'))"
echo "[$(TZ=America/Los_Angeles date +%H:%M)] arcade walker"
$W timeout 600 $G --headless --path . --script test_arcade_walker.gd > run_arc_oct8b.log 2>&1 || true
python3 -c "import json;d=json.load(open('arcade_walker_report.json'));fails=[(k,v) for k,v in d.items() if isinstance(v,dict) and 'pass' in v and not v['pass']];print(sum(1 for v in d.values() if isinstance(v,dict) and v.get('pass')),'/',sum(1 for v in d.values() if isinstance(v,dict) and 'pass' in v));print('FAILS',fails)"
cp -f arcade_walker_report.json $I/glb/INT_ARCADE_walker_report.json
cd $I
python3 scripts/patch_tavern_json_oct8.py
echo DONE
