# Status — batch voice-11 (indices 251–275)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–10)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 24 |
| Group B (`B-other-or-unassigned`) | 1 |
| Failed / silent | 0 |

## Cumulative after 275 (indices 1–275)

| metric | count |
|--------|------:|
| Processed | 275 |
| Group A | 235 |
| Group B | 37 |
| Failed / silent | 3 |
| Remaining public | 164 (indices 276–439) |

## Group A this batch (sim ≥ 0.78)

ep251 “Some Tides” (0.8072), ep252 “Tide Of Questions” (0.8576), ep253 “That Rumour” (0.7958), ep254 “Roots In Its Crown” (0.8700), ep255 “Flying Lunch” (0.8378), ep256 “Prayers and Sunlight” (0.8202), ep257 “Annual Picnic” (0.8267), ep258 “Like An Anchor” (0.8563), ep260 “Blankets Bloom” (0.8462), ep261 Series Promo 1 (0.8923), ep262 “Me Clockadile” (0.8575), ep263 “Philadelphia Incident” (0.8567), ep264 “Giggling Pier” (0.7917), ep265 “Half Wood, Half Memory” (0.8537), ep266 “Fish Frenzy” (0.8214), ep267 “Beekeeping” (0.8283), ep268 “New Prescription” (0.8482), ep269 “Amphibian Hands” (0.8306), ep270 “800 More Years” (0.8589), ep271 “Bye Santa” (0.8106), ep272 “Christmas Miracle” (0.8330), ep273 “Ketchup Refills” (0.8458), ep274 “Octopus Gift” (0.8059), ep275 “Games And Toys” (0.8321).

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim |
|------:|----|-------------|----:|
| 259 | `Qwaru_lGyTY` | “Fishing Journal” | 0.7756 |

## Failed / silent this batch

None. The cumulative failed-or-silent list remains ep055, ep078, ep185.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep251–ep275-*.wav` (25 new; 275 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged: ep055, ep078, ep185)
- Results: `voice-catalogue/_work/batch-11-results.jsonl`, `batch-11-meta.json`
- Script: `voice-catalogue/_work/process_batch11.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-11/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; do not treat transcripts as canon Watcher-only lines without a listen pass.
