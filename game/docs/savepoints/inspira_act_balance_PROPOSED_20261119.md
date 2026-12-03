# Inspira act balance for the t302u ideas — PROPOSED, 2026-11-19

**Status: PROPOSED only.** This does not edit the repo, `PUZZLES.md`, or any game file. It answers CEC t305u: he loves the 12 Nov t302u ideas and wants them in if they do not take too much code, and asks how many can be balanced into Act 1 and Act 3, since Act 2 is heavier.

**Structure (unchanged):** the Revenant plays Acts 1–2; the Watcher plays Act 3; no free swapping. If a t302u line used turns or `F_DUAL`, this note proposes a fix.

**Sources:** `inspira_t302u_proposals_PROPOSED_20261112.md`; `inspira_puzzle_trim_PROPOSED_20261119.md` (59 CORE: Act 1 × 7, Act 2 × 36, Act 3 × 16; recommended 9.5 h); `brautigan_ferris_gordo_siting_PROPOSED_20261119.md`; `lore/IDEA_LEDGER.md`; read-only checks on `origin/main` `a84fde73` (`carnival_pier.gd`, `coin_telescope.gd`, `bureau_beach.gd`, `interior_room.gd` / `interior_door.gd`), the unmerged `brautigan-pier-shells` branch (`pier_shells.gd`, `Pier1_Anchors`–`Pier5_Anchors`), and draft PR #18 (`carnival_play.gd`). Later CEC locks: t409u (Moon telephone / Q10), t410u (Gordo west yard), t411u (Sea Scorpions gift 1). CEC t414u (1 Dec): yes to the act-balance tweak (CORE about **8 / 39 / 18**). Pier 4 Ferris, wheel alone on the T-head, is a good idea. New lock: **"we'll make sure the Silversliver saucer is only visible from the ferris wheel."** t414u does **not** answer the two-wheels question (MiddlePier vs Pier 4). **CEC t420u (1 Dec) replaces the strict t414u reading.** See `saucer_visibility_LOCKED_20261201.md` and the t420u addendum at the end of this file. Act balance stays **8 / 39 / 18**. Pier 4 Ferris is unchanged. **CEC t424u (1 Dec, 3:34 PM PT) amends t420u lock 4:** a gate on the hollow path stays shut until after the Pier 4 Ferris reveal; after that the player may walk in and see the saucer up close if they choose. See the t424u addendum. Valiant stays parked.

**Cost key:** **LOW** = reuse existing scripts, props, or rooms. **MED** = a new small script or room. **HIGH** = new systems or rooms. HIGH parts stay parked unless CEC later asks.

---

## 1. Siting verdict and what the live code still holds

**One Ferris verdict (19 Nov, Brautigan + CEC):** the wheel stands **alone on Pier 4**, on a new wheel-only T-head off the seaward end (hub about 15.5, 11, −16). Carnival games do not go there (CEC, 5:47 AM PT: the wheel by itself, to cut down on code). This replaces any multi-pier or Arcade-front check. The Arcade lot does not fit, and MiddlePier is no longer the site.

**One Gordo verdict, now LOCKED (CEC t410u):** Great Gordo’s Sweet Emporium and Flabberghast’s lab go in the open **west yard (C1)**, x −54..−40, z 26..36, north of Pier 5 and west of Warehouse No. 3. The shop door faces the boardwalk; the lab is the back room. Boardwalk, beach-shack, quieter-pier, and cliff-shelf (C2) options are dropped.

What the live and draft code still means for those picks:

