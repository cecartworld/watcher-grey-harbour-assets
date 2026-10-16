# Game handoff

## CANON RULE (CEC, Oct 15): the godot-pier demo wins
`../godot-pier/` (frozen backup in this repo) is canon for the landscape, models, designs and look. Popochiu rooms are **fast-travel views/angles** onto that world (like Return to Monkey Island's map). Anything older below that contradicts the demo is superseded.

## Current architecture (Oct 15, late)
- **Demo copy:** `game/` contains a verbatim copy of the demo's `assets/ audio/ dialogue/ lore/ voice/ scenes/ shaders/ scripts/ npc_config.cfg` at the same `res://` paths (no .blend or .import files).
  - Autoloads `WatcherVoice` and `HarbourAudio` are added, plus the demo's input map and physics (Jolt).
- **`rooms/demo/demo_world.gd`:** instances the demo's `scenes/main.tscn` unchanged inside a Popochiu room SubViewport.
  - **Camera:** freezes the orbit camera and pins it to the room's preset.
  - **Player:** drives the demo Player (the Revenant, its own revenant.gd) toward clicked points through `autopilot_input`.
  - **Hotspots:** adds Area3D hotspots on layer 2.
  - **Kept from the demo:** the full look (town_period, ink_v6, sky_v6, water, day/night), gulls, townsfolk, the Watcher NPC at the pier end, the interiors, and **HarbourAudio music zones** (zone music and ambience work: verified in the log).
- **`rooms/demo/demo_room.gd` (`GHDemoRoom`):** shared PopochiuRoom bridge.
  - Clicks are raycast into 3D, then routed to walking or the 9-verb commands. Hover text.
  - Overhead dialogue is glued to the 3D player.
  - Screenshot hook: `-- --screenshot [--then-arcade] out.png`.
- **`rooms/demo/fast_travel.gd`:** a **Map** button (top-left) lists destinations (`DESTINATIONS`) and calls `R.goto_room`. Add rooms there.
- **Rooms:**
  - **Beach** (`game/rooms/beach/room_beach.gd`): fixed beach angle. Journal pickup goes to `I.Journal` and is saved in room state. Pier/scenery hotspots come from `rooms/beach/beach_room.gd` HOTSPOTS. The Watcher hotspot is at the demo Watcher (pier end, −0.35, −43.6).
  - **Arcade** (`game/rooms/arcade/room_arcade.gd`): enters through the demo's own Arcade door (`arcade_door.enter()`, interior pocket 800, 0, 0); the camera is pinned inside. Hotspot **Salvoltar**: Use/Talk to → walk up → `interior_arcade.interact()` (wake → gaze → fortune card → ticket). **Arcade door** → back to Beach.
- **Superseded / legacy:** `rooms/beach/beach.tscn` + `beach_room.gd` (my v6-GLB rebuild, now used only for its HOTSPOTS data), `scripts/cel_shader.gd`, `shaders/toon.gdshader`, `ink_post_gh.gdshader`, `assets/world|characters|props`. Kept so nothing breaks; delete when convenient.
- **Act switch (fixed Oct 15):** `Globals.set_act(3)` swaps the Popochiu PC to Watcher and re-enters the room; `GHDemoRoom` calls `demo_world.apply_act(Globals.act)`, which moves the demo Watcher onto the demo Player body (hides the Revenant figure + ghost light, drops his pier collider/talk zone). He moves in his idle pose until the Kimodo walk (step 4). Test `tests/test_act3_swap.gd`; hook `-- --act3`.

## Watcher conversation (Oct 15, step 1 done)
- `game/dialogs/watcher/watcher_tree.gd` (`GHWatcherTree`): port of the demo's dialogue_runner logic over canon `res://dialogue/watcher.json` (160 voiced lines; branch/menu/require_flag/set_flag/time/random).
- `game/dialogs/watcher/watcher_talk.gd` (`GHWatcherTalk`): murky subtitle panel + recorded voice (`audio/voice/watcher/<id>.ogg`, Voice bus, HarbourAudio ducking); replies via `D.show_inline_dialog` in the 9-verb menu ("Continue." / "Step back." for single-path lines).
- Topics persist in `Globals.watcher_flags` (saved). `Globals.talk_to_watcher()` starts it from any room. Beach: Talk to The Watcher walks out the pier (20 s cap) then talks.
- Canon: `Globals.can_see_revenant(npc)` / `GHWatcherTree.SEES_REVENANT` = Watcher only.
- **PROTOTYPE ONLY:** "[PROTOTYPE] Speak freely... (local AI)" choice opens the demo's `scripts/llm_client.gd` free-talk. Shown only when `Globals.free_talk_enabled()` (debug builds, or project setting `grey_harbour/prototype_free_talk`). Release exports hide it; nothing depends on it.
- GUI fix: `dialog_menu_custom.gd` keeps the menu full-rect (base `remove_options` zeroed its height and pushed options off-screen); `max_height` 98 -> 300.
- Test: `godot --headless --path game -s res://tests/test_watcher_dialog.gd`. Screenshot hook: `-- --talk-watcher --screenshot out.png`; preview `game/dialogs/watcher/preview.png`.

## Tavern + Times rooms (Oct 15)
- `game/rooms/tavern/room_tavern.gd`: fixed angle on INT_TAVERN v4 (pocket 600) through the demo's own plaza door. Open stairs are visible. A dim capsule PLACEHOLDER stands on the stranger spot (3rd tread, `interior_tavern.STRANGER_SPOT`). Look-only hotspots: stairs, stranger, bar, hearth, and each present patron. Talk to → "They can't see me" (canon). The door goes back to Beach.
- `game/rooms/times/room_times.gd`: fixed angle on INT_TIMES (pocket 700). LATEST EDITION board: `sync_headline()` feeds `Globals.watcher_flags` into the demo flag store, then `refresh_headline()` (whale / MEAT Clown flyer / MEAT Clown event / story override). Ezra Platen is a look-only capsule PLACEHOLDER at the press.
- Map lists Tavern + Times. Screenshot hook: `-- --goto Tavern --screenshot out.png` (writes out_tavern.png).
- Dialog options recoloured to grey-blue / parchment hover / steel pressed (gui.tscn).
- Test: `tests/test_tavern_times.gd`.

## Oct 15 (eve): cameras
- Tavern camera shows the open stairs and the step-3 stranger placeholder (lighter grey capsule). Times: Look at the LATEST EDITION board cuts to a readable close-up (`board_cam()`, hook `-- --board`).
- Screenshot hook now waits for `world_ready` (door fade + camera preset) before capturing.

## Oct 15 (night): Kimodo walk + Act 3 Beach
- **Walk:** `assets/watcher/watcher_walk_kimodo.glb` (60 KB, armature-only) is Kimodo-SOMA `walk_natural_A` from `kimodo-test/pockets-v5/model/watcher_natural.blend`. That rig has the same 53 bones as `watcher-game.glb`. One stride cycle, frames 69–110 (left-foot contact to contact). Exported by `assets/watcher/watcher_walk_kimodo.export.py` (Blender 4.5, about 2.6 s).
- `demo_world._setup_walk()` (Act 3):
  - re-zeroes the key times
  - retargets the track paths onto the Watcher skeleton
  - strips the pelvis ground-plane drift (X/Y, because the rig Root is Z-up) to make the cycle in place
  - loops it and adds it to his AnimationPlayer
- `_drive_walk()`: walk while moving and idle while still, 0.3 s crossfade. speed_scale = speed / 0.72 m/s (the native stride speed). The Act 3 pace is `WALK_SPEED` 1.1 m/s, so playback is about 1.5×.
- Beach: in Act 3 the "The Watcher" hotspot is dropped and Talk is gated.
- Capture hooks: `--walk-demo "x,z;x,z"` and `--frames DIR N` (with `--screenshot`). Test: `tests/test_act3_walk.gd`. Clip: `tests/shots/act3_walk_tavern.mp4`.

## Next
1. Click-test Beach → Map → Arcade → Salvoltar fortune → door back.
2. More fast-travel rooms (pier end with the Watcher, plaza/Tavern, Times), each a `GHDemoRoom` with a camera preset.
3. Act 3 body swap in the demo world; Kimodo walk for the Watcher.

---
## Older notes (pre-canon-rule)

**Engine:** Godot 4.7.2 (`/workspace/tools/godot/` on the box) + **Popochiu 2.2.0**, 9-Verb **High Res** GUI. Per `../tech_stack.md`.

## CEC decisions (Oct 15, 2026)
1. **Bureau of Sand stays east**, as in the built landscape (46.8, 0, 32.6).
2. **3D in a SubViewport inside a Popochiu 2D room**, so Popochiu's inventory, dialogue and saves are kept. *(Done, see below.)*
3. **Lighthouse stays a placeholder box.** The cel-shading pass comes after the SubViewport work.
4. The Popochiu 9-Verb GUI setup was done.

## Priority order
1. ~~SubViewport integration~~ (done Oct 15)
2. ~~Cel-shading / ink pass~~ (done Oct 15, see "Cel look" below)
3. **Kimodo walk swap (`walk_natural_A`, v5). DONE Oct 15 (see above).** Apply it to the Watcher. The Revenant keeps its ghost glide/float.
4. Journal inventory: first Watcher's Journal entry/page UI (the pickup itself already adds the Popochiu item)
5. Binoculars: lighthouse look

## How it's wired
- Main scene: `res://game/rooms/beach/room_beach.tscn` (Popochiu room "Beach", 1920×1080, canvas_items stretch, window 1280×720).
- `game/rooms/beach/room_beach.gd`: on room entered it adds a CanvasLayer (layer −1) → SubViewportContainer → SubViewport → `res://rooms/beach/beach.tscn` (the 3D beach, `embedded = true`).
  - **Clicks** on the background are mapped into the SubViewport, raycast through the 3D camera (`beach_room.gd: pick()`).
  - **Empty ground or Walk to:** the 3D Watcher walks there.
  - **Hotspot:** the current 9-verb command decides what happens. Look at → `C.player.say(look text)`. Pick up/Use/Open on the Journal → walk there, `I.Journal.add()`, line of dialogue. Look-only hotspots refuse politely. Right-click = Look at.
  - **Hover text:** "<verb> <hotspot>" via `G.show_hover_text`.
  - **Popochiu PC "Watcher":** invisible 2D sprite, `can_move = false`, glued each frame to the 3D Watcher's head, so overhead dialogue appears in the right place.
- **Save state:** `room_beach_state.gd` `journal_taken` (persists pickup across saves).
- **Inventory item:** `game/inventory_items/journal/`, "Watcher's Journal", placeholder 64 px icon.
- The 3D scene still runs standalone (open `rooms/beach/beach.tscn`) with its own simple click UI.
- The landscape GLBs are untouched.

## Oct 15 (pm): Revenant, map check, scope, palette
- **Player is THE REVENANT** (Popochiu character `Revenant`, `game/characters/revenant/`, set as PC in `popochiu_data.cfg`).
  - **3D model: the existing godot-pier Revenant, round 5 (final).** Source: `godot-pier/assets/revenant/revenant.glb` (2 Oct 2026; hooded burial robe, draped cowl, no face mesh, 4,190 tris; clips `Revenant_Float`, `Revenant_Glide`, `Revenant_Walk`), copied to `assets/characters/revenant.glb`.
  - **Why this version:** it's the GLB the prototype actually shipped, and `V5_PROGRESS.md` "Revenant round 5" names exactly 4,190 tris. `tools/blender/work/revenant_v5a_game.glb` has 7,505 tris, which matches the earlier 7,535-tri hood-crown pass. `revenant_r3_game.glb` is the round-3 backup.
  - **Behaviour:** `scripts/revenant.gd`, ported unchanged. Ghost shaders `shaders/revenant_ghost*.gdshader*` give a two-pass translucent body, fresnel rim, frayed hem and face veil with hollow sockets. It hovers 13 cm and bobs, crossfades glide↔float by speed, leans into the glide, and trails cold mist. `beach_room.gd` feeds it `set_motion(speed)` each physics frame.
  - **Ink:** the ghost writes depth, so the ink post-pass outlines it. No opaque hull is used, since that would show through the translucent robe.
- **The Watcher is an NPC:** `WatcherBody` stands on the middle pier at (0.4, 0, −22), facing the lighthouse.
  - Hotspot "The Watcher": Look at, and Talk to (he doesn't turn around).
  - He's small in frame from the beach camera. A close-up comes when the pier is a room.
- **Act switch:** `Globals.act` (saved automatically) and `Globals.set_act(n)` in `game/popochiu_globals.gd`.
  - **Acts 1–2:** the PC is Revenant. **Act 3:** the PC is Watcher.
  - `set_act` swaps `C.player`, re-enters the current room so Popochiu places the new PC, and emits `act_changed`.
  - On `act_changed`, `room_beach.gd` swaps the 3D body: in Act 3 the Watcher is controlled and the Revenant body is hidden.
- **Scope:** see `SCOPE.md`.
  - Accessible piers: **1, 3, 5** (first encounter, middle/Octopus Librarian, farthest/booth). Piers 2 and 4 are look-only and answer "I can't get out there from here."
  - The SCOPE.md table also lists which buildings are enterable and which are look-only.
- **Palette:** pushed toward desaturated grey-brown-blue murk. Mauve/lavender removed from sand, wood, shadow tint, mid tint and fog.
- **Journal:** moved next to the *built* beach bench `GH_PF_BeachBench` (36.5, 0, 30.6). The extra Polyfork bench I'd added was removed. The lighthouse hotspot now sits on the built `GH_LHTower`.

### Map check vs CEC sketch (`reference/maps/grey-harbour-rudimentary.jpg`)
| Sketch | Built v6 / game | Mismatch? |
|---|---|---|
| 5 piers along the shore | Only **1** pier built (PierMain), plus 3 reserved slots | **Yes.** Piers 1/2/4/5 are hotspots on slot positions. Build piers 1 and 5 later as layered scenes. |
| Lighthouse to the north | `GH_LHTower` at (−12.5, −47), north-west across the harbour | OK |
| Buoy in the harbour | `GH_PF_Buoy` (3.4, −5) plus 3 harbour buoys | OK |
| Bureau of Sand **west** | Bureau at the **east** end of the beach (46.8, 32.6) | Kept east (CEC decision). A plaza "Bureau of Sand kiosk" also sits west at (7.4, 29.2). |
| Old telephone booth + big tree, south/centre of the beach | Booth with dead tree at (39.5, 25.5), mid-beach | OK |
| Old wooden bench **east** of the booth | Built bench at (36.5, 30.6) is slightly **west** of the booth | Minor. Journal stays at the built bench. |
| Octopus Librarian under the **middle** pier | Under PierMain (the only built pier) | OK (Library is not built yet) |
| "Another old telephone booth" on the **farthest** pier | The built pier booth is on the **middle** pier (−0.9, −1.6) | **Yes.** Either treat the middle-pier booth as it, or add one on pier 5. |
| Ships and boats | Galleon, sloops, rowboats | OK |

## Cel look (Oct 15)
Everything happens at runtime. **No GLB is modified.**
- `shaders/toon.gdshader`: 3 stepped light bands (lit / mid / cool shadow tint), no specular, optional emission for lamps.
- `scripts/cel_shader.gd` (`GHCel`):
  - **Landscape:** `apply_world()` gives every landscape mesh a shared toon material picked by mesh-name keyword. The v6 GLB's materials are all plain white, so the palette comes from AESTHETIC_REFERENCE: mauve-grey sand, very dark mauve-brown wood, blue-grey stone, dark roofs, warm lamps only. Materials are shared, so this is about 15 materials for 447 meshes.
  - **Hero objects:** `apply_hero()` does the toon look plus an inverted-hull ink outline for the Watcher, bench and journal.
- `shaders/ink_post.gdshader`: one full-screen quad on the camera.
  - Ink outlines from depth edges
  - 1–2 layer hatching in the darks
  - Paper grain
  - Distance sea-fog toward lavender-grey, with lighter ink in the distance
  - Works in the gl_compatibility renderer.
- **Sea:** a dark slate plane at y −1.7, added in the scene.
- **Camera:** (33, 9, 47.5) looking at (36.5, 0, 32). The bench and journal now sit clearly above the 9-verb panel.
- **Before/after:** `/workspace/game-beach-cel-preview.png` on the box; the after shot is also in `game/rooms/beach/preview.png`.
- **Tuning knobs:** the palette lives in `GHCel.PALETTE`; edge, fog and hatch settings are uniforms in `ink_post.gdshader`.

## Repo cleanup note
Commit `feac377` ("Initialize Popochiu 9-Verg UI") had uploaded ~3,660 loose copies of Popochiu's addon files into `game/` (outside `addons/`). Their duplicate `class_name`s broke compilation, and `game/gui/` was missing, so the `popochiu.gd:147` error was still there. Those copies were removed. The 9-Verb High Res GUI, the Beach room, the Watcher PC and the Journal item were then generated with Popochiu's own factories and GUI-template helper, run headless. The 147 error is gone.

## Known issues
- The root `.gitignore` ignores `*.import`, so Godot re-imports on a fresh clone (harmless, ~15 s).
- Verb routing was smoke-run (scene loads, no script errors) but not click-tested by a human yet.
- The bench/journal sit just above the verb panel. Camera framing may want a nudge.

## Original 3D room notes
## What's here
- `project.godot`: main scene `rooms/beach/beach.tscn`, Popochiu plugin enabled (its autoloads E/R/C/I/D/A/G/T were added by the plugin).
- `rooms/beach/beach_room.gd`: 3D Beach room built on the **unchanged** `harbour-world-v6.glb` landscape (plus the v6 colliders as hidden walk ground). Camera frames the Beach zone (x 19..47, z 18..40, see `world-expansion-v6/ZONES.md`).
  - Playable Watcher/Revenant: `assets/characters/watcher-walk-anim-v2.glb` (placeholder walk). Left-click to walk.
  - **Watcher's Journal**: half-buried by an old wooden bench (east end of beach). Left-click = look, right-click = take it (hides it). 
  - Look-only hotspots: The piers, Lighthouse (north), Beach telephone booth (with dead tree limbs), Bureau of Sand, Old wooden bench.
- `scripts/hotspot.gd`: simple Area3D hotspot (look/use text).
- `rooms/beach/preview.png`: screenshot (rendered via xvfb, GL compatibility).
- Assets are byte-identical copies of repo files (git dedups the blobs, no repo growth).

## 3D vs Popochiu (decision)
Popochiu 2.x is 2D-only (Node2D rooms, walkable polygons, sprite characters). For the 3D LucasArts-style look, the plan is:
1. **Now:** pure 3D room script with Popochiu-style look/use verbs, so the room is playable while Popochiu is set up.
2. **Next:** wrap each 3D room in a Popochiu room through a `SubViewport` (3D scene rendered as the room background, with a matching walkable polygon and hotspot polygons), so we get Popochiu's dialogue, inventory, 9-verb GUI, and save system for free. Fallback if that fights us: keep 3D rooms and use only Popochiu's dialogue/inventory singletons.

## Known issues / blockers
- **Popochiu Setup wizard not run** (needs the editor GUI). Until it is, the `E` autoload logs `null instance` at `popochiu.gd:147` (no `res://game/gui/gui.tscn`). The Beach room still runs. Fix: open the project in the Godot editor → Popochiu dock → Setup → pick the 9-verb (SCUMM) GUI.
- Map vs. built world: CEC's sketch puts the Bureau of Sand **west**. The built v6 landscape has it east of the booth at (46.8, 0, 32.6). Per "don't alter built landscape", the hotspot follows the built position. CEC to decide.
- No lighthouse mesh in v6 near the beach; the Lighthouse hotspot is a far-north look-only box.
- World materials render flat white in this renderer: the cel/ink look still needs a shader pass.
- The Kimodo walks (`kimodo-test/pockets-v5 walk_natural_A`, `pockets-v4 walk_upright_D`) exist only as BVH/NPZ in the box's working copy, not yet in the repo. Export to GLB in Blender (one job at a time) and swap them in.

## Next steps
1. Run the Popochiu Setup in the editor, then create the `Beach` Popochiu room with a SubViewport background.
2. Retarget `walk_natural_A` to the Watcher GLB and replace the placeholder animation.
3. Journal pickup → inventory item + first Watcher's Journal entry. Binoculars → lighthouse look.
4. Ink/cel shader + fog to match `world-expansion-v6/AESTHETIC_REFERENCE.md`.
5. Night state: Hooded Echo ritual (ring of 6), the telephone booth ringing.
