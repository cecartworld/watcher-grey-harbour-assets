#!/usr/bin/env bash
# Record the voice demo (tools/watcher_tts + res://voice/voice_demo.gd) with Godot's Movie Maker, audio included
# (Watcher voice, music with ducking, ambience, footsteps), then encode to H.264/AAC.
# Needs: the TTS server (tools/watcher_tts/start_tts.sh) and Ollama running, xvfb-run, ffmpeg.
# Movie Maker runs on game time, so the "draws breath" wait in the video is shorter than the real wall-clock
# wait; real latencies are printed as [voice] / [voice_demo] lines in the log.
set -euo pipefail
cd "$(dirname "$0")/../.."
GODOT=${GODOT:-/workspace/tools/godot/godot}
OUT=${OUT:-docs/watcher-voice-demo.mp4}
FPS=${FPS:-24}
TMP=${TMP_MOVIE:-/tmp/watcher-voice-movie}
mkdir -p "$TMP" "$(dirname "$OUT")"
rm -f "$TMP/voice.avi"
# leave some cores to the TTS and the LLM: software GL (llvmpipe) otherwise takes them all
LP_NUM_THREADS=${LP_NUM_THREADS:-3} xvfb-run -a -s "-screen 0 1280x720x24" \
  "$GODOT" --path . --rendering-driver opengl3 --resolution 1280x720 \
  --write-movie "$TMP/voice.avi" --fixed-fps "$FPS" \
  -- --voice_demo "$@" 2>&1 | tee "$TMP/voice-demo.log"
ffmpeg -y -loglevel error -i "$TMP/voice.avi" \
  -c:v libx264 -preset medium -crf 22 -pix_fmt yuv420p -c:a aac -b:a 128k -movflags +faststart "$OUT"
ls -la "$OUT"
