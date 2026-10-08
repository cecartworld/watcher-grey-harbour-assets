#!/usr/bin/env bash
# v2: encode work/frames_v2 to H.264, build the v2 contact sheet, render the v2 hero still (v1 files untouched).
set -euo pipefail
cd "$(dirname "$0")/.."
B=/workspace/tools/blender/current/blender
ffmpeg -y -loglevel error -framerate 24 -i work/frames_v2/f_%04d.png \
  -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p -profile:v high -movflags +faststart \
  -metadata title="The Watcher of Grey Harbour - harbour walk v2 (ashen skin, the Pier Thing)" watcher-harbour-walk-v2.mp4
python3 scripts/contact_sheet.py work/frames_v2 watcher-harbour-walk-contact-sheet-v2.png
$B -b harbour-set-v2.blend -P scripts/hero_still.py -- 132 32 "$PWD/watcher-harbour-hero-v2.png" | grep HERO
ffprobe -v error -show_entries stream=codec_name,profile,width,height,r_frame_rate,nb_frames,pix_fmt -show_entries format=duration -of compact watcher-harbour-walk-v2.mp4
