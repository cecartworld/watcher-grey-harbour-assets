# Game handoff: Beach room (Act 1 opening)

**Engine:** Godot 4.7.2 (`/workspace/tools/godot/` on the box) + **Popochiu 2.2.0**, 9-Verb **High Res** GUI. Per `../tech_stack.md`.

## CEC decisions (Oct 15, 2026)
1. **Bureau of Sand stays east**, as in the built landscape (46.8, 0, 32.6).
2. **3D in a SubViewport inside a Popochiu 2D room**, so Popochiu's inventory, dialogue and saves are kept. *(Done, see below.)*
3. **Lighthouse stays a placeholder box.** The cel-shading pass comes after the SubViewport work.
4. The Popochiu 9-Verb GUI setup was done.

## Priority order
1. ~~SubViewport integration~~ (done Oct 15)
2. ~~Cel-shading / ink pass~~ (done Oct 15, see "Cel look" below)
3. **Kimodo walk swap (`walk_natural_A`, v5). Next.**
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
