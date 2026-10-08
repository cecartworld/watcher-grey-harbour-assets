# METHOD — Group A CLEAN (Ebb And Flow)

**Date:** 2026-09-17 PT  
**Source:** `groups/A-ebb-and-flow-reference/audio/` — **324** WAV clips (Ebb And Flow voice cluster, cosine ≥ 0.78).  
**Device:** CPU (`torch` CPU build; no CUDA on this host).

## Pipeline (per clip)

### 1. Vocal isolate — Demucs

- Package: `demucs` (Python API)
- Model: **`htdemucs`**
- Stems: **`--two-stems` equivalent** via full 4-stem run; keep **`vocals`** only (discard drums/bass/other)
- Implementation: load model once; `apply_model(..., split=True, overlap=0.25)` per clip
- Input: mono 16 kHz source upsampled to model rate **44100 Hz**, duplicated to stereo for Demucs
- Intermediate stem: 44.1 kHz stereo PCM (temporary; deleted after loudnorm)

### 2. Loudness match — ffmpeg `loudnorm` (two-pass)

- Targets: **I = −16 LUFS**, **TP = −1.5 dBTP**, **LRA = 11**
- Pass 1: measure (`print_format=json`)
- Pass 2: apply with measured_* + `linear=true`
- Output format: **16-bit PCM WAV, 16 kHz, mono** (matches catalogue source format)

### 3. Failure criteria (no invented audio)

Logged to `failed.csv` if any of:

- Source silent / empty (mean abs `< 1e-4`)
- Demucs crash / empty vocals stem
- Loudnorm failure
- Cleaned output silent (`mean_volume` `< −60 dB`)

## Output layout

```
group-A-ebb-and-flow-CLEAN/
  README.md
  METHOD.md
  cleaned/          # cleaned WAVs (same basenames)
  failed.csv
  manifest.csv
  exports/          # zip parts ≤45 MB + PARTS-INDEX.md
```

## Notes

- Page stays gated; cleaned set is **not** emailed by Watcher (Cornelius emails CEC).
- Do not confuse with superseded Library Students Group A zips.
