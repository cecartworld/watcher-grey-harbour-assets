# Watcher of Grey Harbour assets

Private asset store for The Watcher of Grey Harbour.

## Backup layout

This is a backup of `/workspace/watcher-grey-harbour/` on the box (first backup: 2026-10-08 PT).
Big binary files (`.blend`, `.glb`, `.fbx`, audio, video, images, PDFs, `.npz`/`.npy`) are stored with **Git LFS**.
Run `git lfs install` before cloning so you get the real files and not pointer stubs.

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
| `lore/`, `lore-of-grey-harbour/`, `lore-pdfs/` | Lore: books, PDFs, extracted text, episode guide, transcripts, canon and bible docs |
| `notes/`, `batches/`, `inventory/`, `videos/` | Watch notes, batch descriptions and manifests, playlist inventory, per-batch video lists (no video files) |
| `godot-pier-retired/` | Retired townsfolk scripts and test bits (the old build zips are left out) |
| `tooling/` | Tool notes |

## Not included

- **`godot-pier/` (the game) is excluded on purpose.** Watcher owns the game project.
- `godot-pier-dist/` and `godot-pier-retired/dist-round3/`: split zips of game builds.
- Temp and derived archives (`*.zip`, `*.zip.partN`, `*.tar.gz`), the downloaded YouTube videos in `videos/`, and the `yt-dlp` binary.
- Model weights, checkpoints and training caches (`*.pt`, Piper `cache/` and `train/`), venvs, `node_modules`, `__pycache__`, `.godot/` and `.import` caches, `*.blend1` backups, and logs.
- Render scratch under `work/`, `_work/` and `_vo-work/` folders. Only the scripts and notes from those are kept.
- Any file that matched a secret scan.

See `.gitignore` for the exact rules.
