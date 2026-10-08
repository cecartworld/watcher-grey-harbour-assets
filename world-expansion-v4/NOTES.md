# Grey Harbour v4: colliders, 1840s fronts, beach booth, townsfolk

v4 = v3 (`../world-expansion/harbour-world-v3.blend`, read-only) plus four additions. Built headless with Blender 4.5.14
(`nice -n 15`, `-t 2`, one job at a time). Full pipeline: `scripts/run_all.sh`. See GAPS.md for how it fits godot-pier and SOURCES.md for assets.

## Files
| File | What |
|---|---|
| `harbour-world-v4.blend` | full scene: v2 pier, v3 town, `V4_*` collections, townsfolk on paths, waypoint empties, preview cameras |
| `harbour-world-v4.glb` | full world (Harbour, SetDressing, Landmarks, Expansion, V4_*) **with colliders**; drop-in for `harbour-set.glb` + town (36 MB) |
| `harbour-world-v4-colliders.glb` | colliders only (144 nodes, 5,216 tris, 0.55 MB) |
| `harbour-world-v4-expansion.glb` | town + v4 visuals, no pier, no colliders: drop-in input for godot-pier's `build_town.py` (25 MB) |
| `townsfolk/<Name>.glb` x 8, `townsfolk/waypoints.json` | wandering extras + routes |
| `preview-v4-beach-booth.png`, `preview-v4-townsfolk-beach.png`, `preview-v4-street-fronts.png`, `preview-v4-wide.png` | EEVEE, 960x540, 8 samples, one at a time |
| `refs/` | stills pulled from CEC's videos + `people-ref-sheet.jpg` used for the townsfolk look |
| `scripts/` | all build scripts (v3 ones reused: `gh_lib.py`, `export_v3.py`, `render_preview.py` (+ink_far / exposure args), `verify_v3.py`, ...) |
| `work/` | logs, verify JSON, walk map, Godot headless test project, per-character source .blends |

## What changed from v3
1. **Colliders** (`V4_Colliders`, hidden in renders) - see convention below.
2. **1840s fronts** (`V4_Fronts`, 23 objects, 18,754 tris) on Warehouse No.3, the Tavern, the Ship Chandler and the Grey Harbour Times:
   ashlar ground floors, weatherboard or lime render above, small-pane sash windows with stone lintels + sills, shutters, boarded windows
   (Polyfork timber-deck-tile), ledged plank doors with strap hinges, cargo + loft doors and a hoist beam on the warehouse,
   a chandlery shopfront on a Polyfork retaining-wall plinth, side walls. Weathering = grime / darkened-base / wet materials, rain streaks under sills, a few missing or sprung weatherboards.
   The v3 modern window bands / doors they replace (143 objects, 28,559 tris) were moved to `V4_Retired` (kept in the blend, not exported).
3. **Paving ink fix** (`V4_Paving`, 2,970 tris): the quay flagstones and plaza setts are now one continuous surface each
   (`EXP_QuayFlagStreet`, `EXP_PlazaSettSurface`) with joints painted in vertex colour, so the Freestyle/ink pass no longer
   draws a dashed line at every tile edge. The names still match build_town.py's COBBLE regex.
4. **Beach telephone booth** (`V4_BeachBooth`, 37 objects, 8,821 tris) at Blender (39.7, -25.3, -0.98) = Godot (39.7, -0.98, 25.3):
   a copy of v2's booth mesh, sunk 0.85 m and tilted (9, -6, 28 deg), weathered grey wood, ~70 % of panes knocked out,
   hole in the roof; a Polyfork dead tree grows up through the roof, 4 limbs + twigs out of the panes, 9 roots and a root
   flare over the base, shingle heaps, glass shards, dead vines. No light, nothing emissive. **The v2 vine-covered booth is untouched.**
5. **Stair-top fix** (`V4_Fixes`, 48 tris): v3's top stair landing (z 12) stopped ~1.1 m below the cliff-top ground (z 13.1);
   4 timber treads + `COL_StairTopRamp` / `COL_StairTopLip` now bridge it.
6. **Townsfolk** (`V4_Townsfolk`, 8 characters) following `PATH_<route>` curves; `V4_Waypoints` empties; preview cameras `PreviewCam_*`.

