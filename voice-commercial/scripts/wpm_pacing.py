"""Words per minute per engine: words / trimmed speech span (top_db 40); articulation rate excludes pauses >=150 ms."""
import json, librosa, numpy as np, sys
lines = json.load(open("lines.json")); base = "qwen-pacing/eval"
engs = ["omnivoice", "qwen-raw", "pace-A-0.92", "pace-B-0.87", "pace-C-0.82"]
out = {}
for e in engs:
    W = S = A = 0; per = {}
    for l in lines:
        y, sr = librosa.load(f"{base}/{e}/{l['id']}.wav", sr=16000)
        iv = librosa.effects.split(y, top_db=40, frame_length=1024, hop_length=256)
        span = (iv[-1][1] - iv[0][0]) / sr
        pauses = sum((b[0] - a[1]) / sr for a, b in zip(iv[:-1], iv[1:]) if (b[0] - a[1]) / sr >= 0.15)
        n = len(l["text"].split()); W += n; S += span; A += span - pauses
        per[l["id"]] = {"words": n, "span_s": round(span, 2), "wpm": round(n / span * 60, 1), "artic_wpm": round(n / (span - pauses) * 60, 1), "pause_s": round(pauses, 2)}
    out[e] = {"wpm_overall": round(W / S * 60, 1), "artic_wpm_overall": round(W / A * 60, 1), "lines": per}
    print(e, out[e]["wpm_overall"], out[e]["artic_wpm_overall"], {k: v["wpm"] for k, v in per.items()})
json.dump(out, open("qwen-pacing/wpm.json", "w"), indent=1)
