# Grey Harbour: world expansion v6 (look match, fixes, gulls, whale)

The baseline is v5 (`../world-expansion-v5-townsfolk/`), which is untouched. **godot-pier was not edited.** Everything below still has to be integrated by Watcher.
Coordinates are **Godot** (x east, y up, −Z out to sea) unless marked otherwise. Blender (x, y, z) → Godot (x, z, −y).
The style analysis is in `AESTHETIC_REFERENCE.md` and the music zones are in `ZONES.md`.

## Files
| Path | What |
|---|---|
| `harbour-world-v6.glb` | Full town and harbour: v6 look materials, tavern canopy, sign fixes, stair colliders. **No fauna.** |
| `harbour-world-v6-colliders.glb` | Colliders only (166 bodies, `-convcolonly` suffix) |
| `harbour-world-v6-expansion.glb` | Expansion-only meshes (for use on top of the v4 world) |
| `pier_kit_v6.glb` | Pier kit (geometry unchanged; v6 materials) |
| `bureau/` | Bureau of Sand. `bureau_of_sand.glb` was re-exported with v6 materials (geometry unchanged). `bureau_of_sand.json`, `crab_lunch_route.json` and `crabs/` are v5 copies, unchanged. |
| `townsfolk/*.glb` | The 8 townsfolk with the v6 clipping fix and brighter matte cloth. Same rigs, clips and names as v5. |
| `routes_v6.json`, `personalities.json`, `PERSONALITIES.md` | Townsfolk data (routes are v5 routes; personalities unchanged) |
| `piers_berths.json` | Berths and lanes (v5, unchanged) |
| `gulls/seagull_v6.glb` | Animated herring gull: clips **Flap, Glide, Land, IdleLook, Hop, PeckEat, TakeOff**; 404 tris |
| `gulls/gull_food_v6.glb` | Food scraps: `Food_FishBit`, `Food_FishHead`, `Food_BreadCrust`, `Food_BreadCrustSmall`; 88 tris |
| `gull_spots.json` | 56 landing spots, 8 food spots, sky spawn points, fly-through paths, circles and behaviour params |
| `whale/whale_v6.glb` | Humpback whale, 14.4 m: clips **Surface, Blow, FlukeDive, Breach**; 496 tris |
| `whale_band.json` | Where a whale may appear (far out, clear of piers, berths and lanes), plus suggested sequences |
| `godot/seagull_controller.gd`, `godot/gull_manager.gd` | The landing-gull **add-on** to godot-pier's `scripts/gulls.gd` |
| `godot/whale_controller.gd` | **Optional, a suggestion only.** Watcher places and times the whale. |
| `godot/npc_controller.gd`, `townsfolk_manager.gd`, `townsfolk_example.tscn` | v5 copies, unchanged |
| `harbour-world-v6.blend`, `harbour-townsfolk-v6.blend` | Source blends (the look is applied) |
| `preview-v6-*.png` | 960×540 EEVEE previews (see below) |
| `reference/`, `compare/` | Style references and comparison sheets (see AESTHETIC_REFERENCE.md) |
| `tests/` | Test reports |
| `textures/` | Hatch, cross-hatch and paper-grain images used by the compositor look |
| `scripts/` | Full pipeline (see Pipeline) |
| `work/` | Scratch: probes, logs, the **TEMP** Godot test projects `work/godot_gull_test/` and `work/godot_test/` (not godot-pier), and render-only staging blends in `work/render/` |

## Triangle counts, v5 → v6 (visible tris, `work/verify_v6.json`)
| File | v5 | v6 | Δ | Notes |
|---|---|---|---|---|
| World | 448,882 | 446,754 | **−2,128** | See detail below |
| World colliders | 5,596 | 5,656 | +60 | 5 new COL_V6 bodies |
| Expansion | 274,707 | 273,099 | −1,608 | |
| Pier kit | 768 | 768 | 0 | |
| Bureau | 6,393 | 6,393 | 0 | 344 collider tris |
| Townsfolk (8) | 132,797 | 128,154 | **−4,643** | GLB import counts |
| New: seagull, food, whale | — | 404 / 88 / 496 | — | Separate GLBs |

World detail:
- Added: canopy +720 and V6_StairTopSteps +72.
- Removed: tavern porch awning −2,400, and the 8 static `Gull*` landmark objects (now excluded from export).

Townsfolk per character (v5 → v6):

