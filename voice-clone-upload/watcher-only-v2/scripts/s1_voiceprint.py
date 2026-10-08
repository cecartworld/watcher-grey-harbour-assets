import glob, json
from common import *
ref = load16(REF)
def speech_only(y):
    # drop near-silent 20ms frames (ECAPA pooling is skewed by silence)
    f = 320; n = len(y)//f; fr = y[:n*f].reshape(n, f)
    rms = np.sqrt((fr**2).mean(1)+1e-12); thr = max(rms.max()*0.03, 1e-4)
    return fr[rms > thr].reshape(-1)
def windows(y, w=1.5, h=0.5):
    W, H = int(w*16000), int(h*16000); out=[]
    for s in range(0, max(1, len(y)-W+1), H):
        seg = y[s:s+W]
        if np.sqrt((seg**2).mean()) > 0.01: out.append(seg)
    return out
E_ref = emb_ecapa(speech_only(ref)); R_ref = emb_rz(speech_only(ref))
# reference self-consistency
wr = emb_ecapa_batch(windows(ref)); print("ref windows vs ref: min %.3f mean %.3f" % ((wr@E_ref).min(), (wr@E_ref).mean()))
cands = ["ep211-Ai5CYPrxJvY","ep043-BEU45_zTG6U","ep108-8LTg_R59Q8Q","ep184-hCw359uEJ2w","ep401-djYnQ8yZFH0","ep016-tTWYrEvG_O8","ep246-h0lerlYEZ1E","ep439-Ii0GPplYMSE"]
res = {}
for c in cands:
    y = load16(f"{VOC}/{c}.wav")
    e = emb_ecapa(speech_only(y)); r = emb_rz(speech_only(y))
    w = emb_ecapa_batch(windows(y)) @ E_ref
    res[c] = dict(ecapa=float(e@E_ref), rz=float(r@R_ref), win_min=float(w.min()), win_mean=float(w.mean()), nwin=len(w))
    print(c, {k: round(v,3) if isinstance(v,float) else v for k,v in res[c].items()})
json.dump(res, open(WORK+"/voiceprint_candidates.json","w"), indent=1)
