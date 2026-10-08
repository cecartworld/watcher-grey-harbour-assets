# Status — batch voice-06 (indices 126–150)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–05)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 20 |
| Group B (`B-other-or-unassigned`) | 5 |
| Failed / silent | 0 |

## Cumulative after 150 (indices 1–150)

| metric | count |
|--------|------:|
| Processed | 150 |
| Group A | 125 |
| Group B | 23 |
| Failed / silent | 2 |
| Remaining public | 289 (indices 151–439) |

## Group A this batch (sim ≥ 0.78)

ep126 Hungry For Science (0.864), ep127 Observation Fee (0.822), ep129 Two Shells For Memories (0.903), ep131 Ink Dries Fast (0.865), ep132 Folding The Fog (0.788), ep134 Saint Patrick’s Day Whisky (0.843), ep135 Iam The NEWS! (0.828), ep137 Reigning Frogs (0.792), ep138 Draven and The Dynamic Dozen! (0.845), ep139 Buried Treasure (0.804), ep140 Do You Remember? (0.889), ep141 The Gulls Gossip! (0.829), ep142 Forgot Its Own Song (0.867), ep143 Chess Catastrophe (0.824), ep144 Root Beer Barrel? (0.813), ep145 42 Groten In The Moonlight (0.861), ep146 You’re In Good Wings (0.805), ep147 Pier Library Book Faire (0.870), ep148 Gold Rain (0.890), ep150 Salt Baptizes (0.874)

Near-threshold A (spot-check later): ep132 Folding The Fog **0.788**, ep137 Reigning Frogs **0.792**.

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 136 | `daNzKg66MuQ` | Meet MEAT Clown | 0.739 | lowest this batch; ad/jingle VO (“20% off at the Grey Harbor Tavern…”) |
| 130 | `Dd_HUPgeVl8` | Harbour Pops | 0.744 | lab/ad VO (“Biology Engineer at Cycorp Labs…”) not classic Watcher |
| 128 | `NeWG1OeSZgs` | Fog Forgives Nothing | 0.756 | very short ASR (garbled title line); sparse speech |
| 149 | `kmNMa8qkxhA` | Mirror Of Time | 0.762 | carnival-barker / other speaker (“See your past life…”) |
| 133 | `aDQT5A-fGCs` | We’re This Fearless | 0.762 | on-camera tourists (“Hold still, I'm grabbing a shot…”) |

No British cluster invented this batch (no clear accent evidence from embeddings or ASR).

## Failed / silent

None this batch.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep126–ep150-*.wav` (25 new; 150 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests **appended**)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests **appended**)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged; still ep055 + ep078)
- Results: `voice-catalogue/_work/batch-06-results.jsonl`, `batch-06-meta.json`
- Script: `voice-catalogue/_work/process_batch06.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Blockers

- None for batch 06. All 25 mp4s present under `videos/batch-06/`.
- Finer accent clustering and British detection still deferred; Group B remains the holding bin.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
- Edge band continues just under A: Fog Forgives Nothing 0.756 / Mirror Of Time 0.762 / We’re This Fearless 0.762.
