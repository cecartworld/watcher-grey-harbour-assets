# Game handoff: Beach room (Act 1 opening)

**Engine:** Godot 4.7.2 (`/workspace/tools/godot/` on the box) + **Popochiu 2.2.0** (`addons/popochiu`), per `../tech_stack.md`.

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
