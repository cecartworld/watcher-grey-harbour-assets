#!/bin/bash
# Grey Harbour v4: the whole pipeline, in order. ONE Blender job at a time, nice 15, 2 threads (the box also runs
# llama-server, TTS and Godot). Previews wait for >= 3.6 GB free RAM (a render peaks at ~3.2 GB RSS).
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender; N="nice -n 15"; F="--factory-startup --python-exit-code 1"
for f in polyfork/meta/*-*.json; do id=$(basename "$f" .json); case $id in free_*) continue;; esac
  [ -s polyfork/$id.glb ] || curl -sfL -o polyfork/$id.glb https://polyfork.dev/cdn/$id.glb; done
# world: v3 blend (read-only) -> v4 blend
$N $B -b $F ../world-expansion/harbour-world-v3.blend -t 2 -P scripts/v4_step1_colliders.py -- "$PWD/harbour-world-v4.blend"
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/v4_step2_fronts.py
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/v4_step3_beach_booth.py
# routes from the collider walk map
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/dump_walkmap.py -- work/walkmap.json
python3 scripts/plan_routes.py
python3 scripts/walkmap_png.py work/walkmap.json work/routes_beach.png work/routes_planned.json 12 48 -38 -14
python3 scripts/walkmap_png.py work/walkmap.json work/routes_town.png work/routes_planned.json -48 18 -56 -2
# townsfolk (MPFB must load: no --factory-startup there)
scripts/build_all_townsfolk.sh
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/v4_step4_townsfolk.py
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/v4_step5_cams.py
# exports + checks
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/export_v4.py -- "$PWD/harbour-world-v4.glb" Harbour,SetDressing,Landmarks,Expansion,V4
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/export_v4.py -- "$PWD/harbour-world-v4-colliders.glb" V4_Colliders
$N $B -b $F harbour-world-v4.blend -t 2 -P scripts/export_v4.py -- "$PWD/harbour-world-v4-expansion.glb" Expansion,V4_Fronts,V4_Paving,V4_BeachBooth,V4_Fixes
$N $B -b $F -t 2 -P scripts/verify_v4.py -- ../polyfork-harbour/harbour-set.glb ../world-expansion/harbour-world-v3.glb harbour-world-v4.glb harbour-world-v4-colliders.glb townsfolk work/verify_v4.json
# optional headless Godot import check in a TEMP project (never godot-pier)
T=work/godot_test; mkdir -p $T/assets; cp harbour-world-v4-colliders.glb townsfolk/*.glb townsfolk/waypoints.json $T/assets/; cp scripts/godot_import_test.gd $T/test.gd
[ -f $T/project.godot ] || printf 'config_version=5\n\n[application]\nconfig/name="gh-v4-import-test"\nconfig/features=PackedStringArray("4.7", "GL Compatibility")\n\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n' > $T/project.godot
$N /workspace/tools/godot/godot --headless --path $T --import >/dev/null 2>&1 || true
$N /workspace/tools/godot/godot --headless --path $T --script res://test.gd > $T/run.log 2>&1 || true
# previews, one at a time
waitmem() { for i in $(seq 1 60); do [ "$(free -m | awk 'NR==2{print $7}')" -gt 3600 ] && return; sleep 10; done; }
waitmem; $N $B -b $F harbour-world-v4.blend -t 2 -P scripts/render_preview.py -- PreviewCam_BeachBooth "$PWD/preview-v4-beach-booth.png" 0.024 960 540 8 1 45 0.6
waitmem; $N $B -b $F harbour-world-v4.blend -t 2 -P scripts/render_preview.py -- PreviewCam_Townsfolk "$PWD/preview-v4-townsfolk-beach.png" 0.022 960 540 8 337 45 0.6
waitmem; $N $B -b $F harbour-world-v4.blend -t 2 -P scripts/render_preview.py -- PreviewCam_Fronts "$PWD/preview-v4-street-fronts.png" 0.022 960 540 8 121 50 0.6
waitmem; $N $B -b $F harbour-world-v4.blend -t 2 -P scripts/render_preview.py -- PreviewCam_Wide "$PWD/preview-v4-wide.png" 0.012 960 540 8 121 110 0.3
python3 scripts/make_sources_md_v4.py
