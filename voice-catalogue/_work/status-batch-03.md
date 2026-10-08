# Status — batch voice-03 (indices 51–75)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–02)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 22 |
| Group B (`B-other-or-unassigned`) | 2 |
| Failed / silent | 1 |

## Cumulative after 75 (indices 1–75)

| metric | count |
|--------|------:|
| Processed | 75 |
| Group A | 63 |
| Group B | 11 |
| Failed / silent | 1 |
| Remaining public | 364 (indices 76–439) |

## Group A this batch (sim ≥ 0.78)

ep051 Thought Clouds (0.886), ep052 Heavy With Silver (0.791), ep056 Dozed Off (0.875), ep057 Sand Witch (0.819), ep058 Cracks Like Bark (0.834), ep059 Sea Scorpions (0.822), ep060 Time Chaser (0.796), ep061 Hits The Target (0.820), ep062 Family Crest (0.833), ep063 Invisible Girl (0.810), ep064 Mesmerizing Tactics (0.782), ep065 Bureaucracy Scuttles (0.847), ep066 Sea Gets First Word (0.873), ep067 Saltwater Calling (0.853), ep068 Enough Shelter (0.850), ep069 This Little Lagoon (0.873), ep070 Every Hull Has Secrets (0.830), ep071 Famous MEAT Clown (0.817), ep072 Time Is Ticking (0.780), ep073 Let It Swirl (0.827), ep074 Pin Their Ghosts (0.881), ep075 Monkey Business (0.827)

Near-threshold A (spot-check later): ep072 Time Is Ticking **0.780**, ep064 Mesmerizing Tactics **0.782**, ep052 Heavy With Silver **0.791**, ep060 Time Chaser **0.796**.

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 53 | `K3OCSqzBqMM` | Groove and Grove | 0.751 | comic / other speaker tone (“screw mate”); clear below band |
| 54 | `R0WieWsytjY` | Orion Is Sirius | 0.670 | different narrator VO (star lesson); lowest this batch |

No British cluster invented this batch (no clear accent evidence from embeddings or ASR).

## Failed / silent

| index | id | short title | reason |
|------:|----|-------------|--------|
| 55 | `6W4SZuBWF6U` | Raven's Eye Tour | ASR empty / negligible speech (RMS ~0.12 — likely music/FX only) |

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep051–ep075-*.wav` (25 new; 75 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests **appended**)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests **appended**)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (ep055 added)
- Results: `voice-catalogue/_work/batch-03-results.jsonl`, `batch-03-meta.json`
- Script: `voice-catalogue/_work/process_batch03.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Blockers

- None for batch 03. All 25 mp4s present under `videos/batch-03/`.
- Finer accent clustering and British detection still deferred; Group B remains the holding bin.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
- Edge band ~0.78 continues (Time Is Ticking barely clears A).
