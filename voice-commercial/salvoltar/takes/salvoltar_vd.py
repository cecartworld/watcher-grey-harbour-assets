import glob, os, time
import torch, soundfile as sf
torch.set_num_threads(4)
from qwen_tts import Qwen3TTSModel
snap = sorted(glob.glob(os.path.expanduser("~/.cache/huggingface/hub/models--Qwen--Qwen3-TTS-12Hz-1.7B-VoiceDesign/snapshots/*")))[-1]
m = Qwen3TTSModel.from_pretrained(snap, device_map="cpu", dtype=torch.bfloat16, attn_implementation="sdpa")
TEXT = "It is all gonna change! Salvoltar says so!"
INSTRUCT = ("A deep bass voice of an old man in his seventies, low pitch, gravelly and resonant, speaking slowly and "
            "majestically. Spanish Catalan accent with rolled Rs and a gentle sing-song lilt. Proud, mysterious and grand, "
            "like an old fortune-teller machine at a seaside carnival.")
for seed in [42, 43, 44]:
    out = f"/tmp/salv/raw/salvoltar_s{seed}.wav"
    if os.path.exists(out): continue
    torch.manual_seed(seed); t = time.time()
    wavs, sr = m.generate_voice_design(text=TEXT, instruct=INSTRUCT, language="English")
    sf.write(out + ".tmp.wav", wavs[0], sr, subtype="PCM_16"); os.replace(out + ".tmp.wav", out)
    print(f"seed {seed}: {time.time()-t:.1f}s for {len(wavs[0])/sr:.2f}s sr={sr}", flush=True)
print("VD_DONE", flush=True)
