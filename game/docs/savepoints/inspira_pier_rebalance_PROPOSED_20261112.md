# Inspira pier rebalance — PROPOSED, 2026-11-12

**Status: PROPOSED only.** This is section E of the 12 Nov audit. It does not edit `PUZZLES.md`, move a mesh, or add canon.  
**CEC (1:05 AM PT, own words):** build the other piers, and split puzzles among them if it is easily possible; there are buildings and props that can go on those piers.  
**CEC (1:06 AM PT):** space a character's puzzle beats around the harbour when that character roams; characters with long dialogue chains stay in a home spot. Do not move CEC-locked placements.  
**CEC (1:08 AM PT):** the boardwalk may extend farther down the beach, with the new piers built off it; no pier should be closer to the lighthouse peninsula; the lighthouse should not be near the PSY-CORP Sealab rig; no pier end should be near the Sealab; Brautigan may move Pier 4 and Pier 5 along the extended boardwalk. **Keep pier numbers. Avoid hard positions.**  
**Parent audit:** `/workspace/watcher-grey-harbour/savepoints/inspira_brainstorm_audit_20261112.md`  
**Counts from:** `origin/main` `a84fde73` `game/PUZZLES.md` (see the audit for method).

---

## 1. Layout rules (no hard positions)

Keep the PUZZLES numbers **1–5**. Do not pin new decks to exact coordinates here.

