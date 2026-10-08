"""Build the A/B mp3: for each test line, the same line from every engine, each preceded by a spoken label
(Piper en_US-john-medium, public domain) and a short 880 Hz tone. Every clip is loudness-normalised to -18 LUFS
(ffmpeg loudnorm, 2-pass-ish single pass) so loudness does not bias the listening comparison. Also writes per-sample MP3s."""
import os, subprocess, json
VC = "/workspace/watcher-grey-harbour/voice-commercial"
L = f"{VC}/ab/labels"
ENGINES = [("omnivoice", "One_OmniVoice_the_current_voic"), ("qwen3tts-1.7b", "Two_Qwen_3_T_T_S"),
           ("voxcpm15", "Three_Vox_C_P_M_1_point_5"), ("chatterbox", "Four_Chatterbox")]
LINES = [("L1-watcher-receipts", "Line_one"), ("L2-watcher-bureau", "Line_two"),
         ("L3-pier-pirate", "Line_three"), ("L4-long", "Line_four_the_long_line")]
tmp = f"{VC}/ab/tmp"; os.makedirs(tmp, exist_ok=True)
def ff(*a): subprocess.run(["nice", "ffmpeg", "-loglevel", "error", "-y", "-threads", "1", *a], check=True)
def norm(src, dst, lufs=-18):
    ff("-i", src, "-af", f"loudnorm=I={lufs}:TP=-1.5:LRA=11,aresample=24000", "-ac", "1", "-ar", "24000", dst)
ff("-f", "lavfi", "-i", "sine=frequency=880:duration=0.18", "-af", "volume=0.25,afade=t=out:st=0.12:d=0.06", "-ar", "24000", "-ac", "1", f"{tmp}/tone.wav")
ff("-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", "0.35", f"{tmp}/s035.wav")
ff("-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", "0.9", f"{tmp}/s090.wav")
ff("-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", "1.6", f"{tmp}/s160.wav")
seq = []
def lab(name):
    out = f"{tmp}/lab-{name}.wav"
    if not os.path.exists(out): norm(f"{L}/{name}.wav", out, -20)
    return out
seq += [lab("A_B_comparison_Same_line_four_"), f"{tmp}/s090.wav"]
for lid, llab in LINES:
    seq += [lab(llab), f"{tmp}/s090.wav"]
    for eng, elab in ENGINES:
        src = f"{VC}/samples/{eng}/{lid}.wav"
        n = f"{tmp}/{eng}-{lid}.wav"; norm(src, n)
        seq += [lab(elab), f"{tmp}/s035.wav", f"{tmp}/tone.wav", f"{tmp}/s035.wav", n, f"{tmp}/s090.wav"]
    seq += [f"{tmp}/s160.wav"]
open(f"{tmp}/list.txt", "w").write("".join(f"file '{p}'\n" for p in seq))
ff("-f", "concat", "-safe", "0", "-i", f"{tmp}/list.txt", "-c:a", "libmp3lame", "-q:a", "2", f"{VC}/ab/watcher-AB-omnivoice-qwen3-voxcpm-chatterbox.mp3")
# per-sample mp3 copies (original loudness)
for eng in os.listdir(f"{VC}/samples"):
    for f in os.listdir(f"{VC}/samples/{eng}"):
        if f.endswith(".wav"):
            ff("-i", f"{VC}/samples/{eng}/{f}", "-c:a", "libmp3lame", "-q:a", "2", f"{VC}/samples/{eng}/{f[:-4]}.mp3")
print("ok")
