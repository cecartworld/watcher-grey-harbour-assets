#!/usr/bin/env bash
# Full pipeline for the Watcher pier walk (CPU box, ~75 min total, almost all of it the EEVEE render).
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender
mkdir -p mocap work/frames
# 0. mocap: CMU subject 91 trial 14 "DepressedWalk", cgspeed/Hahne BVH conversion (GitHub mirror)
[ -f mocap/91_14.bvh ] || curl -sL -o mocap/91_14.bvh https://raw.githubusercontent.com/una-dinosauria/cmu-mocap/master/data/091/91_14.bvh
# 1. retarget onto the MPFB game_engine rig (source frames 1580-2325 @120 fps -> 150 frames @24 fps)
$B -b ../3d-mpfb/watcher-mpfb.blend -P scripts/retarget_walk.py -- mocap/91_14.bvh 1580 150 work/char_anim.blend
# 2. game exports (GLB + FBX, root-motion walk + in-place loop)
$B -b work/char_anim.blend -P scripts/export_game.py -- "$PWD"
# 3. pier, fog, lantern, camera, EEVEE settings -> watcher-walk.blend
$B -b work/char_anim.blend -P scripts/build_pier_scene.py -- "$PWD/watcher-walk.blend" 100 10
# 4. render 1080x1920 frames (~27 s/frame)
$B -b watcher-walk.blend -s 1 -e 150 -a
# 5. H.264 + contact sheet
scripts/finish_video.sh
