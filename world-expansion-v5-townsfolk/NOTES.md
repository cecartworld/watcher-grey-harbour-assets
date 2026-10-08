# Grey Harbour - world expansion v5 (townsfolk + pier fix + THE BUREAU OF SAND)

Built from `../world-expansion-v4/harbour-world-v4.blend` (read-only; v2/v3/v4 untouched). Blender 4.5, Godot 4.7, free tools only.
Coordinates: Blender (x, y, z) -> Godot (x, z, -y). Godot units are metres.

## Files
| File | What |
|---|---|
| `harbour-world-v5.blend` | full world: v4 + pier fix + beach fixes + Bureau of Sand + crabs + PIER_SLOT/BERTH empties |
| `harbour-world-v5.glb` | full world incl. colliders (`GH_` prefixed nodes, `GH_COL_*-convcolonly`) + empties |
| `harbour-world-v5-colliders.glb` | colliders only (154 nodes) |
| `harbour-world-v5-expansion.glb` | v5 additions only (pier fix, berms, bureau, their colliders, empties) |
| `pier_kit_v5.glb` | modular pier kit: KIT_DeckSection_3m, KIT_PostBent, KIT_PostBent_Retrofit, KIT_EndCap, KIT_WallJoint, KIT_Steps |
| `piers_berths.json` | PIER_SLOT_* / BERTH_* / lanes in Godot coords + kit info + clearance checks |
| `bureau/bureau_of_sand.glb` | castle in castle-local space, exact BUREAU_* / COL_* names |
| `bureau/bureau_of_sand.json` | position, peek nodes, doorway, lunch break, crab placements (Godot coords), tris |
| `bureau/crab_lunch_route.json` | crab lunch break: waypoints (local + Godot), 4 Hz pose samples, schedule, lunch spot, clearances |
| `bureau/crabs/BureauCrab_*.glb` | 5 Bureau-crabs, townsfolk-style (rig + clips Idle/Type/Shuffle/Phone/Walk/Eat; Nipper + Pinchley also LunchBreak) |
| `harbour-townsfolk-v5.blend` | v5 world + 8 townsfolk on PATH_ curves, chat & group preview cams |
| `townsfolk/<Name>.glb`, `routes_v5.json`, `personalities.json`, `PERSONALITIES.md` | townsfolk deliverables |
| `godot/npc_controller.gd`, `godot/townsfolk_manager.gd`, `godot/townsfolk_example.tscn` | runtime |
| `preview-v5-*.png` | 960x540 EEVEE previews |
| `scripts/` | all build/export/verify/render scripts (see pipeline) |

## Pier fix (CEC's water-view screenshot)
Diagnosis: the "floating boardwalk" is the v2 main pier's landward run (PierDeck x +-1.39, y -16..46) seen side-on from PreviewCam_Water.
In v4 the sea-wall gap (x -2.16..2.13, y -17.55..-15.97) had nothing below quay level (the PF_PierJointFlag pieces were retired in v4),
so the deck seemed to stop short of the wall and hover; no seabed exists under the pier (water plane at z -1.7).
Deck top 0.000 vs quay -0.004 -> flush, no steps needed.

Changes (v2 PierDeck/PierPosts origin, scale and vertices unchanged - verified, max bbox delta 0.0 m):
- `V5_PierMain_WallJoint` (-0.017, -16.0, 0): stone abutment courses z -2.2..-0.3 filling the gap, coping flush (+0.012) with the quay, timber ledger under the deck end, parapet cheeks 0.88 m.
- 21 `V5_PierMain_Bent_NN` retrofits (y -15..45): headstocks, X-braces, weed bands at waterline.
- `V5_PierSeabed_Bank` silt bank at the wall foot (breaks the waterline ~2.3 m out; v2 posts now stand in it, embedment 0.13-1.23 m) + `V5_PierSeabed_Strip` at z -2.45.
- Colliders: `COL_V5_PierMain_WallJoint`, `COL_V5_PierMain_Deck`, `COL_V5_PierMain_Cheek_W/E` (old COL_PierJoint retired to V5_Retired).
- Beach boardwalk ledges (~0.3-0.55 m, the stuck spots): COL_BeachBoardwalk_0..4 retired, replaced by ramped hulls `COL_V5_BeachBoardwalkRamp_0..4` + visual shingle berms `V5_BoardwalkBerm_0..4`.
- Slots/berths (empties in `V5_Slots` + piers_berths.json): PIER_SLOT_W1/E1/W2; BERTH_Main_E1/W1 (occupied by PF_Sloop_A/B), E2/W2/E3/Head spare, BERTH_SlotW1_E/W, BERTH_SlotE1_W/E (future), BERTH_Anchorage_N. Lanes LANE_Fairway/West_Inner/West_Boathouse/East all clear.

