# Inspira — Act 1 opening, connected from the first moment — PROPOSED, 2026-12-01

**Status: PROPOSED, paper only.** Source of the ask: CEC t330u (1 Dec 2026, 3:38 PM PT, his own words): look through all the ideas/puzzles, begin connecting them from the beginning; several options at the start; only some characters in Act 1; easier puzzles at first. Nothing here is CEC-approved except the lamprey beat in the t332u addendum (§8), which uses his own words. His "I like your ideas" is recorded in §8. Q3 is closed by CEC t333u (§9): Old Tobias and Finkman stay out of Act 1. Q1 is closed by CEC t335u (§10): Anchor at the bench fires `T_DAY1_HIGH` only once `F_LENSES` is set (after P1.02). No `PUZZLES.md`, repo, game, lock-file or other proposal-file edit. No new characters, rooms, or puzzle ids are locked by this file. Every "connection" below is a proposal until CEC says yes in his own words.

**Does not change:** CORE **8 / 39 / 18** (t414u), the Pier 4 Ferris, or the saucer lock (t420u, amended t424u). Act 1 shows **no saucer**. Valiant / P2.207 stay parked. Revenant plays Acts 1–2, Watcher plays Act 3, no free swapping.

**Short names for sources:** TRIM = `inspira_puzzle_trim_PROPOSED_20261119.md` · BAL = `inspira_act_balance_PROPOSED_20261119.md` · PZ = assets repo `game/PUZZLES.md` (read from the working tree; no diff against `origin/main` `95889cd`) · STR = `game/STRUCTURE.md` · DL = `game/DIALOGUE_LORE.md` · LED = `lore/IDEA_LEDGER.md` (in `watcher-grey-harbour/`) · LOCK = `saucer_visibility_LOCKED_20261201.md`.

---

## 1. Inventory — what Act 1 actually has

### Act 1 CORE (8)

