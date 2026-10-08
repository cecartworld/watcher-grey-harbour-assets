"""Render the 4 test lines with VoxCPM (OpenBMB, Apache-2.0 code+weights), continuation-mode cloning
(prompt_wav + its transcript). usage: python render_voxcpm.py <hf_id> <outdir> [cfg] [timesteps]"""
import json, os, sys, time, resource
import torch, soundfile as sf
torch.set_num_threads(int(os.environ.get("THREADS", "4")))
from voxcpm import VoxCPM
hf, outdir = sys.argv[1], sys.argv[2]
cfg = float(sys.argv[3]) if len(sys.argv) > 3 else 2.0
steps = int(sys.argv[4]) if len(sys.argv) > 4 else 10
os.makedirs(outdir, exist_ok=True)
VC = "/workspace/watcher-grey-harbour/voice-commercial"
REF = f"{VC}/ref/watcher-ref-71e02957-16k.wav"
REF_TEXT = open(f"{VC}/ref/watcher-ref.txt").read().strip()
t0 = time.time()
m = VoxCPM.from_pretrained(hf, load_denoiser=False, optimize=False, device="cpu", local_files_only=True)
sr = m.tts_model.sample_rate
print(f"loaded in {time.time()-t0:.1f}s sr={sr} maxrss {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss/1024:.0f} MB", flush=True)
log = []
for l in [x for x in json.load(open(f"{VC}/lines.json")) if not os.environ.get("ONLY") or x["id"] in os.environ["ONLY"].split(",")]:
    torch.manual_seed(42)
    t = time.time()
    wav = m.generate(text=l["text"], prompt_wav_path=REF, prompt_text=REF_TEXT, cfg_value=cfg,
                     inference_timesteps=steps, normalize=False, denoise=False, retry_badcase=True)
    dt = time.time() - t; dur = len(wav) / sr
    sf.write(f"{outdir}/{l['id']}.wav", wav, sr, subtype="PCM_16")
    print(f"{l['id']}: {dt:.1f}s for {dur:.1f}s audio (RTF {dt/dur:.2f}) maxrss {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss/1024:.0f} MB", flush=True)
    log.append(dict(id=l["id"], synth_s=round(dt, 1), audio_s=round(dur, 2)))
json.dump(dict(model=hf, cfg=cfg, timesteps=steps, sr=sr, lines=log), open(f"{outdir}/render{os.environ.get('ONLY','') and '-'+os.environ['ONLY']}.json", "w"), indent=1)
