# Music-residue detector on cleaned segments: long frequency-stable spectral peaks (notes/tones) are
# typical of music/SFX residue, speech harmonics glide. Score = seconds of stable-peak tracks >= 0.4 s
# between 250 Hz and 7.5 kHz. Also renders spectrogram sheets for visual review.
import json, os, random
from common import *
import torchaudio, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from scipy.ndimage import maximum_filter1d
SR = 16000; NF, HOP = 1024, 256
S = json.load(open(WORK + "/segs_pass2.json"))
def music_score(y):
    x = torch.from_numpy(y)
    M = torch.stft(x, NF, HOP, window=torch.hann_window(NF), return_complex=True).abs().numpy() + 1e-9  # (F, T)
    D = 20*np.log10(M)
    med = np.median(D, axis=0, keepdims=True)
    pk = (D == maximum_filter1d(D, 5, axis=0)) & (D > med + 18) & (D > D.max() - 50)
    lo, hi = int(250/SR*NF), int(7500/SR*NF)
    pk[:lo] = False; pk[hi:] = False
    # allow +-1 bin wobble, then run-length along time
    pk2 = maximum_filter1d(pk.astype(np.uint8), 3, axis=0).astype(bool)
    min_len = int(0.4*SR/HOP); total = 0; tracks = 0
    for f in range(lo, hi):
        row = pk2[f] & pk[f-1:f+2].any(0)
        if not row.any(): continue
        r = np.diff(np.concatenate([[0], row.astype(np.int8), [0]]))
        st, en = np.where(r == 1)[0], np.where(r == -1)[0]
        L = en - st; L = L[L >= min_len]
        total += L.sum(); tracks += len(L)
    return round(float(total*HOP/SR), 2), int(tracks)
for s in S:
    y, sr = sf.read(s["file"], dtype="float32")
    y16 = torchaudio.functional.resample(torch.from_numpy(y), sr, SR).numpy()
    s["music_s"], s["music_tracks"] = music_score(y16)
json.dump(S, open(WORK + "/segs_pass2.json", "w"), indent=0)
ms = np.array([s["music_s"] for s in S]); print("music_s pcts 50/90/95/99/max", np.percentile(ms, [50, 90, 95, 99, 100]).round(2))
def sheet(items, path, title):
    fig, ax = plt.subplots(len(items), 1, figsize=(10, 1.6*len(items)))
    for a, s in zip(np.atleast_1d(ax), items):
        y, sr = sf.read(s["file"], dtype="float32")
        a.specgram(y + 1e-7, NFFT=1024, Fs=sr, noverlap=768, cmap="magma", vmin=-130, vmax=-20); a.set_ylim(0, 8000)
        a.set_title(f"{os.path.basename(s['file'])}  music_s={s['music_s']} floor={s['pause_floor_db']} ecapa={s['ecapa2']}", fontsize=7)
        a.tick_params(labelsize=6)
    fig.suptitle(title, fontsize=9); fig.tight_layout(); fig.savefig(path, dpi=65); plt.close(fig)
QC = ROOT + "/qc"; os.makedirs(QC, exist_ok=True)
top = sorted(S, key=lambda s: -s["music_s"])[:10]; sheet(top, QC + "/spec_top_music_score.png", "highest music-residue score")
fl = sorted([s for s in S if s["pause_floor_db"] is not None], key=lambda s: -s["pause_floor_db"])[:8]; sheet(fl, QC + "/spec_top_pause_floor.png", "loudest pauses")
random.seed(7); rnd = random.sample(S, 8); sheet(rnd, QC + "/spec_random.png", "random kept segments")
for s in top: print("music", s["music_s"], s["music_tracks"], os.path.basename(s["file"]))
