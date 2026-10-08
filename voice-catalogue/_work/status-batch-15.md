# Status — batch voice-15 (indices 351–375)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–14)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 21 |
| Group B (`B-other-or-unassigned`) | 4 |
| Failed / silent | 0 |

## Cumulative after 375 (indices 1–375)

| metric | count |
|--------|------:|
| Processed | 375 |
| Group A | 313 |
| Group B | 59 |
| Failed / silent | 3 |
| Remaining public | 64 (indices 376–439) |

## Group B this batch (sim < 0.78)

| index | id | short title | sim |
|------:|----|-------------|----:|
| 352 | `NTD8k5S0nxo` | Dental Doc | 0.7516 |
| 359 | `23U7RTks8So` | Faster Than Steam | 0.7788 |
| 364 | `QjoYVLe_MjE` | The Watcher of Grey Harbour- “Red Stuff”. | 0.7514 |
| 369 | `DdX3EJSWcFU` | Mid Day Aurora | 0.7742 |

## Failed / silent this batch

None. The cumulative failed-or-silent list remains ep055 Raven's Eye Tour, ep078 Popcorn Secret, ep185 What A Drag.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep351–ep375-*.wav` (25 new; 375 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged: ep055, ep078, ep185)
- Results: `voice-catalogue/_work/batch-15-results.jsonl`, `batch-15-meta.json`
- Script: `voice-catalogue/_work/process_batch15.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-15/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; catalogue copy should not be treated as canon Watcher-only lines without a listen pass.
