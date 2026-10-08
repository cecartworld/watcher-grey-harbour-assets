# Stage-2 cleaning of whole source clips (context helps the models), one model per process:
#   python s6_clean_clips.py sep  <MODEL> <clips.json>   -> _work/sep/<b>.wav   (vocal stem, 44.1 kHz)
#   python s6_clean_clips.py df   <LIM>   <clips.json>   -> _work/clean/<b>.wav (DeepFilterNet3, 48 kHz)
import json, os, sys, time
from common import *
import sep
mode, arg, lst = sys.argv[1], sys.argv[2], sys.argv[3]
clips = json.load(open(lst))
SEP, CLEAN = WORK + "/sep", WORK + "/clean"
t0 = time.time()
if mode == "sep":
    for i in range(0, len(clips), 20):   # batches of 20
        sep.mdx_separate([f"{SRC}/{b}.wav" for b in clips[i:i+20]], arg, SEP)
        print("sep", i + 20, "/", len(clips), round(time.time() - t0), "s", flush=True)
elif mode == "df":
    os.makedirs(CLEAN, exist_ok=True)
    for i, b in enumerate(clips):
        o = f"{CLEAN}/{b}.wav"
        if os.path.exists(o): continue
        y, sr = sf.read(f"{SEP}/{b}.wav", dtype="float32", always_2d=True)
        sf.write(o, sep.df_enhance(y.mean(1), sr, float(arg)), 48000, subtype="FLOAT")
        if i % 25 == 0: print("df", i, "/", len(clips), round(time.time() - t0), "s", flush=True)
print("done", mode, len(clips))
