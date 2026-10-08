# Status — batch voice-04 (indices 76–100)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B  
**Threshold:** Group A if cosine ≥ **0.78** vs ep1 (same as batches 01–03)

## Counts (this batch)

| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 21 |
| Group B (`B-other-or-unassigned`) | 3 |
| Failed / silent | 1 |

## Cumulative after 100 (indices 1–100)

| metric | count |
|--------|------:|
| Processed | 100 |
| Group A | 84 |
| Group B | 14 |
| Failed / silent | 2 |
| Remaining public | 339 (indices 101–439) |

## Group A this batch (sim ≥ 0.78)

ep076 I Didn’t Know (0.849), ep077 Felt And Folly (0.869), ep079 Muscle And Ink (0.850), ep080 Sea Anenome Choir (0.801), ep081 Sandy Shoes (0.813), ep082 Mystery Path (0.876), ep084 Fishing For Ideas (0.863), ep085 The Hidden Cove (0.790), ep086 All The Ribs (0.825), ep087 Claws R Us (0.832), ep088 Hitching A Ride (0.864), ep089 I’ll Never Return (0.817), ep090 Favourable Fortune (0.790), ep091 Fish-like MEAT Cutlets (0.816), ep092 Squid Trampoline (0.853), ep093 Send It To Me (0.850), ep094 Salvoltarr Fan Club (0.852), ep095 Sunglasses On Starfish (0.861), ep096 Starway To Stillness (0.826), ep097 Ghost In A Machine (0.806), ep099 Quite A Swab (0.799)

Near-threshold A (spot-check later): ep090 Favourable Fortune **0.790**, ep085 The Hidden Cove **0.790**, ep099 Quite A Swab **0.799**, ep080 Sea Anenome Choir **0.801**.

## Group B this batch (sim < 0.78) — pending finer clusters

| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 83 | `jIUTzSQFDFY` | Floating Cities | 0.707 | other / demo-style VO (city-on-a-loop); lowest this batch |
| 100 | `sWnyPGIBPrQ` | MEAT Clown Products | 0.714 | ad / sales VO (free samples) |
| 98 | `HuESgDBL7Zg` | Chased By Something | 0.732 | other speaker (“I’m going to kill you!”); not Watcher narration |

No British cluster invented this batch (no clear accent evidence from embeddings or ASR).

## Failed / silent

| index | id | short title | reason |
|------:|----|-------------|--------|
| 78 | `0F0E81idhFA` | Popcorn Secret | ASR empty / negligible speech (RMS ~0.16 — likely music/FX only) |

## Key paths

- Venv: `voice-catalogue/_work/venv` (reused; not reinstalled)
- Work audio: `voice-catalogue/_work/audio/ep076–ep100-*.wav` (25 new; 100 total)
- Group A: `voice-catalogue/groups/A-ep1-reference/` (manifests **appended**)
- Group B: `voice-catalogue/groups/B-other-or-unassigned/` (manifests **appended**)
- Failed list: `voice-catalogue/failed-or-silent/LIST.md` (ep078 added)
- Results: `voice-catalogue/_work/batch-04-results.jsonl`, `batch-04-meta.json`
- Script: `voice-catalogue/_work/process_batch04.py`

## Thresholds used

- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS < 1e-4 **or** speech < 0.4 s **or** ASR text < 8 chars

## Blockers

- None for batch 04. All 25 mp4s present under `videos/batch-04/`.
- Finer accent clustering and British detection still deferred; Group B remains the holding bin.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
- Edge band ~0.79 continues (Favourable Fortune / Hidden Cove barely clear A).
