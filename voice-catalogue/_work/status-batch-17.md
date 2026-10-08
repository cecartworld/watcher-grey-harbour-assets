# Status — batch voice-17 (indices 401–425)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–16)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 22 |
| Group B (`B-other-or-unassigned`) | 2 |
| Failed / silent | 1 |

## Cumulative after 425 (indices 1–425)

| metric | count |
|--------|------:|
| Processed | 425 |
| Group A | 356 |
| Group B | 64 |
| Failed / silent | 5 |
| Remaining public | 14 (indices 426–439) |

## Group B this batch (sim < 0.78)

| index | id | short title | sim |
|------:|----|-------------|----:|
| 404 | `jJc5Lib--Lk` | Turns To Sleet | 0.6952 |
| 405 | `XUJDhJDWsxM` | They Don’t Stay Long | 0.7695 |

## Failed / silent this batch

| index | id | short title | reason |
|------:|----|-------------|--------|
| 418 | `JDM5R6Xzbqg` | Butterfly | no_speech_or_music_only: ASR empty / negligible speech |

The cumulative failed-or-silent list is ep055 Raven’s Eye Tour, ep078 Popcorn Secret, ep185 What A Drag, ep398 The Heart Leaves, and ep418 Butterfly.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep401–ep425-*.wav` (25 new; 425 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (ep418 added)
- Results: `voice-catalogue/_work/batch-17-results.jsonl`, `batch-17-meta.json`
- Script: `voice-catalogue/_work/process_batch17.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-17/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; catalogue copy should not be treated as canon Watcher-only lines without a listen pass.
