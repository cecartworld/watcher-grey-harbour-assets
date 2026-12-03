# CEC t359u rulings (PROPOSED, paper only)

**Status: PROPOSED, paper only.** Written 3 Dec 2026, 12:59 AM PT. Authorizing owner message: pt359u (CEC t359u). No commit, no push, no repo or game edits, no PUZZLES.md edits.
Backups of every note I changed: `/tmp/<name>_pre_t359u.bak`.

This amends `inspira_t357u_rulings_PROPOSED_20261202.md` §2 (pail size) and §3 (receptionist). Chauncy, one pail at Pier 3 beside the bench, Andria voice-only, Ishmael Klimson, Baudelaire Ravensworth, and "crabs can see the Revenant / no interior room" all still stand.

CEC t359u, his own words: *"Good idea about the Humanfish. We'll keep the other 7 half his size, and the bucket a little bit bigger to accommodate them. We can keep a Bureau-crab receptionist, who comes out through the front door and delivers the card to the lunchtable. We already show the inside (through the windows) of the Bureau of Sand, showing the little Bureau-crabs at their desks typing/filling out paperwork, or looking through the file cabinets, so that shouldn't be an issue. Keep for the build, what you feel is best and easiest and doesn't break anything already built."*

Source short names and the code extract are the same as t357u: `origin/main` `95889cd`, read-only under `/workspace/inspira-gaplist`. Built models and placement: `old_tobias_bench.gd`, `prop_tobias_pail_polish.glb`, `old-tobias-lod1_rig_v1.glb`, `bureau_of_sand.gd`, `bureau_beach.gd`, `assets/bureau/bureau_of_sand.json`, `piers_berths.json`.

**Still open, not decided here:** Act 3 two-character play vs Watcher-only (t345u / t407u vs the directive).

---

## 1. Humanfish pail: eight stay; seven at half size; a small widen

**Ruled:** keep all eight Humanfish. Old Tobias stays full size, in front, with his ear trumpets. The other seven (Augustus, Mabel, Pip, Squeak, Constance, **Chauncy**, Dolly Winkle) are about **half his size**. Enlarge the pail a little so they fit comfortably. One silver pail only, on the Pier 3 end deck **beside** the bench, hidden until `act >= 2` (t333u / t357u). P2.140 / CS.22 still retarget here.

t357u's cut-to-3 option (A) and "do not enlarge the pail much" line are retired. The packing question in the gap list (item 7) is closed.

### Final pail size (smallest widen that fits, checked against the pier)

Measured from the built meshes and `old_tobias_bench.gd` (no game edits):

| | Raw mesh / local | Current in-game (`PAIL_SCALE` 3.7, 2.55, 3.7) | Proposed (`PAIL_SCALE` **4.0, 2.55, 4.0**) |
|---|---|---|---|
| Outer diameter | 0.316 m | ~1.17 m | **1.26 m** |
| Inner diameter at the rim | 0.148 × 2 local | ~1.10 m | **1.18 m** |
| Inner diameter at the base | 0.117 × 2 local | ~0.87 m | **0.94 m** |
| Zinc rim height | local y 0.35 | ~0.89 m | **0.89 m** (height scale stays 2.55) |
| Water depth | local y 0.32 | ~0.82 m | **0.82 m** (unchanged) |
| Old Tobias | ~1.00 m long, head ~0.21–0.26 m; `MODEL_SCALE` 0.95, 55° tilt | ~0.95 m long | **unchanged**, front of the pail, trumpets over the rim |
| The other seven | not modelled yet | — | **half his scale** (~0.475 m long, heads ~0.11–0.13 m), peeking around him |

**Why +8% width only, not height, and not more:**

