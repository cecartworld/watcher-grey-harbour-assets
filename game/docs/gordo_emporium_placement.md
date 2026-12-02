# Great Gordo's Sweet Emporium + back-room lab (draft)

Brautigan shell for west yard **C1** (x −54..−40, z 26..36), north of Pier 5 and west of Warehouse No. 3. Runtime layer `GHGordoEmporium` on `GordoEmporium`, attached like other demo layers (`layout_v3.apply` and `npc_hooks.attach`, idempotent). Toggle `GH_GORDO_EMPORIUM=0` off; default on.

Primitives only, no imported meshes. Arthur dresses from his interior_v2 blockout — this branch does **not** import `shop_v2_assembled.glb`. Walls are 2.2 m with no ceiling so the camera can see in. Inspira's puzzle check has passed. The PR stays a **draft**.

## Room origin, yaw, axes

| | |
| --- | --- |
| `Emporium_RoomOrigin` world | **(−47.00, 0.00, 26.80)** |
| yaw | **0°** (the only rotation; it sits on the RoomOrigin) |
| local +X | world +X, east |
| local +Y | world +Y, up |
| local +Z | world +Z, into the shop / north / away from the boardwalk |

Arthur's `STANDS.md` already uses these Godot axes. His `assemble_shop.py` is in Blender axes (X east, **Y north into the shop**, Z up). **Blender +Y = our local +Z.** Anchor local metres below are Godot / STANDS, not Blender.

The front threshold / stoop starts at world z 26.00 (the south lip of C1). The shop occupies local z 0..4.9 (world z 26.80..31.70). The lab is a further 4.0 m through the back wall (world z 31.70..35.70), still inside C1's z 36 lip. Width 4.2 m is centred on x −47 (world x −49.16..−44.84, including wall thickness).

## Shop (Arthur metres)

Shop blockout: W 4.2, D 4.9. Front double-door clear 1.8 × full wall height, centred on x 0 (opening x −0.9..0.9), no door mesh. Counter 3.0 × 0.45, front z 3.35, back z 3.80, top y 0.95, primitive box only.

Anchors under `Gordo_Anchors`, local to RoomOrigin:

| name | local (x, y, z) | notes |
| --- | --- | --- |
| `GordoSpot` | (0.30, 0, 2.85) | **required** (Inspira); world (−46.70, 0, 29.65); in front of the counter, faces south |
| `FlabberghastSpot` | (−0.40, 0, 4.10) | world (−47.40, 0, 30.90); behind the counter, faces south |
| `Counter` | (−0.1, 0.95, 3.575) | top centre |
| `CounterBell` | (0.85, 0.95, 3.42) | on the counter top; Inspira lab-door puzzle (marker only) |
| `JarCabinet` | (1.91, 0, 3.95) | east back corner, Arthur y/z 3.45–4.45 |
| `LabDoor` | (1.50, 0, 4.90) | mid of Arthur's 1.10–1.90 opening |
| `BackWallDoor` | (1.50, 0, 4.90) | **locked marker, no unlock code** (Inspira) |
| `GordoSlate` | (−1.40, 1.55, 4.85) | back wall, west of Posters, eye height; Inspira lab-door puzzle (marker only) |
| `Cart` | (−1.60, 0, 2.50) | front-left |
| `Chalkboard` | (−0.80, 0, 1.95) | front-left |
| `SideCounter` | (1.78, 0, 1.75) | front-right |
| `HangingLantern` | (0, 2.05, 0.20) | over the lintel |
| `Posters` | (−0.50, 1.50, 4.85) | back wall, west of the lab door |

The physical lab opening is eased 14 cm east (to the inner east wall at x 2.04) so a 0.28 m player capsule can pass the counter's east end (counter runs to x 1.40). The `LabDoor` / `BackWallDoor` markers stay on Arthur's 1.10–1.90 span.

### Character spots, 19 Nov 2026 (CEC t380u)

CEC moved the character spots on 19 Nov 2026 (t380u): **Gordo stands in front of the counter, Flabberghast stands behind it.** Arthur relayed the exact local metres (Blender x/y, with our local +Z = his +Y; world = (−47 + x, 0, 26.80 + y)):

