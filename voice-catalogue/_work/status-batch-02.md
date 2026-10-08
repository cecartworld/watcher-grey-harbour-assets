# Status — batch voice-02 (indices 26–50)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batch 01)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 22 |
| Group B (`B-other-or-unassigned`) | 3 |
| Failed / silent | 0 |

## Cumulative after 50 (indices 1–50)

| metric | count |
|--------|------:|
| Processed | 50 |
| Group A | 41 |
| Group B | 9 |
| Failed / silent | 0 |
| Remaining public | 389 (indices 51–439) |

## Group A this batch (sim ≥ 0.78)

ep026 Silence Too Heavy (0.868), ep027 Marvelous Marlin (0.796), ep028 Take A Sample (0.828), ep029 Crab Chess (0.861), ep030 Flirting Seahorse (0.823), ep031 Carrier Raven (0.834), ep032 Youthful Tuning (0.839), ep033 Goofy Gulls (0.785), ep035 Clockmaker’s Alley (0.858), ep037 Bench Buddy (0.834), ep038 I Am The Walrus (0.839), ep039 Salt Crystals (0.821), ep040 For The Shelf (0.809), ep041 Something Funny (0.859), ep042 Carry The Deep (0.827), ep043 Reels Me In (0.856), ep044 Soft Whiskers (0.860), ep045 Wind’s Got Company (0.867), ep047 Calm Sea (0.848), ep048 Silver Fugitives (0.859), ep049 Fair Winds (0.870), ep050 Giddy Up Tumbleweed (0.787)

Near-threshold A (spot-check later): ep033 Goofy Gulls **0.785**, ep050 Giddy Up Tumbleweed **0.787**, ep027 Marvelous Marlin **0.796**.

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 34 | `pHZmERS3jxU` | Atlantean Taxation | 0.775 | edge — mixed / other speakers in ASR |
| 36 | `35IlwYauc5I` | Which Witch Curse | 0.767 | short odd ASR; likely other VO |
| 46 | `jtBuPq_XWko` | Dragon Fish | 0.775 | short line; edge — review |

No British cluster invented this batch (no clear accent evidence from embeddings or ASR).

## Failed / silent

None. All 25 mp4s extracted; all yielded speech + embeddings.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep026–ep050-*.wav` (25 new; 50 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests **appended**)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests **appended**)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (still empty table)
- Results: `voice-catalogue/_work/batch-02-results.jsonl`, `batch-02-meta.json`
- Script: `voice-catalogue/_work/process_batch02.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Blockers

- None for batch 02. All 25 mp4s present under `videos/batch-02/`.
- Finer accent clustering and British detection still deferred; Group B remains the holding bin.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
- Edge band ~0.77–0.79 continues (same as Derelict Galleon / Hoppy Easter in batch 01).
