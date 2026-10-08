# Status — batch voice-13 (indices 301–325)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–12)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 20 |
| Group B (`B-other-or-unassigned`) | 5 |
| Failed / silent | 0 |

## Cumulative after 325 (indices 1–325)

| metric | count |
|--------|------:|
| Processed | 325 |
| Group A | 272 |
| Group B | 50 |
| Failed / silent | 3 |
| Remaining public | 114 (indices 326–439) |

## Group A this batch (sim ≥ 0.78)

ep301 “Bureau-Crabs” (0.8586), ep302 “Cloud Canoes” (0.8795), ep304 “Linger Like Debts” (0.8515), ep305 “Tired Millstone” (0.8205), ep308 “Tellin’ Tales” (0.8324), ep309 “Tooth of Silver” (0.8524), ep312 “One Of Yours?” (0.8842), ep313 “Loyal Liar” (0.8421), ep314 “Tiny Deserters” (0.8734), ep315 “Something Glitters” (0.8255), ep316 “Split and Wander” (0.7998), ep317 “Letters This Loud” (0.8286), ep318 “Speak” (0.8365), ep319 “Look Yonder” (0.7849), ep320 “The Green Flash” (0.7910), ep321 “Glass Winter” (0.8526), ep322 “Red Booth” (0.8330), ep323 “Much Obliged” (0.8008), ep324 “Stillness For Peace” (0.8426), ep325 “Artisan of Vapor” (0.8272).

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim |
|------:|----|-------------|----:|
| 303 | `JKProRFtR7w` | “Colour For The Grey” | 0.7547 |
| 306 | `IWGQGuMkV5s` | “The Wonderbell” | 0.6848 |
| 307 | `hlfqKpVYsfY` | “Bottled With Cackle” | 0.7246 |
| 310 | `ktptiwkGMCE` | “Something Rarer” | 0.7724 |
| 311 | `qki-Mmd9p40` | “Driftwood Remembers” | 0.7118 |

## Failed / silent this batch

None. The cumulative failed-or-silent list remains ep055, ep078, ep185.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep301–ep325-*.wav` (25 new; 325 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged: ep055, ep078, ep185)
- Results: `voice-catalogue/_work/batch-13-results.jsonl`, `batch-13-meta.json`
- Script: `voice-catalogue/_work/process_batch13.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-13/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; catalogue copy should not be treated as canon Watcher-only lines without a listen pass.