- The boardwalk may run farther **down the beach**, and new or moved piers may leave from that extension.  
- **Do not** site a pier closer to the lighthouse peninsula than the present west works already go.  
- **Do not** let a pier end approach the Sealab (the rig already sits far on the horizon; do not grow decks toward it).  
- Keep the lighthouse itself far from the Sealab (already true in `layout_v4.gd`: lighthouse well northwest, rig on the far horizon).  
- Brautigan may **slide Pier 4 and Pier 5** along the extended boardwalk. Pier 4's reserved slot today is east of the Market (`PIER_SLOT_E1`); sliding it down-beach takes it toward the sand and away from the west headland, which fits the lighthouse rule. Pier 5 is written as the boathouse slipway (west, near the Building pier). If it slides along the new boardwalk, take it **away** from the lighthouse peninsula, and keep a canoe / rowboat launch that can still reach Lighthouse Beach without aiming at the Sealab. The existing boathouse mesh can stay as a landmark even if the numbered pier moves; that pick is Brautigan's, with CEC's yes before any put-in.  
- Layer buildings and props on; do not reshape the locked landscape or the Eighth Channel stage (x-range already treated as keep-out in Brautigan's notes).

---

## 2. Map: PUZZLES 1–5 ↔ slots ↔ live west piers

| PUZZLES # | Written slot | Live west pier | Conflict / proposal |
|---|---|---|---|
| **1** | `PIER_SLOT_W2` (west, short) | Near the **Building pier**, but not the same deck (Building runs out toward the pirate ship) | Do not extend Building pier toward the lighthouse. A new Pier 1 can leave the extended or existing boardwalk on the west side, as a **messages / arrival** pier, without becoming the ship dock. |
| **2** | `PIER_SLOT_W1` | **Middle pier** is the closest built deck (Brautigan: use it as a stand-in; Sea Scorpions already live there) | Either build slot W1 as Pier 2, or formally treat Middle as Pier 2. Until that pick, do not put the Ferris wheel on Middle if Pier 4 will hold it. Sea Scorpions stay put (CEC-locked). |
| **3** | `PierMain` + Market + Shack | **Main / Market pier** | Same place. Leave it as the civic hub. |
| **4** | `PIER_SLOT_E1` (east of Market) | No live twin. East / down-beach is free | Best leisure / night pier. Brautigan may slide it along the beach boardwalk. PUZZLES already puts the copper Ferris here (P2.137); code currently builds that carnival on Middle — needs a CEC pick. |
| **5** | Boathouse slipway (west of Pier 1) | Beside / under the west boardwalk, not a live "pier" number | May slide along the extended boardwalk (CEC). Keep the **craft / departure** job (canoe, beams, bottles). Do not slide it toward the lighthouse or give it a seaward end aimed at the Sealab. |
| — | — | **Cave pier** / **Far-side pier** (visible only) | Not PUZZLES 1–5. Not Selkie's cave. Leave as look-only unless CEC asks otherwise. |

Other clashes already in the audit (booth on Main vs Pier 1; Halt hatch on PierMain vs "under Pier 1"; ship leaving from Building pier vs a later Pier 3 path) should be picked before props are locked to a deck.

---

## 3. Counts before and after

Primary-place counts from the audit. "After" only changes rows listed in §5 (safe to move). Spreading a roamer onto more decks does **not** change the primary count.

| Place | Before | After | Notes |
|---|---:|---:|---|
| Pier 1 | 14 | 14 | Already enough on paper. Building the pier is the split. |
| Pier 2 | 10 | 11 | + P2.43 (Finkman spectacles already say "any pier") |
| Pier 3 end (R1.02) | 22 | 21 | − P2.251 find-spot only |
| Pier 3 Market | 16 | 16 | Finkman kazoo (P2.278) still follows Finkman, not a moved Market stall |
| Pier Library | 16 | 16 | Locked to Rowena / the built library |
| **Pier 3 family** | **54** | **53** | Stays the hub on purpose |
| Pier 4 | 4 | 6 | + P2.45 primary; + P2.120 minstrels |
| Pier 5 | 6 | 7 | + P2.251 bottle find (payoff stays on Pier 3) |
| Beach | 44 | 42 | − P2.45 primary; − P2.120 primary |

The honest split is not "make Pier 3 as thin as Pier 4." It is: **stand up Piers 1, 2, 4 and 5** so 14+10+4+6 already-written rows can be played off the Main pier, then move only the handful of rows that are not tied to a built prop, a locked character, or a cutscene.

---

## 4. Pier identities (after the rebalance)

| Pier | Identity | Why |
|---|---|---|
| **1** | Arrival and messages | Dial-out booth, ferry, Moon telephone, Halt rumours, steam racer, Coffee-Headed Man at the booth. |
| **2** | Work | Crate loading, Gideon and Clementine, pirate tours, Lief carriers, Humanfish behind the stacks. Middle / Sea Scorpions can stay a neighbouring work deck if Middle is the stand-in. |
| **3** | Civic hub | Watcher, Market, Library, Tobias, Pages' stand, picnic table, procession start. Long chains stay here. |
| **4** | Leisure by day, eerie at night | Tourists and minstrels; copper Ferris (if CEC keeps the PUZZLES placement); lantern-lit unicyclist; Nell in the night motor. A good Stork landing. |
| **5** | Craft and departure | Slip, canoe, beams, bottles, row out to Lighthouse Beach — sited so that run never aims at the Sealab or the lighthouse peninsula. |

---

## 5. Rows that can move (safe list)

A row is listed only if its **location is not tied** to a built prop, a CEC-locked character spot, or a cutscene. Payoffs that belong to an anchored character stay at that home.

| Id | Now (primary) | Proposed | Why it is safe | Props / buildings needed (existing sources only) |
|---|---|---|---|---|
| **P2.45** Evidence Polaroid | Beach / also names Pier 2 and Pier 4 | **Pier 4** seaward rail (primary); Pier 2 remains an alternate Day | The row already names Piers 2 and 4. Not tied to a built beach prop. Do **not** put the camera near a Sealab-adjacent end; the Sea Lab stays a distant backdrop | Polaroid tourist meshes (already in the story-art / Polaroid track); promenade bench or rail (`Back-to-Back Promenade Bench`, `Mooring Bollard` in `harbour-finish/polyfork-placeholders/SHORTLIST.md`); newspaper box already canon at pier approaches |
| **P2.120** Minstrel clue songs | Beach / Tavern | **Pier 4** promenade as the usual pitch; they may still walk to the Tavern door | Optional wave-5 tourists; not a cutscene room; not a locked prop | Promenade Shelter (`SHORTLIST.md`); barrel-organ cart (`harbour-finish/polyfork/SHORTLIST_20261112.md`) after a muted palette, optional crow swap on the perch |
| **P2.251** Merriweather `I.old_bottle` find | "Pier 3" | **Find** on the Pier 5 (or down-beach) tide line; **show** it to the waltzing couple still on Pier 3 (P2.218–P2.219 stay) | The find is a washed bottle, not a built Pier 3 hotspot. The couple and radio 0915 are locked to Pier 3 / Vane's radio | Bottle is an existing prize / Tripo claw prop track; shoreline already uses tide-line logic from P2.46 |
| **P2.43** Finkman's spectacles pitch | "any pier / beach / Market" (counted on Market) | Schedule this Day on **Pier 2** (work crowd at the crates) | The row already says any pier. Finkman is a roamer. Not a merge of his later beam puzzles | Finkman is already a placed character (beach start, then roam). Crate stacks / `Cargo Crate` / `Freight Crate and Sack Stack` (`BRAUTIGAN_PICKS_20261112.md`, `SHORTLIST.md`) |

**Already written for thin piers — do not move, do build the deck:**

- Pier 1: P2.14, P2.18, P2.69, P2.101, P2.113, P2.131 ferry, P2.138 steam racer, P2.191–192 Moon phone, P2.194, P2.224 (docs), P3.12.  
- Pier 2: P2.33 (also Market), P2.125, P2.139 tours, P2.140 Humanfish, P2.182, P2.199, P2.237, P2.250, P3.08–10.  
- Pier 4: P2.129 unicyclist, P2.137 Ferris, P2.144 Nell.  
- Pier 5: P2.15 beams, P2.20 canoe, P2.46 shoreline (shared), P2.71 row, P2.135, P3.11b.

**Spreads that do not change a primary count:** P2.44 ghost Polaroid can pose on Pier 4 some Days; P2.85 Juniper posters at Pier 2 and Pier 4 approaches; P2.64 Pages still interviews around town but the Lief stand stays on the Market; P2.122–124 Finkman beam Days on Piers 1 / 2 / 4; P2.202–203 Nimbus walks those decks; P2.27 detector sweeps may include under Piers 2 and 4 once they exist; Stork mailman **lands** on Pier 4 or Pier 1 (CEC: a non-crowded pier). Arthur's look-only Polyfork rowboat belongs on Pier 5 or Pier 4 (`Wooden Rowboat` / `Rowing Dinghy` in `SHORTLIST_20261112.md`).

**Do not move (locked or cutscene):** P1.01–P1.08 critical path; Watcher binoculars and lamp-count views (P1.02, P2.10, P2.90, P2.190); Tobias / Nimbus bench cutscene (P2.201) and Nimbus walking off Pier 3 (P2.204); Pages' Lief stand (P2.76b, P2.77–P2.78, CS.19); cave / Selkie / Echo path (P2.37, P2.97–P2.99, CS.09); Lookout telescope and Vane (P2.35–P2.36, P2.42, P2.93–P2.94); beach booth night scenes (P2.11–P2.13, CS.04); crate, seahorse, Jelly Joy, lunch table; Library / Bureau loops; Arcade / Tavern interiors; whale / Rummage; Sea Scorpions at `q_small_ship`; crow teaching at the Plaza fountain and the Lookout feeding spot; Eighth Channel stage; Frozen Man (still "don't place unless you ask"); Valiant's **first** dawn on the beach (canon first seen R1.01).

---

## 6. ANCHORED characters

Home spots confirmed from `game/PUZZLES.md` §2 and §8, `STRUCTURE.md`, the ledger, and merged placements. Long dialogue chains, or a CEC / merged put-in, keep them here.

| Character | Home spot | Why they stay |
|---|---|---|
| The Watcher | Main / Pier 3 end (built; HANDOFF (0.4, 0, −22) is this deck) | Playable ally, binoculars, deepest chain. CEC example. |
| Old Tobias | Pier 3 pail / bench (PR #10, `479d52d6`) | Merged placement; long quiet presence. CEC example. |
| Vane Brackett | Lookout + stilt shack R2.10 / R2.10a (PR #7) | Lookout keeper; telescope, radio, almanack. CEC example. |
| Great Gordo | Behind the Sweet Emporium counter, once the shop exists | CEC example. **Shop site is still an open pick** — do not invent a pier for it. After the beach lamprey rescue he is found in the shop. |
| Selkie | Cave nook R2.12a, just inside the mouth (CEC 11-12 layout) | Long reveal chain; Watcher brings blankets. The older "inner chamber" label is outdated. |
| Miss Dorcas Pica | Arcade prize counter R2.05 | Ticket shelf, daily errand, prize chains P2.240 / P2.274–275. CEC example. |
| Librarian Rowena | Pier Library R1.03 (built under the Market branch) | Deep Mantleby / book chains. |
| Rummage | Whale belly R2.08; "never leaves the whale" | Key, detector, ship-fund, Brandy keepsake. |
| Hawthorne Melody | Lighthouse / Lighthouse Beach R2.09 | Tour, key hand-off, Act 3 lamp. |
| Vespera Thoms and Brandy | Grey Harbour Tavern R2.06 | Owner / bar; locket, ejection, records. |
| Cookie (Bartholomew Grout) | Tavern kitchen R2.06k | Grill, Humanfish hash, birdseed **trade** (the crows themselves stay at Plaza / Lookout). |
| Mrs. Hepzibah Crumb | The Carrion Crow, R2.14s | Store counter; kinship roost next door. |
| The Eighth Passengers and Absalom Wick | Stagecoach R2.15 / *Tuppenny Tern* hull | Stage is locked final. |
| Salvoltar (the machine) and Mordecai Crowley | Arcade R2.05 | Machine and addict; mask payoff P2.274. |
| Bureau-Crabs and Thomasina Pâris | Bureau of Sand + beach lunch table | Act 1 permit / widower chain. |
| Specimen 23 | Under the beach booth | Q&A frog; site-specific. |
| Sirena | The buoy off the Main pier end | Singer; not Selkie. |
| Alistair Brackett | Market lantern booth (night Lantern Market too) | Key trade with Vane; booth is his work home. |
| Hiram Skiff and Morwenna Tide | Tavern hearth as regulars; Pier 5 only once hired | Home is the Tavern; the slip is a job, not a move of their chain. |
| Crowther | Tavern regular | Dream / helmet beats at the Tavern. |
| Terrific Lynn | Tavern | Hint stories. |
| Sea Scorpions fisherman | `q_small_ship` by the Middle pier | CEC-locked boat and popcorn throw. |
| Gideon Slake and Clementine Pike | Pier 2, once it exists | Written as that pier's work crew; their gossip is the reason to go there. |
| Professor Pages | **Lief stand on the Market** is his anchored desk (PR #8) | He also interviews around town (see Roamers). The stand itself does not move. |

---

## 7. ROAMERS — proposed routes

Canon-locked spots are marked **fixed**. Other stops are PROPOSED spreads, by Day or time of day, so their beats are not all on Pier 3 or the Beach.

| Character | Route (beat → place) |
|---|---|
| **The Marvelous Finkman** | **Fixed start:** beach placement already on main, then `W_FINKMAN_n` already says any pier. **P2.34** laughter trade can still close at Alistair's Market booth (Alistair is anchored). **P2.43** spectacles → Pier 2 work Day (§5). **P2.122–124** beam → rotate Piers 1, 2 and 4 on later Days. **P2.278** kazoo returns to him wherever he is that Day. |
| **Ingrid** | **Fixed:** Plaza cart (PR #9). **CANON wander:** under and along the piers and inside businesses, placing flowers. Use Piers 1, 2, 4 and 5, the Library steps, Tavern and Arcade doors, and the Alley. Hidden garden stays PROPOSED and off the beaten Alley path. |
| **Valiant Sven** | **Fixed:** saucer seen through the Lookout coin telescope; first dawn appearance on the beach (canon "came the dawn after a silver night"; Brautigan's beach post is a placement proposal, not used as a hard coord here). **P2.193** first shell sale can stay on that beach Day; later shell Days may meet him on Pier 4 or the new boardwalk. **P2.207** Silversliver talk: same beach post, or walking the boardwalk in sight of the Lookout. Then he wanders (already in the v33 write-up). |
| **Magdalene Corvus** | **Fixed arrival:** Tavern (P2.53, CS.13). Then: Giles at the Pier 3 picnic table (P2.54, **fixed** to Giles); Atlanteans at the Market (P2.55); séance at Salvoltar in the Arcade (P2.56); tourists on Pier 4 / beach (P2.57); Times / lawn-chair sleeper (P2.221–P2.223). She leaves before the finale (P2.61 by raven). |
| **Professor Pages** | **Fixed desk:** Lief stand (Market). Questionnaire P2.64 already lists Beach, Pier 3, Market, Tavern — add a Pier 1 ferry-Day interview and a Pier 2 loader interview. Ejection and the spittoon paper stay in the Tavern (P2.65–P2.66, CS.15). |
| **Mr. Nimbus** | **Fixed:** P2.201 with Tobias on the Pier 3 bench; P2.204 walks off the **end of Pier 3** into the fog. **P2.202–203** already say "wherever he walks (piers, Plaza)" — walk him along Piers 1, 2 and 4 between those bookends so the middle facts are not all on Pier 3. |
| **Coffee-Headed Man ("Mister")** | **P2.194** Pier 1 booth / Rookbys (**keep** on Pier 1). **P2.268** Plaza flask (**keep** Plaza). He can be seen walking the boardwalk between those Days. |
| **MEAT Clown** | **Fixed start:** Market Day walk on Pier 3 (P2.31). He may continue onto the boardwalk and Pier 4 on that same Day. **P2.276** squid-for-nuggets still happens on that Market Day walk, not on a new home pier. |
| **Atlanteans** | Stay a Market booth-to-booth search (P2.39, P2.55, P2.73). A rumour of them on Pier 2 (loaders) is enough; do not move the hunt off the Market. |
| **PSY-CORP scientists** | Already escalate Beach → Pier 3 → Pier 1 (`W_SCI_n`). Once Piers 2 and 4 exist, later search Days can use those decks. Giles's picnic crunch (P2.02–P2.03, CS?) stays on Pier 3. |
| **Tourists / Polaroid people** | Baseline beach and Plaza; wave days on Pier 4 (leisure) and the ferry arrival on Pier 1 (P2.131). P2.44 / P2.45 / P2.121 as in §5. |
| **The Stork mailman** | **Lands** on Pier 4 or Pier 1 (non-crowded, CEC). Then hops / flies Beach, Pier 5, Plaza, and the other piers; sea birds and creatures meet the satchel. Following him to a hidden place stays PROPOSED. No stork mesh yet (pigeon stands in). |
| **Pinch** | Log-only (CEC). Distinct from the Sea Scorpions and from the written Pier 4 unicyclist (P2.129). When sculpted, a second night pier (or a later night on Pier 4) keeps them from stacking. |
| **Jackpot / slot fisherman** | Beach slot is the missing Tavern machine (**fixed**). CEC: later seen around town as an interactive NPC — boardwalk and Pier 5 / Pier 2 work decks, not the Lookout or Library. |
| **Hooded Echoes** | Beach-booth nights and the dig (P2.11–P2.13) are **fixed**. Market crate / Liquid Lief (P2.77–P2.78) **fixed**. Plaza night walk already written. Deeper cave meeting chamber is IDEA. They may be seen on Carrion Row (P2.257–P2.264) without changing those rows. |
| **Proximity-wake extras** | PROPOSED, log only. When started, wake them on the extended boardwalk and thin piers, not on Tobias's bench or the Lookout apron. One may wear Eighth Channel merch (existing seed). |

---

## 8. Compact build list for Brautigan and Arthur

All of these are already in a shortlist or already in the assets repo. **No import or put-in without CEC's yes.** Layer only. Token-cost notes stay with the shortlist files.

### Shared (every new pier approach)

- Newspaper boxes (already canon at each pier approach; mesh on main).  
- Dock lantern posts, mooring bollards, lifebuoy on a post, cargo crates — `harbour-finish/polyfork-placeholders/SHORTLIST.md`; some already in `polyfork-harbour/polyfork/` and `game/assets/props/dressing/` (`ph_wooden_lantern_01.glb`, `q_barrel.glb`, `q_anchor.glb`, `dock-lantern-post-5e58a4.glb`, `barrel-8d63c4.glb`).  
- `Harbour Jetty Run` only as dressing language if the existing boardwalk pieces are not enough (`BRAUTIGAN_PICKS_20261112.md` — compare first; may be inspiration only).

### Pier 1 — arrival and messages

- A **dial-out booth** (reuse `game/game/layout/pier_booth.gd` patterns) **if** CEC wants a second booth; otherwise keep the built Main booth and treat Pier 1 as ferry + Moon line + Halt only until that pick.  
- Ferry-stage planks and a look-only tender (sailboat already at `polyfork-harbour/polyfork/sailboat-3ee283.glb`; do not aim it at the Sealab).  
- Bench for the Coffee-Headed Man / Rookbys.  
- Halt: keep hooks in `halt_depot.gd`; do not move the hatch until CEC picks Pier 1 vs PierMain.  
- Steam racer is wave-gated; a rope-off slot is enough at first.  
- Platform barrow, rope ladder (`SHORTLIST_20261112.md`).

### Pier 2 — work

- Crate and sack stacks, dock cargo crane, goods shed or dock warehouse as a **layer** beside work, not a rebuild of Warehouse No. 3 (`SHORTLIST.md`, `BRAUTIGAN_PICKS_20261112.md`).  
- Net piles / drying racks (`BRAUTIGAN_PICKS_20261112.md`).  
- Background loaders / fishermen (Polyfork characters as extras only).  
- A hidden silver bucket spot for the Humanfish (P2.140) behind crates.  
- Room for a tour sloop off the side, well short of the Sealab.

### Pier 4 — leisure / night

- Promenade shelter and promenade benches (`SHORTLIST.md`).  
- Beach hut as a small changing-hut layer if the boardwalk has reached the sand.  
- Copper Ferris + ticket booth / stalls: already coded in `carnival_pier.gd`, but **coded on Middle pier** — move or copy only after the CEC pick in §2.  
- Night lantern line for the unicyclist (P2.129).  
- Look-only rowboat at the side (`Wooden Rowboat` or `Rowing Dinghy`, `SHORTLIST_20261112.md`) if Pier 5 does not take it.  
- Optional Stork landing perch (pigeon stand-in; `Leather Belt Satchel` for mail dressing).  
- Barrel-organ cart for the minstrels, muted palette.

### Pier 5 — craft and departure

- Shipwright boat shed / boat shed / open woodshed as a layer, not a rebuild of the baked boathouse (`SHORTLIST.md`, `BRAUTIGAN_PICKS_20261112.md`).  
- Wooden rowboat or dinghy, already in the Nov 12 shortlist; Kenney rowboats already at `game/assets/props/dressing/k_boat-row-small.glb` and `k_boat-row-large.glb`.  
- Barnacled-beam Groten hotspot (P2.15) and a clear canoe / row launch toward Lighthouse Beach, **not** toward the Sealab or the lighthouse peninsula.  
- Kelp / pile dressing for P2.141.  
- If this numbered pier slides down-beach, leave the existing zone-16 boathouse readable as itself.

### Do not put on the new piers

- Eighth Channel stage (locked).  
- Lookout shed, coin telescope, Vane, crow-feeding apron (Lookout stays).  
- Plaza fountain crow-teaching (first spot stays).  
- Lief stand, Tobias pail, Watcher, Library.  
- Gordo's shop, until CEC picks its site.  
- Frozen Man cube, until CEC asks.  
- Splay-leg lookout tower on a pier or on the Lookout platform (inspiration or a distant ridge silhouette only, and that still needs a yes).

---

*PROPOSED 2026-11-12, early morning PT. For Brautigan, Arthur and Inspira. Waits on CEC's own yes before any build or PUZZLES edit.*
