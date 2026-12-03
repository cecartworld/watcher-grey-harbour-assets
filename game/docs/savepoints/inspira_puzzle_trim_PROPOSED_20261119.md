# Inspira puzzle trim — PROPOSED, 2026-11-19

**Status: PROPOSED only.** This does not edit `game/PUZZLES.md`, the repo, or any game file. A cut here means **park** a row, never delete canon, and never drop a CEC-locked beat.

**Source:** `cecartworld/watcher-grey-harbour-assets` `origin/main` `a84fde73`, file `game/PUZZLES.md` (1,922 lines). Siting addendum, 19 Nov: `brautigan_ferris_gordo_siting_PROPOSED_20261119.md`. CEC t409u (Q10): keep the Moon-telephone thread as proposed, collapsed into optional P2.191. CEC t410u: Gordo’s shop and lab are locked to the west yard north of Pier 5. CEC t411u: Sea Scorpions gift locked as the copper-wire stub (gift 1), linked to P2.205. CEC t407u: the trim is approved; Act 3 is Watcher-only; the Ferris view opens the hidden yard and parked saucer (scene TBD, no landing); the ice cube is locked in R2.12b as an optional look; write P2.37–P2.40 as CORE Selkie path rows. The local `lore/v40-staged/PUZZLES.md` is the same tables minus P2.274–P2.278; those five rows are included here. Prior counts: `inspira_brainstorm_audit_20261112.md`, `inspira_pier_rebalance_PROPOSED_20261112.md`. Later ideas: `inspira_t302u_proposals_PROPOSED_20261112.md`. CEC t414u (1 Dec): yes to the act-balance tweak (CORE about **8 / 39 / 18**). Pier 4 Ferris, wheel alone on the T-head, is a good idea. New lock: **"we'll make sure the Silversliver saucer is only visible from the ferris wheel."** t414u does **not** answer the two-wheels question (MiddlePier vs Pier 4). **CEC t420u (1 Dec) replaces the strict t414u reading.** See `saucer_visibility_LOCKED_20261201.md` and the t420u addendum at the end of this file. Act balance stays **8 / 39 / 18**. Pier 4 Ferris is unchanged. **CEC t424u (1 Dec, 3:34 PM PT) amends t420u lock 4:** a gate on the hollow path stays shut until after the Pier 4 Ferris reveal; after that the player may walk in and see the saucer up close if they choose. See the t424u addendum. Valiant stays parked. Act balance and Pier 4 Ferris are unchanged. Locked-beat check: `lore/IDEA_LEDGER.md` CANON lines, plus CEC t302u / t403u.

**Structure (wins if the brief or `PUZZLES.md` conflicts):** the Revenant plays Acts 1–2; the Watcher plays Act 3; no free swapping.

**Conflict noted:** `PUZZLES.md` Act 3 is written as dual play (Watcher ⇄ Revenant) throughout, and P2.68–P2.70 / P2.220 unlock mid-Act-2 swapping and an earlier Watcher turn. Those rows are parked or retagged below. Act 3 CORE beats that previously split the work with the Revenant (P3.04, P3.06, P3.08, P3.17) stay on the path; CEC t407u confirms Act 3 is Watcher-only, and each now has a one-line Watcher solve in the tables, not a cut. No new moon logic is added; existing Moon rows are collapsed, not expanded.

---

## 1. Headline counts

### Before (counted from the files)

| Measure | Count | Notes |
|---|---:|---|
| Table rows in `game/PUZZLES.md` | 306 | 304 unique ids; P2.87 and P2.88 each appear twice (main table + the v35 amendment) |
| Unique ids | **304** | P1: 8 · P2: 272 · P3: 22 · PL: 2 |
| Already retired in the file | 4 | P2.91, P2.92, P2.95, P2.96 |
| Already filed as later updates | 2 | PL.01, PL.02 |
| Active unique rows | **298** | Matches the 12 Nov audit on the same commit (302 P1–P3 ids − 4 retired) |
| Chart-only ids (not table rows) | 5 in the 12 Nov audit, plus P2.38–P2.41 on the cave chart | Audit named P2.37, P2.76b, P2.102b, P2.106 / P2.106A. The cave chart also has P2.38–P2.41. See §6. |
| Playtime already in `STRUCTURE.md` §4 | **10.5 h critical / 15 h with optional** | Act 1: 1.5 / 2 h; Act 2: 7 / 10.5 h; Act 3: 2 / 2.5 h. Header also says “up to ~15 hours.” These are from the file, not a new estimate. |
| Rooms, §2 table | **28** ids | Plus R2.13b (Pier 4) named in the R2.13 row, and two new Act 3 lighthouse interiors (lamp room, keeper’s room) → **31** planned playable spaces. RL.01 is already post-launch. Proposed Market tents R2.03a/b have no room-table row and are not counted. |
| Inventory, §4 item table | **91** unique `I.*` across **73** I. rows; **13** J. rows | 30 further `I.*` ids appear in later puzzle text (v34–v40) and were never added to §4. Placeholder `I.xxx` ignored. |

### After this proposal

| Measure | Count | Notes |
|---|---:|---|
| CORE | **63** (t414u act-balance tweak: about **65**, as **8 / 39 / 18**) | Act 1 Revenant 7 · Act 2 Revenant **40** · Act 3 Watcher 16. Act 2 gained chart-only P2.37–P2.40 as CORE Selkie path rows (CEC t407u / Q9). CEC t414u yes to the act-balance tweak: + Act 1 Gordo lamprey rescue; − Act 2 P2.137 Ferris ride (moves to Act 3); + Act 3 Ferris ride and Sea Scorpions throw/gift. That is 8 / 39 / 18. Details stay in `inspira_act_balance_PROPOSED_20261119.md` §4. |
| OPTIONAL-LORE | **62** | Act 1 1 · Act 2 57 · Act 3 4. The ice cube in R2.12b is a new optional look (CEC t407u / Q8). |
| MERGE/CUT (park or fold) | **184** | Includes the 4 already-retired rows, 2 later-update rows, dual-play park, costly systems, and micro-steps folded into a parent |
| Unique ids in this proposal | **308** + 1 optional look with no source id | Source `PUZZLES.md` is still 304 table ids (unchanged). This proposal adds P2.37–P2.40 from the cave chart, and the R2.12b ice-cube look. Nothing is deleted from the source file. |
| Rooms no longer needed for v1 | **2** | R2.03c Curio City back room, R2.13c Pier 2 fish cellar (only existed for Humanfish meals 2 and 3). Planned playable spaces **29**. RL.01 stays parked. |
| Item-table ids that would drop from a v1 inventory | **11** | Listed in §5. The ~35-item cap in the Gemini note is a guideline; this trim does not invent a new full inventory. |

**Playtime assumption (stated, not a playtest):**
- CORE, Act 1: 13 min each (tutorial + dialogue; matches `STRUCTURE.md`’s 1.5 h over 7 gates).
- CORE, Act 2: 10 min each.
- CORE, Act 3: 7.5 min each (matches the file’s 2 h Procession Night over a tighter list).
- OPTIONAL-LORE: 5 min each, skippable.
- MERGE/CUT rows add no separate time (folded into the parent, or parked).
- Walking and dialogue are counted inside those averages, not added again.

| Path | How it is counted | Estimate |
|---|---|---|
| Recommended (all CORE, no optional) | 7×13 + 40×10 + 16×7.5 min | **10.2 h (611 min)** |
| Completionist (CORE + all OPTIONAL-LORE) | plus 62×5 min | **15.4 h (921 min)** |
| Current file (`STRUCTURE.md` §4) | already in the repo | 10.5 h / 15 h |

CEC originally wanted about **10 hours**. The recommended path is now **10.2 h**, because Q9 added four Act 2 Selkie-path CORE rows (40 min). The 15.4 h completionist figure is a cautious ceiling (5 min for every optional node, including short looks). If those optional visits average closer to 3.5 min, an all-optional pass is about **13.8 h**. Hour estimates in `STRUCTURE.md` still want a paper playtest once Act 1 is playable.

---

## 2. Per-act CORE table

Locked beats that are not yet a table row (Sea Scorpions popcorn, Gordo’s lamprey rescue, the Flabberghast lab-door, the Bureau-Crab tax, Lookout feeding as its own id) are **not invented here**. They stay proposed CORE additions and are listed under §6. Pier 2 has no CORE row in the current table; the popcorn beat would give it one.

**Siting verdict (19 Nov, Brautigan; one pick, not a multi-pier check):** the Ferris wheel stands **alone on Pier 4**, on a new wheel-only T-head off the seaward end (hub about 15.5, 11, −16). Carnival games do not go there (CEC, 5:47 AM PT 19 Nov: the wheel by itself, to cut down on code). The Arcade front and MiddlePier are not the site. Great Gordo’s Sweet Emporium and Flabberghast’s lab are **LOCKED (CEC t410u)** to the open **west yard (C1)**, x −54..−40, z 26..36, north of Pier 5 and west of Warehouse No. 3; the shop door faces the boardwalk, the lab is the back room. Boardwalk, beach-shack, quieter-pier, and cliff-shelf (C2) options are dropped. Flags for sightlines, PR #18, act gating, and roamers are in §6a. These places do not change CORE status.

### Act 1 — Revenant

| Id | Short name | Place | Role |
|---|---|---|---|
| P1.01 | Unearth the soggy journal | Pier 3 / Library ladder | opening gate; journal is the clue board |
| P1.02 | Look through the Watcher's binoculars | Pier 3 | teaches the lenses; later views hang off this |
| P1.03 | The Jelly Joy event | Beach | canon Jelly Joy beat; later uses remain |
| P1.04 | Get the Bureau-Crabs talking | Beach (Bureau lunch table) | slang and the high-tide gate |
| P1.05 | Clear Salvoltar's overdue library card | Pier Library | Library card; opens Rowena |
| P1.06 | Get a Bureau permit to leave the beach | Bureau of Sand | Act 1 bottleneck, the harbour pass |
| P1.07 | Read the number in the blimp window | Beach / Pier 3 (blimp) | crate code used in Act 2 |

### Act 2 — Revenant