| Character | v5 | v6 |
|---|---|---|
| BoyCap | 16,576 | 16,095 |
| DockWorker | 16,655 | 16,226 |
| FishermanKnit | 16,575 | 16,142 |
| FishermanOilskin | 16,622 | 16,467 |
| GentlemanTopHat | 16,642 | 16,330 |
| GirlPinafore | 16,576 | 15,513 |
| SailorStriped | 16,574 | 15,594 |
| WomanBonnet | 16,577 | 15,787 |

## Changed building fronts, and door positions for the interiors
**No building front moved or changed shape in v6.**
- `scripts/probe_fronts_v6.py` → `work/fronts_v6.json` hashed every `V4F_*` front, side and board mesh and the building shells in v5 and v6, and all are vertex-identical.
- The only front-area meshes that changed are sign text:
  - `EXP_SignText_Chand` and `_Chand_s`: un-mirrored in place.
  - `EXP_SignText_Times`: un-mirrored and recentred by +1.1 cm in x.
- The tavern change is an **added canopy over an unchanged door**. The retired v5 awning was not part of the front.
- There is no Arcade building in v5/v6.

So for every front, **old door = new door**:

| Front (mesh) | Door centre (Godot x, y, z) | Opening | Facing (outward normal) | v6 change |
|---|---|---|---|---|
| Quay **TAVERN** (`V4F_Tavern_Front`) | (−15.5, 0.0, 26.4); same in v5 | 1.1 × 2.15 m | **−Z** (toward the quay and sea) | Timber canopy added above. Spans x −18.12..−9.88, z 25.17..26.40. Board tops at y 2.98 at the wall and 2.64 at the front edge, so headroom at the front edge is about 2.6 m and the door is not blocked. |
| **Grey Harbour Times** (`V4F_GreyHarbourTimes_Front`) | (15.4, 0.0, 26.4); same in v5. Door x 14.85..15.95 | 1.1 × 2.15 m | **−Z** | Sign text un-mirrored only |
| Plaza **"Grey Harbour Tavern"** (ex-Chandlery, `V4F_Chandlery_Front`) | (0.0, 0.0, 34.1); same in v5. Door x −0.58..0.58 | 1.15 × 2.35 m | **−Z** (onto the plaza) | Sign text un-mirrored only |
| **Warehouse No. 3** (`V4F_WarehouseNo3_Front`, mesh spans x −34.3..−21.05, z 24.67..26.86) | Wall plane z ≈ 26.9. Double cargo doors about 3.3 m wide, centred x ≈ −30.6 and −24.4 (y 0). | about 3.3 m wide each | **−Z** | None |
| Warehouse back door (`PF_BackWarehouseDoor`) | (−22.54, 0.0, 36.85); same in v5 | 1.0 m wide | **+Z** (rear, inland) | None |

These match the values `interiors/DESIGN.md` already uses, so its INT_* empties need no move.
Cross-checks:
- PF_TavernDoor was at (−15.52, 26.35) and PF_TimesDoor at (15.376, 26.351).
- The Chandlery top-light glass measured at x −0.59..0.42, z 34.11.

## 1. Look match (summary; details in AESTHETIC_REFERENCE.md)
- **Sky and fog**: world volume off, so the sky is visible. Sky ramp with cumulus banks; compositor depth fog toward lavender-grey.
- **Line and texture**: bolder depth-faded ink, hatching and cross-hatching in the darks, paper grain. AgX High Contrast.
- **Palette**: saturation 0.5 → 0.72; mauve-brown timber and decks; dark slate water with pale ripple strokes.
- **Townsfolk**: brighter matte cloth, so they read as mid-tones rather than silhouettes.
- **Signs**: the mirrored CHANDLER and TIMES signs are fixed.
- **Important for Godot**: ink, hatching, grain and depth fog are **Blender compositor** effects. The GLBs carry only the materials (colours, roughness, the water's base colour; the ripple strokes are procedural in Blender and won't export).
  - To match in game, add a full-screen post shader: a depth/normal Sobel outline with a depth fade, a luminance-threshold hatch texture (`textures/gh_hatch_*`, `gh_crosshatch_*`) and grain (`gh_paper_grain_*`).
  - Also set Environment fog to colour (0.30, 0.31, 0.36), keeping the sky affected about 0.2 or less.
  - This is not done or verified.

## 2. Fixes
**(a) Period tavern awning.**
- The modern 3-bay canvas awning `PF_TavernPorch_0..3` (2,400 tris) is retired.
- It is replaced by `V6_TavernCanopy` (720 tris): a timber plank canopy on brackets, in the style of the Arcade_front reference. It sits over the unchanged door (table above). See `preview-v6-tavern.png`.

