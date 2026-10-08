#!/usr/bin/env bash
# Grey Harbour v3 world expansion - whole pipeline (CPU box, ~6 min; renders are 960x540 / 12 TAA samples).
# Reads ../polyfork-harbour/harbour-set-v2.blend and ../polyfork-harbour/harbour-set.glb READ-ONLY; writes only into this folder.
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender
N="nice -n 15"
# 0. FREE Polyfork GLBs, public CDN, no key/account (ids in SOURCES.md / polyfork/meta)
for f in polyfork/meta/*-*.json; do id=$(basename "$f" .json); case $id in kit-*|free_*|fa*|kits|want_ids) continue;; esac
  [ -s polyfork/$id.glb ] || curl -sfL -o polyfork/$id.glb https://polyfork.dev/cdn/$id.glb; done
# 1. build: open v2, add the town, save as harbour-world-v3.blend (also writes work/sources_used_v3.json)
$N $B -b ../polyfork-harbour/harbour-set-v2.blend -t 2 -P scripts/build_world_v3.py -- "$PWD/harbour-world-v3.blend"
$N $B -b harbour-world-v3.blend -t 1 -P scripts/check_v3.py
# 2. game GLBs (restyle baked into COLOR_0, same as v2's export_set.py)
$N $B -b harbour-world-v3.blend -t 2 -P scripts/export_v3.py -- "$PWD/harbour-world-v3.glb" Harbour,SetDressing,Landmarks,Expansion
$N $B -b harbour-world-v3.blend -t 2 -P scripts/export_v3.py -- "$PWD/harbour-world-v3-expansion.glb" Expansion
# 3. verify: tri counts + origin/scale check against v2's harbour-set.glb -> work/verify_v3.json
$N $B -b -t 2 -P scripts/verify_v3.py -- ../polyfork-harbour/harbour-set.glb harbour-world-v3.glb harbour-world-v3-expansion.glb work/verify_v3.json
# 4. previews (camera, png, fog density, w, h, samples, frame, ink fade distance)
$N $B -b harbour-world-v3.blend -t 2 -P scripts/render_preview.py -- PreviewCam_Wide   "$PWD/preview-v3-wide-establishing.png" 0.012 960 540 12 132 110
$N $B -b harbour-world-v3.blend -t 2 -P scripts/render_preview.py -- PreviewCam_Street "$PWD/preview-v3-street-level.png"      0.034 960 540 12 132 40
$N $B -b harbour-world-v3.blend -t 2 -P scripts/render_preview.py -- PreviewCam_Water  "$PWD/preview-v3-from-water.png"        0.02  960 540 12 132 70
# 5. docs table
python3 scripts/make_sources_md.py
