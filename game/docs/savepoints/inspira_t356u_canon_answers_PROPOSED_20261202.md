# CEC t356u: canon answers, plaque and epilogue options, renames (PROPOSED)

**Status: PROPOSED, paper only.** 2 Dec 2026 (PT). Authorizing owner message: pt356u. No commit, no push, no repo / game / PUZZLES.md edits.
Source short names: PZ = `game/PUZZLES.md`, DL = `game/DIALOGUE_LORE.md`, STR = `game/STRUCTURE.md` (all as on `origin/main` `95889cd`), LED = `lore/IDEA_LEDGER.md`, PKG = `lore/act3-procession-photos-crate-v42.md`.

## 1. Applied rulings (CEC t356u)

| # | CEC said | What it does on paper | Open |
|---|---|---|---|
| 1 | Old Tobias the Humanfish is in a **pail of water on the pier, next to a bench, not on it** | Pail stands on the deck **beside** the Pier 3 end bench (head and ear-trumpets over the rim). The bench is free for a person. Three Tobiases stay separate (DL §1.52). See section 2 | Act 1 gating still stands (`old_tobias_bench.gd` shows him in Act 1; he must be hidden until `act >= 2`, t333u) |
| 2 | Rename **Peg** to **Andria** | Done in the notes (hints note, Act 2 note, gap list). **Andria** is a Tavern **regular** (DL §1.48 / §1263: voice-only pot-girl behind the kitchen door, R2.06k). The in-game bartender figure currently labelled "Peg" (`tavern_dressing.gd`, `interior_tavern.gd`, `patrons.json`, `INT_TAVERN.json`) becomes **Andria, a regular**. Bartenders stay **Vespera Thoms** and **Brandy** | Builders: change the display label first; leave node / clip keys until Dali decides. "Peg-leg's ship" (DL line 87) is a different Peg and is unchanged. PZ line 1146 and DL line 1263 still say Peg (source docs, not edited) |
| 5 | The Widow's late husband is **Baudelaire** | Notes now say Baudelaire (replaces the "Captain Elias Ravensworth" suggestion; LED line 153 / PKG). I wrote **Baudelaire Ravensworth**: **assumption**, CEC to confirm the surname | Where the old suggestion survives: LED line 153 |
| 5b | **Marlowe** is the proper spelling | "Marlow" fixed in the notes. Code / data still say "Ishmael Marlow" (townsfolk JSON, `dialogue/lines.json`) | **Two Marlowes now:** Ishmael Marlowe (T0 extra) and Archivist Marlowe (LED; BAL §2.7). Keep them as two people (suggest cousins) or merge: CEC's call |

## 2. Old Tobias, the pail and the bench man

- **Built:** `old_tobias_bench.gd` (CEC yes, 5 Nov) puts a Humanfish in a pail, named "Old Tobias", **on** the Pier 3 end bench (bench hint (1.6, 0, -40.5)).
- **CEC t356u:** the pail is on the pier beside the bench. Fix is placement only: stand the pail on the deck at the bench's end and change the look line from "on the bench" to "beside the bench". The bench itself becomes free.
- **Is the separate bench man still needed?** Tobias, the Pier 3 bench man (with Mr. Nimbus; P2.201 / P2.208) is **optional**: P2.201-204 are optional, P2.208 folds into P2.82, and P3.11 has a fallback ("Nimbus closes the ledger on the spot"). **He can fold away without breaking any CORE row**, but then Nimbus loses his bench, his intro and the "Tobias and Nimbus" joke. **Recommendation: keep him.** Now that the pail sits beside the bench, the picture is clear and funny: a man on the bench, a deaf fish in a pail beside him, both named Tobias on purpose (DL §1.52 "all three on purpose"). If CEC would rather simplify, fold the bench man into Nimbus's own bench and give the Humanfish the whole spot.
- **Act 1:** both the figure and any bench man must be absent in Act 1 (t333u) and appear at `act >= 2`. This is a Watcher gating job (gap list A1-PE8).
- **Question for CEC:** PZ puts all eight Humanfish in a dented silver bucket behind the PSY-CORP crate stacks on Pier 2 (P2.140, CS.22), and Old Tobias is fed at the Tavern grill (P2.153). A lone Old Tobias in a pail at Pier 3 (the built figure) is a second position for him. Is he a scout who sits out, or should he be in the Pier 2 bucket? Either way he stays out of Act 1.

