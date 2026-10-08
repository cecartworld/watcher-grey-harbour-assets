#!/usr/bin/env bash
# Whole Polyfork harbour pipeline (CPU box; ~85 min, nearly all of it the EEVEE render).
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender
# 0. FREE Polyfork assets, public CDN, no key (ids in SOURCES.md)
for id in mooring-post-2b83a4 barrel-8d63c4 cargo-crate-9afc44 cargo-sack-3cd3ab dock-lantern-post-5e58a4 drying-net-rack-93ec3b \
          bottle-ca0f79 sailboat-3ee283 dive-marker-buoy-21beb7 beach-hut-fc7649 sea-stack-369791; do
  [ -f polyfork/$id.glb ] || curl -sfL -o polyfork/$id.glb https://polyfork.dev/cdn/$id.glb
done
# 1. dress the pier: import, reshape, restyle, landmarks, camera, compositor -> harbour-set.blend (packed)
$B -b ../rig-walk/watcher-walk.blend -P scripts/build_harbour.py -- "$PWD/harbour-set.blend" 100 8
# 2. game GLB of the set only (restyle baked into COLOR_0) + re-import check
$B -b harbour-set.blend -P scripts/export_set.py -- "$PWD/harbour-set.glb"
$B -b -P scripts/verify_glb.py -- "$PWD/harbour-set.glb"
# 3. render 150 frames 1080x1920 (~33 s/frame)
$B -b harbour-set.blend -s 1 -e 150 -a
# 4. H.264, contact sheet, hero still
scripts/finish_video.sh
