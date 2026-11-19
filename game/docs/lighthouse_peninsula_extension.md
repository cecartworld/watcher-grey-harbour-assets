# Lighthouse peninsula extension + saucer clearing (draft)

Brautigan runtime layer for CEC t315u (19 Nov 2026, relayed by Inspira, 3:14 PM UK time / 15:14 Europe/London): *"Make the land, the peninsula that the lighthouse is on, bigger. Create more land, so we have more land for the silversliver saucer to sit upon, a small clearing, where the trees are around it."*

This replaces the B1 saucer options. CEC has picked the Pier 4 wheel only; the MiddlePier wheel is to be switched off on Watcher's rework of PR #18. **Draft PR #16 is not touched.**

Layer `GHPeninsulaExtension` on `PeninsulaExtension`, attached from `layout_v3.apply` and `npc_hooks.attach` (idempotent). Toggle `GH_PENINSULA_EXT=0` off; default on. This PR stays a **draft** and is not marked ready.

## What was added (nothing existing was moved)

The existing `NorthPeninsula` (AABB x −166.48…−134.29, z −186.49…−152.51), the lighthouse at **LH4 (−150, −170)**, the eight v4 spit lobes, and all baked terrain are unchanged. New land is a cluster of squashed spheres using the same `res://game/look/peninsula.gdshader` material the spit already copies from the peninsula, overlapping the west / seaward lip so the seam reads (0.37 m overlap at (−166, −186)). The plateau is high enough (floor y **4.2 m**) for that shader's grass cap (`wpos.y` 2…4.5).

The visual spit lobes have no walk collider; the existing walkable ground is the lighthouse mound (`LighthouseColliders` sphere). The new pad and clearing have their own cylinder colliders (Jolt cannot take a non-uniform sphere scale), so the player can stand at `SaucerSpot` (stand test: y 4.20, drift 0.00 m).

## Growth direction and clearances (CEC t298u)

The new lobe sits **west and seaward** of the existing mound, along the Lookout-to-lighthouse line and past the tower, away from the town and every pier. Growing east or inland would have pulled a pier end closer than the existing floor. Distances use `min(old AABB, new pad disk)` — not a union AABB, which would invent empty ocean.

The closest existing pier end, **FarSidePier at 144.91 m** to the old SE corner (−134.29, −152.51), is still the closest. No pier end is closer than 144.9 m. Lighthouse-to-Sealab-rig is unchanged at **331.06 m** (rig at (−10, −470)). The grown land's closest point to the rig is **282.14 m**. Lines from pier ends to the rig stay well clear of the new pad (closest approach 82.3 m, FarSidePier).

| End | Old AABB (m) | Pad disk (m) | Grown (m) | Pier-to-rig line vs pad (m) |
| --- | ---: | ---: | ---: | ---: |
| FarSidePier | 144.91 | 185.62 | **144.91** | 82.3 |
| BuildingPier | 146.24 | 191.59 | 146.24 | 115.6 |
| CavePier | 164.02 | 207.68 | 164.02 | 102.4 |
| MiddlePier | 175.95 | 220.78 | 175.95 | 138.8 |
| MainPier | 171.40 | 214.84 | 171.40 | 146.1 |
| Pier4_Thead_SW | 196.08 | 240.62 | 196.08 | 149.3 |
| Pier4_Thead_SE | 209.38 | 253.25 | 209.38 | 159.2 |
| Pier4_Thead_NW | 204.62 | 249.49 | 204.62 | 149.1 |
| Pier5_Slipway | 190.02 | 235.01 | 190.02 | 122.5 |
| Pier5_zone_SW | 178.78 | 223.83 | 178.78 | 119.8 |
| Pier5_BoatSlot_A | 185.34 | 230.28 | 185.34 | 120.4 |
| Lighthouse → rig | — | — | **331.06** | — |
| Grown land → rig | — | — | **282.14** | — |