## 3. Research answers

### a) A great third procession walker

- **Top pick: Baudelaire, the Widow's late husband, the piano-husband ghost.** He walks beside, a little *inside*, the self-playing wandering piano; no name spoken in the procession (PKG row 4, line 21; LED line 179: "the widow's late husband can be the man/ghost trapped in the wandering piano, and he gets a name"; CEC now supplied it). Why he is the right third: (1) his own widow's sentence is P3.15, so seeing him on the line **sets up** that beat without duplicating it (PKG line 3: "Widow funeral stays P3.15-16"); (2) the piano's unfinished bar echoes the Pale Child's song (P3.08), so the town's loose threads rhyme; (3) it needs no new name (Q3 line in the Act 3 note: "whoever is third on the line; no new name") because CEC has just named him. **Caveats:** the Eighth Channel stage is locked and the piano is only PROPOSED (PROPOSED_wandering_piano_and_times_sightings.md; LED line 74: "ghost or alive undecided"). Without the piano he can walk alone, hat in hand, humming one bar, and the piano is a later add.
- **Alternate 1: Michael.** The only townsman looking **up**; mutters "when the 41st..." if `J.michael_right` >= 2 (PKG row 3; `michael-character-v41.md`). Ties to P3.07 (the 41st lamp) and P3.12 (the Red Booth look-up). Already built as a character; lowest build cost.
- **Alternate 2: Kaye with Old Hoodie.** Hood down, the crow on his shoulder, or watching from the Carrion Row steps if `kaye_stood_down` (PKG row 1; P3.20 / `corvid_kin` >= 4). Pays off crow rapport. Counts as one walker; if Kaye is already the Echoes' variant, use Michael instead.
- Reminder: Valiant and the Silversliver cue are dropped for v1 (Q5); the first three walkers passed count automatically (Q3); P3.14 stays optional.

### b) Which Act 2 slang word is meant (P2.12)

- **What the puzzle needs.** PZ line 744 (P2.12): `T_DEEP_NIGHT`; "Interrogation slang match with the lead digger" (a menu pick; a wrong pick costs nothing but a gag, PZ line 56). **PZ never names the word.** The four named so far are *hard up* (P1.04), *scuttlebutt* (P1.05), *landlubber* (P2.02), *splice the main brace* (P2.06) (PZ lines 52-55). So the word must be one the player has **already met** by that night.
- **Suggestions (period-plausible, fit the Echoes / dig):**
  1. **"pipe down"** (top pick). The PZ glossary gives it to the Hooded Echoes (PZ line 1741: "pipe down, peach"). Seed it in P2.11 where the Caller whispers ("...shhh... it's listening..."): the Caller's last word before the player calms him is "pipe down". Journal entry `slang_pipe_down`.
  2. **"peach"** ("to peach" = to inform on someone; same glossary row). Suits a secret dig and a nervous leader ("We don't peach."). Slightly less obvious to a modern reader, so give it a journal hint.
  3. **"dead reckoning"** (navigating by estimate without a landmark; glossary: on the water). Suits "we dig for a wire we cannot see"; seed from the tide table (P1.05) so the player has seen it.
- **No match needed to progress:** a wrong pick keeps the dig open (consistent with PZ line 56 and the new no-dead-end rule).

### c) Giles, the blimp scientist and the crab-eater