Triangles: v4 444,297 -> v5 454,478 (+10,181): V5_Pier +3,348, V5_BeachFixes +60, V5_Bureau +6,393, colliders +380 net (+452 new, -72 retired). Crabs (separate GLBs) +5,196.
(v5.0 -> v5.1 doorway/lunch update: +640 = visual +548 (front wall +16, ramp +8, lunch spot +524), colliders +92.)

## THE BUREAU OF SAND
- Root empty **`BUREAU_OF_SAND`** at Blender (46.8, -32.6, -0.231) = **Godot (46.8, -0.231, 32.6)**, yaw **-123.06 deg** (Godot Y), door faces the bench path.
- Height 0.93 m, footprint 1.6 x 1.32 m. Clearances: 3.6 m from nearest townsfolk route, 10.3 m from the beach booth, 8.3 m from the nearest meeting spot, outside all 8 reserved character spots (site search: `scripts/find_bureau_site.py`).
- Exterior: plinth, keep walls with arched windows, 4 crenellated turrets, central tower + paper pennant, open arched doorway with a sand ramp down to the beach, embossed sign "THE BUREAU / OF SAND", "QUEUE HERE" sign, shells.
- **Doorway (v5.1)**: real opening through `BUREAU_FrontWall`, 0.14 m wide x 0.20 m to the arch crown (sill at local z 0.10), between the two door pilasters, under the sign; QUEUE HERE board unchanged. v5.0's boolean cut had silently failed (door and the 4 front windows were solid); the front wall is now built as a polygon with holes, so the door and windows are open. Inner wall faces and door reveals use the damp-sand colour so the opening reads. With roof and front wall on, the office (desks, typewriter, phone, crabs) is visible through the door (`preview-v5-bureau-doorway.png`).
- Interior (hollow): 4 desks with paper stacks, 2 typewriters, 3 candlestick telephones, 5 filing cabinets, floor backlog of files.
- Peek-inside nodes: `BUREAU_Roof` and `BUREAU_FrontWall` (+ `BUREAU_Sign`, child of the front wall in the blend, a separate node in the GLB). In the world GLB: `GH_BUREAU_Roof`, `GH_BUREAU_FrontWall`, `GH_BUREAU_Sign` - set `visible = false` on these to peek.
- Colliders (`-convcolonly`, v5.1): COL_V5_Bureau_Plinth (also the office floor), _WallBack, _WallW, _WallE, _FrontW, _FrontE, _Lintel, _Roof, _Ramp, _Tower, _Turret_0..3. The old solid _Keep hull is gone: the keep is hollow, with a collider doorway of 0.14 x 0.16 m (lintel at local z 0.26). It is passable for crab-sized walkers (capsule r 0.035, h 0.085), but the player can't get in (0.6 m capsule). The sand ramp emerges from under the plinth top just inside the door (no coplanar seam) and ends below the beach collider (no step at its foot). Colliders stay when the roof/front wall are hidden for the peek.
- Castle 6,393 tris + crabs 5,196 = **11,589 tris** (budget 40k).

### Crab lunch break (v5.1)
- `BUREAU_LunchSpot` (524 tris): flat beach-stone table, shell plate, seaweed sandwich, tin cup, paperwork, and an "OUT TO LUNCH" stake. Local (0.80, -0.90), **Godot (45.609, -0.170, 32.780)**, about 1 m out from the door, front-right.
- Clearances: 3.34 m from the nearest townsfolk route (both crab paths: min 2.81 m), 7.08 m from the nearest meeting spot, 9.53 m from the booth, no reserved spot within 2 m.
- Nipper and Pinchley leave their desks, scuttle sideways down the aisle, out of the door, down the ramp to their seats, eat, then go back. The loop is 48 s at 24 fps and 0.15 m/s.

| Crab | leave desk | at lunch | leave lunch | back at desk | path |
|---|---|---|---|---|---|
| Nipper | 3.0 s | 15.4 s | 33.0 s | 45.4 s | 1.86 m |
| Pinchley | 6.5 s | 19.4 s | 28.5 s | 41.4 s | 1.94 m |

