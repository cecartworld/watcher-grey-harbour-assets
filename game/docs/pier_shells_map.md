# Pier shells for Piers 1–5 (Brautigan)

**Status: PROPOSED until CEC confirms.** Draft only. **Needs CEC's own yes to merge.** Arthur dresses later; this branch is shells and empty markers only.

**Puzzle split and per-pier prop list (Inspira, PROPOSED, not canon until CEC says yes):**
[`/workspace/watcher-grey-harbour/savepoints/inspira_pier_rebalance_PROPOSED_20261112.md`](/workspace/watcher-grey-harbour/savepoints/inspira_pier_rebalance_PROPOSED_20261112.md)
(that file lives outside this repo; it is not copied here and was not edited).

Layer: `game/game/layout/pier_shells.gd`, class `GHPierShells`. Applied at the end of `GHLayoutV3.apply` (after `GHLayoutV4`) and again, idempotently, from `GHNpcHooks.attach`. Disable with env `GH_PIER_SHELLS=0`. No new mesh imports. `main.tscn`, GLBs, the baked landscape, the Eighth Channel stage, `wildlife_dressing.gd`, and the Lookout crow-feeding files from PR #12 / #13 are not touched.

---

## CEC layout rules (1:08 AM PT, 12 Nov 2026, America/Los_Angeles)

His words, via Inspira: the boardwalk may stretch farther down the beach, and pier extensions can leave from it; no pier should be closer to the lighthouse peninsula; the lighthouse should not be close to the PSY-CORP Sealab rig; no pier end should be close to the Sealab.

Live positions measured in the running project (`origin/main` `a84fde73`, `demo_world` after `GHLayoutV4.apply`) on 12 Nov 2026:

| Landmark | Live XZ (Godot) | Notes |
|---|---|---|
| Lighthouse (`GH_LHTower` centre / `LH4`) | **−150.0, −170.0** | Northwest spit. Peninsula AABB x −166.48..−134.29, z −186.49..−152.51 (node pos −137.5, −123). **Not moved.** |
| PSY-CORP Sealab rig (`PsyCorpRig` `_rig` / `RIG4`) | **−10.0, −470.0** | Far south on the horizon (beacon ~−10, −474). Main prints a pre-move place; the live `_rig` is at `RIG4`. **Not moved.** |
| Lighthouse to rig (XZ) | **331.1 m** | Already far apart. This work does not move either. |

Along the beach / quay, **away from the lighthouse is east (+X)**. The present boardwalk already runs x −44 to **+16** at z 0.8. The east beach continues past that (Bureau ~36.5, 30.6), but the locked **Eighth Channel stage** (x 39–51, z 26.5–37, landward) is a keep-out. No new geometry was placed in that box.

**Boardwalk extension:** not built. Pier 4 at reserved `PIER_SLOT_E1` and the Pier 5 slipway (and every new boat slot) are already farther from the lighthouse, the peninsula, and the rig than the closest *existing* pier ends, so there was no need to slide Pier 4 or Pier 5 down-beach. Inspira notes that Brautigan *may* slide them along an extended boardwalk after a CEC yes; that pick is still open and is not done here.

---

## Clearance table (XZ metres)

"Existing" ends are the live `GHLayoutV4` / `piers_berths.json` seaward tips, including the look-only Cave and Far-side piers (not numbered). Closest existing: **FarSidePier** to the lighthouse / peninsula, **PierMain** to the rig.