| Id | Short name | Place | Role |
|---|---|---|---|
| P2.01 | Hear the widower | Beach | Thread A, Key A for the canoe |
| P2.02 | Watch the scientist eat a crab | Pier 3 | Thread A, Key A for the canoe |
| P2.03 | Get the anklet and badge | Pier 3 | Thread A, Key A for the canoe |
| P2.04 | Give the widower closure | Bureau of Sand | Thread A, Key A for the canoe |
| P2.06 | Play the right record for a tip | Tavern | Thread B: the tip that helps hire the fishermen |
| P2.07 | Get a fortune from Salvoltar | Arcade | Thread B: canon fortune machine |
| P2.09 | Hire the two fishermen | Tavern | Thread B, Key B for the canoe |
| P2.10 | Read the lighthouse lamp as a number | Pier 3 | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.11 | Midnight Caller, scene A (alone in the booth) | Beach | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.12 | Join the Echoes' late-night dig | Beach | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.13 | Midnight Caller, scene B (the hoods around the booth) | Beach | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.14 | Ring the lighthouse from Pier 1 | Pier 1 | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.16 | Open the PSY-CORP crate | Beach | canon crate; neon jars are required later |
| P2.17 | New Act 2 lens views | Pier 3 | new lens views; ship and lab clues |
| P2.18 | Phone Hawthorne Melody from Pier 1 | Pier 1 | phone Hawthorne; hands on to the tour |
| P2.19 | Read the seahorse inscription | Beach | seahorse inscription feeds the whale question |
| P2.20 | Launch the canoe from Pier 5 | Pier 5 | canoe launch; Act 2 bottleneck |
| P2.21 | Meet Rummage in the whale | Whale Belly | meet Rummage; canon |
| P2.22 | Barter with Rummage for the key | Whale Belly | the lighthouse key |
| P2.23 | Ask Rummage a specific question | Whale Belly | the question that unlocks the light's story |
| P2.25 | Read Hawthorne's note on the lighthouse door | Lighthouse Beach | Hawthorne's note; door is locked |
| P2.26 | Hand Hawthorne the key and take the tour | Lighthouse Beach | key hand-off; Act 2 ends, Watcher begins Act 3 |
| P2.35 | The lookout gate | Lookout / cliff stairs | opens the Lookout |
| P2.36 | The Watcher's errands, seen from the telescope | Lookout | telescope errand; seeds the cave and later sightings |
| P2.42 | The keeper's lantern trade | Lookout | Vane's trade; unlocks the telescope |
| P2.37 | Which bush? | Foot of the rocky wall (R2.11) | Cave chart: follows `J.keeper_tale`, `J.blanket_buyer`, and `J.watcher_supplies`; leads to P2.38 |
| P2.38 | The torch-lit hallway | Cave hallway (R2.12) | Cave chart: follows P2.37; opens `W_ATLANTEANS` / P2.39, and also leads to P2.40 |
| P2.39 | Three men from the sea | After `W_ATLANTEANS` (chart names no room) | Cave chart: follows P2.38 and the `W_ATLANTEANS` gate; gives `J.siren_buoy` (false lead toward P2.41) |
| P2.40 | The Swim-away Bride | Cave (Selkie, R2.12a) | Cave chart: follows P2.38, and also follows `J.not_sirena` after the P2.41 misdirect; the Selkie reveal |
| P2.71 | Who rows to the lighthouse | Pier 5 → Lighthouse Beach | canon decision; keep as a Revenant-era staging beat (the Watcher NPC rows; no player swap) |
| P2.77 | Free Liquid Lief samples | Pier 3 Market | Liquid Lief stand; starts the Echo path |
| P2.79 | The Echoes' hideout path | Cave | Echo hideout path; leads to the cave depths |
| P2.94 | Vane's coin telescope | Lookout | canon coin telescope. **t420u:** the Silversliver saucer is seen slowly moving through the sky on the **first** Lookout telescope look only (keeps t284u / PR #15). Not the grounded craft, and not on later telescope looks. Other views can stay. |
| P2.97 | Selkie's living room | Cave (Selkie's room) | Selkie's room; reveal |
| P2.98 | The Watcher visits Selkie | Cave | the Watcher visits; locked character beat |
| P2.99 | The Echoes' dark hideout | Cave (Echo hideout) | Echo hideout; gothic spine |
| P2.137 | The copper Ferris wheel | Pier 4 T-head, sea end (wheel alone) | CEC Ferris setpiece; ride-as-vantage from this T-head; no carnival stalls here |
| P2.197 | Seeds for tokens; crows for Groten | Plaza (Lookout feeding folds in) | CEC crow-feeding beat (Plaza); attach the Lookout feeding spot here, no extra row |
| P2.207 | Valiant and the silver ones | Beach (Silversliver night) | **t420u: parked for now.** Valiant is not needed; the beach "you saw it dip" beat is parked. Still listed in Act 2 CORE so the approved count stays **8 / 39 / 18**; this is not a retally. |
| P2.228 | Corvid kinship | Plaza / Lookout / town | CEC-approved corvid kinship; do not cut |

### Act 3 — Watcher

| Id | Short name | Place | Role |
|---|---|---|---|
| P3.01 | Night begins: Hawthorne lights the lamp | Lighthouse lamp room | Act 3 opens; lamp is lit |
| P3.02 | Folded Messengers arrive | Beach | paper boats arrive; treat as one beat, not fifty chores |
| P3.03 | Hawthorne's logbook | Lighthouse keeper's room | Hawthorne's logbook |
| P3.04 | Get into the locked Library | Pier Library (after hours) | Watcher-only (t407u): the Watcher uses the after-hours key, or knocks until Rowena draws the latch, and walks in himself |
| P3.05 | The wet-ink desk | Library | the wet-ink desk |
| P3.07 | The 41st lamp | Lighthouse / harbour | the 41st lamp |
| P3.08 | The Pale Child sings under the pier | Under Pier 2 | Watcher-only (t407u): the Watcher climbs the under-pier ladder, or listens at the grating, and meets her himself |
| P3.09 | The reflection (young and old) | Under Pier 2 | young/old reflection |
| P3.11 | The procession forms | Pier 3 | the procession forms |
| P3.11b | The crossing | Pier 5 → Lighthouse Beach | the crossing to Lighthouse Beach |
| P3.12 | The Red Booth in the sky | Pier 1 booth | Red Booth setpiece; existing row, no new moon logic |
| P3.13 | The last question (Woods edge) | Woods edge | the last question at the Woods |
| P3.15 | The Fedora's sentence | Lighthouse Beach | the Fedora's sentence |
| P3.16 | The rose opens | Lighthouse Beach | the rose opens |
| P3.17 | The Revenant's choice | Lighthouse lamp room | Watcher-only (t407u): the Watcher makes the ending choice at the lamp; the Revenant’s will is counsel, not a second pair of hands |
| P3.18 | Endings 1–5, and optional Ending 6 | Lamp room gallery | endings |

**CORE spread (rows):**

| Place | CORE rows |
|---|---:|
| Beach | 11 |
| Pier 3 family (end, Market, Library) | 11 |
| Lookout / Plaza | 6 |
| Lighthouse interiors | 5 |
| Lighthouse Beach | 4 |
| Cave (incl. bush, hallway, Selkie reveal) | 7 |
| Pier 1 | 3 |
| Pier 5 | 3 |
| Whale Belly | 3 |
| Bureau of Sand | 2 |
| Tavern | 2 |
| Under Pier 2 (Act 3) | 2 |
| Arcade | 1 |
| Pier 4 T-head / Ferris | 1 |
| Woods edge | 1 |
| After `W_ATLANTEANS` (P2.39) | 1 |
| Pier 2 (deck) | 0 |

Act 2 CORE is heavier than Act 1 on purpose (the harbour opens after the pass). Act 3 keeps a full Procession Night. The Pier 2 deck still has no CORE row in the current table — P3.08–P3.09 are under the pier, on the Procession Night, not a Pier 2 daytime gate. That is honest, not a new imbalance. Optional rows (P2.129, P2.139, P2.120) and the still-unwritten Sea Scorpions popcorn beat are what fill Piers 2 and 4.

---

## 3. Every table row

304 unique ids from the source table, plus P2.37–P2.40 written in from the cave chart (CEC t407u / Q9), and one optional ice-cube look with no source id. Duplicate reprint rows for P2.87 and P2.88 in the v35 amendment are the same ids, not extra puzzles.

