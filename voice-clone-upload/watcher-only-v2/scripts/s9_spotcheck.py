# Spot-check the final master: whisper on random 30 s windows + sliding-window speaker check over the whole file
import json, random, os
from common import *
import torchaudio
SR = 16000
OUTD = ROOT + "/export"
y44, sr = sf.read(OUTD + "/watcher-only-clean.wav", dtype="float32")
y = torchaudio.functional.resample(torch.from_numpy(y44), sr, SR).numpy()
d = np.load(WORK + "/voiceprint_clean.npz"); E_vp, R_vp = d["ecapa"], d["rz"]
track = json.load(open(WORK + "/track.json"))
rep = {}
# 1) per-segment embeddings on the FINAL (normalized, re-decoded) audio
E, R = [], []
for tr in track:
    s = y[int(tr["start"]*SR):int(tr["end"]*SR)]; E.append(emb_ecapa(s)); R.append(emb_rz(s))
E, R = np.array(E), np.array(R)
se, sr_ = E @ E_vp, R @ R_vp
rep["segment_ecapa"] = dict(min=float(se.min()), mean=float(se.mean()), p05=float(np.percentile(se, 5)))
rep["segment_rz"] = dict(min=float(sr_.min()), mean=float(sr_.mean()), p05=float(np.percentile(sr_, 5)))
# single-speaker check: similarity of each segment to the centroid of all OTHER kept segments, + 2-cluster split
C = E.sum(0); loo = np.array([(E[i] @ ((C - E[i])/np.linalg.norm(C - E[i]))) for i in range(len(E))])
rep["leave_one_out_centroid_ecapa"] = dict(min=float(loo.min()), mean=float(loo.mean()),
                                           lowest=[(track[i]["n"], track[i]["clip"], round(float(loo[i]), 3)) for i in np.argsort(loo)[:8]])
from sklearn.cluster import AgglomerativeClustering
lab = AgglomerativeClustering(n_clusters=2, metric="cosine", linkage="average").fit_predict(E)
sizes = np.bincount(lab); small = int(np.argmin(sizes))
c0 = E[lab == 0].mean(0); c1 = E[lab == 1].mean(0)
rep["two_cluster_test"] = dict(sizes=sizes.tolist(), centroid_cos=float(c0 @ c1/np.linalg.norm(c0)/np.linalg.norm(c1)),
                               small_cluster=[(track[i]["n"], track[i]["clip"]) for i in np.where(lab == small)[0]][:20])
# 2) whisper on random 30 s windows
from faster_whisper import WhisperModel
m = WhisperModel("small.en", device="cpu", compute_type="int8", cpu_threads=4)
random.seed(1001); total = len(y)/SR
slots = random.sample(range(int(total // 30)), 6)   # 6 distinct, non-overlapping 30 s slots
wins = sorted(30*k + random.randint(0, 0) for k in slots)
rep["whisper_windows"] = []
for w in wins:
    seg = y[w*SR:(w+30)*SR]
    text = " ".join(s.text.strip() for s in m.transcribe(seg, language="en", beam_size=5)[0])
    # 3 s sliding windows inside this 30 s window (speech only)
    sims = []
    for k in range(0, 27*SR, SR):
        x = seg[k:k+3*SR]
        if np.sqrt((x**2).mean()) > 0.02: sims.append(float(emb_ecapa(x) @ E_vp))
    segs_in = [tr["n"] for tr in track if tr["end"] > w and tr["start"] < w + 30]
    rep["whisper_windows"].append(dict(t=f"{w//60:02d}:{w%60:02d}", segments=segs_in, text=text,
                                       win3s_ecapa_min=round(min(sims), 3), win3s_ecapa_mean=round(float(np.mean(sims)), 3)))
json.dump(rep, open(ROOT + "/export/spotcheck.json", "w"), indent=1)
print(json.dumps(rep, indent=1)[:6000])