| Id | What | Place | What it teaches | Source |
|---|---|---|---|---|
| P1.01 | Unearth the soggy journal (Eye the lump, Mouth the Watcher "Your journal's by the ladder.") | R1.02 Pier 3 end, ladder foot | **Eye** + **Mouth** to the Watcher; "the Revenant asks, the Watcher does" (PZ says this is the tutorial for it) | PZ P1.01, TRIM Act 1 table |
| P1.02 | Look through the Watcher's binoculars (`F_LENSES`) | R1.02 | the lens views; one item-gated Mouth line | PZ P1.02 |
| P1.03 | The Jelly Joy event (3 per Day, can't fail) | R1.01 Beach | **Hand** with no fail state; the "free candy from the sky" tone | PZ P1.03; DL §2 #2 |
| P1.04 | Get the Bureau-Crabs talking (Jelly Joy + lens view of their lunch) | R1.01 lunch table | combining an item and a lens view; first slang word *"hard up"*; fires `T_DAY1_HIGH` | PZ P1.04 |
| P1.05 | Clear Salvoltar's overdue library card | R1.03 Pier Library (opens at high tide) | Eye + Mouth with a real NPC; slang *"scuttlebutt"*; gives `I.tide_table`, `I.groten_bookmark` | PZ P1.05 |
| P1.06 | Get a Bureau permit (Form 8) → `I.harbour_pass` | R1.04 Bureau interior | the Act 1 bottleneck; ends Act 1 at `T_DAY1_DUSK` | PZ P1.06 |
| P1.07 | Read the number in the blimp window → `I.crate_code` | R1.01 / R1.02, lens view | patience with a repeating event; journal entry, not an item | PZ P1.07 |
| (no id yet) | **Gordo lamprey rescue** (t332u): a gull tries at first to dig at the lamprey; Gordo, in his deep-sea diving suit, yells *"Help!"*; that inspires the Watcher to yank the lamprey off; throw to the seagulls stays t119u. The Revenant still cannot yank it himself (BAL §2.4). The BAL "or a nearby gull-helper beat" as the *yank* is superseded: the gull only tries to dig. | R1.01 Beach | see it, hear it; Watcher does the yank | BAL §2.4 (t414u adds it as the 8th CORE); LED CANON t119u; **CEC t332u** |

The Gordo rescue has **no `PUZZLES.md` id**. I am not assigning one (TRIM §6 also lists it as "not invented here").

### Act 1 optional and system beats (none of these is a CORE row)

| Beat | Status | Place | Source |
|---|---|---|---|
| **P1.08** first PSY-CORP bottle (`J.octo_note_1`) | OPTIONAL-LORE (the Act 1 optional); appears once at `T_DAY1_HIGH` | beach tide line | PZ P1.08, `W_BOTTLE_n`; TRIM |
| **Bureau-Crab tax warning**, folded into P1.04, no Groten taken | PROPOSED, LOW; the proposed line is *"Loitering tax, if you please."* A real existing tone line: *"Twenty Groten for standing and observing, five minutes. You've been observing for six."* | beach, Bureau exterior | BAL §2.5; DL §1.10 {Ep127} |
| **Anchor at the beach bench** (time verb) | existing rule | beach bench | PZ §1 rule 4, §1.3 |
| **Look-only binocular view of the Sea Scorpions' lobster ship** | CANON "locked Act 1 binocular look-only"; the throw is Act 3 | MiddlePier ship via lens | LED CANON t247u/t249u; BAL §2.3 |
| Buoy-speaker announcements | CANON voice; lines PROPOSAL | audible everywhere | PZ §1.4; STR §3.1 lists "buoy voice" |
| Overheard exchanges (crabs "Do they FILE?", Jelly Joy tourist/local, beach-booth gulls) | existing barks | beach | DL §2 #1, #2, #4 |
| Hint line on the beach phone (pirate on a crackly line) | CANON, "already in the build" | beach booth | STR §5 row 8 |
| Gordo's shop **visible, door locked until P1.06** | LOCKED t410u | west yard north of Pier 5 | BAL §1, §2.4; TRIM line 560 |

### Who is on stage in Act 1 (every name has a source)

- **The Watcher** (R1.02 pier end; walks to the journal in P1.01). PZ R1.02, P1.01; STR §3.1.
- **Librarian Rowena** and the **little crabs** (R1.03). PZ R1.03, §8; STR §3.1. (Shown as "Rowena"; the Mantleby reveal is later.)
- **Bureau-Crabs ×3 at the lunch table** (R1.01), **Receptionist / Thomasina Pâris** and crab office workers (R1.04). PZ R1.01, R1.04 (receptionist is `[PROPOSAL]`); STR §3.1; DL §1.10.
- **The Jelly Joy crowd**, plus the baseline tourists (Act 1: 3, `[PROPOSAL]` number) and beach gulls. PZ P1.03, `W_TOURISTS_n`; DL §1.27, §2 #2, #4.
- **Great Gordo**, as the washed-up lamprey man on the beach (rescue only), in his deep-sea diving suit, yelling *"Help!"* (t332u). A beach gull tries at first to dig at the lamprey. BAL §2.4; LED CANON t119u; CEC t332u.
- **The buoy voice** (PSY-CORP announcements). PZ §1.4; STR §3.1.
- **Seen only through the lens, never talked to:** the blimp scientist (P1.07), PSY-CORP Sea Lab, the Sea Scorpions' lobster ship. PZ P1.02, P1.07; LED.

### NOT available in Act 1 (the "only some characters" list)

| Not in Act 1 | Where they start | Source |
|---|---|---|
| Vane, the Lookout, the coin telescope (**and the saucer sky crossing**, P2.94) | Act 2, after the harbour pass, cliff unlock A2.2 | STR §2; TRIM P2.94, LOCK 1 |
| Alistair, Hawthorne Melody, the lighthouse | Act 2 end / Act 3 | STR §2; PZ R2.09 |
| Selkie and the cave | Act 2, P2.37–P2.40 | STR §2 A2.3; TRIM |
| Rummage and the whale | Act 2, after the canoe | STR A2.6 |
| Finkman | Act 2 Market (P2.34); **not in Act 1** (CEC t333u) | DL §1.4; PZ `W_FINKMAN_n` |
| Tobias, the Pier 3 bench man | Act 2 rows P2.201 / P2.208; **not in Act 1**; not Old Tobias and not Tobias Wren | PZ; TRIM |
| Old Tobias the Humanfish | Act 2 row P2.153; **not in Act 1** (CEC t333u) | PZ; TRIM |
| Tobias Wren, the young pier fisherman | Act 2 (DL §1.52); a third man, not the bench man and not the Humanfish; **not in Act 1** | DL §1.52 |
| Professor Pages, Ingrid, Hiram & Morwenna, Vespera, Brandy, Cookie, Mordecai, Salvoltar (machine), Mortimer Gorm | Act 2 | STR §3.1; PZ R2.x |
| PSY-CORP scientists escalating | from the first Act 2 Day (`W_SCI_n`) | PZ §1.3 |
| Hooded Echoes, Midnight Caller, Sasquatch Surfers, Sirena at night, Michael | night; Act 2 (Michael's night visits move to Act 3) | PZ `T_NIGHT_n`, P2.159; BAL §2.7 |
| Sea Scorpions fisherman (talk / popcorn / gift) | Act 3 throw | BAL §2.3 |
| Frozen Man's ice cube | "not the Act 1 beach" | BAL §2.6 |
| Valiant, the Silversliver saucer (sky or grounded), the Pier 4 Ferris | parked / Act 3 | LOCK; TRIM t420u/t424u |
| Bureau-Crab **tax charge** | Act 3 (the Revenant is immune) | BAL §2.5 |
| Piers 1, 2, 4, 5, Market, Arcade, Tavern, Plaza | open only at A2.0 / A2.1 | STR §2 |

---

## 2. The connected opening

### Interpretation (not a new rule)

"Several options at the start" can only mean **several things to do first**, not several playable characters: the Revenant is the only player character in Acts 1–2 (structure lock). The "only some characters" point is then the list above: the Watcher, Rowena, the Bureau-Crabs, the crowd, Gordo, and a few seen-only figures.

### What is open at the very start (`T_DAY1_LOW`)

`T_DAY1_LOW` unlocks the Beach, the Pier 3 end, and the Bureau lunch table (PZ §1.3). The Library waits for `T_DAY1_HIGH`; the Bureau interior waits for the tide table (STR §2 A1b/A1c); Gordo's door waits for P1.06. So the first choices are:

| First choice | Where | Easy on-ramp because | Verb it teaches | Leads to |
|---|---|---|---|---|
| **A. Go to the pier end, spot the lump** | R1.02 | two steps; the world says it twice (Eye line + journal H1) | Eye → Mouth | P1.01 → P1.02 |
| **B. Grab candy from the sky** | R1.01 | PZ: "can't fail, the crowd just leaves a few" | Hand | Jelly Joy ×3 (needed by P1.04) |
| **C. Help the man with the lamprey** | R1.01 | one-screen job, no items; gull digs, then *"Help!"* through the suit, then the Watcher yanks (t332u) | Eye / hear; Watcher yanks | Gordo rescue; opens nothing, closes nothing |
| **D. Eye the lunch table / the crabs' bureau / the beach booth** | R1.01 | pure Eye + overheard barks; the crabs' *"We'd tell you, but you didn't take a number."* is the existing P1.04 gag | Eye, overhear | points back to A and B (the P1.04 needs) |
| **E. Sit on the bench and Anchor** | R1.01 | existing rule: Anchor only fires time when something is waiting | Anchor | `T_DAY1_HIGH` only once `F_LENSES` is set (CEC t335u; see order-break 1) |

### Three paths in different orders (a small web, not a railroad)

**Path 1, "Journal first" (Watcher-led).** Pier end → P1.01 (spot, tell the Watcher, wait while he walks over, he wrings it out; *"Keep it, until some of my questions are answered."*) → P1.02 (*"May I see what you see?"*; the Watcher raises the binoculars, the player picks a view). The lens menu then **self-advertises** the next goals: the Bureau lunch table (P1.04), the blimp (P1.07), plus the look-only views (lighthouse, Sea Lab, lobster ship). No tutorial dump: the menu is the hint.

**Path 2, "Candy first" (beach-led).** P1.03 → Eye the crabs' lunch → the clerks won't talk yet. PZ's P1.04 needs **both** a Jelly Joy **and** a lens view, so the Eye line and journal H1 (*"The clerks lunch at noon and talk at no one."*) push this player to the Watcher, and into Path 1. A beach-first player is never stuck; they have just earned the item the lunch table wants.

**Path 3, "Errands" (anyone, anytime).** The Gordo rescue (C), the beach phone hint line, overheard barks, the Sea Scorpions look-only view (needs P1.02), and the Bureau-Crab loitering warning if the player lingers by the bench (the sandcastle bureau sits 3 ft from it, PZ R1.01). These never gate anything, so a player who wants a break from the main chain always has something small and finishable.

**Convergence.** All paths meet at P1.04 (Jelly Joy + lens view) → `T_DAY1_HIGH` → the Library doorway opens → P1.05 (Eye the drawer, Mouth *"Forgive his debt"*) → `I.tide_table` → P1.06 (Form 8 with `I.tide_table` + `I.journal`) → harbour pass → `T_DAY1_DUSK` → Act 2.

**Why it is not a corridor.** The tail P1.05 → P1.06 is two gates long, and the beach **refreshes** at high tide: the first bottle (P1.08) washes in, and the blimp keeps drifting by (PZ P1.07, P1.08). So a player can wander back to the beach between gates. The difficulty curve is also what CEC asked for: P1.01 / P1.03 / lamprey rescue are single-idea and can't fail; P1.02 and P1.07 are one line / one watch; P1.04 is the first two-ingredient puzzle; P1.05 / P1.06 are the only ones that ask for a document trail.

### Verbs without a tutorial dump (all existing rules)

- **Eye:** required hotspots glow faintly under Eye; every hotspot has an Eye line (PZ §1 rule 2; STR §5 row 11).
- **Mouth:** P1.01's "tell the Watcher" is a one-line first use; P1.02 is the first item-gated line.
- **Hand:** P1.03 can't fail; P1.08 (optional) is the next Hand. After t332u the lamprey yank is the Watcher's, not a Revenant Hand. Whether the player still tips or nudges is not restated in t332u, so BAL §2.4's "Revenant cannot yank" still stands and the old nudge is neither required nor dropped.
- **Anchor:** the bench; if nothing is pending the journal says *"The tide went out and came back. It forgot why, too."* (PZ §1.3).
- **Journal:** H1 appears when a puzzle becomes active, H2 after Eye on the key hotspot (PZ §1.1). That is the whole hint system; the player never needs a menu.
- **Phone:** the free pirate hint line on the beach booth (STR §5 row 8).

---

## 3. Order-breaks and soft-locks found

1. **The Anchor shortcut skips the whole teaching layer.** PZ §1.3 lets `T_DAY1_HIGH` fire from P1.04 **or** from Anchoring at the bench. The tail P1.05 → P1.06 needs only the journal (P1.01), the high tide, and the tide table, so a player can finish Act 1 **without touching P1.02, P1.03, P1.04, P1.07, or the rescue**. Act 2 uses lens views and Hand heavily (e.g. P2.10, P2.17, P2.90), and `F_LENSES` is only recoverable by asking the Watcher later. Not a hard lock, but it defeats "easier at the start". **Fix, CEC t335u:** keep the Anchor shortcut (it protects stuck players) but it fires `T_DAY1_HIGH` only once `F_LENSES` is set (after one look through the binoculars, P1.02). Paper only; not yet in `PUZZLES.md`.
2. **Gordo rescue after dusk.** If P1.06 ends Act 1 before the rescue is done, a CORE beat could be missed (PZ rule 1: "can't miss a required event"). **Proposed:** the beach rescue stays available on the Act 1 beach until done (R1.01 is revisited in Act 2, PZ §2). I have not decided whether it must be done to get the pass; sources say it "does not open the harbour early" (BAL §2.4), so it should not gate P1.06.
3. **Gordo's shop must not look like a puzzle.** It is visible from the west beach, door locked until P1.06. Do not give the door the faint "required hotspot" glow (PZ rule 2) or players will chase it. A plain Eye line only.
4. **P1.07 is CORE in TRIM but "optional in Act 1" in PZ §3.1.** The blimp repeats every Day, so the crate code is recoverable in Act 2 (`W_CRATE`, P2.16). No soft-lock; just note that the 8 counts it as CORE.
5. **Saucer dependency, not an Act 1 puzzle.** Brautigan's 1 Dec measure (LOCK) still records leftover grounded-hull glints from the **boardwalk** (~5–6%) and **Pier 3 mid** (~8–12%). Act 1 walks the boardwalk and the Pier 3 pier, and P1.02 has a **lighthouse lens view**. If those glints survive, Act 1 would show the saucer, which the lock forbids ("not visible from the ground before that"). That is Brautigan's pending screen proposal, which still needs CEC's yes. This file does not decide it.
6. **No night, no Silversliver light.** `W_SILVERSLIVER` says "from Act 1", but Act 1 ends at Day 1 dusk (`T_DAY1_DUSK`), and the light needs a foggy night (PZ §1.3). Nothing to cut, just don't schedule one.
7. **Bureau tax warning must stay a warning.** The Revenant is not charged (BAL §2.5). The bench and the Bureau sandcastle are 3 ft apart (PZ R1.01), so the warning is the natural gag for the Anchor spot, and a Groten must never be taken during P1.04 / the Anchor shortcut.
8. **Continuity:** `dialogue/watcher.json` `w_intro_001` ("Another revenant, come up out of the fog… Tonight the count went up by one.") is a **night**, first-meeting intro, while Act 1 opens on Day 1 low tide. DL §1.1's opener (*"You again. The fog keeps lousy company."*) reads as a return line. Not edited; flagged for a dialogue pass.

---

## 4. How the Act 1 threads continue (only where sources already connect them)

- **P1.06 / harbour pass** → `T_DAY1_DUSK`, Act 2 opens; Plaza, Market, Arcade, Tavern open (STR §2 A2.0). Gordo's door unlocks (BAL §2.4; TRIM).
- **P1.01 journal / P1.02 lenses** → the clue board for the rest of the game; lens views reused in P2.10, P2.17, P2.90 (PZ §1.1, §1.6).
- **P1.04** → slang *"hard up"* (Interrogation, PZ §1.2); the lunch table is revisited in Act 2 (STR §2).
- **P1.05** → `I.groten_bookmark` → P2.05 (PZ §4); *"scuttlebutt"*; Rowena's later reveal with ≥3 `J.octo_note_*` + P1.05 done (P2.47, DL §1.3).
- **P1.07** → `J.crate_code` → the crate at P2.16 (`W_CRATE`, first Act 2 Day).
- **P1.08** → `J.octo_note_1` → the Oliver bottle thread (P2.46, P2.47).
- **Gordo** → Act 2 optional shop meet in the west yard → Act 3 optional lab-door (BAL §2.4; locked t410u).
- **Bureau-Crab tax** → Revenant immune in Act 2 → live as the Watcher in Act 3 (BAL §2.5).
- **Sea Scorpions look-only** → the Act 3 popcorn throw and gift 1 → P2.205 / optional P2.191 (BAL §2.3; TRIM t411u).
- **Saucer:** nothing in Act 1. First Lookout telescope look (Act 2, P2.94), then the Act 3 Ferris top (P2.137), then the optional gated close-up (LOCK 1–4, t424u).

---

## 5. Dialogue note (no new lines written)

Existing lines Act 1 can already use: the Watcher's *"Keep it, until some of my questions are answered."* (DL §1.1, PZ P1.01); P1.02's *"Mine. You may look; you may not keep."*; P1.03's *"I feel… adequately serene."*; P1.04's *"We'd tell you, but you didn't take a number."*; P1.06's *"Cause of death?" "Pending." "Excellent."*; Rowena's opener *"Shh. Everything here is catalogued in silence."* (DL §1.3); the beach overheards (DL §2 #1, #2, #4); the buoy lines (PZ §1.4, `[PROPOSAL]`).

Gaps where an easier Act 1 line would help (**PROPOSED placeholders only, not written, not final VO**):

- `[PROPOSED PLACEHOLDER]` the first Watcher beat that fits a Day 1 low-tide first meeting (see order-break 8).
- `[PROPOSED PLACEHOLDER]` journal H1 for the Gordo rescue, in the same dry voice as P1.01's H1.
- CEC t332u already gives the in-suit yell as *"Help!"*. Not written further.
- `[PROPOSED PLACEHOLDER]` Gordo's reaction after the rescue. No source has a line; his later meeting is the Act 2 shop, so this should stay short.
- `[PROPOSED PLACEHOLDER]` a one-line Eye hint at the lunch table that points a candy-first player back to the pier (matches P1.04 H1).

---

## 6. Open questions for CEC (real forks only)

1. **Anchor shortcut. Closed by CEC t335u (1 Dec 2026, 4:22 PM PT).** After Inspira's lean (yes, only after one binocular look) and CEC's "Then yes.": a stuck player may still skip P1.04 with Anchor at the bench, but Anchor fires `T_DAY1_HIGH` only once `F_LENSES` is set (P1.02). Candy, the crabs' talk, and the rescue can still be skipped; the binoculars cannot. See §10.
2. **Gordo rescue: answered by CEC t332u (1 Dec 2026, 4:11 PM PT).** A gull tries at first to dig at the lamprey. Gordo, through his deep-sea diving suit, yells *"Help!"*, which can then inspire the Watcher to yank the lamprey off. The gull does **not** do the yank. Throw to the seagulls remains LED t119u. Still open, not asked: whether the Watcher must already be in earshot on the beach from the start, or only after P1.01. t332u does not require P1.01 first. See §8.
3. **Old Tobias and Finkman stay out of Act 1. Closed by CEC t333u (1 Dec 2026, 4:20 PM PT, his own words):** *"Old Tobias and Finkman stay out of Act 1" yes to this.* No silent ambient either. They wait until Act 2 (Finkman at the Market P2.34; Old Tobias the Humanfish at P2.153). Tobias, the Pier 3 bench man (P2.201 / P2.208), and Tobias Wren, the young pier fisherman (DL §1.52), are different men and are also not in Act 1. The three Tobiases stay separate. PZ's Finkman beach slot on tourist Days and the earlier LED "placed Beach R1.01" do not put him on the Act 1 beach. See §9.

(Not asked, already answered: Act 1 count 8 / 39 / 18, shop door locked until P1.06, saucer lock, Valiant parked, ice cube not Act 1, structure lock.)

---

## 7. Design follows the spine (CEC t331u)

CEC t331u (1 Dec 2026, ~3:43 PM PT): once the puzzles and dialogue are sorted, the work concentrates on **character, architecture, and interior designs that match those characters, puzzles, and locations**. So design waits on this connected spine. **No design work has started or been asked for here.**

What later design work would need to match for Act 1, **from sources only**:

- **Characters:** the Watcher (R1.02, binoculars, soggy journal); Rowena (octopus) and the little crabs; the three Bureau-Crabs, the receptionist crab (Thomasina Pâris) and crab office workers; Great Gordo in a deep-sea diving suit with a lamprey on him (t332u; keep visually distinct from Rummage's diving attire and Mortimer Gorm's brass helmet, LED t119u / PZ); a beach gull trying to dig at the lamprey; the Jelly Joy crowd and tourists. (PZ R1.01–R1.04, §8; STR §3.1; LED.)
- **Places:** R1.01 Beach (bench, 2.5 ft sandcastle Bureau and lunch table, beach phone booth with dead tree, tide line, Jelly Joy drop zone, lighthouse far west); R1.02 Pier 3 end (picnic table, ladder, beams, Piers 2 and 4 visible); R1.03 Pier Library under Pier 3 (soggy shelves, returns slot, card drawer, little crabs' desks, lantern); R1.04 Bureau interior at crab scale (reception window, stamp desk, filing cabinets, typewriters, TAKE A NUMBER shell); the west-yard Emporium **exterior** (door locked, visible from the west beach). (PZ §2; STR §3; BAL §2.4.)
- **Props:** soggy journal; the Watcher's binoculars (one shared lens mask, five views plus the look-only lobster ship); Jelly Joy; the lamprey; Gordo's deep-sea diving suit, from which *"Help!"* can be heard (t332u); the library card drawer ("Salvoltarr, due Jul 30, 1822"), tide table, Groten bookmark; Form 8 and the harbour pass; the PSY-CORP bottle with stopper and note; the 1840s blimp and its window; the buoy speaker. (PZ P1.01–P1.08, §4; STR §3.)

*Paper only. No `PUZZLES.md`, repo, or game edits. Lock file and the two earlier proposal files not edited.*

---

## 8. Addendum — CEC t332u (1 Dec 2026, 4:11 PM PT, his own words)

**Lamprey beat, as he said it:** maybe the gull is trying at first to dig at the lamprey. We can hear Gordo through his deep-sea diving suit yelling *"Help!"*, which could then inspire the Watcher to yank off the lamprey.

How that sits on existing canon:

- LED t119u already has Gordo out for a deep-sea swim for candy ingredients, a lamprey attached, the Watcher yanks it, and it is thrown to the seagulls. t332u adds the **gull trying to dig first**, the **diving suit**, and the *"Help!"* that inspires the Watcher. It does not change who yanks (still the Watcher) or the throw.
- BAL §2.4's "or a nearby gull-helper beat" as an alternate *yanker* is superseded. The gull is the first try, not the rescue.
- The Revenant still cannot yank it (BAL §2.4). t332u does not repeat the tip/nudge, so that is neither confirmed as required nor dropped.
- Keep Gordo's suit distinct from Rummage (diving attire, brass helmet under his arm, PZ R2.08) and Mortimer Gorm (deep-sea diver, brass helmet, PZ). Shop Gordo later is still the tailcoat look. Design still waits (t331u).
- Staging not decided by t332u: the Watcher has to be close enough to hear the suit and do the yank. He is already on stage at the Pier 3 end (R1.02). This file does not require P1.01 first, and does not move him onto the sand.

**"I like your ideas."** Recorded as liking the Act 1 opening in this file. It did not by itself close Q1 or Q3. Those were closed separately: Q3 by t333u (§9), Q1 by t335u (§10).

Does not change CORE 8 / 39 / 18, the saucer lock, or Valiant parked. Still paper only. `PUZZLES.md`, the repo, the game, the lock file, TRIM, and BAL were not edited.

---

## 9. Addendum — CEC t333u (1 Dec 2026, 4:20 PM PT, his own words)

*"Old Tobias and Finkman stay out of Act 1" yes to this.*

Both are **not in Act 1**, including as silent ambient figures. They first appear in Act 2. CEC's "Old Tobias" is the Humanfish (P2.153), not Tobias the Pier 3 bench man (P2.201 / P2.208) and not Tobias Wren (DL §1.52). The three Tobiases stay separate; none of them appear in Act 1. This does not change their Act 2 rows, CORE 8 / 39 / 18, or the saucer lock.

Still paper only. `PUZZLES.md`, the repo, the game, the lock file, TRIM, and BAL were not edited. Q1 was later closed by t335u (§10). No Act 1 opening questions from §6 remain open.

---

## 10. Addendum — CEC t335u (1 Dec 2026, 4:22 PM PT, his own words)

On the question of whether sitting on the bench should wait until after the player has looked through the binoculars once, Inspira's thought (t334s1597) was yes: keep the stuck-player shortcut, but do not let it skip the lens, because Act 2 keeps using the binoculars. CEC: *"Then yes."*

**Rule, paper only:** Anchor at the beach bench still exists. It fires `T_DAY1_HIGH` only once `F_LENSES` is set (P1.02, one look through the Watcher's binoculars). It does not also require P1.03, P1.04, P1.07, or the Gordo rescue.

This closes Q1. Q2 was closed by t332u. Q3 was closed by t333u. Does not change CORE 8 / 39 / 18 or the saucer lock. `PUZZLES.md`, the repo, the game, the lock file, TRIM, and BAL were not edited.

---

## 11. Note — CEC t336u (1 Dec 2026, 4:50 PM PT, his own words). NOT folded into the spine.

*"There will be other characters in Act 1 that we can talk to, I imagine. For instance, characters inside the Grey Harbour Tavern, playing the Salvoltar machine in Grey Harbour Arcade, MEAT Clowns, all kinds of characters in different place."*

This is recorded as his intent. It is **not** yet a yes to open town in Act 1, and it was not applied to §§1–2. Q4 below.

**What the sources currently say.** STR progressive unlocking: "all of Act 1 on and around the beach". STR A2.0 "Into town" opens Old Quay/Plaza, Market, **Grey Harbour Arcade R2.05**, and **Grey Harbour Tavern R2.06** only after P1.06 harbour pass at `T_DAY1_DUSK`. STR Act 1 speaking NPCs ≈ 8. Act 2 ≈ 30, including Salvoltar, the cashier, and MEAT Clown.

People already written for those places, all currently Act 2:

- **Arcade R2.05:** change-booth cashier (P2.05, needs `I.groten_bookmark` from P1.05); Salvoltar the fortune machine (P2.07, costs 2 Groten or 8 GHA tokens); **Mordecai Crowley** at the machine (P2.52, tokens); ticket clerk; MEAT Clown food counter / pinball face (P2.08 bait, P2.51).
- **Tavern R2.06:** Vespera Thoms and Brandy; 5 patrons, 2 of them the canoe fishermen (P2.06 Victrola, P2.09 hire needs fortune + meat nuggets); later Mortimer Gorm (P2.76, after Rummage); Hiram and Morwenna (frog rain P2.49); Cookie in the kitchen R2.06k.
- **MEAT Clown** also at the Market (whale loaf P2.72 is later).
- Act 1 already *touches* Salvoltar without the Arcade: P1.05 is his overdue library card ("Salvoltarr, due Jul 30, 1822").

**Why opening those interiors as full Act 1 puzzle rooms would fight the easier opening.** Those beats spend Groten, tokens, the bookmark, a fortune ticket, and bait. Act 1 has almost none of that yet. It would also undo the harbour-pass gate and the "contained beach, then town" structure. CORE 8 / 39 / 18 would have to be recounted if any of those CORE Act 2 rows moved.

**Ways this could be true without dumping Act 2 on Act 1** (PROPOSED, none chosen):

- **A. Visitors on the Act 1 beach / pier, talk only.** A bartender, a MEAT Clown, or someone from the Arcade can be *on the beach* in Act 1. Short talk, no Groten, no items that skip P1.04–P1.06. Interiors still wait for the harbour pass.
- **B. Walk in, talk only.** Tavern and/or Arcade doors open in Act 1 as look-and-talk. Their puzzles (P2.05–P2.09, P2.51, P2.52, and later) stay Act 2. Hotspots for those puzzles must not glow as required in Act 1. Salvoltar can still be Mouth'd (he already has a look line) without paying.
- **C. Full town in Act 1.** Opens A2.0 early. Breaks the contained opening, the pass, and the easy curve unless those puzzles are locked behind something else anyway. Not recommended.

Does not change CORE 8 / 39 / 18, Q1–Q3 closures, or the saucer lock. Paper only. No repo or game edit.

---

## 12. Note — CEC t338u (1 Dec 2026, 5:07 PM PT, his own words). PROPOSED reading, not a new lock.

*"I figured there could be random people walking around the beach, near the docks, etc, who have bits of information to share."*

This fits the contained Act 1. It does **not** open the Tavern, the Arcade, or town (t336u §11 stays unapplied). It does not add named CORE puzzles or change 8 / 39 / 18.

**Already in the sources, so this is not a new system:**

- Baseline tourists from Act 1, a handful every 3rd Day (`W_TOURISTS_n`; Act 1 number 3 is `[PROPOSAL]`). PZ `W_TOURISTS_n`; STR tourist waves. Existing Act 1 barks: Jelly Joy tourist/local and Pier 3 (DL §2; §1.27 says the baseline keeps those).
- Townsfolk tiers (STR v34): **T0** ambient barks and pass-bys, **T1** single exchanges. All optional, no soft-locks. T2/T3 named trees are later and not Act 1.
- Act 1 already uses overheard barks (DL §2 #1, #2, #4) and the buoy.

**How I'd keep it easy and not overwhelming** (PROPOSED):

- Act 1 extras are T0/T1 only: a line or two, then they walk on. No trees, no items taken, no Groten, nothing that gates P1.04–P1.06.
- They walk the **Act 1 ground**: the beach (R1.01) and the Pier 3 end / docks you can already reach (R1.02). "Near the docks" does not unlock Piers 1, 2, 4, 5, the Market, or A2.0.
- Bits of information may *point* at what's already on the beach (the journal lump, Jelly Joy, the crabs, the Watcher, Gordo's "Help!", the blimp, the locked shop) or lightly foreshadow Act 2. They must not spoil the saucer, the Ferris, or anything the lock keeps out of Act 1.
- Named people stay as in §§1 and 9. Old Tobias the Humanfish, Tobias the bench man, Tobias Wren, and Finkman stay out (t333u; the three Tobiases stay separate). These are unnamed extras (existing rule: extras get Polyfork; named NPCs get a detailed Tripo pass). Design still waits (t331u).
- No new lines written here.

Does not change Q1–Q3 closures, CORE, or the saucer lock. Paper only. No repo or game edit.

## Addendum, CEC t356u (PROPOSED, paper only)

CEC t356u (2 Dec 2026, 11:44 AM PT; authorizing id pt356u). Interaction model, verb audit, crow rapport and Bureau forms are in `inspira_interaction_audit_PROPOSED_20261202.md`; canon answers, plaque and epilogue options are in `inspira_t356u_canon_answers_PROPOSED_20261202.md`. Where this note's body still says Eye / Mouth / Hand / Anchor, read it as: **Eye = right-click (examine / thought); Mouth = left-click an NPC (talk / topic menu); Hand = left-click a hotspot (take / use) or drag an item onto it; Anchor = left-click a rest-spot hotspot ("sit and wait")**. Nothing in the 65 CORE rows needs a redesign; six rows change how they wait.

- **Form 8 (P1.06) rewritten, crab-sized.** The Bureau is crab scale. Left-click Thomasina Pâris; drag `I.tide_table` onto her (then the journal when she asks); a clerk crab (Nipper or Pinchley) brings out a **notecard-sized** Form 8 on a tray; right-click reads it, left-click the "X" line signs it; the clerk climbs up the counter, takes the card, stamps it, and `I.harbour_pass` appears. Same beat as the crab who hands the Watcher his library late notice (`library_loop.gd`). Open canon call: the Bureau must see the Revenant for this (shell note: "the Bureau counts the people the sand forgets"); see audit §6.
- **Anchor shortcut (t335u) stays,** but as the beach bench's rest-spot hotspot ("Sit and wait"), offered only after `F_LENSES`. Same for the Anchor lines at 34, 90, 109, 117, 123, 159 and 213.
- **Tobias block (rows 60-62 and the t333u closure):** CEC says Old Tobias the Humanfish is in a **pail of water on the pier beside a bench, not on it**. All three Tobiases stay separate and out of Act 1; the built figure is hidden until `act >= 2`. See answers §2.
- **Peg:** the Tavern regular Peg is now **Andria** (not an Act 1 figure).

## Addendum, CEC t357u (PROPOSED, paper only)

CEC t357u (2 Dec 2026; authorizing ids pt357u, pt358u). Paper only. Detail: `inspira_t357u_rulings_PROPOSED_20261202.md`. Directive-vs-build audit: `inspira_directive_vs_build_PROPOSED_20261202.md`. Act 3 two-character vs Watcher-only is still open; not decided here.

- **Form 8 (P1.06) rewritten again.** Bureau-Crabs can see the Revenant. Nobody goes inside the sandcastle. A clerk leaves the notecard on the **lunch table outside, in front of the Bureau**. Drag `I.tide_table` onto the clerk (then the journal when asked); right-click the card to read, left-click the "X" to sign; the clerk takes it, stamps it, and `I.harbour_pass` is left on the table. Thomasina Pâris as receptionist, the counter, and any walk-in interior are dropped. Nipper or Pinchley does the hand-off (same idea as the late-notice crab).
- **Old Tobias / the pail:** there is only one silver pail. It stays at Pier 3, **beside** the bench (not on it), hidden until Act 2. P2.140 / CS.22 retarget here. Eight named Humanfish stay; **Brother Felix is renamed Chauncy**. Recommendation: keep eight, make the other seven smaller than Old Tobias (rulings §2). Do not show the pail in Act 1 (t333u).

## Addendum, CEC t359u (PROPOSED, paper only)

CEC t359u (3 Dec 2026, 12:59 AM PT; authorizing id pt359u). Paper only. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md`. Act 3 two-character vs Watcher-only is still open; not decided here.

- **Form 8 (P1.06):** the lunch-table flow stands, but a **receptionist** is kept. Thomasina Pâris (name already in PZ / DL / STR; reuse an existing clerk rig) exits the front door and leaves the notecard on the lunch table. Drag `I.tide_table` onto her (then the journal when asked); right-click reads, left-click the "X" signs; she takes it, stamps it, and `I.harbour_pass` is left on the table. Nobody goes inside. The office clerks remain visible from outside through the already-built open roof, doorway, and `BUREAU_Interior` mesh.
- **Old Tobias / the pail:** CEC kept all eight and the half-size seven, and asked for a slightly bigger pail. Final size: **1.26 m outer / 1.18 m inner / 0.82 m water**, still beside the Pier 3 bench, hidden until Act 2.
