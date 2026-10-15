# Grey Harbour: Tavern stairs, the Times headline, the press man, storefront glass (8 Oct 2026, PT)

These notes cover CEC's feedback on `harbour_tour_walkins.mp4`. Everything here was done at runtime in our own
scripts. No Ops GLB was edited, and none of Cornelius's files were touched. No voice was recorded.

## 1. Tavern stairs are open (CRITICAL)

### What blocked them
Ops' v4 Tavern closed the flight on purpose ("roped off with a PRIVATE - ROOMS sign"):
1. `COL_INT_TAVERN_Stairs` was a **solid box** over the whole flight (x 3.88..4.9, y 0..3.3, z 38.2..41.9). It acted
   as a wall, and Ops' walker test expected `stairs_push` to be "blocked".
2. A **red rope plus its wall hook** ran across the foot (part of the `INT_TAVERN_Stairs` mesh), with a hanging
   **PRIVATE - ROOMS** sign (`INT_TAVERN_Signs`).
3. `COL_INT_TAVERN_Hearth` was a full-height box that also covered the open hearthstone, out to z 38.0. That left a
   0.23 m slot in front of the first step, so nobody could reach the foot.
4. The design itself (not changed): the beam at z 40 (y 3.0) and the 3.3 m ceiling close over the upper flight.
   Anyone climbing passes into the dark stairwell from about the 6th tread.

None of the patrons, seats or MEAT Clown event meshes were on the stairs. The convention state was checked too.

### What changed (`scripts/interior_tavern.gd`, `_open_stairs()`)
- The stairs collider is now a **ramp** under the treads (42.5°; the player can walk up to 50°), set inside the
  balusters. Above the 6th tread an invisible stop keeps the player's camera out of the ceiling. NPCs follow a path
  and have no physics, so the stop never blocks them.
- The rope, its hook and the PRIVATE sign are **stripped from the meshes at load** (94 triangles).
- The hearth collider was **trimmed** to the chimney breast (full height) plus a low fender box (0.6 m, which still
  covers the fire irons). The foot of the stairs now opens onto the floor between the settle and the bar end.
- Two hooks are ready for the future NPC:
  - `NPCSpots/StairStranger`: a spot on the 3rd tread, facing the room.
  - `stairs_path_global()`: the stranger's walk, from the floor by the bar end, past the newel, up the middle of
    the treads and into the dark.
- One known nit: the newel post has no collider, so the player's capsule brushes its corner at the foot (the
  Watcher glides; it reads fine).

### Proof
- `tests/test_tavern_stairs.gd` passes. The player walks from the bar end to the foot, climbs to 1.03 m (the 6th
  tread stop) and walks back down. A slim body (r 0.17 m) along the stranger's path hits **no** collider or patron,
  in the default state and during the MEAT Clown Convention. `test_interior_tavern` and `test_interior_times`
  still pass.
- Screenshots (the blue capsule is a scratch placeholder, not shipped):
  - `screenshots/27c_tavern_stairs_before_rope.png` (before)
  - `screenshots/27_tavern_stairs_open_room_view.png` and `27b_tavern_stairs_open_foot_placeholder.png` (after)

### For Ops (optional, no rush)
In a future GLB pass, please do the following:
- Export the stairs collider as a ramp.
- Drop the rope and PRIVATE sign (or put them in an EVENT/optional group).
- Trim `COL_INT_TAVERN_Hearth` to the breast.
- Ideally move the chimney or the flight so the foot has 0.6 m+ clear in front of it.

The runtime fix keeps working either way: if the names change it warns and skips.

## 2. The Times front page follows the investigation

**The bug:** after a press pull, the caption said "WHALE SEEN OFF THE PIER" while the board the tour films (Ops'
east-wall framed page, baked text) said "MEAT Clown Convention Comes to Town".

**The fix (`scripts/interior_times.gd`):** a runtime **LATEST EDITION** sheet now covers that frame. It has a
masthead, rules, the headline, a sub-line and ruled columns, set in Crimson Text. `current_headline()` picks the
headline in this order:

