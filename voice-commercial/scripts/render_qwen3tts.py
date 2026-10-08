"""Render the 4 test lines with Qwen3-TTS Base (Alibaba Qwen, Apache-2.0 code+weights), ICL voice clone
(ref audio + its transcript). usage: python render_qwen3tts.py <hf_id> <outdir>"""
import json, os, sys, time, resource
import torch, soundfile as sf
torch.set_num_threads(int(os.environ.get("THREADS", "4")))
from qwen_tts import Qwen3TTSModel
hf, outdir = sys.argv[1], sys.argv[2]
os.makedirs(outdir, exist_ok=True)
VC = "/workspace/watcher-grey-harbour/voice-commercial"
REF = f"{VC}/ref/watcher-ref-71e02957-16k.wav"
REF_TEXT = open(f"{VC}/ref/watcher-ref.txt").read().strip()
dtype = getattr(torch, os.environ.get("DTYPE", "bfloat16"))
t0 = time.time()
m = Qwen3TTSModel.from_pretrained(hf, device_map="cpu", dtype=dtype, attn_implementation="sdpa")
print(f"loaded in {time.time()-t0:.1f}s maxrss {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss/1024:.0f} MB", flush=True)
prompt = m.create_voice_clone_prompt(ref_audio=REF, ref_text=REF_TEXT, x_vector_only_mode=False)
log = []
for l in [x for x in json.load(open(f"{VC}/lines.json")) if not os.environ.get("ONLY") or x["id"] in os.environ["ONLY"].split(",")]:
    torch.manual_seed(42)
    t = time.time()
    wavs, sr = m.generate_voice_clone(text=l["text"], language="English", voice_clone_prompt=prompt)
    wav = wavs[0]; dt = time.time() - t; dur = len(wav) / sr
    sf.write(f"{outdir}/{l['id']}.wav", wav, sr, subtype="PCM_16")
    print(f"{l['id']}: {dt:.1f}s for {dur:.1f}s audio (RTF {dt/dur:.2f}) maxrss {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss/1024:.0f} MB", flush=True)
    log.append(dict(id=l["id"], synth_s=round(dt, 1), audio_s=round(dur, 2)))
json.dump(dict(model=hf, dtype=str(dtype), sr=sr, lines=log), open(f"{outdir}/render{os.environ.get('ONLY','') and '-'+os.environ['ONLY']}.json", "w"), indent=1)
