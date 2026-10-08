# Status — batch voice-01 (indices 1–25)

**Date:** 2026-09-13 (PT)  
**Run:** extract → faster-whisper `base` (CPU) → Resemblyzer cosine vs ep1 → provisional Group A/B

## Ep1 reference confirmation
- **Title:** Library Students
- **Playlist index:** 1
- **Video ID:** `pWMZa1Lc7DU`
- **URL:** https://www.youtube.com/watch?v=pWMZa1Lc7DU
- **Reference WAV:** `voice-catalogue/reference/ep001-Library-Students.wav`
- Watcher line (ASR, approximate): *“…Even the tide learns to whisper or mine sets sail.”* (matches reference intent; ASR noisy on “minds set sail”)

## Counts
| metric | count |
|--------|------:|
| Processed | 25 |
| Group A (`A-ep1-reference`) | 19 |
| Group B (`B-other-or-unassigned`) | 6 |
| Failed / silent | 0 |

## Group A (sim ≥ 0.78)
ep001 Library Students (1.000), ep003 Coming To Life (0.844), ep004 Bigfoot Calling (0.840), ep005 Miniature Hulls (0.857), ep006 The Tide's Confession (0.854), ep008 Anenome Merchant (0.845), ep009 Pigeon Procession (0.847), ep010 Complaint Filer (0.827), ep011 Surf Crab Circus (0.781), ep012 Its Own Emblem (0.853), ep013 Old Shipmates (0.841), ep016 Clerks of Surf (0.854), ep017 This Is Solace (0.839), ep018 A Loud Cat (0.885), ep019 New Skin (0.855), ep020 An Old Debt (0.842), ep023 Hooded Echoes (0.847), ep024 Inventing Spectacles (0.840), ep025 Psy-Corp Testing (0.863)

## Group B (sim &lt; 0.78) — pending finer clusters
| index | id | short title | sim | note |
|------:|----|-------------|----:|------|
| 2 | `1nKMq_uNaCY` | MEAT Food Cutlets | 0.665 | ad / chef VO |
| 7 | `auggk76pL3c` | Sirena's Songtime | 0.678 | sung / non-Watcher lead |
| 14 | `I9jpnGiT0iU` | Treasure Awaits | 0.631 | alternate VO |
| 15 | `CrHTv0x5rUE` | Snowmen Grin | 0.738 | likely song / other |
| 21 | `mzHVPObUOVY` | Derelict Galleon | 0.770 | edge — review |
| 22 | `1C4Sc5Q0gHY` | Hoppy Easter | 0.768 | very short line; edge |

No British cluster invented this batch (no clear accent evidence from embeddings alone).

## Key paths
- Venv: `voice-catalogue/_work/venv`
- Work audio: `voice-catalogue/_work/audio/ep00X-*.wav` (25 files)
- Group A: `voice-catalogue/groups/A-ep1-reference/`
- Group B: `voice-catalogue/groups/B-other-or-unassigned/`
- Failed list: `voice-catalogue/failed-or-silent/LIST.md`
- Method: `voice-catalogue/METHOD.md`
- Results: `voice-catalogue/_work/batch-01-results.jsonl`, `batch-01-meta.json`
- Script: `voice-catalogue/_work/process_batch01.py`

## Thresholds used
- Group A cosine ≥ **0.78** vs ep1 Resemblyzer embedding
- Silent/fail: RMS &lt; 1e-4 **or** speech &lt; 0.4 s **or** ASR text &lt; 8 chars

## Blockers
- None for batch 01. All 25 mp4s present; all yielded speech + embeddings.
- `resemblyzer` needed `webrtcvad-wheels` (source `webrtcvad` needs Python.h / no apt headers). Documented in METHOD.
- Finer accent clustering and British detection deferred; Group B is holding bin only.
- ASR is undiarized — transcripts may mix on-screen speakers; do not treat as canon Watcher-only lines without listen pass.
