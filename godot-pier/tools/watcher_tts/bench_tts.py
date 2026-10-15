"""In-process OmniVoice latency bench: python bench_tts.py <float16|bfloat16|float32> <steps,steps,...> [threads]"""
import os, sys, time
sys.path.insert(0, "/workspace/VoiceStudio/backend"); sys.path.insert(0, "/workspace/VoiceStudio")
os.environ["HF_HUB_OFFLINE"] = "1"
import torch, torchaudio
if len(sys.argv) > 3:
    torch.set_num_threads(int(sys.argv[3]))
from omnivoice.models.omnivoice import OmniVoice
dt = {"float16": torch.float16, "bfloat16": torch.bfloat16, "float32": torch.float32}[sys.argv[1]]
steps = [int(s) for s in sys.argv[2].split(",")]
m = OmniVoice.from_pretrained("k2-fsa/OmniVoice", device_map="cpu", dtype=dt, load_asr=False)
ref = "/workspace/VoiceStudio/omnivoice_data/voices/71e02957.wav"
rt = ("Folks come and go. Same tie, different day. Can't help but watch them float past. "
      "Wonder where they're headed. Wonder if I'll ever follow.")
crop = float(os.environ.get("REF_CROP", "0"))
if crop > 0:
    w, sr = torchaudio.load(ref)
    ref = (w[:, : int(crop * sr)], sr)
    rt = os.environ.get("REF_TEXT", rt)
p = m.create_voice_clone_prompt(ref, ref_text=rt, preprocess_prompt=True)
tag = os.environ.get("TAG", "")
txt = os.environ.get("BENCH_TEXT", "The tide keeps the receipts. Yours is not due yet.")
t = time.time(); m.generate(text="The fog is in.", language="en", voice_clone_prompt=p, num_step=4)
print(f"warmup {time.time()-t:.2f}s threads={torch.get_num_threads()}", flush=True)
for s in steps:
    t = time.time()
    w = m.generate(text=txt, language="en", voice_clone_prompt=p, num_step=s, guidance_scale=2.0,
                   speed=1.0, denoise=True, postprocess_output=True)[0]
    d = time.time() - t
    print(f"{sys.argv[1]} steps={s} gen={d:.2f}s audio={w.shape[-1]/24000:.2f}s", flush=True)
    torchaudio.save(f"/tmp/bench_{sys.argv[1]}_{s}{tag}.wav", w.float().cpu(), 24000)
