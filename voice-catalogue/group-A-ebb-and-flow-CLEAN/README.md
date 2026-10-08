# Watcher of Grey Harbour — Group A CLEAN (Ebb And Flow)

Vocal-isolated, loudness-matched Watcher voice clips for **Group A** (Ebb And Flow reference cluster).

| Item | Value |
|------|-------|
| Source | `A-ebb-and-flow-reference` |
| Expected clips | **324** |
| Cleaned | **324** (`manifest.csv` all `status=ok`) |
| Failed | **0** — `failed.csv` header only; no scrub failures |
| Format | 16-bit PCM WAV, **16 kHz mono** |
| Demucs | `htdemucs`, vocals stem |
| Loudnorm | I=−16 LUFS, TP=−1.5 dBTP, LRA=11 (two-pass) |

## Method

See `METHOD.md` for full demucs + loudnorm parameters.

## Failures

**None.** All 324 clips cleaned successfully. `failed.csv` is header-only. No audio was invented.

## Distribution / gating

- Cleaned package is for CEC / Cornelius workflow.
- **Page stays gated.**
- **Not emailed by Watcher** — Cornelius emails CEC.
- Drive folder name deliberately includes **CLEAN (Ebb And Flow)** so it is not confused with older Library Students Group A zips.

## Exports

Zip parts under `exports/` are each **≤ 45 MB** for Google Drive upload limits. See `exports/PARTS-INDEX.md`.
