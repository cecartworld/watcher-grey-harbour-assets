"""Pace post-processing for Qwen3-TTS Watcher renders (Qwen3-TTS Base has no speed/rate control).
Per line: pitch-preserving time-stretch of the whole take (ffmpeg rubberband, pitch=1), Whisper word timestamps on
the stretched audio, then at every in-line full stop / ? / ! and every comma / ; / : the inter-word pause is replaced
by a clean gap (stop gap > comma gap), lead/tail trimmed and padded, then loudness-normalised (gain + true-peak limiter).
usage (eval-venv python):
  qwen_pace.py --in-dir <dir of whole-line wavs named <id>.wav> --lines lines.json --tempo 0.87 --out-dir <dir>
  lines.json = [{"id": "...", "text": "..."}, ...]  (text must be the text that was rendered)"""
import argparse, difflib, json, os, re, subprocess, tempfile
import numpy as np, soundfile as sf, librosa, pyloudnorm as pyln

ap = argparse.ArgumentParser()
ap.add_argument("--in-dir", required=True); ap.add_argument("--lines", required=True); ap.add_argument("--out-dir", required=True)
ap.add_argument("--tempo", type=float, default=0.87, help="<1 = slower; 0.87 = 13%% slower speech, pitch unchanged")
ap.add_argument("--stretch", default="atempo", choices=["atempo", "rubberband"], help="atempo (WSOLA) by default: rubberband R2 scored far worse on speech (SQUIM PESQ 1.2-1.7 vs 3.0)")
ap.add_argument("--rb", default="transients=smooth:detector=soft:phase=laminar:window=standard:formant=preserved:pitchq=quality",
                help="ffmpeg rubberband options (pitch is always 1)")
ap.add_argument("--stop-gap", type=float, default=0.58); ap.add_argument("--comma-gap", type=float, default=0.45)
ap.add_argument("--lead", type=float, default=0.12); ap.add_argument("--tail", type=float, default=0.30)
ap.add_argument("--lufs", type=float, default=-18.0); ap.add_argument("--tp", type=float, default=-1.5)
ap.add_argument("--asr", default="small.en"); ap.add_argument("--mp3", action="store_true")
ap.add_argument("--pitch-check", action="store_true")
a = ap.parse_args()
os.makedirs(a.out_dir, exist_ok=True)
from faster_whisper import WhisperModel
asr = WhisperModel(a.asr, device="cpu", compute_type="float32", cpu_threads=3)  # int8 word timestamps are broken with ctranslate2 4.8.2 here
SR = 24000

def ff(*args): subprocess.run(["nice", "ffmpeg", "-loglevel", "error", "-y", "-threads", "1", *args], check=True)

def stretch(src, dst):
    if abs(a.tempo - 1) < 1e-6:
        ff("-i", src, "-ac", "1", "-ar", str(SR), dst); return
    af = f"rubberband=tempo={a.tempo}:pitch=1:{a.rb}" if a.stretch == "rubberband" else f"atempo={a.tempo}"
    ff("-i", src, "-af", f"aresample={SR},{af}", "-ac", "1", "-ar", str(SR), dst)

def words_ts(y):
    pad = 0.5
    yp = np.concatenate([np.zeros(int(16000 * pad)), librosa.resample(y, orig_sr=SR, target_sr=16000), np.zeros(int(16000 * pad))]).astype(np.float32)
    segs, _ = asr.transcribe(yp, language="en", beam_size=5, word_timestamps=True, condition_on_previous_text=False)
    return [(w.word.strip(), w.start - pad, w.end - pad) for s in segs for w in s.words]

def nrm(w): return re.sub(r"[^a-z0-9']", "", w.lower())