| Id | Short name | Bucket | Reason |
|---|---|---|---|
| P1.01 | Unearth the soggy journal | CORE | opening gate; journal is the clue board |
| P1.02 | Look through the Watcher's binoculars | CORE | teaches the lenses; later views hang off this |
| P1.03 | The Jelly Joy event | CORE | canon Jelly Joy beat; later uses remain |
| P1.04 | Get the Bureau-Crabs talking | CORE | slang and the high-tide gate |
| P1.05 | Clear Salvoltar's overdue library card | CORE | Library card; opens Rowena |
| P1.06 | Get a Bureau permit to leave the beach | CORE | Act 1 bottleneck, the harbour pass |
| P1.07 | Read the number in the blimp window | CORE | crate code used in Act 2 |
| P1.08 | The first PSY-CORP bottle | OPTIONAL-LORE | already optional in the Act 1 chart; starts the Mantleby bottles |
| P2.01 | Hear the widower | CORE | Thread A, Key A for the canoe |
| P2.02 | Watch the scientist eat a crab | CORE | Thread A, Key A for the canoe |
| P2.03 | Get the anklet and badge | CORE | Thread A, Key A for the canoe |
| P2.04 | Give the widower closure | CORE | Thread A, Key A for the canoe |
| P2.05 | Change the 1822 bookmark coin | MERGE/CUT | → P2.07: one-off coin change is a Groten step, not its own puzzle |
| P2.06 | Play the right record for a tip | CORE | Thread B: the tip that helps hire the fishermen |
| P2.07 | Get a fortune from Salvoltar | CORE | Thread B: canon fortune machine |
| P2.08 | Buy bait | MERGE/CUT | → P2.09: bait is a fetch step for the hire |
| P2.09 | Hire the two fishermen | CORE | Thread B, Key B for the canoe |
| P2.10 | Read the lighthouse lamp as a number | CORE | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.11 | Midnight Caller, scene A (alone in the booth) | CORE | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.12 | Join the Echoes' late-night dig | CORE | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.13 | Midnight Caller, scene B (the hoods around the booth) | CORE | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.14 | Ring the lighthouse from Pier 1 | CORE | Thread C, Key C for the canoe; Caller scenes are canon setpieces |
| P2.15 | Beachcombing and beams | MERGE/CUT | → P2.09: repeatable Groten source, keep as a world system under Thread B |
| P2.16 | Open the PSY-CORP crate | CORE | canon crate; neon jars are required later |
| P2.17 | New Act 2 lens views | CORE | new lens views; ship and lab clues |
| P2.18 | Phone Hawthorne Melody from Pier 1 | CORE | phone Hawthorne; hands on to the tour |
| P2.19 | Read the seahorse inscription | CORE | seahorse inscription feeds the whale question |
| P2.20 | Launch the canoe from Pier 5 | CORE | canoe launch; Act 2 bottleneck |
| P2.21 | Meet Rummage in the whale | CORE | meet Rummage; canon |
| P2.22 | Barter with Rummage for the key | CORE | the lighthouse key |
| P2.23 | Ask Rummage a specific question | CORE | the question that unlocks the light's story |
| P2.24 | Choose: back to the piers or on to the lighthouse beach | MERGE/CUT | → P2.25: a travel choice, not a puzzle |
| P2.25 | Read Hawthorne's note on the lighthouse door | CORE | Hawthorne's note; door is locked |
| P2.26 | Hand Hawthorne the key and take the tour | CORE | key hand-off; Act 2 ends, Watcher begins Act 3 |
| P2.27 | Rummage's metal-detector bounty | OPTIONAL-LORE | optional bounty and detector; an alt path into P2.22, never required |
| P2.30 | MEAT Clown Convention | OPTIONAL-LORE | rare setpiece; keep as flavour |
| P2.31 | Market Day MEAT Clown walk | MERGE/CUT | → P2.30: same clown, Market Day schedule, not a second puzzle |
| P2.32 | Bureau-Crabs' 83rd Annual Company Party | OPTIONAL-LORE | canon crab party; strong mood, not on the canoe path |
| P2.33 | Market rumours | MERGE/CUT | → P2.34: market chatter is a hint source, not its own node |
| P2.34 | The laughter trade | OPTIONAL-LORE | barter chain; useful tool, not a canoe gate |
| P2.35 | The lookout gate | CORE | opens the Lookout |
| P2.36 | The Watcher's errands, seen from the telescope | CORE | telescope errand; seeds the cave and later sightings |
| P2.37 | Which bush? | CORE | written in from the cave chart (t407u / Q9): follows the keeper’s tale, the blanket-buyer rumour, and the Watcher’s supplies; leads to P2.38 |
| P2.38 | The torch-lit hallway | CORE | written in from the cave chart (t407u / Q9): follows P2.37; opens `W_ATLANTEANS` / P2.39, and also leads to P2.40 |
| P2.39 | Three men from the sea | CORE | written in from the cave chart (t407u / Q9): follows P2.38 and `W_ATLANTEANS`; gives `J.siren_buoy` |
| P2.40 | The Swim-away Bride | CORE | written in from the cave chart (t407u / Q9): the Selkie reveal, from P2.38 and from `J.not_sirena` after P2.41 |
| P2.42 | The keeper's lantern trade | CORE | Vane's trade; unlocks the telescope |
| P2.43 | Finkman's gadget pitch | OPTIONAL-LORE | Finkman setpiece; roaming pitch, not a new system |
| P2.44 | The ghost in the Polaroid | OPTIONAL-LORE | ghost Polaroid; strong flavour |
| P2.45 | Evidence on film | MERGE/CUT | → P2.44: second photo is evidence for the same thread |
| P2.46 | Collect Brother Octopus's bottles | MERGE/CUT | → P2.47: bottle collecting is the method; payoff is Rowena recognising the ink |
| P2.47 | The ink she knows (Rowena / Mantleby) | OPTIONAL-LORE | Mantleby reveal; strong lore, not a canoe gate |
| P2.48 | Frog rain: shelter and overhear the Watcher | OPTIONAL-LORE | canon frog-rain setpiece |
| P2.49 | Three more frog-rain shelters | MERGE/CUT | → P2.48: three extra shelters are a chore; one Arcade overhear is enough |
| P2.50 | The surviving frog (Specimen 23) | OPTIONAL-LORE | Specimen 23; charming Q&A, skippable |
| P2.51 | GHA tokens, tickets and prizes | MERGE/CUT | → P2.07: token/ticket economy is how Salvoltar and the prizes work, not a puzzle |
| P2.52 | The Salvoltar addict (Mordecai) | MERGE/CUT | → P2.274: Mordecai the addict is the person; the mask is the payoff |
| P2.53 | Meet Magdalene Corvus | OPTIONAL-LORE | Magdalene arrives; keep the investigator, collapse her chores into this |
| P2.54 | Ask Magdalene to interview Giles | MERGE/CUT | → P2.53: Giles interview is one of her jobs, not a second node |
| P2.55 | Ask Magdalene to talk to the Atlanteans | MERGE/CUT | → P2.53: Atlantean interview is one of her jobs |
| P2.56 | A séance at Salvoltar | MERGE/CUT | → P2.53: séance is a Magdalene flavour scene |
| P2.57 | Canvass tourists and regulars | MERGE/CUT | → P2.53: canvass is a chore |
| P2.58 | Huginn and Muninn (the Watcher lends his ravens) | OPTIONAL-LORE | raven mechanic unlock; keep, collapse later letters |
| P2.59 | A raven-note for Selkie | MERGE/CUT | → P2.58: one raven errand, not a second puzzle |
| P2.60 | Letters to the Lookout and the whale | MERGE/CUT | → P2.58: more raven errands |
| P2.61 | Write to Magdalene after she leaves | MERGE/CUT | → P2.58: a late raven letter |
| P2.62 | Under the glass (raven to the Sea Lab) | MERGE/CUT | → P2.58: Sea Lab raven peek; no new room, fold into the raven kit |
| P2.63 | Muninn remembers (replay journal / cutscenes) | MERGE/CUT | park: a replay menu, not a puzzle |
| P2.64 | The Professor's questionnaire | MERGE/CUT | → P2.65: the questionnaire sets up the ejection |
| P2.65 | Get Professor Pages thrown out of the Tavern | OPTIONAL-LORE | Pages thrown out; a clean Tavern setpiece |
| P2.66 | The paper in the spittoon | MERGE/CUT | → P2.65: spittoon paper is the tell in the same scene |
| P2.67 | Show the memo around | MERGE/CUT | → P2.65: showing the memo around is a canvass chore |
| P2.68 | The baton (unlock dual play) | MERGE/CUT | park: unlocks mid-Act-2 dual play; conflicts with Revenant-only Acts 1–2 |
| P2.69 | Two places at once (dual play) | MERGE/CUT | park: requires free swapping; same conflict |
| P2.70 | Distract, search, and listen (dual play) | MERGE/CUT | park: requires free swapping; same conflict |
| P2.71 | Who rows to the lighthouse | CORE | canon decision; keep as a Revenant-era staging beat (the Watcher NPC rows; no player swap) |
| P2.72 | Close the whale's mouth | OPTIONAL-LORE | optional whale gag after the required meeting |
| P2.73 | Silent at the stalls (overhear the Atlanteans) | MERGE/CUT | → P2.79: eavesdrop feeds the Selkie/Echo path |
| P2.74 | Lunch with PSY-CORP | MERGE/CUT | → P2.65: PSY-CORP lunch talk overlaps Pages/Giles lore |
| P2.75 | The one that got away (Brandy / ship token) | OPTIONAL-LORE | Brandy and the ship token; character lore |
| P2.76 | "She's a proud one" (the stolen ship's old name) | OPTIONAL-LORE | canon ship-name clue; useful later, not required in v1 |
| P2.77 | Free Liquid Lief samples | CORE | Liquid Lief stand; starts the Echo path |
| P2.78 | The Echo who keeps count | MERGE/CUT | → P2.79: the counting Echo is a step on the hideout path |
| P2.79 | The Echoes' hideout path | CORE | Echo hideout path; leads to the cave depths |
| P2.80 | Recess book haul | MERGE/CUT | → P2.82: book-haul chore |
| P2.81 | Borrow, read, return | MERGE/CUT | → P2.82: borrow/return loop folds into the late-fee chain |
| P2.82 | The late chain | OPTIONAL-LORE | canon late-fee chain; keep one library-economy node |
| P2.83 | Margin readings | MERGE/CUT | → P2.82: margin notes can live on the same books |
| P2.84 | Cross-reference the borrower lists | MERGE/CUT | → P2.82: borrower-list cross-reference is a chore |
| P2.85 | MISSING signs for Juniper | MERGE/CUT | → P2.01: Juniper posters belong to Thread A |
| P2.86 | Sighting 1: the Watcher reads on the beach bench | MERGE/CUT | → P2.82: Watcher-reading sighting feeds the late notice |
| P2.87 | Sighting 2: a Bureau-Crab fines the Watcher | MERGE/CUT | → P2.82: the fine is the late chain |
| P2.88 | Sighting 3: the crab fines him again | MERGE/CUT | → P2.82: second fine, same chain |
| P2.89 | The missing-brother pamphlet | MERGE/CUT | → P2.47: Oliver pamphlet belongs to the Mantleby reveal |
| P2.90 | Someone watching back | OPTIONAL-LORE | poetic binocular beat; skippable |
| P2.91 | Warehouse stairs (retired) | MERGE/CUT | park: already superseded in the file (warehouse stairs retired) |
| P2.92 | Ezra Quill / Form 12 (retired) | MERGE/CUT | park: already superseded in the file (Form 12 retired) |
| P2.93 | Vane's opening exchange at the coin telescope | MERGE/CUT | → P2.94: opening lines of the same telescope visit |
| P2.94 | Vane's coin telescope | CORE | canon coin telescope. t420u: saucer in the sky on the first look only (t284u / PR #15); later looks do not show it |
| P2.95 | Selkie visit (superseded by P2.98) | MERGE/CUT | park: already superseded in the file → P2.98 |
| P2.96 | Echo hideout (superseded by P2.99) | MERGE/CUT | park: already superseded in the file → P2.99 |
| P2.97 | Selkie's living room | CORE | Selkie's room; reveal |
| P2.98 | The Watcher visits Selkie | CORE | the Watcher visits; locked character beat |
| P2.99 | The Echoes' dark hideout | CORE | Echo hideout; gothic spine |
| P2.100 | The robe disguise | MERGE/CUT | → P2.99: robe disguise is a method, not a second hideout puzzle |
| P2.101 | The number in the pocket | MERGE/CUT | → P2.99: pocket number is a hideout clue |
| P2.102 | The tree that doesn't grow | OPTIONAL-LORE | a single strange tree; cheap and gothic |
| P2.103 | Vane's red stilt shack | OPTIONAL-LORE | Vane's shack; one optional interior visit |
| P2.104 | The overdue almanack | MERGE/CUT | → P2.103: almanack fetch starts in the shack |
| P2.105 | Return the almanack to Rowena | MERGE/CUT | → P2.103: returning it is the same errand's end |
| P2.107 | A typewriter washes up | MERGE/CUT | → P2.109: the washed-up typewriter is the tool for the forgery |
| P2.108 | Up the ladder | MERGE/CUT | → P2.109: ladder step |
| P2.109 | The forged transfer letter | OPTIONAL-LORE | forged transfer; a real puzzle in existing rooms |
| P2.110 | Post the forged letter at the Bureau | MERGE/CUT | → P2.109: posting it is the last step |
| P2.111 | Letter C: overdue borrower No. 8 | MERGE/CUT | → P2.47: Letter C belongs to the Oliver/Rowena thread |
| P2.112 | The reply in Oliver's ink | MERGE/CUT | → P2.47: Oliver's reply, same thread |
| P2.113 | Letter B: the coded reply | MERGE/CUT | → P2.47: Letter B, same thread |
| P2.114 | The wrong beach | OPTIONAL-LORE | wrong-beach misdirect; cheap and funny |
| P2.115 | The Anonymous Tips box | OPTIONAL-LORE | Anonymous Tips box; one newspaper node |
| P2.116 | Tips that change the town | MERGE/CUT | → P2.115: printed tips are the payoff of the same box |
| P2.117 | The great glass | OPTIONAL-LORE | great-glass vantage; collapse the micro views into it |
| P2.118 | Far views from the lighthouse top | MERGE/CUT | → P2.117: far views are more looks through the same glass |
| P2.119 | After the ape escape | MERGE/CUT | → P2.117: ape-escape aftermath is a follow-up sight, not a puzzle |
| P2.120 | The minstrels' clue songs | OPTIONAL-LORE | minstrels; gives Pier 4 a daytime beat |
| P2.121 | Tourist questions | MERGE/CUT | park: tourist-question canvass is a chore |
| P2.122 | Finkman's Tuning Forks of Tempus Reversus | MERGE/CUT | park: time-beam gadget is too much new code; Finkman's ordinary pitch stays as P2.43 |
| P2.123 | The beam as a timing tool | MERGE/CUT | park: time-beam gadget is too much new code; Finkman's ordinary pitch stays as P2.43 |
| P2.124 | PSY-CORP wants the forks | MERGE/CUT | park: time-beam gadget is too much new code; Finkman's ordinary pitch stays as P2.43 |
| P2.125 | Laughter against Lief | MERGE/CUT | → P2.34: laughter-vs-Lief is a use of the same bottle |
| P2.126 | Micro tier 1 (telescope) | MERGE/CUT | → P2.117: micro telescope tier, chore |
| P2.127 | Micro tier 2 (telescope) | MERGE/CUT | → P2.117: micro telescope tier, chore |
| P2.128 | Micro views | MERGE/CUT | → P2.117: micro views, chore |
| P2.129 | The lobster on Pier 4 | OPTIONAL-LORE | Pier 4 leisure beat; cheap if the lobster already exists |
| P2.130 | The Lantern Market | OPTIONAL-LORE | Lantern Market; night reuse of the Market, no new room |
| P2.131 | The Pier 1 ferry | OPTIONAL-LORE | Pier 1 ferry arrival; atmosphere with a useful schedule |
| P2.132 | Salvoltar arrives | MERGE/CUT | → P2.07: how Salvoltar arrived is flavour for the fortune machine |
| P2.133 | Hawthorne's bottles | MERGE/CUT | → P2.25: Hawthorne's bottles belong with the keeper |
| P2.134 | Selkie's archive | MERGE/CUT | → P2.97: her archive is a look inside the same room |
| P2.135 | The fishermen head out | MERGE/CUT | → P2.20: fishermen heading out is a schedule beat around the canoe |
| P2.136 | The second typewriter | MERGE/CUT | → P2.109: second typewriter is redundant |
| P2.137 | The copper Ferris wheel | CORE | CEC Ferris setpiece on the Pier 4 T-head (wheel alone); ride-as-vantage; no carnival stalls here. t414u: the Silversliver saucer is only visible from this wheel. Act-balance tweak moves this ride to Act 3. |
| P2.138 | The steam racing-boat | MERGE/CUT | park: too much new vehicle code for v1; bottles already wash ashore; Watcher-ride clause also fights Revenant-only Act 2 |
| P2.139 | Pirate-ship tours | OPTIONAL-LORE | Pier 2 work/leisure; uses the crate pier, no new room |
| P2.140 | The Humanfish | OPTIONAL-LORE | Humanfish reveal; one feeding in Cookie's kitchen is enough |
| P2.141 | Feeding 1: Kelp-and-Kipper Hash | MERGE/CUT | → P2.140: first meal stays as the method, not a second id |
| P2.142 | Feeding 2: Scurvy-Orange Sea Pie | MERGE/CUT | → P2.140: second meal is a chore and would need Curio back room R2.03c |
| P2.143 | Feeding 3: Deep Supper | MERGE/CUT | → P2.140: third meal is a chore and would need fish cellar R2.13c |
| P2.144 | One eel stays | MERGE/CUT | → P2.140: the staying eel is a tag on the same reveal |
| P2.145 | Spirit vortex 1, the Juniper Hollow | OPTIONAL-LORE | spirit-vortex system (carry is a shortcut, never required); one node, three sites |
| P2.146 | Spirit vortex 2, the Weeping Cleft | MERGE/CUT | → P2.145: second site of the same system |
| P2.147 | Spirit vortex 3, the Keeper's Ledge | MERGE/CUT | → P2.145: third site of the same system |
| P2.148 | Spirit sight (Watcher) | MERGE/CUT | → P3.01: Watcher spirit-sight belongs in Act 3, not mid-Act-2 play |
| P2.149 | Nell's lantern (alt route into the hideout) | MERGE/CUT | → P2.99: Nell's lantern is an alt route into the same hideout |
| P2.150 | The pirate-battle paintings | MERGE/CUT | → P2.151: paintings are the clue for the safe |
| P2.151 | The safe behind the painting | OPTIONAL-LORE | Tavern safe; a real puzzle in a room we already have |
| P2.152 | The bubblegum jar | OPTIONAL-LORE | canon bubblegum jar; one cheap bar gag |
| P2.153 | Old Tobias's own supper | MERGE/CUT | → P2.140: Tobias's supper is a Cookie-board variant |
| P2.154 | Cookie's Specials board | MERGE/CUT | → P2.140: Specials board is the menu, not a puzzle |
| P2.155 | The Alley walkers | MERGE/CUT | → P2.273: walker barks are ambient to the Alley's scare |
| P2.156 | The Listening Trees | OPTIONAL-LORE | Listening Trees; one Woods question |
| P2.157 | The Woods supply an answer | MERGE/CUT | → P2.156: the Woods' answer is the payoff of the same visit |
| P2.158 | Mrs. Crumb's store (buy, trade, sell) | MERGE/CUT | → P2.224: the shop is a world counter, not a puzzle; room stays |
| P2.159 | The Sasquatch Surfers | OPTIONAL-LORE | Sasquatch Surfers; one beach-night node |
| P2.160 | Cooked nuggets | MERGE/CUT | → P2.159: cooked nuggets are a step |
| P2.161 | The exhausted walrus | MERGE/CUT | → P2.159: walrus beat on the same night strand |
| P2.162 | Share the rest | MERGE/CUT | → P2.159: sharing the rest, same node |
| P2.162a | The Surfers' swim exit | MERGE/CUT | → P2.159: swim exit, same node |
| P2.163 | Vane's radio | OPTIONAL-LORE | Vane's radio; one lore hub in the shack |
| P2.164 | Music channels | MERGE/CUT | → P2.163: music channels are radio presets |
| P2.165 | Ships at sea | MERGE/CUT | → P2.163: ships-at-sea is a radio preset |
| P2.166 | The PSY-CORP Sea Lab rig line | MERGE/CUT | → P2.163: Sea Lab line is a featured radio channel |
| P2.167 | The Silversliver channel | MERGE/CUT | → P2.207: Silversliver channel is a Valiant clue, not its own puzzle |
| P2.168 | The MEAT Clown Products billboard | MERGE/CUT | → P2.163: billboard gag can play as a radio/ad sting |
| P2.169 | The Eighth Passengers at home | OPTIONAL-LORE | Eighth Passengers at home; stage is already locked final, collapse the micro hooks |
| P2.170 | The coach's backstory | MERGE/CUT | → P2.169: backstory is talk in the same coach |
| P2.171 | Sirena sings along | MERGE/CUT | → P2.169: Sirena singing along is a flavour beat in the same visit |
| P2.172 | The man in the hull (Absalom Wick) | OPTIONAL-LORE | Absalom Wick in the hull; one extra visit, room already approved |
| P2.173 | The soundtrack reveal | MERGE/CUT | → P2.169: soundtrack reveal belongs to the Passengers |
| P2.174 | The Eighth Passengers' instruments | MERGE/CUT | → P2.169: instrument hooks are micro-steps |
| P2.175 | Fennimore's shame | MERGE/CUT | → P2.169: Fennimore is a Passenger beat |
| P2.176 | Lottie's chant book | MERGE/CUT | → P2.169: Lottie's book is a Passenger beat |
| P2.177 | The eighth passenger | MERGE/CUT | → P2.169: the eighth passenger is the same household |
| P2.178 | Hezekiah's beat | MERGE/CUT | → P2.169: Hezekiah's beat is a Passenger hook |
| P2.179 | Wren's wrong tunes | MERGE/CUT | → P2.186: Wren's wrong tunes set up the link |
| P2.180 | The Watcher's margins | MERGE/CUT | → P2.82: Watcher's margins belong with the library books |
| P2.181 | Library marginalia (30 notes) | MERGE/CUT | → P2.82: thirty marginalia are a chore; keep a few as book flavour |
| P2.182 | Gorm's bowline | OPTIONAL-LORE | light knot puzzle; cheap, skippable |
| P2.183 | Mr. Corbie the night sweeper | MERGE/CUT | → P2.228: Corbie is a kinship NPC, not a separate puzzle |
| P2.184 | Wren's beach rig | MERGE/CUT | → P2.186: Wren's rig is the first step of the link |
| P2.185 | Vane's small voice | MERGE/CUT | → P2.186: Vane's small voice is the second step |
| P2.186 | Making the Wren–Vane link | OPTIONAL-LORE | Wren–Vane link; one light optional puzzle |
| P2.187a | Wren and Vane meet | MERGE/CUT | → P2.186: they-meet is one outcome of the link |
| P2.187b | Kept anonymous by choice | MERGE/CUT | → P2.186: stay-anonymous is the other outcome of the same node |
| P2.188 | The traded clue | MERGE/CUT | → P2.186: traded clue is the reward; Silversliver forecast still feeds P2.207 |
| P2.189 | Lynn's story | MERGE/CUT | → P2.191: Lynn's story is a rumour that points at the Moon line |
| P2.190 | The castaway's fire on the Moon | MERGE/CUT | → P2.191: castaway fire is how the number is read; same node |
| P2.191 | The Moon line (Pier 1 booth) | OPTIONAL-LORE | CEC t409u: keep as proposed; the full Moon-telephone thread stays collapsed into this one optional node at the Pier 1 booth; no new moon logic |
| P2.192 | Who is the operator? | MERGE/CUT | → P2.191: operator identity is the reveal of the same call |
| P2.193 | Valiant buys shells | MERGE/CUT | → P2.207: buying shells is how Valiant first talks; the sighting pays off at P2.207 |
| P2.194 | The Coffee-Headed Man wakes sleepers | OPTIONAL-LORE | Coffee-Headed Man; a Pier 1 helper, skippable |
| P2.195 | Ravenhill in the tide | OPTIONAL-LORE | Ravenhill in the tide; one cheap beach find |
| P2.196 | Selling found things | MERGE/CUT | park: selling found things is an economy chore, not a puzzle |
| P2.197 | Seeds for tokens; crows for Groten | CORE | CEC crow-feeding beat (Plaza); attach the Lookout feeding spot here, no extra row |
| P2.198 | Ingrid's frights | OPTIONAL-LORE | Ingrid; one flower/fright node |
| P2.199 | Little Rook fetches his owners | MERGE/CUT | → P2.198: Little Rook is her dog, same node |
| P2.200 | Ingrid plants the town | MERGE/CUT | → P2.198: planting the town is her payoff |
| P2.201 | "What's the bright idea?" (Tobias and Nimbus) | OPTIONAL-LORE | Tobias and Nimbus cutscene; collapse the fact-cloud into it |
| P2.202 | Give Nimbus a fact | MERGE/CUT | → P2.201: giving a fact is a step in the same scene-chain |
| P2.203 | What the cloud shows | MERGE/CUT | → P2.201: the cloud's show is the same chain |
| P2.204 | The eye in the cloud | MERGE/CUT | → P2.201: the eye is the payoff |
| P2.205 | Mend the beach line | MERGE/CUT | → P2.191: beach-line splice is a late step of the same optional thread (row is tagged Act 3); the locked Sea Scorpions thank-you (gift 1, copper-wire stub) feeds this step |
| P2.206 | The Moon rings TELLEFONE | MERGE/CUT | → P2.191: Moon rings TELLEFONE is the payoff of the splice |
| P2.207 | Valiant and the silver ones | CORE, **parked for now (t420u)** | Valiant not needed for now; beach "you saw it dip" parked. Count left in the 39 so 8 / 39 / 18 is unchanged |
| P2.208 | Tobias returns the book; the Watcher takes it | MERGE/CUT | → P2.82: the Watcher's overdue book is the late chain from the other side |
| P2.209 | The Watcher's chalk tally | MERGE/CUT | → P2.82: chalk tally is the late-fee counter |
| P2.210 | Ask the Watcher about the tally | MERGE/CUT | → P2.82: asking about the tally is dialogue in the same node |
| P2.211 | Paying the tally (or not) | MERGE/CUT | → P2.82: paying or not is the same node's close |
| P2.212 | Thorne's ledger | OPTIONAL-LORE | Thorne's ledger; one optional clerk puzzle |
| P2.213 | Crates before ships | MERGE/CUT | → P2.212: crates-before-ships is a page in the same ledger |
| P2.214 | Elsie's moon shells | MERGE/CUT | → P2.215: Elsie's shells are the method for the Pale Child beat |
| P2.215 | The Pale Child comes ashore | OPTIONAL-LORE | Pale Child comes ashore; useful Act 3 setup, not required |
| P2.216 | The cut column | MERGE/CUT | → P2.163: the cut column is a radio/Times story |
| P2.217 | Augusta reads the column on air | MERGE/CUT | → P2.163: Augusta on air is a radio beat |
| P2.218 | Quarter past nine (the waltz) | OPTIONAL-LORE | 0915 waltz; one dance-card setpiece |
| P2.219 | The last bow | MERGE/CUT | → P2.218: the last bow is the same dance |
| P2.220 | The baton, early (earlier Watcher unlock) | MERGE/CUT | park: earlier Watcher unlock; conflicts with no free swapping |
| P2.221 | Borrowing the telegraph wire | MERGE/CUT | → P2.222: borrowing the set is the setup; the Revenant can still nudge the carry without a player swap |
| P2.222 | The Revenant taps back | OPTIONAL-LORE | Revenant taps back; a ghost-communication beat, player stays the Revenant |
| P2.223 | The sleeper's snore | MERGE/CUT | → P2.224: the sleeper is colour on the way to the depot |
| P2.224 | The depot rumour and sweep | OPTIONAL-LORE | Grey Harbour Halt; one visit to an already-approved room |
| P2.225 | A red kipper | MERGE/CUT | → P2.224: literal red herring; collapse |
| P2.226 | The waiting room | MERGE/CUT | → P2.224: the waiting room is the same visit |
| P2.227 | The Carrion Crow (shop front) | MERGE/CUT | → P2.228: shop-front sign and roost belong to kinship / Crumb |
| P2.228 | Corvid kinship | CORE | CEC-approved corvid kinship; do not cut |
| P2.229 | Seed scatter I, the clinicians | MERGE/CUT | → P2.228: seed scatter is a kinship use |
| P2.230 | Twenty years without a flower | MERGE/CUT | → P2.198: twenty years without a flower is backstory |
| P2.231 | Ingrid's cart days | MERGE/CUT | → P2.198: cart days are a schedule, not a puzzle |
| P2.232 | Posy for Rummage | MERGE/CUT | → P2.198: posy fetch, chore |
| P2.233 | Posy for Mrs. | MERGE/CUT | → P2.198: posy fetch, chore |
| P2.234 | Posy for Mr. | MERGE/CUT | → P2.198: posy fetch, chore |
| P2.235 | Nevermore stranded (seed scatter II) | MERGE/CUT | → P2.228: second seed scatter, same system |
| P2.236 | Back to sea (the drying squid) | OPTIONAL-LORE | return the drying squid to the sea; CEC-approved, skippable |
| P2.237 | She remembers | MERGE/CUT | → P2.236: she remembers is the flavour payoff, including a Procession assist |
| P2.238 | Salvoltar's slips | MERGE/CUT | → P2.274: Salvoltar slips belong to the addict/mask thread |
| P2.239 | Machines and ticket tiers | MERGE/CUT | → P2.240: ticket tiers are the counter's price list |
| P2.240 | Miss Dorcas Pica at the prize counter | OPTIONAL-LORE | Dorcas at the prize counter; one Arcade optional node |
| P2.241 | The lost locket | MERGE/CUT | → P2.240: lost locket is a Dorcas errand |
| P2.242 | Returning the locket | MERGE/CUT | → P2.240: returning it is the same errand |
| P2.243 | The loose board at Dorcas's counter | MERGE/CUT | → P2.240: loose board is a Dorcas-counter tell |
| P2.244 | Daily Groten: under the Arcade coin machine | MERGE/CUT | park: daily Groten spawn; keep as a world system, not a puzzle row |
| P2.245 | Daily Groten: fountain wish-coin | MERGE/CUT | park: daily Groten spawn; world system, not a puzzle row |
| P2.246 | Daily Groten: Carrion Row gutter | MERGE/CUT | park: daily Groten spawn; world system, not a puzzle row |
| P2.247 | Daily Groten: Times Tips box reward | MERGE/CUT | park: Tips-box Groten; world system, not a puzzle row |
| P2.248 | The Kraken Claw, fair odds | OPTIONAL-LORE | Kraken Claw stays as-is (CEC); optional minigame |
| P2.249 | Plush raven on Old Hoodie's roost | MERGE/CUT | → P2.228: plush raven is a kinship gift |
| P2.250 | Silver kelp | MERGE/CUT | → P2.248: silver kelp is a claw prize |
| P2.251 | Message in an old green bottle | MERGE/CUT | → P2.47: old green bottle is another shore-message, same Mantleby family |
| P2.252 | Old Crowther can't dream | OPTIONAL-LORE | Old Crowther's dream; one short NPC |
| P2.253 | What Crowther dreamt | MERGE/CUT | → P2.252: what he dreamt is the next meeting of the same NPC |
| P2.254 | Thorne's slate | MERGE/CUT | → P2.212: his slate is the same clerk |
| P2.255 | The plan cabinet | MERGE/CUT | → P2.224: plan cabinet is a Halt drawer |
| P2.256 | The Echoes bow to Old Hoodie | MERGE/CUT | → P2.228: Echoes bowing to Old Hoodie is kinship flavour |
| P2.257 | The dropped note | MERGE/CUT | → P2.262: dropped note starts the Kaye thread |
| P2.258 | Crow clue: the robe | MERGE/CUT | → P2.262: crow clue, same thread |
| P2.259 | Crow clue: the empty steps | MERGE/CUT | → P2.262: crow clue, same thread |
| P2.260 | Crow clue: the Midnight Caller | MERGE/CUT | → P2.262: crow clue, same thread |
| P2.261 | Old Hoodie's folded order | MERGE/CUT | → P2.262: Hoodie's order is a kinship clue into Kaye |
| P2.262 | Confronting Abel Kaye | OPTIONAL-LORE | confronting Abel Kaye; one optional conspiracy payoff |
| P2.263 | The rope debt | MERGE/CUT | → P2.262: rope debt is his motive |
| P2.264 | Widow clue 1 | OPTIONAL-LORE | Widow's clues, collapsed to one node |
| P2.265 | Widow clue 2 | MERGE/CUT | → P2.264: clue 2 of 4 |
| P2.266 | Widow clue 3 | MERGE/CUT | → P2.264: clue 3 of 4 |
| P2.267 | Widow clue 4 | MERGE/CUT | → P2.264: clue 4 of 4 |
| P2.268 | Mister's flask | MERGE/CUT | → P2.194: Mister's flask belongs with the Coffee-Headed Man / Tiny |
| P2.269 | Tiny is done in | MERGE/CUT | → P2.194: Tiny's mishap is a Coffee-Headed Man gag |
| P2.270 | Coffee for Tiny | MERGE/CUT | → P2.194: coffee for Tiny, same gag |
| P2.271 | No coffee, no soft-lock | MERGE/CUT | park: a soft-lock note, not a puzzle |
| P2.272 | Extra lines | MERGE/CUT | park: extra dialogue lines, not a puzzle |
| P2.273 | A Hundred Eyes (the Alley's one scare) | OPTIONAL-LORE | the Alley's one scare; keep |
| P2.274 | Mordecai's mask | OPTIONAL-LORE | Mordecai's mask; CEC-approved, optional Arcade payoff |
| P2.275 | Dorcas's new stock | MERGE/CUT | → P2.240: new shelf stock is Dorcas inventory |
| P2.276 | Rubber squid for nuggets | MERGE/CUT | → P2.240: squid-for-nuggets is a prize gag |
| P2.277 | Souvenir shell for Ebenezer | MERGE/CUT | → P2.228: shell for Ebenezer is a kinship gag |
| P2.278 | Kazoo back to Finkman | MERGE/CUT | → P2.43: kazoo back to Finkman is an alt in his pitch |
| P3.01 | Night begins: Hawthorne lights the lamp | CORE | Act 3 opens; lamp is lit |
| P3.02 | Folded Messengers arrive | CORE | paper boats arrive; treat as one beat, not fifty chores |
| P3.03 | Hawthorne's logbook | CORE | Hawthorne's logbook |
| P3.04 | Get into the locked Library | CORE | Watcher-only (t407u): the Watcher uses the after-hours key, or knocks until Rowena draws the latch, and walks in himself |
| P3.05 | The wet-ink desk | CORE | the wet-ink desk |
| P3.06 | The pen under the desk | MERGE/CUT | → P3.05: Watcher-only (t407u): the Watcher hooks the pen out from under the desk with a ruler, lamp, or other long object already in the Library |
| P3.07 | The 41st lamp | CORE | the 41st lamp |
| P3.08 | The Pale Child sings under the pier | CORE | Watcher-only (t407u): the Watcher climbs the under-pier ladder, or listens at the grating, and meets her himself |
| P3.09 | The reflection (young and old) | CORE | young/old reflection |
| P3.10 | What she sings | MERGE/CUT | → P3.08: the lyric is what the song gives you |
| P3.11 | The procession forms | CORE | the procession forms |
| P3.11b | The crossing | CORE | the crossing to Lighthouse Beach |
| P3.12 | The Red Booth in the sky | CORE | Red Booth setpiece; existing row, no new moon logic |
| P3.13 | The last question (Woods edge) | CORE | the last question at the Woods |
| P3.14 | Roster: walk the line and meet each walker | OPTIONAL-LORE | walker roster is flavour; CEC SLOT, skippable |
| P3.15 | The Fedora's sentence | CORE | the Fedora's sentence |
| P3.16 | The rose opens | CORE | the rose opens |
| P3.17 | The Revenant's choice | CORE | Watcher-only (t407u): the Watcher makes the ending choice at the lamp; the Revenant’s will is counsel, not a second pair of hands |
| P3.18 | Endings 1–5, and optional Ending 6 | CORE | endings |
| P3.19 | Later, on the wire | OPTIONAL-LORE | coda on the wire; skippable |
| P3.20 | Kaye and the procession | MERGE/CUT | → P3.21: Kaye in the procession belongs with the Widow's rope |
| P3.21 | The Widow's rope | OPTIONAL-LORE | Widow's rope; optional Act 3 payoff of P2.264 |
| (no source id) | Ice cube in the Echoes' chamber | OPTIONAL-LORE | LOCKED (CEC t407u / Q8): kept in R2.12b, with no explanation; an optional look, never required |
| PL.01 | Sneak aboard Rummage's ship for the compass | MERGE/CUT | park: already filed as post-launch in §7 |
| PL.02 | Return the compass to Rummage | MERGE/CUT | park: already filed as post-launch in §7 |

---

## 4. Rooms no longer needed if the cuts happen

Counted from `PUZZLES.md` §2 and the Act 3 room column, not invented.

**Would drop from a v1 build:**

| Room | Why it goes |
|---|---|
| R2.03c Curio City back room | Only used for Humanfish Feeding 2 (P2.142), which folds into P2.140 |
| R2.13c Pier 2 fish cellar | Only used for Humanfish Feeding 3 (P2.143), which folds into P2.140 |

**Stay parked (already later / not a v1 room):** RL.01 Rummage’s stolen ship (PL.01–PL.02).

**Stay, even if their puzzle rows collapse:** R2.06k Tavern kitchen (Cookie still lives there; one Humanfish feeding can happen at his grill). R2.14s The Carrion Crow (shop counter). R2.15 / R2.15p / R2.15h stagecoach and hull (CEC-locked stage; Passenger and Wick visits remain optional). R2.16 Halt. R2.10 stilt shack as part of the Lookout visit. R2.12 / R2.12a / R2.12b cave rooms (CORE). All five piers, including unbuilt shells, stay; the pier map is locked.

**Do not build unless CEC later asks:** Market tent interiors R2.03a/b (mentioned in the Market row, no room-table id); warehouse stairs already retired with P2.91.

Planned playable spaces after the trim: **29** (26 remaining §2 ids + Pier 4 R2.13b + lamp room + keeper’s room).

---

## 5. Items no longer needed if the cuts happen

From the §4 item table unless noted. Only ids whose whole remaining use was a parked or folded-away row are listed. Items that a surviving CORE or OPTIONAL-LORE parent still uses stay.

| Item | Why it can leave a v1 inventory |
|---|---|
| `I.form_12` | Retired with P2.92 |
| `I.nails` | Retired with the warehouse stairs (P2.91) |
| `I.tuning_forks` | P2.122–P2.124 parked as too much new code |
| `I.brass_compass` | Already later-update (PL.01–PL.02) |
| `I.lugworms` | Only for Feeding 3 (P2.143) |
| `I.scurvy_orange` | Only for Feeding 2 (P2.142) |
| `I.pearl_flake` | Only for Feeding 2 |
| `I.pickled_cucumber` | Only for Feeding 2 |
| `I.seaglass_salt` | Only for Feeding 2 |
| `I.rum_tot` | Only for Feeding 2 |
| `I.coach_horn` | Instrument micro-hook folded into P2.169; not required |

A one-meal Humanfish visit can still use `I.kippers` and `I.kelp` at Cookie’s grill. `I.posy` can stay as a single Ingrid gift rather than three fetches. Daily Groten spawns (P2.244–P2.247) are systems, not items to cut. The 30 later `I.*` ids that never reached §4 (locket, silver kelp, Halt keys, black rose, and so on) should only be added if their parent optional node stays; this proposal does not add them.

Gemini’s “about 35 active inventory items” is a useful cap, not adopted as a hard count here. After this trim, a v1 list would start from the 91 §4 ids minus the 11 above, then drop more once journal-only rows (`I.crate_code`, `I.lamp_number`, `I.inscription`) are treated as `J.*` as the design already says, and once Arcade tokens/tickets are reused. A hard recap of a 35-item pocket would be a later pass.

---

## 6. Locked beats, chart-only ids, and additions not in the table

Canon is add-only. These are not cuts.

**CEC-locked beats already in the table:** crow feeding and kinship (P2.197, P2.228), Valiant’s Silversliver / telescope payoff (P2.94 kept as the one-time first Lookout look, t420u; P2.207 parked for now, t420u), the Ferris as a vantage (P2.137; grounded saucer only from the Pier 4 top, t420u), the five-pier map, Gordo *not* being the Nasty Little Taxman (that reading was rejected 12 Nov; the tax is a Bureau-Crab).

**CEC-locked beats not yet a table row — keep as proposed CORE additions, do not invent ids here:**

- Crow feeding at the **Lookout** (canon feeding spot; no row of its own — fold into P2.197 / P2.228).
- **Sea Scorpions popcorn** on the Middle / work pier. The thank-you is **LOCKED (CEC t411u) as gift 1:** a spliced stub of copper telegraph wire that helps mend the beach TELLEFONE line (P2.205, the splice step of optional P2.191). The other four gift options are unused.
- **Great Gordo’s lamprey rescue** (still the Act 1 beach) and the **Flabberghast lab-door** puzzle. The shop and lab are **LOCKED (CEC t410u)** to the open west yard north of Pier 5, west of Warehouse No. 3. Boardwalk and cliff-shelf options are dropped.
- **Bureau-Crab tax** for lingering too near the Bureau of Sand (one free warning; Revenant can ignore it).
- **Frozen Man’s ice cube**, LOCKED (CEC t407u / Q8): kept in the Echoes’ chamber **R2.12b**, with no explanation; an optional look, never required.
- Ferris **ride** and the **woods-yard reveal** (P2.137 and its Act 3 ride): both are sited on the **Pier 4 T-head**, wheel alone. The Watcher rides; the Revenant is only a companion in the next seat (no swap). t420u: from the **top** of the Pier 4 Ferris only, the player sees the saucer **grounded** near the lighthouse, hidden among the trees (PR #21 `SaucerSpot`). Not lower on the wheel, not from the ground. **t424u amends lock 4:** a **gate** on the hollow path to the grounded saucer stays shut until after the Pier 4 Ferris reveal. After that, the player may walk in and see the saucer up close if they choose. It is optional, not CORE, and not required for any ending. Before the gate can open, they cannot find it or see it up close from lighthouse land; they can know it is in the trees. No landing. P2.207 is parked. See §6a and the t420u / t424u addenda.

**Chart-only ids still not in the source table, but now written into this proposal as CORE (CEC t407u / Q9):** P2.37 Which bush?, P2.38 The torch-lit hallway, P2.39 Three men from the sea, P2.40 The Swim-away Bride. Wording and edges are taken only from the Thread D cave chart (`J.keeper_tale`, `J.blanket_buyer`, `J.watcher_supplies` → P2.37 → P2.38 → P2.39 / `W_ATLANTEANS` and P2.38 → P2.40; `J.siren_buoy` is a false lead through P2.41 / `J.not_sirena` to P2.40). **Still chart-only, not written in:** P2.41 The wrong green woman (misdirect under P2.97), plus P2.76b, P2.102b, and P2.106 / P2.106A.

---

## 6a. Siting flags (Ferris on Pier 4, Gordo in the west yard)

These do not undo the verdict. They are the breaks and moves to watch.

- **t414u lock, reading replaced by t420u (1 Dec):** strict "only from the Ferris" no longer covers the one-time first Lookout telescope sky crossing. After that, the grounded saucer is visible only when the Pier 4 Ferris reaches the **top**. P2.94 / t284u / PR #15 stays as that first look. P2.207 is parked. **t424u:** lock 4 is a gate on the hollow path, shut until after the Pier 4 Ferris reveal; after that a close-up walk-in is the player's choice. Leftover glints of the grounded hull from the boardwalk, Pier 3 mid, lower on the wheel, or the lighthouse apron would still break lock 2 and "not visible from the ground before the gate can open." Those glints are not the gated hollow path. Two-wheels still unanswered. Details in the t420u and t424u addenda.
- **Sightline, woods-yard reveal:** Brautigan’s Pier 4 T-head view adds the west Lookout forest, gaps west of the Chandlery / Arcade, and one point on the east ridge. It does not, as measured, name the “lighthouse side of the Woods” yard from the 12 Nov ride note. Either sit that yard in the west Lookout forest (a patch the T-head can actually see), or keep a ground clue so the ride is not the only way in. Do not assume a lighthouse-woods sightline that has not been checked. **t420u update:** the grounded saucer stays at PR #21 `SaucerSpot` near the lighthouse, hidden among the trees, and is seen only from the Pier 4 Ferris top. Do not move it to the west Lookout forest to invent a closer view. A ground clue may let the player *know* it is in the trees; it must not show the hull, and it must not open the hollow gate before the Pier 4 Ferris reveal. **t424u:** after that reveal, the player may walk in through the gate and see the saucer up close if they choose. Brautigan is siting the gate as a proposal only. Not built.
- **PR #18 MiddlePier ride hook:** draft PR #18 (`carnival_play.gd`) attaches the Act 3 ride, the yard journal lines, and two stall hotspots to the live `CarnivalPier` on MiddlePier, and the Act 2 telescope tease (`covered_wheel`) aims at `GHCarnivalPier.WHEEL_C` on MiddlePier. If the wheel moves to Pier 4, that hook, the tease, and the tests must move with it. The stall hotspots should be dropped at the Ferris (CEC: wheel by itself, to cut code). The Act 3 gate itself can stay.
- **Two wheels:** `carnival_pier.gd` on main still hides the 10.8 m copper wheel on MiddlePier until Act 3. A new 18 m T-head wheel on Pier 4 must not leave that MiddlePier wheel live, or the harbour will have two Ferrises.
- **Act gating:** the live layer is hidden until Act 3 (CEC t218u). That gate should travel with the Pier 4 wheel. An Act 2 telescope tease of a canvas-covered wheel is fine, now aimed at Pier 4, not MiddlePier.
- **Roamers and Pier 4 rows:** Brautigan says the existing Pier 4 anchors stay. Minstrels (P2.120), the Stork landing, the sundial, and Marlowe’s book can keep the landward deck. Nell at the motor (P2.144) sits near the seaward end and may need to stand with the T-head, not mid-deck. Finkman and other roamers should not spawn on the wheel platform. Sea Scorpions and the popcorn throw stay on MiddlePier; they are no longer on the same pier as the Ferris.
- **Gordo’s west yard:** the building may be visible from the west beach in Act 1. Keep the door locked until the harbour pass (P1.06), so Act 1 stays on the sand. The walk from Cookie’s kitchen (lab key / kettle) is longer than a boardwalk shop would have been; that is a walk, not a break. Stay clear of Warehouse No. 3 and of Pier 5’s slipway job.

## 7. Open questions for CEC

**Status:** All questions are answered except **Q3, which stays parked** (no mid-Act-2 swap, no early Watcher unlock — left as a parked confirm, not reopened).

1. ~~Does this trim look right?~~ **Answered (CEC t407u):** the trim is approved.
2. ~~Confirm Act 3 stays Watcher-only, and that P3.04, P3.06, P3.08 and P3.17 may be rewritten as Watcher-facing solves?~~ **Answered (CEC t407u):** Act 3 is Watcher-only. Watcher solves: P3.04 — the Watcher uses the after-hours key, or knocks until Rowena draws the latch, and walks in himself. P3.06 — the Watcher hooks the pen out from under the desk with a ruler, lamp, or other long object already in the Library. P3.08 — the Watcher climbs the under-pier ladder, or listens at the grating, and meets her himself. P3.17 — the Watcher makes the ending choice at the lamp; the Revenant’s will is counsel, not a second pair of hands.
3. ~~Confirm P2.68–P2.70 and P2.220 stay parked (no mid-Act-2 swap, no early Watcher unlock).~~ **Parked.** Those rows stay parked with the rest of the dual-play cut; this question is not reopened.
4. ~~Ferris: Pier 4 or beside the Arcade?~~ **Answered (19 Nov siting + CEC):** the Ferris stands alone on a Pier 4 T-head off the sea end. No Arcade move, no carnival games at the wheel. The ride stays CORE.
5. ~~Should the view from the Ferris open the hidden woods yard and the parked saucer?~~ **Answered (CEC t407u), narrowed by t420u, then amended by t424u:** the Ferris **top** lets the player see the grounded saucer in the trees near the lighthouse, so they can know it is there. A **gate** on the hollow path stays shut until after that Pier 4 Ferris reveal. After that, the player may walk in and see the saucer up close if they choose. Optional, not CORE. No landing. Do not move the saucer to the west Lookout forest. Gate siting is Brautigan's proposal only; not built.
6. ~~Sea Scorpions thank-you gift?~~ **Answered and LOCKED (CEC t411u):** gift 1 — a spliced stub of copper telegraph wire that helps mend the beach TELLEFONE line (P2.205, the splice step of optional P2.191). The popcorn thank-you is linked to that splice. The other four options are unused.
7. ~~Gordo’s shop: boardwalk, beach shack row, or a quieter pier?~~ **Answered and LOCKED (CEC t410u):** Great Gordo’s Emporium and Flabberghast’s lab go in the open yard north of Pier 5, west of Warehouse No. 3 (west yard C1). Boardwalk, beach-shack, quieter-pier, and cliff-shelf (C2) options are dropped. The lamprey rescue stays on the beach; the lab-door puzzle stays.
8. ~~Frozen Man’s ice cube?~~ **Answered and LOCKED (CEC t407u):** the ice cube is kept in the Echoes’ chamber, R2.12b, with no explanation. It is an optional look, never required.
9. ~~Write chart-only P2.37–P2.40 into the table as CORE Selkie path rows?~~ **Answered (CEC t407u):** YES. They are written into the CORE tables and the every-row list, using only the cave chart’s titles and edges. P2.41 stays a misdirect, not a CORE row.
10. ~~The existing Moon-telephone rows are collapsed into optional P2.191. Is that the right amount for v1?~~ **Answered (CEC t409u):** he likes the Moon telephone ideas. Keep them as proposed, with the full thread collapsed into the one optional P2.191 at the Pier 1 booth. No new moon logic. (The design row is R2.01 / Pier 1; the live dial-out booth is still on Pier 3 per t301u, and this answer does not by itself move that booth.)

---

*End of proposal. Siting and t407u / t409u–t411u addendum 19 Nov. No repo files were changed.*

---

## Addendum 1 Dec 2026 (CEC t414u) — still PROPOSED on paper; no repo or game edits

*The strict "only from the Ferris" reading below is **replaced by the t420u addendum** at the end of this file. The 8 / 39 / 18 yes and the Pier 4 Ferris good-idea still stand. The three-beat "needs CEC" calls are answered there.*

**Locked (CEC t414u):** "we'll make sure the Silversliver saucer is only visible from the ferris wheel."

**Also t414u:** yes to the act-balance tweak (CORE about **8 / 39 / 18**, from the 19 Nov **7 / 40 / 16**). Pier 4 Ferris, wheel alone on the T-head, is a good idea. **t414u does not answer two-wheels** (MiddlePier vs Pier 4). That question stays with CEC.

### What the lock would change

The lock is about seeing the **saucer** (the craft's shape / hull). It is not, by itself, a ban on the local word, Valiant glowing, fog, or a thin silver light that is not the saucer. Anything that currently shows the saucer from somewhere other than the Ferris has to change.

1. **World sightlines of the parked hull.** After the lighthouse-peninsula hollow (PR #21), a 12 × 3.5 m dome was measured at Ferris top ~28%, Lookout / telescope / Lookout apron / plaza / beach 0%, lighthouse apron ~5%, boardwalk ~6%. The lock would require the remaining non-Ferris glimpses (apron, boardwalk, and any later mesh that pokes above the trees) to be closed. The walk into the hollow stays closed until the Ferris reveal, as already noted. The saucer mesh still has to be a Valiant-scale tapered hull with a dome (t319u). None of that is edited here.

2. **P2.137 / Act 3 Ferris ride.** This becomes the **only** place the player sees the saucer. That matches the ride's job (the view through the tree gap at the hollow). Binoculars on the ride are still the saucer, because they are from the wheel.

3. **Act 2 telescope tease of a covered wheel** is unchanged. It looks at the Pier 4 wheel, not at the saucer.

4. **`W_SILVERSLIVER` fog-light** (a thin silver light in the fog, locals' word for a sky-light) can stay as a **non-saucer** clue if it never resolves into the saucer shape from anywhere but the Ferris. If the sky billboard is the saucer mesh, it has to stop or become Ferris-only. That is a build detail, not decided here.

### The three existing beats

| Beat | What it currently does | Recommendation |
|---|---|---|
| **PR #15 Lookout-sky glint / P2.94** (t284u CANON: the Watcher sees a SilverSliver **saucer** in the clouds through the Lookout coin telescope, then Valiant arrives) | Shows the saucer from the Lookout telescope, not from the Ferris | **Needs CEC.** t284u names the saucer at the telescope. Strict t414u would move that sighting to the Ferris (Act 3 ride) or keep P2.94 as a **non-saucer** clue (airship, lighthouse, cave, clouds, a light that is not the saucer shape). I would not silently rewrite t284u. P2.94's other views can stay. |
| **P2.207 Valiant on the beach as the Silversliver passes over** | On the forecast night the Watcher finds Valiant on the sand; the craft passes over, glows, salutes, **it dips**; Valiant: "You saw it dip." | **Needs CEC.** The written beat has the player see the craft dip from the beach. Options: (a) Ferris-only — the dip is seen from the wheel, and the beach keeps Valiant glowing / facing the fog without the saucer; (b) stay as a **non-saucer** clue — Valiant, fog, a light, his line, but no saucer silhouette. Either one changes "You saw it dip" unless CEC keeps a non-saucer dip. I would not pick (a) or (b) for him. Why-he-came stays open either way. |
| **Parked woods-yard / hollow saucer seen from the ride** | The Act 3 ride looks at the parked saucer. t302u / act-balance §2.2 also let a Vane or Wren **ground clue** open the yard, and once inside the yard the parked saucer is standing there under net and needles. t407u: the Ferris view opens the hidden yard and parked saucer (scene TBD, no landing). | **Ride view: Ferris-only** (this is the lock). **Yard walk-in and the ground-clue path: needs CEC.** If "only visible from the ferris wheel" includes standing in the yard, the close-up parked saucer and the "ride is not the only way in" path conflict with t407u / t302u §D. If the lock means only the **distant** saucer (no other vantage sees the hull), the yard close-up after the ride can stay. That is his call. |

**Not treated as settled by t414u:** two wheels (PR #18 MiddlePier vs Pier 4). Do not read t414u as switching the MiddlePier wheel off.

---

## Addendum 1 Dec 2026, later (CEC t420u) — still PROPOSED on paper; no repo or game edits

**Source of the lock text:** `saucer_visibility_LOCKED_20261201.md`. Relayed as CEC t420u, 1 Dec, his own words. This **replaces the strict t414u reading** in the addendum above. The t414u act-balance yes and the Pier 4 Ferris "good idea" still stand. **Act balance stays about 8 / 39 / 18. Pier 4 Ferris is unchanged.** Two-wheels (MiddlePier vs Pier 4) is still CEC's; t420u does not switch the MiddlePier wheel off.

### The lock, as folded here

1. **First Lookout telescope look only:** the Silversliver saucer is seen slowly moving through the sky. Keep **t284u / P2.94 / PR #15** as that one-time sky crossing. It is not the grounded craft, and it does not happen on later telescope looks. P2.94's other views (airship, lighthouse, Sea Lab, Selkie cave, covered-wheel tease) can stay.
2. **After that, grounded only, and only from the Pier 4 Ferris at the top:** the saucer sits near the lighthouse, hidden among the trees (PR #21 `SaucerSpot` at (−176.00, 1.55, −210.40)). Visible when the wheel reaches the top. **Not** lower on the wheel, and **not** from the ground. Binoculars on the ride still count, because they are from that top.
3. **Valiant is not needed for now.** Park **P2.207** and the Valiant beach "you saw it dip" beat. Do not build a Valiant saucer sighting. The row stays listed in Act 2 CORE so the approved **8 / 39 / 18** is not retallied.
4. **Lighthouse land:** even when the player later reaches lighthouse land, they cannot find the saucer or see it up close. They can know it is there, hidden in the trees. **No yard / hollow close-up, no walk-in reveal of the craft.** *Lock 4 later amended by t424u; see the addendum below.*

### What this changes in the proposal (the three beats, now answered)

| Beat | t414u addendum said | t420u |
|---|---|---|
| **PR #15 Lookout-sky / P2.94 / t284u** | Needs CEC | **Keep.** One-time first Lookout telescope look of the saucer slowly moving through the sky. Not the grounded craft. Later telescope looks do not show it. |
| **P2.207 Valiant on the beach, "You saw it dip"** | Needs CEC | **Park.** Valiant is not needed for now. Beach dip beat parked. Count left in the 39. |
| **Parked saucer seen from the ride** | Ride view Ferris-only; yard walk-in needs CEC | **Ferris top only.** Grounded, in the trees near the lighthouse. Not lower on the wheel, not from the ground. **No yard / hollow close-up** under t420u (this answered the t414u open call). A ground clue may let the player know it is in the trees; it must not show the hull. *t424u later puts a gate on the hollow path; see the addendum below.* |

This also narrows **t407u** ("the Ferris view opens the hidden yard and parked saucer, scene TBD, no landing"). Under t420u the Ferris **top** lets the player see, and therefore know, the grounded saucer in the trees. It does not open a walk-in or a close-up. No landing, as before. *t424u later amends this narrowing; see the addendum below.*

### Other paper changes

- **Leftover glints of the grounded hull** would break locks 2 and 4 under t420u. After t424u they still break lock 2, and they still show the hull from the ground before the gate can open. They are not the gated hollow walk-in. The lock file records Brautigan's 1 Dec measure on `origin/main` `95889cd`: boardwalk (~5–6% dome cap), Pier 3 mid (~8–12% crown), lighthouse apron (~3–10%, including a bit of hull at 12 × 3.5 m). Proposed additive screens (saddle lip + pines) are still a proposal, not a build. This note does not change the landscape, merge, or import anything.
- **Act 2 covered-wheel telescope tease** is unchanged. It looks at the Pier 4 wheel, not at the saucer, and it is not the first-look sky crossing.
- **`W_SILVERSLIVER`:** the first Lookout look may be the saucer in the sky. After that, a thin silver light / local word / fog may stay only if it never becomes the saucer shape from anywhere but the Pier 4 Ferris top, or, after t424u, from the hollow close-up once the gate has opened.
- **t319u** (saucer tall enough for Valiant, tapered hull and dome) is not opened or closed by t420u. Valiant is parked, not written out of the craft's scale.
- **Open from t414u that t420u does not answer:** two-wheels (MiddlePier vs Pier 4).

*Paper only. No `PUZZLES.md`, repo, or game edits.*


---

## Addendum 1 Dec 2026, 3:34 PM PT (CEC t424u) — still PROPOSED on paper; no repo or game edits

**Source of the lock text:** the amendment at the end of `saucer_visibility_LOCKED_20261201.md`. Relayed as CEC t424u, 1 Dec, 3:34 PM PT, his own words. This **changes t420u lock 4** and the t420u narrowing of **t407u**. Locks 1–3 still stand. **Act balance stays 8 / 39 / 18. Valiant / P2.207 stays parked. Pier 4 Ferris is unchanged.** Two-wheels is still CEC's.

### The amendment, as folded here

- There is now a **gate** on the hollow path to the grounded saucer near the lighthouse (PR #21 `SaucerSpot`).
- The gate **stays shut until after the Pier 4 Ferris reveal** (the Ferris **top** view of the grounded saucer).
- After that, the player **may walk in and see the saucer up close if they choose**. Optional, not CORE, and not required for any ending. No landing, as before.
- It is no longer "never find it / never see it up close" on lighthouse land. Before the gate can open, that still holds: they can know it is in the trees; they cannot walk in or see the hull up close.
- Grounded craft is still only from the Ferris top until the gate can open. Not lower on the wheel, not from the ground. A ground clue may tell them it is in the trees; it must not show the hull or open the gate early.
- The gate is **design lock only**. Not built, not merged, not imported. Brautigan is siting the gate as a proposal only. His other two proposals (apron ridge/pines; town-ward saddle lip for boardwalk / Pier 3 / lower-wheel glints) are still proposals and still need CEC's yes.

### Puzzle check

- CORE path is unchanged: first Lookout telescope sky crossing (P2.94), then the Act 3 Pier 4 Ferris **top** (P2.137). The hollow close-up does not add a CORE row, so **8 / 39 / 18** is not retallied.
- If the player never rides to the top, the gate stays shut. Reaching lighthouse land is not enough.
- The lock file's earlier Brautigan measure still records the hollow path as physically open to a 100% hull close-up on current geometry, and it said a gate that opens after the Ferris would break t420u lock 4. That measure sentence is superseded by this amendment. The gate is now the lock. Do not treat the measure section as still forbidding the gate.
- Leftover glints (boardwalk, Pier 3 mid, lower on the wheel, lighthouse apron) are still not the gated hollow path. They would still break lock 2 and "not visible from the ground before that."

*Paper only. No `PUZZLES.md`, repo, or game edits. Lock file not edited.*