**Finding: they are one man, Giles Weatherwax. Nothing in the sources makes them two people.**
- STR line 117 (CS.02, P1.07): "PSY-CORP scientist in the blimp (**Giles Weatherwax**), Watcher". STR line 66: Giles is in the Act 2 cast.
- PZ line 1825: "Giles Weatherwax: the PSY-CORP scientist who **eats the crab** (P2.02-P2.03)". PZ line 1887 (name bank): "Giles Weatherwax: **meteorologist** predicting drops in human sanity".
- DL §1.15 (line 422): topics "Lunch?" (P2.02: *"Mm. Crunchy. Better living."*), "The jars." and **"The balloon."** (*"Atmospheric sampling. Pills? What pills."*, Bible Ep28, Ep33). The "balloon" topic ties him to the blimp.
- DL line 24: Tavern line "you cycorp scientists are causing a skirmish", to Giles (Ep154). DL line 1904: after the ape-escape headline "Giles nervous at lunch" (P2.74 extra line).
- Act 2 note line 160: "Giles Weatherwax is the blimp-window scientist in CS.02 and the crab-eater at Pier 3 in DL §1.15 (P2.02)". The earlier "name clash" was a note of mine, not a canon conflict.
- Other rows: PZ line 388 / 768 (P2.54 Magdalene interviews Giles, MERGE/CUT in TRIM), PZ line 781 (P2.67 Giles panics at the memo, optional), PZ line 788 (P2.74 lunch with Pages, MERGE/CUT), `books.json` line 10 (Giles Weatherwax is a borrower of B2, *Twenty Thousand Leagues*), pier rebalance line 144 (his picnic crunch stays on Pier 3).
- **Roles by act:** Act 1: a figure in the blimp window (P1.07, lens only; unnamed in play). Act 2: ashore at the Pier 3 picnic table (P2.02-P2.03: anklet and badge; P2.17 inside the blimp). Optional: P2.54, P2.67, P2.74.
- **Suggested resolution: keep one man, no rename.** The blimp scientist in Act 1 is Giles (unnamed on screen; named in the journal after P2.02). In Act 2 the blimp still drifts with a different junior at the glass, or his empty chair with his coat on it, so P1.07 and P2.17 views stay valid.

### d) Pip vs Pip Doyle

- **Pip (Humanfish):** one of the eight Humanfish, half of the twin pair Pip and Squeak, finishes each other's sentences (DL line 676; lines 681, 702: "We came from Tank Room B-"). A Humanfish, PSY-CORP's work.
- **Pip Doyle:** the Times newsboy (v34; DL lines 1316-1323: "Times! Times!..."; also the one who sells Augusta Jay the scraps Pages cuts, P2.216, PZ line 980). A human boy. A voiced Watcher line exists (`w_greet_times_002`).
- **They are different characters.** They never share a scene (eels in a pail at the piers; the boy at the Plaza and Times door). Merging would break the twin gag and mix a lab-grown fish with a human boy. **Recommendation: keep both.** Say "Pip Doyle" for the boy in every line and journal entry; label the eel "Pip (the twin)". Renaming the boy would cost a re-record of `w_greet_times_002`. If CEC wants a real rename, change the eel's journal label only.

## 4. Seahorse plaque inscription (P2.19) — PROPOSED, three options

**Job it must do:** be readable after the jar cleaning (P2.19), name the lighthouse's **first keeper** by epithet so the player can ask Rummage a specific question (P2.23, `I.inscription`), and add weirdness without explaining it. It does not say the Revenant's name. 1840-1920 civic plaque style; wordplay on hippocampus (sea-horse **and** the part of the brain that keeps memory), pearl ("a grievance, well kept"), and keeper / kept.

**Option A (the memory pun, recommended)**
> HIPPOCAMPUS
> *sea-horse, and, as the learned affirm, the seat of memory.*
> ERECTED BY A GRATEFUL TIDE TO THE FIRST KEEPER OF THE LIGHT,
> WHO KEPT IT SO WELL THAT IT KEPT HIM.
> *Every pearl is a grievance well kept.*

**Option B (civic, dry, a little ominous)**
> PRESENTED TO THE HARBOUR BY THE SEA
> IN REMEMBRANCE OF THE FIRST KEEPER OF THE LIGHT,
> WHO NEVER ONCE LEFT HIS POST.
> *(The post has since left him.)*
> STAND FAST. BE PEARLED.

