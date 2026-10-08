"""Score every engine's renders of the 4 test lines.
Speaker similarity (cosine): Resemblyzer (same method as voice-catalogue/METHOD.md) and SpeechBrain ECAPA-TDNN,
against (a) the clone prompt (ep439 Ebb And Flow), (b) a held-out centroid of 12 other curated Group A clips,
(c) the approved OmniVoice pier-pirate narration, (d) the OmniVoice render of the same line.
Intelligibility: faster-whisper medium.en and small.en (0.5 s silence pads), WER = the better of the two -> WER/CER vs the script. Loudness: EBU R128 integrated LUFS + true peak.
Artifact proxies: TorchAudio SQUIM objective (reference-free PESQ/STOI/SI-SDR estimates), clipping, long pauses,
leading/trailing silence, speaking rate, 95% spectral roll-off (bandwidth).
usage: eval_engines.py <samples_dir> <out.json> [engine ...]"""
import glob, json, os, re, subprocess, sys, warnings
warnings.filterwarnings("ignore")
import numpy as np, soundfile as sf, librosa, torch, torchaudio, jiwer
torch.set_num_threads(int(os.environ.get("THREADS", "3")))
VC = "/workspace/watcher-grey-harbour/voice-commercial"
REF = f"{VC}/ref/watcher-ref-71e02957-16k.wav"
NARR = "/workspace/watcher-grey-harbour/pier-pirate/audio/watcher-narration.wav"
HELD = sorted(f for f in glob.glob("/workspace/watcher-grey-harbour/voice-catalogue/voicestudio-watcher-refs/*.wav")
              if not os.path.basename(f).startswith("00-"))
samples, out = sys.argv[1], sys.argv[2]
engines = sys.argv[3:] or sorted(d for d in os.listdir(samples) if os.path.isdir(f"{samples}/{d}"))
lines = {l["id"]: l["text"] for l in json.load(open(f"{VC}/lines.json"))}

def load16(p):
    y, sr = librosa.load(p, sr=16000, mono=True)
    return y
from resemblyzer import VoiceEncoder, preprocess_wav
renc = VoiceEncoder(device="cpu", verbose=False)
def remb(p): return renc.embed_utterance(preprocess_wav(p))
from speechbrain.inference.speaker import EncoderClassifier
ecapa = EncoderClassifier.from_hparams(source="speechbrain/spkrec-ecapa-voxceleb",
                                       savedir="/workspace/tools/tts-commercial/models/spkrec-ecapa-voxceleb",
                                       run_opts={"device": "cpu"})
def speech_only(y):
    """drop pauses before ECAPA (its mean/std pooling is skewed by digital-silence gaps); same treatment for every file"""
    iv = librosa.effects.split(y, top_db=40, frame_length=400, hop_length=160)
    return np.concatenate([y[a:b] for a, b in iv]) if len(iv) else y
def eemb(p):
    y = torch.from_numpy(speech_only(load16(p))).unsqueeze(0)
    e = ecapa.encode_batch(y).squeeze().numpy()
    return e / np.linalg.norm(e)
def cos(a, b): return float(np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b)))
def centroid(es):
    c = np.mean(es, 0); return c / np.linalg.norm(c)
R = {"ref": remb(REF), "held": centroid([remb(f) for f in HELD]), "narr": remb(NARR)}
E = {"ref": eemb(REF), "held": centroid([eemb(f) for f in HELD]), "narr": eemb(NARR)}
base = {"resemblyzer": {"narr_vs_ref": cos(R["narr"], R["ref"]), "narr_vs_held": cos(R["narr"], R["held"]),
                        "ref_vs_held": cos(R["ref"], R["held"])},
        "ecapa": {"narr_vs_ref": cos(E["narr"], E["ref"]), "narr_vs_held": cos(E["narr"], E["held"]),
                  "ref_vs_held": cos(E["ref"], E["held"])}}
print("baselines", json.dumps(base), flush=True)
from faster_whisper import WhisperModel
# ASRS = comma list of model[:compute_type]; int8 occasionally blanks/truncates clips here, so pair it with a float32 model
asrs = {n.split(":")[0]: WhisperModel(n.split(":")[0], device="cpu", compute_type=(n.split(":") + ["int8"])[1], cpu_threads=3)
        for n in os.environ.get("ASRS", "medium.en,small.en").split(",")}
squim = torchaudio.pipelines.SQUIM_OBJECTIVE.get_model()
norm = jiwer.Compose([jiwer.ToLowerCase(), jiwer.RemovePunctuation(), jiwer.RemoveMultipleSpaces(), jiwer.Strip()])

def loud(p):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", p, "-af", "ebur128=peak=true", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    I = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); tp = re.findall(r"Peak:\s+(-?[\d.]+|-inf) dBFS", r)
    return float(I[-1]) if I else None, float(tp[-1]) if tp and tp[-1] != "-inf" else None