- Clips: `<Name>_Walk` (16 f, sideways scuttle in place, about 0.10 m per cycle) and `<Name>_Eat` (48 f) for all 5 crabs. `<Name>_LunchBreak` (1152 f, root-bone motion, loops back exactly to the desk pose) for Nipper and Pinchley.
- **Driving it in Godot** (see `bureau/crab_lunch_route.json` `how_to_drive`):
  - (A) Leave the crab node at its desk transform and play `<Name>_LunchBreak` on a timer, e.g. every 90–180 s start Nipper and Pinchley 3.5 s later, then return to the default work clip.
  - (B) Path-follow `waypoints_godot` at `walk_speed_m_s` with `<Name>_Walk`. The crab walks sideways: its local +X (or -X) points along the path. At the seat play `<Name>_Eat`, facing the lunch spot. `samples` gives the baked position and yaw at 4 Hz.
  - In the blend, Nipper and Pinchley have LunchBreak as their active action (frames 1–1153); the other crabs keep their work loops.
- Materials reuse the grey-blue/sand palette with the v2 ink pass; no lights or emissives added.

### Bureau-crabs (`bureau/crabs/`)
| Crab | Role | Default clip | Accessories | Tris |
|---|---|---|---|---|
| BureauCrab_Pinchley | typist | Type | visor | 896 |
| BureauCrab_Scuttle | telephonist | Phone | spectacles, receiver | 1072 |
| BureauCrab_Carapace | senior clerk | Type | visor + spectacles | 1160 |
| BureauCrab_Nipper | junior filing clerk | Shuffle | visor, papers | 956 |
| BureauCrab_Hermitage | archivist at the cabinets | Shuffle | spectacles, papers | 1112 |

18-bone rig each; clips `<Name>_Idle` (48 f), `_Type` (24 f), `_Shuffle` (48 f), `_Phone` (72 f, claw holding the receiver to the eye-stalk), 24 fps, loop. Front = Blender -Y = Godot +Z. Placements per crab (Godot coords + yaw) in `bureau/bureau_of_sand.json`.

## godot-pier integration (not applied - godot-pier was not edited)
1. Copy `harbour-world-v5.glb` (or v4 world + `harbour-world-v5-expansion.glb`) into `res://assets/harbour/`; colliders import from the `-convcolonly` suffix.
2. main.gd's hand-made pier deck box now duplicates `COL_V5_PierMain_Deck` - remove one of them.
3. Townsfolk: copy `townsfolk/*.glb`, `routes_v5.json`, `personalities.json` to `res://assets/townsfolk_v5/`, `godot/*.gd` to `res://scripts/`; replace the `scripts/townsfolk.gd` node with `townsfolk_manager.gd` (`data_dir = "res://assets/townsfolk_v5"`, `player_path = "../Player"`). NPCs use collision layer 6.
4. Bureau: crabs go in as children of a Node3D at the BUREAU_OF_SAND transform (local positions in the json), each AnimationPlayer playing its `default_clip` in loop. Toggle `GH_BUREAU_Roof` / `GH_BUREAU_FrontWall` / `GH_BUREAU_Sign` visibility for the peek. Lunch break: a Timer that plays `BureauCrab_Nipper_LunchBreak` / `BureauCrab_Pinchley_LunchBreak` (see the Crab lunch break section and `bureau/crab_lunch_route.json`).
5. `piers_berths.json`: berth `position_godot` + `heading` for moored boats; `lanes` for boat AI.

## Previews (960x540 EEVEE, `scripts/render_all_v5.sh`)
- `preview-v5-pier-before.png` / `preview-v5-pier-after.png`: same PreviewCam_Water (v3 settings, fog 0.02). From that distance the joint is hidden behind the wall end, so the two look almost the same.
- `preview-v5-pier-after-close.png`: close camera at Blender (4.6, -10.2, -0.7) looking at the wall joint. Shows the deck running onto the wall abutment and ledger, and the first bents standing in the silt bank.
- `preview-v5-bureau-exterior.png` (sign, open doorway, turrets) and `preview-v5-bureau-cutaway.png` (roof and front wall hidden; 5 crabs, 4 desks, typewriters, telephones, cabinets). Re-rendered for v5.1.
- `preview-v5-bureau-doorway.png`: exterior close-up, roof and wall on, LunchBreak frame 121 (t 5 s). Nipper and a desk with typewriter and phone are seen through the open door.
- `preview-v5-bureau-lunch.png`: frame 361 (t 15 s). Nipper and Pinchley scuttle off the ramp to the lunch table with the OUT TO LUNCH sign.
- `preview-v5-chat.png`, `preview-v5-group.png`: townsfolk in the standard scene fog (fog 0.02).
- Close-up lighting (bureau and pier close-up only, `closeup=` option, `scripts/preview_lighting_v5.py`): EEVEE's world fog volume also blocks the world/ambient light, so 1-2 m close-ups rendered near-black. For these renders only, the world volume is off, world strength goes up to 2.2-4, and the fog is put back as depth fog in the compositor (same fog colour). No lights were added or changed, nothing is saved to the blend, and the game is unaffected.

