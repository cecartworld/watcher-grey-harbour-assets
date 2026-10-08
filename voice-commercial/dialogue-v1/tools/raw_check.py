import json, glob, os, sys, soundfile as sf, numpy as np
L = {l["id"]: " ".join(l["text"].split()) for l in json.load(open(sys.argv[1]))}
for f in sorted(glob.glob(sys.argv[2] + "/*.wav"), key=os.path.getmtime):
    if f.endswith(".tmp.wav"): continue
    i = os.path.basename(f)[:-4]; y, sr = sf.read(f); d = len(y) / sr
    print(f"{i:22s} {len(L[i]):4d}ch {d:6.2f}s raw {len(L[i])/d:5.1f}cps paced~{len(L[i])/(d/0.87):5.1f} peak {20*np.log10(np.abs(y).max()+1e-9):6.1f}dB")