- At the current 1.10 m inner rim, the eight heads already fit along the circumference (Tobias ~0.24–0.28 m with trumpets, plus seven half-heads, is about 1.08 m of a 3.45 m rim). The squeeze is under the water: Tobias's 55° body already spans ~0.55 m horizontally, so the side and rear pockets for seven half-bodies are tight.
- Raising `PAIL_SCALE.x` / `.z` from 3.7 to **4.0** (+8.1%) adds about 4 cm of inner radius at the waterline (0.54 m → 0.58 m). That is enough clear water around Tobias and the seven half-size heads without turning the "giant pail" into a tub.
- Height stays 2.55, so the rim (~0.89 m), the water band (~0.82 m), and `MODEL_POS` (0, 0.82, −0.10) do not need retuning. The water mesh is a child of the pail (local radii 0.145 / 0.115) and will widen with it.

A larger jump (t357u's example scale 4.2, ~1.33 m across) is not needed now that the seven are half size.

### Pier 3 / bench / collision check (`95889cd`)

Pier 3 (`PierMain`) is **2.78 m** wide (`piers_berths.json`; posts 0.25 m at x ±1.415). The bench hint is `(1.6, 0, −40.5)`, yaw 180, with keep-outs: Watcher post `(−0.35, 0, −43.6)` r=2.4, lantern `(1.0, 0, −42.6)` r=1.4, mid-pier reading bench `(1.15, 0, −20)` r=2.0. Placement radius today is 0.65 m (built for the figure on the bench, already tight against a 1.17 m pail).

A 1.26 m pail is 45% of the deck (was 42%). It fits if it stands **beside the bench, landward along the pier** (z greater than −40.5, around z = −39.2), toward the east rail, leaving a ~1.2 m walkway on the west side. That keeps it clear of the lantern and the Watcher post (both seaward of the bench), the mid-pier bench (~19 m away), the end cap at z = −46, and the rail posts. The Bureau of Sand (`46.8, −0.23, 32.6`) is on the east beach, not next to this pail; the widen does not crowd it.

When builders move the pail off the bench, bump the placement radius / keep-out to cover the 1.26 m span (half-width 0.63 m plus a little). The 0.9 × 1.7 × 0.9 m hotspot box may need a slight widen later; not a blocker. Look line still changes from "on the bench" to "beside the bench".

---

## 2. Bureau-crab receptionist, door to lunch table, interior only through the existing view

**Ruled:** keep a single Bureau-crab receptionist. She exits through the front door, carries the notecard form, and sets it on the existing `BUREAU_LunchSpot` table. The player never goes inside. The crabs can see the Revenant (t357u, unchanged). Forms 8 and 12 stay lunch-table notecards (sign on the table, stamp, pass / permit left on the table).

t357u's "Thomasina as receptionist is dropped" line is retired. There is still **no walk-in office, no counter, no queue, and no interior room**.

### What is already built (reuse this; don't add an interior room)

From `bureau_of_sand.gd`, `bureau_of_sand.json` and `bureau_beach.gd` on `95889cd`:

- The castle is crab-scale (0.93 m tall, footprint 1.6 × 1.32 m) at `(46.8, −0.23, 32.6)`. Colliders stay; the player cannot get in.
- `BUREAU_Interior` (2,260 verts) is already in the castle GLB: the office dressing (desks, cabinets).
- The roof is hidden for good (CEC 16 Oct: seen from above). Walls and the sign stay. The front-wall doorway is an arch, 0.14 × 0.20 m, "open through to the office", with a visible archway.
- Five clerk crabs already sit at their desks with work loops that match what CEC described: Pinchley typist (`Type`), Carapace senior clerk typing in triplicate (`Type`), Scuttle telephonist (`Phone`), Nipper junior filing clerk (`Shuffle` / `Type`), Hermitage archivist at the cabinets (`Shuffle`).
- Nipper and Pinchley already walk **out the door, down the ramp, to `BUREAU_LunchSpot` and back** on their 56 s `LunchBreak` clips.
- The lunch table, wood shader, "OUT TO LUNCH" card, and `BUREAU_QueueSign` mesh already exist. The late-notice hand-off beat already exists in spirit (`library_loop.gd`, `CRAB_HANDS`).
- No named window nodes appear in `castle_objects`. Visibility of the clerks is the **open roof**, the **arched front doorway**, and the existing **`BUREAU_Interior` mesh**. The wall meshes (`BUREAU_Walls` 730, `BUREAU_FrontWall` 440) may already include window cuts; that cannot be confirmed from node names alone. The easiest path is to keep this view as built, not to add new window geometry, not to turn the old wall-lift peek back on, and not to add an enterable interior.

### Receptionist plan (easiest path that does not break what is built)

**Reuse the name Thomasina Pâris.** She is already the Bureau of Sand receptionist in `PUZZLES.md`, `DIALOGUE_LORE.md` §1.10, and `STRUCTURE.md`. There is **no Thomasina mesh or crab GLB** in the extract (only the five named clerks). Do not invent a new name or a unique body.

**Reuse an existing clerk rig** as `BureauCrab_Thomasina`. Pinchley's typist (visor, `Idle` / `Type` / `Walk` clips already in the JSON) is the easiest instance. Station her just inside the front door, visible through the doorway and from above.

**Delivery:** when Form 8 or Form 12 is needed, she walks out the front door, down the ramp, and sets the notecard on `BUREAU_LunchSpot`. Follow the already-baked door → ramp → table path, but **do not play Nipper or Pinchley's `LunchBreak` clip** (that would collide with the lunch loop). Script the walk along that route, or bake a short delivery clip from the existing lunch-route keys. She waits for the signature, takes the card back, stamps it, leaves `I.harbour_pass` / `I.canoe_permit` on the table, and walks back in.

The five clerks' work loops, the lunch route, the lunch table, the open roof, the doorway, and the current hidden 9-verb GUI all stay as they are.

### Rewritten Form 8 (P1.06) / Form 12 (P2.04) beat, paper only

1. The player is at the lunch table (already on the Act 1 beach). Left-click Thomasina when she is at the table, or left-click a clerk to call her out.
2. Form 8: drag `I.tide_table` onto her (then the journal when asked). Form 12: the widower lunches here (P2.01); drag `I.shell_anklet` onto him, then Thomasina brings Form 12. Wrong item: a close-but-wrong line ("Number, please. That is a shell.") and it returns to the bag.
3. She leaves a **notecard-sized** form on the table. Right-click reads it. Left-click the "X" line signs it. (The Revenant is seen, so he can sign.)
4. She takes the signed card, the stamp thumps on the table, and the pass / permit is left on the table.

Form 8 line stays: *"Cause of death?" "Pending." "Excellent."* Form 12 line stays: *"Form 12: Widowed, Regrettably."*

---

## 3. Easiest build path (does not break what is already built)

- Keep the hidden 9-verb bar internally; do not swap to Popochiu's `simple_click` template (see `inspira_directive_vs_build_PROPOSED_20261202.md`).
- Pail: change `PAIL_SCALE` to `(4.0, 2.55, 4.0)`, move the existing `prop_tobias_pail_polish.glb` off the bench to the landward side, instance seven half-scale heads (one mesh at 0.5 × Tobias, or the Tobias mesh at half scale with different heads until unique meshes exist). Do not add a second bucket. Do not retune rim height or `MODEL_POS`.
- Bureau: instance Thomasina from an existing crab GLB; deliver along the existing door → lunch-table route; leave the five clerks, lunch loop, open roof, doorway, `BUREAU_Interior` mesh, and colliders alone. No new interior room, no new window system, no GUI change.

---

## 4. Counts and files

Gap-list counts are **unchanged**: 99 / 78 / 50 = 227. A1-PE4 and A2-PE26 stay PARTIAL (the rulings changed; the meshes and hooks are still unbuilt). Closed in the gap list: item 7 (eight Humanfish / pail size). Item 6 (Chauncy = Brother Felix) stays the t357u pick; CEC has not named Felix separately.

Detail for builders: `inspira_build_gap_list_PROPOSED_20261202.md`. Act 2 addendum: `inspira_act2_connections_PROPOSED_20261201.md`.
