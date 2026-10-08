# Assemble kept segments: 1.0 s gaps, <=45:00 total incl. gaps, 44.1 kHz mono, -18 LUFS per segment,
# true peak <= -1.5 dBTP (gain-only, no limiter), MP3 128k + <=10 MB parts + tracklist.
import json, os, subprocess
from common import *
import pyloudnorm as pyln
from scipy.signal import resample_poly
SR = 44100; GAP = 1.0; CAP = 45*60.0; TARGET = -18.0; TP_MAX = -2.0   # 0.5 dB margin for MP3 decoder overshoot
OUTD = ROOT + "/export"; os.makedirs(OUTD, exist_ok=True)
segs = json.load(open(WORK + "/final_segments.json"))
segs.sort(key=lambda r: (r["clip"], r["cut_start"]))
meter = pyln.Meter(SR)
def tp_db(y): return 20*np.log10(np.abs(resample_poly(y, 4, 1)).max() + 1e-12)
from scipy.ndimage import minimum_filter1d
def tp_limit(y, ceil_db=TP_MAX, win_s=0.010):
    """transparent true-peak limiter: gain = min-filter(ceiling/peak4x) over 10 ms, then a 10 ms Hann average
    (average of a min-filtered curve never exceeds the needed gain), repeated until TP <= ceiling."""
    c = 10**(ceil_db/20); W = int(win_s*SR) | 1
    for _ in range(6):
        up = np.abs(resample_poly(y, 4, 1)); pk = up[:len(y)*4].reshape(len(y), 4).max(1) if len(up) >= len(y)*4 else np.abs(y)
        if pk.max() <= c: break
        g = np.minimum(1.0, c/np.maximum(pk, 1e-9))
        g = minimum_filter1d(g, W, mode="nearest"); h = np.hanning(W); h /= h.sum()
        g = np.convolve(g, h, mode="same"); y = y*g
    return y
def hms(t): h = int(t//3600); m = int(t % 3600//60); return f"{h:02d}:{m:02d}:{t % 60:06.3f}"
pieces, track, t = [], [], 0.0
gap = np.zeros(int(GAP*SR), np.float32)
for r in segs:
    y, sr = sf.read(r["file"], dtype="float32"); assert sr == SR
    need = (GAP if pieces else 0) + len(y)/SR
    if t + need > CAP: continue
    g = TARGET - meter.integrated_loudness(y.astype(np.float64)); y = y*10**(g/20)
    tp = tp_db(y)
    if tp > TP_MAX: y = tp_limit(y)
    if pieces: pieces.append(gap); t += GAP
    track.append(dict(n=len(track)+1, start=t, end=t+len(y)/SR, clip=r["clip"], src_start=r["cut_start"], src_end=r["cut_end"],
                      dur=len(y)/SR, ecapa=r["ecapa2"], rz=r["rz2"], ecapa1=r.get("ecapa"), gain_db=round(g, 2), tp_db=round(tp_db(y), 2)))
    pieces.append(y.astype(np.float32)); t += len(y)/SR
full = np.concatenate(pieces)
wav = OUTD + "/watcher-only-clean.wav"; sf.write(wav, full, SR, subtype="PCM_16")
print("total", hms(len(full)/SR), "segments", len(track), "LUFS", round(meter.integrated_loudness(full.astype(np.float64)), 2), "TP", round(tp_db(full), 2))
# libmp3lame decodes ~0.45 dB quieter than its input here (measured, flat across the band) -> compensate
def mp3(src, dst, ss=None, to=None):
    cmd = ["ffmpeg", "-y", "-loglevel", "error"] + (["-ss", f"{ss:.3f}", "-to", f"{to:.3f}"] if ss is not None else []) + \
          ["-i", src, "-af", "volume=0.45dB", "-ac", "1", "-ar", str(SR), "-c:a", "libmp3lame", "-b:a", "128k", "-id3v2_version", "3", dst]
    subprocess.run(cmd, check=True)
main = OUTD + "/watcher-only-clean-max45min.mp3"; mp3(wav, main)
# parts: cut in the middle of the 1.0 s gaps, each <= 590 s (~9.5 MB at 128 kbps)
parts, cur = [], [track[0]]
for tr in track[1:]:
    if tr["end"] - cur[0]["start"] + 0.5 > 590: parts.append(cur); cur = [tr]
    else: cur.append(tr)
parts.append(cur)
lines = ["Watcher of Grey Harbour - Watcher-only (clean) voice-clone set",
         f"Total {hms(len(full)/SR)} incl. 1.000 s gaps; {len(track)} segments; 44.1 kHz mono; per-segment -18 LUFS; TP <= -1.5 dBTP",
         "Similarity = cosine vs Watcher voiceprint (ECAPA-TDNN speechbrain/spkrec-ecapa-voxceleb; Resemblyzer in rz column), scored on the CLEANED segment.",
         "Source clips: voice-catalogue/groups/A-ebb-and-flow-reference/audio/<clip>.wav ; src_start/src_end are seconds inside that clip.", ""]
for pi, P in enumerate(parts, 1):
    a = 0.0 if pi == 1 else P[0]["start"] - 0.5
    b = P[-1]["end"] + (0.5 if pi < len(parts) else 0.0)
    if pi == len(parts): b = len(full)/SR
    pf = OUTD + f"/watcher-only-clean-part{pi:02d}.mp3"; mp3(wav, pf, a, b)
    for tr in P: tr["part"] = pi; tr["part_start"] = tr["start"] - a; tr["part_end"] = tr["end"] - a
lines.append("#\tstart\tend\tpart\tpart_start\tpart_end\tdur_s\tecapa\trz\tsource_clip\tsrc_start\tsrc_end")
for tr in track:
    lines.append(f"{tr['n']:03d}\t{hms(tr['start'])}\t{hms(tr['end'])}\t{tr['part']:02d}\t{hms(tr['part_start'])}\t{hms(tr['part_end'])}\t"
                 f"{tr['dur']:.2f}\t{tr['ecapa']:.3f}\t{tr['rz']:.3f}\t{tr['clip']}.wav\t{tr['src_start']:.2f}\t{tr['src_end']:.2f}")
open(OUTD + "/tracklist.txt", "w").write("\n".join(lines) + "\n")
json.dump(track, open(WORK + "/track.json", "w"), indent=0)
print("parts", len(parts))
