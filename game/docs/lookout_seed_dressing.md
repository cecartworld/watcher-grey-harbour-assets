# Lookout seed dressing (Arthur)

Art only, under `ArthurSeedDressingAnchor` on Brautigan's Lookout crow-feeding hotspot. No feeding, kinship, inventory, or hotspot-script changes. `wildlife_dressing.gd`, the crow, the landscape, water, the piers, and the Eighth Channel stage are untouched.

The anchor is the dish. Local +Z is seaward (the hotspot already yaws 170). The crow rest from PR #12 is about 0.62 m that way, at (1.40, 50.60).

| Node | What |
|---|---|
| `SeedDish` / `SeedDishBed` / `SeedDishRim` | Shallow weathered tin, about 20 cm across. Primitives, archive grey-brown. |
| `SeedScatter` / `SeedHusks` | MultiMesh of tiny seed and husk boxes on the boards and in the tin. |
| `CrowPerch` (`PerchPost`, `PerchCap`, `PerchSplinter`) | Weathered wood stub just beside the crow rest, not in the dish. |
| `FallenFeathers` / `Feather_0..2` | The wildlife layer's `fallen-bird-feather-ffbc11.glb`, laid flat and inked black. A box quill is the fallback if that mesh will not load. |

The dish, scatter, and feathers stay at least 0.50 m off the designed glide. The perch is the P0 landing the placement note leaves for this pass: about 0.17 m beside the rest, so it does not sit in the crow mesh. Every piece stays clear of Vane, the coin telescope, the shed (door on the south face), the stair landing, the bench, the flagpole, the signpost, the walk band (z ≈ 52.2–52.9, plus 0.6 m), and the forest belt.

```
godot --headless --path game -s res://tests/test_lookout_seed_dressing.gd
```
