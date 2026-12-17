# Inspira proposals after t302u — PROPOSED, 2026-11-12

**Status: all PROPOSED** unless a line restates existing CANON. Add-only, 1840–1920. No moon-logic gates: every step is fairly clued in the world or the journal. PSY-CORP gives hints only.  
**Does not edit** `PUZZLES.md`. **Does not commit.**  
**Source:** CEC t302u, 2:10 AM PT, logged at the end of `lore/IDEA_LEDGER.md`. Also t301u (booth and Halt stay on PierMain; Ferris **code** stays on MiddlePier; BuildingPier is Pier 1; Brautigan is measuring whether a wheel fits beside the Arcade).  
**Counts / pier map:** `savepoints/inspira_pier_rebalance_PROPOSED_20261112.md` and CEC’s yes to Brautigan’s map (Pier 1 Building, Pier 2 Middle, Pier 3 Main+Market, Pier 4 new E1 deck, Pier 5 boathouse slipway; Cave and Far-side are scenery).

New row ids below are proposal labels only (`P2.F1`, etc.). They are not canon and are not to be written into PUZZLES.md until CEC says so.

---

## A. Ferris wheel beside the Arcade (if it fits)

Brautigan is measuring. If it does not fit, this section waits; the existing wheel idea in P2.137 / P2.144 stays on the books. **The live Ferris code on MiddlePier (`carnival_pier.gd`) is left untouched.** If the Arcade site is approved, the plan is to relocate that code later, not to edit it now.

### Carnival games out front (3–4, period, 1840s–1920s)

Claw, Skee-Ball and pinball stay parked inside the Arcade as they are (CEC t123u / t301u; machines into main still later). Out front, none of those three.

| # | Game | Period note | Use |
|---|---|---|---|
| 1 | **High Striker** (strength bell) | Mid-19th-c. boardwalk staple | 1 Groten a swing; a prize flag or a Groten back at the bell. Watcher swings; the Revenant can only rattle the pointer (gag, no prize). |
| 2 | **Hoopla / ring toss** over glass bottles | English and American fairs, 19th c. | 1 Groten for three rings. A cheap shell or ticket; nothing required sits behind a win. |
| 3 | **Aunt Sally / knock-down dolls** | Victorian fair | Soft balls, three throws. One doll can wear a tiny Echo hood as a joke, never a required clue. |
| 4 | **Lucky dip / bran tub** | Period children’s stall | 1 Groten, always a trinket (button, boiled sweet, paper flag). Optional fourth stall if space allows. |

Optional flavour only: a weight-guess or coconut shy. No new required prizes. Tokens and tickets stay Arcade-internal.

### The ride beat (PROPOSED `P2.F1` / night `P2.F2`)

**Who rides:** turns between them, after the hand-off (`F_DUAL` or P2.220). Before the hand-off, the Watcher buys the ticket and sits; the Revenant can ride along unseen, or wait on the ground. After the hand-off the player may send either up, or both in neighbouring seats (one Groten covers the pair). The seat squeaks. The wheelman line from P2.137 can stay: *“Hold your hats, ladies. Hold your ladies, gents.”*

**What each sees from the top** (look down and all around; things visible from nowhere else):

- **The Watcher** (binoculars allowed): the whole beach and boardwalk; a **fenced yard and a pale roof-flash among the trees on the lighthouse side of the Woods**, not on the Lookout apron and not on the spit (`J.yard_roof`, first time). He can also still read the older P2.137 views if those are kept: Echo dig holes spiralling toward the dead tree (`J.dig_pattern`), Pier 2 night loading, Pages’ satchel on the picnic table.
- **The Revenant** (no binoculars; he can tip the brake as in P2.137 so the gondola hangs): the same yard, but the roof-flash reads as a **round, too-smooth disc** half under branches (`J.yard_disc`). He cannot name it. PSY-CORP scientists on the beach never look up; if asked later they give a hint only (*“Atmospheric research. Don’t loiter.”*).

**Intel / new area:** the first clear view of the yard sets `ferris_saw_yard` and a journal line. The yard (PROPOSED `R2.09y`, “Keeper’s Kitchen Garden” or “the old lamp-yard”) is a small enclosed patch **near the Woods, on the lighthouse side**, reached on foot only after the view. It is the approach to item **D** (the parked saucer). It is not a pier, not closer to the Sealab, and it does not move the lighthouse.

