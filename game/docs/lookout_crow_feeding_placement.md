# PROPOSED — Lookout crow-feeding spot (Brautigan + Arthur)

Status: **PROPOSED**. Draft PR only; needs CEC's own yes to merge. No landscape changes. No edits to `wildlife_dressing.gd`. Arthur adds the art finish (seed scatter / dish / perch) onto this branch. Whichever of Arthur's wildlife-path PR (#12, `cursor/wildlife-path-loops-57a7`) and this one lands second rebases.

Canon: CEC 2026-11-11 11:53 PM PT, own words — the Lookout is a crow-feeding spot; crow-feeding notes go into the game. Design: `lore/corvid-kinship-system-v42.md` and [PR #11](https://github.com/cecartworld/watcher-grey-harbour-assets/pull/11) (do not amend that PR). Nothing here is invented past that doc.

**The Lookout is an ADDITIONAL feeding spot.** Stage 1 teaching remains the Plaza fountain (P2.197). Feeding here works exactly like the Plaza: `I.birdseed` (never popcorn), counts toward `crows_taught` (3 different Days), then the once-a-Day `corvid_kin` +1 after `crows_taught` (P2.228). No new rule or reward.

Positions read from origin/main (PR #7 Vane is in; live Vane feet (−7.70, 12.69, 49.96) on `GH_COL_StairTopRamp`) plus Arthur's PR #12 loop (read only, not edited). Floor y is raycast at runtime: hotspot landed at **y = 12.98** (built Lookout floor y ≈ 13). Loop clearance at the hotspot is 0.62 m.

## Feeding spot (this PR)

| | x | y | z | yaw (deg) |
|---|---:|---:|---:|---:|
| **Hotspot / `LookoutCrowFeeding` origin** | **1.35** | floor (~13) | **51.22** | **170** |
| Player approach / stand (`walk_to`) | 1.15 | floor (~13) | 51.75 | 170 (faces seaward, toward the crow) |
| Crow home (staged, PR #12 first loop point) | 1.40 | floor, cliff band | 50.60 | 170 staged rest |
| Lookout bench (baked) | 0.79 | 13.27 | 52.59 | — |
| Flagpole (runtime prop) | 4.10 | 16.6 (free y) | 52.20 | 0 |
| Coin telescope | -9.00 | floor at the rail | 48.75 | 180 |
| Vane hint `NEAR_SCOPE` (PR #7) | -7.20 | 12.8 | 50.20 | 185 (actual feet snapped, ~1.78 m from the scope) |
| Stair top apron | -6.70 | 12.8 | 51.80 | — |
| Signpost | -3.90 | floor | 52.70 | 200 |
| Lookout shed (`GH_COL_LookoutShed`) | −2.57 (body x −3.95…−1.20) | 12.82–16.00 | 55.01 (body z 53.70…56.33) | door on the south face, toward the apron |
| Forest belt starts | — | — | 53.80 (barrier box starts ~52.85) | no-enter |

Yaw 170 matches the staged lookout crow rest and the harbour-facing convention used by the coin telescope (180) and Vane (185): 180 faces −z, seaward.

The spot sits just inland (+z) of the crow's home perch, on the Lookout boards, east of the bench and south of the walk along the bench line. It is not on the seaward rail itself, so the player does not stand on the cliff edge.

## What sits there (this PR vs Arthur)

This PR places only:

- Root `LookoutCrowFeeding` (attached from `GHNpcHooks.attach`, same pattern as `GHCoinTelescope`).
- Hotspot `Hook_lookout_crow_feeding` (size 0.9 × 1.3 × 0.9 m), clickable only when the Lookout is open (chain down / `lookout_unlocked`), same gate as the coin telescope.
- Child **`ArthurSeedDressingAnchor`** — empty `Node3D` at the hotspot origin. **Arthur parents the seed dish, seed scatter, and perch dressing here.** No seed-dish or perch meshes ship in this PR.
- An invisible `Marker3D` named `DebugMarker` under the anchor. No visible debug mesh.

## Crow loop (Arthur PR #12 — do not edit)

On PR #12 the lookout crow is a `GHWildlifePathFollow` named `LookoutCrow` in group `lookout_crow`, motion `glide` (speed 0.32 m/s, bob amp 0.26 m). It ping-pongs a short polyline. Home is the staged wildlife batch 1 spot; offsets are metres from that home (the fitter may shorten a point if a keep-out is hit):

| Point | x | z | notes |
|---|---:|---:|---|
| P0 home | 1.40 | 50.60 | feeding stop / rest |
| P1 | 2.12 | 50.30 | +0.72, −0.30 |
| P2 | 1.82 | 49.72 | +0.42, −0.88 (furthest seaward) |
| P3 | 1.30 | 50.15 | −0.10, −0.45 |

This PR looks the crow up by that name, then by the group, and returns null if neither is present (no crash). It never moves, reparents, or re-places the crow. The hotspot is ≥ 0.50 m off the designed polyline so a future dish at the anchor does not sit in the glide. The natural feeding dwell is P0 (home), inland of the loop's seaward legs. Arthur can treat P0 as the perch stop when he adds dressing.

## Keep-outs (radii)

All radii are on the XZ plane. The hotspot at (1.35, 51.22) clears each of these (distances checked in `test_lookout_crow_feeding.gd`).

| Keep-out | Centre (x, z) | Radius (m) | Why | Dist. from hotspot |
|---|---|---:|---|---|
| Vane at the coin telescope | `NEAR_SCOPE` (−7.2, 50.2), plus live snapped feet | **2.5** | Same clearance Arthur uses on PR #12; Vane's hotspot is 0.8 × 1.9 × 0.8 | ~8.6 m to the hint |
| Legacy Vane apron | `KEEPER_POS` (−2.4, 52.7) | **2.5** | PR #12 still rejects this pitch | ~4.0 m |
| Coin telescope | (−9.0, 48.75) | **1.6** | `GHPropDressing.KEEP_OUT` (Vane's own place-on-ground uses 1.35) | ~10.7 m |
| Stair top landing / apron | (−6.7, 51.8) | **2.4** | `GHPropDressing.KEEP_OUT`; Vane uses 2.0 | ~8.1 m |
| Switchback stairs (below) | (−10.0, 44.5) | 3.8 | Already in prop keep-outs; not on the platform | far |
| Lookout shed door | `GH_COL_LookoutShed` AABB x −3.95…−1.20, z 53.70…56.33, y 12.82…16.00 (centre −2.57, 55.01). Door on the **south face**, toward the apron, ~**(−2.57, 53.70)** | **1.8** | Baked shed is on the **north-west**, landward of the bench, not by the flagpole. Exterior only (R2.10a still out of scope). Measured in the headless smoke probe. | 4.5 m to the door; 3.6 m to the nearest corner |
| Flagpole | (4.1, 52.2) | **0.8** | Runtime flag prop | ~2.9 m |
| Signpost | (−3.9, 52.7) | **1.6** | Vane keep-out | ~5.5 m |
| Lookout bench | (0.79, 52.59) | **0.85** | Baked bench; do not seat the dish or the player on it | ~1.5 m |
| Walk path (stairs → apron → bench) | corridor along z ≈ 52.2–52.9, and the stair-top approach | **0.6** from that band | Leave the walk from the stairs to Vane, the shed door, and the bench clear | player stand is at z 51.75, just south of the band |
| Forest belt | z ≥ 53.8 (PR #12 also rejects crow z ≥ 53.5) | hard edge | `GHLookoutForest`, no-enter | hotspot z 51.22 |
| Crow glide loop | designed polyline P0–P3 | **0.50** | So the dish/perch does not sit in the glide | ≥ 0.50 m |

Player stand (1.15, 51.75) is a short step inland of the dish, off the bench, off the walk band, facing yaw 170 toward the crow and the harbour.

## What's stubbed vs wired

**Wired**

- Runtime layer `GHLookoutCrowFeeding`, attached from `GHNpcHooks.attach` after wildlife (so `LookoutCrow` is findable if PR #12 is already in the tree).
- Hotspot, gate, look line, walk-to, `ArthurSeedDressingAnchor`.
- Crow lookup by node name `LookoutCrow` or group `lookout_crow`, optional.
- Keep-out placement as above.

**Stubbed** (TODOs cite the beats; design is in PR #11)

- Plaza fountain feeding is **not in code** on origin/main (no `crows_taught` / `corvid_kin` writes, no `I.birdseed` Popochiu item — Dorcas' shelf lists birdseed at 8 tickets with `item: ""`). If a shared `try_feed` lands later (`GHCorvidKin`, `GHPlazaFountain`, or `res://game/layout/plaza_fountain.gd` / `corvid_kin.gd` / `crow_feeding.gd`), this hotspot will call it.
- Until then `try_feed("lookout")` returns a stub line and writes **no** state. Intended hook, once Inspira owns it: `LS.day()` and `LS.flags()` already exist and can hold `crows_taught`, a 3-Day teaching progress, `corvid_kin` 0–5, and the daily +1 cap. Do not invent those writes in this PR.
- `I.birdseed` (3 feeds). Never popcorn. Sources stay as designed: Cookie (P2.197), Mrs. Crumb (P2.227), prize shelf (P2.240), posy repay (P2.233).
- Everything else in the kinship doc (roof-crow count, bench gifts, Ebenezer, seed scatters, etc.) stays designed-not-built.

## Files

- `game/game/layout/lookout_crow_feeding.gd`
- `game/game/npc/npc_hooks.gd` (attach + verb route only)
- `game/tests/test_lookout_crow_feeding.gd`
- This note: `game/docs/lookout_crow_feeding_placement.md`

Headless check:

```
/workspace/tools/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path game -s res://tests/test_lookout_crow_feeding.gd
```

Eighth Channel stage remains locked. No Blender. No new mesh imports. Printify stays paused.
