# Status — batch voice-08 (indices 176–200)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–07)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 21 |
| Group B (`B-other-or-unassigned`) | 3 |
| Failed / silent | 1 |

## Cumulative after 200 (indices 1–200)

| metric | count |
|--------|------:|
| Processed | 200 |
| Group A | 166 |
| Group B | 31 |
| Failed / silent | 3 |
| Remaining public | 239 (indices 201–439) |

## Group A this batch (sim ≥ 0.78)

ep176 Uncork The Day (0.820), ep177 Knuckles Of Foam (0.842), ep178 Omen With A Shine (0.840), ep179 Silver Postcards (0.855), ep180 Dry Seat (0.823), ep182 Keeps Its Grain (0.849), ep183 Ragged Sky (0.830), ep184 Return When Ready (0.865), ep186 Feral Friend (0.816), ep187 Docks Applaud (0.837), ep188 Cursed Fruit (0.880), ep189 Knot Knows Not (0.837), ep190 Catching Fever (0.872), ep191 Salt And Scripture (0.838), ep192 Laboratory Issues (0.861), ep193 Keep Your Hands (0.847), ep195 Instantaneous Karma (0.789), ep196 Cure That Scurvy (0.855), ep198 Surface Rust (0.863), ep199 Hull Still Knows (0.870), ep200 Exclamation Marks (0.873)

Near-threshold A (spot-check later): ep195 Instantaneous Karma **0.789**.

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 181 | `PA7qT9cL4NA` | Moonlight On Foam | 0.753 | mixed/other VO (“paycheck… woman in white drifting”); under threshold |
| 194 | `TDNpK1bFv_I` | Last Year’s Print | 0.763 | on-camera / dock chatter (“high water… last year's print”) mixed with narration |
| 197 | `3rqu0GsvB5Y` | Watch The Gulls | 0.764 | multi-speaker / product chatter (“engravings… mini…”) mixed; under threshold |

No British cluster invented this batch (no clear accent evidence from embeddings or ASR).

## Failed / silent

| index | id | short title | reason |
|------:|----|-------------|--------|
| 185 | `3CpJcj-KZ2A` | What A Drag | no_speech_or_music_only: ASR empty / negligible speech (RMS present; music/SFX-only or no voiced dialogue) |

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep176–ep200-*.wav` (25 new; 200 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests **appended**)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests **appended**)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (now ep055 + ep078 + **ep185**)
- Results: `voice-catalogue/_work/batch-08-results.jsonl`, `batch-08-meta.json`
- Script: `voice-catalogue/_work/process_batch08.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Blockers

- None for batch 08. All 25 mp4s present under `videos/batch-08/`.
- Finer accent clustering and British detection still deferred; Group B remains the holding bin.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
- Edge band: Instantaneous Karma **0.789** (just over A); Moonlight On Foam 0.753 / Last Year’s Print 0.763 / Watch The Gulls 0.764.
