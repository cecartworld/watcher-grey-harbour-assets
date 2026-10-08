"""Render the 4 test lines with Chatterbox (Resemble AI, MIT) zero-shot from the Watcher reference.
usage: python render_chatterbox.py <std|turbo> <outdir> [exaggeration] [cfg] [temperature]"""
import json, os, sys, time, resource
import torch, torchaudio
torch.set_num_threads(int(os.environ.get("THREADS", "4")))
variant, outdir = sys.argv[1], sys.argv[2]
ex = float(sys.argv[3]) if len(sys.argv) > 3 else 0.5
cfg = float(sys.argv[4]) if len(sys.argv) > 4 else 0.5
temp = float(sys.argv[5]) if len(sys.argv) > 5 else 0.8
os.makedirs(outdir, exist_ok=True)
VC = "/workspace/watcher-grey-harbour/voice-commercial"
REF = f"{VC}/ref/watcher-ref-71e02957-16k.wav"
t0 = time.time()
if variant == "turbo":
    from chatterbox.tts_turbo import ChatterboxTurboTTS as M
else:
    from chatterbox.tts import ChatterboxTTS as M
m = M.from_pretrained(device="cpu")
print(f"loaded in {time.time()-t0:.1f}s, maxrss {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss/1024:.0f} MB", flush=True)
m.prepare_conditionals(REF, exaggeration=ex)
log = []
for l in [x for x in json.load(open(f"{VC}/lines.json")) if not os.environ.get("ONLY") or x["id"] in os.environ["ONLY"].split(",")]:
    torch.manual_seed(42)
    t = time.time()
    kw = dict(temperature=temp)
    if variant != "turbo":
        kw.update(exaggeration=ex, cfg_weight=cfg)
    wav = m.generate(l["text"], **kw)
    dt = time.time() - t
    dur = wav.shape[-1] / m.sr
    torchaudio.save(f"{outdir}/{l['id']}.wav", wav.cpu(), m.sr)
    print(f"{l['id']}: {dt:.1f}s for {dur:.1f}s audio (RTF {dt/dur:.2f}) maxrss {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss/1024:.0f} MB", flush=True)
    log.append(dict(id=l["id"], synth_s=round(dt, 1), audio_s=round(dur, 2)))
json.dump(dict(variant=variant, exaggeration=ex, cfg=cfg, temperature=temp, sr=m.sr, lines=log), open(f"{outdir}/render{os.environ.get('ONLY','') and '-'+os.environ['ONLY']}.json", "w"), indent=1)
