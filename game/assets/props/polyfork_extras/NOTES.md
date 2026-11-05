# Polyfork extras v1 — savepoint

Branch: `cursor/arthur-polyfork-extras-v1-ef57` (suggested name was `arthur-polyfork-extras-v1`).
Cut from `main`. **Do not merge.** CEC said yes to implement on a new branch; a merge still needs his later yes.

## What this layer is

A new runtime node, `PolyforkExtras_v1`, added from `GHNpcHooks.attach` after the existing Polyfork dressing. It only adds children. It does not move, reparent, replace, or re-dress the locked Eighth Channel stage (`GHPolyforkDressing` band stage at 44.8, 31.7, rot 166.4, banner included). It does not edit landscape meshes or colliders. The promenade bandstand asset was not imported.

These are background props, not Popochiu dialogue NPCs. No colliders, so they cannot block a walk route. One script, `GHPolyforkPathFollow`, drives every walker.

## Walkers

Shared Walk clip: `fisherman-in-waders-6dc25e.glb` (about 0.97 s, Mixamo-named bones). The other seven free LP files are the same skeleton with no clip of their own (lake-angler ships the same Walk; it is not a second system). The clip is retargeted by bone name. In-place hip motion is small, so the root node does the travel.

| Id | Where | Loop |
|---|---|---|
| fisherman_waders + hanga_roa | Boardwalk west fringe, either side of the deck centre (z 1.28 and 0.22, x -30 to -20.4) | Ping-pong. They meet mid-deck and face each other. |
| holidaymaker + slot_tourist | Boardwalk east fringe (x 6.6 to 13.8, same z split). Slot-tourist vertex colours are remixed toward murky grey / brown / blue; skin stays warm. | Ping-pong, same meet. |
| lake_angler | Main pier east rail fringe (x 1.05, z -4.4 to -14). Clear of the pier walk line (`abs(x) < 0.75`). | Ping-pong, no partner. |
| cove_trader + townswoman | Quay in front of the arcade, off the door (x -23.2 to -16, z 23.15 and 22.15). | Ping-pong, meet. |
| saloon_keeper | Plaza east of the tavern door (x 2.4 to 6.6, z 32.05). Door keep-out is untouched. The roof just south of this line is not used. | Ping-pong, no partner. |

While a pair chats, each shows one reversed line on a small billboard (`the tide` → `edit eht`, and similar). No voice. That is the whole "speak backwards" stub.

## Static props (MultiMesh, no shadows)

- Newspaper machines (CEC t224u: "Is this a newspaper machine?"), one mesh, nine instances. No colliders.
  - Tavern beach entrance: (1.55, 32.45), southeast of the door (−0.07, 34.1), outside the door keep-out and off the saloon keeper's loop.
  - Main pier landward rail: (1.25, −1.7), east fringe. The old mid-pier box at (−1.05, −8.6) is gone.
  - Middle pier landward rail: (−10.85, −2.05), east fringe.
  - Building pier landward rail: (−37.1, −2.4), about 2.5 m onto the pier and 1.15 m off the centre line.
  - Market Day: (13.2, 3.4) on the south edge of the market deck, not the aisle.
  - Kept: boardwalk west, boardwalk east, arcade front, Times front. None of those sit on a walker path.
- Two cargo crates on the boardwalk ends.
- One back-to-back promenade bench on the boardwalk between the two walker loops (x -16.5). Bollards and seafront lamps were already placed by `GHPolyforkDressing`, so they were not duplicated.

Anything the floor ray or a keep-out rejects is listed in `skipped` at runtime and simply is not spawned. The stage rectangle (x 39–51, z 26.5–37) is a hard skip.

## Preview

```
xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/preview_polyfork_extras.gd -- /tmp/polyfork-extras
```

Headless check:

```
godot --headless --path game -s res://tests/test_polyfork_extras.gd
```

## Small pirate ship (CEC t226u)

`small_ship` (`q_small_ship.glb` in `GHPropDressing`) was at (−16, −6, rot 60). After the height scale the hull reached about 7.2 m toward the middle pier, so crates and deck sat in the planks. It is now (−22.7, −10, rot 60): nearest corner about 2 m west of the rail (x −13.45), north corner about 1.5 m south of the boardwalk. Same water height. Not the Building-pier ship and not the Polyfork sloop. Landscape colliders and the stage were not edited.

## Open questions for CEC

- Quay pair walks just off the existing townsfolk lane (z 22.75). They have no colliders, so townsfolk and the player pass through them. If that reads as a crowd, pull them onto the boardwalk only.
- Backwards lines are silent Label3Ds. Drop them, or keep them, when you look.
- Slot-tourist remix is a vertex-colour lerp, not a repaint. If the shorts still read as modern, say so and we push the blue/green further.
- Newspaper front is still the stock paper. A Grey Harbour Times headline decal can wait.
- The locked stage mesh in this checkout is a Git LFS pointer (`band-stage-bf9117.glb`), so a local preview cannot draw the bandstand. The placement constant is unchanged and this layer does not build a replacement.
