# Inspira — Act 2 puzzles, characters and dialogue, connected — PROPOSED, 2026-12-01

**Status: PROPOSED, paper only.** Source of the ask: CEC t340u (1 Dec 2026, his own words): *"Let's now go through Act 2 puzzles and characters and dialogue."* This file does for Act 2 what `inspira_act1_opening_connections_PROPOSED_20261201.md` did for Act 1: it connects what the sources already have, from the moment the harbour pass opens town. Nothing here is CEC-approved except **Q1, Q3 and Q4** (§8 / §10; 1 Dec 2026, 6:59 PM PT) and **Q2** (§8 / §12; CEC t342u, 2 Dec 2026, 12:01 AM PT, "Yes!" to the §11 limited set-point switch). Q2 had been skipped at 6:59 PM PT; t341u (7:00 PM PT) was a conditional yes; t342u closes it as **set-point switching at P2.98 and P2.99 only**, paper plan, not built (see §12). No `PUZZLES.md`, repo, game, lock-file, TRIM, BAL or Act 1 note edit. No new characters, rooms, or puzzle ids are made up here. Every other "connection" is a proposal until CEC says yes in his own words. No new dialogue is written. Missing lines are listed as `[PROPOSED PLACEHOLDER]` slots only.

**Does not change:** CORE **8 / 39 / 18** (t414u; 65 CORE), the Pier 4 Ferris, or the saucer lock (t420u, amended t424u, gate design liked t429u). Valiant / P2.207 stay parked but still count in the 39. Revenant plays Acts 1–2, Watcher plays Act 3; **no free swapping**. t342u allows a **limited set-point switch at P2.98 and P2.99 only** (paper, not built). Act 3 stays Watcher-only. P2.69 / P2.70 stay parked. Act 1 closures (t333u, t335u) stand: Finkman and Old Tobias first appear in Act 2.

**Short names for sources:** TRIM = `inspira_puzzle_trim_PROPOSED_20261119.md` · BAL = `inspira_act_balance_PROPOSED_20261119.md` · LOCK = `saucer_visibility_LOCKED_20261201.md` · A1 = `inspira_act1_opening_connections_PROPOSED_20261201.md` (all in `watcher-grey-harbour/savepoints/`) · LED = `watcher-grey-harbour/lore/IDEA_LEDGER.md` · PZ = assets repo `game/PUZZLES.md` · STR = `game/STRUCTURE.md` · DL = `game/DIALOGUE_LORE.md` · WJ = `game/dialogue/watcher.json` · GAME = `game/dialogue/salvoltar_fortunes.json`, `game/game/npc/{npc_lines,helpline_lines,soft_hints}.json`, `game/game/journal/journal_entries.json`.

