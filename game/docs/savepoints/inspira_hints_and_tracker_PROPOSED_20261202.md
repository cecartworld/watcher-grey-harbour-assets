# Inspira — Hints and the journal tracker — PROPOSED, 2026-12-02

**Status: PROPOSED, paper only.** Source of the ask: CEC t347u (2 Dec 2026, 8:07 AM PT, his own words): if the player gets stuck, background characters should give very good hints on which way to go and what to do next, not direct answers; also a method to keep track of tasks done, and important things characters have asked us to do and/or told us about (he believed this was discussed before). Tracker layout closed by CEC t353u (2 Dec 2026, 8:11 AM PT, his own words): model it on *Tears of the Kingdom* — main, most important tasks needed to finish the game listed at the top, then other tasks, then side quests below; structure in tiers; fold Done / Asked of me / Told to me into those tiers (done entries struck through within each tier, plus a "Told to me" notes page). Keep it diegetic in the journal, period tone, least resistance. Three remaining forks were closed by CEC's widget answers, 2 Dec 2026, 8:17 AM PT (his own words): **Q1** two hint steps only, retire H3 (no near-answer, not even journal-only); **Q2** the pirate helpline gives T1 first, then T2 on a later call for the same row; **Q3** period Day-book labels *"What must be done."* (Main), *"Asked, and worth doing."* (Other), *"Tales and errands."* (Side), notes tab *"Told to me."* Recorded in § D and folded into the sections below. CEC t355u (2 Dec 2026, 8:20 AM PT, his own words) adds an **ambient** hint layer, recorded in § E: even after the player has already been hinted, other sources still drop nonchalant hints until the puzzle is solved, including cross-act foreshadowing.

Nothing in this file is committed, and nothing here edits the repo, the game, `PUZZLES.md`, or the Act 1–3 connection notes. No new canon names. Counts stay **8 / 39 / 18 = 65 CORE** (t414u). Period: 1840–1920 (present day about 1895). No moon logic. PSY-CORP gives hints only, never the answer.

Sister notes (read only): `inspira_act1_opening_connections_PROPOSED_20261201.md`, `inspira_act2_connections_PROPOSED_20261201.md`, `inspira_act3_connections_PROPOSED_20261202.md`.

---

## 0. What already exists (and is reused)

CEC was right: this was discussed, and a first pass is already in the design and, in part, in the build. This paper extends that work to all 65 CORE puzzles and gives the journal a clear task list. It does not invent a second hint system or a second book.

### Already canon, already discussed (16 Oct 2026 and after)

