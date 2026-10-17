# Helpline pirate voice (`*.ogg`)

Gritty old pirate hint-caller for the Booth Helpline (CEC-approved lines in `game/game/npc/helpline_lines.json`).

- **Reference take:** `helpline_crate_code.ogg` from commit c2d4278 (Qwen3-TTS-12Hz-1.7B-VoiceDesign, seed **71**) — CEC's approved voice; kept byte-identical.
- **Unified set (post-c2d4278):** every other pirate line re-rendered with **Qwen3-TTS-12Hz-1.7B-Base** ICL voice clone from a clean (pre-phone-FX) VoiceDesign seed-71 crate_code dry take + its transcript (same Base clone pipeline as Watcher / voice-commercial `render_qwen3tts.py`). Seed **71**; wording retries use respelling only, not a new seed.
- **Phone FX:** ffmpeg band-pass ~300–3400 Hz, light tanh saturation, faint velvet/pink hiss+crackle; two-pass loudnorm I=−16 LUFS, TP≤−2 dBTP; mono Vorbis q5.
- **QA:** resemblyzer speaker cosine vs crate_code; faster-whisper `small.en` word check; edge pad so starts/ends are not clipped.
- Placeholders (`helpline_lookout_key`, `helpline_lookout_errand`) and non-pirate voices (Percy Plume, Midnight Caller whisper, Vane, Alistair) are **not** voiced here.

Commercial use OK with Apache-2.0 notice for Qwen3-TTS. Original script lines © CEC.

## Speaker similarity (resemblyzer cosine vs crate_code)

See `whisper_report.json` (`sim` per line). Target: consistent clone of the crate_code voice.

## Whisper QA (faster-whisper small.en)

See `whisper_report.json` for hyp/ratio/ok per line.
