# Sea Scorpions — game-weight v4 (assets only)

Built 2026-11-20 ~08:40 UK time by Arthur. CEC yes (via Dali, t83u, 8:16 AM UK time): "He looks better now. Yes pass him to Arthur."
Assets only: no repo change, no Godot import, no merge. v1, face-fix-v2..v6, instanced-40, game-weight-v3 and tripo-v2 are untouched.

## Command
```
cd /workspace/harbour-finish/tripo/fisherman-sea-scorpions/game-weight-v4
./rebuild.sh --fisherman ../tripo-v2/fisherman_sea_scorpions_tripo_v2.glb   # full rebuild (~7 min incl. renders)
./rebuild.sh --place-only                                                   # reuse game GLBs, redo spots/preview/renders
```
rebuild.sh waits while any Blender runs (shared-box rule), then runs Blender headless, then `sheets_v4.py` (system python3 + PIL) for the compare and contact sheet.
`--fisherman` already existed in v3; v4 is a copy of v3 with: default input = Tripo v2, scale derived from the source height, new spot placement (`place_v4.py`), side + close-up renders, contact sheet.

## Files
| File | Size | Tris | Notes |
|---|---|---|---|
| `fisherman_v4_game.glb` | 7.59 MB (7,958,280 B) | 19,999 | 1 mesh, 1.80 m, feet at origin, +Z front, 2K textures. Source 1,945,773 tris. |
| `lobster_game.glb` | 2.09 MB (2,188,620 B) | 2,200 | one lobster, 0.36 m claw-to-tail, 1K textures |
| `preview_lobsters40_v4.glb` | 9.69 MB (10,158,244 B) | 19,999 + 40 × 2,200 = 107,999 drawn | 2 meshes, 43 nodes; 40 `SS_Lobster_NN` nodes share `SS_Lobster_mesh_shared` (unfused, instanced) |
| `lobsters40_on_v4.json` | | | 40 transforms (translation, rotation_xyzw, scale [1,1,1], column-major matrix) relative to the fisherman root + per-lobster contact diagnostics |
| `render_front/three_quarter/side/back.png`, `render_closeup_head_shoulders/torso/legs_boots.png`, `render_face_front_closeup_no_lobsters.png` | | | Cycles 48 spp |
| `contact_sheet_v4.png`, `compare_v2raw_vs_game.png` | | | |

## Spots (all 40 re-derived on the v2 surface)
The v1 transforms were tuned on the Janus v1 body (backwards limbs, arms closer in), and in the instanced-40 preview several already floated beside the arms. So none were kept: each spot is a probe ray onto the v2 game mesh (torso/head/legs: horizontal ray to the body axis; arms: ray to the shoulder→wrist axis; hat/shoulders/boots: ray straight down), aligned to the smoothed surface normal with a crawl heading (up/down/around/diagonal/forward/outward), then a 75-pose search (yaw ±30°, pitch ±20°, roll ±12°) plus a lift along the normal so the closest lobster vertex sits ~2 mm off the surface. Score penalises floating belly, penetration, face overlap and lobster-on-lobster overlap.
- Regions: arms 10, shoulders 6, chest 5, hat brim 3, hat crown 2, back 3, coat skirts 3, lap (front thighs) 3, lower legs 3, boots 2.
- Contact: closest lobster vertex 0.7–3.1 mm from the body on all 40 (none floating, none buried; inside/outside checked by nearest-normal + 3-ray parity).
- Face: 0 lobster sample points inside the face/beard box (y 1.40–1.61, |x| < 0.12, front).
- Slot names are re-numbered by region; `moved_from_v1_m` in the JSON compares same-named slots and is not a one-to-one move.
- Lobster-on-lobster overlap: 0–17.5% of a lobster's samples inside a neighbour's shrunken box (worst: 03 brim, 09 shoulder, 20/21 coat skirts). That reads as piling, not clipping, in the renders.

## Look check (honest)
- Reads as the man covered head to boot in red lobsters, face fully clear, hat brim and crown carrying 5.
- Rigid lobsters on thin round parts (forearms, outer shoulders) touch at the legs but stick out somewhat, like they are clinging sideways. Fine for a still pose; the jump-off animation will hide it.
- Decimation artefacts carried over from the v3 pipeline: thin dark UV-seam cracks on the hat brim, forehead, coat and trousers of the 20k fisherman, and faceted shading/cracks on the 2.2k lobster. Visible in close-ups, mostly gone at game distance. A seam-preserving decimate or a texture re-bake would fix it if wanted.
- Mouth reads as a pale grimace in both the raw Tripo v2 and the game mesh (source, not decimation).