**Gate, flags, hints:**

- Day ride: existing `W_TOURIST_WAVE_3` (or, if the wheel is up beside the Arcade earlier, `W_FERRIS` once carpenters finish) + 1 Groten. First story look from the top is free once per view, then 1 Groten, same courtesy as the coin telescope. Night ride still needs Nell in the motor (P2.144) if the wheel otherwise stalls after dark.
- Flags: `W_FERRIS`, `ferris_top_view`, `ferris_saw_yard`, `J.yard_roof` (Watcher) / `J.yard_disc` (Revenant). Night: `ferris_night_view` (existing).
- H1: *“Higher than the pier, lower than the cliff. The trees by the light keep a yard the roads don’t mention.”*
- H2 (after one ride without looking around): *“The seat squeaks at the top. That’s the place to look.”*
- H3 (after Eye on the journal page twice): *“A roof that isn’t a roof, in a garden that isn’t on the map.”*
- Fairness: the yard also gets a ground clue so this is not the only way in — Vane, asked about a garden by the Woods, mentions *“the old lamp-yard; I don’t go past the gate”* (H2-quality, after `ferris_saw_yard` **or** after Almanack talk). Wren’s forecast sheet can margin-note *“light in the trees, not the tower”* on a Silversliver week. No lunar gate.

P2.147’s sideways juniper, still visible from the top, is unchanged.

---

## B. Sea Scorpions gift — five options (CEC picks; none chosen here)

The thank-you is a **gift** that helps a story or puzzle along (CEC t119u). Act 1 stays binocular look-only. Popcorn is spent on the throw, not reused as crow feed. Distinct from Pinch and from the Pier 4 unicyclist.

