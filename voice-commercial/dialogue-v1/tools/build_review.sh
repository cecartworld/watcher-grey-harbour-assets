#!/bin/bash
# Review MP3: every game .ogg in lines.json order, 0.8 s between lines.
set -euo pipefail
LINES=$1; OGG=$2; OUT=$3; T=$(mktemp -d)
ffmpeg -loglevel error -y -f lavfi -i anullsrc=r=24000:cl=mono -t 0.8 -c:a pcm_s16le "$T/gap.wav"
python3 -c "import json,sys; [print(l['id']) for l in json.load(open(sys.argv[1]))]" "$LINES" | while read id; do
  ffmpeg -loglevel error -y -i "$OGG/$id.ogg" -ar 24000 -ac 1 -c:a pcm_s16le "$T/$id.wav"
  echo "file '$T/$id.wav'" >> "$T/list.txt"; echo "file '$T/gap.wav'" >> "$T/list.txt"
done
nice ffmpeg -loglevel error -y -f concat -safe 0 -i "$T/list.txt" -ac 1 -c:a libmp3lame -q:a 2 "$OUT"
rm -rf "$T"; ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT"