**What I read the repo from:** the assets working tree is on branch `polyfork-merge-test` (`ed0cd67`). PZ / STR / DL / `game/dialogue/` there are byte-identical to `origin/main` `95889cd`. The working-tree `npc_lines.json` and `journal_entries.json` are **missing** entries that `origin/main` has (Finkman's lines; `ferris_saucer_spot`, `crate_*`, `messenger_photo_*`). For those two files I read `origin/main` `95889cd` with `git show` (read only). No checkout, no state-changing git.

---

## 1. Entry — A2.0, into town

**Gate:** P1.06 gives `I.harbour_pass`, and `T_DAY1_DUSK` fires ("Act 1 end → Act 2 opens; map fast travel", PZ §1.3). PZ §3.2's chart starts Act 2 at "harbour_pass, Day 2". So the first Act 2 *play* is the night of Day 1 (dusk), and the first full Act 2 Day comes after the first Anchor at night (`T_DAY_n`, PZ §1.3).

**What opens, in order (STR §2, PZ §1.3):**

| Stage | Opened by | New areas | Who/what is waiting there | Source |
|---|---|---|---|---|
| **A2.0 Into town** | P1.06 pass, `T_DAY1_DUSK` | Old Quay / Plaza R2.04, Market along Pier 3 R2.03, Grey Harbour Arcade R2.05, Grey Harbour Tavern R2.06 | Revisits: Pier 3 (the scientist, Thread A), the Bureau lunch table (the widower) | STR §2 |
| (same moment) | P1.06 | Gordo's west-yard Emporium door unlocks (Act 2 optional shop meet) | Great Gordo behind the counter; lab back room locked | BAL §2.4 (LOCKED t410u); A1 §4 |
| (night of Day 1) | `T_NIGHT_n`: Anchor at the Tavern hearth or the pier end after dusk | Night beach booth (Thread C, Scene A) | Midnight Caller | PZ §1.3, STR A2.4 |
| **A2.1 Outer piers** | first Act 2 Day (`W_CRATE`) | Pier 1 R2.01 (dial-out booth), Pier 2 R2.13, Pier 4 R2.13b | Crate on the beach (P2.16); Finkman roams (`W_FINKMAN_n`); tourists | STR §2; PZ §1.3 |
| second Act 2 Day | `W_SEAHORSE` | Seahorse statue on the beach (P2.19) | — | PZ §1.3 |
| first Market Day | `W_SALVOLTAR_ARRIVES` (P2.132, folded into P2.07 by TRIM) | Salvoltar wheeled into the Arcade; on Day one his crated coin slot already takes 2 Groten, so nothing waits | — | PZ P2.132 |
| `W_SCI_2` | crate opened, Days pass | Scientists search; frog rain the next morning (`W_FROG_RAIN`) | — | PZ §1.3 |
| **A2.2 The cliff** | Plume's wrong number (`J.wrong_number_lookout`) + `I.lookout_key` (Alistair) — **the key route** (CEC 6:59 PM PT, Q1). P2.34 is not the way in. | Cliff stairs and Lookout R2.10; Alistair hands the lantern here inside P2.42; then Vane's shack R2.10a (A2.2c), Pages' stand (A2.2b) | Vane; Alistair for the lantern | STR §2; GAME journal / helpline; CEC Q1 |
| **A2.3 The cave** | P2.37 | R2.11 bushes, R2.12 hallway (R2.12a Selkie's room, R2.12b Echo hideout) | Selkie | STR §2 |
| **A2.6 Beyond the harbour** | P2.20 (keys A + B + C) | Pier 5 slipway R2.02 → canoe R2.07 → whale R2.08 → Lighthouse Beach R2.09 | Rummage; Hawthorne | STR §2 |
| **A2.7 The light** | P2.26 | Lighthouse interior (tour) → **Act 3** | — | STR §2 |

STR's rule: each stage opens 1–4 areas, never the whole map.

---

## 2. Inventory — what Act 2 actually has

### Act 2 CORE (39, t414u)

The 39 are TRIM §2's Act 2 table (40 rows) minus P2.137, which BAL §4 moves to Act 3 (t414u yes). P2.207 is parked (t420u) and still counted. Folded rows (TRIM "MERGE/CUT → parent") are listed in the parent row; they are steps, not extra CORE.

| # | Id | What the player does | Room | Verbs | Gate in → gate out | Source |
|---|---|---|---|---|---|---|
| 1 | P2.01 | Hear the widower (his wife Juniper walked out on the pier) | R1.01 lunch table | Mouth | Act 2 start → topic "Juniper" | PZ Thread A; TRIM |
| 2 | P2.02 | Watch the PSY-CORP scientist crunch a crab; nearly forget it | R1.02 picnic table | Eye | — → `F_ANKLET_SEEN`, slang *landlubber* | PZ Thread A |
| 3 | P2.03 | Slip a Jelly Joy on his tray, he dozes, take the anklet and badge | R1.02 | Hand | `F_ANKLET_SEEN` + P2.01 + `I.jelly_joy` → `I.shell_anklet`, `I.psycorp_badge` | PZ Thread A |
| 4 | P2.04 | Give the widower closure (Form 12) | R1.04 Bureau | Hand (give) | `I.shell_anklet` → **KEY A** `I.canoe_permit` | PZ Thread A |
| 5 | P2.06 | Play the right record on the Victrola for a tip | R2.06 | Hand, Eye (hum hint) | — → 1 Groten/Day; slang *splice the main brace* | PZ Thread B |
| 6 | P2.07 | Get a fortune from Salvoltar (folds P2.05 bookmark change, P2.51 tokens, P2.132 arrival) | R2.05 | Hand (coins) | 2 Groten or 8 tokens → `I.fortune_ticket` | PZ Thread B; TRIM |
| 7 | P2.09 | Hire the two fishermen (folds P2.08 bait, 1 Groten at the MEAT Clown counter; P2.15 Groten sources kept as a world system) | R2.06 | Hand (give), Mouth | `I.fortune_ticket` + `I.meat_nuggets` → **KEY B** `F_FISHERMEN_HIRED` | PZ Thread B; TRIM |
| 8 | P2.10 | Ask the Watcher for the lenses at night; count the lamp | R1.02 | Mouth → Eye (lens) | `F_LENSES` + night → `I.lamp_number` (GAME journal: "43", code PROPOSAL) | PZ Thread C; GAME |
| 9 | P2.11 | Scene A: the Caller shaking in the beach booth; slip a Jelly Joy under the door | R1.01 booth | Eye, Mouth, Hand | `T_NIGHT` → topic *"The light stopped answering. We dig for the line."* | PZ Thread C |
| 10 | P2.12 | Join the Echoes' late dig (slang match with the lead digger) | R1.01 | Anchor, Mouth (Interrogation) | `T_DEEP_NIGHT` → wire found cut; invitation | PZ Thread C |
| 11 | P2.13 | Scene B: the ring of hoods around the booth | R1.01 | Eye (overhear) | P2.12 + next `T_NIGHT` → beach line dead; Pier 1 still reaches the light; CS.04 | PZ Thread C |
| 12 | P2.14 | Ring the lighthouse from Pier 1 with the lamp number | R2.01 booth | Hand (dial) | `I.lamp_number` + P2.13 → **KEY C** `W_FOG_LIFT` next dawn | PZ Thread C |
| 13 | P2.16 | Open the washed-up PSY-CORP crate with the window number | R1.01 | Hand (code) | `W_CRATE` + `J.crate_code` (P1.07) → `I.neon_jar` ×3; `W_SCI_n`; CS.03 | PZ Washed ashore |
| 14 | P2.17 | New lens views (Sea Lab, inside the blimp, pirate ship) | R1.02 | Mouth → Eye | `F_LENSES`; ship tie-in needs P2.21 → `J.rummage_ship` | PZ Washed ashore |
| 15 | P2.19 | Clean the seahorse plaque with a neon jar | R1.01 | Eye, Hand | `W_SEAHORSE` + `I.neon_jar` → `I.inscription` (text TBD) | PZ Washed ashore |
| 16 | P2.20 | Launch the canoe at dawn (folds P2.135) | R2.02 → R2.07 | Anchor | KEYS A + B + C → `W_WHALE`, `I.polaroid_whale` | PZ Convergence |
| 17 | P2.21 | Walk into the whale; meet Rummage | R2.08 | Mouth | `W_WHALE` → his rules; CS.05; offers P2.27 | PZ Convergence |
| 18 | P2.22 | Barter one unique object for the key | R2.08 | Hand (give) | `I.neon_jar` / `I.polaroid_whale` / P2.27 bounty → `F_RUMMAGE_TRADE`, `I.lighthouse_key` | PZ Convergence |
| 19 | P2.23 | Ask him one *specific* question (item-gated choices) | R2.08 | Mouth | `F_RUMMAGE_TRADE` + journal entries → Act 3 clues (content open) | PZ Convergence |
| 20 | P2.25 | Read Hawthorne's note on the locked door (folds P2.24 travel choice + digit clues) | R2.09 | Eye | reach R2.09 → `F_NOTE_READ` + the number | PZ Convergence; TRIM |
| 21 | P2.18 | Phone Hawthorne from Pier 1 | R2.01 | Hand (dial) | `I.lighthouse_key` + `F_NOTE_READ` + number → meet at the light | PZ Convergence |
| 22 | P2.71 | The Watcher rows the key over; the Revenant drifts ahead | R2.02 → R2.09 | Mouth (ask) | **`F_SELKIE_KNOWN`** (CEC Q3) + P2.18 (tie-off with `I.knot_book`) → Watcher at R2.09. Stays the **Watcher-NPC row** (TRIM; t342u does not put a switch here). PZ still lists `F_DUAL` | PZ; TRIM; CEC Q3, t342u |
| 23 | P2.26 | The Watcher hands Hawthorne the key; the tour | R2.09 → lighthouse | Mouth (ask) | P2.18 + P2.71 → `Globals.set_act(3)`, CS.11 | PZ Convergence |
| 24 | P2.35 | Unchain the cliff stairs | R2.10 stair foot | Hand (key) | `I.lookout_key` from the **Plume errand** (`J.wrong_number_lookout` + Alistair's key) → the Lookout. P2.34 is not this route (CEC Q1) | PZ Thread D; GAME; CEC Q1 |
| 25 | P2.42 | Get the lantern to Vane; he lights the brothers' signal | R2.10 Lookout (Alistair hands the lantern **here**) | Hand (give / tip/nudge, Revenant rule) | Alistair gives `I.brother_lantern` at the Lookout (CEC Q1) → Vane hangs and lights it; `J.keeper_tale`, telescope permission; CS.06 | PZ Thread D; CEC Q1 |
| 26 | P2.36 | From the telescope at dusk, watch the Watcher carry blankets | R2.10 | Anchor (Lookout bench), Eye | P2.42 + dusk → `J.watcher_supplies` | PZ Thread D |
| 27 | P2.94 | Vane's coin telescope (folds P2.93 opening; first look per view free) | R2.10 | Mouth, Eye | P2.93 (`lookout_unlocked` + `vane_seen_watching`) → `telescope_saw_selkie_cave`, `telescope_saw_pages_stand`; first look = the one saucer sky crossing (LOCK 1) | PZ; DL §1.21; TRIM |
| 28 | P2.37 | Which bush? | R2.11 | Eye | (`J.blanket_buyer` + `J.watcher_supplies`) **or** `telescope_saw_selkie_cave`; chart also `J.keeper_tale` → `cave_path_open` | PZ chart + l.1371; TRIM (chart-only row) |
| 29 | P2.38 | The torch-lit hallway | R2.12 | Eye; Watcher's lamp for the inner dark | P2.37 → `I.white_lace`, III marks; opens `W_ATLANTEANS`; `F_RAVENS` (P2.58, optional) | PZ chart, §1.6, §4; TRIM |
| 30 | P2.39 | Three men from the sea, booth to booth | R2.03 Market (CS.08; TRIM: "chart names no room") | Eye (overhear) | P2.38 + `W_ATLANTEANS` → `J.siren_buoy` (false lead to P2.41) | PZ chart; STR CS.08; DL §2 #9 |
| 31 | P2.40 | The Swim-away Bride | R2.12a | Mouth | P2.38 (or `J.not_sirena` via P2.41) → `F_SELKIE_KNOWN`; CS.09 | PZ chart; DL §1.8 |
| 32 | P2.97 | Selkie's living room (props seed clues) | R2.12a | Eye, Mouth | `telescope_saw_selkie_cave` + P2.38 → `selkie_room_seen`, `J.selkie_room`; DL gives `selkie_wall_worry` | PZ; DL §1.22 |
| 33 | P2.98 | The Watcher visits Selkie; she asks about the scraping | R2.12a | **Set-point switch** (t342u, paper, not built), then Mouth | `selkie_room_seen` + the set-point switch (not free `F_DUAL`) → `selkie_wall_worry`. Switch back after the visit | PZ; CEC t342u |
| 34 | P2.77 | Free Liquid Lief samples (folds P2.78 counting Echo) | R2.03 deck | Mouth; Anchor by the Echo | `W_SCI_2` + `telescope_saw_pages_stand` → `I.liquid_lief`; CS.19; fragments → `observe_pier_long_enough` | PZ; DL §1.18 |
| 35 | P2.79 | The Echoes' hideout path ("a route, not a riddle") | R2.12 → second torch | Eye | `observe_pier_long_enough` + (P2.38 or `F_SELKIE_KNOWN` or `telescope_saw_selkie_cave`) → `hooded_echo_hideout_path`, `J.echo_payroll` | PZ |
| 36 | P2.99 | The Echoes' dark hideout (folds P2.100, P2.101, P2.149) | R2.12 → R2.12b | **Set-point switch** (t342u, paper, not built); play as the Watcher in the hideout | `hooded_echo_hideout_path` + `selkie_wall_worry` + the set-point switch (not free `F_DUAL`) → `I.echo_robe`. The Revenant still feels *"a cold that isn't mine"* and turns back; switch back after | PZ; TRIM; CEC t342u |
| 37 | P2.197 | Seeds for tokens (Cookie); feed the crows on 3 Days | R2.04 Plaza / R2.06 | Hand | 4 `I.gha_token` → `crows_taught`, 1 Groten/Day, `F_EBENEZER` | PZ; LED t260u |
| 38 | P2.228 | Corvid kinship (system, 0–5) | town | Hand (kind/mean acts) | `crows_taught` → `corvid_kin` | PZ; TRIM ("do not cut") |
| 39 | P2.207 | Valiant and the silver ones — **parked (t420u)**, counted | R1.01 (Silversliver night) | — | not built | TRIM; LOCK 3 |

**Not in the 39:** P2.137 Ferris ride (Act 3 CORE, BAL §2.1). P2.41 stays a chart-only misdirect (TRIM Q9).

### Act 2 optional (OPTIONAL-LORE in TRIM §3; one line each)

- **Town:** P2.30 MEAT Clown Convention · P2.32 Bureau-Crabs' 83rd party · P2.34 laughter trade (optional Finkman flavour; **no longer the Lookout / lantern route**, CEC Q1) · P2.43 Finkman's spectacles · P2.44 ghost Polaroid · P2.47 Rowena's ink (Mantleby) · P2.48 frog rain (Arcade overhear; P2.49 folds in) · P2.50 Specimen 23 · P2.53 Magdalene Corvus · P2.58 the ravens · P2.65 Pages thrown out · P2.75 Brandy's token · P2.76 Mortimer Gorm's "proud one" · P2.82 late chain (P2.208 Tobias's book folds in) · P2.90 someone watching back (**gates P2.94, §4 break 4**).
- **Lookout / shack / cave side:** P2.102 dead tree · P2.103 Vane's shack · P2.109 forged transfer · P2.114 wrong beach · P2.115 tips box · P2.163 Vane's radio · P2.186 Wren–Vane · ice cube look in R2.12b (LOCKED t407u, optional).
- **Piers / night / economy:** P2.120 minstrels · P2.129 the lobster on Pier 4 · P2.130 Lantern Market · P2.131 the ferry · P2.139 pirate tours · P2.140 the Humanfish (P2.153 Old Tobias's supper folds in) · P2.151 Tavern safe · P2.152 bubblegum jar · P2.159 Sasquatch Surfers · P2.191 the Moon line (t409u) · P2.194 Coffee-Headed Man · P2.195 Ravenhill · P2.198 Ingrid's frights · P2.201 Tobias and Nimbus · P2.212 Thorne's ledger · P2.218 the waltz · P2.222 the Revenant taps back · P2.224 the Halt · P2.236 the drying squid · P2.240 Dorcas · P2.248 Kraken Claw · P2.252 Old Crowther · P2.262 Abel Kaye · P2.264 Widow clue · P2.273 A Hundred Eyes · P2.274 Mordecai's mask · P2.72 / P2.27 (whale side, after P2.21).
- **No id:** Gordo's west-yard shop meet (BAL §2.4, optional); Marlowe's book and the Pier 4 sundial (BAL §2.7, optional).

---

## 3. The connected spine (PROPOSED reading of PZ §3.2)

### What is open on the first night and Day (easier first)

| First choice | Where | Why it's an easy on-ramp | Verb | Leads to |
|---|---|---|---|---|
| **A. Back to the lunch table** | R1.01 | familiar ground from Act 1; one talk | Mouth | P2.01 → Thread A |
| **B. Watch the scientist's lunch** | R1.02 | one Eye, deliberately mild (PZ: "the player should nearly forget it") | Eye | P2.02 → waits for P2.01 |
| **C. Open the crate** | R1.01 | the Act 1 window number fits the lock (`J.crate_code`) | Hand | P2.16 → jars (P2.19, P2.22) |
| **D. Walk into the Tavern / Arcade** | R2.06 / R2.05 | Victrola tip, Salvoltar's queue, Lynn's daily story | Eye, Hand | Thread B (Groten) |
| **E. Stay out after dusk** | R1.01 booth | Anchor at the hearth → night; whispers | Anchor, Eye | Thread C |
| **F. Ask the Watcher for new views** | R1.02 | the lens menu advertises the Sea Lab, the blimp, the ship, and (P2.90) the Lookout | Mouth | P2.17, P2.10 at night, P2.90 → Lookout |

### The threads (several in parallel, PZ design rule 3)

1. **Thread A, "The Missing Wife" (easiest, daytime, Act 1 ground):** P2.01 → P2.02 → P2.03 → P2.04 → **KEY A**. The only new idea is combining two clues the player half-forgot (PZ: H2 on P2.03 fires only after P2.01).
2. **Thread B, "Fortunes and Groten" (town interiors, mild economy):** Groten from the Victrola (P2.06), the tide line (P2.15), and the one-off bookmark coin (P1.05 → cashier, folded into P2.07) → P2.07 fortune (2) + bait (1) → P2.09 → **KEY B**. Three Groten total; daily sources mean overspending never dead-ends (PZ Thread B note).
3. **Thread C, "The Midnight Caller" (night, Anchor timing, harder):** P2.10 (lamp number, any night) ∥ P2.11 → P2.12 → P2.13 (three nights) → P2.14 → **KEY C** at the next dawn.
4. **Washed ashore (Days 1–2):** P2.16 crate → P2.19 seahorse. The jars are what Rummage wants (P2.22) and the inscription is one of the specific questions (P2.23).
5. **Thread D, "The Cliff and the Cave" (Lookout → cave → Selkie):** Lookout entry (P2.35, key from the **Plume errand**, CEC Q1) → P2.42 (Alistair gives the lantern at the Lookout; Vane lights it) → P2.36 dusk errand ∥ P2.94 telescope → P2.37 bush → P2.38 hallway → P2.39 Atlanteans at the Market ∥ P2.40 Selkie (`F_SELKIE_KNOWN`) → P2.97 her room → P2.98 the Watcher's visit (**set-point switch**, t342u, paper, not built). PZ still labels Thread D "optional for the Act 2 canoe (not a key thread)", but **CEC Q3** now requires `F_SELKIE_KNOWN` before P2.71, so the path through P2.40 is on the way to the hand-off. The Echo path (P2.77, P2.79, P2.99) and the crows stay ungated.
6. **The Echo / Liquid Lief path (gothic spine):** P2.94's Pages-stand view → P2.77 free samples → counting Echo fragments → P2.79 hideout path → P2.99 dark hideout (also needs P2.98's `selkie_wall_worry`; **set-point switch** at P2.98 and P2.99, t342u, paper, not built). This is where Thread D and the Echoes meet. P2.98 and P2.99 stay **ungated for the hand-off** (Q3 only needs `F_SELKIE_KNOWN` from P2.40).
7. **Crows (system, any time after town opens):** P2.197 (Cookie's seed for tokens; feed on 3 Days) → P2.228 kinship. A daily Groten source that also backs up Thread B.

### Convergence and how Act 2 ends

KEYS A + B + C → **P2.20** canoe at dawn (whale surfaces) → **P2.21** Rummage → **P2.22** key (jar best; Polaroid or bounty as fallbacks) → **P2.23** the specific question → Lighthouse Beach, **P2.25** the note → back to the Pier 1 booth, **P2.18** → **P2.71** the Watcher rows the key over (**only once `F_SELKIE_KNOWN` is set**, CEC Q3, so Thread D through P2.40 must already be done) → **P2.26** Hawthorne's tour → `Globals.set_act(3)`, CS.11 → **Act 3, the Watcher's night** (P3.01: Hawthorne lights the lamp). Carry-overs into Act 3 already in sources: one neon jar as lamp/evidence (P2.16), the photos (P2.44 / P2.45), Selkie known (Ending 2), Rowena's ink (Ending 4), the brothers' lantern (Ending 5), and the Ferris ride and Sea Scorpions throw now living in Act 3 (BAL §3).

**Difficulty curve against CEC's Act 1 ask (easier first):** single-idea openers (P2.01, P2.02, P2.16, P2.06) → first two-ingredient puzzles (P2.03, P2.09) → timed night chain (Thread C) → Lookout and the cave through P2.40 (now required before the Watcher will row, CEC Q3) → the specific-question test (P2.23) and the hand-off. The Echo-path decode (P2.79) and the crows stay off the required path. That still matches "several options at the start, harder later."

**Why it isn't a corridor:** Threads A, B, C and D interleave; the beach refreshes every Day (Jelly Joy, bottles, Finkman, tourists, scientists); the Groten sources are daily; the journal says where Finkman is (PZ `W_FINKMAN_n`).

---

## 4. Order-breaks, soft-locks, dead ends and risks found

1. **The 14-row skip is reduced (CEC Q3, 6:59 PM PT).** P2.71 now requires `F_SELKIE_KNOWN` (from P2.40). So these CORE rows **now gate the hand-off** (in addition to KEYS A/B/C and the canoe / Rummage / Hawthorne chain): **P2.35** (Plume key, Q1), **P2.42** (Alistair's lantern at the Lookout, Q1), then a way into the bushes — **P2.36** (dusk errand) and/or **P2.94** (telescope) — then **P2.37 → P2.38 → P2.40**. Echo path and crows stay ungated, as he said. **Still skippable** of the original 14: P2.39 (Atlanteans), P2.77, P2.79, P2.97, P2.98, P2.99, P2.197 (P2.228 is a system). One of P2.36 / P2.94 can be skipped if the other opens P2.37. Residual risk: if P2.37 is read as also needing `J.blanket_buyer` from the folded P2.33 / optional P2.34, that optional row could still block a now-required path; PZ l.1371 also allows `telescope_saw_selkie_cave` as an alternate, and P2.36 + P2.42 should be enough if `J.blanket_buyer` is not strictly required. P2.94 still has the optional P2.90 flag (§4 break 4), so the dusk-errand route is the safer required one.
2. **Parked dual play / the P2.98–P2.99 soft-lock — closed by CEC t342u (2 Dec 2026, 12:01 AM PT).** His "Yes!" accepts the §11 recommendation: **limited set-point switching at P2.98 and P2.99 only**, no free swap. Those two cave beats are now reached by a set-point switch (paper plan, not built). P2.71 stays the Watcher-NPC row (TRIM + Q3); it does not get a switch. P2.68 / P2.220 stay parked; P2.69 / P2.70 stay parked. `F_DUAL` as a free-swap flag is not used. 8 / 39 / 18 (65 CORE) is unchanged. Act 3 stays Watcher-only at `set_act(3)`. Echo fragments EF1 and EF4 can wait for a Watcher visit; the Revenant can still catch EF2, EF3 and EF6, so `observe_pier_long_enough` stays fine. Two risks and their mitigations are in §12. P2.98 and P2.99 remain **skippable** for the hand-off (see break 1).
3. **The Lookout way in — closed by CEC Q1 (6:59 PM PT).** His words: *"Lookout: keep Plume errand for the key, Alistair gives the lantern at the Lookout."* P2.35 uses the built Plume errand (`J.wrong_number_lookout` at the Pier 1 booth, GAME `helpline_lines.json`, plus Alistair's key). Alistair hands the lantern **inside P2.42**, at the Lookout. P2.34 stays optional Finkman flavour (the bottle, the laugh); it is not the key route and not the lantern source. 39 unchanged. The GAME journal still has Vane laughing when Plume's message arrives (`lookout_open`, PLACEHOLDER); that laugh can stay flavour and does not have to move to Alistair.
4. **P2.94 waits on an optional row.** P2.93 (folded into P2.94) needs `lookout_unlocked` **and** `vane_seen_watching`, which only P2.90 (OPTIONAL) gives. The fold must carry that flag or drop it, or P2.94 is locked behind an optional binocular look. (P2.90 needs `F_LENSES`, which t335u now guarantees.)
5. **Ferris timing in PZ still says Act 2.** `W_FERRIS` fires "after `W_TOURIST_WAVE_3`" (PZ §1.3, v28b) and H29 "Copper Wheel Rises on Pier 4" (DL §1A), while BAL §2.1 and the live code (`Globals.act >= 3`, t218u) keep the wheel for Act 3. Optional Act 2 rows that hang off the wheel: P2.144 (Nell's motor, folded), P2.147 Vortex 3 (`ferris_top_view` **or** P2.26), P2.102's dotted "dig pattern". Those need their non-Ferris route or wait for Act 3. Two-wheels matters here (§7).
6. **Frog rain may never clear.** `W_FROG_RAIN` "lasts until P2.49 is done", and `W_CORVUS` waits on P2.49 (PZ §1.3). TRIM folds P2.49 into P2.48 ("one Arcade overhear is enough"). The clear trigger has to move with the fold, or the overlay stays on every exterior. Not a CORE lock, but it changes every outdoor scene.
7. **Pier 5 Groten before the canoe.** P2.15 counts the Pier 5 barnacles as a daily source, but STR opens Pier 5 (R2.02) only at A2.6 via P2.20. Before the canoe the daily sources are the Victrola, the tide line and (after P2.197) the crows, plus the one-off bookmark. Still no dead end (3 Groten needed); PZ's "up to 3 per Day" is just one short.
8. **Two Pier 1 booth rows, one live booth.** P2.14 and P2.18 sit at the Pier 1 booth (R2.01), but TRIM Q10 notes the live dial-out booth is still on Pier 3 (t301u). Room mismatch for two CORE rows; this file does not move either.
9. **`W_ATLANTEANS` has no milestone row.** It is only a chart gate after P2.38 (PZ §3.2) and in R2.03's NPC column, not in PZ §1.3's time table. R2.03's NPC cell also reads "three Atlantean men going booth to booth with a sign: *'Squid-like MEAT Food Available NOW!'*", which looks like the MEAT Clown's sign (P2.31) pasted onto the Atlanteans. Text slip, flagged only.
10. **Items needed from Act 1** (all recoverable):
    - `I.groten_bookmark` (P1.05) → the cashier change. P2.05 is folded into P2.07. It's a one-off Groten, not required, because daily sources exist.
    - `J.crate_code` (P1.07) → P2.16. The blimp repeats, so it can be recovered (A1 §3 break 4).
    - `F_LENSES` (P1.02) → P2.10, P2.17, P2.90. Guaranteed by t335u.
    - `I.jelly_joy` (P1.03, daily) → P2.03, P2.11, P2.34.
    - Slang *hard up* / *scuttlebutt* (P1.04 / P1.05) for Interrogation matches. P2.12's lead digger needs "a slang match", but the word isn't named.
    - EF2 decodes against the empty tide-table shelf (P1.05).
    - The journal (P1.01).
11. **Inventory pressure.** 6 small slots (PZ rule 2). Mid-Act 2 a player can hold jars ×3, anklet, badge, fortune ticket, nuggets, the lamp number, the inscription, tokens, birdseed and Jelly Joy. That's not a lock (Watcher's pockets and journal-only entries help) but worth a paper count before build.
12. **Moon logic: none in CORE.** The riskiest asks, all already hinted twice in PZ:
    - P2.19 (a toxic jar cleans tarnish; H2 *"PSY-CORP's poison would eat anything. Even tarnish."*)
    - P2.12 slang match
    - P2.14 dialling a light
    - P2.79 decode (H1: *"It's a route, not a riddle."*)
    - P2.23, whose answers are still an open question. Without them it risks guess-the-question; the item-gated choices are the safeguard.

    PSY-CORP stays hints and pressure only: `W_SCI_n` never takes the jars, the frog-test line, Harbour Calm. P2.191 the Moon line stays one optional node (t409u).
13. **Small continuity notes (not edited):**
    - P2.06 H2 says the bartender "hums it when **he** wipes the third glass", but the Tavern's bartenders are Vespera and Brandy.
    - STR says Magdalene leaves "the morning after P2.26", yet P2.26 hands straight into Act 3's single night.
    - Giles Weatherwax is the blimp-window scientist in CS.02 and the crab-eater at Pier 3 in DL §1.15 (P2.02).
    - WJ `w_arcade_005`: *"Once, by Balthazar, the purple one. One Groten."* That's a second purple fortune machine name and a 1-Groten price against canon 2 (DL §1.14).

---

## 5. Cast per room (Act 2) — every name has a source

- **R1.01 Beach (revisited):** the widower crab at the lunch table (P2.01; STR §3.1, unnamed); Bureau-Crabs Nipper / Pinchley / Carapace / Hermitage / Scuttle (GAME `npc_lines.json`); tourists (Act 2: 6, plus waves; PZ `W_TOURISTS_n`, DL §1.27); PSY-CORP scientists (`W_SCI_n`); Finkman on tourist Days (`W_FINKMAN_n`; Act 2 is fine, t333u); at night the **Midnight Caller** (a Hooded Echo; LED CANON 2026-10-26, "not a chatty townsfolk") and the **Echo diggers** (lead digger, P2.12); Sasquatch Surfers (P2.159, optional); Specimen 23 under the booth (P2.50, optional); the Watcher reading on the bench (CS.18, P2.86 folded). Valiant: parked (P2.207).
- **R1.02 Pier 3 end:** the Watcher (P2.10, P2.17, P2.90); the scientist at the picnic table (P2.02–P2.03; DL §1.15 Giles); **Tobias, the bench man** with Mr. Nimbus (P2.201, optional; PZ Nimbus "Canon fit").
- **R1.03 Pier Library:** Librarian Rowena and the little crabs (P2.47, P2.82, P2.208; frog-rain records).
- **R1.04 Bureau:** the crabs, receptionist Thomasina Pâris (P2.04; P2.32 optional).
- **R2.03 Market (Pier 3):** 7 merchants incl. the Curio City seller and the blanket/slops seller (P2.33 folded); **Thistle Mallow**, witches' charms (PZ §9, DL §2 #11); **Alistair Brackett**, lantern booth (P2.34, P2.42; DL §1.6); **Finkman** on Market Day (P2.34, P2.43; DL §1.4); MEAT Clown with his sign on Market Day (P2.31 folded); **Professor Pages** and a silent **Hooded Echo** at the Liquid Lief table (P2.77–P2.78; DL §1.18); **three Atlanteans** after `W_ATLANTEANS` (P2.39; CS.08); Ezra Quill, chandler (DL §1.21 note).
- **R2.04 Old Quay / Plaza:** crows at the fountain and Old Hoodie's flock (P2.197, P2.228); **Ingrid**'s flower cart by the Arcade (P2.198, optional); the Times hawker **Pip Doyle** (WJ `w_greet_times_002`; T1); Hooded Echoes passing at night; on the Carrion Row steps **Abel Kaye ("Old Kaye")** with **Old Hoodie** (P2.262, optional; renamed from Abel Chough, v40).
- **R2.05 Arcade:** the unnamed **change-booth cashier** (P2.05 folded; the Watcher's skee-ball partner in frog rain, P2.48 / CS.07); **Miss Dorcas Pica**, ticket counter (P2.240, optional; "change-booth cashier stays unnamed"); **Salvoltar** (machine; P2.07, arrives P2.132); **Mordecai Crowley** at the machine (P2.52 → P2.274, optional); MEAT Clown food counter and pinball face (P2.08 folded, P2.51).
- **R2.06 Tavern:** **Vespera Thoms** (owner) and **Brandy** (DL §1.11, §1.11b); **Terrific Lynn** (daily hint stories; PZ "Terrific Lynn"); 5 patrons, 2 of them the canoe fishermen **Hiram Skiff and Morwenna Tide** (P2.09; DL §1.12). The same two give the frog-rain Tavern clue (P2.49 folded), so "Hiram and Morwenna" and "the canoe fishermen" are **one pair**, not two casts. Also **Clementine Pike** and **Gideon** (pier fishermen, DL §2 #15); T0 regulars Ned Barrow, Barnaby, Andria (pot-girl, voice only; formerly Peg; DL §1.48 / line 1263); Harold (DL §2 #12); later **Mortimer Gorm** (P2.76, optional; DL §1.17); **Magdalene Corvus** arriving (CS.13, P2.53 optional); **Professor Pages** being thrown out (P2.65, optional).
  - **R2.06k kitchen:** **Bartholomew "Cookie" Grout** (P2.197 seed trade; P2.140 Humanfish feedings; P2.153 **Old Tobias the Humanfish**'s chowder).
- **R2.01 Pier 1:** the dial-out booth (P2.14, P2.18; Plume's wrong number); pier fishermen; the Coffee-Headed Man (P2.194, optional); ferry stage (P2.131, optional).
- **R2.13 Pier 2 / R2.13b Pier 4:** loaders, pirates, fishermen; the Humanfish bucket (P2.140); the lobster unicyclist (P2.129); minstrels (P2.120); a covered-wheel tease only (BAL §2.1).
- **West yard:** **Great Gordo** behind the counter of the Sweet Emporium (BAL §2.4, optional meet; tailcoat look, memory t371u) and **Flabberghast** (goggles, scientist) behind the counter, his candy lab in the back room through the back wall (memory t375u), **door locked until Act 3** (BAL §2.4). No PZ id, no lines.
- **R2.14 Alley / R2.14s:** **Mrs. Hepzibah Crumb**, Bait & Tackle (P2.158, optional; her ice chest has frozen MEAT Nuggets, a possible second source for P2.09's bait, PZ R2.14s).
- **R2.10 Lookout / R2.10a shack:** **Vane Brackett** (P2.42, P2.94, P2.36; DL §1.5, §1.21; spelled Vane); the lookout crow (LED t260u).
- **R2.11 / R2.12 / R2.12a / R2.12b cave:** **Selkie** (P2.40, P2.97, P2.98; DL §1.8, §1.22); the Watcher with blankets (P2.36); at P2.98 / P2.99 the player becomes the Watcher at a **set-point switch** (t342u, paper, not built); the **Hooded Echoes**, away by day (P2.99). CEC t393u (keep in mind, not locked): they live in the cave with Zendik-like commune habits. t394u: Selkie is near the opening, their meeting chamber farther in. The frozen-man ice cube is a look in R2.12b (LOCKED t407u).
- **R2.02 / R2.07 / R2.08:** Hiram and Morwenna at the slipway and in the canoe; **Rummage** in the whale (DL §1.2).
- **R2.09 Lighthouse Beach:** worm-digging fishermen (DL §2 #23); **Hawthorne Melody** (P2.25, P2.18, P2.26; DL §1.7); the Watcher, rowed over (P2.71).
- **Seen or heard, not met:** Sirena on the buoy by lens or night (DL §1.9; P2.41 chart-only); Huginn and Muninn (P2.58, optional); the buoy voice; Michael (night visits moved to Act 3, BAL §2.7).

**T0 / T1 extras (extending the t338u reading to Act 2, PROPOSED):** Act 2 already has the CEC-approved v34 tiers: T0 ambient (23), T1 single exchanges (12), T2 (6), T3 (4) (PZ "Townsfolk tiers (v34)"; DL §1.48–§1.51), plus 6 tourists and waves. The A1 §12 rule fits here too: T0/T1 people give a line or two that **points at an open thread** (Lynn already works this way), never take items, never gate a CORE row. T2/T3 trees (Thorne, Elsie Pell, Augusta Jay, the Merriweathers + Grey Fedora) stay optional (P2.212–P2.219).

### Flags

**Duplicate or near-duplicate names.** CEC rule (2026-10-24): if two characters share a name, the newer one is renamed.

- **Three Tobiases, already answered by CEC.** Tobias the Pier 3 bench man (P2.201 / P2.208, v33d), **Old Tobias the Humanfish** (P2.153, v28d; DL §1.32 lists him among the eight Humanfish), and Tobias Wren (T1, v34). DL §1.52 (v34b, CEC approved) keeps all three on purpose. One more, Tobias Grist, is in the PZ §9 name bank, unplaced. **The catch:** the brief, A1 §1 and LED ("Old Tobias @ Pier 3 bench") call P2.201, P2.208 and P2.153 one "Old Tobias". DL §1.52 says the bench man is *not* Old Tobias the Humanfish. Not a rename case; it's a labelling fix for later notes. t333u is unaffected (neither is in Act 1).
- **Ambrose.** v40 renamed Ambrose Crowley → **Mordecai Crowley** (memory, 2026-10-24). "Ambrose" as the Salvoltar addict still appears in:
  - PZ l.1295 ("Ambrose's cousin"), l.1591, l.1630, l.1719
  - STR §3.1 and §5
  - DL §0 row 18 and §2 #18

  The other Ambrose is Dr. Ambrose Fennimore (Eighth Passengers, v31b). Text cleanup only, not done here.
- **Nell → Dolly Winkle** (v40 rename, memory), but PZ P2.144 / P2.149 / `I.eel_nell`, TRIM §6a and BAL §1 still say Nell. Text only.
- **Pip:** Pip, one of the Humanfish twins (v28b), and Pip Doyle the newsboy (T1, v34; WJ). Under the rule the newer one (Pip Doyle) would be renamed. A 2026-10-24 memory says a Pip Doyle rename was *dropped* because the name wasn't in the docs then; it is now. Not decided here.
- **Marlowe:** CEC t356u: "Marlowe" is the proper spelling. **Ishmael Klimson** (T0; formerly Ishmael Marlow / Marlowe) and **Archivist Marlowe** (LED; BAL §2.7) are two people with different surnames (CEC t357u).
- **Balthazar** (WJ `w_arcade_005`) reads as a second purple fortune machine. Flagged only.
- Already settled by CEC: the two Neds, Barnaby, Silas, Tobias Wren / Jenny Wren (DL §1.52).

**Named characters with no CORE role in Act 2:** Brandy (P2.75), Terrific Lynn (hint-giver), Mortimer Gorm, Mordecai Crowley, Dorcas Pica, Magdalene Corvus (but Ending 3 needs her report), Ingrid, Rowena (all her Act 2 rows are optional), Specimen 23, Tobias (bench), Old Tobias (Humanfish), Mr. Nimbus, Mrs. Crumb, Abel Kaye, Great Gordo and Flabberghast (no id at all), Valiant (parked), Sirena (no row; P2.41 is chart-only). Finkman's only rows are optional (P2.34, P2.43). P2.34 is no longer the lantern source for P2.42 (CEC Q1).

**CORE puzzles with no character:** P2.16 crate, P2.19 seahorse, P2.35 gate, P2.37 bush, P2.38 hallway (object puzzles, fine); P2.14 (nobody answers; the lamp blinks back); P2.25 (a note from an absent keeper). P2.39's Atlanteans are unnamed and have no tree. P2.207 lost its character when Valiant was parked.

---

## 6. Dialogue status (what exists → what's missing). No lines written.

**Watcher (WJ, 176 nodes):** general topic trees (who / what / fog / sea / town / Arcade / Market / Selkie / PSY-CORP / Bureau / telephone / shed / time) gated only by visit flags (`visited_market`, `met_salvoltar`, …). **No node is keyed to an Act 2 puzzle id.** Useful Act 2 lines that exist: `w_arcade_009`–`010` (Salvoltar), `w_selkie_001`–`008` (deflects Selkie), `w_what_003` (the RETURN WHEN READY crate), `w_phone_*` (booths), `w_psy_001` (frog rain). DL §1.1 has the item-gated "Blankets." (`J.watcher_supplies`) and "The phone booths." (`J.lamp_number`). A1 §3 break 8 (night-intro `w_intro_001`) still stands.

| CORE | Lines that exist (file + id) | `[PROPOSED PLACEHOLDER]` slots |
|---|---|---|
| P2.01 | PZ H1, gag | widower crab topic tree "Juniper" (STR lists him as speaking; DL has no tree) |
| P2.02–03 | PZ H1/H2, gags; DL §1.15 Giles "Lunch?" | — |
| P2.04 | PZ H1, gag "Form 12" | the widower's closure exchange |
| P2.06 | PZ H1/H2, wrong-record gag; GAME `slang_splice` | record titles on the Victrola; fix H2's "he" |
| P2.07 | DL §1.14 coin slot + idle; GAME `salvoltar_fortunes.json` (10 DRAFT, `cost_groten: 2`) | PZ's ticket text *"WHAT THE SEA SWALLOWS…"* `[PROPOSAL]` is **not** among the 10 drafts; reconcile which card P2.09 reads |
| P2.09 | PZ gag; DL §1.12 topic "Row us?" (no answer line); DL §2 #15 | Hiram / Morwenna's hire answer |
| P2.10 | PZ H1, day gag; GAME journal `lamp_number`; `soft_hints` lamp_number | the Watcher's line handing over the lenses at night |
| P2.11 | PZ H1, Mouth gag | the Caller's whispers once calm |
| P2.12 | PZ H1, Hand gag | the lead digger's slang exchange (which word) |
| P2.13 | PZ + DL §2 #3 chorus; CS.04 | — |
| P2.14 | PZ H1, wrong-number gag; GAME `helpline_lines.json` | — (the answer is the lamp, non-verbal) |
| P2.16 | PZ H1, gag; CS.03; GAME `crate_code` | — |
| P2.17 | PZ H1/H2, gag | one Watcher line per new view |
| P2.19 | PZ H1/H2, gag | the inscription text (PZ: "text TBD") |
| P2.20 | PZ H1, gag | — |
| P2.21–22 | DL §1.2 tree; PZ gags; CS.05 | — |
| P2.23 | DL §1.2 "Specific question" → "P2.23 answers"; PZ "content = open question" | Rummage's answer per gated question |
| P2.25 | PZ H1, gag | Hawthorne's note text |
| P2.18 | PZ H1, gag | Hawthorne on the phone (DL §1.7 has the meeting opener only) |
| P2.71 | PZ H1, Watcher gag | — (rewrite off `F_DUAL` is a design note, not a line) |
| P2.26 | DL §1.7; CS.11; *"Come back any time."* | tour lines |
| P2.35 | PZ H1, gag; GAME journal `lookout_key`, `lookout_open` (PLACEHOLDER); `helpline_lookout_key` | Q1 closed: Plume errand is the key route; leftover PLACEHOLDER wording can stay until a dialogue pass |
| P2.42 | DL §1.5 "Your brother." → P2.42 (no answer line); §1.6; DL §2 #11; CS.06; `J.keeper_tale` text in PZ | Vane's answer to "Your brother."; **[PROPOSED PLACEHOLDER]** Alistair handing the lantern at the Lookout (CEC Q1; no line written) |
| P2.36 | PZ H1, telescope gag | — |
| P2.94 | DL §1.21 `vane_open` / `vane_scope`; PZ H1, sky gag | **the first-look saucer sky-crossing line / journal entry (none exists)** |
| P2.37 | DL §1.1 "Blankets."; DL §2 #26 | H1 / H2 / Eye lines (no PZ table row exists) |
| P2.38 | — | H1 / H2 / Eye lines (no row) |
| P2.39 | DL §2 #9; CS.08 | H1; Atlantean lines (no tree) |
| P2.40 | DL §1.8 Selkie tree; CS.09 | H1 (no row) |
| P2.97 | DL §1.22 `selkie_room` | — |
| P2.98 | — (DL §1.22 gives `selkie_wall` to the Revenant) | the Watcher–Selkie exchange (now as the player, set-point switch, t342u); **[PROPOSED PLACEHOLDER]** the switch-in / switch-back, if a line is needed |
| P2.77 | DL §1.18 `pages_lief_table`; CS.19 | — |
| P2.79 | PZ H1, gag; fragment table EF1–EF6 | — |
| P2.99 | PZ H1, Watcher gag; DL §1.23 (robe, P2.100 folded) | Q2 closed (t342u): play as the Watcher at a set-point switch, paper only; **[PROPOSED PLACEHOLDER]** the switch-in / switch-back, if a line is needed |
| P2.197 / P2.228 | PZ H1, Cookie gag; DL §1.56 (v37 corvids) | — |
| P2.207 | DL §1.42 Valiant; H54 | parked, nothing to add |

**Named NPCs with no lines in any source:** Great Gordo (Act 2 shop meet), Flabberghast, Magdalene Corvus (no DL tree; CS.13 has one quote), the widower crab, the Atlanteans, the Arcade cashier (only DL §2 #16–#17), Huginn and Muninn. **Placeholder only in GAME:** `_patron_default` and `_clown_default` say "(placeholder: tavern talk to come)" / "(… MEAT Clown chatter to come)", although DL §1.48 already has approved T0 barks (Ned Barrow, Barnaby, Lynn) that could fill the patron slot. That's wiring, not writing.

---

## 7. Saucer lock check (LOCK; t420u, t424u, t429u)

**Correction to the brief's wording:** in Act 2 the grounded saucer is **not seen at all**. The Pier 4 Ferris ride moved to Act 3 (t414u; BAL §2.1, §4), so "grounded, only from the Ferris top" is an Act 3 beat. Act 2's **only** saucer sight is the one sky crossing on the **first** Lookout telescope look (LOCK 1, P2.94). The hollow gate stays **shut for the whole of Act 2** (t424u: shut until after the Ferris reveal). Valiant is not needed: P2.207 parked, the beach "you saw it dip" parked (LOCK 3).

**Act 2 puzzles and dialogue that conflict or need care:**

1. **Lighthouse land is first reached in Act 2** (A2.6: P2.24 clues "in a bush, a footprint, under the worm spot", P2.25, P2.26, STR's "bushes around the lighthouse" alt view; optional P2.133, P2.147). Brautigan measured the hollow walkable from the join, apron and plateau, and an apron sliver up to **9.6%** at 12×3.5 m (LOCK, Brautigan measure). So the shut gate plus pale (t429u, liked, not built) must exist **from Act 2**, and the apron sliver breaks "not visible from the ground before that" while the player stands at the lighthouse door in Act 2. The bush clues must not route toward the hollow.
2. **The P2.26 tour (inside the lighthouse, A2.7)** gives a raised eye near `SaucerSpot` that nobody has measured (Brautigan's apron eye is y 7.20). Flag for a measure, not a decision. (P2.117 / P2.118's great glass and `silversliver_close` come after P2.26, so they're an Act 3 check.)
3. **Lens and telescope views of the lighthouse:** P2.10 (night lamp count from Pier 3, where the ground pass saw 8–12% of the dome) and P2.17 are 2D close-ups (STR §3), so the art just must not include the hull. P2.94's later "lighthouse" view must not show the grounded craft; only the first look shows the sky crossing. Watch "first look per view free" (PZ) versus "first Lookout telescope look" (LOCK 1): the saucer goes on the first look of all, not the first look of each view. DL §1.21 `vane_scope` doesn't mention the saucer, and PZ's gag *"Clouds. Watching. Same as him."* must not play on that first look.
4. **`W_SILVERSLIVER` visible light — closed by CEC Q4 (6:59 PM PT).** His words: *"Silversliver: park the light, keep rumours and static."* The visible fog-sky light (PZ §1.3: a thin silver light slides through the fog, stops, is gone) is **parked for v1 with P2.207**. Rumours, headlines and radio static stay: tourist question P2.121, headline H12, Vane's radio P2.167 and *"Leave it. It's company."* (DL §1.37), P2.188's forecast. You can know about it without seeing it. The first Lookout telescope look (P2.94, LOCK 1) stays the only sky sighting. The "Silversliver watchers" (P2.162a) and H54 (tied to parked P2.207) should not show the craft or the fog light from the ground.
5. **No conflict:** GAME journal `ferris_saucer_spot` / `ferris_unseen_seat` are tagged "P3 Ferris" (Act 3). P2.207 and P2.193 (folded into it) are parked, so Valiant's shell-buying and H54 don't fire.

**Two-wheels (MiddlePier vs Pier 4) — CEC's open pick, not decided here. Where it matters in Act 2:**

- The Act 2 covered-wheel tease (BAL §2.1, §5 item 4) aims at MiddlePier `WHEEL_C` in draft PR #18. It would retarget only if the Pier 4 wheel is the one.
- PZ's `W_FERRIS` (Act 2, after wave 3) and H29 "Copper Wheel Rises on Pier 4" are Act 2 events in text, while the live MiddlePier wheel is hidden until Act 3.
- Pier 4 roamers (minstrels P2.120, the lobster P2.129, the sundial and Marlowe's book) and Nell's motor (P2.144) assume one wheel on Pier 4.

---

## 8. Questions for CEC (real forks only)

1. **The way up to the Lookout. Closed by CEC (1 Dec 2026, 6:59 PM PT, his own words):** *"Lookout: keep Plume errand for the key, Alistair gives the lantern at the Lookout."* P2.35 uses the Plume errand for the key; Alistair hands the lantern inside P2.42 at the Lookout; P2.34 stays optional Finkman flavour; 39 unchanged. See §4 break 3 and §10.
2. **The cave beats that still need the Watcher as player. Closed by CEC t342u (2 Dec 2026, 12:01 AM PT, his own words):** "Yes!" to the §11 recommendation — limited Watcher / Revenant switching at set points only, starting with P2.98 and P2.99, no free swap. P2.98 and P2.99 are reached by a set-point switch (paper plan, not built). P2.71 stays the Watcher-NPC row. 8 / 39 / 18 and the Act 3 Watcher-only lock stand. P2.69 / P2.70 stay parked. See §12. (History: skipped at 6:59 PM PT; t341u was the conditional yes, §11.)
3. **Should the cave thread have to be done before Act 2 ends? Closed by CEC (1 Dec 2026, 6:59 PM PT, his own words):** *"Yes, gate the Watcher's row-over on meeting Selkie."* P2.71 requires `F_SELKIE_KNOWN` (existing flag). Echo path and crows stay ungated. See §4 break 1 and §10.
4. **Silversliver nights in Act 2. Closed by CEC (1 Dec 2026, 6:59 PM PT, his own words):** *"Silversliver: park the light, keep rumours and static."* The visible `W_SILVERSLIVER` fog light is parked for v1 with P2.207; rumours, headlines and radio static stay; the first telescope look stays the only sky sighting (LOCK 1). See §7 item 4 and §10.

(Not asked, already answered or CEC's own pick: 8 / 39 / 18; Ferris on Pier 4 in Act 3; saucer locks 1–4 as amended; Valiant parked; Gordo's west yard and lab door; the Tobias / Ned / Silas names (v34b); two-wheels, which stays his.)

---

## 9. Design follows the spine (CEC t331u)

CEC t331u: once puzzles and dialogue are sorted, the work concentrates on **character, architecture, and interior designs that match those characters, puzzles, and locations**. Design waits on this spine. **No design work has started or been asked for here.**

What later Act 2 design would need to match, **from sources only:**

- **Interiors:**
  - Tavern R2.06 (Victrola and records, bar, the hearth Anchor spot, noticeboard, NO HARPOONS sign, Brandy's purple-capped jar) and its kitchen R2.06k (Cookie's grill, MEAT Clown crates, back door to the Quay)
  - Arcade R2.05 (Groten coin machine, skee ball, bowling, two pinballs, Salvoltar's glass case and purple ball, ticket counter and prize shelf, MEAT Clown counter, mutoscopes; EST. 1891)
  - Gordo's Emporium with Flabberghast's back-room lab through the back wall (BAL §2.4; t375u)
  - Mrs. Crumb's shack R2.14s
  - Rummage's whale office R2.08 (ankle-deep water, hammock, papers pegged to dry, SHIP FUND jar, the key on a hook, the detector by the door)
  - Selkie's room R2.12a (driftwood settee, shell lamp, barnacled chart, tide clock at 23, III by the door) and the Echo hideout R2.12b (robe pegs, Lief crates, damp ledger, the ice cube look)
  - the lighthouse tour interior
- **Exteriors:**
  - the Plaza and the Carrion Row steps; the Market's 7 booths, Alistair's lantern booth and the Liquid Lief table spot
  - Pier 1's booth and directory; Pier 5's slipway, canoe and rowboat
  - the cliff stairs' chain and the Lookout (bench, shed, flagpole, coin telescope plated *Property of The Bureau of Sand*)
  - the bush row and cave mouth R2.11; the torch-lit hallway R2.12
  - Lighthouse Beach R2.09 (worm spot, locked door with Hawthorne's note, bushes; must respect the shut hollow gate, §7)
  - the crate and the 55 ft pearl seahorse on the beach
- **Characters needing a detailed pass before Act 2 is playable:** Vane, Alistair, Selkie, Rummage (diving attire, brass helmet under his arm; keep distinct from Gordo's suit and Mortimer Gorm's helmet, A1 §8), Hawthorne, Vespera, Brandy, Lynn, Hiram and Morwenna, Pages, Mordecai, Dorcas, Cookie, the Atlanteans, the Midnight Caller and Echoes, Giles, the widower crab, Great Gordo (tailcoat, t371u) and Flabberghast (goggles, t371u). Extras get Polyfork, named NPCs get Tripo (LED standing rule). New things go to the sculptors and architects first (CEC t117u, routing only).

---

## 10. Addendum — CEC picks, 1 Dec 2026, 6:59 PM PT (his own words)

Recorded from the Act 2 picks card. Paper only. The lean for each closed question was applied above.

- **Q1, closed.** *"Lookout: keep Plume errand for the key, Alistair gives the lantern at the Lookout."* P2.35's key route is the built Plume errand. Alistair hands `I.brother_lantern` inside P2.42, at the Lookout. P2.34 stays optional Finkman flavour. CORE 8 / 39 / 18 is unchanged.
- **Q2, skipped at this card.** No answer then on the Watcher cave beats (P2.98, P2.99, and P2.71's `F_DUAL`). Later closed by CEC t342u (2 Dec 2026, 12:01 AM PT). See §11–§12.
- **Q3, closed.** *"Yes, gate the Watcher's row-over on meeting Selkie."* P2.71 requires `F_SELKIE_KNOWN`. The Echo path and the crows stay ungated. Which rows now gate the hand-off is listed in §4 break 1.
- **Q4, closed.** *"Silversliver: park the light, keep rumours and static."* The visible `W_SILVERSLIVER` fog light is parked for v1 with P2.207. Rumours, headlines and radio static stay. The first Lookout telescope look stays the only sky sighting (LOCK 1).

Does not change CORE 8 / 39 / 18, the Pier 4 Ferris, the saucer locks 1–4 as amended, or Valiant parked. Still paper only. `PUZZLES.md`, the repo, the game, the lock file, TRIM, BAL and the Act 1 note were not edited.

---

## 11. Addendum — CEC t341u, 1 Dec 2026, 7:00 PM PT (conditional dual play). Later closed by t342u (§12).

CEC's own words: *"If it's not too complicated to add, we can still switch between The Watcher and The Revenant if it makes puzzles easier."*

This was a **conditional** yes to dual play, bearing on Q2. At the time it did not close Q2. CEC t342u (2 Dec 2026, 12:01 AM PT) later said "Yes!" to the recommendation in (c); that close is in §12.

### (a) How complicated it would be, from what's actually in the repo

- **`F_DUAL` is a design flag, not a game variable.** It is named throughout PZ (P2.68, P2.220, P2.98, P2.99, P2.71, P2.107, P2.126, EF1, Finkman's beam option) and STR §5B. In game code it appears only as a comment in `game/game/layout/halt_depot.gd`. There is no `F_DUAL` flag, no switch button, and no mid-act toggle.
- **A one-way Act 3 swap does exist.** `Globals.set_act(n)` in `game/game/popochiu_globals.gd` sets `act`, then `C.player` to `"Watcher"` if `n >= 3` else `"Revenant"`, and re-enters the current room. HANDOFF (15 Oct) documents this and the test `tests/test_act3_swap.gd`. `player_for_act` is act-based only; it cannot switch inside Act 2.
- **The 3D body swap is also one-way, Act 3 only.** `rooms/demo/demo_world.gd` `apply_act(n)` returns if `n < 3` or already swapped; it reparents the Watcher NPC onto the player body and hides the Revenant figure and ghost light. `rooms/beach/beach_room.gd` `set_player_body(is_watcher)` does the same idea on the beach: in Act 3 the Revenant is gone and the Watcher NPC hotspot is turned off. Neither is a reversible mid-act switch, and neither keeps both people on stage.
- **Popochiu already has `C.set_player` / `C.player`** (`addons/popochiu/engine/interfaces/i_character.gd`). Both characters already exist (`game/game/characters/revenant/`, `.../watcher/`). STR §5B's build note ("one Popochiu active-character toggle; both characters already exist; no new rooms") is still only a note. Separate inventories, a switch UI, leaving the unused character as an NPC in another room, and "two places at once" (P2.69) are not built.
- **Why it was parked.** TRIM parks P2.68–P2.70 and P2.220 as MERGE/CUT because they conflicted with "Revenant plays Acts 1–2, Watcher plays Act 3, no free swapping." TRIM Q3 was left parked and not reopened. BAL uses the same structure lock (the Ferris ride is Watcher-as-player in Act 3, Revenant unseen in the next seat). CEC t407u already confirmed Act 3 is Watcher-only. t341u asks whether a *limited* Act 2 switch would be worth it for easier puzzles, not whether that structure lock is undone.

**Plain reading of "too complicated":** wiring a few gated switch-points on top of `C.set_player` is a moderate add (a flag, a button or a talk prompt, and not breaking the Act 3 one-way swap). Full free swap — two inventories, two-places puzzles, the Watcher existing as both player and pier NPC, eavesdrop loops, tax and dialogue branches — is a much larger system, and that is what TRIM parked.

### (b) Which Act 2 puzzles get easier or unblocked, and the new risks

**Unblocked or easier if the player can be the Watcher in Act 2:**

- **CORE, the Q2 soft-locks:** P2.98 (Selkie asks the Watcher about the scraping) and P2.99 (the hideout is Watcher-only; the Revenant turns back). These are the beats that actually need a Watcher turn.
- **P2.71** already has a TRIM NPC-row rewrite and now also needs `F_SELKIE_KNOWN` (Q3). A switch is not required for the row-over if that rewrite stands; a switch would only be an alternate staging.
- **Optional / folded rows that assume a Watcher turn:** P2.27 (detector lent to the Watcher), P2.107 (typewriter, Watcher only), P2.140 (the Watcher carries the Humanfish bucket), P2.198 (Ingrid: the Watcher names her frights; a Revenant Mouth scares her off for the Day), EF1 / EF4, Finkman's beam option, the Watcher's tools used directly (PZ §1.6).
- **Parked dual-play content, only if free swap comes back:** P2.69 (two places at once), P2.70 (distract and search), P2.73 / P2.74 eavesdrops.

**New risks:**

- **The Watcher in two places.** In Acts 1–2 he is already an NPC (pier end, blankets, frog-rain Arcade, P2.71 row-over). A mid-act swap has to pick him up from where he is and leave no second Watcher behind. If he is mid-errand (P2.36) or needed as the rower, the player cannot also be him somewhere else.
- **Soft-locks the other way.** Switching away mid-P2.99, or as the Watcher into a room that only the Revenant can enter (through a wall, a locked door), needs a clean return.
- **Act 3 Watcher-only hand-off.** P2.26 still calls `Globals.set_act(3)`. t407u / TRIM keep Act 3 Watcher-only. Any Act 2 switch must **lock to the Watcher at that hand-off** and not allow a swap back. The existing one-way `set_act(3)` already does that, if mid-Act-2 switching is a separate, earlier path that this call turns off.
- **8 / 39 / 18.** Unparking P2.68 or P2.220 as CORE rows would retally the 39. Treating `F_DUAL` as a **system flag** (set at a chosen moment, no new CORE id) would not. P2.69 / P2.70 can stay parked optional or parked.
- **Bureau-Crab tax.** BAL keeps the Revenant immune in Act 2 and the charge for the Watcher in Act 3. An Act 2 Watcher turn near the Bureau would need the same immunity, or the joke lands early.
- **Gentle gates already written in PZ's v35 amendment** (rowboat chained until the key; the Watcher won't go near the Atlanteans; the lighthouse door stays shut until P2.71; Rummage trades only with the Revenant) would still be needed if switching starts as early as P2.21 / P2.220.

### (c) Recommendation (accepted later by CEC t342u — see §12)

**Limited switching at set points**, not full free swap, and not only the NPC route.

Use a switch only where it actually makes a puzzle easier: first of all P2.98 and P2.99 (the soft-locks), and later any optional Watcher-hands beat (detector, typewriter, Humanfish bucket, Ingrid) if those are reached. P2.71 can stay the Watcher-NPC row (TRIM + Q3). Do not unpark P2.69 / P2.70 for v1 (two-places is the complicated part). Do not add a CORE row, so 8 / 39 / 18 stays put. At P2.26, `set_act(3)` still locks to the Watcher.

Full free swap from the whale onward is what STR §5B and P2.220 describe, and it is the larger build. The NPC-only route (the Q2 lean) is the smallest build and still works, but it is exactly what t341u is offering to relax if a limited switch is not too complicated.

Q2 was still open at the time of t341u. CEC t342u (2 Dec 2026, 12:01 AM PT) accepted this recommendation: set-point switching at P2.98 and P2.99 only. See §12.

---

## 12. Addendum — CEC t342u, 2 Dec 2026, 12:01 AM PT (his own words)

*"Yes!"* — to the §11 recommendation: limited Watcher / Revenant switching at set points only, starting with P2.98 and P2.99, no free swap.

**Q2 is closed.** P2.98 and P2.99 are now reached by a **set-point switch** (the player becomes the Watcher for that beat, then switches back). This remains the **plan on paper, not built**. No `F_DUAL` free-swap flag, no switch button, and no mid-act toggle are added to the game by this file.

**What does not change:**

- CORE stays **8 / 39 / 18** (65 CORE). No new puzzle id. P2.68 / P2.220 stay parked; `F_DUAL` is not used as a free-swap unlock.
- Act 3 stays **Watcher-only**. P2.26 still calls `Globals.set_act(3)` and that hand-off still locks to the Watcher, with no swap back.
- **P2.69 / P2.70 stay parked** (two-places / distract-and-search).
- **P2.71 stays the Watcher-NPC row** (TRIM + Q3). The set-point switch is not used on the row-over.
- P2.98 and P2.99 stay **skippable for the hand-off**. Q3 only requires `F_SELKIE_KNOWN` from P2.40. Unblocking these two beats does not put them, or P2.97, on the required path.

**The two risks, with the mitigations already proposed in §11:**

1. **Two Watchers on screen.** In Acts 1–2 the Watcher is already an NPC (pier end, blankets, frog-rain Arcade). Mitigation: when the set-point switch starts, pick him up from wherever he currently is and leave **no second Watcher** behind. After P2.98 / P2.99, switch back and return him to that spot (or to the cave if the beat leaves him there). Do not spawn a second body.
2. **Early tax trigger near the Bureau.** BAL keeps the Revenant immune in Act 2 and the charge for the Watcher in Act 3. Mitigation: confine the Watcher turn to the cave (R2.12a / R2.12b) until switch-back, so he is not walking the Bureau apron mid-Act 2. If a later pass ever lets the Watcher leave the cave during a set-point, give him the same Act 2 immunity the Revenant has, so the joke still waits for Act 3.

Later optional Watcher-hands beats named in §11 (detector, typewriter, Humanfish bucket, Ingrid) are **not granted** by t342u; the yes starts with P2.98 and P2.99 only.

Does not change CORE 8 / 39 / 18, the Pier 4 Ferris, the saucer locks, or Valiant parked. Still paper only. `PUZZLES.md`, the repo, the game, the lock file, TRIM, BAL and the Act 1 note were not edited. No state-changing git.

*Paper only. No `PUZZLES.md`, repo, or game edits. Lock file, TRIM, BAL and the Act 1 note not edited. No state-changing git.*

## Addendum, CEC t356u (PROPOSED, paper only)

CEC t356u (2 Dec 2026, 11:44 AM PT; authorizing id pt356u). Interaction model, verb audit, crow rapport and Bureau forms are in `inspira_interaction_audit_PROPOSED_20261202.md`; canon answers, plaque and epilogue options are in `inspira_t356u_canon_answers_PROPOSED_20261202.md`. Where this note's body still says Eye / Mouth / Hand / Anchor, read it as: **Eye = right-click (examine / thought); Mouth = left-click an NPC (talk / topic menu); Hand = left-click a hotspot (take / use) or drag an item onto it; Anchor = left-click a rest-spot hotspot ("sit and wait")**. Nothing in the 65 CORE rows needs a redesign; six rows change how they wait.

- **Form 12 (P2.04) rewritten, crab-sized.** The widower's closure: drag `I.shell_anklet` onto the widower crab; a clerk crab brings out a **notecard-sized** Form 12; right-click reads (*"Form 12: Widowed, Regrettably."*), left-click the "X" line signs, the clerk climbs up and takes it, the stamp falls, `I.canoe_permit` (KEY A) is left on the counter.
- **Crows (P2.197 / P2.228):** feeding works on **any crow in sight, anywhere, including the Lookout**. One rapport counter: `corvid_kin` 0-5 (once per Day) plus an uncapped `crow_feeds`; crows near the player = `corvid_kin`, in whichever room he is in. No CORE row breaks. Draft PRs #13 / #14 stay valid (Lookout is one spot among many).
- **Anchor rows in this note:** P2.12, P2.20, P2.36, P2.77 / P2.78 become rest-spot hotspots or dwell timers (audit §4); the Tavern hearth and Lookout bench are rest spots.
- **Giles:** one man (blimp-window scientist in CS.02 and the crab-eater); no rename (answers §3c). **Pip / Pip Doyle:** two characters, keep both (answers §3d). **Andria** replaces Peg; bartenders stay Vespera and Brandy. **Baudelaire** is the Widow's late husband.
- **Tobias:** Old Tobias is in a pail beside the Pier 3 end bench, not on it; Tobias the bench man (P2.201 / P2.208) is optional and can stay (answers §2).
- **P2.12 slang word:** proposed "pipe down" (seed in P2.11); alternates "peach", "dead reckoning" (answers §3b).

## Addendum, CEC t357u (PROPOSED, paper only)

CEC t357u (2 Dec 2026; authorizing ids pt357u, pt358u). Paper only. Detail: `inspira_t357u_rulings_PROPOSED_20261202.md`. Directive-vs-build audit: `inspira_directive_vs_build_PROPOSED_20261202.md`. Act 3 two-character vs Watcher-only is still open; not decided here.

- **Form 12 (P2.04)** uses the same lunch-table flow as Form 8: the widower is at this table (P2.01); drag `I.shell_anklet` onto him; a clerk leaves Form 12 on the table; sign it; `I.canoe_permit` (KEY A) is left on the table. No Bureau interior.
- **One Humanfish pail, at Pier 3 beside the bench.** P2.140 / CS.22 retarget from the Pier 2 crate stacks to R1.02. Feeding (P2.141–P2.144, P2.153–P2.154) is unchanged. **Chauncy** replaces Brother Felix. Pip the eel and **Pip Doyle** both stay. Seven smaller heads around Old Tobias (rulings §2).
- **Andria** is voice-only, behind the kitchen door. The built "Peg" bartender body should be **Vespera Thoms** (recommended); Brandy is the fallback (rulings §4).
- **Ishmael Klimson** (was Ishmael Marlowe). Archivist Marlowe unchanged.
- **Baudelaire Ravensworth** is confirmed: no one else has the surname (rulings §6).

## Addendum, CEC t359u (PROPOSED, paper only)

CEC t359u (3 Dec 2026, 12:59 AM PT; authorizing id pt359u). Paper only. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md`. Act 3 two-character vs Watcher-only is still open; not decided here.

- **Form 12 (P2.04)** still uses the lunch-table notecard flow. A **Bureau-crab receptionist** (Thomasina Pâris; reuse an existing clerk rig — no unique mesh is built) comes out through the front door and leaves the card on `BUREAU_LunchSpot`. The player never goes inside. The clerks at their desks (typing, filing, cabinets) stay visible from outside through the already-built open roof, arched doorway, and `BUREAU_Interior` mesh. Do not add an interior room, and do not retarget Nipper / Pinchley's lunch loop for the delivery.
- **Humanfish pail:** all eight stay. Old Tobias is full size in front; the other seven (including Chauncy) are half his size. The pail is a little bigger: **1.26 m outer / 1.18 m inner / 0.82 m water** (`PAIL_SCALE` 4.0, 2.55, 4.0), still beside the Pier 3 bench, landward of it so it clears the lantern and Watcher post on the 2.78 m deck.
