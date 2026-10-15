#!/usr/bin/env bash
# Scripted walk + conversation under a virtual X display, written with Godot's Movie Maker,
# then encoded to H.264 with ffmpeg. Screenshots land in docs/screenshots/.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-/workspace/tools/godot/godot}
OUT=${OUT:-docs}
FPS=${FPS:-24}
mkdir -p "$OUT/screenshots" /tmp/watcher-pier-movie
rm -f /tmp/watcher-pier-movie/gameplay.avi
LP_NUM_THREADS=${LP_NUM_THREADS:-4} xvfb-run -a -s "-screen 0 1280x720x24" \
  "$GODOT" --path . --rendering-driver opengl3 --resolution 1280x720 \
  --write-movie /tmp/watcher-pier-movie/gameplay.avi --fixed-fps "$FPS" \
  -- ${MODE:---autopilot} --shots="$PWD/$OUT/screenshots" "$@"
ffmpeg -y -loglevel error -i /tmp/watcher-pier-movie/gameplay.avi \
  -c:v libx264 -preset slow -crf 21 -pix_fmt yuv420p -c:a aac -b:a 96k -movflags +faststart \
  "$OUT/${VIDEO:-watcher-pier-gameplay.mp4}"
ls -la "$OUT" "$OUT/screenshots"