**Option C (philosophical Easter egg)**
> HERE STANDS THE SEA-HORSE, WHO FORGETS NOTHING AND IS ASKED NOTHING.
> THE LIGHT WAS KEPT FOR A REASON KNOWN TO ITS FIRST KEEPER,
> AND TO THE LAMP, AND TO WHOEVER IS LISTENING.
> *Ask exactly. It answers exactly.*

- Note for P2.23: the first-keeper question is "Who was the first keeper of the light?" (all three give "the first keeper"). Option C's last line also echoes Rummage's hint ("Ask exactly").
- Existing fail line stays: *"Pearls don't scrub. They sulk."*

## 5. Epilogue card for CEC's new characters ([CEC SLOT]) — PROPOSED, three options

**Job:** the extra epilogue card for the new characters (DL lines 1655-1663: cards are the Merriweathers, Elsie and Martha, Thorne, Augusta, Lynn, Ingrid, plus a [CEC SLOT] row). Rule: weirdness deepens, never explained. Spoiler note: Ending 6 coda only if `sentence_finished`; the Widow / Baudelaire lines need that flag.

**Option A (Times, "Later Edition")**
> THE GREY HARBOUR TIMES · LATER EDITION
> *The Widow Ravensworth has been seen on the beach at low water, accompanied.*
> *A piano, last heard on Eighth Channel, has been found one bar further along than it was left.*
> *Mr. Baudelaire Ravensworth regrets he cannot attend; he is, for the moment, between engagements.*
> *No correction will be printed.*

**Option B (Bureau form, crab sized)**
> BUREAU OF SAND · FORM 40-Z
> *MATTERS RESOLVED, REGRETTABLY, PENDING*
> *Widowed (see Form 12): CLOSED.  Husband (see Piano): UNDER REVIEW.*
> *Ledger of Mr. Nimbus: BALANCED. One eye remains open for audit.*
> *Signed: Somebody higher. Nobody has met them.*

**Option C (a page of the Day-book)**
> *The 41st lamp burns now, and Moss says it was never out. The tide came in, which is its business.*
> *Someone has been practising the same bar of a song for a week. I do not mind.*
> *If you are reading this, the keeper is kept. Mind the stairs.*

- **Recommended:** Option A for the Times voice the other cards use; Option B if CEC wants the Bureau gag; Option C if the cards should end on the Watcher's own hand.
- Names used: Widow Ravensworth (DL / PKG), Baudelaire (CEC t356u), Nimbus, Moss and the 41st lamp (P3.07). Nothing here names the Revenant or explains the Eye.

## Addendum, CEC t357u (PROPOSED, paper only)

- **Baudelaire Ravensworth** is confirmed (no one else has the surname). The "assumption" in §1 / §4 / §5 is retired.
- **Ishmael Klimson**; Archivist Marlowe keeps Marlowe. The "cousins or merge" question is closed.
- **Pip Doyle** stays. One Humanfish is renamed **Chauncy** (I picked Brother Felix; see `inspira_t357u_rulings_PROPOSED_20261202.md` §1).
- **One pail**, at Pier 3 beside the bench; P2.140 retargeted. The "is Pier 3 a second position?" question is closed.
- Bureau crabs can see the Revenant; forms at the lunch table; no interior.
- Andria is voice-only. Act 3 dual-character vs Watcher-only is still open.

## Addendum, CEC t359u (PROPOSED, paper only)

- **Pail size** is now ruled: all eight Humanfish stay; the other seven are half Old Tobias's size; the pail is **1.26 m outer / 1.18 m inner / 0.82 m water**, still beside the Pier 3 bench. See `inspira_t359u_rulings_PROPOSED_20261203.md` §1.
- A **Bureau-crab receptionist** is kept (Thomasina Pâris, reuse an existing clerk rig). She delivers the notecard through the front door to the lunch table. No interior room. See rulings §2.
- Act 3 dual-character vs Watcher-only is still open.