Look rules held: fog, grey-blue palette, ink pass; lights unchanged from v3 (`LanternLight` (1, 0.56, 0.26) is the only warm
light; BoothBulb, DuskBacklight, EyeLight, SkyFill are cold); emissive materials are only the existing GH_LanternGlow,
GH_LighthouseLamp and PierThing_EyeGlint. Galleon, lighthouse, vine-covered booth and the RETURN WHEN READY crate are present and unchanged.
A pre-existing v2 Watcher model (`Human`, `Human.rig`, `Coat`) sits at the origin in the blend's root collection, as in v3; it is not exported.

## Origin / scale check (same method as v3) - PASSED
`scripts/verify_v4.py` -> `work/verify_v4.json`: re-imported v2 `harbour-set.glb`, v3 GLB and v4 GLB into empty scenes.
**All 72 v2 meshes are present in v4, 0 vertex-count mismatches, max world-bbox delta 0.0 m.** `GH_PierDeck` is
(-1.3935, -16.0, -0.27)...(1.3923, 46.0007, 0.003) in both v2 and v4. Same exporter settings as v3 (`export_yup`, frame 1).
So instance every v4 GLB at the identity transform, like `harbour-set.glb` / `town.glb`.

## Triangle counts (from verify_v4.json)
| | tris |
|---|---|
| v3 world GLB | 437,047 |
| v4 world GLB, total | 444,297 (550 meshes) |
| v4 world GLB without colliders | 439,081 |
| new v4 visual geometry | **30,593** (Fronts 18,754 + BeachBooth 8,821 + Paving 2,970 + Fixes 48), budget was ~300k |
| v3 parts retired | -28,559 -> net visual change vs v3 **+2,034** |
| colliders | 5,216 (144 nodes) |
| townsfolk (separate GLBs, not in world GLB) | 16,494-16,498 each, 131,965 for all 8 |

## Collider convention
- Blender objects `COL_<what>-colonly` / `COL_<what>-convcolonly` in `V4_Colliders`; in the GLBs they are `GH_COL_...` (the GH_ prefix the v3 exporter adds).
- Godot scene-import suffixes: **`-colonly`** -> StaticBody3D + trimesh shape, no mesh (only `GH_COL_Land-colonly`, the
  planar-dissolved v3 land heightfield); **`-convcolonly`** -> StaticBody3D + convex shape, no mesh (the other 143: quay,
  plaza, pier-joint slabs flush at z 0, sea wall, water-steps ramp, 15 building / shed shells as boxes, boathouse walkways,
  stair landings, cliff stair ramps (37.5 deg, flush at both ends), stair-top ramp + lip, beach boardwalk, step-bridge ramp, big props, the new beach booth).
- **No pier-deck collider**: godot-pier's `main.gd` already builds deck, rail, end and prop boxes.
- Headless Godot 4.7.2 import test (`work/godot_test/`, a temp project; godot-pier not touched): colliders GLB -> **144 StaticBody3D
  (143 convex + 1 trimesh), 0 leftover meshes**. Rays down from every waypoint hit ground (max |dy| 0.25 m on the stair ramps),
  except the pier route, which needs main.gd's deck boxes (expected).
- Use: either instance `harbour-world-v4-colliders.glb` next to town.glb and drop town.glb's trimesh `-col` chunks, or keep
  build_town.py's `-col` chunks and add only what is missing. Don't use both sets for the same surfaces (double floors are harmless but wasteful).

## Godot: townsfolk + waypoints
Each `townsfolk/<Name>.glb`: MPFB CC0 body + `game_engine` 53-bone rig (same bones as revenant.glb), root node `<Name>.rig`,
clips **`<Name>_Walk`** (32 frames @ 24 fps = 1.333 s, in place, loops cleanly) and **`<Name>_Idle`** (97 frames), flat materials,
model faces **+Z**. Verified in the headless test: 53 bones, both clips, walk length 1.333 s for all 8.

| NPC | tris | height m | route | anim_speed_scale | move m/s |
|---|---|---|---|---|---|
| FishermanOilskin | 16,494 | 1.73 | beach_shore (loop) | 0.95 | 0.71 |
| FishermanKnit | 16,495 | 1.71 | pier_stroll (pingpong) | 1.0 | 0.73 |
| SailorStriped | 16,494 | 1.61 | cliff_stairs (pingpong) | 1.08 | 0.74 |
| DockWorker | 16,495 | 1.70 | boathouse_walk (pingpong) | 1.0 | 0.73 |
| GentlemanTopHat | 16,498 | 1.78 (1.95 with hat) | quay_front (pingpong) | 0.9 | 0.70 |
| WomanBonnet | 16,497 | 1.49 | beach_quay_link (pingpong) | 0.95 | 0.60 |
| GirlPinafore | 16,496 | 1.14 | beach_children (loop) | 1.15 | 0.56 |
| BoyCap | 16,496 | 1.30 | beach_children (loop) | 1.15 | 0.61 |

