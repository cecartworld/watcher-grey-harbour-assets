# Calibration: impostor scores (Group B clips with low whole-clip similarity, demucs-free source) and
# genuine scores (units of the 5 voiceprint clips, leave-one-clip-out voiceprint)
import csv, json
from common import *
import s3_score as S
B = S.CAT + "/groups/B-other-or-unassigned"
E_vp, R_vp = S.vp()
rows = [r for r in csv.DictReader(open(B + "/manifest.csv")) if r["similarity_to_ebb_and_flow"] and float(r["similarity_to_ebb_and_flow"]) < 0.70]
imp = []
for r in rows:
    y = load16(B + "/" + r["wav"])
    for s, e in S.vad_regions(y, 150):
        if e - s < 0.6: continue
        seg = y[int(s*16000):int(e*16000)]
        imp.append(dict(clip=r["wav"], dur=e-s, ecapa=float(emb_ecapa(seg) @ E_vp), rz=float(emb_rz(seg) @ R_vp)))
gen = []
embs = {}
for c in S.VP_CLIPS:
    y = load16(REF) if c == "ep439-Ii0GPplYMSE" else load16(f"{VOC}/{c}.wav"); embs[c] = (y, emb_ecapa(S.speech_only(y)), emb_rz(S.speech_only(y)))
for c in S.VP_CLIPS:
    e_l = np.mean([embs[k][1] for k in embs if k != c], 0); e_l /= np.linalg.norm(e_l)
    r_l = np.mean([embs[k][2] for k in embs if k != c], 0); r_l /= np.linalg.norm(r_l)
    y = embs[c][0]
    for s, e in S.vad_regions(y, 150):
        if e - s < 0.6: continue
        seg = y[int(s*16000):int(e*16000)]
        gen.append(dict(clip=c, dur=e-s, ecapa=float(emb_ecapa(seg) @ e_l), rz=float(emb_rz(seg) @ r_l)))
json.dump(dict(imp=imp, gen=gen), open(WORK + "/calib.json", "w"))
for name, L in (("impostor", imp), ("genuine-LOO", gen)):
    for lo, hi in ((0.6, 1.5), (1.5, 3), (3, 99)):
        x = [u for u in L if lo <= u["dur"] < hi]
        if x: print(name, lo, hi, "n", len(x), "ecapa pcts(5,25,50,75,95)", np.round(np.percentile([u["ecapa"] for u in x], [5,25,50,75,95]), 3),
                    "rz", np.round(np.percentile([u["rz"] for u in x], [5,25,50,75,95]), 3))
print("impostor clips", len(rows))
