# Helpline pirate voice (`*.ogg`)

Gritty old pirate hint-caller for the Booth Helpline (CEC-approved lines in `game/game/npc/helpline_lines.json`).

- **TTS:** Qwen3-TTS-12Hz-1.7B-VoiceDesign (Apache-2.0), CPU bf16, English. Fixed base seed **71** (retries use 72+ only when faster-whisper QA fails).
- **Instruct:** gritty, gravelly old sea pirate; weathered, salty, warm-but-rough telephone voice.
- **Phone FX:** ffmpeg band-pass ~300–3400 Hz, light tanh saturation, faint velvet-noise hiss/crackle; two-pass loudnorm I=−16 LUFS, TP≤−2 dBTP; mono Vorbis q5.
- **QA:** faster-whisper `small.en` word check against the script; edges padded so words are not clipped.
- Placeholders (`helpline_lookout_key`, `helpline_lookout_errand`) and non-pirate voices (Percy Plume, Midnight Caller whisper, Vane, Alistair) are **not** voiced here.

Commercial use OK with Apache-2.0 notice for Qwen3-TTS. Original script lines © CEC.

## Whisper QA (faster-whisper small.en)

| id | seed | ratio | notes |
|---|---|---|---|
| `helpline_pickup` | 80 | 0.95 | PASS |
| `helpline_caller_cutin` | 71 | 1.00 | PASS |
| `helpline_all_done` | 72 | 0.95 | PASS |
| `helpline_crate_code` | 71 | 0.92 | PASS |
| `helpline_sirena_receipt` | 71 | 0.91 | PASS |
| `helpline_bureau_shell` | 72 | 1.00 | PASS |
| `helpline_library` | 71 | 0.89 | PASS |
| `helpline_crab_lunch` | 71 | 0.96 | PASS |
| `helpline_lamp_number` | 80 | 1.00 | PASS |
| `helpline_sirena_booth` | 83 | 0.96 | faster-whisper consistently hears 'lass' as 'last' on this gravelly take; booth/twin/storm/buoy/verse verified; seed 83 kept |
| `helpline_tavern` | 72 | 0.85 | PASS |

Base seed **71**; retries only when QA failed.