- **The soggy journal (`I.journal`).** Canon pocket item. Pickup is P1.01 (PUZZLES v17 / CEC 16–17 Oct): the Revenant spots the lump by the Pier Library ladder and tells the Watcher; the player waits while the Watcher walks over, wrings it out, reads a page, then hands it to the Revenant to carry. Trying to give it back: *"Keep it, until some of my questions are answered."* It does not count against the inventory cap. At P3.17 the Watcher gives it back as part of the lamp choice. An earlier 16 Oct memory that "the Revenant finds it and keeps it" is superseded by the walk-over pickup.
- **Journal as auto-updating clue board** (PUZZLES.md §1.1, "like the Grail Diary"): pages **Tides**, **Faces**, **Light**, **Debts**, plus a page per Act 2 thread. Every key clue or code the Revenant hears or sees is inked automatically as a `J.*` entry. Later puzzles check the entry, not an inventory slip, so codes cannot be lost. Voice: the Watcher's handwriting, dry and poetic.
- **Hint levels H1–H3** (same §1.1, as written): H1 (goal) when a puzzle becomes active; H2 (nudge) after Eye on the key hotspot, or 2 failed attempts; H3 (near-answer) after Anchoring twice, or Eyeing the journal page 3 times. Solved lines get inked over with a little sketch, so the board also works as a progress tracker. Build API: `Globals.journal_add(puzzle_id, hint_level)` and `GHJournal.add_entry` / `trigger`, saved in `Globals.watcher_flags["journal"]`. **H3 is retired** (CEC 2 Dec 2026, 8:17 AM PT): this paper uses only two steps, T1 and T2. There is no near-answer, not even a journal-only H3. `journal_add` is called with levels 1 and 2 only.
- **The journal as the to-do list** (STRUCTURE.md §7, pattern 7, *Thimbleweed Park*): "the journal acts as the to-do list (auto-updating clue board)." That is the earlier discussion CEC remembered. It was never given the three-tier adventure-log shape he asked for in t347u / t353u.
- **The pirate hint line** (STRUCTURE.md §7, pattern 8; CEC's pick, 16 Oct; already in the build). Beach booth and Pier 1 booth ring; a gritty old pirate on a crackly analogue line gives the next hint. Free; can be switched off (`grey_harbour/booth_helpline`). Voice: CEC chose **B, deep burr**, matched to the crate-code clip; 11 lines voiced. At night the beach booth still opens on the Midnight Caller's whisper before the pirate barges in; once the beach wire is cut (P2.13), only Pier 1 rings. Wrong-number call from Plume is a story beat, not a hint. **Note:** PUZZLES.md later names "the Pirate on the Moon" as the same hint voice (P2.192 reveal). That reveal is optional flavour and must not become a CORE gate (no moon logic). The line itself stays a booth you can walk to.
- **Soft hints from townsfolk** (CEC 16 Oct; `soft_hints.json`, status **PLACEHOLDER, CEC to approve**). Townsfolk nudge gently and indirectly toward the same next goal the booth pirate would name. About 1 in 3 talks swaps usual chatter for a soft hint. Kinds already in the file: crab, librarian, townsfolk, patron, market. Ten goals only, all early-game (`lookout_key`, `lookout_open`, `crate_code`, `sirena_receipt`, `bureau_shell_note`, four slang/lamp/booth rows).
- **T0 / T1 extras** (CEC t338u, Act 1 note §12; extended in Act 2 §5 and Act 3 §5). Random beach and dock people with bits of information. T0 ambient barks and pass-bys, T1 single exchanges. A line or two that points at an open thread; they never take items and never gate a CORE row. Act 1: R1.01 and R1.02 only. **Terrific Lynn** (Tavern, CEC canon 23 Oct) is already a dedicated hint source: each Day she has one story "keyed to the player's furthest open thread (least-resistance hint, never the answer, always where to look)."
- **Fair-hint rule already in PUZZLES:** every required solution is hinted at least twice — once in the world (Eye, an overheard line) and once in the journal. No pixel hunts.

### Already in the game code (origin/main; read only)

- `game/game/journal/journal.gd` (`GHJournal`): entries + `hints` dict; `journal_add` keeps the highest level; write-in toast *"~ Written in the Journal: … ~"*.
- `game/game/journal/journal_entries.json`: 15 `J.*` rows (crate code, lamp number, three Sirena lyrics, four slang words, bureau shell note, Plume / Lookout / stairs, Rummage's ship). Pages already used: Debts, Light, Tides, Faces.
- `game/game/journal/journal_page.gd` (`GHJournalPage`): placeholder parchment spread, script-drawn, no textures; lists inked entries by the four pages; title "The Watcher's Journal." Arthur's hand-drawn page art is the intended swap. The inventory item script is still a Popochiu stub (`E.command_fallback()`); the page is previewed in `tests/preview_journal.gd`. Tests in `tests/test_journal.gd` already cover entry triggers, the crate lock, slang, and hint-level max.
- `game/game/npc/booth_helpline.gd` (`GHBoothHelpline`): rings every 150–240 s, **twice as fast if no new journal entry for 240 s** (`STALL_S`). That is the existing stuck-state clock. `hint_for_progress` speaks the first unsolved row of `helpline_lines.json` (9 hint rows + `all_done`; Lookout rows still PLACEHOLDER).
- `game/game/npc/soft_hints.json` + `npc_hooks.gd`: soft-hint hook already wired to the same progress table as the pirate. Acts 1–2: NPCs talk past the Revenant (overhear → may ink a `J.*` entry). Act 3: they address the Watcher.
- `game/game/npc/npc_lines.json`: Bureau-Crabs (Nipper, Pinchley, Carapace, Hermitage, Scuttle) and Finkman, plus patron/clown defaults. Townsfolk lines also come from `assets/townsfolk_v6/personalities.json`.

### What is not yet there

- H3 was defined in PUZZLES.md §1.1, but **zero H3 lines were ever written** in the puzzle tables (197 H1 lines, 18 H2 lines, 0 H3), and **none will be** (CEC 8:17 AM PT: retire H3, no near-answer, not even journal-only). Spoken and journal hints use T1 and T2 only. A few existing H1s walk too close to the answer; those are flagged in the table below and rewritten.
- The helpline and soft-hint tables cover only the early openers, not all 65 CORE chains.
- The journal UI lists clue pages. It does not yet list tasks in Main / Other / Side tiers, and it does not strike through finished work.
- `journal_add` is implemented and tested, but nothing in play calls it yet except the test.

### A naming clarification

**H1–H3 in PUZZLES.md** are the old hint *levels* on a puzzle row (goal / nudge / near-answer). **H3 is retired** (CEC 8:17 AM PT). **H1–H67 in DIALOGUE_LORE.md §1A** are *Grey Harbour Times* headlines (a newspaper system, `W_PAPER_n`). Those headlines can lightly foreshadow or react; they are not the hint table and are not this tracker's task list. This paper uses only **T1 / T2** for spoken and journal nudges (direction, then stronger) so the two "H" lists do not collide, and so no third, near-answer step exists.

---

## A. Hint system

### A.1 Principles

1. **Two tiers, never the answer.** T1 is direction: a place, a person, a time of day, or a thing already in the room. T2 is stronger: what to pay attention to, or which tool or habit to try, still short of the verb-plus-object solution. Nobody says "Hand the Jelly Joy onto the scientist's tray" or "Dial 43 from the Pier 1 booth."
2. **PSY-CORP gives hints only.** Scientists, the blimp clerk, Jelly Joy, neon jars and buoy announcements may point. They never hand over a CORE solve.
3. **No moon logic, in hints or in gates.** Optional Moon-line flavour (Lynn's story, the Pirate on the Moon reveal) may colour a pirate joke. It must not be required to get a CORE hint, and no CORE hint sends the player to the Moon.
4. **Reuse speakers.** Named NPCs, T0/T1 extras, Lynn, the booth pirate, and (in Act 3) the Revenant as counsel. No new canon names. Extras stay Polyfork; named people stay on their existing models.
5. **Least resistance.** Same progress table for pirate, soft hints, journal T1/T2, and the Main tier of the tracker. One "current CORE chain" at a time, with several chains allowed to be open (existing design rule: a stuck player can switch threads).
6. **Diegetic and period.** Hints are speech or ink, 1840–1920 harbour English, dry or salty, never modern UI chrome ("quest marker," "objective complete").
7. **Ambient is a separate layer** (CEC t355u, § E). Stuck-clock T1/T2 is help when the player is stuck. Ambient barks and rumours keep going, even after a T1 or T2 has already been given, until the puzzle's solve flag is set.

### A.2 When a hint is allowed (stuck-state)

Story time stays milestone-based (PUZZLES §1.3: no real-time clocks for tides and Days). The booth already uses a real-time stall, approved and built, and this paper keeps it.

A CORE row is **open** once its gate-in flags are set and its solve flag is not.

A row is **stuck** when it is open and either:

- no new journal entry and no new CORE solve flag for **240 s of play** (the existing `STALL_S`), or
- the player has **failed twice** on that row's key hotspot (the existing H2 trigger).

Then:

- **T1** may be spoken by a background character in a room that belongs to that chain, or written in the journal, or given by the pirate on the first answered ring for that stuck row.
- **T2** only after T1 for that row has already been delivered, and the player is still stuck (another 240 s, or two more failed attempts). The pirate's **later call on the same unsolved row is T2** (CEC 8:17 AM PT, Q2). Same table, same off-switch. Existing voiced T1 lines stay; T2 is a sibling clip, voiced later.
- About **1 in 3** talks/overhears with a hint-capable extra may swap in a T1/T2 line (existing `soft_chance`). They do not follow the player and do not interrupt walking. The pirate is the only one who rings you.
- The pirate off-switch stays. Soft hints can use the same setting, so a player who wants no help gets silence from both.
- Optional and parked rows (P2.207 is parked, t420u) never enter the stuck table for v1.

**H3 is retired** (CEC 8:17 AM PT, Q1). Two hint steps only. It was "near-answer" and was never written; it will not be added as a journal-only last resort either. T1 maps to old H1, T2 to old H2. `journal_add(id, 1|2)` stays; level 3 is not used, in speech or in the journal.

This stuck-clock layer is not the only talk in the harbour. **Ambient** rumours (CEC t355u) are independent of the 240 s stall and of whether T1/T2 already fired; see § E.

### A.3 Who speaks, where, per act

Acts 1–2: the player is the Revenant, whom almost nobody can see. Background "talk" is **overheard** (they talk past you, or to each other). The Watcher, and only the Watcher, can be Mouth-ed directly. Soft hints in Acts 1–2 are therefore scraps of gossip, not advice addressed to a ghost.

Act 3: the player is the Watcher. Extras may address him (existing `act3` lines already say "Watcher"). The Revenant is counsel only: he may point, he may not act.

**Act 1** (R1.01 beach, R1.02 Pier 3 end / docks only — t338u). Speakers: T0/T1 beach and dock extras already on those rooms (baseline tourists, beach gulls as flavour only, dockers chorus); Bureau-Crabs at the lunch table (Nipper, Pinchley, Carapace, Hermitage, Scuttle) for P1.04 / Form 8 direction; the Octopus Librarian (Rowena, once the Library is open) for P1.05; the Watcher himself, if asked, for the journal lump and the lenses. The beach booth pirate is the fallback. Gordo yells *"Help!"* — that shout *is* the lamprey beat's world hint; extras may only glance that way, they do not spoil the yank.

**Act 2** (once the harbour pass is in hand). Speakers by room, all existing:

| Room | Hint-capable speakers (reuse only) |
|---|---|
| R1.01 Beach | tourists, scientists (hint only), Echo diggers at night, Bureau-Crabs, Finkman on tourist Days (direction, never a sale as the answer) |
| R1.02 Pier 3 | the Watcher (lenses, lamp count), Tobias the bench man (T1, optional flavour), dockers |
| R1.03 Library | Rowena, little crabs |
| R1.04 Bureau | Thomasina Pâris, clerks |
| R2.03 Market | merchants, Alistair, Pages at the Lief table, market chorus; Finkman on Market Day |
| R2.04 Plaza | Pip Doyle (T1), crows as flavour, Ingrid (optional), Magpie Moss at dusk |
| R2.05 Arcade | change-booth cashier, Salvoltar (as a machine: a ticket, not a lecture) |
| R2.06 Tavern | **Terrific Lynn** (daily story = T1/T2 for the furthest open thread); patrons Ned Barrow, Barnaby, Andria, Harold, Old Crowther, Hob, Tam; Vespera / Brandy as flavour; Hiram and Morwenna once their thread is open |
| R2.01 Pier 1 | pier fishermen, the booth pirate, Amos Crane / Tobias Wren (T0/T1) |
| R2.10 Lookout | Vane (after the stairs are open) |
| R2.11 / R2.12 cave | Selkie (her own beats); no random extras in the inner dark |
| R2.08 whale | Rummage (his own beats) |
| R2.09 light | Hawthorne (his own beats) |
| Any booth | the pirate, fallback |

**Act 3.** Speakers: the Revenant (counsel, first choice when he is in the room); Magpie Moss (the 41st lamp, he already says it will not take a flame); Mr. Corbie the night sweeper (one rumour a night; Library or Alley); the Wheelman (the Pier 4 ride); the Sea Scorpions fisherman (the popcorn throw); Lynn if the Tavern is still open; Ingrid; the Stork mailman; Alistair / Curio seller / Finkman's night cart as flavour; T0 crabs addressing "Watcher." The Pier 1 pirate line still works as fallback (the beach booth only if the wire was spliced). The Revenant does not give the lamp-choice answer; that is the player's.

### A.4 Hint table — all 65 CORE

Wording is **placeholder, period voice**, for CEC to approve or cut. Where PUZZLES already has an H1/H2 that is directional and not the answer, that text is reused and marked **(existing)**. Rewrites are marked **(softened)** or **(new)**. T2 is blank in the sources for most rows; those are new. P2.207 is listed because it is in the 39, but it stays **parked** — no spoken delivery in v1.

Stuck flags in the last column are the existing gate-out / journal id the progress table should watch (the pirate's `until`). Temporary ids for the two CORE beats that have no `PUZZLES.md` number are written as labels only; this paper does not assign new puzzle ids.

#### Act 1 — 8 CORE

| # | Id | T1 (direction) | T2 (stronger, never the answer) | Until / room speakers |
|---|---|---|---|---|
| 1 | P1.01 | Something of mine drowned by the Library. It still talks in ink. **(existing)** | Wet pages keep secrets badly. **(existing)** He will fetch what a ghost cannot lift. **(new, second clause)** | `I.journal`. R1.02 extras + the Watcher. Pirate fallback. |
| 2 | P1.02 | My eyes stay with me. Stand close and borrow the view. **(existing)** | Ask him, when you have the book in your pocket. He raises the glasses; he does not lend them. **(new)** | `F_LENSES`. The Watcher, R1.02. |
| 3 | P1.03 | PSY-CORP is raining sweets again. Joy, they call it. Sedation, the tide calls it. **(existing)** | The crowd is greedy and brief. A sweet left on the sand is still a sweet. **(new)** | `I.jelly_joy`. R1.01 tourists / gulls as flavour. |
| 4 | P1.04 | The clerks lunch at noon and talk at no one. **(existing)** | Even bureaucrats have a sweet tooth. **(existing)** | `J.slang_hard_up` / P1.04. Crabs, beach extras. |
| 5 | P1.05 | She'll lend the sea to anyone who pays their debts. **(existing)** | Someone mechanical owes her a lifetime. **(existing)** | `J.slang_scuttlebutt` / `I.tide_table`. Librarian, under-pier extras once high tide has opened the door. |
| 6 | P1.06 | Nobody leaves the beach without a form. The sand insists. **(existing)** | Take what the sea lent you, and the book, into the Bureau. They stamp what is written. **(new)** | `I.harbour_pass`. Crabs, receptionist. |
| 7 | P1.07 | A man in the airship window is writing a number very carefully. People only do that with secrets. **(existing)** | Watch the window, not the balloon. **(existing)** | `J.crate_code`. Beach/pier extras; the Watcher's lenses. |
| 8 | Gordo lamprey *(no id)* | A man in a diving-suit is shouting on the sand. Even the gulls have noticed. **(new)** | The Watcher has hands. The fellow in the suit does not, just now. **(new)** | Rescue done. R1.01 extras glance; they do not describe the yank. |

#### Act 2 — 39 CORE

| # | Id | T1 (direction) | T2 (stronger, never the answer) | Until / room speakers |
|---|---|---|---|---|
| 1 | P2.01 | A clerk's wife went for a walk on the pier. The pier came back alone. **(existing)** | The widower at the lunch table will talk, if you let him. Shells have a way of being worn. **(new)** | topic Juniper. Crabs, beach extras, Lynn. |
| 2 | P2.02 | A man enjoying lunch rather too much. **(existing)** | Landlubbers dine on the pier as if the harbour were a canteen. Watch his plate, and his ankle. **(new)** | `F_ANKLET_SEEN`. R1.02 extras; scientists hint only. |
| 3 | P2.03 | Juniper wore shells on her ankle. That man's plate had shells. Oh. **(existing)** | PSY-CORP builds calm. Let him have a taste of it. **(existing)** | `I.shell_anklet`. Same room. |
| 4 | P2.04 | Grief is a form, too. Somebody has to stamp it. **(existing)** | The Bureau files the missing as neatly as the living. Take her keepsake to the desk. **(new)** | `I.canoe_permit`. Bureau clerks. |
| 5 | P2.06 | The Tavern keeps a box of songs. One of them belongs to the light. **(softened;** old H1 named the lighthouse too plainly)** | The bartender hums it when he wipes the third glass. **(existing)** | slang *splice* / daily Groten. Lynn, patrons, Barnacle/Vespera as flavour. |
| 6 | P2.07 | Salvoltar sees nothing and says everything. Two Groten makes him chatty. **(existing)** | Tokens will do, if your pockets are all arcade. **(new)** | `I.fortune_ticket`. Arcade cashier, market extras pointing at the machine. |
| 7 | P2.09 | The two at the hearth hire out at dawn, if you can feed a boat and show them luck. **(softened;** old H1 "Give them a sign and a snack" was very close)** | They will not row on an empty promise, nor on an empty stomach. **(new)** | `F_FISHERMEN_HIRED`. Hiram, Morwenna, Lynn, Cookie as flavour. |
| 8 | P2.10 | The light blinks like it's counting something. Count with it. **(existing)** | Night, and the Watcher's glasses. Write what it tallies. **(new)** | `J.lamp_number`. The Watcher, pier extras, pirate. |
| 9 | P2.11 | Someone shivers in the beach booth, whispering to nobody. Or to somebody very far away. **(existing)** | A sweet slid where a door will not open has calmed worse nerves. **(new)** | P2.11 topic. Night extras; do not name the Caller. |
| 10 | P2.12 | After midnight the hoods dig. They aren't burying anything. They're looking. **(existing)** | They talk straight only to folk who talk like the harbour. **(new)** | wire found. Night beach; lead digger. |
| 11 | P2.13 | The beach line is cut. The pier still has a voice. **(existing)** | Tomorrow night they will stand around the dead booth. Listen, don't interrupt. **(new)** | CS.04 / beach line dead. |
| 12 | P2.14 | Every lighthouse has a number. The light has been telling me. **(existing)** | The Pier 1 booth still reaches the lamp, if you know what to ask it. **(new;** does not give 43)** | `W_FOG_LIFT`. Pier 1 fishermen, pirate. |
| 13 | P2.16 | PSY-CORP's Sea Lab dropped something. Its lock wants a number already written down. **(softened;** old H1 said "the number from the window")** | The book already holds what the window wrote. The crate will not argue with ink. **(new;** no digits)** | crate open. Beach extras, dockers, Times hawker as flavour (headline H1 is reactive, not a hint). |
| 14 | P2.17 | The Watcher sees further than he lets on. Ask him to look again. **(existing)** | There are ships, and labs, and a balloon with a room inside. One figurehead may be familiar later. **(new)** | `J.rummage_ship` (after P2.21). The Watcher. |
| 15 | P2.19 | The seahorse has something to say, under the crust. **(existing)** | PSY-CORP's poison would eat anything. Even tarnish. **(existing)** | `J.inscription`. Beach extras. |
| 16 | P2.20 | A permit, two anglers and a clear dawn. **(existing)** | When all three keys are in hand, the slipway is just a slipway. Wait for morning. **(new)** | `W_WHALE`. Hiram, Morwenna, dockers. |
| 17 | P2.21 | A man lives in the whale with a wooden leg and very particular tastes. **(existing)** | Walk in when the mouth is open. He keeps house, after a fashion. **(new)** | met Rummage. (World hint; no extra needed inside.) |
| 18 | P2.22 | He trades only in one-of-a-kinds. What do I have that nobody else does? **(existing)** | A jar, a picture, or a bounty — one is enough. He will not take two. **(new)** | `I.lighthouse_key`. Rummage. |
| 19 | P2.23 | He answers exactly what you ask. Ask exactly. **(existing)** | What you have written in the book is the only question worth a precise answer. **(new)** | his Act 3 clues. Rummage. |
| 20 | P2.25 | The light's keeper locked himself out. He'd like a call. **(existing)** | The note on the door is not a riddle. It is an apology with a number on it. **(new)** | `F_NOTE_READ`. Lighthouse Beach extras. |
| 21 | P2.18 | Found: one key. Owed: one phone call. **(existing)** | Pier 1, and the number the door already told you. **(new)** | Hawthorne agrees to meet. Pirate, pier fishermen. |
| 22 | P2.71 | The light's keeper wants a handshake. Mine go through people. **(existing)** | The Watcher can row a key. Ask him, once you have met the bride in the cave. **(new;** CEC Q3 gate)** | Watcher at R2.09. The Watcher, Selkie as flavour after P2.40. |
| 23 | P2.26 | The lighthouse key came from inside a whale. Naturally. **(existing)** | Let the Watcher do the handing-over. Then the lamp has a keeper again. **(new)** | `set_act(3)`. Hawthorne, the Watcher. |
| 24 | P2.35 | There's a lookout up the rock wall. Someone chained the stairs. **(existing)** | A salesman rang the wrong booth about a shanty. His brother on the Market keeps more than lanterns. **(new;** Plume errand, CEC Q1)** | `lookout_open` / stairs unchained. Alistair, market extras, pirate (existing Lookout rows). |
| 25 | P2.42 | A man alone at the top of the stairs, talking to his flag. He has a brother. **(softened;** old H1 named the Market)** | The lantern is given at the Lookout, not at the stall. Hang it where a brother would see it. **(new;** CEC Q1)** | lantern lit / telescope permission. Vane, Alistair. |
| 26 | P2.36 | From up here you see who goes where. The Watcher goes somewhere. **(existing)** | Dusk, and the glass. Blankets have a destination. **(new)** | `J.watcher_supplies`. Vane. |
| 27 | P2.94 | The beach shows bushes. The roof shows what's behind them. **(existing)** | A coin in the telescope buys a look. The first look at the sky is the one that matters. **(new;** saucer lock, no name for the craft)** | first views logged. Vane. |
| 28 | P2.37 | The blankets went into the green. Not every bush is the right one. **(new;** no PUZZLES H-line)** | What the telescope saw, or what the Lookout told, will pick a path from the rest. **(new)** | `cave_path_open`. Cliff-path extras only; no spoilers of Selkie. |
| 29 | P2.38 | The cave keeps a hallway of old fire. Walk where the torches still remember. **(new)** | The inner dark wants a lamp the Watcher already carries. **(new)** | hallway / lace. (Object beat; Revenant counsel later if replayed in memory only.) |
| 30 | P2.39 | Three men from the sea are going booth to booth, talking like a committee. **(new)** | Do not stop them. Listen. They will name the wrong singer. **(new)** | `J.siren_buoy`. Market extras, merchants. |
| 31 | P2.40 | The hole in the cliff is a house. Someone in it has been waiting to be asked her name. **(new)** | She is not the buoy. Ask her plainly. **(new)** | `F_SELKIE_KNOWN`. Selkie. |
| 32 | P2.97 | She has made a home of a hole. Everything in it is pointing somewhere. **(existing)** | Walls worry. Look at what she looks at. **(new)** | `selkie_room_seen`. Selkie. |
| 33 | P2.98 | The noise comes from the dark side of the cave. **(existing)** | She will ask the man with a body, not the man without one. Stand him in her doorway. **(new;** set-point switch, t342u)** | `selkie_wall_worry`. Selkie, the Watcher. |
| 34 | P2.77 | Free tonic for tired nerves, from a man who never turns his back on his crate. **(existing)** | Watch the silent one beside the stand. He counts what the Professor does not. **(new)** | `I.liquid_lief`. Market extras, Pages as flavour. |
| 35 | P2.79 | The hoods know a way that is only a way, if you have watched them long enough. **(softened;** old H1 listed the turns)** | After the pier, the second torch is not decoration. **(new;** still not a route list)** | hideout path. Echoes as flavour, not a map. |
| 36 | P2.99 | The Echoes keep spare robes. Cults need laundry. **(existing)** | The cold at the dark door is not yours. Send the Watcher in; wait. **(new;** set-point switch, t342u)** | `I.echo_robe`. The Watcher; Revenant turns back. |
| 37 | P2.197 | Feed the crows and they'll remember you. Crows always pay their debts. **(existing)** | Cookie has seeds, if you can spare a token or four. Three Days is a habit, not a trick. **(new)** | `crows_taught`. Plaza, Cookie, Magpie Moss as flavour. |
| 38 | P2.228 | Kindness to the flock is noticed. Meanness also. **(new;** PZ hint column was empty)** | They will keep a count, quietly, as the town does. **(new)** | `corvid_kin`. Plaza crows, Old Hoodie as flavour. |
| 39 | P2.207 | *Parked (t420u). No spoken T1/T2 in v1. Existing H1 ("Ask Wren and Vane when the silver ones come…") is held with the beat.* | — | not built. |

#### Act 3 — 18 CORE

All T1/T2 below are **(new)** unless noted. Old PUZZLES "hint" cells for Act 3 were split-tags (R/W), not sentences; t345u made the Watcher the actor and the Revenant counsel only.

| # | Id | T1 (direction) | T2 (stronger, never the answer) | Until / speakers |
|---|---|---|---|---|
| 1 | P3.01 | The lamp is lit. The night has started without asking us. | Stand in the beam a moment. The beach will send something back. | `A3_NIGHT`. Hawthorne; Revenant counsel. |
| 2 | P3.02 | The surf is delivering letters again. Some are still in the water. | Wet paper wants a careful hand. An oar at the slip will do for the ones that will not come. | messenger photos. Beach extras; Revenant may point, not float. |
| 3 | P3.03 | The keeper keeps a book as well as a lamp. One line is not in his usual hand. | A chipped lens makes small writing tall. Read it beside what Rummage already told you, if he told you. | `J.logbook_maker`. Hawthorne; Revenant counsel. |
| 4 | P3.04 | The Library keeps late hours for those who knock as if they meant it. | She is inside. The latch is hers. There is no after-hours key. | `library_night_open`. Rowena; Corbie may nod toward the under-pier. |
| 5 | P3.05 | In the back carrel a page is still wet. The hand looks like a future you. | The loupe, or the spare lens. Something has rolled under the desk. | `J.note30_hand`. Revenant counsel; Rowena will not read it aloud. |
| 6 | P3.07 | Forty lamps take a flame. One in the Alley does not. Moss has said so for years. | Your own lamp has been into caves. An ember will travel if you carry it. | `lamp41_lit`. **Moss** (he already says this); Corbie; Revenant counsel (he does not carry the ember). |
| 7 | P3.08 | Under Pier 2, at the late hour, something is being sung. | A ladder, or the grating. Stay long enough to hear it through. | `heard_pale_song`. Revenant counsel; night extras on the pier. |
| 8 | P3.09 | The black water under the pier holds more than the song. | Look in, not away. An older woman is looking back. | `J.older_reflection`. Revenant may report as counsel (existing DL line); the Watcher looks. |
| 9 | P3.11 | At midnight the ledgers close and the walking begins. | Follow the line that forms on Pier 3. The first faces are the ones that count. | `procession_on`. Nimbus as flavour; extras step aside. |
| 10 | P3.11b | The far beach will not come to you. A boat at the Boathouse still knows the way. | The pin, the slip, and the two errands on this side first — the red booth and the trees. If the wheel has already shown you the hollow, or if the hour is late enough, the water will take you. | `crossing_done`. Revenant counsel (he does not nudge the pin); dockers. |
| 11 | P3.12 | A booth is ringing at an hour when booths should sleep. | Answer. Then look up with your own glasses. The colour of the other booth matters. | `J.red_booth_voice`. Pirate may admit the line is crowded; he will not describe the sky booth. |
| 12 | P3.13 | The Woods will take one question tonight. | Ask who keeps the keeper. Stay for the answer. | `J.woods_last`. Revenant counsel; Corbie may nod at the Alley mouth. |
| 13 | P3.15 | A man in a grey fedora has a sentence to finish. He wants you still. | Stand. Do not hurry him. A rose belongs in this hour, if you have one, or if the Widow does. | `sentence_finished`. The Fedora; the Widow as flavour; Revenant counsel. |
| 14 | P3.16 | The rose is opening. The groyne has a bell that has always been there. | Ring it. The rest is theirs to walk. | `tide_right`. Revenant counsel (he does not tip the bell); the Widow. |
| 15 | P3.17 | The lamp room is waiting for a choice, and for a book to go home. | Give him back what he kept for you. Then decide whether he rests or stays. Do not ask anyone else to decide it. | `revenant_rest` / `revenant_stay`. The Revenant will not hint which. |
| 16 | P3.18 | The gallery remembers every ending you have earned. | Choose from what is unlocked. The sentence, if you finished it, has a coda of its own. | Ending n. No hint names an unseen ending. |
| 17 | P2.137 | Higher than the pier, lower than the cliff. **(existing)** | The Pier 4 wheel, at the top. Look past the lighthouse, into the trees. The first look is free. **(new;** one wheel only, t344u)** | `ferris_saucer_spot`. The Wheelman; Revenant counsel (unseen in the seat). |
| 18 | Sea Scorpions throw *(no id)* | The lobster ship on the middle pier is still keeping late company. | You already have something salty in your pocket. They have been waiting on a throw, not a speech. | `I.copper_wire`. The Sea Scorpions fisherman; he may hint hunger, not the gift. |

### A.5 Data shape (for the build, not built here)

Extend `helpline_lines.json` and `soft_hints.json` so each open CORE row has `t1` and `t2` text, an `until` flag, and a list of `kinds` / rooms. The pirate and the extras share that table. **Pirate delivery (CEC 8:17 AM PT, Q2):** the first answered hint-call for an unsolved row is `t1`; a later call for the same unsolved row is `t2`. Track which tier was last spoken per row. Existing early-game pirate lines stay as the T1 clips (already approved and voiced); T2 siblings and new rows wait for voicing. Soft-hint status stays **PLACEHOLDER** until CEC approves this paper's wording.

Lynn's daily story uses the same table (furthest open Main-tier row, T1, or T2 if she already told T1 yesterday). That daily story is the stuck-layer. Her ordinary T0 barks may also carry **ambient** rumours (§ E), which are a different, lighter line and do not replace the daily story.

A separate ambient pool (unsolved CORE flags, no stall gate) is specified in § E.

---

## B. Tracker — the Day-book (t353u)

### B.1 Least resistance

Do not invent a second item or a modern quest log. The tracker **is the soggy journal**.

- **Acts 1–2.** The Revenant carries `I.journal` (canon: "Keep it, until some of my questions are answered."). The UI title stays **The Watcher's Journal**. A small subtitle in his hand may read, once, *"Held for him, until the questions are done."* No new object, no new canon name.
- **Act 3.** At `Globals.set_act(3)` the same `I.journal` moves into the Watcher's pocket (he must have it to give back at P3.17). Title unchanged. After P3.17 the give-back is a cutscene; the ending gallery can still show a memory of the pages if needed for Ending 6's empty-book image, without a second inventory item.

Arthur's parchment spread (`GHJournalPage`) is the surface. Add a **front Day-book spread** (the task list) and keep a **notes spread** behind it (the existing clue board). Inventory click should open the journal once the stub is hooked (Watcher's lane).

### B.2 Tiers (CEC t353u: like *Tears of the Kingdom*)

One list, top to bottom, in the Watcher's hand:

Printed labels are locked (CEC 8:17 AM PT, Q3), in the Watcher's hand, not the modern words Main / Other / Side:

1. **What must be done.** (Main) — the CORE chain for the current act, the tasks needed to finish the game. Several of these rows may be open at once (Threads A/B/C in Act 2; the night's parallel beats in Act 3). The open rows sit at the top. A short act header in ink: *"First Day, the beach."* / *"The harbour, until the lamp is given back."* / *"The night of the lamp."*
2. **Asked, and worth doing.** (Other) — character requests and optional work that is still story-relevant: ending keys, Plume's message, Rummage's specific questions, Magdalene's report, the Widow's rose if taken early, the optional Act 2 feeders that enrich Act 3, Selkie's scraping if you leave and come back, crow kinship, and so on. These are not required for Ending 1 + the coda, but they matter.
3. **Tales and errands.** (Side) — optional flavour: T2/T3 townsfolk trees, Arcade one-ofs, Humanfish feedings, tourist Polaroids, Times misprints, Lynn's Moon rumour, parked or later-update beats. Never required.

Parked P2.207 does not appear on Main in v1.

### B.3 How Done / Asked of me / Told to me fold in

CEC t347u wanted three piles of information. t353u says not to make them three competing lists on top of the TOTK tiers. Fold them in as follows:

- **Asked of me** is the wording of the task itself, in the tier it belongs to, written when the ask happens. Example, Main: *"The Watcher asked me to keep this book until some of his questions are answered."* Example, Other: *"A salesman named Plume asked that the lookout man be told he rang about a shanty."*
- **Done** is not a separate dump at the bottom. When the solve flag fires, the line in its tier is **struck through** (a thin ink stroke, period; later, the little sketch already promised in §1.1 can sit in the margin). Struck lines stay in their tier, under the open ones, so the player can see what the act has already accomplished without leaving the page. At act-end (existing bottleneck / inventory cull), the finished Main block can close with a short inked rule and the next act's header, the way a day-book turns a page — not a wipe.
- **Told to me** is the **notes page**: the existing Tides / Faces / Light / Debts (and Act 2 thread pages) behind the Day-book. Codes, slang, lyrics, inscriptions, overheard facts. This is already how `journal_entries.json` works. A tab or a turned page, labelled in his hand *"Told to me,"* reaches those four pages. No fifth book.

Opening the journal lands on the Day-book (the list you need when you are stuck). The notes page is one turn away (the facts you have been told).

### B.4 How a line is added or struck (existing flags)

Add nothing that cannot be keyed to a flag or `J.*` trigger already in the notes or in `journal_entries.json`. Shape:

```
id, tier (main|other|side), text, add_on (flag or trigger), done_on (flag or entry), act, puzzle
```

Store beside the existing `watcher_flags["journal"]` (for example `journal.tasks[]`), same save path. No second save blob.

**Main lines (illustrative, not a second canon list).** Wording is placeholder.

| Task (Asked / Main) | add_on | done_on (struck) |
|---|---|---|
| Keep this book until his questions are answered. | P1.01 / `I.journal` | P3.17 give-back (then the line itself becomes the ending beat) |
| Borrow the Watcher's view. | `I.journal` | `F_LENSES` |
| Share a sweet with the clerks, and hear them. | `I.jelly_joy` or P1.03 | P1.04 |
| See about the overdue card under the pier. | `T_DAY1_HIGH` | P1.05 |
| Get a form to leave the sand. | `I.tide_table` | `I.harbour_pass` |
| Read what the airship window is writing. | `F_LENSES` | `J.crate_code` |
| Help the man in the diving-suit. | Gordo's *"Help!"* | lamprey off |
| Hear out the widower. | Act 2 start | P2.01 |
| See about the shells on a landlubber's ankle. | `F_ANKLET_SEEN` | `I.shell_anklet` / P2.04 permit |
| Hire two anglers for a dawn crossing. | `I.fortune_ticket` | `F_FISHERMEN_HIRED` |
| Count the lamp at night. | Act 2 night | `J.lamp_number` |
| Learn why the hoods dig, and who the pier still reaches. | `T_NIGHT` | `W_FOG_LIFT` (P2.14) |
| Open what the Sea Lab dropped. | `W_CRATE` | P2.16 |
| Go out at dawn, walk into the whale, and bargain for a key. | KEYS A+B+C | `I.lighthouse_key` |
| Telephone the locked keeper, and have the Watcher row the key. | `F_NOTE_READ` + key + `F_SELKIE_KNOWN` | P2.26 / `set_act(3)` |
| Unchain the Lookout; see that a brother gets his lantern. | Plume entry or Alistair's key | P2.42 |
| Find which bush hides a door, and meet the bride. | supplies or telescope | `F_SELKIE_KNOWN` |
| Learn what scrapes behind her wall. | `selkie_room_seen` | `selkie_wall_worry` (P2.98) |
| Follow the hoods' other way, as the Watcher. | hideout path + worry | `I.echo_robe` (P2.99) |
| Teach the crows a habit. | Cookie seeds / tokens | `crows_taught` / `corvid_kin` |
| *(Act 3 Main, in night order)* Tend the lamp's night: messengers, the log, the Library desk, the 41st lamp, the song and the reflection, the procession, the red booth, the Woods' question, the crossing, the sentence and the bell, then the choice. | `A3_NIGHT` and each row's gate-in | each row's gate-out, struck as it lands |
| Ride the Pier 4 wheel and look at the top. | `A3_NIGHT` | `ferris_saucer_spot` |
| Call on the lobster ship. | `A3_NIGHT` | popcorn throw done |

**Other tasks** add when a character asks, or when an optional but story-relevant thread opens (Magdalene's interviews, the rose taken early, Rummage told about his ship, the Echo ledger word, specs/loupe paths, the beach-wire splice). Struck when their enricher flag is set. They never block Main.

**Side quests** add from T2/T3 and OPTIONAL-LORE row opens (Lynn's moon rumour `J.moon_rumour`, tourist Polaroids, Humanfish, claw one-ofs, etc.). Struck on their own flags.

**Told to me (notes page)** already adds via `GHJournal.trigger` / `add_entry`. Do not duplicate those sentences onto the Day-book; a Main line may say *"the number is in the book"* without reprinting 7-3-1-8.

When a Main row is struck, any T1/T2 journal hint lines for that puzzle are inked over (existing §1.1 sketch rule). The pirate's `until` is the same `done_on`.

### B.5 Diegetic tone

- Page titles in his hand: *"Day-book."* and the notes tab *"Told to me."* Not "Quests," "Objectives," or "Main Story."
- Tier names, locked (CEC 8:17 AM PT, Q3): *"What must be done."* / *"Asked, and worth doing."* / *"Tales and errands."* Those are the words on the page. Main / Other / Side remain design shorthand only.
- Struck-through ink, not a green tick. A small sketch in the margin when art arrives (existing promise).
- The write-in toast can gain one sister line for tasks: *"~ Set down in the Day-book: … ~"* without replacing the clue toast.

---

## C. Build handoff (when CEC says to commit; not now)

Paper only until CEC's own words authorize a commit. No lane starts from this file alone.

### Watcher — systems

1. Hook `I.journal` (inventory click) to `GHJournalPage`; stop using `command_fallback`.
2. Day-book spread: printed tiers *"What must be done."* / *"Asked, and worth doing."* / *"Tales and errands."* (CEC 8:17 AM PT, Q3). Open rows on top, struck rows beneath in the same tier, act headers. Do not print the words Main, Other, or Side on the page.
3. Task records in `watcher_flags["journal"]` (add_on / done_on); strike on existing CORE and optional flags.
4. Move `I.journal` to the Watcher at `set_act(3)`; give-back remains P3.17.
5. Call `journal_add(puzzle_id, 1|2)` from the stuck rules in A.2. Do **not** implement level 3. H3 is retired, including any journal-only near-answer (CEC 8:17 AM PT, Q1).
6. Extend `helpline_lines.json` and `hint_for_progress` to the full CORE `until` table (T1/T2). The first answered hint-call for an unsolved row is T1; a later call on the same unsolved row is T2 (CEC 8:17 AM PT, Q2). Persist last-spoken tier per row. Keep the 240 s stall, the off-switch, the Caller cut-in, and the Plume story call.
7. Extend `soft_hints.json` + `npc_hooks.gd` to the same table and kinds; keep the 1-in-3 chance for **stuck-layer** T1/T2; Acts 1–2 overheard, Act 3 addressed to the Watcher. Do not let that 1-in-3 swallow the ambient pool in § E.
8. Lynn's daily story reads the same furthest-open Main row (stuck-layer). Her other barks may carry ambient rumours.
9. Revenant counsel lines in Act 3 (point, do not act), keyed to the open Main row in the room. Counsel is stuck-layer; he is not required to also be an ambient rumour source.
10. Tests: extend `test_journal.gd` and `test_booth_helpline.gd` for period-label tiers, strike-through, T1 then T2 on a later pirate call for the same row, no level-3 / H3 path, and "no hint on parked P2.207."
11. **Ambient bark pool (CEC t355u, § E).** Keyed on unsolved CORE `done_on` flags, not on the 240 s stall and not on whether T1/T2 was already delivered. Keep playing until the flag is set, then drop that row. Rotate lines so the same bark does not repeat back-to-back (cycle the pool; a line may return only after the others have been heard). Act 1 ambient stays on R1.01 / R1.02 only (no Pier 1 speakers in Act 1). No saucer name, and no Ferris-as-vantage reveal, in Act 1. No ambient for parked P2.207 in v1. The pirate off-switch does not silence ambient (world texture, not the helpline). Cross-act seeds may play in earlier acts for later unsolved CORE rows. Tests: ambient still fires after T1 was given; stops after solve; rotation; Act 1 geography and saucer-lock checks.

### Arthur — UI art

1. Hand-drawn parchment for the Day-book spread, labels locked (CEC 8:17 AM PT, Q3): left *"What must be done."*; right *"Asked, and worth doing."*, then *"Tales and errands."* Wet-ink and salt-stain matching the soggy journal. Do not print Main / Other / Side.
2. Notes tab labelled *"Told to me."*: keep or finish the four pages (Tides, Faces, Light, Debts) as the clue board; a turned-page or ribbon tab between Day-book and notes.
3. Struck-through handwriting; later, small margin sketches on solved Main rows (existing §1.1).
4. Write-in toast treatment, if the current script-drawn label should become art.
5. Journal inventory icon already exists (`journal_icon.png`); only revisit if the wet-book read is off.
6. No new character portraits for the ambient layer (CEC t355u). Speakers already have models. If a Times foreshadow headline from the § E table needs a board or box, use the existing newspaper boxes; no new prop.

### Dali — characters / lines

1. No new names. Voice the new soft-hint and counsel lines in existing mouths (Lynn, crabs, Rowena, T0/T1 extras on the rooms in A.3, Moss, Corbie, Wheelman, Sea Scorpions fisherman, Act 3 Revenant counsel).
2. Approve-or-revise the T1/T2 placeholders in A.4 before voicing. Early pirate T1 lines already approved and recorded stay. Write and schedule T2 sibling clips for those rows, and for new rows, so a later call can step up (CEC 8:17 AM PT, Q2). No H3 / near-answer lines, even as unused copy (Q1).
3. Act 1 extras stay on R1.01 / R1.02 only (t338u). They point, they do not gate. Act 1 ambient and foreshadow barks use those rooms only (CEC's Pier 1 example is honoured on the Act 1 docks; Pier 1 speakers begin at A2.0).
4. Keep "never the answer" in every new line pass.
5. **Ambient / foreshadow lines (CEC t355u, § E).** Write the placeholder barks for existing mouths only (extras, Lynn's T0, named NPCs, existing Times foreshadow headlines where noted). Nonchalant and offhand: never the answer; never T2 strength for a current-act puzzle. At least two rotating lines where the table lists a pool. Cross-act seeds for all 18 Act 3 CORE beats, as in § E. Stop writing a row once its solve flag would have dropped it.

### Brautigan — places / props

1. No new rooms. Confirm the two booths remain reachable for the pirate fallback (Pier 1 always; beach booth until the wire is cut, and again in Act 3 only if spliced).
2. Journal pickup staging at the Library ladder is already canon (P1.01); no second prop.
3. Tide-bell, Boathouse pin, Pier 4 wheel and other Act 3 props stay on the Act 3 builders' checklist; this paper adds no extra scenery.

### What this paper does not do

Walkers' epilogue lines, endings text, the Widow's late husband's name, and the band's Act 3 payoff remain unwritten (as in the Act 3 note). Optional hint lines for non-CORE rows can be filled later from the same T1/T2 rules. P2.207 stays parked, including no v1 ambient.

---

## D. Addendum — CEC widget answers, 2 Dec 2026, 8:17 AM PT (his own words)

t353u had already closed the tracker layout (Main / Other / Side as structure, strike-through in place, a "Told to me" notes page, diegetic journal). The three remaining forks are now closed as follows. Folded into §0, A.2, A.5, B.2, B.5, and the builders' checklist in § C.

| Pick | CEC's answer | What it locks |
|---|---|---|
| **Q1** | Two hint steps only; retire H3 (no near-answer, not even journal-only) | Spoken and journal hints are T1 (direction) and T2 (stronger) only. `journal_add` uses levels 1 and 2. No H3 copy, no last-resort near-answer in the book. |
| **Q2** | The pirate helpline gives T1 first, then T2 on a later call for the same row | First answered hint-call on an unsolved row is T1; a later call on that same unsolved row is T2. Existing voiced T1 clips stay; T2 siblings are new work. Off-switch unchanged. |
| **Q3** | Period Day-book labels: *"What must be done"* (Main), *"Asked, and worth doing"* (Other), *"Tales and errands"* (Side), notes tab *"Told to me"* | Those are the words on the page, in the Watcher's hand. Main / Other / Side remain design shorthand only. |

A pre-picks copy of this note was saved at `/tmp/hints_pre_picks.bak` before this addendum was folded in.

No repo, game, `PUZZLES.md` or Act-note edits were made for this paper. Nothing is committed.

## E. Addendum — CEC t355u, 2 Dec 2026, 8:20 AM PT (his own words)

*"In other words, even if The Player has already been hinted to, we will still hear nonchalant hints from those other sources until those puzzles are solved. (For instance a character on Pier 1 in Act 1, might foreshadow a puzzle/event that happens on Pier 4 in Act 3.)"*

This is a second hint layer, **ambient**, beside the stuck-clock T1/T2 in § A.2. It does not replace the pirate, the journal T1/T2, or Lynn's daily story. Folded into A.1, A.2, A.5, and the builders' checklist in § C. A pre-ambient copy of this note was saved at `/tmp/hints_pre_ambient.bak`.

### E.1 Rules

- **Independent of the stuck clock.** Ambient barks may play whether or not the 240 s stall has fired, and whether or not a T1 or T2 (pirate, journal, extra, or Lynn's daily story) has already been given for that row.
- **Stop when it's done.** A row leaves the ambient pool the moment its solve flag / `done_on` is set. No lingering "you should still…" after the beat is finished.
- **Any unsolved CORE** may be rumoured, including later-act beats (cross-act foreshadowing). Optional and parked rows do not enter the v1 pool. P2.207 stays silent.
- **Speakers:** existing T0/T1 extras, Lynn's ordinary barks (not her daily stuck-story), named NPCs in their rooms, and existing Times foreshadow headlines where a headline already points that way. No new canon names. The booth pirate stays on the stuck-layer (T1 then T2); he is not an ambient speaker. The Revenant's Act 3 counsel stays stuck-layer too.
- **Nonchalant, never the answer.** Ambient is weaker and more offhand than T1: a glance, a rumour, a joke, a complaint. It must never reach T2 strength for a **current-act** puzzle (no "pay attention to the tray" while you are still on that Act 2 beat). A cross-act seed may name a later place or person more clearly — that is the point of foreshadowing — but it still never states the verb-plus-object solution, and it never spoils a locked reveal.
- **Rotate.** Each speaker on a row has a small pool (at least two lines where the table lists a pool). Do not play the same line twice in a row from that speaker. Cycle the pool; a line may return only after the others have been heard.
- **Acts 1–2 overheard, Act 3 addressed** (same as other background talk). Ambient never gates a CORE row and never takes an item.
- **The pirate off-switch does not silence ambient.** Ambient is harbour texture. A player who turns off the helpline still hears the town.

### E.2 Cross-act foreshadowing, and one Act 1 correction

CEC's example is the rule: an earlier-act speaker may seed a later-act puzzle or event. Every Act 3 CORE beat gets at least one such seed in Act 1 or Act 2 (table E.3).

Two existing locks still apply, so the example is honoured in spirit, not as a literal Act 1 visit to Pier 1:

- **Act 1 ground is R1.01 and R1.02 only** (t338u). Piers 1, 2, 4 and 5 open at A2.0. There is no Act 1 character *on* Pier 1. Act 1 seeds come from the beach and the Pier 3 docks, sometimes looking toward the far piers. Pier 1 speakers pick the rumour up once Act 2 begins.
- **Act 1 must not spoil the saucer or the Ferris reveal** (t338u; saucer lock t420u / t424u). Act 1 may rumour a fair, or canvas going up on the far T-head. It must not name the craft, the wooded hollow, or that a wheel will be a vantage for a later look. The covered-wheel tease already planned for Act 2 on Pier 4 is the stronger mid-game seed. The word "Ferris" and the saucer stay out of Act 1.

No moon logic: seeds may mention the lamp, a booth, or a rumour. They must not require the player to watch the Moon, and they must not make the Moon telephone a CORE gate.

### E.3 Table — Act 3 CORE, seeded in Act 1 or Act 2

One foreshadow (or an existing line already in the sources) per Act 3 CORE beat. Gists are placeholders, period voice, for Dali to write and rotate. "Until" is the same solve flag as the Main-tier row.

| Id | Ambient speaker(s) + room + act | Placeholder bark gist |
|---|---|---|
| P3.01 | Act 1 docker, R1.02, looking west at the dark light; Act 2 tavern patron (Ned Barrow or Lynn T0) | *"It hasn't spoken in years. I'll believe in mornings when that lamp is lit again."* / *"Hawthorne will have his light, when he has his key. Not before."* |
| P3.02 | Act 1 beach tourist or docker, R1.01 tide line; Act 2 same beach at dusk | *"Paper boats come in on the late tide, some with pictures in them. Kids' toys, or a kind of letter."* / *"If one sticks in the surf, leave it. Or don't. The sea repeats itself."* |
| P3.03 | Act 2 worm-digging fisherman, R2.09; or a Pier 3 docker in Act 1, of the keeper | *"The keeper keeps two books: the lamp and the log. One of them is in a hand I don't know."* / *"Men who live by a light write things down. Eventually someone reads them."* |
| P3.04 | Act 1 little crab or Rowena (once the Library is open), R1.03; Act 1 tourist on R1.02 pointing under the pier | *"She stays late, when the tide is high. Knock as if you mean it."* / *"The octopus reads after the lamps are out, they say."* |
| P3.05 | Act 2 Rowena or a little crab, R1.03 back of the Library | *"A desk in the back stays wet, no matter the blotter."* / *"Someone has been writing in a book that isn't due yet. I don't shelve wet pages."* (No "future you.") |
| P3.07 | Act 2 **Magpie Moss**, dusk route Plaza → pier (existing T0: *"Forty-one lamps. Forty, some nights. The forty-first won't take a flame."*); **Mrs. Grackle** at the window (existing: *"You missed one."*) | Keep and rotate those; add one more: *"I light, you wander. One of them will not have me."* |
| P3.08 | Act 2 Pier 2 loader or fisherman, R2.13; Act 1 docker on R1.02, hearing toward mid-harbour | *"There's singing under the boards after the stalls close. Not the buoy. Lower."* / *"Pier 2 hums at a late hour. I don't go under to find out."* |
| P3.09 | Act 2 tavern, Lynn T0 or a patron; Act 2 under-pier flavour if someone passes the grating | *"The Widow walks the black water under the market pier, they say. Don't look in if you owe her nothing."* / *"Some reflections are older than the face that makes them."* |
| P3.11 | Act 2 night extra or Mr. Corbie, R1.02 / town; Nimbus as flavour (do not force a talk) | *"When the ledgers close at midnight, some of us walk."* / *"There's a line that forms on Pier 3, once a night, and it isn't for the ferry."* |
| P3.11b | Act 2 docker at the west slips or Boathouse; Act 1 R1.02 glance toward the last pier | *"There's a boat they keep for the keeper's beach, if anyone would draw the pin."* / *"The far beach will not come to you. The slipway still knows the way."* |
| P3.12 | Act 2 Pier 1 fisherman (Amos Crane or a booth loiterer), R2.01; Act 2 Lynn T0 (not her Moon-telephone story as a CORE seed) | *"Sometimes the Pier 1 bell answers a bell that isn't here."* / *"Two booths of a colour, they say, and only one on the pier."* (No sky-craft, no Moon line required.) |
| P3.13 | Act 2 Alley walker or Magpie Moss, R2.14; existing Times foreshadow H35–H37 may sit in a newspaper box | *"The trees will take a question, if you have one worth asking."* / *"Who keeps the keeper? That's woods talk. I don't go in."* |
| P3.15 | Act 2 Plaza or tavern T0, of a man in a grey fedora; T3 Fedora chain stays optional and must not become the seed's gate | *"A grey hat at the far beach, talking to men who don't answer."* / *"He has a sentence to finish, they say. He likes you still when he says it."* |
| P3.16 | Act 2 Ingrid (optional presence) or a lighthouse-beach fisherman, R2.09; tavern talk of the Widow's rose | *"There's a bell on the groyne at the light that nobody rings."* / *"When a black rose opens, someone has to tell the tide."* |
| P3.17 | Act 1, after P1.01, a beach extra on R1.02 who saw the book change hands; Act 2 the same | *"He'll want that book back, when the night's done."* / *"Keep it, he said. Until the questions are answered. That's a kind of promise."* |
| P3.18 | Act 2 Hawthorne (if met) or a tavern quiet line; keep it from naming endings | *"Every keeper leaves a last look on the glass, they say."* / *"The lamp room remembers more than one night. You choose which one to keep."* |
| P2.137 | **Act 1:** unnamed docker, **R1.02** (not Pier 1), looking toward the far T-head. **Act 2:** Pier 1 or Pier 4 extra; the existing **covered-wheel tease** on Pier 4 | Act 1: *"They're dressing the far T-head for a fair. Something tall under a canvas."* / *"Walk it when they let you. I wouldn't stare through the cloth."* Act 2: *"The cover comes off the copper wheel at night, they say. First look from the top is free, if you can sit still."* No saucer, no hollow, no "past the lighthouse" in Act 1. |
| Sea Scorpions throw *(no id)* | Act 1: look-only lens mention already exists; a beach extra on R1.01. Act 2: MiddlePier docker, not a talk with the fisherman that gates the throw | *"The lobster men on the middle pier keep late company. They've been expecting a visitor with something salty."* / *"Those Scorpions wait on a throw, not a speech."* |

### E.4 Table — Act 1 and Act 2 CORE, current-act ambient

Same columns. These are nonchalant rumours about **unsolved current-act** CORE rows: lighter than T1, never T2. They continue after a stuck hint has already been given, and they stop when the row is solved. Act 1 speakers stay on R1.01 / R1.02 (and R1.03 / R1.04 once those interiors are open). Gists are placeholders; rotate at least two lines per listed speaker.

| Id | Ambient speaker(s) + room + act | Placeholder bark gist |
|---|---|---|
| P1.01 | Act 1 docker or tourist, R1.02, by the Library ladder | *"Something of the Watcher's came in with the tide, by the ladder. Sodden, but it still looks like a book."* / *"I'd tell him, if I were a man who talks to that coat."* |
| P1.02 | Act 1 tourist, R1.02, watching the Watcher | *"He never lends those glasses. Stand close and you might borrow the view."* / *"Whatever he sees, he keeps the seeing to himself."* |
| P1.03 | Act 1 tourist / local, R1.01 (existing Jelly Joy bark can sit in this pool) | *"PSY-CORP is raining sweets again. Don't ask why."* / *"The crowd is greedier than the gulls. There's always one left in the sand."* |
| P1.04 | Act 1 beach extra, away from the lunch table, R1.01 | *"The clerks lunch at noon and talk at no one — except when they do."* / *"Take a number, or a sweet. They respect one of those."* (No "put it on the tray.") |
| P1.05 | Act 1 docker, R1.02, of the under-pier; or a little crab once the door is open | *"There's a library under the market pier, if the tide will let you in."* / *"Someone mechanical owes her a book, and has done for a lifetime."* |
| P1.06 | Act 1 crab at the Bureau door, or a tourist stopped at the sand, R1.01 / R1.04 | *"Nobody leaves the beach without a form. The sand insists."* / *"They stamp what is written. Bring writing."* |
| P1.07 | Act 1 tourist, R1.01 or R1.02, squinting at the blimp | *"A man in that window writes as if the air could keep a secret."* / *"I'd watch the glass, not the balloon. It comes back."* (No digits.) |
| Gordo lamprey *(no id)* | Act 1 beach extra, R1.01, after the shout, until the yank is done | *"A man in a diving-suit is making a fuss on the sand. Even the gulls have an opinion."* / *"I wouldn't put my hands in that. Someone with hands might."* (No yank instructions.) |
| P2.01 | Act 2 crab or beach extra, R1.01 lunch table | *"A clerk's wife went for a walk on the pier. The pier came back alone."* / *"He'll talk about her, if you let the lunch get cold."* |
| P2.02 | Act 2 pier extra, R1.02, of the picnic scientist | *"Landlubbers dine as if the harbour were a canteen. Watch how much he enjoys it."* / *"That one's ankle is overdressed for a picnic."* |
| P2.03 | Act 2 same room, only while the anklet is still on him | *"Shells have a way of being worn. And of being missed."* / *"PSY-CORP builds calm. Some men have too little of it, and some too much."* (No "put a sweet on the tray.") |
| P2.04 | Act 2 Bureau clerk or receptionist flavour, R1.04 | *"Grief is a form, too. Somebody has to stamp it."* / *"We file the missing as neatly as the living, if you bring us a keepsake."* |
| P2.06 | Act 2 tavern T0 (Barnaby, Ned Barrow, Lynn T0), R2.06 | *"The box of songs has one that belongs to the light. He hums it into the glassware."* / *"Wrong verse and you're washing. I forget which is which."* (Do not name the track.) |
| P2.07 | Act 2 Arcade loiterer or cashier flavour, R2.05 | *"The purple machine talks if you feed it. Two Groten, or a handful of tokens."* / *"Salvoltar sees nothing and says everything."* |
| P2.09 | Act 2 tavern extra, not a walkthrough for Hiram and Morwenna | *"Those two at the hearth hire out at dawn, when the luck and the lunch are both in order."* / *"A boat wants a sign and a supper. I wouldn't say more; they can hear."* |
| P2.10 | Act 2 pier extra, R1.02, at dusk | *"The light blinks like it's keeping a tab. Someone ought to count with it, some night."* / *"Write what it tallies, if you can stay awake."* (No "43.") |
| P2.11 | Act 2 night beach extra, R1.01, of the shaking booth | *"Someone shivers in the beach booth, talking to nobody in particular."* / *"A closed door can still be kind, if you slide a kindness under it."* (No Caller name.) |
| P2.12 | Act 2 late-night beach extra, at a distance from the dig | *"After midnight the hoods dig. They aren't burying. They're looking."* / *"They talk straight only to folk who talk like the harbour."* |
| P2.13 | Act 2 next-night beach or pier extra | *"The beach line is dead. The pier still has a voice, they say."* / *"Tomorrow they'll stand around that booth as if it were a grave."* |
| P2.14 | Act 2 Pier 1 loiterer, R2.01 | *"The lamp has been telling its number for years. The Pier 1 booth still reaches it."* / *"If you know what to ask a telephone, a light might answer."* (No digits.) |
| P2.16 | Act 2 dockers, R1.01, of the washed-up crate; Times H1 may follow the opening, not precede it | *"PSY-CORP dropped something that wants a number already written down."* / *"The book, if you have one, is harder to lose than a scrap of paper."* (No digits.) |
| P2.17 | Act 2 extra near the Watcher, R1.02 | *"He sees further than he lets on. Ask him to look again, now the harbour's open."* / *"Ships, and a balloon with a room in it, and a lab you can't visit. Plenty to stare at."* |
| P2.19 | Act 2 beach extra, R1.01, of the seahorse | *"The seahorse has something under the crust, if you've a way of cleaning copper."* / *"What the lab bottles eat, they eat thoroughly. Even tarnish."* |
| P2.20 | Act 2 slipway docker, R2.02, once any of the three keys is in play | *"A permit, two anglers, and a clear dawn. That's a crossing, not a rumour."* / *"The mouth out there opens for men who have done their paperwork."* |
| P2.21 | Act 2 pier extra, after the whale is seen | *"A man lives in that whale, they say, with a wooden leg and particular tastes."* / *"Walk in when the mouth is a door. I wouldn't, myself."* |
| P2.22 | Act 2 same, after Rummage is known | *"He trades only in one-of-a-kinds. I haven't got one. Perhaps you have."* / *"A jar, a picture, a bounty — he'll name his price in rarities."* (No "give him X.") |
| P2.23 | Act 2 tavern or pier, of the whale-man | *"He answers exactly what you ask, and nothing you didn't."* / *"Men like that are a waste of small talk, and a treasure if you've written something down."* |
| P2.25 | Act 2 lighthouse-beach fisherman, R2.09, of the locked door | *"The light's keeper locked himself out. He'd like a call, not a crowd."* / *"The note on the door is an apology, not a riddle."* |
| P2.18 | Act 2 Pier 1 extra, once the key exists | *"Found: one key. Owed: one telephone call, from this booth, if I'm any judge."* / *"Hawthorne's the sort who answers if you ring him like a neighbour."* |
| P2.71 | Act 2 pier extra, once Selkie is known and the key is in hand | *"The keeper wants a handshake. Ghosts go through people. The Watcher doesn't."* / *"Someone with a body will have to row that key."* |
| P2.26 | Act 2 R2.09 extra, once the meeting is set | *"Let the living hand the key to the living. Then the lamp has a keeper again."* / *"I wouldn't watch too close. It's a private sort of return."* |
| P2.35 | Act 2 market extra or Stair Alley passer, of the chain | *"Someone chained the cliff stairs. Brothers do that, or men who don't want visitors."* / *"A salesman was asking after the lookout. Messages have a way of climbing."* |
| P2.42 | Act 2 Lookout or market flavour, once the stairs are a problem | *"A man talks to his flag at the top. His brother is the lantern sort."* / *"Lights between brothers don't start at the stall. They start where they can be seen."* |
| P2.36 | Act 2 Vane-adjacent extra, or a Lookout crow as flavour only | *"From up here you see who goes where, at dusk especially."* / *"The Watcher carries blankets like a man with a door to find."* |
| P2.94 | Act 2 Lookout visitor flavour (after Vane is receiving) | *"A coin in the glass buys a look. The first look at the sky is the one people remember."* / *"The roof sees behind the bushes. The beach only sees bushes."* (No saucer.) |
| P2.37 | Act 2 cliff-path extra, once supplies or the telescope have hinted a door | *"The blankets went into the green. Not every bush is the right one."* / *"I'd trust a glass over a guess, if I had a glass."* |
| P2.38 | Act 2 only as a rumour at the cave mouth, not a map | *"The cave keeps a hallway of old fire, they say."* / *"The inner dark wants a lamp that has already been somewhere."* |
| P2.39 | Act 2 market extra, R2.03, while the three are walking | *"Three men from the sea, booth to booth, talking like a committee."* / *"Don't stop them. They'll name the wrong singer, and go on."* |
| P2.40 | Act 2 cliff or market, once the hallway is known | *"The hole in the cliff is a house. Someone in it has a name, if you ask."* / *"She is not the buoy. People will tell you otherwise."* |
| P2.97 | Act 2, after the room can be entered, a quiet line from Selkie's doorway flavour (not Selkie giving her own T2) | *"She has made a home of a hole. Everything in it is pointing somewhere."* / *"Walls worry, in a place like that."* |
| P2.98 | Act 2 town or pier extra, once the room has been seen | *"The noise comes from the dark side of the cave, they say. She'll want a man with a body to hear it."* / *"Take the Watcher to a door that asked for him."* |
| P2.77 | Act 2 market extra, R2.03, of the Lief table | *"Free tonic for tired nerves, from a man who never turns his back on his crate."* / *"Watch the silent one. He counts what the Professor does not."* |
| P2.79 | Act 2 market or cave-path extra, after the stand has been watched | *"The hoods know a way that is only a way, if you've watched them long enough."* / *"A second torch is sometimes a door."* (No turn list.) |
| P2.99 | Act 2, once the path is known, a town night extra | *"The Echoes keep spare robes. Cults need laundry."* / *"The cold at that dark door isn't yours. Send someone it might be."* |
| P2.197 | Act 2 Plaza extra or Cookie flavour, R2.04 / kitchen door | *"Feed the crows and they'll remember you. They pay their debts, in their way."* / *"Cookie has seeds, if you've tokens to spare. Three Days is a habit."* |
| P2.228 | Act 2 Plaza T0, of the flock | *"Kindness to the flock is noticed. Meanness also."* / *"They keep a count, quietly, as the town does."* |
| P2.207 | — | **Parked (t420u). No v1 ambient.** |

Times headlines that already foreshadow (H12, H35–H37, and others in DIALOGUE_LORE §1A) may remain in their newspaper boxes as written; they are part of this ambient layer when their trigger is a foreshadow, not a reactive "already happened" notice. This paper does not add new headline ids.

Placeholder wording in both tables is for CEC to cut or keep, and for Dali to write in full. No repo, game, `PUZZLES.md` or Act-note edits were made for this addendum. Nothing is committed.

## Addendum, CEC t356u (PROPOSED, paper only)

CEC t356u (2 Dec 2026, 11:44 AM PT; authorizing id pt356u). Interaction model, verb audit, crow rapport and Bureau forms are in `inspira_interaction_audit_PROPOSED_20261202.md`; canon answers, plaque and epilogue options are in `inspira_t356u_canon_answers_PROPOSED_20261202.md`. Where this note's body still says Eye / Mouth / Hand / Anchor, read it as: **Eye = right-click (examine / thought); Mouth = left-click an NPC (talk / topic menu); Hand = left-click a hotspot (take / use) or drag an item onto it; Anchor = left-click a rest-spot hotspot ("sit and wait")**. Nothing in the 65 CORE rows needs a redesign; six rows change how they wait.

- **Hint triggers:** any trigger worded "Eye the X" becomes "right-click X"; "Anchor" triggers (P2.12, P2.20, P2.36, P2.77, P3.08, P3.15) become "left-click a rest spot / hold the listen". Hint text itself is unchanged, T1 / T2 only.
- **Form 8 / Form 12** hint triggers read the card flow (clerk brings a notecard; sign it).
- **Peg is Andria** (done above). "Pip Doyle" stays as written; the eel twin is "Pip (the twin)".
- **Slang hints:** P2.12's slang word is proposed as "pipe down" (answers §3b); the day-book "Told to me" tier shows it once the Caller says it in P2.11.

## Addendum, CEC t357u (PROPOSED, paper only)

CEC t357u (2 Dec 2026; authorizing ids pt357u, pt358u). Paper only. Detail: `inspira_t357u_rulings_PROPOSED_20261202.md`. Directive-vs-build audit: `inspira_directive_vs_build_PROPOSED_20261202.md`. Act 3 two-character vs Watcher-only is still open; not decided here.

- **Andria** is a pot-girl, heard only (kitchen door). She is not a seated regular. Hint lines can stay as voice-from-the-kitchen.
- **Form 8 / Form 12** hint triggers: the card is left on the **lunch table** outside the Bureau, not at an interior counter. No receptionist.
- **Ishmael Klimson** (was Marlow / Marlowe) if he appears in a T0 hint.
- **Chauncy** (Humanfish; was Brother Felix) if an eel secret is hinted.

## Addendum, CEC t359u (PROPOSED, paper only)

CEC t359u (3 Dec 2026, 12:59 AM PT; authorizing id pt359u). Paper only. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md`. Act 3 two-character vs Watcher-only is still open; not decided here.

- **Form 8 / Form 12** hint triggers: the card is still left on the **lunch table** outside the Bureau. A receptionist (Thomasina Pâris) now brings it out through the front door and sets it on the table. The t357u "No receptionist" line is retired. Speakers on R1.04 / the lunch table can mention her; nobody is sent *inside* the sandcastle. Where a T1 still says "into the Bureau," read it as "to the lunch table in front of the Bureau."
- **Chauncy** and the eight Humanfish in the slightly larger Pier 3 pail are unchanged as hint subjects (eel secrets only).
