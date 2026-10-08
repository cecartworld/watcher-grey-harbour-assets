# Status — batch voice-14 (indices 326–350)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–13)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 20 |
| Group B (`B-other-or-unassigned`) | 5 |
| Failed / silent | 0 |

## Cumulative after 350 (indices 1–350)

| metric | count |
|--------|------:|
| Processed | 350 |
| Group A | 292 |
| Group B | 55 |
| Failed / silent | 3 |
| Remaining public | 89 (indices 351–439) |

## Group A this batch (sim ≥ 0.78)

ep326 The Watcher of Grey Harbour- “Hold The Key” ” (0.8309), ep327 The Watcher of Grey Harbour- “Memory Keeper” (0.7873), ep329 The Watcher of Grey Harbour- “Dry and Steady” (0.8434), ep330 The Watcher of Grey Harbour- “Spooked Dog” (0.8153), ep331 The Watcher of Grey Harbour- “Salt and Wind” (0.8279), ep332 The Watcher of Grey Harbour- “Sea Journals” (0.8325), ep334 The Watcher of Grey Harbour- “In The Margins” (0.8195), ep335 The Watcher of Grey Harbour- “Longer Sleeve” (0.8119), ep336 The Watcher of Grey Harbour- “Ghost Ship” (0.8436), ep338 The Watcher of Grey Harbour- “Tired Telegrapher” (0.8069), ep339 Barnacle Monk (0.7928), ep340 The Watcher of Grey Harbour- “Facing It” (0.8073), ep341 The Watcher of Grey Harbour- “Stripes and Smiles” (0.8474), ep343 The Watcher of Grey Harbour- “Two Shadows” (0.8328), ep344 The Watcher of Grey Harbour- “Sky Umbrellas” (0.8163), ep346 The Watcher of Grey Harbour- “Ghost Choir” (0.8587), ep347 The Watcher of Grey Harbour- “Bigger Than Crumbs” (0.8649), ep348 Observation 74 (0.8013), ep349 Stitched By Salt (0.8311), ep350 Bureau Of Sand (0.8124).

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim |
|------:|----|-------------|----:|
| 328 | `0l0eybVzc-g` | The Watcher of Grey Harbour- “Tuxedoed Rider” | 0.7667 |
| 333 | `radtGpQGcJw` | The Watcher of Grey Harbour- “Wrong Intentions” | 0.7503 |
| 337 | `su7F_T2rvDM` | The Watcher of Grey Harbour- “That Wave Again” | 0.7604 |
| 342 | `6AAjWHINnIc` | Inspirado Projecto Podcast Presents: The Watcher Of Grey Harbour | 0.7587 |
| 345 | `JbfEC_qf2TA` | The Watcher of Grey Harbour- “What Year Is It?” | 0.7631 |

## Failed / silent this batch

None. The cumulative failed-or-silent list remains ep055, ep078, ep185.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep326–ep350-*.wav` (25 new; 350 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged: ep055, ep078, ep185)
- Results: `voice-catalogue/_work/batch-14-results.jsonl`, `batch-14-meta.json`
- Script: `voice-catalogue/_work/process_batch14.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-14/`; extraction produced mono 16 kHz WAVs.
- ep342 is a long podcast-format upload and was retained in Group B (cosine 0.7587); its transcript contains multiple speakers and is not a Watcher-only catalogue transcript.
- ASR is undiarized and raw; catalogue copy should not be treated as canon Watcher-only lines without a listen pass.
