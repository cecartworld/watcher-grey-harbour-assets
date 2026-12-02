# Lighthouse peninsula extension + saucer hollow (draft)

Brautigan runtime layer for CEC t315u (19 Nov 2026, relayed by Inspira, 3:14 PM UK time / 15:14 Europe/London): *"Make the land, the peninsula that the lighthouse is on, bigger. Create more land, so we have more land for the silversliver saucer to sit upon, a small clearing, where the trees are around it."*

Follow-ups on the same draft PR #21 (20 Nov 2026):

- **CEC t319u:** the SilverSliver must be tall enough for Valiant standing or seated inside with hull and dome — roughly **2.8–3.5 m tall** and **10–12 m wide**. The first landing's berm (top 5.20 m, floor 4.20 m) hid a grounded disk but leaked 25–34% of a 1.5 m body to Lookout, apron, boardwalk and plaza.
- **CEC t34u:** *"The land behind the light house should be connected to the same land as the light house."* The 19 Nov overview read as two blobs joined by a pinched dark-rock waist, with the saucer perched on a raised cake-like cylinder.

This replaces the B1 saucer options. CEC picked the Pier 4 wheel only. The MiddlePier wheel, earlier switched off in merged PRs #16 / #18, was removed on 2 Dec 2026 (CEC, 7:54 AM PT).

Layer `GHPeninsulaExtension` on `PeninsulaExtension`, attached from `layout_v3.apply` and `npc_hooks.attach` (idempotent). Toggle `GH_PENINSULA_EXT=0` off; default on. This PR stays a **draft** and is not marked ready.

