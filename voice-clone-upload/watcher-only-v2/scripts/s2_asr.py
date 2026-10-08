# word timestamps for all 324 Group A clips (on the htdemucs vocal stems)
import glob, json, os, time
from common import *
from faster_whisper import WhisperModel
m = WhisperModel("small.en", device="cpu", compute_type="int8", cpu_threads=4)
out = WORK + "/asr"; os.makedirs(out, exist_ok=True)
files = sorted(glob.glob(VOC + "/*.wav")); t0 = time.time()
for i, f in enumerate(files):
    b = os.path.basename(f)[:-4]; o = f"{out}/{b}.json"
    if os.path.exists(o): continue
    segs, info = m.transcribe(f, language="en", beam_size=1, best_of=1, word_timestamps=True, vad_filter=False,
                              condition_on_previous_text=False)
    words = []; segl = []
    for s in segs:
        segl.append(dict(start=s.start, end=s.end, text=s.text, no_speech=s.no_speech_prob, logp=s.avg_logprob))
        for w in (s.words or []):
            words.append(dict(start=w.start, end=w.end, w=w.word, p=w.probability))
    json.dump(dict(segments=segl, words=words, dur=info.duration), open(o, "w"))
    if i % 20 == 0: print(i, b, round(time.time()-t0), "s", flush=True)
print("done", len(files))
