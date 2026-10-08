import sys
from faster_whisper import WhisperModel
m = WhisperModel("small.en", device="cpu", compute_type="int8")
for f in sys.argv[1:]:
    segs,_ = m.transcribe(f, word_timestamps=True)
    words=[]
    for s in segs:
        for w in s.words: words.append(f"{w.word.strip()}[{w.start:.2f}-{w.end:.2f}]")
    print(f, ' '.join(words))
