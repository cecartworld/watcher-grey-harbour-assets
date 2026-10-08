import os, sys
os.environ.setdefault("HF_HUB_OFFLINE", "1")
sys.path.insert(0, "/workspace/tools/pylibs-watcherclean")
sys.path.append("/workspace/tools/pylibs-resemblyzer")
import numpy as np, soundfile as sf, torch
torch.set_num_threads(int(os.environ.get("TORCH_THREADS", "3")))

ROOT = "/workspace/watcher-grey-harbour/voice-clone-upload/watcher-only-v2"
WORK = ROOT + "/_work"
CAT = "/workspace/watcher-grey-harbour/voice-catalogue"
SRC = CAT + "/groups/A-ebb-and-flow-reference/audio"          # original 16k mono
VOC = CAT + "/group-A-ebb-and-flow-CLEAN/cleaned"             # htdemucs vocals 16k mono
REF = "/workspace/VoiceStudio/omnivoice_data/voices/71e02957.wav"

_ecapa = None
def ecapa():
    global _ecapa
    if _ecapa is None:
        from speechbrain.inference.speaker import EncoderClassifier
        _ecapa = EncoderClassifier.from_hparams(source="speechbrain/spkrec-ecapa-voxceleb",
            savedir="/workspace/tools/tts-commercial/models/spkrec-ecapa-voxceleb", run_opts={"device": "cpu"})
    return _ecapa

def emb_ecapa(y):
    with torch.no_grad():
        e = ecapa().encode_batch(torch.from_numpy(np.asarray(y, np.float32))[None]).squeeze().numpy()
    return e / np.linalg.norm(e)

def emb_ecapa_batch(ys):
    L = max(len(y) for y in ys)
    x = np.zeros((len(ys), L), np.float32); rel = np.zeros(len(ys), np.float32)
    for i, y in enumerate(ys): x[i, :len(y)] = y; rel[i] = len(y) / L
    with torch.no_grad():
        e = ecapa().encode_batch(torch.from_numpy(x), torch.from_numpy(rel)).squeeze(1).numpy()
    return e / np.linalg.norm(e, axis=1, keepdims=True)

_rz = None
def rz():
    global _rz
    if _rz is None:
        from resemblyzer import VoiceEncoder
        _rz = VoiceEncoder("cpu", verbose=False)
    return _rz

def emb_rz(y):
    # no VAD trimming inside: y is already a speech span at 16 kHz
    y = np.asarray(y, np.float32)
    if len(y) < 16000 * 0.8:
        y = np.pad(y, (0, int(16000 * 0.8) - len(y)))
    e = rz().embed_utterance(y)
    return e / np.linalg.norm(e)

def load16(p):
    y, sr = sf.read(p, dtype="float32", always_2d=True)
    y = y.mean(1)
    if sr != 16000:
        import torchaudio
        y = torchaudio.functional.resample(torch.from_numpy(y), sr, 16000).numpy()
    return y