| End or slot | XZ | To lighthouse | To peninsula AABB | To Sealab rig | Kind |
|---|---|---:|---:|---:|---|
| BuildingPier (Pier 1) end | −50.0, −33.0 | 169.6 | 146.2 | 438.8 | existing, playable |
| MiddlePier (Pier 2) end | −12.0, −26.0 | 199.4 | 176.0 | 444.0 | existing, playable |
| PierMain (Pier 3) end | 0.0, −46.0 | 194.6 | 171.4 | 424.1 | existing, playable (**closest to the rig**) |
| CavePier end | −76.0, 0.8 | 186.1 | 164.0 | 475.4 | existing, look-only |
| FarSidePier end | −108.0, −10.0 | 165.4 | 144.9 | 470.3 | existing, look-only (**closest to the lighthouse / peninsula**) |
| **Pier 4 E1 end** | 15.5, −4.03 | **234.4** | **210.9** | **466.7** | **new deck** (farther than the closest existing on all three) |
| Pier 5 slipway | −42.0, 13.59 | 213.0 | 190.0 | 484.6 | existing slipway, no new jetty |
| Pier1_BoatSlot_A / B | −36.23, −11.83 / −40.43, −20.90 | 194.8 / 185.0 | 171.5 / 161.6 | 458.9 / 450.1 | proposed mooring, harbour side of BuildingPier (not the ship end) |
| Pier2_BoatSlot_A / B | −8.40, −9.24 / −8.40, −16.35 | 214.2 / 208.9 | 190.7 / 185.4 | 460.8 / 453.7 | east of MiddlePier, clear of the Sea Scorpions boat at (−21.39, −10) |
| Pier3_BoatSlot_A / B | 3.60, −13.76 / 3.60, −27.40 | 219.1 / 209.6 | 195.6 / 186.2 | 456.4 / 442.8 | east of PierMain, seaward of the Market |
| Pier4_BoatSlot_A / B | 19.10, 10.97 / 19.10, −1.03 | 247.7 / 239.1 | 224.2 / 215.6 | 481.8 / 469.9 | east of E1, away from the Market |
| Pier5_BoatSlot_A / B | −45.60, 10.23 / −45.60, 6.40 | 208.3 / 205.0 | 185.3 / 182.0 | 481.6 / 477.7 | west of the slipway, north of the boardwalk |

Smoke test asserts that no new pier end and no boat slot is closer to the rig, the lighthouse, or the peninsula than the closest existing pier end.

---

## Mapping (PUZZLES 1–5 ↔ live geometry)

Numbers follow `game/PUZZLES.md` (canon v7), not the older west→east labels in `SCOPE.md` or the `layout_v4.gd` header comments.

| PUZZLES # | Identity (Inspira, PROPOSED) | Live geometry | What this branch builds | Walkable? |
|---|---|---|---|---|
| **Pier 1** | Arrival and messages | Existing runtime **BuildingPier**, landward (−35.0, −0.6) to seaward (−50.0, −33.0), near reserved `PIER_SLOT_W2` (x −33.5, 9 m, unused as a deck). Large ship moored off the end (`SHIP_HOME` −62, −48). | **Reused.** No new W2 deck (it would duplicate). `Pier1_Anchors` + `PIER 1` sign. | Yes (already `playable` in `GHLayoutV4`) |
| **Pier 2** | Work | Existing runtime **MiddlePier**, x −12, z −0.6 to −26. Barrel ship / Sea Scorpions stay at (−21.39, −10), CEC-locked. `PIER_SLOT_W1` (x −18, 24 m) is left as marker `UnusedSlot_W1` only. | **Reused.** Header comments on layout v4 still say "visible only", but the `PIERS` row and `test_layout_v4` already have `walk = true`. No walkability fix needed. `Pier2_Anchors` + `PIER 2` sign. | Yes (confirmed in code and by standing the player at (−12, −20)) |
| **Pier 3** | Civic hub | **PierMain** (0, 16) to (0, −46) + Market (x 1.39–13.7, z 2.7–9.3, raised +0.35) + shack + library. Unchanged. | **No deck work.** `Pier3_Anchors` holds only approach / mooring markers + a `PIER 3` sign. | Yes (already) |
| **Pier 4** | Leisure by day, eerie at night | **New** runtime deck at reserved **`PIER_SLOT_E1`**: root (15.5, 15.97) on the sea wall / quay, end (15.5, −4.03), 20 m, tying into the boardwalk east end (z 0.8, x to +16). Same `GH_PierDeck` / `GH_PierPosts` clone as Building/Middle (`GHLayoutV4.build_pier`). | **The one new deck**, walk colliders, boardwalk rail gap at x 14.05–16.95 (east end cap opened), `Pier4_Anchors` + `PIER 4` sign. **No E1 shift** (see clearance below). Copper Ferris is a hidden/PROPOSED marker only; `carnival_pier.gd` still builds on Middle and stays Act 3 hidden. | Yes (new) |
| **Pier 5** | Craft and departure | Existing **boathouse slipway** (−42.0, −0.38, 13.59), zone 16 (x −46.1..−37.8, z 3..17.7). | **Anchors only.** A short jetty off the slipway end would clip the boardwalk (z 0.8, west end x −44) and crowd BuildingPier (x −35..−50). `Pier5_Anchors` + `PIER 5` sign. Canoe launch aims into the harbour short of the boardwalk, not at the Sealab or the lighthouse peninsula. | Slipway already in the baked town; no new deck |
| — | Look-only scenery | CavePier (−44, 0.8) → (−76, 0.8); FarSidePier (−88, 0.0) → (−108, −10) | **Untouched**, not numbered. | No |