- `GordoSpot` **(0.30, 0, 2.85)** = world **(−46.70, 0, 29.65)**, 0.50 m in front of the counter face (z 3.35), facing south toward the shop entrance / −Z (marker yaw 0).
- `FlabberghastSpot` **(−0.40, 0, 4.10)** = world **(−47.40, 0, 30.90)**, 0.30 m behind the counter back (z 3.80), facing south. He is 1.50 m west of the lab-door opening (x 1.10…2.04 at z 4.90) and does not block that path (0.4 m character radius, 0.8 m centre-to-centre keep-out).

The player walk lane to the counter runs **east of Gordo at local x 0.75…1.48**. With a ~0.4 m radius on both Gordo and the player (0.8 m keep-out), the west edge of that published lane (x 0.75, 0.45 m from Gordo) is tight; a clear player-centre strip starts at about **x 1.10** and runs to 1.48, which is enough to reach the counter / `CounterBell` and the lab door without overlapping Gordo's spot. The live player capsule is ~0.28 m, which widens that strip slightly (usable from about x 0.98).

Counter, `LabDoor` / `BackWallDoor`, `JarCabinet`, `CounterBell`, `GordoSlate`, and every other anchor are unchanged.

A preview still of the new spots (stand-in cylinders, not in the game) is at `/workspace/harbour-blueprint/gordo_emporium_shop_spots_20261119.png`.

`BackWallDoor` is a `Marker3D` with `locked=true` and no script, no Area, no hotspot, and no `unlock` / `open_door` method on the layer. The wall is simply open so a smoke test can walk shop → lab. Inspira can hook the lock later; this shell does not.

## Lab (same floor, no stair)

CEC t375u: the lab is the back room through the back wall behind the counter, not a cellar. Floor at the same y as the shop. Local z 4.9..8.9, same 4.2 m width, brick-tinted walls, no ceiling.

Anchors under `Lab_Anchors` (placeholder positions for Arthur to dress):

| name | local (x, y, z) |
| --- | --- |
| `CopperCauldrons` | (−1.20, 0, 6.40) |
| `MarbleTable` | (0.30, 0, 7.40) |
| `TaffyPuller` | (1.20, 0, 6.20) |
| `BrickWalls` | (0, 1.10, 8.90) |
| `FlabberghastLab` | (−0.40, 0, 6.40) |
| `HangingLantern` | (0, 2.00, 6.90) |
| `Posters` | (−1.40, 1.50, 8.84) |

## TideLineBottle and the yard

Pier 5's planned `TideLineBottle` (draft PR #16, not on `main`) sits at world xz **(−43.60, 5.20)**, about 21 m south of this yard. The emporium footprint and a walk path to that anchor (east approach, south to the boardwalk, 3 m ring) stay clear; `test_gordo_emporium.gd` asserts it. This shell does not add a Pier 5 jetty or move that anchor.


## Puzzle check (Inspira)

Inspira's puzzle check of this draft has passed.

The lab-door puzzle she has in mind uses a **bell**, a **slate**, **Cookie's key**, a **kettle** and a **scale**. This shell only adds markers for the first two, both under `Emporium_RoomOrigin` / `Gordo_Anchors`, with no puzzle, verb, or inventory code:

- **`CounterBell`** at local **(0.85, 0.95, 3.42)** — on the counter top (y 0.95), on the front-east strip, unchanged by t380u. It is **2.17 m** from the cash register at (−1.32, 0.95, 3.57) and **0.79 m** from the new `GordoSpot` in front of the counter. Arthur's east jar rows start at about z 3.47; the bell is on the front 7 cm of the top so it has free room around it (leave a ~0.25 m keep-clear on the top so the jars do not crowd it).
- **`GordoSlate`** at local **(−1.40, 1.55, 4.85)** — on the back wall (z 4.85), west of `Posters` (−0.50, 1.50, 4.85) and clear of the west jar shelf, at about eye height, 1.6 m from the counter centre.

Cookie's key, the kettle and the scale do **not** get markers on this shell.

## What this branch does not do

- No imported shop GLB, no new meshes from Blender, no Computerscape.
- Did not touch Pier shells / the Pier 4 Ferris while this shop layer was drafted. The MiddlePier copper wheel (`carnival_pier.gd`) was later removed, CEC 2 Dec 2026.
- Does not wire `BackWallDoor` or any puzzle / dialogue / inventory code.
- Not marked ready. Inspira's puzzle check has passed; the PR stays a draft.
