# metrics + spectrograms for the separation test: noise floor in pauses, speaker similarity, high-band residue
import json, os, glob
from common import *
import torchaudio, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from s4_septest import TEST, D
E_vp = np.load(WORK + "/voiceprint.npz")["ecapa"]
units = json.load(open(WORK + "/units_scored.json"))
SR = 16000
def to16(p):
    y, sr = sf.read(p, dtype="float32", always_2d=True); y = y.mean(1)
    return torchaudio.functional.resample(torch.from_numpy(y), sr, SR).numpy() if sr != SR else y
chains = {"source": SRC + "/{b}.wav", "htdemucs": VOC + "/{b}.wav",
          "Kim_Vocal_2": D + "/Kim_Vocal_2/{b}.wav", "Voc_FT": D + "/UVR-MDX-NET-Voc_FT/{b}.wav"}
for c in ["htdemucs", "Kim_Vocal_2", "UVR-MDX-NET-Voc_FT"]:
    for lim in (12, 20):
        chains[f"{c.replace('UVR-MDX-NET-','')}+DF{lim}"] = D + f"/{c}+df/" + "{b}" + f"_lim{lim}.wav"
rows = {}
for b in TEST:
    U = units[b]["units"]; n = None
    for name, pat in chains.items():
        p = pat.format(b=b)
        if not os.path.exists(p): continue
        y = to16(p); n = len(y) if n is None else min(n, len(y))
        sp = np.zeros(len(y), bool)
        for u in U: sp[int(u["start"]*SR):int(u["end"]*SR)] = True
        # pause mask = >=100 ms away from any speech
        k = int(0.1*SR); dil = np.convolve(sp.astype(float), np.ones(2*k+1), "same") > 0
        speech_rms = np.sqrt((y[sp]**2).mean() + 1e-12); pause = y[~dil]
        floor = 20*np.log10(np.sqrt((pause**2).mean() + 1e-12)/speech_rms) if len(pause) > SR*0.2 else float("nan")
        sim = float(emb_ecapa(y[sp]) @ E_vp)
        rows.setdefault(name, []).append(dict(clip=b, floor_db=round(float(floor), 1), sim=round(sim, 3)))
    # spectrogram panel for this clip
    names = [k for k in chains if os.path.exists(chains[k].format(b=b))]
    fig, ax = plt.subplots(len(names), 1, figsize=(10, 2.0*len(names)), sharex=True)
    for a, name in zip(ax, names):
        y = to16(chains[name].format(b=b))
        a.specgram(y + 1e-7, NFFT=512, Fs=SR, noverlap=384, cmap="magma", vmin=-130, vmax=-20)
        a.set_ylabel(name, fontsize=7); a.set_ylim(0, 8000)
    fig.suptitle(b); fig.tight_layout(); fig.savefig(f"{D}/spec_{b}.png", dpi=70); plt.close(fig)
summ = {k: dict(mean_floor_db=round(float(np.nanmean([r["floor_db"] for r in v])), 1),
                mean_sim=round(float(np.mean([r["sim"] for r in v])), 3)) for k, v in rows.items()}
json.dump(dict(summary=summ, rows=rows), open(D + "/septest_metrics.json", "w"), indent=1)
for k, v in summ.items(): print(f"{k:22s} floor {v['mean_floor_db']:6.1f} dB   sim {v['mean_sim']:.3f}")
