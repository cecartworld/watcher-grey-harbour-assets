# Status — batch voice-10 (indices 226–250)

**Date:** 2026-09-17 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–09)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 22 |
| Group B (`B-other-or-unassigned`) | 3 |
| Failed / silent | 0 |

## Cumulative after 250 (indices 1–250)

| metric | count |
|--------|------:|
| Processed | 250 |
| Group A | 211 |
| Group B | 36 |
| Failed / silent | 3 |
| Remaining public | 189 (indices 251–439) |

## Group A this batch (sim ≥ 0.78)

ep226 The Duke Approacheth (0.8030), ep227 Unquiet Diary (0.8552), ep228 Tie Your Shoes (0.8626), ep229 Muted Ink (0.8567), ep230 Sky Has Claws (0.8326), ep231 Every Grain (0.8600), ep232 Hold Still (0.8189), ep233 Beach Bear (0.8573), ep234 Morning Post (0.8691), ep235 Train Depot (0.8335), ep236 “Echoes of Them” (0.8348), ep238 The Watcher of Grey Harbour- “Escape To The Deep” (0.8464), ep240 “Tin Sized Troubadours” (0.8707), ep241 “Stranger Cargo” (0.8438), ep242 The Watcher of Grey Harbour- “Bloody Leaves” (0.7911), ep243 The Watcher of Grey Harbour- “Journal For Tomorrow” (0.8525), ep244 “In The Margin” (0.8563), ep245 The Watcher of Grey Harbour- “Misfortune Answers” (0.8822), ep246 “UNO, Oh No!” (0.8839), ep247 “Like Brass Rain” (0.8711), ep248 “Surf To Feathers” (0.8624), ep250 “Is That You?” (0.8444).

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim |
|------:|----|-------------|----:|
| 237 | `kMOcwARsEAM` | “Fish Is Ready” | 0.7213 |
| 239 | `fQcphU-DYbQ` | The Watcher of Grey Harbour- “Lungs For The Lift” | 0.7006 |
| 249 | `OxYzkiGNz2Y` | “Remember Folks” | 0.7172 |

## Failed / silent this batch

None. The cumulative failed-or-silent list remains ep055, ep078, ep185.

No British cluster invented; Group B remains the holding bin pending clear accent evidence and manual listening.

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep226–ep250-*.wav` (25 new; 250 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests appended)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests appended)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (unchanged: ep055, ep078, ep185)
- Results: `voice-catalogue/_work/batch-10-results.jsonl`, `batch-10-meta.json`
- Script: `voice-catalogue/_work/process_batch10.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Notes

- All 25 source mp4s were present under `videos/batch-10/`; extraction produced mono 16 kHz WAVs.
- ASR is undiarized and raw; do not treat transcripts as canon Watcher-only lines without a listen pass.
