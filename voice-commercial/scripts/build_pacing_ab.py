"""Pacing A/B: the approved original (loudness-matched only), then Version A (0.92x), B (0.87x), C (0.82x),
each introduced by a spoken label (Piper en_US-john-medium) + tone, and playing the 4 test lines with 1.2 s between."""
import os, subprocess
VC = "/workspace/watcher-grey-harbour/voice-commercial"; Q = f"{VC}/qwen-pacing"; T = f"{Q}/ab-tmp"; os.makedirs(T, exist_ok=True)
def ff(*a): subprocess.run(["nice", "ffmpeg", "-loglevel", "error", "-y", "-threads", "1", *a], check=True)
def norm(src, dst, lufs): ff("-i", src, "-af", f"loudnorm=I={lufs}:TP=-1.5:LRA=11,aresample=24000", "-ac", "1", "-ar", "24000", dst)
ff("-f", "lavfi", "-i", "sine=frequency=880:duration=0.18", "-af", "volume=0.25,afade=t=out:st=0.12:d=0.06", "-ar", "24000", "-ac", "1", f"{T}/tone.wav")
for n, d in (("s04", 0.4), ("s12", 1.2), ("s20", 2.0)):
    ff("-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", str(d), f"{T}/{n}.wav")
LINES = ["L1-watcher-receipts", "L2-watcher-bureau", "L3-pier-pirate", "L4-long"]
SETS = [("First_the_approved_origi", f"{VC}/samples/qwen3tts-1.7b", True), ("Version_A_a_touch_slower", f"{Q}/pace-A-0.92", False),
        ("Version_B_slower", f"{Q}/pace-B-0.87", False), ("Version_C_slowest", f"{Q}/pace-C-0.82", False)]
seq = []
for lab, d, needs_norm in SETS:
    norm(f"{Q}/ab-labels/{lab}.wav", f"{T}/{lab}.wav", -20)
    seq += [f"{T}/{lab}.wav", f"{T}/s04.wav", f"{T}/tone.wav", f"{T}/s04.wav"]
    for lid in LINES:
        src = f"{d}/{lid}.wav"
        if needs_norm: norm(src, f"{T}/orig-{lid}.wav", -18); src = f"{T}/orig-{lid}.wav"
        else:  # already -18 LUFS; just make sure it's 24 kHz mono
            ff("-i", src, "-ac", "1", "-ar", "24000", f"{T}/{os.path.basename(d)}-{lid}.wav"); src = f"{T}/{os.path.basename(d)}-{lid}.wav"
        seq += [src, f"{T}/s12.wav"]
    seq += [f"{T}/s20.wav"]
open(f"{T}/list.txt", "w").write("".join(f"file '{p}'\n" for p in seq))
ff("-f", "concat", "-safe", "0", "-i", f"{T}/list.txt", "-c:a", "libmp3lame", "-q:a", "2", f"{Q}/watcher-qwen-pacing-AB.mp3")
print("ok")
