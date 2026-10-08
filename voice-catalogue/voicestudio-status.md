# VoiceStudio status — Watcher of Grey Harbour

Updated: 2026-09-28 10:43 EDT

## Install

| Field | Value |
|-------|-------|
| Path | `/workspace/VoiceStudio` (git `main` @ `08a1592`) |
| App version | **0.5.6** |
| Backend URL | `http://127.0.0.1:3900` |
| Health | OK — `device: cpu`, model loaded |
| Device | **cpu** (`OMNIVOICE_DEVICE=cpu`) |
| Data dir | `/workspace/VoiceStudio/omnivoice_data` |
| Start | `OMNIVOICE_DEVICE=cpu OMNIVOICE_DATA_DIR=/workspace/VoiceStudio/omnivoice_data bun run dev:api` |
| Analytics | Off (no opt-in) |

## Watcher voice profile

| Field | Value |
|-------|-------|
| Name | The Watcher of Grey Harbour |
| Profile id | **`71e02957`** |
| Kind | clone |
| Primary ref | curated `00-ep439-Ebb-And-Flow.wav` + Group A transcript |

## OmniVoice model install (approved)

| Field | Value |
|-------|-------|
| repo_id | `k2-fsa/OmniVoice` |
| Result | **SUCCESS** |
| Size on disk | ~3.1 GB HF cache (`size_on_disk_bytes` 3267470260, 13 files) |
| License | Code Apache-2.0; weights **CC-BY-NC** (+ Higgs/Llama tokenizer terms) |
| Install API | `POST /models/install` `{"repo_id":"k2-fsa/OmniVoice"}` → polled until `installed: true` and jobs cleared |
| Cache path | `~/.cache/huggingface/hub/models--k2-fsa--OmniVoice` |
| Model status | `ready`, checkpoint `k2-fsa/OmniVoice`, loaded on cpu |

## Test generation

| Field | Value |
|-------|-------|
| Result | **SUCCESS** |
| Voice id | `71e02957` |
| Engine / model | `omnivoice` / `k2-fsa/OmniVoice` |
| Text | Boats come and go. Same tide, different day. Wonder if I'll ever follow. |
| Endpoint | `POST /v1/audio/speech` (`response_format=wav`) |
| HTTP | 200 |
| Wall time | ~517 s (~8.6 min) first CPU generate after cold load |
| Output | `/workspace/watcher-grey-harbour/voice-catalogue/voicestudio-watcher-test.wav` |
| Copy | `/workspace/media-toolkit/voicestudio-watcher-test.wav` |
| ffprobe | **wav**, pcm_s16le, **24000 Hz**, mono, **duration 5.320 s**, size 255404 bytes, bit_rate ~384 kb/s |
| Magic | RIFF/WAVE — real audio (not error JSON) |

## Issues / notes

- CPU-only, ~15 GB RAM: load logged "Memory tight before TTS load"; generation still completed.
- Log showed an optional **AudioSeal watermark** prefetch/`torch.load` zip error after/during pipeline; it did **not** block synthesis (WAV is valid).
- OmniVoice GGUF still unavailable (zero-byte placeholder binary in source checkout) — not needed; in-process OmniVoice works.
- No other large models downloaded.

## Next useful steps

- Generate longer Watcher lines the same way (`voice: "71e02957"`).
- Optionally install a small ASR later if auto-transcripts needed for new refs.
- For faster CPU clones later, consider release AppImage + OmniVoice GGUF Q4_K_M once a real `omnivoice-tts-linux-x86_64` binary is present.

## Artifacts

- Status: `/workspace/watcher-grey-harbour/voice-catalogue/voicestudio-status.md`
- Test WAV: `/workspace/watcher-grey-harbour/voice-catalogue/voicestudio-watcher-test.wav`
- Test WAV copy: `/workspace/media-toolkit/voicestudio-watcher-test.wav`
- Profile audio: `/workspace/VoiceStudio/omnivoice_data/voices/71e02957.wav`
- Gen log: `/tmp/vs-gen.log`
