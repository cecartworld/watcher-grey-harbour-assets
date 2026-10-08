#!/usr/bin/env bash
# Encode the rendered PNG frames to H.264, build the 6-frame contact sheet, render the hero still.
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender
ffmpeg -y -loglevel error -framerate 24 -i work/frames/f_%04d.png \
  -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p -profile:v high -movflags +faststart \
  -metadata title="The Watcher of Grey Harbour - harbour walk (Polyfork set)" watcher-harbour-walk.mp4
python3 scripts/contact_sheet.py
$B -b harbour-set.blend -P scripts/hero_still.py -- 132 32 "$PWD/watcher-harbour-hero.png" | grep HERO
ffprobe -v error -show_entries stream=codec_name,profile,width,height,r_frame_rate,nb_frames,pix_fmt -show_entries format=duration -of compact watcher-harbour-walk.mp4