`origin/main` (including merged PR #19, Great Gordo's Sweet Emporium) was absorbed with a regular merge (no rebase, no force-push). Both `GHGordoEmporium` and `GHPeninsulaExtension` apply/attach lines are kept.

## What was added (nothing existing was moved)

The existing `NorthPeninsula` (AABB x −166.48…−134.29, z −186.49…−152.51), the lighthouse at **LH4 (−150, −170)**, the eight v4 spit lobes, and all baked terrain are unchanged. New land is an additive cluster of overlapping irregular spheres using the same `res://game/look/peninsula.gdshader` material the spit already copies from the peninsula. Nothing is deleted or edited on the built lighthouse, apron, or mound; new lobes only layer onto the mound's back / side skirts and the west / seaward lip (0.37 m overlap at (−166, −186)).

The first landing used one large squashed pad and a raised floor at y 4.20, which read as a separate cake on a pinched neck. The 20 Nov rework fills that waist with overlapping grassy join lobes (tops ~5.2–6.1 m, matching the mound's grass cap) and a seaward shoreline fill, so the woods and the lighthouse sit on **one continuous headland**. A shallow Ferris-facing swale runs through the join as a gentle dip in the same turf palette — not a dark-rock trench and not a water cove.

The visual spit lobes have no walk collider; the existing walkable ground is the lighthouse mound (`LighthouseColliders` sphere). The new headland, hollow, and path have their own cylinder / box colliders (Jolt cannot take a non-uniform sphere scale). Stand tests: `SaucerSpot` y **1.55**, drift 0.00 m; joined headland at (−163, −190.2) y **5.20**, drift 0.00 m. A winding path drops from the west-inland join, around the seaward / west flank (off the Lookout and Ferris bearings), into the hollow; every step is walkable with a gentle slope.

## Growth direction and clearances (CEC t298u)

The new land sits **west and seaward** of the existing mound, along the Lookout-to-lighthouse line and past the tower, away from the town and every pier. Growing east or inland would have pulled a pier end closer than the existing floor. Distances use `min(old AABB, new pad disk)` — not a union AABB, which would invent empty ocean. The pad centre and radius are unchanged from the first landing, so the t298u table is unchanged.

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

## Hollow, ridge, saddle, and woods

The 15 m clearing is now a **natural wooded hollow**, not a raised pedestal. Floor y **1.55 m**, **3.40 m** above layout_v4 water (`WATER_Y` = −1.85). The peninsula shader's grass cap only reads above y 2, so the hollow floor uses a matching turf `StandardMaterial3D`. Sloped earthen / grassy terrace rings rise to the plateau at **5.20 m**. A wooded ridge on the Lookout / town / lighthouse-apron arc tops out at **8.20 m** (8.55 m on the Lookout bearing).

The Pier 4 Ferris-top camera and the Lookout stand are only **11.8°** apart in azimuth from the hollow (Ferris 44.6°, Lookout 32.8°; boardwalk 39.8° sits in the same band). A yaw gap wide enough to show a full 12 m disk from the wheel would also open the Lookout, so the reveal is a **height-discriminating saddle**: a shallow swale along the Ferris bearing, capped at about **3.15–3.85 m** (`SADDLE_TOP` 3.70 m, half-angle 10°), under the wheel-top line of sight and below a 3.5 m saucer crown (floor + 3.50 = 5.05 m). High join lobes sit to either side so the headland stays continuous. The entry path is routed around the west / seaward flank so it does not fill that notch.

Woods are the same primitive MultiMesh pines and bushes `LookoutForest` uses (cone crowns, trunk cylinders, seed 31519, no new imports), planted irregularly with jittered scales (about 2.1–5.4), random gaps, and denser / taller trees on the Lookout and FarSide flanks — not a uniform picket ring. Any tree whose crown would intersect the Ferris-top frustum to a 12 × 3.5 m envelope is skipped. `SaucerSpot` is a `Marker3D` at the hollow centre; there is no saucer mesh and no puzzle code.

| | |
| --- | --- |
| `SaucerSpot` world | **(−176.00, 1.55, −210.40)** |
| Clearing diameter | 15 m |
| Pad centre / radius | (−176.0, −210.4) / 26 m |
| Floor / plateau / ridge / saddle | 1.55 m / 5.20 m / 8.20 m / 3.70 m |
| Water / freeboard | −1.85 m / 3.40 m |
| Design saucer | 10–12 m wide, 3.0–3.5 m tall |

## Puzzle check for Inspira (20 Nov 2026)

Measured 20 Nov 2026 with `LookoutForest` and `LookoutForestBarrier` attached (`GHNpcHooks.attach`; `demo_world` does not call this on its own), plus the new berm, ridge, saddle, and woods. The Ferris-top camera was rebuilt from coordinates at **(15.5, 20.0, −16.0)** — there is no `Pier4_FerrisTop_Camera` on this branch, and draft PR #16 was not opened. Method: physics rays (collision mask 1, 0.6 m slack) plus analytical pine-crown cones.

Two envelopes were measured at **10 m and 12 m** wide, heights **2.8 / 3.0 / 3.5 m**:

- **cyl** — conservative full-height cylinder (worst case).
- **dome** — realistic hull + dome (the Valiant-scale profile).

Distance: Ferris top to `SaucerSpot` is **272.9 m** xz. Lookout to `SaucerSpot` is **308.3 m** xz. The Lookout–lighthouse–clearing line still goes through the tower; the Ferris line misses the tower by about 10 m and uses the swale. From the Ferris-top camera, both the mid-body and the 3.5 m crown of a centred saucer are physics-clear.

| Envelope | Ferris top | Lookout | Telescope | Lookout apron | LH apron | Boardwalk | Plaza | Beach |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| cyl 10 × 2.8 m | 37.9% | 3.9% | 7.8% | 2.9% | 16.5% | 7.8% | 0.0% | 0.0% |
| dome 10 × 2.8 m | 23.9% | **0.0%** | **0.0%** | **0.0%** | **0.0%** | 3.1% | **0.0%** | **0.0%** |
| cyl 10 × 3.0 m | 40.8% | 11.7% | 12.6% | 11.7% | 16.5% | 7.8% | 0.0% | 0.0% |
| dome 10 × 3.0 m | 26.4% | **0.0%** | **0.0%** | **0.0%** | **0.0%** | 4.3% | **0.0%** | **0.0%** |
| cyl 10 × 3.5 m | 40.8% | 15.5% | 14.6% | 16.5% | 18.4% | 7.8% | 8.7% | 0.0% |
| dome 10 × 3.5 m | 30.1% | **0.0%** | **0.0%** | **0.0%** | 1.2% | 5.5% | **0.0%** | **0.0%** |
| cyl 12 × 2.8 m | 34.0% | 4.9% | 9.7% | 4.9% | 18.4% | 3.9% | 0.0% | 0.0% |
| dome 12 × 2.8 m | 23.3% | **0.0%** | **0.0%** | **0.0%** | 2.5% | 3.7% | **0.0%** | **0.0%** |
| cyl 12 × 3.0 m | 35.0% | 11.7% | 14.6% | 11.7% | 18.4% | 3.9% | 0.0% | 0.0% |
| dome 12 × 3.0 m | 24.5% | **0.0%** | **0.0%** | **0.0%** | 3.1% | 4.3% | **0.0%** | **0.0%** |
| cyl 12 × 3.5 m | 36.9% | 17.5% | 18.4% | 18.4% | 20.4% | 3.9% | 6.8% | 0.0% |
| dome 12 × 3.5 m | **28.2%** | **0.0%** | **0.0%** | **0.0%** | 4.9% | 5.5% | **0.0%** | **0.0%** |

Other ground viewpoints (arcade door, west quay, Pier 3 mid, Pier 5 / FarSide approach, Pier 4 root) were also ray-checked at the 12 × 3.5 m centre: first hits are lighthouse colliders, the new land, or harbour props — not a clear line to mid-body or crown.

**A realistic 3.0–3.5 m hull+dome meets the puzzle.** From the Pier 4 Ferris top the crown reads clearly down the saddle (centre mid-body and top are both clear; 28–30% of a 10–12 m dome, the edges staying behind the swale walls). From Lookout, the coin telescope, and the Lookout apron it is **0%** at every measured height. Plaza and beach are **0%**. The lighthouse apron and the boardwalk show a small residual glint on the tallest dome (about 1–5.5%): the boardwalk sits only 4.8° off the Ferris bearing, so a wider or higher saddle that pushed Ferris toward 100% of the disk would also open Lookout and the ground. The conservative full-height cylinder at 3.5 m does leak 15–20% to Lookout — that envelope is worse than the Valiant-scale hull+dome, and is why the dome numbers are the design target.

**The coin telescope cannot be the reveal.** It still lives at the Lookout rail (`TELESCOPE_EYE` (−9.0, 14.8, 48.2)), on nearly the same azimuth as Lookout. It is 0% on the realistic dome (the ridge hides it) and would also show the clearing from the Lookout if the saddle were opened toward that band.

The layer does not wire a ride, a telescope hook, or any PUZZLES row. `SaucerSpot` is a marker only.

Stills (noon, fog off, mid-harbour ships hidden so the peninsula is readable). The Ferris-top and Lookout stills use a 10° lens so the 15 m clearing (about 3° across at 273 m) can be read; the camera positions are still (15.5, 20, −16) and the Lookout stand. The ground still is from the FarSide approach at (−90, 2.5, 5). A preview-only 12 × 3.5 m hull+dome stand-in is in the stills only, not in the game layer.

- `/workspace/harbour-blueprint/lighthouse_peninsula_tall_overview_20261120.png`
- `/workspace/harbour-blueprint/lighthouse_peninsula_tall_from_ferris_top_20261120.png`
- `/workspace/harbour-blueprint/lighthouse_peninsula_tall_from_lookout_20261120.png`
- `/workspace/harbour-blueprint/lighthouse_peninsula_tall_from_ground_20261120.png`
- `/workspace/harbour-blueprint/lighthouse_peninsula_tall_hollow_close_20261120.png`

The 19 Nov stills (`lighthouse_peninsula_*_20261119.png`) show the earlier pinched waist and cake clearing, and are superseded.

**Visual confirmation of the 20 Nov overview:** the land behind the lighthouse now reads as one continuous headland, not two blobs. The pinched dark-rock waist and water coves of the 19 Nov overview are gone; grassy turf and rocky flanks run from the mound's back skirts into the wooded land, in the same palette and a similar slope. The saucer sits down in a natural wooded hollow (sloped berms, irregular pines of mixed height) rather than on a raised cake-like cylinder. A shallow grassy swale remains on the Ferris bearing so the wheel can see the crown; it is a dip in the same turf, not a trench to the water. From the Ferris-top still the silver dome is visible in that notch, just to the seaward side of the tower; from Lookout and from the FarSide approach the saucer is hidden.

## Tests

- `test_peninsula_extension` — RESULT: PASS (toggle, apply/attach, existing peninsula / lighthouse / spit unchanged, seam, t298u clearances, `SaucerSpot` on the hollow floor, walkable hollow, walkable joined headland, winding path, ridge / saddle / freeboard).
- `test_layout_v3` — RESULT: PASS
- `test_npc_hooks` — RESULT: PASS
- `test_layout_v4` — RESULT: PASS
- `test_prop_dressing` — RESULT PASS (0 fails)
- `test_library_shore` — RESULT: PASS

## What this branch does not do

- Does not edit or move `NorthPeninsula`, the lighthouse, the spit, or any baked mesh.
- Did not touch Pier 4 or `wildlife_dressing.gd` while this layer was drafted. `carnival_pier.gd` (the MiddlePier wheel) was later removed, CEC 2 Dec 2026.
- No new imports, no Blender, nothing deleted.
- Not marked ready.
