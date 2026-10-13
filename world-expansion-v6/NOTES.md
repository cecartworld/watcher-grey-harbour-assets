# Grey Harbour: world expansion v6 / v6.1 (look match, fixes, gulls, whale; v6.1 Watcher fixes, Arcade, pier shack, PSY-CORP)

The baseline is v5 (`../world-expansion-v5-townsfolk/`), which is untouched. **godot-pier was not edited.** Everything below still has to be integrated by Watcher.
Coordinates are **Godot** (x east, y up, −Z out to sea) unless marked otherwise. Blender (x, y, z) → Godot (x, z, −y).
The style analysis is in `AESTHETIC_REFERENCE.md` and the music zones are in `ZONES.md`.

## v6.1: Watcher's fixes and CEC's additions (2 Oct 2026 PT)

v6.1 updates the same v6 files in place. The pre-v6.1 state is backed up in `work/src_v6/` (blend, GLBs, `bureau/`, gull scripts, `gull_spots.json`) and in `work/piers_berths_pre61.json`, `work/routes_v6_pre61.json`, `work/NOTES_pre61.md` and `work/verify_v6_pre61.json`. **godot-pier was not edited.** The test reports are in `tests/*_v61.json`.

### Re-exported files and counts (`tests/verify_v61.json`, v5 → v6.1)
| File | v5 | v6.1 | Notes |
|---|---|---|---|
| World (visible tris) | 448,882 | 454,772 | Arcade front, pier shack. Telephone pole 2, gulls and TavernPorch removed. 620 objects. |
| Colliders | 161 bodies / 5,596 tris | **173 / 5,748** | +7 pier shack, +1 W stair apron (plus the v6 aprons); `COL_TelephonePole_2` removed |
| Expansion | 274,707 | 281,501 | |
| Bureau GLB | 28 nodes (14 COL) | **14 nodes, 0 COL** | Fix 5 |
| Fauna in any world GLB | none | **none** | |
No v5 object moved, apart from the re-lettered Arcade sign texts and the `RopeRail` split for the shack.