Pier 4 T-head corners are measured from coordinates on this branch (draft PR #16 is not used).

## Clearing and woods

A **15 m** clearing (enough for a grounded 10–12 m SilverSliver) is ringed with the same primitive MultiMesh pines and bushes `LookoutForest` uses (cone crowns, trunk cylinders, seed 31519, no new imports). Tall pines that would intersect the Pier 4 Ferris-top frustum to the clearing are skipped, so that camera has a clean sightline. A low grassy berm on the town-facing outer lip (top **5.20 m**) sits under that same sightline and blocks the boardwalk, FarSide approach, and the other ground views. The Lookout / FarSide flanks of the ring are denser and a little taller. `SaucerSpot` is a `Marker3D` at the centre on the ground; there is no saucer mesh and no puzzle code.

| | |
| --- | --- |
| `SaucerSpot` world | **(−176.00, 4.20, −210.40)** |
| Clearing diameter | 15 m |
| Pad centre / radius | (−176.0, −210.4) / 26 m |
| Floor / berm top | 4.20 m / 5.20 m |
| Woods | 353 peninsula pines + bushes, plus the live LookoutForest (165 pines) |

## Puzzle check for Inspira

Measured 19 Nov 2026 with `LookoutForest` and `LookoutForestBarrier` attached (`GHNpcHooks.attach`; `demo_world` does not call this on its own). The Ferris-top camera was rebuilt from coordinates at **(15.5, 20, −16)** — there is no `Pier4_FerrisTop_Camera` on this branch, and draft PR #16 was not opened. Method matches the B1 measure: physics rays (collision mask 1, 0.6 m slack) plus analytical pine-crown cones, fractions over 289 samples on each disk.

Distance: Ferris top to `SaucerSpot` is **272.9 m** xz (273.3 m 3D). Lookout to `SaucerSpot` is **308.3 m** xz. The Lookout–lighthouse–clearing line goes through the tower; the Ferris line misses the tower by about 10 m.

| Disk | Ferris top | Lookout | Apron | Coin telescope | Boardwalk | Ground (max, who) |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 15 m clearing floor (y 4.60) | **100.0%** | 7.6% | 5.5% | 14.5% | **0.0%** | **0.0%** (all hidden) |
| 10 m grounded saucer (y 4.60) | **100.0%** | **3.1%** | **0.7%** | 12.1% | **0.0%** | **0.0%** |
| 12 m grounded saucer (y 4.60) | **100.0%** | 5.2% | **2.8%** | 13.1% | **0.0%** | **0.0%** |
| 12 m body at y 5.70 (1.5 m up) | 100.0% | 32.5% | 34.3% | 33.2% | 25.6% | 32.5% (plaza) |
| 15 m, physics only (no crowns) | 100.0% | 27.0% | 23.9% | 34.9% | 0.0% | 49.8% (farside_approach) |

Ground viewpoints checked: boardwalk, plaza, arcade door, beach, west quay, Pier 3 mid, Pier 5 approach, FarSide approach, Pier 4 root. With the berm and woods on, every one of them is 0% on a grounded disk. First hit to the centre from the FarSide approach is now `PeninsulaExtBody` (the berm); from the Lookout, apron, telescope, boardwalk, plaza and west quay it is `LighthouseColliders`.

**A grounded 10 m saucer meets the puzzle:** fully visible from the Pier 4 Ferris top, hidden from the Lookout (3.1%), the apron (0.7%), and every ground viewpoint (0%). A 12 m saucer is the same from the wheel and the ground, and is just on the 5% line from the Lookout (5.2%). The open 15 m floor leaks a little more on its edges (Lookout 7.6%, apron 5.5%) because those samples sit just outside the lighthouse mound's umbra.

**The coin telescope cannot be the reveal,** and it is not fully hidden either. It lives at the Lookout rail (`TELESCOPE_EYE` (−9.0, 14.8, 48.2)), only 1 m above and 0.55 m seaward of the Lookout stand, on nearly the same azimuth as the Ferris top (Lookout is 11.8° off the Ferris bearing from the clearing; the telescope shares that band). It still sees 12–14% of a grounded saucer — the fraction that peeks past the mound umbra at that slightly higher eye. Using it as the reveal would also show the clearing from the Lookout, which the puzzle does not want. Raising the Ferris camera another 10–20 m does not change the fractions (already 100% at y 20). A wider tree gap makes the Lookout and FarSide leaks worse (30° half-angle: Lookout 13.8%, FarSide 9.7%).

**Keep the saucer low and grounded.** A 1.5 m-tall body at y 5.70 already reads from the Lookout, apron, telescope, boardwalk and plaza (25–34%). The berm top is 5.20 m; anything that pokes over it is no longer hidden from the ground.

The layer does not wire a ride, a telescope hook, or any PUZZLES row. `SaucerSpot` is a marker only.

Stills (noon, fog off; a gold 15 m disk and a red 10 m disk are preview-only, not in the game). The Ferris-top and Lookout stills use a 10° lens so the 15 m clearing (about 3° across at 273 m) can be read; the camera positions are still (15.5, 20, −16) and the Lookout stand. The ground still is from the FarSide approach at (−90, 2.5, 5), the most open ground line before the berm. Mid-harbour ships were hidden in those three retakes so the peninsula itself is readable.

- `/workspace/harbour-blueprint/lighthouse_peninsula_overview_20261119.png`
- `/workspace/harbour-blueprint/lighthouse_peninsula_from_ferris_top_20261119.png`
- `/workspace/harbour-blueprint/lighthouse_peninsula_from_lookout_20261119.png`
- `/workspace/harbour-blueprint/lighthouse_peninsula_from_ground_20261119.png`

## Tests

- `test_peninsula_extension` — RESULT: PASS (toggle, apply/attach, existing peninsula / lighthouse / spit unchanged, seam, clearances, `SaucerSpot`, walkable clearing).
- `test_layout_v4` — RESULT: PASS
- `test_prop_dressing` — RESULT PASS (0 fails)
- `test_library_shore` — RESULT: PASS

## What this branch does not do

- Does not edit or move `NorthPeninsula`, the lighthouse, the spit, or any baked mesh.
- Does not touch draft PR #16, Pier 4, `carnival_pier.gd`, or `wildlife_dressing.gd`.
- No new imports, no Blender, nothing deleted.
- Not marked ready.
