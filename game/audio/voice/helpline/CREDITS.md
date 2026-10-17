# Helpline pirate voice (`*.ogg`)

Gritty old pirate hint-caller for the Booth Helpline (CEC-approved lines in `game/game/npc/helpline_lines.json`).

- **Chosen voice:** candidate **B_deep_burr** (CEC sample pick) — Qwen3-TTS-12Hz-1.7B-**VoiceDesign**, seed **88**.
  Prompt: deep gravelly old pirate, strong West Country burr, rolled Rs, thick sea-dog accent, lower/raspy, rocking cadence; authentic harbour pirate, not a soft narrator.
- **Full set:** `helpline_crate_code.ogg` is B's sample FX take (kept). The other 10 lines are **Qwen3-TTS-12Hz-1.7B-Base** ICL clones from B's clean (pre-phone-FX) crate_code dry wav + transcript (same pipeline as 57174d0 / voice-commercial `render_qwen3tts.py`), seed **88**. Accent respellings (ye/arr/an'/dropped-g) where helpful; wording retries via respelling only.
- **Phone FX:** ffmpeg band-pass ~300–3400 Hz, light tanh saturation, faint velvet/pink hiss+crackle; two-pass loudnorm I=−16 LUFS, TP≤−2 dBTP; mono Vorbis q5.
- **QA:** resemblyzer cosine vs B crate_code (consistent across lines) and vs Watcher dialogue/pace-B clips (must stay well below ~0.75); faster-whisper `small.en` word check; edges padded.
- Placeholders (`helpline_lookout_key`, `helpline_lookout_errand`) and non-pirate voices (Percy Plume, Midnight Caller whisper, Vane, Alistair) are **not** voiced here.

Commercial use OK with Apache-2.0 notice for Qwen3-TTS. Original script lines © CEC.

## Reports

See `whisper_report.json` for per-line whisper ratio, `sim_B_crate`, and `sim_watcher_mean`.
