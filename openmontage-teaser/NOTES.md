# OpenMontage test: "The Watcher of Grey Harbour" teaser

Private test, made 2026-10-01 (PT). Everything ran locally on the box: no paid or key-based APIs, no xAI/Grok, no uploads.

| File | What it is |
|---|---|
| `teaser.mp4` | 41.0 s, 1920x1080, 30 fps, H.264 + AAC 48 kHz stereo, 99 MB (~19.3 Mbps) |
| `contact-sheet.jpg` | 12 frames (1.5 to 38.5 s), labelled |
| `script.txt` | 63-word narration with line timecodes and the title card |
| `subtitles.srt` | Sidecar subtitles, one cue per line plus the title. The captions are also burned into the video. |
| OpenMontage project | `/workspace/tools/OpenMontage/projects/watcher-grey-harbour-teaser/`: checkpoints, Composition.tsx, props, art-direction.md, scenes.md, snapshots/, work/ helper scripts, renders/ |

## 1. Install: commands that worked

```bash
mkdir -p /workspace/tools && cd /workspace/tools
git clone --depth 1 https://github.com/calesthio/OpenMontage.git      # commit 08e2151 (2026-09-05), AGPL-3.0
cd OpenMontage
sudo apt-get install -y make                                           # make was missing on the box
# The box shell had VIRTUAL_ENV pointing at the openshorts venv, which confuses uv/pip, so unset it:
env -u VIRTUAL_ENV -u CONDA_PREFIX PATH=/home/box/.local/bin:/usr/local/bin:/usr/bin:/bin make setup
#   -> uv creates .venv (Python 3.10), installs requirements and piper-tts, runs npm install in remotion-composer (~45 s)
#   -> creates .env from .env.example (no keys added)
#   -> HyperFrames skipped: needs Node >= 22, box has Node 20
.venv/bin/python -m pip install faster-whisper                         # makes the 'transcriber' tool AVAILABLE (1.2.1)
ln -s /workspace/watcher-music/03-the-watcher-of-grey-harbour.mp3 music_library/the-watcher-of-grey-harbour.mp3
```

Install gotchas:
- `piper_tts` shows UNAVAILABLE unless `.venv/bin` is on PATH (it checks `shutil.which("piper")`). It also needs a voice model download. I didn't use it.
- Preflight (`tools.tool_registry` `provider_menu_summary()`) found these local capabilities:
  - Runtimes: ffmpeg and Remotion yes, HyperFrames no.
  - tts 0/10, image_gen 0/16, video_gen 0/26, music_gen 0/5. Every generator is a cloud provider that needs a key.
  - Local tools that worked: video_post 8/9, subtitle 2/2, audio_processing 2/2, analysis 7/13.
- I added `remotion-composer/remotion.config.ts` with `Config.setOffthreadVideoCacheSizeInBytes(384 MB)`. Without it, the first render (concurrency 3) peaked around 3.9 GB RSS and box free memory fell to ~0.9 GB, so I killed it. Concurrency 2 with the cap ran at ~3.1–3.4 GB and took 223–236 s.

## 2. Pipeline and tools used

- **Pipeline:** `cinematic` (pipeline_defs/cinematic.yaml), run through every stage: research, proposal, script, scene_plan, assets, edit, compose. publish was skipped because the brief says no uploads.
  - Every stage has a schema-validated `checkpoint_*.json` in the project folder.
  - Human gates are marked as approved, with metadata "pre-authorised by CEC in brief".
- **Render mode:** atelier. This is a hand-written Remotion composition (`Composition.tsx`), rendered by the `video_compose` tool with `composition_mode: "atelier"`. The tool stages the media, renders, muxes the audio, and runs its own `final_review`.
- **Narration:** CEC's cloned Watcher voice. I used the OmniVoice server that was already running at 127.0.0.1:8765 (`watcher_tts_server.py`, PID 2190568) and did not load a second model.
  - One POST per line. Settings: speed 0.88, seeds 11 and 23. I picked the best take per line (see `assets/audio/narration/selected/PICKS.txt`).
  - Takes at speed 1.0 were rejected: too fast, line 2 doubled "The", and line 3 dropped "Ships".