## Tests
- `scripts/verify_v5.py` -> `work/verify_v5.json`: 72 v2 meshes all present, identical vertex counts, max bbox delta 0.0 m; collider names valid; empties match json.
- Godot (`work/godot_test/test_colliders_v5.gd`): v5 colliders import as 153 convex + 1 concave shapes (v5.1: 160 + 1). Rays across joint/seam/deck all hit y 0.0 (max step 0.0); cheeks 0.88. Capsule walk quay->pier and pier->quay without falling (v4 colliders alone: fell). Boardwalk max step per 5 cm 0.386/0.305/0.213 -> 0.021/0.020/0.014. Bureau collider blocks a walker 0.6 m from its centre (v5.1: 0.62 m; the other results are unchanged).
- Bureau doorway (`work/godot_test/test_bureau_door.gd` -> `bureau_door_v51.json`, Jolt):
  - Horizontal rays at crab height through the door are clear. Rays hit the lintel at z 0.28 and FrontE beside the door, and also the back wall, side wall and roof.
  - Crab-size capsules follow both lunch paths out (12.3 / 12.9 s) and back (12.5 / 13.1 s) to within 2 cm.
  - A crab aimed at the front wall beside the door is stopped at the wall. A player capsule stops 0.32 m short of the door.
  - Crab clips after Godot import (`crab_clips_v51.json`): all 5 crabs have Walk and Eat. LunchBreak is 48.04 s, root travel 1.14 / 1.44 m, loop gap 0.
- Townsfolk sim with v5 colliders (`work/godot_test/sim_report_v5cols.json`, 120 s): min non-partner NPC-NPC 1.47 m, min NPC-player 1.17 m (1.15 m over 300 s), partners 1.14-1.93 m; Boy stuck events 28 -> 0, Woman 4 -> 0; no falls.

## Known issues
- Bureau: crab clips carry a closing key equal to the first (n+1 frames, e.g. Walk 0.708 s), so a looped clip holds 1 frame. The crabs don't avoid each other or the player (they are animation only). The crab colliders were tested with test capsules, not with the real crab GLBs. The roof and front-wall colliders stay in place when those meshes are hidden.
- Skirt/coat clipping reduced, not zero.
- WomanBonnet-BoyCap can pass 1.47 m apart on the boardwalk (BoyCap now crosses it freely).
- SailorStriped: stuck events + climb assists on the tavern stairs (no falls); tavern_quay pair meets rarely; one partner-wait timeout (Gentleman, 106.5 s).
- The new seabed is mostly invisible under the opaque water shader in godot-pier (it matters for the side/water view and posts).
- In-game look of the pier fix and the Bureau inside godot-pier itself is NOT verified (only Blender previews + headless Godot collider tests).

## Pipeline
`scripts/build_pier_v5.py` (on v4 blend) -> `scripts/build_bureau_v5.py` -> `scripts/lunch_clearance_v5.py` -> `scripts/run_exports_v5.sh` -> `scripts/verify_v5.py` -> Godot `work/godot_test/test_colliders_v5.gd`, `test_sim_v5cols.gd` -> `scripts/build_townsfolk_blend_v5.py` -> `scripts/render_all_v5.sh` (one EEVEE job at a time, waits for >3.6 GB free RAM).

## Credits
- Motion: CMU mocap 91_14 - "The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217."
- Bodies: MPFB / MakeHuman assets (CC0).
- Step-up helper adapted from godot-pier player.gd (Kenney Starter Kit, MIT).
- Signs: Blender's default font (Bfont, GPL-compatible, free).
- All else modelled in Blender for this project.
