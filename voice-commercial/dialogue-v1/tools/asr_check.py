"""ASR check of the game .ogg files vs lines.json text (faster-whisper). usage (eval-venv):
  asr_check.py --lines lines.json --ogg-dir <dir> --out asr.json [--ids a,b] [--model small.en]"""
import argparse, json, os, re, difflib
from faster_whisper import WhisperModel
ap = argparse.ArgumentParser(); ap.add_argument("--lines", required=True); ap.add_argument("--ogg-dir", required=True)
ap.add_argument("--out", required=True); ap.add_argument("--ids", default=""); ap.add_argument("--model", default="small.en")
ap.add_argument("--threads", type=int, default=4)
a = ap.parse_args(); ids = set(a.ids.split(",")) if a.ids else None
m = WhisperModel(a.model, device="cpu", compute_type="int8", cpu_threads=a.threads)
def norm(s): return [w for w in re.sub(r"[^a-z0-9' ]", " ", s.lower().replace("-", " ")).split() if w]
def wer(ref, hyp):
    r, h = norm(ref), norm(hyp); d = list(range(len(h) + 1))
    for i in range(1, len(r) + 1):
        p, d[0] = d[0], i
        for j in range(1, len(h) + 1):
            p, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, p + (r[i - 1] != h[j - 1]))
    return d[len(h)] / max(1, len(r))
old = {r["id"]: r for r in json.load(open(a.out))} if os.path.exists(a.out) else {}
lines = json.load(open(a.lines))
for l in lines:
    if ids and l["id"] not in ids: continue
    segs, _ = m.transcribe(f"{a.ogg_dir}/{l['id']}.ogg", language="en", beam_size=5, condition_on_previous_text=False, vad_filter=False)
    hyp = " ".join(s.text.strip() for s in segs)
    ref = " ".join(l["text"].split())
    row = dict(id=l["id"], wer=round(wer(ref, hyp), 3), ref=ref, hyp=hyp); old[l["id"]] = row
    print(json.dumps(row), flush=True)
json.dump([old[l["id"]] for l in lines if l["id"] in old], open(a.out, "w"), indent=1)
