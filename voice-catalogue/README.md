# Watcher voice catalogue

**Goal:** Group all **439 public** Watcher-of-Grey-Harbour shorts by how **The Watcher’s spoken voice** sounds, using **Ebb And Flow** (playlist index 439, first episode ever) as the **Model Reference Voice**.

**Skip:** 115 private (indices 440–554) unless CEC unlocks.

## Status
- **Reference locked (CEC correction 2026-09-17 PT):** ep439 **Ebb And Flow** (`Ii0GPplYMSE`) — `reference/ep439-Ebb-And-Flow.wav`
- **Superseded reference:** ep001 Library Students (`pWMZa1Lc7DU`) — archived at `reference/archived-ep001-Library-Students.wav`; old group `A-ep1-reference` → `groups/A-ep1-reference-SUPERSEDED/`
- **Rebaseline report:** `REBASELINE-EBB-AND-FLOW.md`
- Public catalogue processed: **439/439** (speaking **434** + silent **5**)
- **AFTER Ebb And Flow rebaseline:** Group A **324** / Group B **110** / silent **5**
- **BEFORE (Library Students run, preserved for comparison):** Group A **369** / Group B **65** / silent **5**
- Remaining public: **0**

## Groups
- `groups/A-ebb-and-flow-reference/` — cosine sim **≥ 0.78** to Ebb And Flow (**324**)
- `groups/B-other-or-unassigned/` — sim **< 0.78**; holding bin, not a claimed accent cluster (**110**)
- `groups/A-ep1-reference-SUPERSEDED/` — pre-rebaseline Group A (Library Students reference); do not use for current assignment
- Additional `groups/<slug>/` only when clear audible evidence supports a finer cluster (none invented this pass)
- `failed-or-silent/` — no Watcher dialogue / muted / music-only / extract fail (**5**: ep055 Raven's Eye Tour, ep078 Popcorn Secret, ep185 What A Drag, ep398 The Heart Leaves, ep418 Butterfly)

## Key placements (after rebaseline)
| Title | Group | sim → Ebb And Flow |
|-------|-------|-------------------:|
| Ebb And Flow (reference) | A | 1.0000 |
| Sea Surprises | A | 0.8406 |
| Sky Ships | A | 0.8018 |
| Library Students | A | 0.8623 |
| Breathe While You Can | B | 0.7146 |

## Layout per group
- `audio/` — WAV clips (linked/copied from `_work/audio/`)
- `transcripts/` — per-episode `.txt`
- `manifest.csv` + `manifest.jsonl` — column `similarity_to_ebb_and_flow` (plus archived `similarity_to_ep1_library_students_archived`)

## Canon
See `../notes/CANON.md` (Grey Harbour Arcade, Groten, Salvoltar, Selkie, Sirena, PSY-CORP).

## Method
See `METHOD.md` (tools, thresholds, holding-bin policy, silent list, rebaseline).

## Gating
Internal / gated catalogue only — **no Wix** publish from this workstream unless CEC asks separately.
