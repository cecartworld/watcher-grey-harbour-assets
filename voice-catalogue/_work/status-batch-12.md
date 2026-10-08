# Status — batch voice-12 (indices 276–300)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–11)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 17 |
| Group B (`B-other-or-unassigned`) | 8 |
| Failed / silent | 0 |

## Cumulative after 300 (indices 1–300)

| metric | count |
|--------|------:|
| Processed | 300 |
| Group A | 252 |
| Group B | 45 |
| Failed / silent | 3 |
| Remaining public | 139 (indices 301–439) |

## Group A this batch (sim ≥ 0.78)

ep277 “Ketchup Joe Arrives” (0.8463), ep278 “Snowman Mobile” (0.8443), ep281 “Finkman Meets Gary” (0.7843), ep283 “Santa’s Pizza” (0.7824), ep285 “Christmas Spirit” (0.8895), ep286 “Santa’s Patties” (0.7934), ep287 “Santa’s Sandwiches” (0.7820), ep289 “Santa Claus Arrives” (0.7928), ep290 “Borrowed Daylight” (0.8389), ep291 “Grey Poupon” (0.8270), ep292 “There She Is” (0.8852), ep293 “Gamble With Wings” (0.8786), ep294 “Gold  Changes The Tide” (0.8589), ep296 “I Won’t Argue” (0.8832), ep297 “Turn In The Current” (0.8316), ep298 “Fashion Instinct” (0.8247), ep299 “Evening Tide Tamer” (0.8445).

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim |
|------:|----|-------------|----:|
| 276 | `HoUQ71TAT3k` | “Only 3 Groten” | 0.7582 |
| 279 | `J82XsJZGIQw` | “Howie and Jack” | 0.7738 |
| 280 | `rODXLhID_3M` | “Santa’s Sandwiches” | 0.7509 |
| 282 | `Up8fnh9GWG8` | “Chester’s Lunch” | 0.7762 |
| 284 | `2JTNkdQs2CY` | “Sticky Pages” | 0.7661 |
| 288 | `U9I-iOOxDSs` | “South Pole Barbecue” | 0.7758 |
| 295 | `9RoywE81xmc` | “Runaway Bride” | 0.7453 |
| 300 | `2xWnUWugyr4` | “Ring Ring” | 0.7266 |

## Failed / silent this batch

None. The cumulative failed-or-silent list remains ep055, ep078, ep185.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep276–ep300-*.wav` (25 new; 300 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged: ep055, ep078, ep185)
- Results: `voice-catalogue/_work/batch-12-results.jsonl`, `batch-12-meta.json`
- Script: `voice-catalogue/_work/process_batch12.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-12/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; catalogue copy should not be treated as canon Watcher-only lines without a listen pass.
