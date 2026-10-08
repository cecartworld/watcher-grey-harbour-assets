"""dialogue-v1 finalize: paced <id>.wav (-18 LUFS, from qwen_pace.py) -> game .ogg (mono Vorbis q5, -16 LUFS,
true peak <= -1.5 dBTP, ~0.15 s lead/tail) + QA rows. usage (eval-venv):
  finalize.py --lines lines.json --in-dir dialogue-v1 --ogg-dir <dir> [--ids a,b] [--qa qa.json]"""
import argparse, json, os, subprocess, tempfile
import numpy as np, soundfile as sf, librosa, pyloudnorm as pyln
ap = argparse.ArgumentParser()
ap.add_argument("--lines", required=True); ap.add_argument("--in-dir", required=True); ap.add_argument("--ogg-dir", required=True)
ap.add_argument("--ids", default=""); ap.add_argument("--qa", default="")
ap.add_argument("--lufs", type=float, default=-16.0); ap.add_argument("--tp", type=float, default=-1.5)
ap.add_argument("--pad", type=float, default=0.15); ap.add_argument("--q", default="5")
a = ap.parse_args(); os.makedirs(a.ogg_dir, exist_ok=True)
SR = 24000; meter = pyln.Meter(SR)
def ff(*args): subprocess.run(["nice", "ffmpeg", "-loglevel", "error", "-y", "-threads", "1", *args], check=True)
def tp_db(y): return 20 * np.log10(np.max(np.abs(librosa.resample(y, orig_sr=SR, target_sr=SR * 4))) + 1e-12)
def edges(y, top_db=48):
    hop = 120; rms = librosa.feature.rms(y=y, frame_length=480, hop_length=hop, center=True)[0]
    db = 20 * np.log10(rms + 1e-9); on = np.where(db > db.max() - top_db)[0]
    if not len(on): return 0, len(y)
    return max(0, on[0] * hop - 240), min(len(y), on[-1] * hop + 240)
def longest_gap(y, top_db=45):
    hop = 120; rms = librosa.feature.rms(y=y, frame_length=480, hop_length=hop, center=True)[0]
    q = 20 * np.log10(rms + 1e-9) < 20 * np.log10(rms.max() + 1e-9) - top_db
    best = run = 0
    s, e = edges(y); 
    for v in q[s // hop: e // hop]:
        run = run + 1 if v else 0; best = max(best, run)
    return best * hop / SR
def fade(x, n, inn):
    n = min(n, len(x)); x = x.copy(); r = np.linspace(0, 1, n)
    if inn: x[:n] *= r
    else: x[-n:] *= r[::-1]
    return x
def loudnorm(y, tp_target):
    y = y * 10 ** ((a.lufs - meter.integrated_loudness(y)) / 20)
    for _ in range(4):
        if tp_db(y) <= tp_target: break
        lim = 10 ** ((tp_target - 0.3) / 20)
        with tempfile.TemporaryDirectory() as td:
            sf.write(f"{td}/i.wav", y, SR, subtype="FLOAT")
            ff("-i", f"{td}/i.wav", "-af", f"alimiter=limit={lim:.4f}:attack=1:release=60:level=disabled", "-c:a", "pcm_f32le", f"{td}/o.wav")
            y, _ = sf.read(f"{td}/o.wav", dtype="float32")
        y = y * 10 ** ((a.lufs - meter.integrated_loudness(y)) / 20)
    return y
lines = json.load(open(a.lines)); ids = set(a.ids.split(",")) if a.ids else None
rows = []
for l in lines:
    if ids and l["id"] not in ids: continue
    y, sr = sf.read(f"{a.in_dir}/{l['id']}.wav", dtype="float32"); assert sr == SR, sr
    if y.ndim > 1: y = y.mean(1)
    s, e = edges(y); core = fade(fade(y[s:e], 48, True), int(0.02 * SR), False)
    z = np.concatenate([np.zeros(int(a.pad * SR), np.float32), core, np.zeros(int(a.pad * SR), np.float32)])
    tgt = a.tp - 0.5  # headroom for Vorbis overshoot; verified on the decoded file below
    out = f"{a.ogg_dir}/{l['id']}.ogg"
    for attempt in range(3):
        zz = loudnorm(z, tgt)
        with tempfile.TemporaryDirectory() as td:
            sf.write(f"{td}/f.wav", zz, SR, subtype="FLOAT")
            ff("-i", f"{td}/f.wav", "-ac", "1", "-c:a", "libvorbis", "-q:a", a.q, f"{td}/o.ogg")
            ff("-i", f"{td}/o.ogg", "-c:a", "pcm_f32le", f"{td}/d.wav"); d, _ = sf.read(f"{td}/d.wav", dtype="float32")
            if tp_db(d) <= a.tp + 0.05 or attempt == 2:
                os.replace(f"{td}/o.ogg", out); break
        tgt -= 0.5
    if d.ndim > 1: d = d.mean(1)
    ds, de = edges(d); dur = len(d) / SR; speech = (de - ds) / SR
    cps = len(" ".join(l["text"].split())) / max(speech, 1e-3)
    row = dict(id=l["id"], chars=len(" ".join(l["text"].split())), dur_s=round(dur, 2), speech_s=round(speech, 2), cps=round(cps, 1),
               lead_s=round(ds / SR, 3), tail_s=round((len(d) - de) / SR, 3), lufs=round(float(meter.integrated_loudness(d)), 2),
               tp_dbtp=round(float(tp_db(d)), 2), peak_dbfs=round(float(20 * np.log10(np.max(np.abs(d)) + 1e-12)), 2),
               clipped_samples=int(np.sum(np.abs(d) >= 0.999)), longest_internal_gap_s=round(float(longest_gap(d)), 2))
    flags = []
    if not 8 <= cps <= 22: flags.append("cps")
    if row["lufs"] < -30 or speech < 0.3: flags.append("silent")
    if row["clipped_samples"] or row["tp_dbtp"] > a.tp + 0.1: flags.append("clip/tp")
    if row["longest_internal_gap_s"] > 1.5: flags.append("long_gap")
    row["flags"] = flags; rows.append(row); print(json.dumps(row), flush=True)
if a.qa:
    old = {r["id"]: r for r in json.load(open(a.qa))} if os.path.exists(a.qa) else {}
    old.update({r["id"]: r for r in rows}); order = [l["id"] for l in lines]
    json.dump([old[i] for i in order if i in old], open(a.qa, "w"), indent=1)
