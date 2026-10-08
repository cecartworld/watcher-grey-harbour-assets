# Status — batch voice-09 (indices 201–225)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–08)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 23 |
| Group B (`B-other-or-unassigned`) | 2 |
| Failed / silent | 0 |

## Cumulative after 225 (indices 1–225)

| metric | count |
|--------|------:|
| Processed | 225 |
| Group A | 189 |
| Group B | 33 |
| Failed / silent | 3 |
| Remaining public | 214 (indices 226–439) |

## Group A this batch (sim ≥ 0.78)

ep201 “Fear Their Spears” (0.873), ep202 “Spirits and Surprises” (0.820), ep203 “Sails Bloom” (0.874), ep205 “Dramatists” (0.848), ep206 “Bind It Honest”” (0.891), ep207 Offered To Daylight (0.819), ep208 Radio Keeps Time (0.868), ep209 Nasty Little Taxman (0.869), ep210 Steampowered Adventure (0.866), ep211 Weathered Skiff (0.847), ep212 Here's A Sleeper (0.820), ep213 Drags a Myth (0.890), ep214 Stubborn Not Shy (0.813), ep216 Finally Seeing (0.808), ep217 Lavender (0.841), ep218 I'll Pay The Fee (0.846), ep219 Perfect Overcast (0.894), ep220 Shouting Its Wares (0.824), ep221 Pages Buckled (0.843), ep222 Never Interrupt (0.882), ep223 The Watcher of Grey Harbour- “50 Folded Messengers” (0.848), ep224 The Pale Child (0.854), ep225 Borrowed Gold (0.841)

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim |
|------:|----|-------------|----:|
| 204 | `mmbworpdW1Q` | “Eye In The Sky” | 0.7567 |
| 215 | `75dCPBNPP-4` | This Town Is Ours | 0.7677 |

No failed or silent episodes this batch. No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep201–ep225-*.wav` (25 new; 225 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged: ep055, ep078, ep185)
- Results: `voice-catalogue/_work/batch-09-results.jsonl`, `batch-09-meta.json`
- Script: `voice-catalogue/_work/process_batch09.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-09/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; do not treat transcripts as canon Watcher-only lines without a listen pass.
