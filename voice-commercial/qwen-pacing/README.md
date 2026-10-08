# Qwen3-TTS 1.7B: pacing comparison (Watcher of Grey Harbour)

The source is the approved Qwen3-TTS-12Hz-1.7B-Base clone takes in `../samples/qwen3tts-1.7b/` (the same 4 lines and clone setup). Nothing was re-rendered: each take was slowed and its pauses were set.

## Files
| path | what |
|---|---|
| `pace-A-0.92/`, `pace-B-0.87/`, `pace-C-0.82/` | L1–L4 `.wav` (24 kHz, 16-bit mono) + `.mp3`, plus `pace.json` (gaps, LUFS, true peak, F0) |
| `watcher-qwen-pacing-AB.mp3` | 165.6 s. "First, the approved original, for reference" → "Version A, a touch slower" → "Version B, slower" → "Version C, slowest". Each label is followed by a tone and the 4 lines, 1.2 s apart. Labels are Piper en_US-john-medium. |
| `scores-final.json` | Whisper small.en (float32) WER, ECAPA + Resemblyzer similarity, and SQUIM, for all 5 sets with one config |
| `wpm.json` | words per minute per line and overall |
| `spectrogram-B-L4.png` | B L4 with its 7 placed gaps |
| `_trial/` | evidence: rubberband vs atempo trial |

## Method
- **There is no native rate control.** Qwen3-TTS *Base* (the clone model) has no speed, rate or instruct parameter; `instruct` exists only on the CustomVoice/VoiceDesign models. So each line is post-processed.
- **Stretch: ffmpeg `atempo`** (WSOLA, keeps pitch). In a trial at 0.87 I rejected rubberband (R2, both smooth and crisp): SQUIM PESQ was 1.18–1.73 and STOI 0.72–0.87, which is audible phasiness. atempo gave PESQ 3.04 and STOI 0.97.
- **Pitch is unchanged.** The pyin F0 median of each line stays within about ±2.7 Hz of the source (63.9–69.3 Hz against 65.8–67.3 Hz), with no trend against tempo. That is estimator noise, not a pitch shift.
- **Gaps:** after a full stop (also ? and !) the total pause is set to 0.58 s; after a comma, ; or : it is 0.45 s.
  - Pauses are found by combining Whisper (float32) word times with quiet runs below peak −42 dB.
  - 60 ms after the word and 40 ms before the next word are kept untouched, and only the middle is replaced with digital silence.
  - Breaths inside pauses are removed. Room tone could be added at the game mixer if wanted.
  - Lead 0.12 s, tail 0.30 s.
- **Loudness:** −18.0 LUFS integrated (pyloudnorm), with a true-peak ceiling of −1.5 dBTP (alimiter only if needed). Result: −1.7 to −1.9 dBTP.

## Results (means over L1–L4; ASR whisper small.en float32, beam 5)
| set | WER | ECAPA vs held-out ref | Resemblyzer vs held-out | ECAPA vs OmniVoice same line | Resemblyzer vs OmniVoice same line | ECAPA vs approved narration | SQUIM PESQ / STOI | WPM overall (articulation) | L4 dur |
|---|---|---|---|---|---|---|---|---|---|
| OmniVoice (current pacing reference) | 3.5% | 0.720 | 0.834 | 1 | 1 | 0.810 | 2.40 / 0.91 | **172.5** (215) | 18.77 s |
| Qwen raw (approved) | 3.5% | 0.727 | 0.851 | 0.688 | 0.885 | 0.641 | 2.93 / 0.99 | 204.3 (206) | 14.24 s |
| A 0.92x | 5.1% | 0.731 | 0.840 | 0.687 | 0.917 | 0.645 | 3.07 / 0.98 | 181.5 (211) | 16.69 s |
| **B 0.87x** | **4.5%** | **0.734** | 0.838 | **0.691** | 0.911 | **0.650** | 3.04 / 0.97 | **173.5** (200) | 17.43 s |
| C 0.82x | 5.1% | 0.735 | 0.837 | 0.685 | 0.908 | 0.639 | 3.01 / 0.98 | 164.6 (188) | 18.25 s |

- **The 3.5% WER floor is shared by every set, OmniVoice included.** It comes from a proper noun and a homophone: "Grey Harbour" is heard as "Groton here", and "sea" as "C" in L3. It is not a real error.
- **The extra errors are all in L4:** "asked" is heard as "ask", "Return" as "Turn", and in some runs "vessels" as "vessel". In the raw take these words are already weakly spoken: the -ed release is only −38 dB, and "Re-" lasts about 70 ms. Slowing with atempo alone, with no gap edits, also turns "Return" into "Turn", so the gap editor is not cutting words. Listen at L4, about 11–12 s, in B.
- **Slowing does not hurt the clone.** ECAPA vs the held-out reference goes up slightly (0.727 → 0.731–0.735). Resemblyzer vs the held-out reference drops by 0.011–0.014, while Resemblyzer vs OmniVoice goes up (0.885 → 0.91). There is no meaningful difference between A, B and C.

## Recommendation: B (0.87x)
- B's overall pace (173.5 WPM) matches OmniVoice (172.5) within 1%. A is still 5% faster and C is 5% slower.
- B has the best WER of the three slowed sets and the highest ECAPA vs the held-out reference, vs OmniVoice and vs the approved narration.
- If CEC finds B slightly sleepy, A is the fallback. C starts to sound drawn out: its articulation rate is 188 WPM against OmniVoice's 215.

## Batch settings for game dialogue
```
scripts/watcher_dialogue_batch.sh <lines.json> <out_dir> 0.87
# lines.json: [{"id": "watcher_001", "text": "..."}, ...]
```
1. Render (qwen3tts-venv, `scripts/qwen_render_batch.py`, resumable, writes `<out>/raw/`):
   - Qwen3-TTS-12Hz-1.7B-Base, local snapshot, bf16, CPU, sdpa attention, 4 threads.
   - ICL clone prompt `ref/watcher-ref-71e02957-16k.wav` + `ref/watcher-ref.txt` (x_vector_only_mode=False).
   - language "English", default sampling, `torch.manual_seed(42)` per line.
2. Pace (eval-venv, `scripts/qwen_pace.py`):
   - `--tempo 0.87 --stretch atempo --stop-gap 0.58 --comma-gap 0.45 --lead 0.12 --tail 0.30 --lufs -18 --tp -1.5 --mp3`
   - Gap detection uses Whisper small.en float32 word timestamps.
3. QA, optional: `ASRS=small.en:float32 ../scripts/eval_engines.py <dir>/<name>/<id>.wav-layout <scores.json> <name>` (run from voice-commercial/ via scripts/guard.sh and the eval-venv python; it reads ids from lines.json, so adapt it for a new lines file). If a line has real word errors, re-render it with `--seed 43`.
- Both steps run under `scripts/guard.sh` (nice 10, OOM-first, killed if MemAvailable < 700 MB), one at a time.
- faster-whisper int8 word timestamps are broken on this box (ctranslate2 4.8.2), so use float32.