- **Music:** CEC's "The Watcher of Grey Harbour" (`/workspace/watcher-music/`; the three files are identical, so treated as one track).
  - I used track time 14–55 s, so the loud section lands on the title.
  - Fades: 1.5 s in, 3.5 s out.
- **Ambience:** `philosophical-videos/ambient/ocean.mp3` (looped) and `seagulls.mp3` (two calls). `harbour-bed-180s.wav` was not used because it contains a voice-over.
- **Mix:** `audio_mixer` tool, `full_mix` operation.
  - Inputs: narration stem, music at 0.33, ocean at 0.9, gulls at 1.0.
  - Sidechain ducking: music drops to 0.333 during speech, 150 ms attack, 600 ms release.
  - loudnorm targeting -14.
  - Then, by hand: resampled to 48 kHz, ran an alimiter, and remuxed.
- **Timing and captions:**
  - faster-whisper small.en gave word timestamps per line; I re-labelled them with the script words (`work/timing.json`; all 7 lines matched).
  - The composition reveals the captions word by word: IM Fell English, amber (#e0a24a) while a word is spoken, then bone white, over a thin brass rule and a soft bottom scrim.
- **Visuals:** existing assets only, no generation.
  - Four Imagine clips from `watcher-grey-harbour/philosophical-videos/clips` (C1, A1, A2, B1; 1280x720).
  - The polyfork `watcher-harbour-walk-v2.mp4` (1080x1920; the canonical Watcher design).
  - The world-expansion `preview-v3-wide-establishing.png`. It was copied; nothing in world-expansion/ or godot-pier/ was edited.
- **Look:**
  - Grade: `saturate(.48) contrast(1.07) brightness(.9)`.
  - Drifting fog layers, SVG film grain, vignette.
  - Title card with a lantern-light halo sweep.

### Shot list and named techniques (from /workspace/reference/cinematic-techniques.md)

| Time | Shot | Techniques |
|---|---|---|
| 0–6.5 | Watcher from behind, lantern on the pier (C1) | **Fade In**, **Rear/over-the-shoulder view**, **Slow Push In**, **J-cut** (waves and gulls come in before the picture and the voice) |
| 6.5–12.7 | Boats in fog from the pier (A1) | **Wide shot**, **Atmospheric haze/fog** |
| 12.0–17.6 | Ghost galleon (A2) | **Dissolve** (0.7 s), **Extreme Long Shot** |
| 17.6–23.6 | Watcher turns toward camera; Pier Thing behind him (v2 render, 9:16 reframed to 16:9) | **Reveal**, **Push In on face**, **Freeze Frame** on "learned my light" |
| 23.6–28.6 | Tide line (B1) | **Wide**, **Rear 3/4** |
| 28.6–32.9 | Town from above (greybox still) | **High-Angle establishing**, **Slow Push In** (Ken Burns) |
| 32.4–36.0 | Lantern pier again (C1) | **Bookend / Match Cut** to the opening, **Dissolve**, **Fade Out** |
| 36–41 | Title "The Watcher of Grey Harbour" | **Title card**, lantern-light sweep |
| Whole film | | **Desaturated, near-monochrome grade**, **Film grain**, **Vignette**, word-by-word captions |

**Watcher design check:** The v2 shot (17.6–23.6 s) shows the canonical design: fully white pupil-less eyes, pale grey gaunt face, grey beanie, long charcoal double-breasted coat, and the Pier Thing glowing in the fog behind him. The Imagine clips show him only from behind or small, with a beanie and a long coat, but their coat reads as a single-breasted trench and his eyes are never visible. I skipped the pier-pirate clips (normal eyes, pirate storyline).

## 3. Verification

- **ffprobe:** h264 1920x1080 30 fps, plus aac 48 kHz stereo. Duration 41.000 s.
- **Loudness (ebur128):** -15.7 LUFS integrated, LRA 3.7 LU, true peak -1.0 dBFS.
- **Duck:**
  - Measured from the stems, voice is about -17.9 dB and music about -27.8 dB during speech, so the music sits roughly 9–10 dB under the voice.
  - The dynamic duck itself (music during speech vs. in the gaps) is only ~3–4 dB, because the mixer's sidechain settings can't be changed.
- **Whisper transcript vs. script** (`work/final-transcript-perline.json`, `work/verify_lines.py`):
  - **Per-line windows on the final mix:** medium.en 58/63 words, small.en 47/63 (it returned nothing on the last two short windows). Every line is fully or nearly fully recognised by at least one model.
  - **Consistent mishears:**
    - "I keep count" heard as "I keep counting" (both models).
    - In line 4, "in the grey… my light" is partly masked. medium.en heard "Something has learned by light"; small.en heard "Something in the grey has learned by light".
  - **Whole-file decoding was unreliable** on this sparse narration. Long silent gaps made Whisper skip windows, even on the clean narration stem: results ranged from 0/63 to 62/63 depending on settings (`work/final-transcript.json`). An earlier whole-file pass on the previous render scored 63/63, but I couldn't reproduce it, so treat the per-line numbers as the honest figure.
- **Frames:**
  - Checked the 12-frame contact sheet, full-resolution frames at 16 s, 22.8 s and 30 s, and the 8 atelier snapshot stills.
  - No black frames or broken overlays, and the captions are readable.
  - OpenMontage's own final_review passed, with two flags:
    - "possible clipping": fixed by the limiter and remux.
    - "subtitles not found": a false positive, because the captions are burned in by the composition.

## 4. What was automatic vs. what I patched or built by hand

**Automatic (OpenMontage did it):**
- Tool registry and preflight.
- Project scaffolding (`init_project`, `scripts/scaffold_atelier_project.py`).
- Schema validation of every checkpoint.
- Atelier media staging, Remotion render, audio mux, and the automatic `final_review` (ffprobe, frame sampling, clipping and subtitle checks, runtime-swap and stock-reuse checks).
- `audio_mixer.full_mix` with sidechain ducking and loudnorm.
- `scripts/atelier_snapshots.py` still previews.
- `transcriber` (faster-whisper) once installed.

**Hand work or patches:**
1. **Narration.** OpenMontage has no local voice-clone TTS provider, and the cinematic manifest sets `custom_tools: false`. I called the existing OmniVoice server with curl (`work/gen_narration.sh`), picked takes by ear plus Whisper, and trimmed silence with ffmpeg.
2. **audio_mixer bugs and limits:**
   - With several speech tracks it uses `amix normalize=1`, which scaled speech to 1/7 (speech ended up ~5 dB quieter than the music, and the duck was only 1.6 dB). Workaround: pre-build one stereo narration stem with ffmpeg.
   - A mono first input collapses the whole mix to mono.
   - No option to trim a source.
   - The loudnorm output came out at 192 kHz, so I resampled to 48 kHz.
   - Single-pass loudnorm lands around -15.4 LUFS instead of -14.
   - The duck depth can't be set.
   - Its AAC mux pushed true peak to +0.4 dBTP. Fixed with `alimiter=limit=0.70` and a remux with `-c:v copy`.
3. **Composition written by hand.** The stock CinematicRenderer is hard-wired to 1920x1080 / 30 fps, Space Grotesk, and a boxed TikTok-style caption that doesn't take a font setting. Its centre-crop `objectFit` would also have cut the face out of the 9:16 v2 render. So `Composition.tsx` does the following:
   - Word-timed amber serif captions.
   - A moving 16:9 window over the portrait clip, then a freeze frame.
   - Fog, grain, vignette and the title sweep.
   - Extra contrast on the flat greybox still.
4. **remotion.config.ts** memory cap (see Install).
5. **SRT written by hand.** `subtitle_gen` merged cues across sentence boundaries.
6. **Checkpoint data written by hand** (`work/write_checkpoints.py`, `work/write_compose.py`). The schemas are strict and took several fix rounds.
   - The docs say to log pre-authorisation as decision_log category `approval_policy`, but the schema's enum doesn't include it, so I logged it under `pipeline_selection`.
   - The research stage's "8 web searches" criterion was skipped on purpose: the lore is private and the sources are local files.
7. **Font.** IM Fell English is loaded through `@remotion/google-fonts`, a free font fetched with no key.

## 5. Honest assessment

### Strengths
- **Good orchestration skeleton.** The stages, checkpoints, decision log, and an automatic post-render QA that actually caught a real issue (true-peak overshoot).
- **Atelier mode is the real value for Watcher videos.** Full Remotion/React control (custom captions, reframing, grade, title animation) inside a reproducible, versioned project, with stills previews before committing to a 4-minute render.
- **Local-friendly where it counts.** ffmpeg post, faster-whisper transcription, sidechain ducking and loudness are all usable without keys.
- **Resumable.** Everything is files and JSON: re-rendering after a Composition.tsx tweak is one command (`work/render.py 2`).

### Limits
- **Generation is cloud-first.** All TTS, image, video and music generators are paid or need keys, and none were usable here. Local options are only Piper, which needs a manual model and isn't the cloned voice, and ComfyUI hooks (not set up). Under the no-API rule, OpenMontage is an editor and orchestrator, not a generator.
- **Heavy ceremony for a 40-second piece.** It assumes a live human at four gates, uses very strict schemas, and has many director skill files to read. Most of the time went into the process, not the craft.
- **Stock renderers are generic.** They are social-video styled (fixed fonts, boxed captions, centre crop). Anything with the Watcher's look needs atelier, which means writing React by hand.
- **Audio tooling has real bugs** (multi-speech normalisation, mono collapse, 192 kHz output, fixed duck depth). Plan to pre-mix stems.
- **Resources.** Remotion plus headless Chrome needs ~3+ GB RAM at concurrency 2 on this box, with long renders (~4 min for 41 s). Film grain also makes files large.
- **HyperFrames runtime** needs Node 22 (box has Node 20).
- **Shared-box incident.** Even at concurrency 2 with the cache cap, my Remotion renders added to box-wide memory pressure (llama-server, the OmniVoice server, other agents' browsers were also resident). The kernel OOM killer fired:
  - ~07:35 PT and ~07:46 PT: killed Chrome renderer processes.
  - 07:46:57 PT: killed a 4.6 GB python process, almost certainly the shared OmniVoice TTS server; 127.0.0.1:8765 has been down since.
  - 07:54:51 PT: killed another agent's 6.2 GB python job while my Whisper checks were running.

  On this box, render at concurrency 1, and don't render while the TTS server or LLM is busy.

### For Watcher videos
Good as a container: a scripted, versioned edit with a local voice clone, local music and the Composition.tsx template from this project. Next time it would be much faster:
1. Copy this project.
2. Swap props.json and the narration.
3. Re-render.

The weak link is source footage. The current clips mix pencil-ink, toon-3D and greybox styles, and only one clip shows the canonical face. OpenMontage can't fix that locally.

### For Inspirado Projecto podcast clips
The `podcast-repurpose` and `clip-factory` pipelines (both beta, not tested here) fit well:
- faster-whisper transcription works locally.
- Captioned clips and audiograms are mostly ffmpeg/Remotion.
- Speaker diarization needs `whisperx` (not installed).
- Clip selection is done by the agent reading the transcript.

Expect to hand-tune caption style the same way (atelier or a forked renderer) to match the brand.

### For dubbing
The `localization-dub` pipeline (beta, not tested) is transcript-first:
- transcriber, then translation done by the agent itself (no translation tool), then `tts_selector`, then mix.
- Its TTS options are cloud voices or Piper. It has no hook for a local cloned voice like OmniVoice.
- Lip sync is Wav2Lip (local, not installed) or Kling (paid).

To dub in CEC's voice, it would need a small OpenMontage tool wrapper around the OmniVoice server, plus timing-fit logic (speed and per-line stretch). Neither exists yet.

## 6. Known flaws in this teaser
- Mixed visual styles: pencil-ink Imagine clips, a toon-3D portrait render, and a greybox town still.
- The canonical face (white eyes, double-breasted coat) appears in only one shot. Elsewhere the Watcher is seen from behind, and the coat reads as single-breasted.
- One still insert (s6, the town). It is still foggy and flat even after extra contrast.
- s1 and s7 reuse the same clip as a deliberate bookend.
- Sources are 720p upscaled to 1080p, and the portrait shot is a crop out of 1080x1920.
- The dynamic duck is only ~3–4 dB (although the music sits 9–10 dB under the voice). Loudness is -15.7 LUFS, not -14.
- Whisper hears "keep count" as "keep counting", and the line-4 words "in the grey" are slightly masked by the mix.
- 99 MB for 41 s, because grain compresses poorly. A crf 19 `-tune grain` re-encode saved only 4%, so I didn't use it. For sharing, drop the grain opacity or encode at crf 23+.
