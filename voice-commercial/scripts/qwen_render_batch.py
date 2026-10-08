"""Batch-render Watcher dialogue with the approved Qwen3-TTS clone setup (raw whole-line takes, resumable).
Settings = exactly what produced the approved samples/qwen3tts-1.7b renders:
  model Qwen/Qwen3-TTS-12Hz-1.7B-Base (local HF snapshot), bf16, CPU, attn sdpa
  clone prompt: ref/watcher-ref-71e02957-16k.wav + ref/watcher-ref.txt, ICL mode (x_vector_only_mode=False)
  language "English", model default sampling (generate_config.json), torch.manual_seed(42) before every line
usage (qwen3tts venv): qwen_render_batch.py --lines dialogue.json --raw-dir <dir>   [lines: [{"id","text"}, ...]]"""
import argparse, glob, json, os, time
import torch, soundfile as sf
ap = argparse.ArgumentParser(); ap.add_argument("--lines", required=True); ap.add_argument("--raw-dir", required=True)
ap.add_argument("--seed", type=int, default=42); ap.add_argument("--threads", type=int, default=4)
a = ap.parse_args(); torch.set_num_threads(a.threads); os.makedirs(a.raw_dir, exist_ok=True)
from qwen_tts import Qwen3TTSModel
VC = "/workspace/watcher-grey-harbour/voice-commercial"
snap = sorted(glob.glob(os.path.expanduser("~/.cache/huggingface/hub/models--Qwen--Qwen3-TTS-12Hz-1.7B-Base/snapshots/*")))[-1]
m = Qwen3TTSModel.from_pretrained(snap, device_map="cpu", dtype=torch.bfloat16, attn_implementation="sdpa")
prompt = m.create_voice_clone_prompt(ref_audio=f"{VC}/ref/watcher-ref-71e02957-16k.wav",
                                     ref_text=open(f"{VC}/ref/watcher-ref.txt").read().strip(), x_vector_only_mode=False)
for l in json.load(open(a.lines)):
    out = f"{a.raw_dir}/{l['id']}.wav"
    if os.path.exists(out): continue
    torch.manual_seed(a.seed); t = time.time()
    wavs, sr = m.generate_voice_clone(text=" ".join(l["text"].split()), language="English", voice_clone_prompt=prompt)
    sf.write(out + ".tmp.wav", wavs[0], sr, subtype="PCM_16"); os.replace(out + ".tmp.wav", out)
    print(f"{l['id']}: {time.time()-t:.1f}s for {len(wavs[0])/sr:.1f}s", flush=True)