def boundaries(text, ws):
    """[(t_end_prev_word, t_start_next_word, kind)] for each in-line punctuation, via script<->ASR word alignment."""
    sw = text.split(); out = []
    sm = difflib.SequenceMatcher(a=[nrm(w) for w in sw], b=[nrm(w[0]) for w in ws], autojunk=False)
    m = {}
    for blk in sm.get_matching_blocks():
        for k in range(blk.size): m[blk.a + k] = blk.b + k
    for i, w in enumerate(sw[:-1]):
        kind = "stop" if re.search(r"[.!?…][\"')\]]*$", w) else "comma" if re.search(r"[,;:—–-]$", w) else None
        if not kind: continue
        if i in m and i + 1 in m and m[i + 1] == m[i] + 1:
            out.append((ws[m[i]][2], ws[m[i + 1]][1], kind, w))
        else:
            out.append((None, None, kind, w))
    return out

def find_cut(y, t0, t1, thr_db=-42, min_run=0.04, reach=0.05):
    """Pause region between two words, combining Whisper (float32 DTW) word times with energy:
    quiet runs (>= 40 ms of 20 ms-RMS < peak-42 dB) that overlap [end of word - 50 ms, start of next word + 50 ms]
    are merged with the Whisper gap. Whisper often stretches a word end over the following silence, and a breath
    inside the gap is not "quiet", so neither signal alone is reliable. Quiet runs that end > 50 ms before the
    Whisper word end (stop closures inside the word) are ignored. Returns (start, end) samples; start == end means
    the words touch and a pause is inserted at the lowest-energy point."""
    hop = int(0.005 * SR)
    lo = max(0, int((t0 - 0.6) * SR)); hi = min(len(y), int((t1 + 0.6) * SR))
    rms = librosa.feature.rms(y=y[lo:hi], frame_length=4 * hop, hop_length=hop, center=True)[0]
    quiet = 20 * np.log10(rms + 1e-9) < 20 * np.log10(np.max(np.abs(y)) + 1e-9) + thr_db
    runs, s0 = [], None
    for k, q in enumerate(list(quiet) + [False]):
        if q and s0 is None: s0 = k
        if not q and s0 is not None:
            a_, b_ = (lo + s0 * hop) / SR, (lo + k * hop) / SR
            if b_ - a_ >= min_run and b_ >= t0 - reach and a_ <= t1 + reach: runs.append((a_, b_))
            s0 = None
    a_t, b_t = (t0, t1) if t1 > t0 else (None, None)
    if runs:
        a_t = min([r[0] for r in runs] + ([a_t] if a_t is not None else []))
        b_t = max([r[1] for r in runs] + ([b_t] if b_t is not None else []))
    if a_t is None or b_t - a_t < 0.03:
        w0 = max(0, int((t0 - 0.03) * SR)); w1 = min(len(y), int((t1 + 0.03) * SR))
        r2 = librosa.feature.rms(y=y[w0:w1], frame_length=4 * hop, hop_length=hop, center=True)[0]
        c = w0 + int(np.argmin(r2)) * hop; return c, c
    return int(a_t * SR), int(b_t * SR)

def fade(x, n, inn):
    n = min(n, len(x));
    if n <= 0: return x
    r = np.linspace(0, 1, n) if inn else np.linspace(1, 0, n); x = x.copy()
    if inn: x[:n] *= r
    else: x[-n:] *= r
    return x

def loudnorm(y):
    meter = pyln.Meter(SR); g = a.lufs - meter.integrated_loudness(y); y = y * 10 ** (g / 20)
    tp_lin = 10 ** (a.tp / 20)
    up = librosa.resample(y, orig_sr=SR, target_sr=SR * 4)
    if np.max(np.abs(up)) > tp_lin:  # gentle true-peak limiting, then re-match loudness once
        with tempfile.TemporaryDirectory() as td:
            sf.write(f"{td}/i.wav", y, SR, subtype="FLOAT")
            ff("-i", f"{td}/i.wav", "-af", f"alimiter=limit={tp_lin * 0.94:.4f}:attack=2:release=60:level=disabled", "-c:a", "pcm_f32le", f"{td}/o.wav")
            y, _ = sf.read(f"{td}/o.wav", dtype="float32")
        y = y * 10 ** ((a.lufs - meter.integrated_loudness(y)) / 20)
        up = librosa.resample(y, orig_sr=SR, target_sr=SR * 4)
    return y, meter.integrated_loudness(y), 20 * np.log10(np.max(np.abs(up)) + 1e-12)

