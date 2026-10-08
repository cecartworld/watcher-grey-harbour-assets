# Cut the selected spans out of the cleaned clips (short fades), then 2nd pass:
# re-score speaker (ECAPA + Resemblyzer) on the CLEANED audio, check duration / clipping / residual background.
import json, os, sys
from common import *
import torchaudio
SR16, SRC_SR = 16000, 48000
E_vp, R_vp = (lambda d: (d["ecapa"], d["rz"]))(np.load(WORK + "/voiceprint_clean.npz"))
sel = json.load(open(WORK + "/selection_pass1_clean.json"))
OUT = WORK + "/segs"; os.makedirs(OUT, exist_ok=True)
def fade(y, sr, fi=0.015, fo=0.035):
    a, b = int(fi*sr), int(fo*sr)
    y = y.copy(); y[:a] *= np.sin(np.linspace(0, np.pi/2, a))**2; y[-b:] *= np.cos(np.linspace(0, np.pi/2, b))**2
    return y
def pause_floor(y16, pieces, s0):
    """level of the cleaned audio in the pauses inside the span (dB re speech RMS) + tonal-peak score"""
    m = np.zeros(len(y16), bool)
    for a, c in pieces:
        m[max(0, int((a - s0)*SR16)):max(0, int((c - s0)*SR16))] = True
    k = int(0.06*SR16); dil = np.convolve(m.astype(float), np.ones(2*k+1), "same") > 0
    sp = y16[m] if m.any() else y16; ps = y16[~dil]
    srms = np.sqrt((sp**2).mean() + 1e-12)
    if len(ps) < int(0.12*SR16): return None, None
    floor = 20*np.log10(np.sqrt((ps**2).mean() + 1e-12)/srms)
    # tonal persistence in pauses: peak-to-median ratio of the time-averaged pause spectrum
    S = np.abs(np.fft.rfft(ps[:len(ps)//512*512].reshape(-1, 512)*np.hanning(512), axis=1)).mean(0) + 1e-9
    tonal = 20*np.log10(S[8:].max()/np.median(S[8:]))
    return round(float(floor), 1), round(float(tonal), 1)
cache = {}; res = []
for i, s in enumerate(sel):
    b = s["clip"]
    if b not in cache:
        cache.clear(); y, sr = sf.read(f"{WORK}/clean/{b}.wav", dtype="float32"); assert sr == SRC_SR
        src, _ = sf.read(f"{SRC}/{b}.wav", dtype="float32"); cache[b] = (y, src)
    y, src = cache[b]
    seg = y[int(s["cut_start"]*SRC_SR):int(s["cut_end"]*SRC_SR)]
    seg = fade(seg, SRC_SR)
    seg44 = torchaudio.functional.resample(torch.from_numpy(seg), SRC_SR, 44100).numpy()
    y16 = torchaudio.functional.resample(torch.from_numpy(seg), SRC_SR, SR16).numpy()
    srcspan = src[int(s["cut_start"]*SR16):int(s["cut_end"]*SR16)]
    r = dict(s)
    r["dur"] = round(len(seg44)/44100, 3)
    r["ecapa2"] = round(float(emb_ecapa(y16) @ E_vp), 4)
    r["rz2"] = round(float(emb_rz(y16) @ R_vp), 4)
    r["ecapa_src"] = round(float(emb_ecapa(srcspan) @ E_vp), 4)   # before cleaning (raw source span)
    r["src_clip_samples"] = int((np.abs(srcspan) >= 0.99).sum())
    r["pause_floor_db"], r["pause_tonal_db"] = pause_floor(y16, s["pieces"], s["cut_start"])
    r["file"] = f"{OUT}/{i:04d}_{b}_{s['cut_start']:.2f}.wav"
    sf.write(r["file"], seg44, 44100, subtype="FLOAT")
    res.append(r)
    if i % 50 == 0: print(i, "/", len(sel), flush=True)
json.dump(res, open(WORK + "/segs_pass2.json", "w"), indent=0)
print("done", len(res))
