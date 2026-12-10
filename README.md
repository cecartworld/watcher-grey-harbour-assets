# The Watcher of Grey Harbour

An AI-generated video series, a catalogue of its 439 public episodes, and the point-and-click game growing out of it, continued and extended with Grok.

> **Read-only showcase.** This repo is public so it can be viewed, not edited. Pull requests and issues are not accepted.

**Watch the series:** [The Watcher of Grey Harbour playlist on YouTube](https://www.youtube.com/playlist?list=PL9Qo_mR6q1pR-g6RFkjBOGQbK5GqyUK3h)

Built by CEC ([cecartworld](https://github.com/cecartworld)).

---

## Built with Grok

- **The series.** I started the series with Sora. Since losing Sora access, I've continued it in Grok, using Grok's image and video generation, including longer episodes of roughly 9 to 13 minutes aimed at AI film festivals.
- **A Grok lore pack.** I catalogued every public episode (439 of the playlist's 554 videos; 434 transcribed, 5 silent) into a world bible, a study of the Watcher character, and a canon spelling list. [`lore-of-grey-harbour/grok-lore-pack/`](lore-of-grey-harbour/grok-lore-pack/) repackages that as files ready to upload to Grok: a master lore document, a chronological episode guide, and upload instructions, so Grok can work from the same canon as the series.
- **A game built with Grok Bot.** The game is a Godot 4 point-and-click adventure, built with Grok Bot alongside Blender and Blender-MCP. A shared project brief, the *3D Asset Pipeline & Integration Master Guide*, keeps every session consistent.
- **A path to the Grok API.** In the pier prototype, the Watcher speaks through a small local LLM. [`godot-pier/NOTES.md`](godot-pier/NOTES.md) documents how to point his dialogue at the Grok API instead.

**What I'm working toward:** longer episodes for festival screenings, a playable Act 1 of the game on and around the beach, and the Watcher's conversations running on Grok.

## Start here (a two-minute tour)

1. **Watch** a few episodes in the playlist above.
2. **Read the world:** [`lore-of-grey-harbour/`](lore-of-grey-harbour/) has the episode index, the world bible (`GREY-HARBOUR-BIBLE.md`), the Watcher study (`THE-WATCHER.md`), and the canon list (`CANON.md`).
3. **See the prototype:** [`godot-pier/NOTES.md`](godot-pier/NOTES.md) explains the playable pier, and screenshots are under `godot-pier/docs/`.
4. **See the game plan:** [`game/HANDOFF.md`](game/HANDOFF.md), [`game/SCOPE.md`](game/SCOPE.md), and [`game/STRUCTURE.md`](game/STRUCTURE.md).
5. **See the pipeline:** [`tools/`](tools/) holds the Blender QA-and-export scripts and `token_kit`; [`tech_stack.md`](tech_stack.md) lists the toolchain.
6. **Check progress:** [`PROGRESS.md`](PROGRESS.md) is the log for the episode watch notes, the lore catalogue, and the voice catalogue (last updated 2026-09-17 PT).

## About the project

The Watcher of Grey Harbour is an AI-generated video series. It started as short episodes, and I'm now producing longer episodes, with *Over the Garden Wall* as the reference for tone and length. Audio normalization and loudness consistency across playback environments are a focus, since I'm targeting big-screen festival screenings.

The same world is becoming a game, built in Godot 4 on the Popochiu framework with Blender, targeting desktop plus a lightweight HTML5/Web export for itch.io.

This repo holds the working material behind both: character models, rigs, harbour environments, voice work, reference images, lore, and the scripts that build and process them.

## Tech stack

- **Engine:** Godot 4 with the Popochiu point-and-click framework
- **3D:** Blender 4.5 LTS; AI generation with InstantMesh, Hunyuan3D-2.1, and TripoSR; MPFB characters; Kimodo and UniMate for motion
- **Audio and transcripts:** faster-whisper for episode transcripts; Piper for voice tests
- **Video:** Grok image and video generation; CapCut, Kling, and OpenMontage for tests and teasers
- **Agent tooling:** Grok Bot, Blender-MCP, custom MCP servers

## Backup layout

This is a backup of the working folder (first backup: 2026-10-08 PT). Big binary files (`.blend`, `.glb`, `.fbx`, audio, video, images, PDFs, `.npz`/`.npy`) are stored with **Git LFS**. Run `git lfs install` before cloning so you get the real files and not pointer stubs.

```bash
git lfs install
git clone https://github.com/cecartworld/watcher-grey-harbour-assets.git
```

The repo is large. If you only want to browse, GitHub's web view is the easiest way in.

| Folder | What's in it |
| --- | --- |
| `3d-model/` | First Watcher 3D model tests (Hunyuan / InstantMesh GLBs, notes) |
| `3d-mpfb/` | MPFB-built Watcher character (`.blend`, `.glb`, `.fbx`, build script, previews) |
| `rig-walk/` | Rigged Watcher walk cycle (blend, GLB/FBX animation, mocap, scripts, preview video) |
| `kimodo-test/` | Kimodo motion tests: retargeted blends, pockets v2/v3 models, exported animation GLBs, previews, notes |
| `unimate-plan/` | UniMate animation plan, prompts, scripts and result GLBs (the matching FBX copies are left out) |
| `world-expansion/` | Harbour world v3 (blend, GLBs, previews, Polyfork asset sources) |
| `world-expansion-v4/` | Harbour world v4 (blend, GLBs incl. colliders, notes) |
| `world-expansion-v5-townsfolk/` | Harbour world v5 and townsfolk (blends, GLBs, previews) |
| `world-expansion-v6/` | Harbour world v6: world/townsfolk blends and GLBs, bureau, psycorp, townsfolk, reference, compare shots, build scripts |
| `interiors/` | Interiors (Tavern, Times, Arcade, etc.): design docs, blends, GLBs, refs, build scripts |
| `polyfork-harbour/` | Polyfork harbour set (blends, GLBs, textures, hero renders, walk videos) |
| `pier-pirate/` | Pier pirate short: clips, keyframes, stills, audio, final video |
| `reference/` | Watcher reference images (face, T-pose, turnaround) and reference video |
| `voice-catalogue/` | Watcher voice catalogue: grouped clean voice clips, references, method notes |
| `voice-commercial/` | Commercial voice tests: samples, A/B, dialogue v1, Piper dataset, scores and scripts |
| `voice-clone-upload/` | Clean Watcher-only voice exports used for voice cloning, QC and scripts |
| `flow-minute-01/` | Flow "minute 01": audio, clips, refs, scripts |
| `flow-images/`, `flow-stills/` | Flow still images |
| `philosophical-videos/` | Philosophical short videos: clips, audio, ambient bed, stills, plan |
| `openmontage-teaser/` | OpenMontage teaser videos, script, subtitles, contact sheet |
| `capcut-feature-film/` | CapCut feature film exports |
| `kling-motion/` | Kling motion test |
| `lore/`, `lore-of-grey-harbour/`, `lore-pdfs/` | Lore: books, PDFs, extracted text, episode guide, transcripts, canon and bible docs, and the Grok lore pack |
| `notes/`, `batches/`, `inventory/`, `videos/` | Watch notes, batch descriptions and manifests, playlist inventory, per-batch video lists (no video files) |
| `game/` | The game project: a Godot 4 point-and-click adventure built on the Popochiu framework (rooms, dialogue, and the design docs for scope, structure, puzzles and lore) |
| `godot-pier/` | The playable pier prototype (Godot 4.7.2): drift down the foggy pier as a revenant and talk to the Watcher, who answers through a small local LLM. Frozen backup that serves as the canon look for the game |
| `godot-pier-v63-bureau-lighthouse/` | The v63 build of the pier prototype's Bureau of Sand and lighthouse peninsula: lighthouse GLB, ground and rock textures, scripts, stills, Blender build script |
| `godot-pier-retired/` | Retired townsfolk scripts and test bits (the old build zips are left out) |
| `tools/` | Pipeline tools: Blender QA-and-export scripts for GLBs (vendored from an MIT-licensed project) and `token_kit`, small Python helpers for caching and trimming AI tool output |
| `tooling/` | Tool notes |

## Not included

- `godot-pier-dist/` and `godot-pier-retired/dist-round3/`: split zips of game builds.
- Temp and derived archives (`*.zip`, `*.zip.partN`, `*.tar.gz`), the downloaded YouTube videos in `videos/`, and the `yt-dlp` binary.
- Model weights, checkpoints and training caches (`*.pt`, Piper `cache/` and `train/`), venvs, `node_modules`, `__pycache__`, `.godot/` and `.import` caches, `*.blend1` backups, and logs.
- Render scratch under `work/`, `_work/` and `_vo-work/` folders. Only the scripts and notes from those are kept.
- Any file that matched a secret scan.

See `.gitignore` for the exact rules.

## License

© 2026 cecartworld. All rights reserved. The original assets, characters, lore, and audio in this repo are shared for viewing and review only. Please don't reuse, redistribute, or train on them without permission.

Third-party components keep their own licenses, which are included in their folders: the Popochiu addon (`game/addons/`), Kenney assets, ambientCG textures, and the Blender QA scripts in `tools/blender/`.