`waypoints.json` (`format: grey-harbour-waypoints/1`, metres, **Godot coordinates** in `points`, Blender ones in `points_blender`):
`routes[]` = {id, mode `loop`|`pingpong`, points, pauses [{index, seconds}], length_m, lap_length_m, passes_reserved, blender_path};
`npcs[]` = {name, role, glb, root_node, anims {walk, idle}, walk_speed_mps, anim_speed_scale, move_speed_mps, route, start_phase (0-1 along the lap), height_m, tris}.
Routes were A*-planned on a 0.25 m walk map of the colliders (0.42 m clearance, 0.24 m on the pier). They may **pass through**
reserved character spots but **never pause in one** (`reserved_spots_rule`). In the blend: curves `PATH_<route>`, empties `WP_<route>_NN`.

Copy the GLBs + JSON to e.g. `res://assets/townsfolk/`, then roughly:
```gdscript
var wp = JSON.parse_string(FileAccess.get_file_as_string("res://assets/townsfolk/waypoints.json"))
var routes := {}
for r in wp.routes: routes[r.id] = r
for n in wp.npcs:
    var npc: Node3D = load("res://assets/townsfolk/%s.glb" % n.name).instantiate()
    add_child(npc)
    var ap: AnimationPlayer = npc.find_children("*", "AnimationPlayer", true, false)[0]
    ap.get_animation(n.anims.walk).loop_mode = Animation.LOOP_LINEAR   # glTF clips import non-looping
    ap.get_animation(n.anims.idle).loop_mode = Animation.LOOP_LINEAR
    ap.play(n.anims.walk); ap.speed_scale = n.anim_speed_scale
    # per frame: move toward routes[n.route].points[i] at n.move_speed_mps; on arrival i += 1
    # (loop: wrap; pingpong: reverse at the ends); at a pause index play idle for `seconds`.
    # Facing: model front is +Z -> npc.look_at(target, Vector3.UP, true)  (use_model_front)
    # Height: ray down from target + 2 m and snap y (pier points need main.gd's deck colliders).
```
Start each NPC at `start_phase * lap_length_m` along its route. They are background extras: no dialogue, no LLM/voice config needed.
Walk credit (if shown anywhere): "The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217." (CMU 91_14).

## Previews (EEVEE, 960x540, 8 samples, rendered one at a time)
- `preview-v4-beach-booth.png`: PreviewCam_BeachBooth, fog 0.024, frame 1
- `preview-v4-townsfolk-beach.png`: PreviewCam_Townsfolk, fog 0.022, frame 337
- `preview-v4-street-fronts.png`: PreviewCam_Fronts, fog 0.022, frame 121
- `preview-v4-wide.png`: PreviewCam_Wide, fog 0.012, frame 121

## Known issues
- Beach boardwalk collider edges are ~0.3 m ledges above the shingle (v3 geometry); the player may not step up them except at the ends. UNVERIFIED in game.
- Cliff stairs, stair-top ramp and colliders in general were checked only by rays and a headless import; **real player walking / collision feel is UNVERIFIED**.
- All 8 share one walk take (CMU 91_14, a slow, heavy walk; posture straightened, varied by speed and proportions) and one idle. Fine for extras, samey up close.
- Clothing is close-fitting shell geometry; coat tails and skirts are slightly jagged and can clip the legs at full stride; faces/hands are untextured MPFB skin. Up-close quality UNVERIFIED in Godot.
- The girl and boy share the `beach_children` loop at different speeds, so they sometimes overlap; add simple avoidance or give them equal speed.
- `boathouse_walk` passes through the boathouse interior spot (no pause there); `pier_stroll` turns at Godot z 17 (Blender y 17), short of the PierThing.
- The Tavern keeps v3's 3-bay canvas awning, which still looks a bit modern.
- The ink look is a Blender compositor pass; Godot uses its own shader, so in-game look is down to godot-pier.
- Polyfork GLBs (`polyfork/`) are free for commercial use but **must not be redistributed as standalone files**; ship them only baked into the game.
