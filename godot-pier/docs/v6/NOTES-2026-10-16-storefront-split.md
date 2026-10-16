# Times / Arcade storefronts split for see-through (16 Oct 2026, PT)

Answers Watcher's 10-08 ask (NOTES-2026-10-08-stairs-times-press-storefronts.md, section 4). Ops' source GLB is untouched;
`tools/blender/build_town.py` now calls `tools/blender/storefronts.py` (after repaint) and `assets/town/town.glb` was rebuilt.
Backups: `assets/town/town.glb.bak-2026-10-16-pre-storefronts`, `tools/blender/build_town.pre-storefronts-2026-10-16.py`.

New direct children of `Town` (not joined into chunks; no colliders, the v6 collider GLB is unchanged):

| Node | What | To see inside |
|---|---|---|
| `Times_Glass`, `Arcade_Glass` | new double-sided pane quads, material `SF_Glass` (alpha blend, grey-blue 0.20/0.25/0.29, alpha 0.30, roughness 0.08) | keep visible, but **skip it in `main.gd _setup_town()`** (see below) |
| `Times_WindowBacking`, `Arcade_WindowBacking` | facade backing plane + body faces behind each pane | `visible = false` |
| `Times_Door`, `Arcade_Door` | door leaf + glazed top light | rotate / hide to open |
| `Times_DoorBacking`, `Arcade_DoorBacking` | backing behind the door leaf | hide when the door is open |
| `Times_Boards`, `Arcade_Boards` | Ops' ground-floor boards (Times west window, Arcade west window) | hide to unboard |
| `Arcade_Shutters` | plank shutter inside the Arcade's middle window | hide to unshutter |

Panes (Blender world x, z): Times shop 10.92..13.00 x 0.85..2.35, Times boarded 9.19..9.90 x 1.00..2.25;
Arcade -11.04..-10.05, -13.18..-12.19 (shuttered), -17.50..-16.61 (boarded), all z 0.95..2.30. Godot z = -Blender y.

**Script change needed (not made):** `_setup_town()` overrides every Town surface with the period shader, which makes
the glass opaque. Skip names ending `_Glass` in that loop, e.g. `if String(mi.name).ends_with("_Glass"): continue`
before `set_surface_override_material`. The interiors' own front walls / WindowCards still need hiding at runtime as in
your 10-08 plan. Previews (backing hidden, interior world-aligned, its front wall faces removed):
`storefront-preview-times-2026-10-16.png`, `storefront-preview-arcade-2026-10-16.png`.

## Tavern (plaza) added, 16 Oct 2026 (PT)
The plaza Tavern (INT_TAVERN door) sits in Ops' Chandlery shell (`GH_V4F_Chandlery_Front` / `GH_PF_Chandlery_Body`),
now a third entry in `storefronts.py` (`slab` -35 and `pane_area` 5 per building; `door_ymax` keeps jambs + step in the front).
New `Town` children: `Tavern_Glass` (2 panes, `SF_Glass`), `Tavern_WindowBacking`, `Tavern_Door` (leaf + top light,
hinge on its west edge, world x -0.67), `Tavern_DoorBacking`. No `Tavern_Boards`: the Chandlery has no ground-floor boards.
Panes (Blender x, z): -4.16..-1.82 and 1.66..3.98, z 0.95..2.80; door leaf -0.67..0.52 x 0..2.35; Godot z ~34.05..34.16.
Same runtime handling as Times/Arcade (`_Glass` skip already in Watcher's c881236; hide the backings).
Backup: `assets/town/town.glb.bak-2026-10-16-pre-tavern-storefront`. town_lamps.json unchanged.
Tests (headless, all PASS): test_v6, test_town_walk, test_interior_tavern, test_tavern_stairs, test_interior_times, test_interior_arcade.
Preview: `storefront-preview-tavern-2026-10-16.png` (backings hidden, door swung open). Preview script: `tools/blender/preview_storefront_tavern.py`.
