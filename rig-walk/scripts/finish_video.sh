#!/usr/bin/env bash
# Encode the rendered PNG frames to H.264 and build the 6-frame contact sheet.
set -euo pipefail
cd "$(dirname "$0")/.."
ffmpeg -y -loglevel error -framerate 24 -i work/frames/f_%04d.png \
  -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p -profile:v high -movflags +faststart \
  -metadata title="The Watcher of Grey Harbour - pier walk" watcher-pier-walk.mp4
python3 scripts/contact_sheet.py
ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,nb_frames -show_entries format=duration -of compact watcher-pier-walk.mp4
