# VAD (silero) speech units on the htdemucs vocal stems + speaker scoring vs the Watcher voiceprint.
# Coarse units = speech separated by >=150 ms pauses (cuts land in pauses, i.e. word boundaries);
# fine pieces  = same with >=60 ms pauses (used to split a unit when a voice change is detected inside it).
import glob, json, os
from common import *
from silero_vad import load_silero_vad, get_speech_timestamps
SR = 16000
VP_CLIPS = ["ep439-Ii0GPplYMSE", "ep211-Ai5CYPrxJvY", "ep043-BEU45_zTG6U", "ep184-hCw359uEJ2w", "ep016-tTWYrEvG_O8"]
torch.set_num_threads(4)
def speech_only(y):
    f = 320; n = len(y)//f; fr = y[:n*f].reshape(n, f)
    rms = np.sqrt((fr**2).mean(1)+1e-12); thr = max(rms.max()*0.03, 1e-4)
    return fr[rms > thr].reshape(-1)
def vp():
    AUD = os.environ.get("AUD_DIR", VOC); TAG = os.environ.get("TAG", "")
    p = WORK + f"/voiceprint{TAG}.npz"
    if os.path.exists(p): d = np.load(p); return d["ecapa"], d["rz"]
    E, R = [], []
    for c in VP_CLIPS:
        # REF (71e02957.wav) == htdemucs stem of ep439; with TAG set use the same recording through the new chain
        y = load16(REF) if (c == "ep439-Ii0GPplYMSE" and not TAG) else load16(f"{AUD}/{c}.wav")
        y = speech_only(y); E.append(emb_ecapa(y)); R.append(emb_rz(y))
    e = np.mean(E, 0); e /= np.linalg.norm(e); r = np.mean(R, 0); r /= np.linalg.norm(r)
    np.savez(p, ecapa=e, rz=r, clips=np.array(VP_CLIPS)); return e, r
vad = load_silero_vad(onnx=True)
def vad_regions(y, min_sil_ms):
    ts = get_speech_timestamps(torch.from_numpy(y), vad, sampling_rate=SR, threshold=0.5,
                               min_speech_duration_ms=200, min_silence_duration_ms=min_sil_ms, speech_pad_ms=30)
    return [(t["start"]/SR, t["end"]/SR) for t in ts]
if __name__ == "__main__":
    E_vp, R_vp = vp()
    AUD = os.environ.get("AUD_DIR", VOC); TAG = os.environ.get("TAG", "")
    part = WORK + f"/units_scored{TAG}.partial.json"
    out = json.load(open(part)) if os.path.exists(part) else {}
    AUD = os.environ.get("AUD_DIR", VOC); TAG = os.environ.get("TAG", "")
    files = sorted(glob.glob(AUD + "/*.wav"))
    for i, f in enumerate(files):
        b = os.path.basename(f)[:-4]
        if b in out: continue
        y = load16(f)
        coarse = vad_regions(y, 150); fine = vad_regions(y, 60)
        U = []
        for (s, e) in coarse:
            seg = y[int(s*SR):int(e*SR)]
            u = dict(start=round(s, 3), end=round(e, 3),
                     pieces=[(round(a, 3), round(c, 3)) for a, c in fine if a < e and c > s])
            u["ecapa"] = round(float(emb_ecapa(seg) @ E_vp), 4) if e - s >= 0.3 else None
            u["rz"] = round(float(emb_rz(seg) @ R_vp), 4) if e - s >= 0.3 else None
            # sliding 2.0 s windows (hop 0.5 s) inside the unit
            W, H = int(2.0*SR), int(0.5*SR); wins = []
            if len(seg) > W:
                for k in range(0, len(seg)-W+1, H): wins.append((k, k+W))
                if wins[-1][1] < len(seg): wins.append((len(seg)-W, len(seg)))
                X = [seg[a:c] for a, c in wins]
                se = emb_ecapa_batch(X) @ E_vp
                sr_ = np.array([emb_rz(x) @ R_vp for x in X])
                u["win"] = [[round(s + a/SR, 3), round(s + c/SR, 3), round(float(p), 3), round(float(q), 3)]
                            for (a, c), p, q in zip(wins, se, sr_)]
            U.append(u)
        out[b] = dict(dur=len(y)/SR, units=U)
        if i % 25 == 0:
            print(i, b, len(U), flush=True); json.dump(out, open(part, "w"))
    json.dump(out, open(WORK + f"/units_scored{TAG}.json", "w"))
    print("done")
