# Method — final public catalogue (Ebb And Flow reference)

This catalogue covers all **439 public** episodes (indices 1–439). **Model Reference Voice:** **Ebb And Flow** (playlist index 439, `Ii0GPplYMSE`) — the first Watcher episode ever. No private episodes were processed.

**CEC correction (2026-09-17 PT):** Library Students (playlist index 1) was previously used as reference in error. That run is preserved under `groups/A-ep1-reference-SUPERSEDED/` and `reference/archived-ep001-Library-Students.wav`. See `REBASELINE-EBB-AND-FLOW.md`.

## Tools and pipeline

- Reused Python venv: `_work/venv` (CPU).
- Audio: existing mono 16 kHz PCM WAVs in `_work/audio/` (no re-download for rebaseline).
- Original transcription: `faster-whisper` `base`, English, CPU `int8`, VAD enabled (transcripts reused).
- Embeddings: Resemblyzer `VoiceEncoder`; cosine similarity vs **Ebb And Flow** reference embedding.
- Rebaseline script: `_work/rebaseline_ebb_and_flow.py`.

## Assignment rules

- **Group A** (`groups/A-ebb-and-flow-reference/`): cosine similarity **≥ 0.78** to Ebb And Flow.
- **Group B** (`groups/B-other-or-unassigned/`): cosine similarity **< 0.78**; holding bin for clear non-matches or unassigned material, **not** a claimed accent cluster.
- Silent/fail if RMS `< 1e-4`, voiced duration `< 0.4 s`, ASR text `< 8` characters, or extraction/processing failed (list unchanged on rebaseline).
- ASR is raw, automatic, and undiarized. No dialogue was invented; transcript text is not treated as canon Watcher-only speech without a listening pass.
- No British or other finer accent cluster was invented without clear audible evidence.

## Counts after Ebb And Flow rebaseline

- Group A: **324**
- Group B: **110**
- Failed / silent: **5**
- Public catalogue complete: **439/439**

### Before (Library Students reference) — comparison only

- Group A: **369**
- Group B: **65**
- Failed / silent: **5**

## Failed / silent list

- ep055 — Raven’s Eye Tour
- ep078 — Popcorn Secret
- ep185 — What A Drag
- ep398 — The Heart Leaves
- ep418 — Butterfly

## Artefacts

- Current per-group audio, transcripts, `manifest.csv` / `manifest.jsonl` under `groups/A-ebb-and-flow-reference/` and `groups/B-other-or-unassigned/`
- Manifest column: `similarity_to_ebb_and_flow` (plus `similarity_to_ep1_library_students_archived`)
- Moves: `_work/rebaseline-moves.csv`
- Full rescores: `_work/rebaseline-ebb-and-flow-all.jsonl`
- Report: `REBASELINE-EBB-AND-FLOW.md`
- Reference: `reference/REFERENCE.md`, `reference/ep439-Ebb-And-Flow.wav`