### Pier 4 clearance vs neighbours (no shift)

| Neighbour | Live footprint | Result |
|---|---|---|
| Market | x 1.39–13.70, z 2.70–9.30, y +0.35 | West rail of E1 at x **14.05**. Gap **0.35 m**. Fits; no shift. |
| Times box (Market south) | (13.2, 3.4) | West of the gap, on the Market. Clear. |
| Times porch / door | door AABB x 14.52–15.84, z 26.05–26.52 | Landward of the sea wall root (z 15.97) by ~10 m. Clear. |
| Coal shed (`GH_COL_CoalShed`) | ~16.9, 38.17 (Vane's stilt house) | Far inland. Clear. |

---

## Open clashes (not resolved on this branch)

Inspira flags these for a CEC pick before props are locked to a deck:

- The live dial-out booth (`pier_booth.gd`) is still on **PierMain** (~−0.9, −1.6), not on Pier 1. `Pier1_Anchors/Booth` is a **PROPOSED** second-booth (or move) marker only.
- The live Halt hatch (`GHHaltDepot`, `HATCH_POS` 0.2, −4.6) is still on **PierMain**. `HaltHatchProposed` on Pier 1 is a marker only; the hatch is not moved.
- The live copper Ferris (`carnival_pier.gd`) is still coded on **MiddlePier** and stays hidden until Act 3. `FerrisSlot` / `TicketBooth` on Pier 4 are markers only.
- Pier 1 in this mapping is the **BuildingPier** (ship dock) used as the arrival/messages stand-in. Inspira notes a new arrival pier, distinct from the ship dock, as an alternate pick.

---

## Puzzles that move (Inspira, only these four, PROPOSED)

| Id | From | To (anchor) |
|---|---|---|
| **P2.45** Evidence Polaroid | Beach (also already names Piers 2 and 4) | Pier 4 `EvidencePolaroid` (seaward rail) |
| **P2.120** Minstrel clue songs | Beach / Tavern | Pier 4 `Minstrels` / `BarrelOrgan` (they may still walk to the Tavern door) |
| **P2.251** Merriweather `I.old_bottle` **find** | "Pier 3" | Pier 5 `TideLineBottle`. **Show** it to the waltzing couple still on Pier 3. |
| **P2.43** Finkman's spectacles pitch | "any pier / beach / Market" | Pier 2 `FinkmanSpectacles` (work crowd at the crates) |

No `PUZZLES.md` edit in this PR.

---

## Anchor names and positions

All dressing anchors are empty `Marker3D` nodes under `PierN_Anchors`. **No meshes, no imports.** Arthur places buildings and props later, from the shortlists cited in Inspira's §8. Positions are Godot world XZ, deck y 0 unless noted. **PROPOSED** until CEC confirms.

Boat slots sit in the water on the harbour / open-water side of each deck (east, except Pier 5 which uses the west water so it does not crowd BuildingPier / the boardwalk). They respect the same lighthouse / peninsula / Sealab clearance as the new pier ends. Dockworker markers sit on the deck by those slots. **Dockworkers are Polyfork background NPCs who talk weather and news** (extras only, no dialogue authored here).

Shared at each approach (already in the shortlists / on main): `NewspaperBox`, `DockLantern`, `MooringBollard`, `Lifebuoy`.

### Pier 1 — `Pier1_Anchors` (BuildingPier)

| Anchor | XZ | Role |
|---|---|---|
| `Booth` | −36.20, −3.19 | PROPOSED dial-out booth (R2.01). Live booth stays on Pier 3 until CEC picks. |
| `MoonPhone` | −37.38, −3.83 | P2.191–192 Moon telephone, beside the booth approach. |
| `FerryStage` | −37.70, −6.43 | P2.131 ferry arrival planks. |
| `Tender` | −35.03, −9.24 | Look-only tender, harbour side, not aimed at the Sealab. |
| `CoffeeBench` | −39.20, −9.67 | Coffee-Headed Man / Rookbys. |
| `HaltHatchProposed` | −37.10, −5.14 | PROPOSED only. Live hatch stays on PierMain. |
| `PlatformBarrow` | −40.25, −11.94 | Approach barrow. |
| `SteamRacer` | −41.30, −14.21 | Rope-off slot; wave-gated. |
| `End` | −47.90, −28.46 | Seaward stand, short of the moored large ship. |
| `NewspaperBox` | −36.64, −1.41 | Shared approach. |
| `DockLantern` | −34.56, −2.38 | Shared approach. |
| `MooringBollard` | −35.71, −4.99 | Shared. |
| `Lifebuoy` | −36.31, −6.29 | Shared. |
| `Pier1_BoatSlot_A` | −36.23, −11.83 | Mooring, harbour side. |
| `Pier1_Dockworker_A` | −38.73, −10.68 | On deck by slot A. |
| `Pier1_BoatSlot_B` | −40.43, −20.90 | Mooring, harbour side, not the ship end. |
| `Pier1_Dockworker_B` | −42.93, −19.75 | On deck by slot B. |

### Pier 2 — `Pier2_Anchors` (MiddlePier)

| Anchor | XZ | Role |
|---|---|---|
| `FinkmanSpectacles` | −12.00, −5.68 | **P2.43** (moved here, PROPOSED). |
| `CrateStack` | −12.00, −6.19 | Work stacks (Gideon / Clementine, crate gossip). |
| `HumanfishBucket` | −12.70, −7.20 | P2.140 silver bucket, behind the crates. |
| `GoodsShed` | −14.40, −8.73 | Layer beside the deck, not a rebuild of Warehouse No. 3. |
| `CargoCrane` | −9.80, −10.76 | Dock crane, east side. |
| `NetPiles` | −12.00, −13.30 | Nets / drying racks. |
| `CellarHatch` | −12.00, −14.57 | R2.13c fish cellar. |
| `TourSloop` | −7.20, −18.38 | Off the east side, well short of the Sealab. |
| `Fishermen` | −12.00, −23.46 | End of the pier. |
| `NewspaperBox` | −13.15, −1.87 | Shared approach. |
| `DockLantern` | −10.85, −1.87 | Shared approach. |
| `MooringBollard` | −10.80, −3.90 | Shared. |
| `Lifebuoy` | −10.80, −4.92 | Shared. |
| `Pier2_BoatSlot_A` | −8.40, −9.24 | East mooring, clear of Sea Scorpions. |
| `Pier2_Dockworker_A` | −11.15, −9.24 | On deck by slot A. |
| `Pier2_BoatSlot_B` | −8.40, −16.35 | East mooring. |
| `Pier2_Dockworker_B` | −11.15, −16.35 | On deck by slot B. |

### Pier 3 — `Pier3_Anchors` (PierMain + Market, deck unchanged)

| Anchor | XZ | Role |
|---|---|---|
| `NewspaperBox` | −1.15, 13.52 | Quay approach, landward of the Market. |
| `DockLantern` | 1.15, 13.52 | Shared approach. |
| `MooringBollard` | 1.20, 8.56 | East rail, just west of the Market edge. |
| `Lifebuoy` | 1.20, 6.08 | Shared. |
| `Pier3_BoatSlot_A` | 3.60, −13.76 | East mooring, seaward of Market / boardwalk. |
| `Pier3_Dockworker_A` | 0.85, −13.76 | On deck by slot A. |
| `Pier3_BoatSlot_B` | 3.60, −27.40 | East mooring, short of the pier end / Sealab. |
| `Pier3_Dockworker_B` | 0.85, −27.40 | On deck by slot B. |

### Pier 4 — `Pier4_Anchors` (new E1 deck)

| Anchor | XZ | Role |
|---|---|---|
| `StorkLanding` | 15.50, 12.37 | Stork mailman lands on a non-crowded pier (CEC). |
| `PromenadeShelter` | 15.50, 11.57 | Leisure shelter. |
| `PromenadeBench` | 15.50, 9.97 | Promenade bench. |
| `Minstrels` | 15.50, 8.77 | **P2.120** usual pitch. |
| `BarrelOrgan` | 16.20, 8.37 | Minstrel cart, muted palette later. |
| `NightLanternLine` | 15.50, 4.97 | P2.129 unicyclist (night). |
| `TicketBooth` | 15.50, 1.17 | PROPOSED carnival ticket booth. Act 3, hidden. |
| `FerrisSlot` | 15.50, −0.43 | PROPOSED copper Ferris (P2.137). Not built; code still on Middle. Act 3, hidden. |
| `EvidencePolaroid` | 16.70, −1.63 | **P2.45** seaward rail. |
| `NellMotor` | 15.50, −2.03 | P2.144 night motor. |
| `Fishermen` | 15.50, −2.43 | End of the short deck. |
| `NewspaperBox` | 14.35, 14.37 | Shared approach by the quay. |
| `DockLantern` | 16.65, 14.37 | Shared approach. |
| `MooringBollard` | 16.70, 12.77 | Shared. |
| `Lifebuoy` | 16.70, 11.97 | Shared. |
| `Pier4_BoatSlot_A` | 19.10, 10.97 | East mooring, landward of the boardwalk. |
| `Pier4_Dockworker_A` | 16.35, 10.97 | On deck by slot A. |
| `Pier4_BoatSlot_B` | 19.10, −1.03 | East mooring, seaward, short of the Sealab. |
| `Pier4_Dockworker_B` | 16.35, −1.03 | On deck by slot B. |

### Pier 5 — `Pier5_Anchors` (boathouse slipway)

| Anchor | XZ | Role |
|---|---|---|
| `Slipway` | −42.00, 13.59 (y −0.38) | Existing slip. |
| `BoatShed` | −39.80, 15.00 | Layer only, not a rebuild of the baked boathouse. |
| `Fishermen` | −42.00, 10.50 | Craft / departure crowd (P2.135). |
| `Rowboat` | −44.40, 9.50 | Wooden rowboat / dinghy dressing. |
| `CanoeLaunch` | −42.00, 8.50 | P2.20 / P2.71 / P3.11b. Aims into the harbour, short of the boardwalk — not at the Sealab or the spit. |
| `Dinghy` | −45.20, 7.50 | Second small boat, west water. |
| `KelpPiles` | −40.40, 7.00 | P2.141 dressing. |
| `BarnacledBeams` | −42.00, 6.50 | P2.15 Groten hotspot. |
| `TideLineBottle` | −43.60, 5.20 | **P2.251 find** (payoff still on Pier 3). |
| `NewspaperBox` | −43.15, 15.52 | Shared approach. |
| `DockLantern` | −40.85, 15.52 | Shared approach. |
| `MooringBollard` | −40.80, 15.33 | Shared. |
| `Lifebuoy` | −40.80, 15.23 | Shared. |
| `Pier5_BoatSlot_A` | −45.60, 10.23 | West mooring, north of the boardwalk. |
| `Pier5_Dockworker_A` | −42.85, 10.23 | On the slip / walk by slot A. |
| `Pier5_BoatSlot_B` | −45.60, 6.40 | West mooring, still north of the boardwalk (z 0.8). |
| `Pier5_Dockworker_B` | −42.85, 6.40 | On the walk by slot B. |

Also under `PierShells`: `UnusedSlot_W1` at (−18.0, 15.97), and `Sign_Pier1`…`Sign_Pier5` (small dark plank + `Label3D` reading `PIER 1`…`PIER 5` only).

---

## What this branch does not do

- No merge, no "ready for review" mark.
- No deletions, no Blender, no new meshes or imports.
- No edits to `main.tscn`, any GLB, the baked landscape, `wildlife_dressing.gd`, or Lookout crow-feeding files from PR #12 / #13.
- Eighth Channel stage stays locked.
- Cave pier and Far-side pier stay look-only and un-numbered.
- The copper Ferris / carnival is not shown and is not moved in code.
- Inspira's savepoint is not edited; `PUZZLES.md` is not edited.