def artifacts(p, words):
    y, sr = sf.read(p, dtype="float32")
    if y.ndim > 1: y = y.mean(1)
    dur = len(y) / sr
    clip = int(np.sum(np.abs(y) > 0.999))
    iv = librosa.effects.split(y, top_db=40, frame_length=1024, hop_length=256)
    lead = iv[0][0] / sr if len(iv) else dur
    trail = (len(y) - iv[-1][1]) / sr if len(iv) else dur
    gaps = [(iv[i + 1][0] - iv[i][1]) / sr for i in range(len(iv) - 1)]
    speech = sum((b - a) for a, b in iv) / sr
    roll = float(np.median(librosa.feature.spectral_rolloff(y=y, sr=sr, roll_percent=0.95)))
    y16 = torch.from_numpy(librosa.resample(y, orig_sr=sr, target_sr=16000)).unsqueeze(0)
    with torch.no_grad():
        stoi, pesq, sisdr = [float(v) for v in squim(y16)]
    return dict(dur_s=round(dur, 2), sr=sr, clipped_samples=clip, lead_sil_s=round(lead, 2), trail_sil_s=round(trail, 2),
                max_pause_s=round(max(gaps) if gaps else 0, 2), words_per_s=round(words / max(speech, 1e-3), 2),
                rolloff95_hz=int(roll), squim_pesq=round(pesq, 2), squim_stoi=round(stoi, 3), squim_sisdr=round(sisdr, 1))

res = {"baselines": base, "engines": {}}
if os.path.exists(out):
    old = json.load(open(out)); res["engines"].update(old.get("engines", {}))
# reference clip's own speaking rate + quality proxies, for context
res["reference_clip"] = artifacts(REF, len(open(f"{VC}/ref/watcher-ref.txt").read().split()))
res["approved_narration"] = artifacts(NARR, 30)
omni = {}
for lid in lines:
    p = f"{samples}/omnivoice/{lid}.wav"
    if os.path.exists(p): omni[lid] = (remb(p), eemb(p))
for eng in engines:
    if eng in res["engines"] and os.environ.get("SKIP_DONE") and not res["engines"][eng].get("partial"): continue
    rows = dict(res["engines"].get(eng, {}).get("lines", {})) if res["engines"].get(eng, {}).get("partial") else {}
    for lid, text in lines.items():
        p = f"{samples}/{eng}/{lid}.wav"
        if not os.path.exists(p) or lid in rows: continue
        r, e = remb(p), eemb(p)
        y_asr = np.concatenate([np.zeros(8000), load16(p), np.zeros(8000)]).astype(np.float32)  # 0.5 s pads: Whisper drops/blanks unpadded clips
        hyps = {}
        for n, asr in asrs.items():
            segs, _ = asr.transcribe(y_asr, language="en", beam_size=5, condition_on_previous_text=False)
            hyps[n] = " ".join(s.text.strip() for s in segs)
        wers = {n: jiwer.wer(norm(text), norm(h)) for n, h in hyps.items()}
        best = min(wers, key=wers.get)  # Whisper sometimes blanks/truncates a clean clip; keep the better of 2 ASR models
        hyp = hyps[best]
        I, tp = loud(p)
        row = dict(asr=hyp, asr_model=best, **{f"wer_{n.split('.')[0]}": round(v, 3) for n, v in wers.items()}, wer=round(jiwer.wer(norm(text), norm(hyp)), 3), cer=round(jiwer.cer(norm(text), norm(hyp)), 3),
                   lufs=I, true_peak_dbfs=tp,
                   rz_ref=round(cos(r, R["ref"]), 3), rz_held=round(cos(r, R["held"]), 3), rz_narr=round(cos(r, R["narr"]), 3),
                   ec_ref=round(cos(e, E["ref"]), 3), ec_held=round(cos(e, E["held"]), 3), ec_narr=round(cos(e, E["narr"]), 3))
        if lid in omni:
            row["rz_omni_same_line"] = round(cos(r, omni[lid][0]), 3); row["ec_omni_same_line"] = round(cos(e, omni[lid][1]), 3)
        row.update(artifacts(p, len(text.split())))
        rows[lid] = row
        res["engines"][eng] = {"lines": rows, "partial": True}; json.dump(res, open(out, "w"), indent=1)  # resumable per line
        print(eng, lid, json.dumps(row), flush=True)
    if rows:
        keys = [k for k, v in next(iter(rows.values())).items() if isinstance(v, (int, float)) and not isinstance(v, bool)]
        mean = {k: round(float(np.mean([r[k] for r in rows.values() if r.get(k) is not None])), 3) for k in keys}
        res["engines"][eng] = {"lines": rows, "mean": mean}
        json.dump(res, open(out, "w"), indent=1)  # save after every engine (OOM-safe)
json.dump(res, open(out, "w"), indent=1)
print("wrote", out)
