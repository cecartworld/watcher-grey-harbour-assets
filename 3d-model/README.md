# The Watcher of Grey Harbour — 3D model v2

Improved textured pass (v2) after an earlier rough TripoSR (vertex-color) attempt.

## Deliverables

| File | Role |
|------|------|
| `watcher-grey-harbour-v2.glb` | **Main deliverable** — UV/PBR-textured GLB (~1.9 MB) |
| `watcher-grey-harbour-v2.obj` + `.mtl` + `watcher-v2-atlas.png` | OBJ package (same mesh/texture) |
| `watcher-v2-preview.png` | Front software preview of textured mesh |
| `watcher-v2-preview-strip.png` | Reference / front / ¾ / atlas strip |
| `watcher-cropped-square.png` | rembg + square cutout used as input |
| `watcher-fullbody-front-ref.png` | Original front reference |
| `hunyuan-white-mesh.glb` | Intermediate untextured Hunyuan shape (kept for provenance) |

Do **not** overwrite older GLBs; this pass is named `*-v2.*`.

## What worked

1. **Crop / rembg** — `rembg` (BRIA RMBG) → `watcher-cropped-square.png` (785² RGBA) and RGB-on-gray variant.
2. **Shape** — Hugging Face Space **`tencent/Hunyuan3D-2`**, endpoint `/shape_generation`  
   - Turbo/Low-friendly settings: seed `42`, steps `20`, octree `128`, rembg off (already cut out).  
   - Raw output: ~56k verts / ~129k faces, solid gray (no generative texture).
3. **Texture** — Generative textured Spaces were blocked (see failures). Fallback: **local planar-UV bake** of the reference onto the Hunyuan mesh:
   - Quadric decimate → ~15k verts / **27,728 faces** (game-asset range).
   - Front faces → left half of 1024² atlas (reference image).
   - Back faces → right half (darkened coat fill + light noise).
   - Exported as glTF **PBR** `baseColorTexture` (metallic 0, roughness ~0.88).

## Mesh stats (v2 GLB)

- Vertices: **14,973**
- Faces: **27,728**
- UVs: yes (`TextureVisuals`, shape 14973×2)
- Material: `PBRMaterial` with **1024×1024** baseColor image (not vertex colors)
- Bounds (approx): X ≈ 1.79, Y ≈ 1.96, Z ≈ 0.55 (Y-up character)

## Space / model attempts (failures)

| Target | Result |
|--------|--------|
| `trellis-community/TRELLIS` | API OK; `/generate_and_extract_glb` → **ZeroGPU quota exhausted** (120s requested, 0s left). Retry later same day still blocked. |
| `microsoft/TRELLIS.2` | Preprocess OK; `/image_to_3d` → **ZeroGPU quota exhausted**. |
| `JeffreyXiang/TRELLIS`, `Microsoft/TRELLIS` | Space `CONFIG_ERROR`. |
| `tencent/Hunyuan3D-2` `/generation_all` | Server **`NameError`** (texture path broken on Space). Shape-only works. |
| `tencent/Hunyuan3D-2.1` | ZeroGPU: requested duration **> max** without HF Pro. |
| `stabilityai/stable-fast-3d` | Opaque Gradio server exception. |
| `VAST-AI/TripoSG` | **ZeroGPU quota exhausted**. |
| `TencentARC/InstantMesh` | Preprocess OK; `/generate_mvs` → **ZeroGPU quota exhausted**. |
| `ashawkey/LGM` | Only Gaussian **PLY** (no textured mesh GLB) — skipped. |
| Meshy / Tripo3D | Not used (free tier paywalls exports). |

Anonymous ZeroGPU was exhausted for this egress IP; no `HF_TOKEN` was available in the environment. Re-run TRELLIS/TRELLIS.2 with a Hugging Face account token when quota resets for a true generative PBR atlas.

## License / commercial use (honest)

| Component | License notes |
|-----------|----------------|
| **Character art** (Watcher reference) | CEC original — your rights. |
| **Hunyuan3D-2 weights / Space output (shape)** | **Tencent Hunyuan 3D Community License** (not MIT). Check current Tencent terms before commercial redistribution of the *generated geometry*. Non-commercial / research use is typically allowed; commercial use may require compliance with Tencent’s community license limits (e.g. user/revenue thresholds — verify on the model card). |
| **Local UV bake code / atlas from your art** | Your art projected onto the mesh — texture content is yours. |
| **TRELLIS** (if used later) | MIT for model code/weights — preferred for commercial-friendly generative texture. |

This v2 mesh **geometry** inherits Hunyuan3D-2 licensing constraints; the **texture image** is derived from CEC’s reference.

## Quality notes

- **Face / front:** Planar projection preserves beanie, turtleneck ribbing cues, coat lapels, belt, and the **“Watcher” chest patch** when viewed from the front (see atlas left half). Low-poly facets soften fine cross-hatching.
- **Back / sides:** No back reference — filled with darkened coat tone; will not match a real back design. Expect smear/stretch if you orbit past ¾ views.
- **Coat:** Silhouette is blocky but readable (long open coat, boots). Open coat flaps and epaulet micro-detail are under-resolved at ~28k faces.
- **Patch:** Present on the front atlas; readability depends on viewer/filtering at distance.
- **vs TripoSR v1:** This pass has real **UV + image texture** (PBR) instead of vertex colors only, and cleaner game-scale topology.

## How to improve next

1. Supply `HF_TOKEN` (or wait for ZeroGPU reset) and re-run **`trellis-community/TRELLIS`** or **`microsoft/TRELLIS.2`** for generative UV/PBR.
2. Or fix Hunyuan `/generation_all` / texgen when the Space bug clears, then re-export with texture.
3. Add side/back reference images for multi-view (TRELLIS multi-image or Hunyuan MV slots).

## Reproduce (shape + local bake)

```bash
source /workspace/venv-3d/bin/activate
# shape via gradio_client → tencent/Hunyuan3D-2 /shape_generation
# then planar UV bake script (see bake-run.log history)
```

Logs: `trellis-run.log`, `trellis2-run.log`, `hunyuan-*.log`, `sf3d-run.log`, `triposg-run.log`, `instantmesh-run.log`, `bake-run.log`.
