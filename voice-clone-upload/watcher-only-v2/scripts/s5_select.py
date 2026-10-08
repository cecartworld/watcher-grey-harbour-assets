# Pass-1 selection on the htdemucs vocal stems.
# Thresholds (from the score distributions, see _work/selection_notes.md):
#   2-s window ECAPA >= T_WIN for every window covering a piece (window histogram valley 0.25-0.30)
#   span ECAPA >= T_E and span Resemblyzer >= T_R (impostor 95th pct 0.21-0.31 / 0.66-0.70)
#   span duration >= 1.5 s
import json, sys
from common import *
T_WIN, T_E, T_R, MIN_DUR, MERGE_GAP = 0.35, 0.50, 0.80, 1.5, 0.6
SR = 16000
import os
AUD = os.environ.get("AUD_DIR", VOC); TAG = os.environ.get("TAG", "")
d = json.load(open(WORK + f"/units_scored{TAG}.json"))
vpd = np.load(WORK + f"/voiceprint{TAG}.npz"); E_vp, R_vp = vpd["ecapa"], vpd["rz"]
def piece_ok(p, u):
    if "win" not in u: return u["ecapa"] is not None and u["ecapa"] >= T_E
    a, b = p; eps = 1e-3
    W = [w for w in u["win"] if w[0] <= a + eps and w[1] >= b - eps]
    if not W: W = [w for w in u["win"] if w[0] >= a - eps and w[1] <= b + eps]
    if not W: W = [w for w in u["win"] if min(w[1], b) - max(w[0], a) >= 1.0]
    if not W: W = [w for w in u["win"] if min(w[1], b) - max(w[0], a) > 0]
    return min(w[2] for w in W) >= T_WIN
sel, drops, stats = [], [], dict(units=0, pieces=0, pieces_kept=0)
for b, v in d.items():
    y = load16(f"{AUD}/{b}.wav")
    lab = []   # (start, end, ok) in time order over the clip
    for u in v["units"]:
        stats["units"] += 1
        P = [(max(p[0], u["start"]), min(p[1], u["end"])) for p in u["pieces"]] or [(u["start"], u["end"])]
        P = [p for p in P if p[1] - p[0] > 0.05] or [(u["start"], u["end"])]
        for p in P:
            ok = piece_ok(p, u); lab.append((p[0], p[1], ok)); stats["pieces"] += 1; stats["pieces_kept"] += ok
    lab.sort()
    # runs of consecutive kept pieces, broken by a dropped piece or a pause > MERGE_GAP
    runs, cur = [], []
    for i, (a, c, ok) in enumerate(lab):
        if not ok:
            if cur: runs.append(cur); cur = []
            continue
        if cur and a - cur[-1][1] > MERGE_GAP: runs.append(cur); cur = []
        cur.append((a, c, i))
    if cur: runs.append(cur)
    for r in runs:
        s0, e0 = r[0][0], r[-1][1]
        # cut points: small pad, never closer than 50 ms to a neighbouring dropped/other piece
        i0, i1 = r[0][2], r[-1][2]
        prev_end = lab[i0-1][1] if i0 > 0 else 0.0
        next_st = lab[i1+1][0] if i1 + 1 < len(lab) else v["dur"]
        cs = max(s0 - 0.04, prev_end + 0.05 if i0 > 0 else 0.0, (prev_end + s0)/2 if i0 > 0 else 0.0)
        ce = min(e0 + 0.08, next_st - 0.05 if i1 + 1 < len(lab) else v["dur"], (e0 + next_st)/2 if i1 + 1 < len(lab) else v["dur"])
        rec = dict(clip=b, cut_start=round(cs, 3), cut_end=round(ce, 3), pieces=[(a, c) for a, c, _ in r])
        seg = y[int(cs*SR):int(ce*SR)]
        if ce - cs < MIN_DUR:
            rec["drop"] = "short<1.5s"; drops.append(rec); continue
        rec["ecapa"] = round(float(emb_ecapa(seg) @ E_vp), 4); rec["rz"] = round(float(emb_rz(seg) @ R_vp), 4)
        if rec["ecapa"] < T_E or rec["rz"] < T_R:
            rec["drop"] = f"span score (ecapa {rec['ecapa']:.3f}, rz {rec['rz']:.3f})"; drops.append(rec); continue
        sel.append(rec)
json.dump(sel, open(WORK + f"/selection_pass1{TAG}.json", "w"), indent=0)
json.dump(drops, open(WORK + f"/drops_pass1{TAG}.json", "w"), indent=0)
dur = lambda L: sum(r["cut_end"] - r["cut_start"] for r in L)
print(stats); print("kept spans", len(sel), "%.1f min" % (dur(sel)/60), "| dropped spans", len(drops), "%.1f min" % (dur(drops)/60))
from collections import Counter; print(Counter(r["drop"].split(" (")[0] for r in drops))
print("clips with kept spans", len({r["clip"] for r in sel}))