- **`carnival_pier.gd` (main):** a copper Ferris (10.8 m across, 8 gondolas, already turning) is still built off **MiddlePier**, with a ticket booth, two game stalls, and two tents, **hidden until Act 3** (`Globals.act >= 3`, CEC t218u). That Act 3 gate should travel with the Pier 4 wheel. The MiddlePier layer must be turned off or removed once the T-head wheel is in, or the harbour will have two Ferrises.
- **Draft PR #18 (`carnival_play.gd`):** the Act 3 ride hook, yard journal lines, and two stall hotspots attach to the live MiddlePier `CarnivalPier`. The Act 2 telescope tease (`covered_wheel`) aims at `GHCarnivalPier.WHEEL_C` on MiddlePier. All of that hook, the tease, and the tests must move to the Pier 4 T-head. Stall hotspots at the wheel should be dropped.
- **`coin_telescope.gd`:** first story look free, then 1 Groten; views are already a list. The ride can copy this pattern. A covered-wheel tease is fine in Act 2 if it looks at **Pier 4**, not MiddlePier.
- **`pier_shells.gd` (unmerged draft, also drawn toward PR #16):** `Pier4_Anchors` already has a `FerrisSlot`. Existing Pier 4 anchors stay on the deck. Needs CEC’s yes to merge; this note does not merge it.
- **Interiors:** the west-yard shop can follow `interior_room.gd` / `interior_door.gd`, the same as the Arcade and Tavern.
- **Bureau:** `bureau_beach.gd` already dresses the sandcastle, lunch table, and apron. There is no loiter/tax script yet, but the place and the crabs are there.

**Flags that are not vetoes:**

- **Sightline:** from the Pier 4 T-head, Brautigan’s measured view adds the west Lookout forest, gaps west of the Chandlery / Arcade, and one point on the east ridge. It does not name the old “lighthouse side of the Woods” yard. Sit the hidden yard in a patch the T-head can actually see (west Lookout forest is the safe one), or keep a ground clue so the ride is not the only way in. **t420u:** the saucer stays at `SaucerSpot` near the lighthouse and is seen only from the Ferris top; a ground clue must not show the hull. **t424u:** the hollow-path gate stays shut until after that Ferris reveal; a ground clue must not open it early. After the reveal, the player may walk in and see the saucer up close if they choose.
- **Roamers:** minstrels, the Stork, the sundial, and Marlowe’s book stay on Pier 4’s landward deck. Nell at the motor may need to stand with the T-head, not mid-deck. Finkman and other roamers should not spawn on the wheel platform. Sea Scorpions stay on MiddlePier; they are no longer on the same pier as the Ferris.
- **Gordo’s door:** the west yard may be visible from the Act 1 west beach. Keep the door locked until the harbour pass (P1.06). The walk from Cookie’s kitchen is longer than a boardwalk shop would have been; that is a walk, not a break.

---

## 2. Per-item act, cost, and bucket

Act 1 or Act 2 = the Revenant (the Watcher may appear as an NPC you nudge). Act 3 = the Watcher. Story order is kept: a reveal is not moved earlier than its clues, and Act 1 stays on and around the beach until the harbour pass (P1.06).

### 2.1 Ferris ride and hidden-yard reveal (P2.137)

**Place: Pier 4 T-head, wheel alone. Act: 3 (Watcher), with a light Act 2 tease. Not Act 1.**

The 12 Nov note had the two taking turns in the squeaky seat after a hand-off (`F_DUAL` / P2.220). That conflicts with no free swapping. **Fix:** the Watcher (player) rides in Act 3; the Revenant rides along **unseen in the next seat** as a companion, not as a second playable character. No Act 2 player-ride, no swap.

- **Act 2 (Revenant):** optional telescope or binocular tease only — carpenters, a canvas-covered wheel on the **Pier 4** T-head, no ride. LOW, folds into the existing P2.94 / P2.17 views (retarget any PR #18 `covered_wheel` look off MiddlePier).
- **Act 3 (Watcher):** the wheel is up on the Pier 4 T-head. The Watcher buys the ticket and rides. One Groten covers the pair. From the **top** only (t420u), the Watcher (binoculars allowed) sees the Silversliver saucer grounded near the lighthouse, hidden among the trees (PR #21 `SaucerSpot`). Lower on the wheel, and from the ground, it is not visible. The Revenant may whisper, or the journal may record, that it is there in the trees. **t424u:** a gate on the hollow path stays shut until after this Ferris-top reveal. After that, the player may walk in and see the saucer up close if they choose. That walk-in is optional, not part of this CORE ride, and not required for any ending. The seat still squeaks. The wheelman line from P2.137 can stay. First story look from the top is free, same courtesy as the coin telescope. The Act 3 gate travels with the wheel.
- **Carnival games:** not on Pier 4. High Striker, hoopla, and Aunt Sally are dropped at the wheel to cut code. Claw, Skee-Ball, and pinball stay parked inside the Arcade.

**Cost:** moving and showing the wheel is **MED** (new T-head, and the PR #18 ride hook must be retargeted; it is not a free Mid-Pier leave-as-is). The ride-and-look itself copies `coin_telescope.gd`. Games at this site are not in the v1 build.

**Bucket:** Ferris ride / P2.137 = **CORE** (move the trim’s Act 2 row into Act 3). t420u: the saucer is seen from this ride only at the **top**, grounded in the trees near the lighthouse. **t424u:** walking into the hollow to see it up close is an optional Act 3 choice after that reveal, behind a gate that stays shut until then. It is not CORE and does not change 8 / 39 / 18.

### 2.2 Saucer parked in the woods

**Act: 3 (Watcher). Optional. Not Act 1.**

**t420u lock (replaces the strict t414u reading), lock 4 amended by t424u:** after the one-time first Lookout telescope sky crossing (P2.94 / t284u / PR #15), the saucer is seen only **grounded**, near the lighthouse, hidden among the trees (PR #21 `SaucerSpot`), and only when the Pier 4 Ferris reaches the **top**. Not lower on the wheel, not from the ground. P2.207 is parked. **t424u:** a **gate** on the hollow path stays shut until after that Pier 4 Ferris reveal. After that, the player may walk in and see the saucer up close if they choose. Before the gate can open, they cannot find it or see it up close on lighthouse land; they can know it is in the trees. No landing. See the t420u and t424u addenda.

**t420u / t424u:** P2.207 is parked; Valiant is not needed for now. Do not keep the beach craft-dip. The grounded saucer stays at PR #21 `SaucerSpot` near the lighthouse, in the trees; do not move it to the west Lookout forest. Until the Pier 4 Ferris reveal, the player does not walk in and does not see it up close. A Vane or Wren line may only let them know it is there, and must not open the hollow gate early. **After** the Ferris reveal, t424u lets them walk in through the gate and see the saucer up close if they choose. That is optional. This note does not restore a specific "under net and needles" staging; scene still TBD, no landing. Brautigan is siting the gate as a proposal only. Not built.

**Cost:** the Ferris-top view of `SaucerSpot` is part of the Act 3 CORE ride (P2.137). **t424u:** the gated hollow close-up is back as an **optional** Act 3 visit after that reveal, not CORE. Gate siting is Brautigan's proposal only; not built, so no new cost is committed here. **Bucket:** optional after the Ferris reveal. Do not require a saucer close-up for any ending. Closing leftover ground-level glints of the hull (boardwalk, Pier 3 mid, lower wheel, lighthouse apron) is still a landscape/screen proposal, not built, and still needs CEC's yes. Those glints are not the gated hollow path.

### 2.3 Sea Scorpions gift — LOCKED as gift 1 (CEC t411u)

**Place: MiddlePier (Sea Scorpions ship). Act: 3 (Watcher). Act 1 stays look-only.**

Act 1 keeps the locked binocular look at the lobsters on the barrel ship (`q_small_ship` is already on MiddlePier). The throw is not Act 1.

CEC’s own line was that **the Watcher** realises the popcorn is in his pocket and throws it. The thank-you is now **LOCKED as gift 1:** a spliced stub of copper telegraph wire, plus the fisherman’s word that the other end is under the dead tree, which helps mend the beach TELLEFONE line (**P2.205**, the splice step of optional P2.191). The Watcher has hands for that splice, so the throw belongs in Act 3, on MiddlePier, not on the Pier 4 Ferris deck (they are no longer the same pier). The Revenant may be beside him; the player stays the Watcher. The other four gift options are unused. The detector route and the low-tide trench stay valid.

**Cost: MED** (new popcorn interaction; the ship mesh is already there). **Bucket: CORE** (locked thank-you, linked to P2.205).

### 2.4 Gordo’s shop and the Flabberghast lab-door — LOCKED to the west yard (CEC t410u)

**Place: open yard north of Pier 5, west of Warehouse No. 3 (C1). Act: split. Rescue in Act 1, shop in Act 2, lab-door in Act 3.**

Boardwalk, beach-shack, quieter-pier, and cliff-shelf options are dropped. Story order: he is rescued on the Act 1 beach, found later behind his counter, and the lab opens last.

- **Act 1 (Revenant), CORE:** the lamprey rescue on the beach. The Revenant cannot yank the lamprey himself; he tips or nudges so the Watcher NPC (or a nearby gull-helper beat) does the yank and the throw to the seagulls, as already canon. This is a good extra Act 1 Hand lesson, still on the beach, and it does not open the harbour early. If the shop building is visible from the west beach, its door stays locked until P1.06.
- **Act 2 (Revenant), OPTIONAL-LORE:** you find Great Gordo in the **west-yard** Emporium, door facing the boardwalk, lab room behind the counter. You meet him, read the slate, see the locked door. No need to solve it yet.
- **Act 3 (Watcher), OPTIONAL-LORE:** the lab-door puzzle (bell, slate, key, kettle, scale). The Watcher can carry Flabberghast’s key from Cookie’s kitchen and heat the kettle. Each step still has two solutions, so no one gets stuck. Nothing in the lab sits on the canoe path.

**Cost:** rescue **MED** (new beach interaction; no new room). Shop **MED** (one new interior in the west yard, same pattern as Arcade/Tavern). Lab back room is a second small space off that interior, still **MED** if it is one scene with a locked door, **HIGH** only if it becomes its own system. **Do not** also ship a Nasty Little Taxman rescue.

### 2.5 Bureau-Crab tax

**Act: warning in Act 1, real charge in Act 3. Almost nothing in Act 2.**

The player is the Revenant in Acts 1–2, and the Revenant is not charged (a crab looks puzzled and walks away). The joke would barely land if the tax were an Act 2 puzzle. So:

- **Act 1 (Revenant):** warning only, folded into the existing lunch-table beat (P1.04). A crab coughs at the Watcher NPC or a tourist: *“Loitering tax, if you please.”* No Groten is taken while the player is learning the table. **LOW**, no new CORE row.
- **Act 2:** Revenant immunity stays as the way around it. No new node.
- **Act 3 (Watcher):** the tax is live around the Bureau apron. One free warning, then 1 Groten if you linger. Dodge by walking away, sitting on the far bench, or buying the silly day permit. Can fire during the existing beach walk (P3.02 paper boats), so it is a **locked system**, not a new 7-minute gate.

**Cost: LOW** (a proximity + dwell check on the existing Bureau crabs and `bureau_beach.gd`). **Bucket:** warning = part of P1.04; charge = locked flavour / system, not a new CORE id.

### 2.6 Ice cube (hidden, or kept by the Echoes)

**Act: not the Act 1 beach (already agreed). Option 1 needs no node. Option 2 belongs in Act 3.**

The Act 2 cave path is already CORE-heavy (P2.79, P2.97–P2.99). Do not add the cube there.

- **Option 1 (hidden, perhaps never found):** rumour only (Times, a tourist, Selkie changing the subject). **LOW**, no puzzle row, any act as talk. Correct if the player never finds it.
- **Option 2 (Echoes keep it deep in the chamber):** the Watcher may see it in Act 3, in existing R2.12b (or a short alcove), after the Echoes walk the procession with hoods down. No thaw, no father/debt/castle fork, no explanation. A single blanket on the ice is enough. **LOW** if it is a look in the room we already have; **MED** only if a new alcove is modelled.

**Bucket: OPTIONAL-LORE** (option 2), or no row (option 1). CEC can still pick 1, 2, or “1 unless you go deep.”

### 2.7 Michael, Marlowe, the band, and the sundial

**Act: split. Only the night people move to Act 3. Daylight beats stay in Act 2.**

Act 1 cannot walk Piers 4 or 5 until the harbour pass, so these are not Act 1 gates. A binocular glimpse of a Pier 4 dial is allowed as flavour, nothing more.

- **Stay Act 2 (Revenant), OPTIONAL-LORE:** Marlowe’s soggy book turning up on Pier 4, and the sundial at Pier 4’s landward end. A sundial needs morning / afternoon / dusk shadows; it will not read on the Procession Night, and it has no moon marks. Use `Pier4_Anchors` (Promenade, StorkLanding) once that draft is merged.
- **Move to Act 3 (Watcher), OPTIONAL-LORE:** Michael’s night visits on Pier 2 and Pier 5 (and his optional procession look-UP if `J.michael_right` ≥ 2, already pointed at P3.14). The band’s **payoff** (notice paid off, a tune under the carnival or the procession). The Pier 4 rehearsal notice can still sit as Act 2 dressing.

**Cost: LOW–MED** (NPC schedules on existing decks / anchors; no new rooms; Eighth Channel stage stays locked). Soft-cut still holds: no twenty Marlowe quests, no long Star People lectures. **Bucket: OPTIONAL-LORE.**

### 2.8 Procession photos and the crate

**Act: 3 (Watcher). The crate need not wash up in Act 2.**

- **Photos:** already the three blanks at P3.02. Fill them with the 12 Nov captions (*“I have been here. I have not yet been here.”* / *“Keep the line.”* / *“Return when ready.”*). This is content for a CORE row we already have, not a new gate.
- **Crate:** still stencilled RETURN WHEN READY, still locked until night. To lighten Act 2, let it wash up at **Act 3 dusk** (or be brought by the Stork to Pier 4) and be opened in Act 3. Contents unchanged: the LATER slate, the unpunched ticket, the blank messenger strip, one dry black-rose petal. Nothing here gates P3.15.

**Cost: LOW** (prop + journal lines; Halt already chalks “Later”). **Bucket:** photos stay inside CORE P3.02; opening the crate is OPTIONAL-LORE (or a beat inside P3.02 / P3.19).

### 2.9 Ship-bottle, Sealab, and Moon parts

**Act: keep the trim’s collapse; put the payoffs in Act 3; do not add new moon logic.**

v1 should ship only the LOW and already-written pieces, spread as follows.

| Part | Act | Bucket | Cost | Note |
|---|---|---|---|---|
| First Oliver bottle (P1.08) | 1 | OPTIONAL-LORE | LOW | Already in the trim; stay on the Act 1 tide line |
| Later Oliver bottles / Rowena’s ink (P2.47) | 2 | OPTIONAL-LORE | LOW–MED | Mid-chain; Sea Lab is never visited |
| Valiant beach sighting (P2.207) | 2 | CORE (already) | MED (character) | First sighting stays before the parked saucer |
| Collapsed Moon-telephone (P2.191) | 2 talk, **3 splice and ringing** | OPTIONAL-LORE | MED for the splice (Watcher has hands); the Pier 3 booth already exists | No new crater, no travel to the Moon |
| Red Booth (P3.12) | 3 | CORE (already) | MED | Existing Act 3 setpiece; no new moon logic |
| Ship-in-a-bottle as a look (magnifier, tiny crew) | 2 or 3, if the bottle is found | OPTIONAL-LORE | LOW if it is a look-at, not a shrink world | Keep `I.ship_bottle` separate from Oliver’s bottles |
| Unshrink vignette, accelerator “hiccup,” portal, walking into walls | — | PARK | **HIGH** | Rumour / Times tip only in v1 |
| CS.20 Ape Escape | — | PARK or a distant telescope look | HIGH as a cutscene | Do not build for v1 |

**Explicitly still out:** required claw spend, replacing Oliver’s bottles, explaining what the Watcher watches FOR, travel to the Moon.

---

## 3. What moves, what stays, why the order holds

| Idea | Act 1 | Act 2 | Act 3 | Why this order |
|---|---|---|---|---|
| Ferris + yard view | — | Tease only (Pier 4, covered) | **Ride on Pier 4 T-head** | Wheel alone on Pier 4; no games there; no swap |
| Parked saucer | — | First Lookout telescope look only: saucer moving through the sky (P2.94 / t284u) | **See it from the Pier 4 Ferris top**, grounded in the trees near the lighthouse. After that, optional walk-in through the hollow gate to see it up close if they choose (t424u) | t420u, lock 4 amended by t424u. P2.207 / Valiant beach dip parked. Gate stays shut until after the Ferris reveal. Close-up is optional, not CORE. No landing |
| Sea Scorpions gift 1 (LOCKED) | Look-only (already) | — | **Throw + copper-wire stub** | Linked to P2.205; Watcher has hands; ship stays on MiddlePier |
| Gordo + lab-door (LOCKED west yard) | **Lamprey rescue** (beach) | Shop meet (west yard) | **Lab-door** (west yard) | Rescue, then the counter, then the locked room |
| Bureau-Crab tax | **Warning** | Revenant is immune | **Charge is live** | The player is only ticketable as the Watcher |
| Ice cube | Not on the beach | Rumour only | **Chamber look** (option 2) | Keeps the Act 2 cave from growing |
| Michael / band | — | Rehearsal notice | **Night visits + payoff** | Night is Act 3’s mode |
| Marlowe / sundial | — | **Stay here** | — | Needs daylight and Pier 4 |
| Photos + crate | — | — | **Photos + open crate** | Already a Watcher night beat |
| Ship-bottle / Sealab / Moon | First bottle | Mid-chain + Valiant | **Splice, Red Booth, bottle look** | Clues before payoffs; no new moon logic |

**Countable answer to CEC:** **two** of these ideas can *start* in Act 1 (the lamprey rescue, the tax warning). **Seven** can *land* in Act 3 (the Pier 4 Ferris ride, the parked saucer, the popcorn throw and copper-wire gift, the lab-door, the tax charge, the ice cube if the Echoes keep it, Michael and the band, the photos and crate, and the Moon/booth payoff, including the P2.205 splice). **Two daylight threads stay in Act 2** (Marlowe and the sundial; the mid-chain of Oliver / Valiant’s first sighting / a first look in Gordo’s west-yard shop). That is the honest split; Act 1 cannot take the Ferris, the saucer, or Pier 4’s sundial without breaking the contained beach opening.

---

## 4. New per-act CORE counts and hours

Same timing assumption as the 19 Nov trim: Act 1 CORE 13 min, Act 2 CORE 10 min, Act 3 CORE 7.5 min; OPTIONAL-LORE 5 min, skippable; MERGE/CUT add no time.

| | Act 1 Revenant | Act 2 Revenant | Act 3 Watcher | Total |
|---|---:|---:|---:|---:|
| CORE before (19 Nov trim, with P2.37–P2.40) | 7 | 40 | 16 | 63 |
| Change | + Gordo lamprey rescue | − Ferris ride (P2.137 moves to Act 3) | + Ferris ride, + Sea Scorpions throw/gift | +2 |
| **CORE after (CEC t414u yes)** | **8** | **39** | **18** | **65** |
| Recommended hours (CORE only) | **1.7 h** (104 min) | **6.5 h** (390 min) | **2.3 h** (135 min) | **10.5 h** (629 min) |
| Share of the recommended path | 17% | 62% | 21% | was 15% / 65% / 20% on the 10.2 h / 63-CORE path |

*1 Dec note:* the 19 Nov draft of this table still used the pre-Q9 counts (7 / 36 / 16 → 8 / 35 / 18). With P2.37–P2.40 in Act 2 CORE, the same moves are **8 / 39 / 18**, which is the tweak CEC approved at t414u. Act 2 is only one CORE lighter than the trim; the even-out is the Act 1 rescue and the Act 3 ride and gift.

The recommended CORE path is about **10.5 h** after the t414u tweak (it was 10.2 h at 63 CORE). Act 2 is still the long harbour, which is right, but it is no longer taking the Ferris, the lab-door, the saucer, Michael’s nights, or the tax as extra gates.

Optional t302u nodes on top of the post-tweak 65 CORE (saucer hollow close-up is **back as optional under t424u**, only after the hollow gate opens following the Pier 4 Ferris reveal; Gordo shop meet, lab-door, ice-if-option-2, Michael, band payoff, Marlowe/sundial, crate open) are about **9** short-to-medium visits. Carnival games at the Ferris are dropped. At 5 min each that is ~45 min, a cautious completionist still about **15.5 h**; at a 3.5 min average, about **14 h**. CORE stays **8 / 39 / 18** and **10.5 h**. The lab-door is the one optional that may run longer than 5 min. None of those optional visits are required.

---

## 5. LOW cost, ready to integrate first

In this order, all reuse something already in the project:

1. **Procession photo captions** — copy into existing P3.02. No new code.
2. **Crate contents, opened in Act 3** — a washed-up prop and journal lines; Halt already chalks LATER.
3. **Bureau-Crab tax** — warning on P1.04, charge in Act 3, on the crabs and apron that are already there.
4. **Act 2 telescope tease of a covered wheel on Pier 4** — a view id in `coin_telescope.gd`, aimed at the T-head, not MiddlePier.
5. **Ice cube as a look in R2.12b** — if CEC picks option 2; no new room.

**Next, when there is time (MED, still reasonable):** move the Act 3 wheel and the PR #18 ride hook onto the Pier 4 T-head (and turn off the MiddlePier wheel); the popcorn throw on MiddlePier, paying off with the copper-wire stub for P2.205; Gordo’s west-yard shop (one `interior_room`); the lab-door; closing leftover grounded-saucer glints (proposal only; still needed under t420u / t424u for lock 2 and for not showing the hull from the ground before the gate can open); the t424u hollow gate and optional close-up (design lock only; Brautigan siting the gate as a proposal; not built); Michael’s two night stops.

**Do not start (HIGH, or already settled no):** moving the wheel beside the Arcade (it does not fit); carnival games on the Pier 4 T-head; boardwalk or cliff-shelf Gordo sites; unshrink / Sealab portal / travel to the Moon; mid-Act-2 dual-play rides; a second lamprey rescue; the four unused Sea Scorpions gifts.

---

## 6. Open questions for CEC

**Answered here:** Ferris siting (Pier 4 T-head, wheel alone, Act 3 ride, no swap); Sea Scorpions gift (LOCKED t411u, gift 1, linked to P2.205); Gordo (LOCKED t410u, west yard; boardwalk and cliff-shelf dropped); Moon telephone (t409u, collapsed into optional P2.191). Dual-play rows stay parked (trim Q3 is not reopened).

1. Ice cube: still hidden (option 1), kept by the Echoes for an Act 3 look (option 2), or “hidden unless you go deep”?
2. ~~For the Ferris roof-flash, may the hidden yard sit in the west Lookout forest so the Pier 4 T-head can see it?~~ **Superseded for the saucer (t420u, still after t424u):** it stays at PR #21 `SaucerSpot` near the lighthouse, hidden among the trees, and is seen from the Pier 4 Ferris top. Do not move it to the west Lookout forest. The t424u close-up is the gated hollow at `SaucerSpot`, not a west-forest yard.

**1 Dec (t414u), then answered or left open by t420u:**
3. ~~P2.94 / t284u: Ferris-only, or keep as a non-saucer clue?~~ **Answered (t420u):** keep as the **first** Lookout telescope look only. Saucer slowly moving through the sky. Not the grounded craft. Not on later looks.
4. ~~P2.207: move the dip to the Ferris, or keep the beach as a non-saucer clue?~~ **Answered (t420u):** **park.** Valiant is not needed for now. Beach "you saw it dip" parked. Count left in the 39.
5. ~~May they see the parked saucer up close in the yard?~~ **Answered (t420u), then amended (t424u):** not before the Pier 4 Ferris reveal. Only from the Ferris **top** until then, grounded in the trees near the lighthouse. A **gate** on the hollow path stays shut until after that reveal. After that, the player may walk in and see the saucer up close if they choose. Optional, not CORE. No landing. Gate is design lock only; Brautigan is siting it as a proposal. Not built.
6. Two-wheels (MiddlePier vs Pier 4) is still CEC’s. Neither t414u nor t420u switched the MiddlePier wheel off.

---

*PROPOSED 2026-11-19, from t305u and the t302u note, updated for Brautigan’s Pier 4 / west-yard siting and CEC t409u–t411u. Read-only look at the live Ferris, telescope, Bureau, interior, pier-shell, and PR #18 files. No repo or game edits.*

---

## Addendum 1 Dec 2026 (CEC t414u) — paper only; no repo or game edits

*The strict "only from the Ferris" reading and the three-beat "needs CEC" calls below are **replaced by the t420u addendum** at the end of this file. 8 / 39 / 18 and Pier 4 Ferris still stand.*

- **Yes** to the act-balance tweak. CORE is about **8 / 39 / 18** (65). The §4 table above is corrected for P2.37–P2.40. Recommended CORE path about **10.5 h** (was 10.2 h at 63).
- **Pier 4 Ferris, wheel alone on the T-head:** CEC says it is a good idea. The Act 3 ride stays the vantage.
- **New lock:** the Silversliver saucer is only visible from the Ferris wheel.
- **What that changes, and the three beats:** same list as the 1 Dec addendum in `inspira_puzzle_trim_PROPOSED_20261119.md`. Short form:
  - **P2.94 / PR #15 Lookout-sky glint / t284u saucer in the clouds:** **needs CEC** (Ferris-only vs keep as a non-saucer telescope clue). Do not silently rewrite t284u.
  - **P2.207 Valiant on the beach, craft passes over and dips:** **needs CEC** (move the saucer/dip to the Ferris, or keep the beach as a non-saucer Valiant / fog clue).
  - **Parked saucer seen from the ride:** **Ferris-only** (this is the lock). The yard walk-in and the Vane / Wren ground clue showing the hull **need CEC**, because t407u / t302u §D still open the yard to the parked saucer.
  - Also close any leftover non-Ferris glimpse of the parked hull (PR #21 still had a small apron and boardwalk fraction of a 12 × 3.5 m dome). `W_SILVERSLIVER` can stay if it never becomes the saucer shape off the wheel.
- **Two-wheels** (PR #18 MiddlePier vs Pier 4) is **not** decided by t414u. Do not treat t414u as switching the MiddlePier wheel off.

---

## Addendum 1 Dec 2026, later (CEC t420u) — paper only; no repo or game edits

**Source of the lock text:** `saucer_visibility_LOCKED_20261201.md`. Relayed as CEC t420u. Replaces the strict t414u "saucer only from the Ferris" reading in the addendum above. **Act balance stays about 8 / 39 / 18. Pier 4 Ferris is unchanged.** Two-wheels is still CEC's.

1. **P2.94 / t284u / PR #15:** keep as the **first** Lookout telescope look only. Saucer slowly moving through the sky. Not the grounded craft. Not on later telescope looks. This closes open Q3.
2. **Grounded saucer:** only from the **top** of the Pier 4 Ferris, near the lighthouse, hidden among the trees (PR #21 `SaucerSpot`). Not lower on the wheel, not from the ground. This replaces "ride view Ferris-only, yard needs CEC."
3. **P2.207 / Valiant beach "you saw it dip":** **parked.** Valiant is not needed for now. This closes open Q4. The row stays in the Act 2 CORE list so §4 stays **8 / 39 / 18**.
4. **Lighthouse land:** the player cannot find the saucer or see it up close. They can know it is in the trees. **No yard / hollow close-up.** This closed open Q5 under t420u. Drop the §2.2 walk-in, latch, and "saucer under net and needles" close-up from this proposal. A Vane / Wren ground clue may only tell the player it is there, not show the hull. *Lock 4 and Q5 later amended by t424u; see the addendum below.*

Leftover grounded-hull glints recorded in the lock file (boardwalk, Pier 3 mid, lighthouse apron, measured on `95889cd`) would break 2 and 4 under t420u. After t424u they still break lock 2 and "not visible from the ground before the gate can open." They are not the gated hollow walk-in. Screens are still a proposal, not a build.

**Still open:** Q6, two-wheels (MiddlePier vs Pier 4). t420u does not switch the MiddlePier wheel off.

*Paper only. No repo or game edits.*


---

## Addendum 1 Dec 2026, 3:34 PM PT (CEC t424u) — paper only; no repo or game edits

**Source of the lock text:** the amendment at the end of `saucer_visibility_LOCKED_20261201.md`. Relayed as CEC t424u, 1 Dec, 3:34 PM PT, his own words. This **changes t420u lock 4** and the t420u narrowing of **t407u** / Q5. Locks 1–3 still stand. **Act balance stays 8 / 39 / 18. Valiant / P2.207 stays parked. Pier 4 Ferris is unchanged.** Two-wheels is still CEC's.

### The amendment, as folded here

- A **gate** on the hollow path to the grounded saucer (PR #21 `SaucerSpot`) stays shut until after the Pier 4 Ferris reveal.
- After that, the player may walk in and see the saucer up close if they choose. Optional Act 3 visit, not CORE, not required for any ending. No landing.
- Before the gate can open, lighthouse land still cannot find it or see it up close. They can know it is in the trees. Grounded craft still only from the Ferris top until the gate can open. Not lower on the wheel, not from the ground.
- Gate is design lock only. Not built, not merged, not imported. Brautigan is siting the gate as a proposal only. Apron ridge/pines and the town-ward saddle lip are still proposals and still need CEC's yes.
- Optional t302u-style visits on top of the 65 CORE go from about 8 to about 9 if the hollow close-up is counted. CORE hours stay 10.5 h. The close-up is not a new CORE row.

*Paper only. No `PUZZLES.md`, repo, or game edits. Lock file not edited.*