### The 8 Watcher fixes
| # | Fix | What changed | How it was verified |
|---|---|---|---|
| 1 | **Stair-top lip** (`COL_StairTopLip` top 13.163) | North face: already covered by the v4 `COL_StairTopRamp` (2.4 cm step at the face). S/E faces: covered by the v6 aprons. **West face** had exposed 0.035–0.18 m risers, so I added `COL_V61_StairTopApron_W-convcolonly` (16 tris, Blender x −8.86..−7.96, y −53.11..−50.91, corner profile matching the S apron). | Probe `work/probe61d.py`, no exposed face left. In the Godot townsfolk sim (below) SailorStriped climbs to y 13.18 with **0 stuck events**. The player capsule was not walked on it. |
| 2 | **Crab clip loop hitch** | All 5 crab GLBs were re-baked: keys start at t = 0 and there is **no duplicate closing key**. In v5 the keys ran from 1/24 to (n+1)/24. `bureau/bureau_of_sand.json` clips now have `frames`, `keys`, `seconds`, `last_key_s` and `clip_note_v61`. | Godot headless (`tests/crab_clips_v61.json`): every clip has first key 0.0, 0 tracks with a duplicate closing key, and the last→first seam is within each clip's normal key step (Type is the exception at 0.30 rad vs a 0.24 rad max step, a fast clip). Godot imports `length = last_key_s`, so **set `Animation.length = seconds` (= last key + 1/24) with loop wrap on**, and drop godot-pier's `length -= 1/24`. |
| 3 | **Crab lunch lanes** | Lunch re-planned (`LUNCH_T` 56 s, `bureau/crab_lunch_route.json`). Nipper: far seat, south arc, leaves 3.0 s, arrives 17.01 s, leaves lunch 38 s, home 52.01 s. Pinchley: near seat, inner lane, leaves 7.0 s, arrives 18.29 s, leaves 30 s, home 41.29 s. Single file through the door (out N, P; back P, N). Start both together, delay 0. | `scripts/lunch_clearance_v61.py` on full 24 fps timelines: crab–crab min **0.235 m** (seated pair) for any Pinchley delay 0–3.5 s, 0 lane-order swaps. Walking crab to Carapace min 0.182 m (Nipper) / 0.206 m (Pinchley). `lunch_clearance_v61b.py`: lunch spot 3.34 m from routes and 7.08 m from meeting spots; paths ≥ 2.81 m from routes. Results are in `crab_lunch_route.json → clearance_v61`. |
| 4 | **Townsfolk clipping regression** | The v6 cloth changes had raised the stretch spikes. Garments were re-fitted: the Girl's apron rides the skirt; WomanBonnet's hem and shawl; GentlemanTopHat's coat tails cut and arm offset. | Worst-spike edges, v5 → v6 → v6.1 (`work/logs/tf61_*.log`): BoyCap coat 154 → 284 → **150**; DockWorker waistcoat 10 → 333 → **11**; FishermanKnit coat 183 → 256 → **186**; FishermanOilskin coat 123 → 253 → **119**; Gentleman coat 180 → 266 → **180**; Girl bodice 136 → 398 → **139**; Sailor jersey 147 → 263 → **150**; WomanBonnet bodice 108 → 412 → **112**. Still worse: **WomanBonnet shawl 107 → 146 → 158**, and the Girl's hands still sink into the apron/skirt in Idle/Talk. |
| 5 | **Duplicate Bureau colliders** | `bureau/bureau_of_sand.glb` now has no colliders (28 → 14 nodes). The 14 `GH_COL_V5_Bureau_*` plus `GH_COL_BureauOfSandKiosk` stay in the world colliders GLB only. | verify_v61 (bureau collider tris 344 → 0) |
| 6 | **Telephone pole 2** | `COL_TelephonePole_2` deleted and `PF_TelephonePole_2` retired (godot-pier already drops the mesh and builds its own period line). Booths untouched. | verify_v61 (removed from world, colliders and expansion) |
| 7 | **Berths overlapping the Market pier / lane** | `BERTH_Main_E2` (4, 3) 10×4 → **(3.65, −1.0) 6×3.2**; `BERTH_SlotE1_W` (11.5, 3) 12×4 → **(11.95, −0.95) 6×3.3**; `LANE_East` inner end moved off the Market pier deck: points (30, −140), (28, −40), (22, −16), (8.4, −11), width 8 → 6. Blend empties moved too. | `scripts/berths_v61.py` → `piers_berths.json` v6.1 with `market_pier` (godot-pier `market_pier.gd`, x 1.39–13.7, z 2.7–9.3) and `clearance_check_v61`: **no overlaps**. E2 is 0.7 m from the Market pier, 0.7 m from PF_Buoy and 0.66 m from the main pier; SlotE1_W is 0.65 m from the Market pier; LANE_East is 10.88 m from it. |
| 8 | **Thorne / Tobias never meet** | Mr Thorne's lane now ends at his east_quay meet point (the 4.2 m stub removed), with pauses 14 / 8 / 11.5 s, so his nominal cycle is 147.4 s, the same as Tobias Wren's. | `pair_sim_v61`: a meeting every 167 s, 0 timeouts in 1800 s (was 9). **Godot headless sim, 600 s** (`tests/townsfolk_sim_v61.json`, v6.1 colliders): east_quay meets at 7.6, 175.9, 344.3 and 512.6 s (**every 168.3 s**), 21 chats, **0 timeouts, 0 stuck, 0 falls**, min NPC–NPC 1.47 m. `routes_v6.json → kinematic_check` now holds these Godot numbers; the stale python schedule is kept as `python_2d_v5`. |

