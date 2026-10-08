# Status — batch voice-05 (indices 101–125)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–04)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 21 |
| Group B (`B-other-or-unassigned`) | 4 |
| Failed / silent | 0 |

## Cumulative after 125 (indices 1–125)

| metric | count |
|--------|------:|
| Processed | 125 |
| Group A | 105 |
| Group B | 18 |
| Failed / silent | 2 |
| Remaining public | 314 (indices 126–439) |

## Group A this batch (sim ≥ 0.78)

ep101 Bleached By Brine (0.861), ep102 Flameless Lanterns (0.859), ep103 Tired Doctor (0.874), ep105 Cheese Monster (0.844), ep106 Triangle 734 (0.854), ep107 Salvoltarr Fortunes (0.791), ep108 Polite Invitation (0.833), ep109 Crustacean Calculates (0.827), ep110 Bilge Rats (0.857), ep111 Seaweed Sprint (0.887), ep112 Feather Duster (0.839), ep114 Odin’s Ravens (0.826), ep115 Chance of Frog Rain (0.784), ep117 In Iron Suits (0.871), ep118 Sandy Sentries (0.879), ep119 One Lone Gesture (0.835), ep120 Turned Inside Out (0.855), ep121 Laboratory Sea Coal (0.847), ep122 Where Wolf? There Wolf (0.832), ep124 Brine and Alley Dust (0.847), ep125 Lantern Omen (0.823)

Near-threshold A (spot-check later): ep115 Chance of Frog Rain **0.784**, ep107 Salvoltarr Fortunes **0.791**.

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 116 | `sdWKQ4l0Elo` | Moonbathing In Moonbeams | 0.563 | lowest this batch; ASR garbled / likely non-Watcher or heavy FX mix |
| 123 | `oExcHKvS-9Y` | Flower Dolphin Race | 0.727 | short alternate line (“I made the flower necklaces…”) |
| 104 | `hFCahJL6lqM` | Sponge Anchor | 0.775 | edge band; song-ish / playful delivery (“Sponge anchor…”) |
| 113 | `1PXe3GLfwtg` | Terpsichore My Friend | 0.777 | edge band; conversational address (Terpsichore), not classic Watcher VO |

No British cluster invented this batch (no clear accent evidence from embeddings or ASR).

## Failed / silent

None this batch.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep101–ep125-*.wav` (25 new; 125 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests **appended**)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests **appended**)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged; still ep055 + ep078)
- Results: `voice-catalogue/_work/batch-05-results.jsonl`, `batch-05-meta.json`
- Script: `voice-catalogue/_work/process_batch05.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Blockers

- None for batch 05. All 25 mp4s present under `videos/batch-05/`.
- Finer accent clustering and British detection still deferred; Group B remains the holding bin.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
- Edge B band ~0.77–0.78 continues (Sponge Anchor 0.775 / Terpsichore 0.777 just under A).
