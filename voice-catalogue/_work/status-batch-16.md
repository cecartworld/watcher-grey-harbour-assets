# Status — batch voice-16 (indices 376–400)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–15)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 21 |
| Group B (`B-other-or-unassigned`) | 3 |
| Failed / silent | 1 |

## Cumulative after 400 (indices 1–400)

| metric | count |
|--------|------:|
| Processed | 400 |
| Group A | 334 |
| Group B | 62 |
| Failed / silent | 4 |
| Remaining public | 39 (indices 401–439) |

## Group B this batch (sim < 0.78)

| index | id | short title | sim |
|------:|----|-------------|----:|
| 380 | `Qs3pkDukpOM` | Cut The Mast | 0.7369 |
| 383 | `nPvTUURbLYU` | Runnin’ Big | 0.7443 |
| 385 | `qxOonAP9ch8` | Don’t Look Up | 0.7275 |

## Failed / silent this batch

| index | id | short title | reason |
|------:|----|-------------|--------|
| 398 | `NA2IbR6WnEw` | The Heart Leaves | no_speech_or_music_only: ASR empty / negligible speech |

The cumulative failed-or-silent list is ep055 Raven’s Eye Tour, ep078 Popcorn Secret, ep185 What A Drag, and ep398 The Heart Leaves.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep376–ep400-*.wav` (25 new; 400 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (ep398 added)
- Results: `voice-catalogue/_work/batch-16-results.jsonl`, `batch-16-meta.json`
- Script: `voice-catalogue/_work/process_batch16.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-16/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; catalogue copy should not be treated as canon Watcher-only lines without a listen pass.