### Grey Harbour Arcade front (the quay building, ex-"TAVERN")
`scripts/build_world_v61.py`, collection `V61_Arcade`. Preview: `preview-v61-arcade.png`.
- Hanging sign: `EXP_SignText_Tavern` and `_b` keep their node names but now read **GREY / HARBOUR / ARCADE** (Crimson Text Bold).
- `V61_ArcadeMarquee` is a red board above the canopy (x −17.05..−10.35, y 3.07..3.63), with `_Text` reading "GREY HARBOUR ARCADE".
- `V61_SalvoltarBoard` is a purple board east of the door (x −14.40..−13.20, y 0.98..2.02), with `_Text` "SALVOLTAR / FORTUNES" and a painted crystal ball.
- `V61_ArcadeBulbs_Glow`: 106 bulbs (2,120 tris, material `GH_LanternGlow`) on the marquee border, the canopy fascia and the fortune-board arch. No lights.

| Door | Old (v6) | New (v6.1) |
|---|---|---|
| Arcade (quay building) | (−15.5, 0, 26.4), faces −Z | **(−15.5, 0, 26.4), faces −Z (unchanged)** |
| Grey Harbour Tavern (plaza, ex-Chandlery) | (0, 0, 34.1), faces −Z | measured leaf x −0.64..0.51, centre **x −0.065**, front face z ≈ 34.1, faces −Z (see `interiors/glb/INT_TAVERN.json`) |
The plaza building is the **only** Grey Harbour Tavern. The quay building is the Grey Harbour Arcade, and there is no W1 pier pavilion. INT_ARCADE (later, after the Times) goes in the quay shell, about 9 × 8 m: a checker aisle from the quay door to Salvoltar's alcove on the back (landward) wall, with door empties at the quay door. **Salvoltar is a placeholder**: a Dalí-like look (long upturned waxed moustache, wide intense eyes, slicked dark hair) on a Zoltar-style automaton with a purple glowing ball.

### Pier shack: gangway and door (CEC)
`scripts/build_pier_shack_v61.py`, collection `V61_PierShack`, log `work/pier_shack_v61.json`. The shack is `PF_Storehouse`, on stilts west of the main pier.
- **Gangway** `V61_PierShack_Gangway` (180 tris): PierWood planks with the top at deck level (−0.005, no gap), from the deck edge x −1.39 to the shack wall. It spans Godot z −26.88..−24.62, with bearers and an edge joist.
- **Posts** `V61_PierShack_Posts` (144 tris): rope posts S0 (−1.415, z −24.62), S1 (−2.22, −24.62), S2 (−2.22, −25.20) and N1 (−2.29, −26.95), plus 3 piles. All reach the seabed (y −2.43..−2.52). Rope: the pier `RopeRail` is split at z −24..−27 (11 points removed), and `V61_PierShack_Rope` carries the side ropes.
- **Door** `V61_PierShack_Door` (408 tris): ledged-and-braced oxblood door, 0.86 × 1.86 m, with frame, sill, strap hinges, iron ring handle and thumb latch. A timber step (top 0.17) and a lean-to hood on brackets.
- **Colliders:** `COL_V61_PierShack_Deck`, `_Step` (wedge), `_RailEdgeS`, `_RailS`, `_RailW`, `_RailN`, `_Body`.
- **Empty `DOOR_PierShack`:** Godot **(−2.201, 0.34, −26.059)**, yaw −79.22° (faces out of the door, toward the gangway). Stand spot (−1.71, 0.17, −26.153).
- **Walker test** (Godot headless, capsule r 0.3 / h 1.75, 1.4 m/s, final colliders GLB; `tests/shack_walker_v61.json`): **6/6 pass**. Pier → door reached (0.056 m); pushing into the door stops on the step (x −1.923, y 0.18); off the south-west, the south and the north rail are all blocked; door → pier reached.
- **Clearance:** 3.67 m to the nearest berth (E3) and 11.4 m to the nearest lane.
- **Previews:** `preview-v6-pier-shack.png` (the gulls-pier camera; the gangway is mostly behind the rope posts from there) and `preview-v6-pier-shack-close.png`.
- ⚠ **godot-pier already builds a runtime `PierShed`** (`scripts/pier_shed.gd`, created in `main.gd`): a landing, a door, a lantern OmniLight and a rope cut in the same gap. **Remove or disable PierShed when you load v6.1**, or the two will overlap. The west-rail colliders in `main.gd` already leave the gap at z −27..−24, which matches.

