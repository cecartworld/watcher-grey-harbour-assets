# Status — batch voice-07 (indices 151–175)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–06)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 20 |
| Group B (`B-other-or-unassigned`) | 5 |
| Failed / silent | 0 |

## Cumulative after 175 (indices 1–175)

| metric | count |
|--------|------:|
| Processed | 175 |
| Group A | 145 |
| Group B | 28 |
| Failed / silent | 2 |
| Remaining public | 264 (indices 176–439) |

## Group A this batch (sim ≥ 0.78)

ep152 Wheel Of Cheese (0.852), ep153 Big Friend (0.810), ep154 Causing A Skirmish (0.791), ep155 Just A Slice (0.829), ep156 Nervous Inmates (0.852), ep158 Are They Electric? (0.855), ep159 Vibrant Florals (0.847), ep160 Turning To Jerky (0.849), ep161 You Never Quit (0.861), ep162 Flipping Nickels (0.832), ep164 Seahorse of Pearl (0.853), ep165 Across The Wires (0.850), ep166 Surfer Squatch (0.806), ep167 Fragile Mystery (0.849), ep168 File A Complaint (0.800), ep169 Clap For Courage (0.859), ep170 Only Grazed It (0.826), ep173 Paints The Air (0.803), ep174 Hull Number 498 (0.804), ep175 Bad Juju (0.886)

Near-threshold A (spot-check later): ep154 Causing A Skirmish **0.791**.

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 172 | `QeZclKYan0A` | Kindness Ripples | 0.623 | lowest this batch; very short ASR (“That's quite a barnacle.”) — sparse / other speaker |
| 157 | `YmM9BmwXFpE` | The Splashman 500 | 0.744 | ad/product VO (“Splashband 500 underwater radio… three Grogan”) |
| 151 | `L5bqGucLa7A` | Don’t Open The Door | 0.761 | mixed/on-camera + Watcher-ish close; under threshold |
| 163 | `Bw_5jth9bhI` | Shovels Up | 0.767 | panicked on-camera dialogue (“It's coming back!”) mixed with narration |
| 171 | `cvT7ahAL0Ks` | Snake Paprika | 0.780 | vendor/ad chant (“Smoke paprika… caravan”); edge just under 0.78 |

No British cluster invented this batch (no clear accent evidence from embeddings or ASR).

## Failed / silent

None this batch.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep151–ep175-*.wav` (25 new; 175 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests **appended**)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests **appended**)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged; still ep055 + ep078)
- Results: `voice-catalogue/_work/batch-07-results.jsonl`, `batch-07-meta.json`
- Script: `voice-catalogue/_work/process_batch07.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Blockers

- None for batch 07. All 25 mp4s present under `videos/batch-07/`.
- Finer accent clustering and British detection still deferred; Group B remains the holding bin.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
- Edge band: Snake Paprika **0.780** (just under A), Don’t Open The Door 0.761 / Shovels Up 0.767.
