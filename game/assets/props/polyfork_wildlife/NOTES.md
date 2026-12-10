# Polyfork wildlife batch 1

CEC 2026-11-10, his words: "We can merge Arthur's wildlife batch into Godot".

Background / ambient / props only. Interactive NPCs stay Archives. Layer only: `GHWildlifeDressing` adds `WildlifeDressing_v1`. It does not edit landscape meshes, colliders, `prop_dressing.gd`, cloth, shop interiors, Arcade, or the locked Eighth Channel stage (44.8, 31.7).

Match sheet status was STAGED (2026-11-05). This pass imports that staged set and nothing else.

## Status

**IMPORTED 2026-11-10.** Core 10 + optional feather, duck, clam, anemone, urchin. Hold remains: whale, lobster creature, stork, gull, dragons, dinos, sea turtle. Crow is the corvid stand-in; a raven kitbash was not done. The Librarian stays the Archives sculpt. The octopus here is a scale reference on the library approach. Moon jellyfish are a Jelly Joy echo in the harbour fog. They do not label or explain the sea lab.

`blue-leg-hermit-crab-ce7b41.glb` is byte-identical to `hermit-crab-base.glb` on the CDN (same etag). Both files are in the project. They are two rock-pool instances, not a recolour.

## Where

| Id | Use | Spots (x, z) |
|---|---|---|
| shore_crab | Bureau / beach crawl extras | Open beach sand 29.8, 25.0 and 33.8, 24.2 (clear of the net shed and the screen) |
| reef_crab | Beach / Market Day extra | Market deck lip 13.4, 4.2 (on the deck, not the awning) |
| hermit_crab | Rock-pool ambient | Shore shoulders 24.4, 17.4 and 21.4, 13.3 |
| blue_leg_hermit | Same, upper pool | 27.4, 21.2 |
| crow | Corvid stand-in | Lookout plateau 1.4, 50.6 (clear of Vane) |
| pigeon | Stork mail queue background | In front of the beach bench, 36.8, 29.6 and 37.65, 29.3 |
| earthworm | Worm-diggers prop | Bureau beach sand 30.6, 23.0 and 34.4, 25.0 |
| frog | Frog-rain ambient | Open beach 31.2, 24.4 / 32.4, 23.2 / 30.4, 22.8 |
| moon_jellyfish | Jelly Joy echo / fog | Open water 4.2, -15.5 / -5.5, -14.0 / 16.5, -18.0 at y -1.85 (clear of the ocean buoys) |
| octopus | Librarian scale-ref only | Library shore 15.4, 9.6 (outside the library keep-out) |
| feather | Lookout / pier dress | Lookout 2.8, 51.15 and boardwalk edge by the main pier 4.2, -0.6 |
| duck | Waterline | Shore shoulder 25.2, 16.6 |
| giant_clam / sea_anemone / sea_urchin | Rock-pool dress | 22.8, 15.6 / 19.2, 11.6 / 18.2, 9.6 and 26.6, 19.6 |

Anything the floor ray, a water hit, a keep-out, the stage rectangle, or an overlap rejects is listed in `skipped` and is not spawned.

## Paths

Mobile creatures (crabs, hermits, frogs, worms, jellyfish, the duck, the octopus, the pigeons, the lookout crow) are individual nodes. Each ping-pongs a short polyline centred on the staged spot: a transform plus a bob (scuttle, hop, wriggle, drift, glide, waddle). No skeletal walk, no speech, no feeding or friendship. Giant clam, sea anemone, sea urchin, and fallen feathers stay on the MultiMesh layer and do not move.

Loops stay off the Eighth Channel stage (x 39–51, z 26.5–37), off prop keep-outs, and clear of Vane (lookout scope and apron), Pages' table, Ingrid's wander, Old Tobias's pail, and the ocean buoys for the jellyfish.

The lookout crow mover is named `LookoutCrow` and is in the group `lookout_crow`.

## Check

```
godot --headless --path game -s res://tests/test_wildlife_path.gd
godot --headless --path game -s res://tests/test_wildlife_dressing.gd
```

Stills (the preview scrubs the loops, then freezes them). Look at `09_lookout_crow`, `01_bureau_crabs` / `04_frog_rain`, `08_jelly_fog` / `06_waterline_duck`, and `03_mail_pigeons`:

```
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/preview_wildlife_dressing.gd -- /tmp/wildlife
```