### Polyfork dock and shore props
`scripts/build_polyfork_props.py`. Instance `polyfork/harbour-polyfork-props.glb` at the world origin (10,737 tris, 23 props). It is not merged into `harbour-world-v6.glb`. Gulls, the whale, the bureau crabs and the eight townsfolk are already in the world, so this pass only adds what was missing: dock gear and a few shore creatures.

Colours are shifted off Polyfork's reef palette toward mauve-brown wood and slate. The harbour fish is the free Royal Gramma mesh, scaled to about half a metre and retinted silver-grey. The marker buoy keeps a muted red so it still reads on the water.

Placement (Godot metres; water y −1.7, deck y 0, sand y −1.55):
- Pier cargo on the landward deck edges, z about 10–14, outside the centre walk (|x| > 0.5) and inside the plank edge (|x| < 1.32): barrel with a hooded lantern on the lid, crate, sack, bucket, mooring post, dock lantern.
- Buoy in the water east of the pier, base y −2.45, float about 1.1 m above the surface. Fish just under the surface beside it.
- East beach, clear of the Groten coin (20.5, 18.4), the fortune slip (28, 16.5) and the flyer spots: anchor, drying net, nav beacon, shells, starfish, seaweed, driftwood, beach grass, cattails, a bottle, a wheelbarrow, a firewood stack, a coastal boulder, and a water trough.

Nothing new sits on the shack gangway (Godot z −26.88..−24.62). `polyfork/harbour-polyfork-props.json` has every AABB. Godot headless import: `godot_polyfork_check/` → `polyfork/harbour-polyfork-godot.json`.