**(b) Sailor stair snag.** SailorStriped got stuck at the cliff-stair landings and the stair-top lip. New colliders, in the world GLB and the colliders GLB:
- `COL_V6_FlightRamp_0/1/2`: one smooth 37.7–37.9° ramp per flight, flush with each landing top.
  - Godot x −13.25..−6.75; z 42.56..46.4; y 0..12.04.
- `COL_V6_StairTopApron_S/E`: a 0.9 m wide, 0.5 m drop apron at the top lip, at x −7.96..−6.24, z 50.91..52.21, top y 13.16.
- Plus the visible `V6_StairTopSteps` (72 tris), so the apron isn't invisible.
- **godot-pier compatibility**: main.gd's runtime fixes (`_flatten_landings` replaces the `*CliffStair*` hulls with ramps; `_stair_top_apron`) still work.
  - The V6 bodies don't match those name patterns, so they are not removed.
  - They overlap the runtime ramps at almost the same slope, which is harmless. Watcher can keep both or drop the runtime versions.

Sim result (`tests/sailor_stairs_sim_v6.json`; v6 townsfolk GLBs, v6 colliders, 300 s, headless Godot/Jolt):

| | v5 | v6 |
|---|---|---|
| Stuck events | 35 | **0** for all NPCs |
| Climb assists | 26 (Sailor stuck at the lip from 174 s) | **0** |
| Falls | | 0 |
| Sailor distance walked | | 152.3 m |
| Sailor max height | | y 13.18 (reaches the top) |
| Min NPC–NPC distance | | 1.47 m |

v5 baseline: `tests/sailor_stairs_sim_v5base.json`.

**(c) Skirt and coat clipping** (`scripts/townsfolk_v6.py`).
- Skirt, coat and shawl hems were reshaped and pushed out; per-character fixes.
- Body-through-cloth metric over all clips: tube metric 592 → 159 (−73%), BVH metric 1062 → 443 (−58%).
- What remains is mostly WomanBonnet's hands through her shawl in some poses.

## 3. Seagulls: add-on to godot-pier's `scripts/gulls.gd`