1. `set_story_headline(id)` (a quest or dialogue beat names what we're investigating right now)
2. `meat_clown_event_active` → "MEAT Clown Convention Comes to Town / Angel Wings 10 Groten"
3. `meat_clown_flyer_found` and the event not seen yet → "MEAT Clown FLYERS WASH UP ON THE BEACH"
4. the default → "WHALE SEEN OFF THE PIER / Bureau of Sand raises fees"

Ready ids: `whale`, `meat_clown_flyer`, `meat_clown_event`, `salvoltar`, `psycorp_frogs`, `selkie`. Most are canon
headlines from INT_TIMES.json; the flyer headline is new copy for the flyer beat and needs CEC's OK. The sheet
refreshes on entry and on every press run, and the press caption reads the same headline, so the two always match.

- Test: `test_tavern_stairs.gd` part 4 checks whale → MEAT Clown → story override → back.
- Stills: `screenshots/28_times_latest_edition_whale.png` and `28b_times_latest_edition_meat_clown.png`.
- To add a beat, add a line to `HEADLINES`, then call `set_story_headline("id")`.

## 3. The press man (SKETCH for CEC; no voice, no mesh)

**Name:** Mr. Ezra Platen, "Ink-Thumb Ezra". He is compositor, pressman and, when the editor isn't looking, the
Times' only reporter.

**Look (1900s compositor):**
- Clothes: green celluloid eyeshade, sleeve garters, rolled shirt sleeves, a waistcoat with a broken watch chain,
  and a long canvas apron black with ink.
- Hands: ink to the elbows, and a pencil stub behind each ear.
- Face: wire spectacles pushed up on his forehead and never used.
- Manner: wiry and restless. Never fully still: he is always setting type, oiling the press or checking the ticker.

**Spot:** Ops' `INT_TIMES_NPC_PrintersDevil` (15.42, 32.72), at the press. He pulls the lever on his own every now
and then (`pull_press()`), and walks to the ticker when it chatters.

**Dialogue topics (DRAFT, not recorded; CEC to approve):**
1. **Today's headline.** He reads out whatever `current_headline()` is: "Whale off the pier, plain as print. Or
   plain as the bit I could see through the fog."
2. **"Got a story?"** He trades tips. Whatever he's chasing becomes the next edition (`set_story_headline`), so
   finding the MEAT Clown flyer changes the front page.
3. **PSY-CORP.** He can see their rig from the press window: "Every time their lights blink, my type falls out of
   the case in the wrong order."
4. **Salvoltar.** He collects the fortunes people bring in: "IT IS ALL GONNA CHANGE. Best-selling issue we ever
   ran."
5. **The stranger on the Tavern stairs.** "Nobody rents the rooms above the Tavern. Somebody walks those stairs
   anyway." This hook leads to the new mysterious NPC.

**A canon question for CEC:** canon says only the Watcher sees the revenant (the player). So how do Ezra and the
stair stranger talk to us? There are three options:
- (a) we hear them and answer through the Watcher;
- (b) the stair stranger is one of the "spiritual people" CEC said might see the revenant later;
- (c) they talk without noticing who's listening.

## 4. Storefront doors and windows (CEC add-on): audit

**Stills:** `screenshots/29_storefront_tavern_noon_twilight_peektest.png`, `29b_storefront_times.png` and
`29c_storefront_arcade.png`. Each shows noon, twilight, and twilight with the interior placed inside its shell.

| Building | Front door | Can you see inside? |
|---|---|---|
| Tavern (plaza) | Visible plank door with a top light; walk-in or tap works | **No.** Two big shop windows, but the panes read dark/opaque |
| Grey Harbour Times (quay) | Door with a glazed top panel; walk-in or tap works (the awning posts partly frame it from the street) | **No.** The front window is boarded (Ops' design: "boarded_front_window"); the press window is on the side |
| Arcade (quay) | Plank door under the marquee; walk-in or tap works | **No.** Both front windows are boarded or shuttered |

Every door is present and works (all three interior tests pass). **No storefront currently shows the people
inside.**

### Why I didn't fix the windows yet
- The town is drawn from merged chunk meshes (`Town/TownWalls_*`, `TownSolid_*`, `TownDressing_*`) with one
  shader. There is **no separate glass material** to make transparent.
- The interiors are parked at their pockets (600/700/800, 0, 0), not inside their shells.

I tested a peek: I placed the Tavern interior inside its shell, stripped its own front wall and window cards, and
stripped the exterior pane triangles. The windows **still read dark**: a larger backing face behind the facade
(corners outside the window rectangle) still covers them (`29d_tavern_window_after_pane_strip_still_dark.png`).
Without the strip, the interior's front wall overlaps the facade. A script-only fix would mean carving the merged
town mesh blind, so I stopped there.

### Proposed path (needs Ops plus a CEC choice)
1. **Ops:** export the storefront panes, the window backers and the door leaves of Tavern, Times and Arcade as
   named nodes (e.g. `GLASS_Tavern_W0`) in the v6 set.
2. **Ours:** within about 12 m of a door (the interior is already background-loaded there), show the interior
   world-aligned in its shell with its front wall and window cards hidden. Make the panes alpha glass, and swing
   the door leaf open a little when you're close. Then move it back to the pocket on entry, as now. The cost is
   about 28k extra triangles near one door at a time, plus the patrons' animation culling (already in place).
3. **CEC choice:** the Times and the Arcade have boarded windows. Should they be unboarded and glazed (Arcade:
   Salvoltar's purple glow seen through the glass; Times: the press man at the press seen through the front
   window)? Or should the open door alone carry the view?
