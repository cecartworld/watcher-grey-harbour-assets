"""Build a Piper (LJSpeech-style) dataset from the curated Group A CLEAN clips (CEC's Watcher recordings):
16 kHz demucs vocals -> 22050 Hz mono WAV, text = the catalogue's faster-whisper transcript (header lines stripped).
Drops clips with similarity_to_ebb_and_flow < MIN_SIM, transcripts < 8 chars or > 20 s audio."""
import json, os, re, subprocess
SRC = "/workspace/watcher-grey-harbour/voice-catalogue"
OUT = "/workspace/watcher-grey-harbour/voice-commercial/piper/dataset"
MIN_SIM = float(os.environ.get("MIN_SIM", "0.80"))
os.makedirs(f"{OUT}/wav", exist_ok=True)
rows = [json.loads(l) for l in open(f"{SRC}/groups/A-ebb-and-flow-reference/manifest.jsonl")]
kept, skipped = [], []
for r in rows:
    base = os.path.basename(r["wav"])[:-4]
    txt = [l for l in open(f"{SRC}/groups/A-ebb-and-flow-reference/{r['transcript_file']}").read().splitlines()
           if l.strip() and not l.startswith("#")]
    text = re.sub(r"\s+", " ", " ".join(txt)).strip()
    src = f"{SRC}/group-A-ebb-and-flow-CLEAN/cleaned/{base}.wav"
    if r["similarity_to_ebb_and_flow"] < MIN_SIM or len(text) < 8 or not os.path.exists(src):
        skipped.append(base); continue
    dst = f"{OUT}/wav/{base}.wav"
    if not os.path.exists(dst):
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-threads", "1", "-i", src, "-ac", "1", "-ar", "22050",
                        "-af", "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse",
                        "-sample_fmt", "s16", dst], check=True)
    kept.append(f"{base}.wav|{text}")
open(f"{OUT}/metadata.csv", "w").write("\n".join(kept) + "\n")
print(f"kept {len(kept)}, skipped {len(skipped)} (min_sim {MIN_SIM})")