### What gulls.gd does
- gulls.gd stays as it is and is not edited.
- Every 20–90 s it spawns a flock of 1–5 procedural gulls (`_flock_root` with `_flock` dicts) and flies them past the player.
- It is the source of the flight cries (Cornelius's sound work).
- **No gull is in any world GLB.** The old static `GullFlying` and `GullPerched` landmark birds are still in the blend but are excluded from every export (the exporter skips `Gull*`).

### The add-on, `GullManager` (`godot/gull_manager.gd`, class `GullManager`)
Copy `gulls/` and `gull_spots.json` to `res://gulls/`, and `godot/seagull_controller.gd` and `godot/gull_manager.gd` to `res://scripts/`. Then in main.gd, or as a node in main.tscn next to `Gulls`:
```gdscript
var m := GullManager.new()
m.gull_scene = load("res://gulls/seagull_v6.glb")
m.food_scene = load("res://gulls/gull_food_v6.glb")
m.spots_path = "res://gulls/gull_spots.json"
m.flock_source = ^"../Gulls"      # godot-pier's gulls.gd node in main.tscn
m.player_path = ^"../Player"
add_child(m)                      # as a sibling of Gulls
```

### How the takeover works
Every frame the add-on does the following. It only reads gulls.gd's existing members `is_flying()`, `_flock_root`, `_flock` and `_speed`.
1. While `Gulls.is_flying()`, each new `_flock_root` is one pass. Per pass there is a `takeover_chance` (0.55) that 1 to `max_takeover_per_pass` (2) birds peel off.
2. It only takes a bird that is within `takeover_radius` (45 m) of a free landing spot, and only while fewer than `max_landing_gulls` (4) taken-over gulls are alive.
3. To take a bird, it:
   - removes that bird's dict from `Gulls._flock`, so gulls.gd stops animating and crying from it (gulls.gd only iterates `_flock`);
   - hides the bird's procedural node (gulls.gd frees it with the flock root as usual);
   - spawns a `seagull_v6.glb` SeagullController at the same transform and velocity, scaled by `flock_scale_match` 0.81 × the bird's scale to match the span;
   - calls `take_over(xform, vel, scale)`.
4. The gull then glides in, lands on a rail post, deck, beach or sea-wall spot, looks around, hops, walks to food and pecks it, flees the player inside 3 m, takes off and flies away. It is freed off-screen.
5. The rest of the flock, the schedule, the distant cries and `_clear()` are untouched. With `take_lone_birds=true` a single-bird flock can be taken; gulls.gd then flies an empty root until its 150 m timeout, which is harmless.

### Cries
- Landed or taken-over gulls are silent, because gulls.gd cries only from birds still in `_flock`.
- If a pass's only bird is taken, that pass has no flight cry.
- For Cornelius, the add-on emits these signals: `GullManager.taken_over(gull)`, `gull_added(gull)` and `food_eaten(food_id, gull)`; and per gull `SeagullController.state_changed(gull, old, new)`, `fled(gull, dist)` and `food_eaten(gull, id)`.
- Good places for a cry: TAKEOFF, FLEE, the start of LAND, and squabbles at food.

### Other settings
- **Standalone mode**: if gulls.gd is absent or you want more birds, set `standalone_count` (for example 4–8). The manager then spawns its own birds on the sky ring. Both modes can run together.
- **Food**: one food scrap per food spot (8 spots: 4 on the pier deck at z −19..−44, 4 on the beach at x 29..45). An eaten scrap hides and respawns after 45–120 s. `place_food=false` turns food off.
- **Ground**: `use_ground_ray` snaps walking gulls to colliders on `ground_mask` (layer 1). Without it, gulls use the spot heights.
- **Behaviour numbers** live in `gull_spots.json → params` and the controller exports: flee 3 m, food notice 5 m, walk 0.45 m/s, fly 7.5–8.5 m/s, ground time 6–22 s.

### `gull_spots.json`
- Godot coordinates.
- **Landing spots**: 22 `rail_post` (tops about y 1.0), 18 `deck`, 9 `beach`, 7 `seawall`. Each has `pos`, `kind`, `walkable`, `surface` and `approach_dirs_deg`.
- **Food spots**: 8.
- **sky**: 12 spawn points, 6 fly-through paths and 5 circles.
- **checks**: ray-cast validation. No blocked approach segments.

### Clips (`seagull_v6.glb`)
- Forward is −Z and the feet are at the origin; the bird is 0.62 m long with a 1.6 m span.
- 13 bones: root, body, neck, head, tail, wing_in/mid/out.L/R, leg.L/R.

| Clip | Length | Loop |
|---|---|---|
| Flap | 0.5 s | loop |
| Glide | 2 s | loop |
| Land | 0.833 s | once |
| IdleLook | 4 s | loop |
| Hop | 0.667 s | loop |
| PeckEat | 1.5 s | loop |
| TakeOff | 0.75 s | once |

Sheets: `work/gull/gull_clips_sheet.jpg` and `gull_clips_sheet_front.jpg`.

## 4. Whale (`whale/whale_v6.glb`): Watcher places and times it
- Humpback, 14.4 m long, with 4.6 m pectoral fins and a 4.7 m fluke span.
- **The origin is at the water surface** (put the root at y −1.7). Forward is −Z.
- Bones: root, body, head, tail1–3, fluke, fin.L/R, spout. The root carries the travel (root motion), so chain clips from the end transform.

| Clip | Length | Start → end | Forward travel |
|---|---|---|---|
| `Surface` | 8 s | hidden → hidden | 14.5 m |
| `Blow` | 3.6 s | rises and blows → at the surface | 2.9 m |
| `FlukeDive` | 6 s | at the surface → hidden | 3.8 m |
| `Breach` | 7 s | hidden → hidden, rolls about 100° | 7 m |

Typical sequences: `Blow → FlukeDive`, `Surface`, or rarely `Breach` (listed in `whale_band.json → sequences`).
- **Spout**: crossed alpha cards on the `spout` bone, scaled to 0 outside Blow. Material `GH_V6Whale_Spout` (colour 0.86, alpha 0.6). In Godot, make it unshaded and alpha-blended with no shadow, or swap it for a GPUParticles3D attached to the `spout` bone.
- **`whale_band.json`**: water y −1.7.
  - Allowed segments: x −150..−52, −8..11 and 49..150, all at z −215..−170. The Fairway (−52..−8) and East (11..49) lane mouths are excluded.
  - Minimum clearance to any pier, berth or lane is 30.2 m. The band is 124–169 m beyond the pier end, so the whale reads as a fogged silhouette.
  - Headings are in `heading_deg`.
- **Optional `godot/whale_controller.gd`** (class WhaleController, suggestion only):
  - Picks a point and heading in the band and plays a sequence every 150–360 s, with `breach_chance` 0.15 and `first_delay` 40 s. `appear(seq)` forces one.
  - Signals: `appeared`, `clip_started`, `finished`.
  - `manual_fog_density` fades the whale when Environment fog isn't used. `max_visible_distance` 330 m.
  - Watcher may ignore it and drive the AnimationPlayer directly.
- The whale is **not** in any world GLB.

## Previews (960×540, EEVEE, 16 spp; all checked by eye)
| File | Shows |
|---|---|
| `preview-v6-street.png` | Quay street |
| `preview-v6-tavern.png` | Tavern canopy over the door |
| `preview-v6-townsfolk.png` | Chat group, readable mid-tones |
| `preview-v6-beach.png` | Beach |
| `preview-v6-water.png` | Water |
| `preview-v6-gulls-pier.png` | Rail-post gulls, a pecking gull, a hopping gull, food scraps |
| `preview-v6-gulls-flying.png` | 6 gulls over the quay |
| `preview-v6-whale.png` | Two whales blowing and fluking in the fog, from the pier end at a 110 mm lens |

The gull and whale shots use render-only staging blends (`scripts/stage_fauna_preview_v6.py` → `work/render/fauna_*.blend`). The world blend never contains fauna.

## Tests (headless Godot 4, TEMP project `work/godot_gull_test/`, not godot-pier; reports in `tests/`)
**`gull_report_standalone.json`** (900 s, 8 gulls):
- All 11 states and all 7 clips used.
- 85 landings, 36 food eaten, 14 flees (trigger distance ≤ 3.0 m). The player was never closer than 2.97 m to a grounded gull.
- 0 below water and 0 out of bounds. 5 air-collision frames (wing grazes).
- Ground error: deck 0.003 m, beach 0.056 m, sea wall 0.42 m (the collider sits below the visual coping).

**`gull_report_takeover.json`** (900 s, unmodified copy of gulls.gd with flocks every 8–25 s):
- 26 passes, 19 takeovers, 30 landings, 12 eaten, 6 flees.
- 0 air collisions; all states and clips used.

**`whale_report.json`** (3,600 s, seed 777, optional controller):
- 15 appearances, with gaps of 154–347 s.
- Clips used: Blow 14, FlukeDive 14, Surface 8, Breach 2.
- 0 samples outside the band. Minimum clearance 49.2 m; camera distance 156–216 m.

**Stairs:** see Fix (b).

**`work/verify_v6.json`** (`scripts/verify_v6.py`): triangle and collider counts, added/removed/moved objects, and **no fauna in any world GLB**.

## Known issues and not verified
- **The in-game look in Godot is not verified.** The ink, hatching, grain and fog are Blender-compositor only and need a post shader. The GLB materials alone will look flatter.
- **Townsfolk proportions** are still v5 (less elongated than the references). Some clipping remains (mostly WomanBonnet's hands and shawl).
- **Stairs**: player feel on the new stair ramps and apron was not tested by hand. Only the NPC sim was run.
- **Gulls and whale** were tested headless only and never seen in a running godot-pier.
- **Gull avoidance** grazes (5 frames in 900 s). Sea-wall landings float 0.26–0.42 m when `use_ground_ray` hits the low collider; the spot heights use the visual coping.
- **Gull close-ups**: folded wings are low-poly up close, and backlit flying gulls read dark.
- **Whale spout** needs a Godot material or particle treatment.
- **ZONES.md** bounds are approximate boxes (boathouse and coves are rough).

## Pipeline
1. `scripts/build_world_v6.py` (on the v5 blend: canopy, colliders, signs)
2. `scripts/look_v6.py` + `apply_look_v6.py` (look)
3. `scripts/run_townsfolk_v6.sh` → `townsfolk_v6.py` and `build_townsfolk_blend_v6.py`
4. `scripts/run_exports_v6.sh` → `export_v6.py`
5. `scripts/verify_v6.py`
6. `scripts/build_gull_v6.py`, `make_gull_spots_v6.py`
7. `scripts/build_whale_v6.py`, `make_whale_band_v6.py`
8. `scripts/render_preview_v6.py`, `stage_fauna_preview_v6.py`, `make_compare_v6.py`
9. `scripts/probe_fronts_v6.py` / `probe_doors_v6.py` (door table)

Blender and Godot jobs ran one at a time (`nice -n 15`, `-t 2`). No emissives or lights were added.

## Credits
As v5 (CMU mocap, MPFB/MakeHuman CC0, Kenney Starter Kit step-up helper, Bfont). The gull, food, whale, canopy and textures were made in Blender and Python for this project.
