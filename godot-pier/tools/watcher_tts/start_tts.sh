#!/bin/bash
# Start the local Watcher-voice TTS server (OmniVoice clone via the VoiceStudio venv, CPU only).
# Usage: tools/watcher_tts/start_tts.sh [--port 8765] [--num-step 16] [--dtype float16] ...
# Env: WATCHER_TTS_PORT, WATCHER_TTS_STEPS, WATCHER_TTS_DTYPE, WATCHER_TTS_THREADS, VOICESTUDIO_ROOT
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
VS="${VOICESTUDIO_ROOT:-/workspace/VoiceStudio}"
exec "$VS/.venv/bin/python" "$HERE/watcher_tts_server.py" "$@"
