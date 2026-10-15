"""Score Watcher TTS outputs: Resemblyzer cosine similarity (same method as voice-catalogue/METHOD.md)
against the Ebb And Flow reference and the approved pier-pirate narration, plus a faster-whisper transcript.
Run: PYTHONPATH=/workspace/tools/pylibs-resemblyzer /workspace/VoiceStudio/.venv/bin/python eval_voice.py a.wav b.wav ..."""
import sys, warnings
warnings.filterwarnings("ignore")
import numpy as np
from resemblyzer import VoiceEncoder, preprocess_wav
from faster_whisper import WhisperModel
REF = "/workspace/watcher-grey-harbour/voice-catalogue/voicestudio-watcher-refs/00-ep439-Ebb-And-Flow.wav"
NARR = "/workspace/watcher-grey-harbour/pier-pirate/audio/watcher-narration.wav"
enc = VoiceEncoder(device="cpu", verbose=False)
e_ref = enc.embed_utterance(preprocess_wav(REF))
e_nar = enc.embed_utterance(preprocess_wav(NARR))
print(f"narration vs ref: {float(np.dot(e_ref, e_nar)):.3f}")
asr = WhisperModel("small.en", device="cpu", compute_type="int8")
for f in sys.argv[1:]:
    e = enc.embed_utterance(preprocess_wav(f))
    segs, _ = asr.transcribe(f, language="en", beam_size=5)
    text = " ".join(s.text.strip() for s in segs)
    print(f"{f}\n  sim_ref={float(np.dot(e_ref, e)):.3f} sim_narration={float(np.dot(e_nar, e)):.3f}\n  asr: {text}")