| # | Gift | Helps | How |
|---|---|---|---|
| 1 | **A spliced stub of copper telegraph wire** and a fisherman’s word that *“the other end is under the dead tree, if you ever need a line to mend.”* | **P2.205** (mend the beach TELLEFONE), also soft-helps **P2.12–P2.13** (cut wire already found). | Gives `I.copper_wire` (or a stub that Mrs. Crumb will finish for 1 Groten at R2.14s, **P2.158**) and `J.wire_under_tree`. The detector route and the low-tide trench stay valid. |
| 2 | **A small barnacled sounding lead** marked in fathoms, with a notch at 23. | **P2.15** (Pier 5 beams / daily Groten), **P1.07 / P2.66** (crate / batch 23), flavour for **P2.135**. | The lead is a clue, not a key: Eye + existing journal already point at 23. On Pier 5, Hand on the marked pile with the lead in pocket makes the Groten easier to spot (no new required tool). |
| 3 | **A letter of introduction to Hiram and Morwenna**, oilskin, signed with a lobster-claw print. | **P2.09** (hiring the canoe fishermen) and **P2.20** (canoe). | If Key B is not yet won, they will hear the Watcher out without the fortune ticket **or** they knock one Groten off the meat-nugget stop. If P2.09 is already done, they offer one free earlier slip run (flavour, not a skip of the three keys). Introduces them as important if you have not met them. |
| 4 | **A dented silver bait-tin** that “came off a crate they shouldn’t have opened.” Inside: a folded PSY-CORP slip (*Specimens: Return to Sea Lab*) and a smear of brine. | **P2.140** (Humanfish bucket on Pier 2), **P2.125** (Lief carriers), hint-level Sea Lab only. | Sets `J.crate_behind` and points at the Pier 2 stacks. Does not name Oliver or explain the Lab. The bucket can still be found by Eye alone. |
| 5 | **A dry, unnamed calling card** that reads only *Gorsch — odd jobs, anywhere the boards don’t meet,* plus a dropped tool tag. | Introduces **Gorsch** (Marlowe ledger connector; not yet a PUZZLES row). Soft-helps later booth / clock / crate beats (**Marlowe #5, #13, #17, #20**). | The card is an invitation to find him under a thin pier (see §H). Returning his later-dropped ID still earns the gossip. No new required gate. |

A prior “Sea Lab depth tag” thank-you was never locked and is not reused here (Gordo’s rescue is a different beat).

---

## C. Great Gordo’s Sweet Emporium — location and lab-door puzzle

### Location comparison

| Site | Fit | Crowding (rebalance primaries) | Risk |
|---|---|---|---|
| **Boardwalk** (recommended) | EST.1889 shop fronts the everyday walk between town and beach; matches “layer on, don’t change landscape.” Near other shops without sitting in the Arcade or the locked Eighth Channel stage. | The boardwalk itself is not a crowded puzzle room; Beach is 44, Pier 3 family 54. | Must leave the Arcade front clear if the Ferris sits there (§A). Keep-out: Eighth Channel stage. |
| Beach, among the net shacks | Close to the lamprey rescue (he is found washed up, then later in the shop). | Beach already 44 primary rows. Adds more traffic beside the booth, Bureau, and stage keep-out. | Easy to crowd Act 1 sand. |
| Thin pier (4 or 5) | Would give a thin pier a destination. Pier 4 is leisure (4–6 rows); Pier 5 is craft (6–7). | Helps the split, but a packed sweet shop fights Pier 5’s slipway job and Pier 4’s carnival mood if the wheel also moves. | Shop plus lab is a lot of interior on a short new deck. |

**Recommendation: the boardwalk**, on the town side of the beach shacks, not against the Arcade doors and not on Eighth Channel ground. The rescue can still happen on the beach; the player later finds the same man behind his counter. If CEC prefers a pier, Pier 4 is the less bad of the two (leisure / promenade), not Pier 5.

### Lab-door puzzle (PROPOSED `P2.G1`)

**Goal:** open the door to Flabberghast’s candy lab behind Gordo’s counter. Gordo will not open it himself (*“That’s Flabberghast’s side. I don’t go in since the swim.”*).

**Steps (fair, no moon, existing pieces where possible):**

1. **Rescue first (already CANON):** Watcher yanks the lamprey off Gordo on the beach and throws it to the seagulls. Gordo is later in the Emporium. Do **not** also ship a Nasty Little Taxman rescue (§E).
2. **Ring the brass service bell** already shortlisted for the counter (“Ring for Sweets, Wait for Wonder”). Flabberghast answers from behind the counter and serves; Gordo, out front (t380u), greets and talks. Flabberghast guards the lab door and will not open it himself. Eye on the back door: a brass plate, *FLABBERGHAST — LAB — KNOCK ONCE, THEN ONCE MORE AFTER THE KETTLE.* The door is locked.
3. **Clue 1 (world):** a slate on the counter, Gordo’s hand: *“Formula stays shut until the kettle sings and the scale agrees. No lamprey. Never again.”* A second line, fainter: *“He left the little key at the Tavern again. He always hangs his goggles by the stock pots.”* (Dali already proposed goggles on a hook in the lab; they can also be seen through a crack, or hanging in the kitchen window.)
4. **Clue 2 (character):** Cookie (R2.06k) or Lynn, asked about sweets, mention *“Gordo won’t boil without a borrowed kettle-whistle; he used to send Flabberghast to the Tavern for steam.”* Alternatively, the Almanack herb page (already in P2.103–105) notes a candy-leaf that steams in hot water — flavour, not a lunar gate.
5. **The key:** Flabberghast’s **little brass key** is not in the shop. It is on a hook in the **Tavern kitchen** (Cookie will hand it over if you have rescued Gordo, or the Revenant knocks it off the hook). That reuses Cookie and R2.06k.
6. **The kettle:** use any existing kettle / tea / coffee source already in town (Tavern hearth, or the Coffee-Headed Man’s flask from **P2.268**, poured into Gordo’s counter kettle). When the kettle sings, use the key. The gold balance scale already shortlisted for the counter tips if a legal ingredient is in the pan (kelp from **P2.141**, or a Groten’s weight — one Groten, refunded). Lamprey-anything is refused (Gordo’s vow).
7. **Door opens** into a small lab (yarn-dolls stay a separate track). Flabberghast may be in later; for this beat the room can be empty except for goggles, jars, and a “Lamprey-Free Since That Swim” sign (Dali’s idea).

**2026-11-19 note (t380u, PR #19 a940bb5a):** Gordo now stands in front of the counter and Flabberghast behind it, so Flabberghast is the one who answers the bell and guards the lab door. He is present but has mislaid his key at the Tavern, which keeps the key step unchanged. Geometry is unchanged.

**Soft-lock check:** the key has two gets (Cookie hands it, or the Revenant knocks it). The kettle has two heats (Tavern, or P2.268 flask). The scale accepts kelp **or** a Groten (Groten has several daily sources: Victrola P2.06, tide/beams P2.15, Valiant shells, crows). Rescue is required to meet Gordo in the shop, but the door is never the only way to a later required item. Nothing in the lab is on the A/B/C path unless CEC later places one there. No timer fails.

---

## D. Saucer in the woods near the lighthouse (the “unless we DO” beat)

**Keep existing CANON / written beats:** Lookout coin-telescope sighting of a SilverSliver in the clouds (t284u); Valiant arrives the dawn after a silver night; **P2.207** on the beach, he glows and salutes, the craft dips, *“They know I am here. That is enough, for now.”* **Why he came stays open.**

**We do not see it land** — unless the player follows this optional path.

1. After `ferris_saw_yard` (§A), the journal notes a yard by the Woods on the lighthouse side. Vane’s or Wren’s ground clue also works if the player never rode (§A, no single-path gate).
2. The yard gate is a simple latch (Watcher) or a tip (Revenant). Inside: a kitchen-garden gone to seed, a shed, and, under the far trees, a **parked saucer** half-covered with net and pine needles. No landing cutscene. It is already there, quiet, slightly too clean.
3. Flags: `saucer_parked_found`, `J.saucer_yard`. Valiant, if brought or if found there on a later Silversliver night, will only say it is *“waiting,”* not why. PSY-CORP, if they ever glance this way, offer a hint (*“weather balloon”) and move on.
4. Timing: Act 2 after the Ferris is up, or later; not required for P2.207, which still plays on the beach. The parked saucer is a second sighting, not a rewrite of the first.
5. The yard can also show P2.147’s sideways tree at a distance, so the two lighthouse-side secrets sit in one neighbourhood without merging.

---

## E. Bureau-Crab tax (“Nasty Little Tax Man”)

**CANON (t302u):** the “Nasty Little Tax Man” is **not** a person and **not** Gordo. It is a euphemism for a Bureau-Crab: the Bureau of Sand charges you a tax for standing too long, **and too near**, the Bureau.

### Mechanic (PROPOSED)

- A short **proximity + dwell** check around the Bureau of Sand (R1.04 exterior / lunch table / ramp — the sandcastle office already on the beach).
- After a fair warning (a crab coughs, *“Loitering tax, if you please, you’d best move or pay”*), if the Watcher or the player-character stays inside a small radius for too long, a Bureau-Crab issues a **1 Groten** ticket (`I.loiter_notice`, once per Day unless you stay again).
- First visit in Act 1 is a **warning only** (teaches the joke; no charge while the player is learning the lunch table, P1.04).
- Payment is in Groten, on the spot or at the reception window (P1.06 still uses the interior for Form 8; this tax is separate and never blocks the permit).
- The Revenant is not charged (they can’t be seen); if only he loiters, a crab looks puzzled and walks away. That is the clean **way around** it, plus: step back outside the radius, sit on the far beach bench, or buy a one-Day *“Permit to Remain, Embarrassingly Close”* for 1 Groten if you need to stand there on purpose.

### What this replaces or fixes

These treated the Nasty Little Taxman as a **person** and/or folded him into Gordo. They should now read as the crab tax, or as **Gordo’s lamprey rescue only**, not as a second diver:

- `lore/inspira-archive-placement.md` row 18 — “Nasty Little Taxman” Act 2 bench rescue, lamprey yank, Sea Lab depth tag (the tag was already not locked).
- `lore/IDEA_LEDGER.md` 10 Nov recommended collapse of Taxman into Gordo (superseded by t119u + t302u: Gordo is Gordo; Tax Man is a crab euphemism).
- `lore/characters/harbour-folk-batch-v42.md` and `lore/characters/archive-build-route-v42.md` — Taxman diver as a rescue mini-scene.
- Any leftover “diver gives a depth tag” thank-you.

**Do not** remove or rewrite Gordo’s CANON rescue (lamprey, seagulls, vow, shop). **Do not** ship a second identical lamprey rescue.

**Related existing rows to keep, and to rhyme with, not replace:** **P2.87** (a Bureau-Crab fines the Watcher a Groten a day for the overdue book) and **P2.88** (fines him again near Pages’ table). Those are late-book fees, not loitering. The new tax is only for standing too long too near the Bureau itself. Townsfolk already say *hard up*; a new slang joke can be *“the nasty little tax”* meaning that crab, never a man’s name.

---

## F. The Frozen Man’s cube — two options

Attachment to **Selkie**, not Sirena, is CANON. The father / debt / mafia / castle fork stays unlocked. Distinct from proximity-wake extras. Neither option places the cube on the Act 1 beach unless CEC later asks.

### Option 1 — Hidden, perhaps never found

The cube is real, somewhere off the maps the player is given. Times and tourist rumour still seed “a man in ice,” so the idea exists in town. No required row, no cave put-in, no Act 3 gate. If the player never finds it, that is correct. Selkie, if asked about her family, may look at the water and change the subject; the Watcher may already be hiding her without knowing about the ice. The Zendik-like Echo commune, still only an IDEA, is not used. Mysteries stay open (including who he is to her).

### Option 2 — The Hooded Echoes found it and keep it deep in the cavern

They brought the cube down past Selkie’s nook (R2.12a, near the mouth) into **R2.12b** or a short alcove deeper than the meeting chamber. She does not have to look at it if she does not walk that far; they treat it as a “held thing,” in the spirit of the Zendik-like commune IDEA (shared stores, rules, a thing kept for reasons they only half explain). They do not thaw him and they do not explain the debt or the wedding. The player may find the cube only after the Echo hideout path (P2.79 / P2.99 / Nell’s lantern P2.149). Selkie, if told, can confirm the attachment without picking a fork (*“I know that face. I swam away anyway.”*). Optional, never required for Ending 2. The Echoes may leave a single blanket on the ice — a quiet rhyme with the Watcher’s blankets for her.

CEC can pick 1, 2, or 1-unless-the-player-goes-deep (Option 2 as a discoverable secret inside Option 1).

---

## G. Ship-bottle / Sealab / Moon — every part found in the lore

Listed so CEC can see the whole thread. Status as in the files. “Built” means in the main game on `origin/main` as of the 12 Nov audit, not merely a mesh in a work folder.

| Part | Ids / people / things | File | Status | Built? |
|---|---|---|---|---|
| Merriweather scroll bottle | `I.old_bottle`, P2.251, Albert and E. Merriweather, P2.218–P2.219 | `game/PUZZLES.md`; claw fill notes | CANON object split; row approved v38 | Claw / bottle play not in main (arcade machines later; claw look left as-is) |
| Ship-in-bottle (second claw bottle) | `I.ship_bottle`, P2.248 specials | `lore/bottle-ship-pirate-thread-v42.md`, `lore/claw-fill-mountain-v42.md` | CANON as a second object (5 Nov); one-of, no refill with other specials | Not in main |
| Magnifier shows tiny crew | `I.prize_magnifier` (Dorcas shelf, P2.240) | same | PROPOSED look-at | Magnifier is a listed prize; crew reveal not built |
| “Little Mercy” connecting storyline (find, magnify, rumour, music/dreamcatcher/hatch, unshrink vignette, Moon soft echo) | Beats 1–6 | `lore/ship-bottle-sealab-moon-storyline-v42.md` | PROPOSED optional side; not A/B/C | Not built |
| Unshrink / Sealab / Moon **links** | — | CEC 5 Nov, IDEA_LEDGER | CANON as pieces to use | Not built |
| Rumour of a Sea Lab “accelerator hiccup” / cork-sized ship | Times tip, lab-coat bark | storyline v42; older bottle-ship file also lists portal / fused men / walking into walls / frozen-a-week as **allusions only** | PROPOSED flavour; hint-level; Lab never shown whole | Not built |
| Dreamcatcher helmet | `I.dream_helmet`, P2.252 Crowther, then pass to the band | PUZZLES; `savepoints/inspira-v41-band-idea.json` | Crowther helmet row approved v38; band pass PROPOSED | Not in main |
| Eighth Channel stage + Sirena buoy as unshrink shore | Stage locked final; Fell hears Sirena = CANON | IDEA_LEDGER; bottle-ship file | Stage locked; unshrink still PROPOSED | Stage built and locked; unshrink not built |
| Pirate on the Moon / hint line | P2.189 Lynn’s story, P2.190 binocular fire and digits 2-7-2-8, P2.191 PierMain dial-out calls (booth stays on PierMain, t301u), P2.192 operator reveal, P2.199 alt digits on the brass bell, P2.205 splice, P2.206 Moon rings TELLEFONE, `moon_pirate_known` | `game/PUZZLES.md` §Valiant / Moon | Written, CEC v33c; optional hint line | Booth exists on Main; Moon calls / splice / crater not built as play |
| Valiant Silversliver tie | P2.193, P2.207, telescope sighting t284u, `W_SILVERSLIVER` | PUZZLES; IDEA_LEDGER | CANON arrival / sighting; why-he-came open | Character draft only; not in main |
| Brother Octopus / Oliver lab bottles | `W_BOTTLE_n`, P1.08, P2.46, P2.47, P2.62, Ending 4 / shared CS.12 cliffhanger | PUZZLES, STRUCTURE | CANON; **stay separate** from `I.ship_bottle` | Bottles not fully played; Sea Lab never visited |
| CS.20 Ape Escape on the rig | P2.118 view, P2.119 | PUZZLES | PROPOSED cutscene | Not built |
| Claw restock rules, plush vs one-ofs | P2.248, P2.274–278, CEC 5 Nov / 1 Nov | PUZZLES on main; ledger | CANON rules | Cabinet look left as-is; fill not merged |
| Open CEC picks still in the storyline file | Unshrink as vignette vs rumour only; hatch trigger (band / helmet / either / buoy); Moon pirate says cousin vs same crew vs dodges | storyline v42 §picks | Unanswered | — |

**Explicitly out:** required claw spend for a finale, replacing Oliver’s bottles, explaining Employer / watches-FOR / Watcher age, hybrid combat, portal dungeon, travel to the Moon.

---

## H. Michael, Marlowe, the band, and the sundial — on thin piers

Make all four work, lightly, and put **new** beats on Piers **2, 4 and 5** (Middle, new E1, boathouse). Existing locked homes (Eighth Channel stage, beach booth, Library) stay. No moon logic. New ids are proposal labels only.

| Beat | Row id | Pier / place | Note |
|---|---|---|---|
| **Michael** night 1 (shape in a doorway) | existing Act 1 Alley beat in `michael-character-v41.md` | Alley (keep) | Brief; he is gone if you look away. |
| **Michael** night 2: he predicts a small thing that later happens; `J.michael_right` +1 | PROPOSED **P2.M1** | **Pier 2** (Middle), dark seaward end, under or beside `q_small_ship` after the harbour is open | “I can neither confirm nor deny.” Not in daylight. |
| **Michael** night 3: same, a different small prediction | PROPOSED **P2.M2** | **Pier 5** slip, night, among the piles | Spreads him off the Alley. |
| **Michael** booth overhear (cadence on the dead receiver after the Caller vanishes) | already proposed in the v41 dig packet | Beach booth (keep; not a thin pier) | Optional tick of `J.michael_right`. |
| **Michael** Act 3 look-UP | existing; walker in the procession packet | Procession / P3.14 | If `J.michael_right` ≥2, the “41st lamp” note. |
| **Marlowe #1** returning book gag | PROPOSED **P2.M3** (ties **P2.80–P2.82**, **P2.208**) | Starts at Library (Rowena anchored); the soggy copy **turns up on Pier 4** the next Day | Thin-pier find, Library payoff. |
| **Marlowe #20** / Stork / Return When Ready crate | existing crate tease + Stork CANON | Stork **lands on Pier 4** (non-crowded; rebalance). Crate still washes Act 2, opens Act 3 night (§I) | Do not invent crate contents twice. |
| **Gorsch** (ledger connector) first seen | PROPOSED **P2.M4** | **Pier 5**, under the slip, fixing a bent pile; later may leave his ID at the Carrion Crow | Gift option 5 can point here. |
| **Marlowe #5 / #13** flavour (barnacle clock, lost hour) | PROPOSED **P2.M5** | **Pier 2** or **5**, a clock Gorsch is scraping barnacles off | Time flavour only; Midnight Caller still only in the beach booth, night, not a chatty NPC. |
| **Band:** Crowther gets `I.dream_helmet` | **P2.252** (keep) | Tavern | Anchored. |
| **Band:** helmet passed; Ingrid’s flowers already around the locked stage | PROPOSED **P2.B1** | Stage stays locked. A **rehearsal notice or tin bucket for coins** can sit on **Pier 4** on Market or tourist Days | No stage rebuild. Piano-on-stage still needs a separate yes. |
| **Band** comeback with Sirena | existing v41 idea | Locked stage + buoy; optional 0915 under P3.11 | Act 2 victory lap or procession underscore; not a pier build. |
| **Sundial** placement | PROPOSED **P2.S1** | **Pier 4** landward end, a small garden dial (or a spare on Pier 5 if 4 is full of carnival) | Readable morning / afternoon / dusk shadows only. **No moon marks.** With the Wanderers’ Almanack (**P2.103–P2.105**) open, it names the next Echoes **star-night sign** as flavour for procession timing, never a gate. |
| Almanack itself | **P2.103–P2.105** | Vane’s shack (keep) | Anchored to Vane. |

Soft-cut stays as in the v41 dig table: no long “Star People” lectures, no twenty required Marlowe quests, no cooking sim.

---

## I. Procession photos and crate (Inspira’s call)

Poetic payoffs for **the Watcher**, **memory**, **the unfinished**, and **return when ready**. No birth year, no answer to what he watches FOR, no naming of the Widow’s husband, no PSY-CORP reveal. Builds on, and tightens, `lore/act3-procession-photos-crate-v42.md` and P3.02 / P3.14.

### Three messenger photographs (the blanks at P3.02)

The seven aged boats already wash ashore. These three blanks develop when Mr. Nimbus’s cloud, a lamp, or the crate strip (below) is held to them. They are not proof of a date.

| Photo | Subject | Caption (in the Watcher’s later hand, short) | Metaphor |
|---|---|---|---|
| **A** | A boy on wet pier planks, face half in fog; a second figure kneeling just behind him, almost the same coat. | *“I have been here. I have not yet been here.”* | Memory that arrives before the life that should have made it. The kneeling double (hinted in P2.203) stays unnamed. |
| **B** | Coat and binoculars at dusk, face turned away, looking not at the town but at the gap where a light should be. | *“Keep the line.”* | The Watcher’s work: to look, and to stay, without being told why. Could be yesterday or a hundred years ago. |
| **C** | An empty beach at first glance; a wedding party faded into the spray; one guest holds a black rose, not quite offering it. | *“Return when ready.”* | The unfinished life, the Widow’s rose, Selkie’s un-had wedding, the invitation the crate will echo. Whose wedding stays open. |

### Return When Ready crate

Washes up in Act 2, stencilled **RETURN WHEN READY**, locked until `A3_NIGHT`. The Stork has worn the same stencil on a satchel tag (Marlowe #20). Inside, one tight package:

1. **A folded departure-board slate**, chalked only **LATER** — the Halt board’s word (R2.16), and the Watcher’s own last word in Ending 6 (*“Later.” / “Yes. I will be here, later.”*). The unfinished departure, kept.
2. **One unpunched third-class single**, no year, no destination — a ticket that was never used. The Revenant’s unmade journey; not a key, not a new map.
3. **A strip of blank messenger paper** that matches the boats. Held to a lamp or to Nimbus, it finishes whichever photo is still empty. Memory, developed when you are ready, not before.
4. **A single dry black-rose petal**, not a whole flower (the Widow’s rose in P3.15 stays hers). A bookmark for a funeral the Watcher may only now attend.

Halt claim tickets are **not** in this package (they remain a spare if CEC still wants a soft Halt visit). Nothing here gates P3.15. The crate means: you may come back; you need not finish; the harbour will keep the place.

Walkers stay as in the earlier packet (Nimbus, Echoes / Kaye, Merriweathers if unfinished, Valiant, optional Michael, optional piano-husband, optional Stork). Any three still enough for P3.14.

---

*PROPOSED 2026-11-12, ~2:12 AM PT, from t302u and the files already in hand. Wrapped for a usage pause; no further research after the wrap order. No PUZZLES.md edit, no commit.*
