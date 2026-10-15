#!/usr/bin/env python3
"""Speech timing for the Watcher's voice clips -> res://dialogue/voice_timing.json.

For each res://audio/voice/watcher/<id>.ogg: its length and the spans where he is actually speaking (a simple energy
gate on 10 ms frames; pauses shorter than MIN_GAP are bridged). DialogueUI uses the spans to type each line in step
with the voice: the text holds through the pauses (the 0.45 s comma / 0.58 s full-stop gaps in Cornelius' renders)
instead of crawling along at one average speed and drifting off the speech.

Run after any re-render (test_dialogue fails when a clip's length no longer matches):
    python3 tools/dialogue/voice_timing.py            # from godot-pier/
Needs ffmpeg and numpy. Reads only; writes dialogue/voice_timing.json.
"""
import json, os, subprocess, sys
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
VOICE_DIR = os.path.join(ROOT, "audio", "voice", "watcher")
OUT = os.path.join(ROOT, "dialogue", "voice_timing.json")
SR = 24000
FRAME = 0.01
MIN_GAP = 0.22      # shorter silences are inside a phrase
MIN_SEG = 0.06
REL_DB = 36.0       # gate: this far under the loudest frame...
FLOOR_DB = -50.0    # ...but never below this


def spans(path):
    pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"],
                         check=True, capture_output=True).stdout
    x = np.frombuffer(pcm, dtype=np.int16).astype(np.float64) / 32768.0
    n = int(FRAME * SR)
    k = len(x) // n
    db = 20 * np.log10(np.sqrt((x[:k * n].reshape(k, n) ** 2).mean(1)) + 1e-9)
    on = db > max(FLOOR_DB, db.max() - REL_DB)
    segs, start = [], None
    for i, v in enumerate(on):
        if v and start is None:
            start = i
        elif not v and start is not None:
            segs.append([start * FRAME, i * FRAME])
            start = None
    if start is not None:
        segs.append([start * FRAME, k * FRAME])
    merged = []
    for s in segs:
        if merged and s[0] - merged[-1][1] < MIN_GAP:
            merged[-1][1] = s[1]
        else:
            merged.append(s)
    merged = [s for s in merged if s[1] - s[0] >= MIN_SEG]
    return len(x) / SR, [[round(a, 3), round(b, 3)] for a, b in merged]


def main():
    out = {}
    for fn in sorted(os.listdir(VOICE_DIR)):
        if fn.endswith(".ogg"):
            dur, sp = spans(os.path.join(VOICE_DIR, fn))
            out[fn[:-4]] = {"length": round(dur, 3), "speech": sp}
    with open(OUT, "w") as f:
        f.write('{\n "about": "speech spans (s) per Watcher voice clip, from tools/dialogue/voice_timing.py",\n "lines": {\n')
        items = list(out.items())
        for i, (k, v) in enumerate(items):
            f.write('  %s: %s%s\n' % (json.dumps(k), json.dumps(v, separators=(", ", ": ")), "," if i < len(items) - 1 else ""))
        f.write(" }\n}\n")
    print("%d clips -> %s" % (len(out), OUT))


if __name__ == "__main__":
    sys.exit(main())
