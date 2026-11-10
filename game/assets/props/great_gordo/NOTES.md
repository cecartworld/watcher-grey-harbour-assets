# GREAT GORDO'S SWEET EMPORIUM — draft

CEC resume 2026-11-10. Branch only. Do not merge until CEC says yes.

## Where it stands

West end of the sea-facing row, on dry land just inland of the sea wall.

| | |
|---|---|
| Centre | (−30.0, 0.0, 21.6) |
| Facing | rot 180, false front toward the sea (world −Z) |
| Footprint | x −33…−27, z 17.6…25.6 |

The boardwalk deck is z ≈ −0.6…2.2. Landward of that deck the ray finds no floor (open basin) until the sea wall near z 16, so a 6×8 m shell cannot sit on the deck without covering the walk. A first placement at x −42.5 stood behind the boathouse wall. This one is the open quay in front of Warehouse No.3: back just short of the warehouse front (roof from about z 27), east edge west of the quay walker pair (x −23…−16), clear of both pier mouths and the locked Eighth Channel stage (x 39…51, z 26.5…37).

No colliders. Landscape meshes, the stage, Arcade/Klaw, walk-cloth characters, and `q_small_ship` are not edited. Counters have no people. Gordo and Flabberghast are not placed.

## Assets

All under `game/assets/props/great_gordo/`. Licences in `LICENSES.md`.

| File | Role |
|---|---|
| `general-store-a2187a.glb` | Polyfork Frontier Town false-front, 1,395 tris, 6×6×8 m. Vertex colours pulled toward grey/brown; the red awning stripe is dulled. |
| `bar-counter-run-ab3b08.glb` | Two period counters inside. Saloon glass "dressing" hidden so the top can hold jars. Till stays. |
| `back-bar-shelf-and-f5f279.glb` | Two shelves on the back wall. Stock recoloured as sweets. |
| `potion-bottle-099ad7.glb` | 32 jars, scaled 2.45×, five murky sweet colours (MultiMesh). |
| `LICENSES.md` | Polyfork pages and terms. |

Sign, posters, and the porch board are `Label3D` (Crimson Text Bold, already in `game/assets/fonts/`) on plain quads. Fascia: GREAT GORDO'S / SWEET EMPORIUM / EST. 1889. Porch board: Observational Sweets.

Script: `game/game/layout/great_gordo.gd`, node `GreatGordo_v1`, attached from `GHNpcHooks.attach` after the Polyfork extras.

## Checks

```
godot --headless --path game -s res://tests/test_great_gordo.gd
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/preview_great_gordo.gd -- /tmp/great-gordo
```