def f0_median(y):
    f0, vf, _ = librosa.pyin(y, fmin=55, fmax=320, sr=SR, frame_length=2048)
    return float(np.nanmedian(f0[vf])) if np.any(vf) else None

report = []
for l in json.load(open(a.lines)):
    src = f"{a.in_dir}/{l['id']}.wav"
    with tempfile.TemporaryDirectory() as td:
        stretch(src, f"{td}/s.wav"); y, _ = sf.read(f"{td}/s.wav", dtype="float32")
    ws = words_ts(y); bs = boundaries(l["text"], ws)
    pieces, last, gaps = [], 0, []
    for t0, t1, kind, w in bs:
        if t0 is None: gaps.append({"after": w, "kind": kind, "applied": False}); continue
        ca, cb = find_cut(y, t0, t1)
        if ca < last: gaps.append({"after": w, "kind": kind, "applied": False}); continue
        g = a.stop_gap if kind == "stop" else a.comma_gap
        old = (cb - ca) / SR
        # keep 60 ms after the word end and 40 ms before the next word untouched (soft finals like -s/-ed and
        # onsets like "Re-" live there); only the middle of the pause is replaced, so the total pause = g
        kt, kh = int(0.06 * SR), int(0.04 * SR)
        if cb - ca > kt + kh: ca, cb = ca + kt, cb - kh; new = max(0.0, g - (kt + kh) / SR)
        else: m_ = (ca + cb) // 2; ca = cb = m_; new = max(0.0, g - old)
        pieces += [fade(fade(y[last:ca], int(0.008 * SR), False), int(0.004 * SR), True) if last else fade(y[last:ca], int(0.008 * SR), False),
                   np.zeros(int(new * SR), np.float32)]
        last = cb; gaps.append({"after": w, "kind": kind, "applied": True, "old_pause_s": round(old, 3), "total_pause_s": round(g, 3)})
    pieces.append(fade(y[last:], int(0.008 * SR), True) if last else y[last:])
    z = np.concatenate(pieces)
    iv = librosa.effects.split(z, top_db=40, frame_length=1024, hop_length=256)
    if len(iv): z = z[max(0, iv[0][0] - int(0.02 * SR)): min(len(z), iv[-1][1] + int(0.05 * SR))]
    z = np.concatenate([np.zeros(int(a.lead * SR), np.float32), fade(fade(z, 48, True), int(0.03 * SR), False), np.zeros(int(a.tail * SR), np.float32)])
    z, lufs, tp = loudnorm(z)
    out = f"{a.out_dir}/{l['id']}.wav"; sf.write(out, z, SR, subtype="PCM_16")
    if a.mp3: ff("-i", out, "-c:a", "libmp3lame", "-q:a", "2", out[:-4] + ".mp3")
    row = {"id": l["id"], "dur_s": round(len(z) / SR, 2), "lufs": round(lufs, 2), "true_peak_dbtp": round(tp, 2), "gaps": gaps,
           "wpm_overall": round(len(l["text"].split()) / ((len(z) / SR) - a.lead - a.tail) * 60, 1)}
    if a.pitch_check:
        y0, _ = librosa.load(src, sr=SR); row["f0_median_src_hz"] = round(f0_median(y0), 1); row["f0_median_out_hz"] = round(f0_median(z), 1)
    report.append(row); print(json.dumps(row), flush=True)
json.dump({"settings": vars(a), "lines": report}, open(f"{a.out_dir}/pace.json", "w"), indent=1)