Polyfork free assets (https://polyfork.dev): commercial use, no attribution, do not resell the raw meshes. Sources are in `polyfork/src/`. No free pelican, seal, octopus, lighthouse, rowboat or sailor was available, and paid animals were not downloaded. Previews: `polyfork/preview-polyfork-deck.png`, `polyfork/preview-polyfork-shore.png`.

### PSY-CORP rig (`psycorp/`)
`psycorp_rig_v6.glb` + `.json` + `.blend` (`scripts/build_psycorp_v61.py`, `psycorp_place_v61.py`). Helper: `godot/psycorp_rig.gd`. Preview: `preview-v6-psycorp.png`, taken from the beach at Godot (46, 1.75, 24).
- **2,850 tris, 5 draw calls.** `PSYCORP_Rig` (2,414, vertex colour) has 4 legs with bracing, a deck, an accommodation block, a helideck, a derrick, a crane, a flare boom, tanks and a boat landing. `PSYCORP_Rig_Glow` (436) has 4 emissive surfaces: 21 lit windows, the **PSY-CORP** letters, the flare and the derrick beacon. No lights.
- **Godot placement: position (2.0, −1.7, −236.0), yaw 0 (the sign faces the shore, +Z), scale 1.** Footprint x −7.14..11.05, z −259.5..−220.8; height 40 m above the water.
- **Why there:** straight out from the Arcade (x ≈ −14) is the LANE_Fairway approach corridor (x −52..−8), with the whale band (z −215..−170) in front of it. So the rig stands **beyond the band**, in the clear water between the Fairway and LANE_East corridors, 16 m east of the Arcade line. That reads better than putting it inside the band, where the only gaps are the lane corridors. Clearances: whale band 5.8 m, corridors 0.86 / 0.95 m, nearest lane 77 m, nearest berth 171 m.
- **Godot needs:** `vertex_color_use_as_albedo = true` (Godot does not set it on import; checked headless). At ~250 m the Environment fog hides it completely, so take it out of the fog and fade it by distance like the whale (`manual_fog_density` ≈ 0.0045; the whale's 0.0062 leaves ~20 %). `godot/psycorp_rig.gd` does all of this; it was checked headless (imported AABB = the footprint).

### Whale re-render
`preview-v6-whale.png` was re-rendered (the old one is in `work/src_v6/`). Staging script: `scripts/stage_whale_v61.py` → `work/render/fauna_whale61.blend`. The spout is now 5 soft volume puffs at the `spout` bone (the old card is hidden), above the blowhole of the surfacing whale, with the second whale fluking at left. Render-only: the whale GLB is unchanged. In Godot use particles or billboards from the `spout` bone (main.gd already has a puff).

### Gull spots and signals
- `gull_spots.json` v6.1: the 7 sea-wall spots now sit on the centre of the highest flat stone top (0.30 × 0.20 m, within 2.5 cm), with `snap_ground: false` and `surface_ref`. New y values: 0.745, 0.789, 0.769, 0.796, 0.785, 0.772, 0.859 (they were 0.33–0.77, on block edges). Other spots and food are unchanged.
- New signals:
  - `seagull_controller.gd`: `landed(gull, spot_id, spot_kind)`, emitted on LAND → IDLE_LOOK.
  - `gull_manager.gd` relays `gull_landed(gull, spot_id, spot_kind)`, `gull_ate(gull, food_id)`, `gull_fled(gull, player_distance)` and `gull_state_changed(gull, old_state, new_state)`, alongside the existing `food_eaten`, `gull_added` and `taken_over`.
  - Gulls are named `Gull<i>` (standalone) or `Lander<i>` (takeover) under the GullManager node.
- Godot headless, 600 s (`tests/gull_report_v61.json`): ground error **sea wall 0.000 m**, deck 0.003, beach 0.056. `gull_landed` fired 57 times (beach 16, deck 20, rail 16, sea wall 5), equal to `landed_total`. `gull_ate` 24 = `food_eaten` 24; `gull_fled` 8. 4 air-contact frames, none on new objects.

### Interiors
- **INT_TAVERN v2** (`../interiors/glb/INT_TAVERN.json`): re-done in the v6 ink look with a muted palette and bake. Previews use the v6 compositor; the before/after sheet is `../interiors/glb/compare/INT_TAVERN_before_after.jpg`. Geometry is unchanged: 12,758 tris, 21 draw calls, 21 colliders, 26 empties, walker 13/13.
- **INT_TIMES v1** (`../interiors/glb/INT_TIMES.json`): 11,548 tris, 17 draw calls, 29 colliders, 29 empties, walker 20/20. The door is at the measured x 15.18 (see the Times row below).
- INT_ARCADE is not started.
- More detail is in `../interiors/NOTES.md`.

### Townsfolk v6.2 (clipping fix, `scripts/townsfolk_v62.py`)
v6.1 GLBs, blends and JSON are backed up in `work/tf61_backup/`. Close-ups are `work/tf62/GP_compare.png` and `WB_compare.png`.
- **GirlPinafore**: the upper arms are rotated 15 degrees about the bone's twist axis (left -15, right +15), in Idle and Talk only; Walk is unchanged.
  - Hands inside the Skirt/Apron went from 108k/98k (Idle) and 51k/54k (Talk) probe hits to **0**. The hands now sit clasped in front of the apron.
  - Side effects: the arms look a little stiff from the side, and bodice spike edges went from 139 to 154.
- **WomanBonnet**: the shawl now rides the bodice (gap 1.6 cm), it is open at the front where the hands clasp (213 faces removed), and 971 hidden bodice faces were removed. Tris went from 15,707 to 14,523.
  - Hands in the shawl: Walk 4,530 -> 630, Idle 17,364 -> 3,029, Talk 10,652 -> 894. Max depth went from 3.9 cm to 2.0-2.7 cm.
  - Not fixed: Bodice>Shawl pokes are still about 6k-33k (mostly sleeves coming out from under the shawl). The open front has a ragged edge, and the shawl still has 158 spike edges.
- Neither model was re-run in the Godot townsfolk sim.

### Still not verified in v6.1
- Nothing was checked in a running godot-pier. The PierShed duplication has to be handled by Watcher.
- The player capsule was not walked on the stair-top W apron (only the NPC sim was run).
- The WomanBonnet shawl spikes and the Girl's hands in Idle/Talk.
- `harbour-townsfolk-v6.blend` was not rebuilt (the GLBs are newer).
- The Arcade marquee text is a little low in contrast.

## Files
| Path | What |
|---|---|
| `harbour-world-v6.glb` | Full town and harbour: v6 look materials, tavern canopy, sign fixes, stair colliders. **No fauna.** |
| `harbour-world-v6-colliders.glb` | Colliders only (v6.1: 173 bodies, `-convcolonly` suffix) |
| `harbour-world-v6-expansion.glb` | Expansion-only meshes (for use on top of the v4 world) |
| `pier_kit_v6.glb` | Pier kit (geometry unchanged; v6 materials) |
| `bureau/` | Bureau of Sand. `bureau_of_sand.glb` was re-exported with v6 materials (geometry unchanged). `bureau_of_sand.json`, `crab_lunch_route.json` and `crabs/` are v5 copies, unchanged. |
| `townsfolk/*.glb` | The 8 townsfolk with the v6 clipping fix and brighter matte cloth. Same rigs, clips and names as v5. |
| `routes_v6.json`, `personalities.json`, `PERSONALITIES.md` | Townsfolk data (routes are v5 routes; personalities unchanged) |
| `piers_berths.json` | Berths and lanes (v6.1: E2 / SlotE1_W / LANE_East moved, `market_pier`, `clearance_check_v61`) |
| `gulls/seagull_v6.glb` | Animated herring gull: clips **Flap, Glide, Land, IdleLook, Hop, PeckEat, TakeOff**; 404 tris |
| `gulls/gull_food_v6.glb` | Food scraps: `Food_FishBit`, `Food_FishHead`, `Food_BreadCrust`, `Food_BreadCrustSmall`; 88 tris |
| `gull_spots.json` | 56 landing spots, 8 food spots, sky spawn points, fly-through paths, circles and behaviour params |
| `whale/whale_v6.glb` | Humpback whale, 14.4 m: clips **Surface, Blow, FlukeDive, Breach**; 496 tris |
| `polyfork/harbour-polyfork-props.glb` | Free Polyfork dock and shore props, retinted and placed. Instance at the world origin. Not merged into the world GLB. 10,737 tris |
| `whale_band.json` | Where a whale may appear (far out, clear of piers, berths and lanes), plus suggested sequences |
| `godot/seagull_controller.gd`, `godot/gull_manager.gd` | The landing-gull **add-on** to godot-pier's `scripts/gulls.gd` |
| `godot/whale_controller.gd` | **Optional, a suggestion only.** Watcher places and times the whale. |
| `godot/npc_controller.gd`, `townsfolk_manager.gd`, `townsfolk_example.tscn` | v5 copies, unchanged |
| `harbour-world-v6.blend`, `harbour-townsfolk-v6.blend` | Source blends (the look is applied) |
| `preview-v6-*.png` | 960×540 EEVEE previews (see below) |
| `psycorp/` | v6.1 PSY-CORP rig GLB + json + blend (`godot/psycorp_rig.gd`) |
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
| **Grey Harbour Times** (`V4F_GreyHarbourTimes_Front`) | (15.4, 0.0, 26.4) per PF_TimesDoor; same in v5. **Visible exported door measured at x 14.66..15.70, centre 15.18** (see note below) | 1.04 × 2.15 m (leaf) | **−Z** | Sign text un-mirrored only |
| Plaza **"Grey Harbour Tavern"** (ex-Chandlery, `V4F_Chandlery_Front`) | (0.0, 0.0, 34.1); same in v5. Door x −0.58..0.58 | 1.15 × 2.35 m | **−Z** (onto the plaza) | Sign text un-mirrored only |
| **Warehouse No. 3** (`V4F_WarehouseNo3_Front`, mesh spans x −34.3..−21.05, z 24.67..26.86) | Wall plane z ≈ 26.9. Double cargo doors about 3.3 m wide, centred x ≈ −30.6 and −24.4 (y 0). | about 3.3 m wide each | **−Z** | None |
| Warehouse back door (`PF_BackWarehouseDoor`) | (−22.54, 0.0, 36.85); same in v5 | 1.0 m wide | **+Z** (rear, inland) | None |

These match the values `interiors/DESIGN.md` already uses, so its INT_* empties need no move.
Cross-checks:
- PF_TavernDoor was at (−15.52, 26.35) and PF_TimesDoor at (15.376, 26.351).
- **Times door offset (found 2026-10-02):** `PF_TimesDoor` (x 14.898..15.904) is hidden and not exported. A ray probe of the exported `V4F_GreyHarbourTimes_Front` puts the visible plank door at x 14.66..15.70 (centre 15.18, step top y 0.13, glazed top panel y 1.71..2.14, face z 26.42..26.47), which is **0.22 m west** of 15.4. INT_TIMES uses 15.18. A game door trigger placed at 15.4 still overlaps the visible door, but it is off-centre.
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
| `preview-v6-whale.png` | **v6.1 re-render:** surfacing whale with a soft volume spout plume, second whale fluking (70 mm) |
| `preview-v61-arcade.png` | v6.1 Grey Harbour Arcade front: hanging sign, marquee, SALVOLTAR FORTUNES board, bulbs |
| `preview-v6-pier-shack.png` | v6.1 the gulls-pier camera with the shack gangway and door |
| `preview-v6-pier-shack-close.png` | v6.1 close-up of the gangway, rope posts, step and door |
| `preview-v6-psycorp.png` | v6.1 the PSY-CORP rig on the horizon, from the beach (staged render-only, `work/render/psycorp61.blend`) |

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
- **Gull avoidance** grazes (5 frames in 900 s; 4 in 600 s in v6.1). The v6 sea-wall float is fixed in v6.1 (spots on the stone tops, `snap_ground: false`).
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

## v6.2 fixes (2 Oct 2026)
- **PSY-CORP fade** (`godot/psycorp_fade.gdshader` + `godot/psycorp_rig.gd` v6.2; old script `work/psy62/psycorp_rig_v61.gd`): the rig body now fades *to the fog colour* (Environment `fog_light_color` x energy, or the exported `fog_color`) instead of to black. Headless Godot test from the beach (fade 0.695): twilight rig mean sRGB 0.053 (v6.1, near black) -> 0.44-0.52 (v6.2) against a 0.61-0.71 sky; noon 0.26 -> 0.67-0.71 against 0.86. Sheet `compare/psycorp_fade_v62.jpg`. Copy **both** files into `godot-pier/scripts/` (the script preloads the shader from its own folder). Glow surfaces stay StandardMaterial3D.
- **Nipper scale baked** (`scripts/nipper_scale_v62.py`): `bureau/crabs/BureauCrab_Nipper.glb` now has the 0.85 scale in the mesh and bone keys (LunchBreak root keys stay in world metres), clip lengths unchanged, stray Cube removed. `bureau_of_sand.json`: Nipper `scale` 1.0, `scale_baked` 0.85, so the runtime unscale skips itself. Test: min gap to Pinchley 0.235 m, seat error 0.0 (v6.1 without the unscale: 0.158 m / 0.196 m).
- **Sky fog fixed** (`scripts/sky_fog_fix_v62.py`, `look_v6.py` line uncommented): Render Layers Depth -> `Math.010` (> 350) linked, so GH_SkyFog 0.2 now applies to the sky (it took the full 0.9 before), matching the game's `fog_sky_affect` 0.2. Street re-render: only sky pixels changed (23 %), top-quarter mean 0.62 -> 0.76. Sheet `compare/skyfog_v62_before_after.jpg`; old preview `work/skyfog62/preview-v6-street_v61.png`; blend backup `work/skyfog62/harbour-world-v6_before_skyfog.blend`.
- **Arcade interior**: see `../interiors/NOTES.md` (INT_ARCADE v1). Door trigger x -15.215 (not -15.5).
