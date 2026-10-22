# tools/blender — QA-gated GLB export

Vendored from [EL4CTEO/blender-skills](https://github.com/EL4CTEO/blender-skills) @ `71d031d`
(MIT, © 2026 EL4CTEO — see `LICENSE-blender-skills`). Only these files were copied, unmodified:

- `qa_check.py` — from `skills/blender-asset-qa/scripts/` (mesh/UV/normals/z-fight/floating-part checks)
- `export_asset.py` — from `skills/blender-export-pipelines/scripts/` (we use the `godot` GLB preset)
- `_bpyx.py` — shared helper both import

The repo's `install.sh` was never run. Upstream targets Blender 5.2; tested on our Blender
**4.5.14 LTS** with no API patches required (both scripts ran clean in background mode).

## Pre-export rule: QA before every GLB

```bash
tools/blender/export_glb.sh path/to/model.blend out/MODEL.glb [--profile game] [--strict]
```

1. Runs `qa_check.py`, writes `out/MODEL.qa.json`.
2. Exports via `export_asset.py --preset godot` only if QA has **no errors** (warnings OK;
   `--strict` blocks on warnings too). Exit 1 on block. `FORCE=1` overrides — say why in the commit.
3. `BLENDER=/path/to/blender` overrides the binary.

Run one Blender job at a time. Work on copies; neither script saves the .blend.

## Adopting it in existing pipelines (Ops)

Existing build scripts are unchanged. To adopt: where a script calls
`bpy.ops.export_scene.gltf(...)`, either call `export_glb.sh` on the saved .blend afterward, or
run `qa_check.py` as a gate first:
`blender -b X.blend --python tools/blender/qa_check.py -- --profile game` and stop if the
`@@JSON@@` line has `"pass": false`.

First test (Barnaby tavern patron, copy in /tmp): QA **failed** — no UV maps on mesh and collision
box, 20 z-fighting tri pairs; 1 warning (22 n-gons). Unforced export worked: 303.9 KB GLB,
2189 tris, 1 skin, 3 animations (Drink, Laugh, Toast).
