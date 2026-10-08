# GAPS - what the Watcher Bot's Godot game has, what was missing, what v4 fills

Read-only survey on 1 Oct 2026 of `../godot-pier/` (NOTES.md, `scenes/main.tscn`, `scripts/main.gd`, `npc_config.cfg`,
`tools/blender/build_town.py`, `tools/blender/build_revenant.py`, docs/), plus `../3d-mpfb/`, `../rig-walk/`, `../pier-pirate/`.
Nothing in `godot-pier/` was modified.

## What Watcher already has (don't duplicate)
| Area | State in godot-pier |
|---|---|
| Engine | Godot 4.7.2, GL Compatibility renderer, metres; Blender (x, y, z) -> Godot (x, z, -y) |
| World import | `main.tscn` instances `assets/harbour/harbour-set.glb` (v2 pier) and `assets/town/town.glb` at identity transforms |
| Town | `tools/blender/build_town.py` turns `../world-expansion/harbour-world-v3-expansion.glb` into `town.glb`: 24 m cells; colliding chunks get a **`-col`** suffix (trimesh StaticBodies, 31 of them) by name regex (GROUND / COBBLE / WALLS / NOCOL); writes `town_lamps.json` |
| Pier collision | `main.gd` builds box colliders for the **pier deck, both rails and the far end**, plus 0.9x AABB boxes for every `GH_PF_*` prop and the telephone booth, and two gap blockers at z = 16 |
| Lights | 5 town lamps lit from `town_lamps.json`; the amber lantern |
| Characters | the Watcher (`watcher-game.glb`, `Watcher_WalkCycle_InPlace` + `Watcher_Idle`) and the player revenant (`revenant.glb`, MPFB 53-bone `game_engine` rig + CMU 91_14 walk, clips `Revenant_Walk` / `Revenant_Float`, exported with NLA tracks) |
| Player | CharacterBody3D (`player.gd`): `movement_speed` 2.6 (main.gd can override, default arg 3.2), `floor_max_angle` 50 deg; respawn when y < -3 (main.gd) |
| NPC config | `npc_config.cfg` = LLM / voice settings for the Watcher only (no wandering-NPC format) |
| Other folders | `3d-mpfb/` (Watcher MPFB build), `rig-walk/` (retarget pipeline + CMU BVHs, `char_anim.blend` with `Watcher_Walk`), `pier-pirate/` (video + stills only, no rig) |

## Gaps found (fillable outside godot-pier with assets)
1. **Town colliders are per-cell trimeshes** of the visual mesh (snag on props, uneven quay); no simple convex colliders.
2. **Cliff stairs not walk-tested**; in v3 the top landing also stops ~1 m below the cliff-top ground (an unclimbable lip).
3. **No background people at all**; no wandering-NPC models, no walk loops for extras, **no paths / waypoints**.
4. **Modern shell fronts** on the four town-row buildings (big ground-floor window bands) - listed as a planned look fix.
5. **Dashed ink lines on the flagstone / sett paving** (each tile's edges ink at street level).
6. A beach set-piece telephone booth (asked for in this task; not in the game).
7. Reserved character spots exist but nothing marks routes that avoid them.

## What v4 fills (all files in this folder)
| Gap | v4 deliverable | Plugs in how |
|---|---|---|
| 1, 2 | `harbour-world-v4-colliders.glb` (144 nodes, 5,216 tris) and the same nodes inside `harbour-world-v4.glb` | Godot import suffixes **`-colonly`** (1 trimesh: the simplified land) and **`-convcolonly`** (143 convex boxes / ramps). Same origin as harbour-set.glb / town.glb -> instance at identity. **No pier-deck collider** (main.gd has it). Stair flights are 37.5 deg ramps (< the player's 50 deg floor_max_angle) ending flush with the landings; a new ramp + 4 treads fixes the top-landing lip |
| 3 | `townsfolk/*.glb` (8 extras, 16.5k tris each, same 53-bone rig + bone names as revenant.glb, clips `<Name>_Walk` 32 f loop + `<Name>_Idle` 97 f) + `townsfolk/waypoints.json` (7 routes in Godot coords, pauses, speeds, suggested assignment) | see NOTES.md "Godot: townsfolk + waypoints" |
| 4, 5 | 23 `V4F_*` front objects (small-pane sashes, stone lintels/sills, shutters, boarded windows, plank doors, cargo doors, hoist beam, chandlery shopfront, side walls) + `EXP_QuayFlagStreet` / `EXP_PlazaSettSurface` (one continuous surface each, joints painted in vertex colour, so no tile-edge ink dashes) | in `harbour-world-v4.glb`, and in `harbour-world-v4-expansion.glb` for `build_town.py` (the paving names still match its COBBLE regex) |
| 6 | `V4_BeachBooth` (37 objects, 8,821 tris) at (39.7, -25.3) Blender = Godot (39.7, -0.98, 25.3) + `COL_BeachBooth-convcolonly` | in the world / expansion GLBs |
| 7 | routes were planned with A* on the collider walk map with a cost penalty inside the 8 reserved spots; **no pause point lies in a reserved spot** | `passes_reserved` per route in waypoints.json |

## Left for the Watcher Bot (needs godot-pier edits, not done here)
- Instance the townsfolk and drive them from `waypoints.json` (code sketch in NOTES.md). Set the walk clip to loop.
- Either swap `town.glb`'s trimesh `-col` chunks for `harbour-world-v4-colliders.glb`, or re-run `build_town.py` on `harbour-world-v4-expansion.glb` and add the colliders GLB next to it.
- Walk-test the cliff stairs and the stair-top ramp with the real player controller (UNVERIFIED in game).
