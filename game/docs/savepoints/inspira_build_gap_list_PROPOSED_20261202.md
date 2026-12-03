# Inspira — Build gap list, Acts 1–3 (people, places, things) — PROPOSED, 2026-12-02

**Status: PROPOSED, paper only. UPDATED 3 Dec 2026 after CEC t359u (authorizing id pt359u): half-size seven Humanfish in a slightly larger Pier 3 pail (1.26 / 1.18 / 0.82 m); Bureau-crab receptionist (Thomasina) delivers the notecard out the front door to the lunch table; no interior room; reuse existing clerk rig, open roof, doorway and lunch route. Earlier t357u / t356u updates kept.** Detail: `inspira_t359u_rulings_PROPOSED_20261203.md`, `inspira_t357u_rulings_PROPOSED_20261202.md`, `inspira_interaction_audit_PROPOSED_20261202.md` and `inspira_t356u_canon_answers_PROPOSED_20261202.md`. Ask: CEC t355u (2 Dec 2026, 8:20 AM PT, his own words): *"What people, places and things still need to be built, in order to serve the story/puzzles? Give me a detailed list, for Act 1, 2 and 3, and then the builders can start on filling in the blanks."* I made no repo, game, `PUZZLES.md`, lock-file or Act-note edits, and committed nothing. No new canon names, ids or lines are added here. Every "what's needed" line is a build ask taken from rows that already exist.

**What I checked it against (all read only):**
- The game code on `origin/main` `95889cd`. I extracted its text files only (`.gd/.json/.tscn/.cfg/.md`) to `/workspace/inspira-gaplist/main` and grepped them. I also read GLB node names from the working-tree copies of `town.glb` and `harbour-world-v6.glb`.
- The open PR branches (#1, #4, #5, #12–#15, #17, #22–#26) and the `wgh-*` worktrees, via `git log`/`git diff --stat` only.
- The `/workspace/harbour-finish` model folders and `tripo-refs/act1-3-roster.md`.
- The Act 1 / Act 2 / wheel-retarget / Act 3 notes (including the Act 3 §13 BUILD HANDOFF) and the hints and tracker note. Another worker was editing the hints note, so I only read it.

I checked out nothing and changed no git state.

**Rules kept:** 8 / 39 / 18 = 65 CORE. 1840–1920. PSY-CORP is hints and pressure only. No moon logic. The three Tobiases are separate people. The MiddlePier Ferris is CUT (PR #25), and the Pier 4 wheel is the only one. Valiant / P2.207 stay parked (counted, not built). The saucer lock holds. In Act 2 the player switches to the Watcher only at P2.98 and P2.99. Act 3 is Watcher-only. Gordo and Flabberghast have no puzzle id.

**Status words:**
- **BUILT**: exists on `origin/main` and works for the row today.
- **PARTIAL**: exists but needs a change. That can be placeholder lines, the wrong spot, a missing hook or gate, a model that isn't placed, or work that is only on an open PR.
- **MISSING**: not on main and not on any branch I found.
- **unverified**: I couldn't confirm it from the code. It's written next to the status.

**Owner lanes:**
- **Dali**: characters (bodies, looks, lines/voices in their mouths).
- **Brautigan**: places and puzzle props (rooms, hotspots, doors, paths).
- **Arthur**: art, scenes and UI (cutscenes, icons, journal art, FX).
- **Watcher**: systems, flags, audio (logic, gates, clocks, hint engine, sound).

The first lane named is the owner and the one counted. A lane in brackets helps.

---

## 0. Summary

### What I found, in one paragraph

The *world* is far along: the beach, five piers, the Bureau exterior and crabs, the Library shell, the Arcade, Tavern and Times interiors, the Lookout and its telescope, the Lief stand, the Halt, the lighthouse exterior and peninsula, and the Pier 4 wheel ride. The *puzzle chain* mostly isn't wired yet. Only about a dozen CORE rows have working code: P1.07, P2.16, P2.35, P2.77 (with P2.78 folded), P2.94, #17 Ferris, and the parts of P1.02 / P1.04 / P2.10 / P3.02. Nearly every CORE puzzle item (`I.*`) is missing. Of the 15 inventory items on main, only `I.journal`, `I.jelly_joy`, `I.neon_jar`, `I.lookout_key` and `I.liquid_lief` belong to a CORE chain. These systems don't exist yet:
- the tide / Day-milestone clock (`T_*`, `W_*`)
- the rest-spot "wait" hotspots (replaces the Anchor verb) and the context-click hover-label system
- act / area gating
- the Act 3 hour clock (`A3_NIGHT`, 21:00–02:00)
- the Day-book tracker tiers

The biggest people gaps are Hawthorne, Rummage, Selkie (modelled but not placed), the whole Act 3 cast (Widow / Pale Child, Grey Fedora, Moss, Nimbus as a walker), and the Tavern's Vespera, Brandy, Hiram and Morwenna.

### Counts (MISSING / PARTIAL / BUILT)

| Act | MISSING | PARTIAL | BUILT | Total |
|---|---|---|---|---|
| Shared (all acts) | 6 | 5 | 3 | 14 |
| Act 1 (8 CORE) | 14 | 17 | 14 | 45 |
| Act 2 (39 CORE + ending feeders) | 45 | 36 | 26 | 107 |
| Act 3 (18 CORE + key optionals) | 34 | 20 | 7 | 61 |
| **All** | **99** | **78** | **50** | **227** |

| Lane | MISSING | PARTIAL | BUILT |
|---|---|---|---|
| Dali (characters) | 18 | 28 | 10 |
| Brautigan (places / props) | 17 | 20 | 18 |
| Arthur (art / scenes / UI) | 5 | 0 | 1 |
| Watcher (systems / flags / audio) | 59 | 30 | 21 |

Arthur's own count is small because most of his work rides as a helper lane on other rows: cutscenes, icons, FX, photo art, saucer and sky-booth art, and Day-book art. Those rows are marked "[Arthur …]" and counted under their owner.

Counts after t359u: **99 / 78 / 50 = 227**, unchanged from t357u (was 101 / 75 / 50 after t356u). No rows added or retargeted. A1-PE4 stays PARTIAL (clerks and the lunch route are built; Thomasina's door-to-table delivery is not). A2-PE26 stays PARTIAL (Old Tobias and the pail mesh are built; the widen to 1.26 m and the seven half-size heads are not). They are recomputed from the tables below.

### Top 10 most important missing or partial items (CORE first)

1. **S3 Time / tide / milestone clock** (Watcher). Without `T_DAY1_*`, `T_NIGHT`, `W_*` and the Act 3 hours, no act can gate correctly.
2. **S2 Rest-spot "wait" hotspots** (Watcher; replaces the Anchor verb). Act 1 time, P2.12, P2.20, P2.36, P2.77, P3.08 and P3.15 all lean on it.
3. **S4 Act / area / NPC gating** (Watcher). Act 1 should be contained to the beach, but the whole town is walkable, and Finkman and the Pier 3 bench Tobias stand in Act 1 space.
4. **A1-TH9 Form 8 → `I.harbour_pass`, at the lunch table outside the Bureau** (Watcher / Brautigan / Dali). This is the Act 1 bottleneck, and the form flow is absent (the table itself is built; Thomasina's door-to-table delivery is the missing beat).
5. **A1-PE1 + A1-TH10 Gordo lamprey rescue** (Dali / Watcher). An Act 1 CORE beat with nothing built: no diving-suit Gordo, no lamprey, no gull dig.
6. **A2-PL12 The cave interior** (Brautigan): hallway, Selkie's room and the Echo hideout. It carries six CORE rows (P2.38, P2.40, P2.97, P2.98, P2.79, P2.99), and only the mouth exists.
7. **A2-PE14 / A2-PL14 Rummage and the inside of the whale, plus A2-PL13 the canoe** (Dali / Brautigan). The whole convergence chain (P2.20–P2.23) has no person and no place.
8. **A2-PE15 Hawthorne Melody** (Dali). He has CORE beats in Act 2 (P2.18, P2.25, P2.26) and Act 3 (P3.01, P3.03, P3.17), with no model and no look canon yet.
9. **A3-PL1 Lamp room + gallery interior, and A3-TH1 the `A3_NIGHT` hour clock** (Brautigan / Watcher). These are the Act 3 hub and its gates. Only the keeper's room exists, as draft PR #24.
10. **A3-PE4 / A3-PE5 Widow Ravensworth + Pale Child, and the Grey Fedora** (Dali). P3.08, P3.09, P3.15 and P3.16 have nobody to perform them.

Close runners-up: the A2-TH1 Thread A items (anklet, badge, Form 12, canoe permit), A2-TH11 dialling the lamp number (KEY C), A2-TH27 the set-point switch, and A3-TH18 the ending menu with Endings 1 and 6.

### Suggested build order: small rounds, CORE first, act order

Each round is a few days of work per lane, so CEC can play-check one round before the next.

| Round | Focus | Items |
|---|---|---|
| **R0 Foundation** (Watcher, 1 round) | the systems everything waits on | S1 context-click model + S10 per-character hover labels (CEC t356u), S3 clock / tide / milestones, S2 rest-spot hotspots, S4 act and area gating, S5 `I.journal` opens the page. Hide Finkman and the bench Tobias in Act 1 (A1-PE8). |
| **R1 Act 1 CORE** | finish the contained beach | A1-PL1 + A1-PE5 journal walk-over; A1-TH3 + A1-TH6 lunch-table lens and crab hook; A1-TH5 Jelly Joy event; A1-PL3 + A1-TH7 + A1-TH8 Library tide gate, overdue card, tide table, bookmark; A1-PL2 + A1-PE4 + A1-TH9 + A1-TH15 lunch-table form hand-off, notecard Form 8, pass; A1-PE1 + A1-PE2 + A1-TH10 Gordo rescue; A1-TH12 Act 1 hint rows |
| **R2 Act 2 town, Threads A + B** | economy and the first two keys | A2-PE1, A2-PE2, A2-PL2, A2-TH1 (KEY A); A2-PE5, A2-PE6, A2-PE7, A2-TH2–TH6 (KEY B); A2-PL1 town unlock |
| **R3 Thread C + washed ashore** | night and the third key | A2-PE3, A2-PE4, A2-PL3, A2-TH8–TH11 (KEY C), A2-TH12 scheduler, A2-TH13, A2-PL4 + A2-TH14 seahorse |
| **R4 Thread D + cave** | the Lookout and the cave | A2-PE10, A2-TH20, A2-TH21, A2-TH22; A2-PL11, A2-PL12, A2-PE11, A2-PE12, A2-TH23–TH29; A2-TH27 set-point switch; A2-PE13, A2-PL6, A2-TH30, A2-TH31, A2-TH32 crows (feed anywhere + rapport) |
| **R5 Convergence** | the canoe to the tour | A2-PL13, A2-PL14, A2-PE14, A2-TH15, A2-TH16; A2-PL15, A2-PE15, A2-TH17; A2-PL16 (land PR #24), A2-TH18 `set_act(3)` |
| **R6 Act 3, 21:00–22:00** | Act 3 entry | A3-TH1, A3-TH2, A3-PL1, A3-TH3; A3-PL7, A3-PL8, A3-TH4; A3-TH5; A3-PL3, A3-PL4, A3-TH6, A3-TH7; A3-PL5, A3-PE3, A3-TH8 |
| **R7 Act 3, 23:00–01:00** | the song to the crossing | A3-PL6, A3-PE4, A3-TH9, A3-TH10; A3-PE6, A3-PE7, A3-PL9, A3-TH11; A3-PL10, A3-PE8, A3-TH13; A3-PL11, A3-PE9, A3-TH14; A3-TH12 crossing |
| **R8 Act 3 endings + #18** | close the game | A3-PE5, A3-PL12, A3-TH15, A3-TH16; A3-TH17; A3-TH18 (Ending 1 + Ending 6 first); A3-PE11 + A3-PL13 + A3-TH20 popcorn throw; A3-PL14 (merge PR #25); A3-PL15 saucer screens |
| **R9 Polish, in parallel from R1** | hints, tracker, optionals | S6 / S7 / S8 hint engine, lines and Day-book art, filled one act at a time; then the optional ending feeders (A2-TH35–TH38) and the Act 3 optionals |

---

## S. Shared systems (serve all three acts)

### MISSING and PARTIAL

| ID | Item | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| S1 | **Context-click interaction model** (left-click = main contextual action; right-click = examine / the active character's thought; drag item = use / give) | PARTIAL | every row; audit: 43 OK, 11 WIRE, 6 FIX, 4 REWRITE of 65 | Watcher [Arthur UI] | CEC t356u replaces the verb menu **and** Eye / Mouth / Hand / Anchor. Already true in code: the 9-verb bar is hidden by default and `rooms/demo/demo_room.gd` maps right-click to `V.LOOK_AT` and left-click to `default_command(hs)`. Missing: one contextual left-click per hotspot (`on_interact`), right-click look (`on_look`), item drag (`on_item_used`). Build risk: swapping to Popochiu's bundled `simple_click` template regenerates `game/game/gui` and breaks `gui.gd` and the ~20 `V.*` checks in `npc_hooks.gd`; the safer route is to keep the hidden bar internally. Verb-menu items dropped from the list. Details in `inspira_interaction_audit_PROPOSED_20261202.md` and the directive-vs-build table (`inspira_directive_vs_build_PROPOSED_20261202.md`). Least-resistance path: keep the hidden 9-verb bar internally; do not swap to `simple_click`. |
| S2 | **Rest-spot "wait" hotspots** (replaces the **Anchor** verb): left-click "Sit and wait ..." only when something is pending | MISSING | `T_DAY1_HIGH` shortcut (after `F_LENSES`), P2.12, P2.20, P2.36, P2.77 / P2.78, P3.08, P3.15 | Watcher | No Anchor in code and none now needed as a verb. It needs the rest-spot hotspot type, the "nothing is waiting" thought line, and hooks on the beach bench, the Tavern hearth, the Lookout bench, the Lief stand rail, the Pier 3 / 4 ends and the Lighthouse Beach spot. P3.08 / P3.15 become cancelable timed left-clicks that keep progress. |
| S3 | Time, tide and milestone clock (`T_DAY1_LOW/HIGH/DUSK`, `T_NIGHT_n`, `T_DEEP_NIGHT`, `W_*` events, Day n) | MISSING | gates across all acts | Watcher | `day_night.gd` has 4 periods (morning, noon, twilight, dark) and `LibraryState` has a Day counter and Groten. No tide state and no milestone table; only `W_HALT` exists. It needs a PZ §1.3 milestone runner. The Act 3 hour clock is A3-TH1. |
| S4 | Act, area and NPC gating | MISSING | Act 1 containment, A2.0 to A2.7 unlocks, who appears in which act | Watcher [Brautigan blockers] | There's no `harbour_pass` and no area locks; the whole town is walkable on main. Each NPC layer needs an act and Day gate (see A1-PE8). |
| S5 | Journal → Day-book tracker | PARTIAL | the tracker for all 65 | Watcher | `GHJournal` (24 entries, toast, `journal_add`) is BUILT. The `I.journal` click is still `E.command_fallback()`. `GHJournalPage` is a placeholder spread with no tiers. Needed: the tiers *"What must be done." / "Asked, and worth doing." / "Tales and errands."*, a *"Told to me"* tab, strike-through, act headers, and moving the journal to the Watcher at `set_act(3)` (hints note §C). |
| S6 | Day-book parchment art | MISSING | the tracker | Arthur | A hand-drawn spread with locked labels, a wet-ink look, struck handwriting and a notes-tab ribbon (hints note §C, Arthur). |
| S7 | Hint engine, T1 / T2 | PARTIAL | hints for all 65 CORE (t355u: keep nudging until solved) | Watcher | Built: the helpline rings on a 240 s stall clock, and soft hints fire at 1-in-3. Missing: the 4-minute / 2-fail stuck rule calling `journal_add(id, 1 or 2)`; T1 then T2 on a later pirate call, with the tier saved per row; soft hints keyed to **solved**, not "already hinted" (t355u); cross-act foreshadow rows; Lynn's daily story. Today there are only 10 rows (`helpline_lines.json`, `soft_hints.json`). |
| S8 | Hint and foreshadow lines, T1 / T2 for all 65 CORE, plus pirate T2 sibling clips | PARTIAL | the same | Dali [Watcher voice] | 10 rows exist, and the Lookout rows are still PLACEHOLDER. Needed: approve or revise the hints-note §A.4 placeholders, record T2 clips, and write foreshadow barks that point but never answer. |
| S9 | Item icons for new `I.*` (about 30 across the acts) | MISSING | every new item below | Arthur | 15 icons exist (journal, jelly_joy, neon_jar, lookout_key, liquid_lief, the prize-shelf items, the books). |
| S10 | **Per-character hover labels and look text** (Revenant ghostly, Watcher investigative; `look_text` split per character) | PARTIAL | every hotspot | Watcher [Arthur UI] | `GHHotspot` has one `look_text`, and the hover label prints `E.get_current_command_name()` (the active command). Needs two label strings and two looks per hotspot, chosen by the active character; labels come from data. Generous hit-boxes (about 1.4× the visual, extended to the floor in front). |
| S11 | **Item-use feedback** (`on_item_used`: close-but-wrong lines, wrong item returns to the bag, nothing consumed on a wrong hotspot) | MISSING | P2.03, P2.04, P2.07, P2.09, P2.11, P2.22, P2.35, P2.42, P3.05, P3.07 and every give | Watcher | No per-hotspot item-use handler or wrong-item lines exist. Unique items use two clicks (drag, confirm). See the safe-state table in the audit note. |

### BUILT (shared)

- `GHJournal` core, journal entries and the write-in toast, with tests. [Watcher]
- Save state: `Globals.watcher_flags` / dialogue flags / `LibraryState` (Groten purse, Day counter). [Watcher]
- Popochiu inventory and dialogue runner, plus the Watcher voice pipeline (160 Watcher clips, 11 pirate clips). [Watcher]

---

## Act 1 — the contained beach (8 CORE: P1.01–P1.07 + the Gordo rescue)

### People — MISSING and PARTIAL

| ID | Who | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A1-PE1 | **Great Gordo in his deep-sea diving suit** (beach) | MISSING | Gordo rescue (CORE #8) | Dali | A diving-suit Gordo on R1.01 who yells *"Help!"* through the helmet, with the lamprey on him (t332u). Current Gordo work is the Emporium look: yarn-doll and klaw GLBs in `harbour-finish/gordo-flabberghast`, plus draft PR #4. None is placed on main. |
| A1-PE2 | Lamprey, and the gull that digs at it | MISSING | Gordo rescue | Dali [Watcher behaviour] | A lamprey creature/prop on Gordo. One beach gull tries to dig at it first. Gulls exist (`seagull_v6`, GullManager), but there's no dig behaviour. After the yank, the lamprey goes to the gulls (t119u). |
| A1-PE3 | Librarian Rowena (Octopus Librarian) | PARTIAL | P1.05 (later P2.47, P3.04, P3.05) | Dali | `pier_library.gd` has a placeholder octopus and one placeholder line (*"Shh. Quiet voices under the pier…"*, used for every act). The roster says no model yet. Needed: the real figure, the overdue-card exchange, and the *scuttlebutt* line. |
| A1-PE4 | Receptionist hand-off at the lunch table (Thomasina Pâris): out the front door, leave the notecard, take the signed card, stamp | PARTIAL | P1.06, P2.04 | Dali | CEC t359u: keep a Bureau-crab receptionist; nobody goes inside; crabs can see the Revenant. **Reuse the name Thomasina Pâris** (already in PZ / DL / STR) and an existing clerk rig — there is no Thomasina mesh in the extract. Station her just inside the front door. Needed: a delivery along the already-baked door → ramp → `BUREAU_LunchSpot` path (do **not** play Nipper / Pinchley's `LunchBreak`, which must stay the lunch loop), then the table-top hand-off (leave card, take it back, stamp), in the same spirit as the late-notice crab (`library_loop.gd`). The five clerks (Nipper, Pinchley, Carapace, Hermitage, Scuttle) and their work loops stay as built. |
| A1-PE5 | The Watcher's Act 1 beats | PARTIAL | P1.01, P1.02 | Watcher [Dali lines] | The Watcher NPC, model and voice are BUILT. But the journal is a direct beach pickup, and the binoculars open with no ask. Needed: script the walk-over, wring-out and hand-over (*"Keep it, until some of my questions are answered."*), and the *"May I see what you see?"* ask before `F_LENSES`. |
| A1-PE6 | Jelly Joy crowd | PARTIAL | P1.03 | Dali [Watcher event] | 8 townsfolk_v6 and 11 Polyfork extras already walk. Nobody reacts to falling candy or "leaves a few". |
| A1-PE7 | Random beach and dock people with information (T0 / T1; t338u, t355u) | PARTIAL | hints for P1.01–P1.07 and the rescue; light foreshadow | Dali [Watcher hook] | The walkers exist. `soft_hints.json` has only 2 Act 1 goals (hard up, scuttlebutt), and its kinds have no beach extras. Needed: T1 / T2 lines per Act 1 CORE plus foreshadow barks, on R1.01 / R1.02 only (see C1). |
| A1-PE8 | Finkman and the Old Tobias pail, both standing in Act 1 space | PARTIAL (canon conflict) | t333u (neither is in Act 1) | Watcher [Dali] | `finkman_beach.gd` puts Finkman by the beach booth. `old_tobias_bench.gd` puts a Humanfish in a pail, called "Old Tobias", **on** the Pier 3 end bench. **CEC t356u / t357u / t359u:** the one silver pail stands on the deck **beside** the bench, a little larger (**1.26 m** outer; look line must change); this is also the P2.140 / CS.22 bucket (not a second one on Pier 2). Hide both until `act >= 2`. The seven other Humanfish (half his size, including **Chauncy**, was Brother Felix) are A2-PE26. |
| A1-PE9 | The buoy voice (PSY-CORP announcements) | MISSING | Act 1 flavour; a hint channel | Watcher (audio) | No buoy-speaker code found. The lines are PROPOSAL. |

### Places — MISSING and PARTIAL

| ID | Where | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A1-PL1 | The journal lump at the ladder foot (Pier 3 end, Library ladder) | PARTIAL | P1.01 | Brautigan | `room_beach.gd` puts the lump on the beach at (37.7, 0, 31.5) as a plain pickup. Move it to the ladder per canon, with an Eye line and the required-hotspot glow. |
| A1-PL2 | Lunch table outside the Bureau (`BUREAU_LunchSpot`) as the Form 8 / Form 12 hotspot | PARTIAL | P1.06, P2.04 | Brautigan | CEC t357u / t359u: nobody goes inside the sandcastle. The table and its wood shader are **BUILT** (`bureau_beach.gd`). Needed: a form-card hotspot on the table (A1-TH15), not an interior room, counter, or queue. The receptionist comes *out* to this table (A1-PE4). The castle already has a `BUREAU_Interior` mesh, an open roof (CEC 16 Oct), and an arched doorway "open through to the office"; clerks at desks are visible from outside. Reuse that view; do not add an enterable room or a new window system. |
| A1-PL3 | Pier Library opens at high tide | PARTIAL | P1.05 | Brautigan [Watcher gate] | The shell and Library loop are BUILT, but there's no tide gate. Give the door or latch a state; P3.04's knock reuses it. |
| A1-PL4 | Beach bench as a rest spot (replaces the Anchor spot) | PARTIAL | `T_DAY1_HIGH` (only after `F_LENSES`, t335u) | Watcher | The bench exists (`GH_PF_BeachBench`, the reading-Watcher bench), but there's no rest-spot hotspot (S2). |
| A1-PL5 | Gordo's Emporium door: locked until P1.06, plain Eye line, no glow | PARTIAL | t410u lock; A1 §3 break 3 | Brautigan | The shell has a 1.8 m door gap with no door or lock. Add a locked door with a plain "closed" line, and unlock it at the pass. |
| A1-PL6 | The Act 1 boundary (Beach, Pier 3 end and lunch table only) | MISSING | the contained opening; P1.06 gate | Watcher [Brautigan] | See S4. Piers 1, 2, 4 and 5, the Market and town must stay shut until the pass. |

### Things — MISSING and PARTIAL

| ID | Thing | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A1-TH1 | Day-1 tide states `T_DAY1_LOW / HIGH / DUSK` | MISSING | P1.04–P1.06, end of Act 1 | Watcher | Part of S3. HIGH fires from P1.04, or from the bench rest spot once `F_LENSES` is set. |
| A1-TH2 | Gordo-rescue availability rule | MISSING | Gordo rescue | Watcher | The beat stays on the beach until done (A1 §3 break 2). It does not gate the pass. |
| A1-TH3 | Binocular view of the Bureau lunch table | MISSING | P1.04 | Watcher [Arthur] | `GHLens.VIEWS` is only `blimp` and `lighthouse`. Add the lunch view (it also self-advertises P1.04). |
| A1-TH4 | Binocular look-only views: the Sea Scorpions lobster ship and the Sea Lab | MISSING | optional; seeds #18 | Watcher [Arthur] | Look-only, with no saucer in frame (LOCK). The telescope has `sealab_rig`; the binoculars don't. |
| A1-TH5 | Jelly Joy sky event (3 per Day, can't fail) | MISSING | P1.03; feeds P1.04, P2.03, P2.11 | Watcher [Arthur FX] | `I.jelly_joy` exists only as a Dorcas prize (6 tickets). Needed: the drop, the crowd, the pickup and the Day count. |
| A1-TH6 | P1.04 crab hook (Jelly Joy + lens view → they talk; *hard up*; fires `T_DAY1_HIGH`) | PARTIAL | P1.04 | Watcher | The crabs, lunch route and `J.slang_hard_up` are BUILT. Talk is still the overheard default, with no item or lens gate and no tide fire. |
| A1-TH7 | Salvoltar's overdue library card (*"Salvoltarr, due Jul 30, 1822"*) | MISSING | P1.05 | Brautigan [Arthur icon] | The prop plus the clear-the-card exchange. Reuse `LibraryState` fines and borrowing (already built for the Library loop). |
| A1-TH8 | `I.tide_table`, `I.groten_bookmark` | MISSING | P1.05 → P1.06; P2.07 change | Watcher [Arthur icons] | Neither item exists. The bookmark appears only as a soft-hint mention. |
| A1-TH9 | Form 8 → `I.harbour_pass`, then `T_DAY1_DUSK`, then Act 2 opens | MISSING | P1.06 (the Act 1 bottleneck) | Watcher [Brautigan forms, Arthur icon] | No item, no flag, no unlock. Drag `I.tide_table` onto Thomasina at the **lunch table** (she has come out the front door), then the notecard flow (A1-TH15). |
| A1-TH10 | Gordo rescue beat: gull digs → *"Help!"* → the Watcher yanks → lamprey thrown to the gulls | MISSING | Gordo rescue | Watcher [Arthur] | "lamprey" has 0 hits in code. The Revenant can't yank; he tells the Watcher (BAL §2.4). |
| A1-TH11 | P1.08 first PSY-CORP bottle → `J.octo_note_1` | PARTIAL | optional; starts the Ending 4 chain (P2.47) | Brautigan [Watcher] | The world GLB has `GH_PF_MessageBottle_Beach`. There's no `octo_note_*` journal entry and no `T_DAY1_HIGH` spawn. |
| A1-TH12 | Act 1 hint rows, T1 / T2 | PARTIAL | all 8 | Watcher | Only 3 Act 1 goals have rows: `slang_hard_up`, `slang_scuttlebutt`, `crate_code`. Part of S7 / S8. |
| A1-TH13 | Watcher intro-line continuity | PARTIAL | P1.01 | Dali (Watcher voice) | `lines.json` `w_intro_001` is a night first-meeting line, but Act 1 opens on Day 1, low tide (A1 §3 break 8). |
| A1-TH14 | Bureau-Crab loitering warning folded into P1.04 (no Groten taken) | PARTIAL | P1.04 tone | Watcher | `bureau_tax.gd` is BUILT, PROPOSED status, warning-only in Act 1. Check it never fires a charge during the bench-wait shortcut (A1 §3 break 7). |
| A1-TH15 | **Notecard form UI** on the lunch table: small card close-up, sign line, receptionist takes it back and stamps (Form 8 now, Form 12 in A2-TH1) | MISSING | P1.06, P2.04 | Arthur [Watcher] | CEC t357u / t359u: the card is left on the table by Thomasina, not handed up a counter. Right-click reads, left-click the "X" signs. Reuse for the late-notice beat. |
| A1-TH16 | Saucer-glint check on Act 1 ground (boardwalk, Pier 3 mid, lighthouse lens view) | PARTIAL | saucer lock | Brautigan | (Renumbered from a duplicate A1-TH15 id.) Brautigan's 1 Dec measure still shows leftover glints. The screens are A3-PL15; Act 1 needs them done or proven invisible. |

### BUILT in Act 1 (short list)

**People:**
- The Watcher NPC, model and voice. [Dali]
- Five Bureau-Crabs (Nipper, Pinchley, Carapace, Hermitage, Scuttle): models, lunch route, overheard and `act3` lines. [Dali]
- The pirate on the beach-booth hint line (deep burr, 11 clips). [Watcher]
- Beach gulls. [Watcher]

**Places:**
- Beach R1.01. [Brautigan]
- Pier 3 end R1.02 with the Watcher's post. [Brautigan]
- Bureau of Sand exterior and lunch table; open roof, arched doorway, and `BUREAU_Interior` mesh already show the clerks at their desks from outside (not an enterable room). [Brautigan]
- Beach telephone booth (rings; Caller cut-in at night). [Brautigan]
- Pier Library shell (crab scale; Library loop). [Brautigan]
- Gordo's Emporium exterior, visible from the west beach. [Brautigan]

**Things:**
- `GHLens` binoculars with the `blimp` and `lighthouse` views. [Watcher]
- P1.07 blimp window → `J.crate_code` (trigger `lens:blimp_window`, tested). [Watcher]
- `I.jelly_joy` item. [Watcher]
- `J.slang_hard_up` and `J.slang_scuttlebutt`. [Watcher]

---

## Act 2 — town, outer piers, cliff, cave, beyond the harbour (39 CORE, plus the optional rows that feed Endings 2–5)

### People — MISSING and PARTIAL

| ID | Who | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A2-PE1 | The widower crab (his wife Juniper) | MISSING | P2.01, P2.04 | Dali | No body and no tree (DL has none either). A Bureau-Crab body with its own look would do. |
| A2-PE2 | PSY-CORP scientist at the Pier 3 picnic table (Giles Weatherwax, DL §1.15) | MISSING | P2.02, P2.03 | Dali | Only lens and Times text exist. Needs a figure that crunches a crab, dozes, and leaves the anklet and badge. Name clash noted in C8. |
| A2-PE3 | Midnight Caller in the beach booth | PARTIAL | P2.11, P2.13 | Dali | The whisper and cut-in lines and audio exist (`helpline_lines.json`). There's no hooded figure shaking in the booth. |
| A2-PE4 | Echo diggers, the lead digger, the ring of hoods | PARTIAL | P2.12, P2.13 | Dali | One silent Hooded Echo body exists at the Lief stand. Needs 4–6 hooded bodies and the lead digger's slang exchange. |
| A2-PE5 | Vespera Thoms and Brandy (Tavern bartenders) | PARTIAL | P2.06 hum hint (P2.75 optional) | Dali | CEC t357u: Andria is voice-only, so the built figure `INT_TAVERN_Patron_Peg` ("barmaid, behind the bar", clip **Wipe**) should be **reassigned to Vespera** (recommended: she is the owner, her gran stood "behind this very bar", and P2.06 is the wipe-and-hum hint). Brandy still needs a body (fallback if the mesh reads younger). |
| A2-PE6 | Hiram Skiff and Morwenna Tide (the canoe fishermen; same pair as the frog-rain clue) | MISSING | P2.09, P2.20, P2.71 | Dali | Seven patron models exist (Barnaby, Dozy Dan, Hook, Ned, Old Jory, Andria (was Peg), Silas), but not these two. Patrons are look-only (`talkable=false`). |
| A2-PE7 | MEAT Clown at the Arcade food counter | PARTIAL | P2.08 → P2.09 | Dali [Brautigan counter] | Five convention MEAT Clown models exist for the optional P2.30 event. Nobody sells nuggets. |
| A2-PE8 | Arcade change-booth cashier | PARTIAL (unverified) | P2.07 (P2.05 folded) | Dali | `INT_ARCADE` has a hollow booth and an `NPC_Cashier` anchor. I couldn't confirm a figure or the change exchange. |
| A2-PE9 | Salvoltar's figure | PARTIAL | P2.07 | Dali [Arthur] | Cabinet and fortune animation are BUILT, but the figure is `Salvoltar_Figure_PLACEHOLDER.glb`. The canon jar figure is on open PR #1, which has no merge base with main. |
| A2-PE10 | Alistair Brackett | PARTIAL | P2.35, P2.42 | Dali | A hotspot and lines in `lookout.gd` at the Market lantern booth. No model (roster: none). He must also hand over the lantern **at the Lookout** (CEC Q1). |
| A2-PE11 | Selkie | PARTIAL | P2.40, P2.97, P2.98 | Dali | The Tripo model is in `game/assets/selkie` with pending fixes, but it's used only in a preview test, not placed. The DL §1.8 / §1.22 trees aren't wired. |
| A2-PE12 | The three Atlanteans | MISSING | P2.39 | Dali | No models and no lines. DL has no tree either. |
| A2-PE13 | Bartholomew "Cookie" Grout | MISSING | P2.197 seeds for tokens | Dali | 0 hits in code. |
| A2-PE14 | **Rummage** | MISSING | P2.21, P2.22, P2.23 (P2.72 optional) | Dali | No model (roster: must generate) and no lines in code. |
| A2-PE15 | **Hawthorne Melody** | MISSING | P2.18, P2.25, P2.26; Act 3 P3.01, P3.03, P3.17 | Dali | No model, and the look canon is still needed (roster). Cranky, warm, and can't see ghosts. |
| A2-PE16 | The Watcher as NPC in Act 2 rows | PARTIAL | P2.10, P2.36, P2.71, P2.26 | Watcher [Dali lines] | The NPC and bench routines are BUILT. Missing: the night lens hand-over line, the dusk blanket walk to the cave, and rowing the key over. |
| A2-PE17 | Terrific Lynn | MISSING | hint source for every Act 2 thread | Dali | A daily story keyed to the furthest open thread (S7). |
| A2-PE18 | Crows, Old Hoodie's flock, Huginn and Muninn | PARTIAL | P2.197, P2.228 (ravens P2.58–P2.62 feed endings) | Dali [Watcher] | A crow wildlife model exists. Feeding exists only in drafts PR #13 / #14 (the Lookout, "an additional spot"). CEC t356u: feeding works **anywhere a crow is seen**, with a rapport counter and more crows nearby as it grows (A2-TH32). |
| A2-PE19 | Tobias, the Pier 3 bench man, and Mr. Nimbus | PARTIAL | P2.201 / P2.208 optional; Nimbus leads P3.11 | Dali | The one Humanfish pail stands **beside** this bench (A2-PE26), so the bench is free for the human bench man (optional; can fold away without a CORE break; recommendation: keep). Nimbus exists only as the thought-cloud head demo on a placeholder suited body. |
| A2-PE25 | **Andria** (pot-girl, voice only; was Peg) | PARTIAL | flavour; T0 / T1 hint from the kitchen | Dali | CEC t357u: heard only, behind the kitchen door (R2.06k; DL line 1263). No body. The built "Peg" bartender figure is **not** hers (it goes to Vespera, A2-PE5). Needed: the kitchen-door voice hook. "Peg-leg's ship" is unrelated. (Id A2-PE25: the t356u row had reused A2-PE20, which is Gordo.) |
| A2-PE26 | The eight Humanfish in the **one** silver pail at Pier 3 (Old Tobias plus seven at half his size, including **Chauncy**) | PARTIAL | P2.140 / CS.22, P2.141–P2.144, P2.153 | Dali [Watcher] | CEC t359u: one pail only, beside the Pier 3 bench (retarget P2.140 from Pier 2). All eight names stay. Old Tobias stays full size in front with his ear trumpets; the other seven (including Chauncy, was Brother Felix) are **half his size**. Widen the existing pail a little: `PAIL_SCALE` (4.0, 2.55, 4.0) → **1.26 m outer / 1.18 m inner / 0.82 m water** (height unchanged so his peek stays). Place it landward of the bench on the 2.78 m Pier 3 deck so it clears the lantern and Watcher post; bump the 0.65 m placement radius. Old Tobias and the current pail mesh are built (`old_tobias_bench.gd`); move it off the bench, apply the widen, and gate it to Act 2 (A1-PE8). The other seven have no meshes yet (instance at half scale until unique heads exist). Pip the eel and Pip Doyle both stay. Drop or empty the Pier 2 `HumanfishBucket` marker. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md` §1. |
| A2-PE20 | Great Gordo and Flabberghast in the Emporium (no puzzle id) | PARTIAL | optional shop meet; Act 3 lab door | Dali [Arthur] | Spots and shell are on main (Gordo in front of the counter, Flabberghast behind it, t380u). Models are in `harbour-finish`; drafts PR #4 and #23. No lines. |
| A2-PE21 | Act 2 T0 / T1 extras and the 7 market merchants | PARTIAL | hints and foreshadow for the 39; P2.33 folded into P2.37 | Dali | `soft_hints` has a "market" kind but its own note says "no market NPCs yet". `_patron_default` and `_clown_default` say "(placeholder)". DL §1.48 T0 barks (Ned Barrow, Barnaby, Lynn) are ready to wire. |
| A2-PE22 | Magdalene Corvus | MISSING | Ending 3 (P2.53, P2.57, P2.61; optional) | Dali | No model and no tree. |
| A2-PE23 | Specimen 23 (the frog) | MISSING | Ending 4 (P2.50, optional) | Dali | The `frog-base` wildlife model can be reused. |
| A2-PE24 | Worm-digging fishermen at Lighthouse Beach | MISSING | P2.25 ambience | Dali | Polyfork extras (fisherman in waders, lake angler) could stand in. |

### Places — MISSING and PARTIAL

| ID | Where | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A2-PL1 | A2.0 town unlock (Plaza, Market, Arcade, Tavern) and A2.1 outer piers | MISSING | the start of Act 2 | Watcher | Part of S4. The pass opens A2.0; the first Act 2 Day opens Piers 1, 2 and 4. |
| A2-PL2 | Pier 3 picnic table | MISSING (unverified) | P2.02, P2.03 | Brautigan | None found on the Pier 3 end. |
| A2-PL3 | Beach dig site at night (cut wire trench by the dead tree) | MISSING | P2.12, P2.13 (and P2.205 splice in Act 3) | Brautigan | `GH_PF_BeachDeadTree` exists. Add the trench and the cut ends. |
| A2-PL4 | Seahorse statue and plaque on the beach | MISSING | P2.19 | Brautigan [Arthur] | 0 hits. `tripo-refs/seahorse-pearl-sculpture` has refs. |
| A2-PL5 | Pier 1 booth dial-out | PARTIAL | P2.14, P2.18 | Brautigan [Watcher] | The walk-in booth is BUILT (`pier_booth.gd`, "Pier 1"), and the helpline rings it. There's no dial or number entry. The A2 note says "the live booth is still on Pier 3", but the code names it Pier 1. Reconcile the labels. |
| A2-PL6 | Tavern kitchen R2.06k | MISSING | P2.197 (P2.140 / P2.153 optional) | Brautigan | The Tavern interior has no kitchen. |
| A2-PL7 | Tavern hearth as the night rest spot | PARTIAL | `T_NIGHT` for Thread C | Watcher | The Tavern is BUILT; the rest-spot hotspot is S2. |
| A2-PL8 | Market stalls on Pier 3 (7 merchants, Alistair's booth, the Atlantean route, the MEAT Clown sign) | PARTIAL | P2.33 folded, P2.35, P2.39, P2.42 | Brautigan [Arthur] | The Lief stand and Alistair hotspot are BUILT. I couldn't confirm merchant stalls. |
| A2-PL9 | Crow perches and the Lookout seed dish (feeding is not tied to one spot) | PARTIAL | P2.197 | Brautigan | CEC t356u: feed anywhere, including the Lookout. Draft PR #13 keeps the Lookout hotspot; the Plaza is no longer special. Roof / rail perches for rapport crows must sit above the hit-box line. |
| A2-PL10 | Lookout bench at dusk (rest spot) | PARTIAL | P2.36 | Watcher | The bench is BUILT (`GH_PF_LookoutBench`); the rest-spot hotspot is S2. |
| A2-PL11 | The bushes R2.11, "which bush?" | PARTIAL | P2.37 | Brautigan [Watcher] | The gated bushes and cave mouth open only from `telescope_saw_selkie_cave`. Add the dusk-errand route (`J.watcher_supplies`; the A2 note says it's the safer required route) and the "which bush" read. |
| A2-PL12 | **The cave interior**: R2.12 torch hallway (III marks, inner dark), R2.12a Selkie's living room (props seed clues), R2.12b Echo hideout (with the frozen-man ice-cube look), and the second-torch path | MISSING | P2.38, P2.40, P2.97, P2.98, P2.79, P2.99 | Brautigan [Arthur dressing] | Only the mouth exists (`cave_foliage.gd`). Selkie sits near the opening and the Echoes' chamber is farther in (t394u). |
| A2-PL13 | Canoe crossing R2.07 (launch from the Pier 5 slip at dawn) | MISSING | P2.20 | Brautigan [Arthur] | The slipway exists (`pier_shells.gd` `PIER5_SLIP`), with empty boat-slot markers and no live rowboat. Needs the canoe and the crossing sequence. |
| A2-PL14 | Inside the whale R2.08 | MISSING | P2.21–P2.23 | Brautigan [Arthur] | Only the roaming whale exterior exists. |
| A2-PL15 | Lighthouse Beach R2.09: the locked door with Hawthorne's note | PARTIAL | P2.25, P2.71 | Brautigan | The spit, peninsula and lighthouse exterior are BUILT. The door into the keeper interior is draft PR #24 (open). The note prop is missing. |
| A2-PL16 | Lighthouse interior for the tour | PARTIAL | P2.26 | Brautigan [Arthur] | PR #24 (draft, open) adds the keeper interior with chair and logbook; the spiral stair is look-only. The tour route and CS.11 are missing. |

### Things — MISSING and PARTIAL

| ID | Thing | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A2-TH1 | Thread A items: `F_ANKLET_SEEN`, `I.shell_anklet`, `I.psycorp_badge`, Form 12 (lunch-table notecard), **`I.canoe_permit` (KEY A)**, the doze beat | MISSING | P2.01–P2.04 | Watcher [Brautigan forms] | None of the items exist. Form 12 uses the same lunch-table flow as Form 8 (A1-TH15): Thomasina brings the card out the front door (A1-PE4). Icons are S9. |
| A2-TH2 | Victrola record puzzle (record titles, hum hint, tip of 1 Groten a Day) | PARTIAL | P2.06 | Watcher [Brautigan] | The Victrola and records are look-only. `J.slang_splice` exists. Fix H2's "he" (the bartenders are women). |
| A2-TH3 | Salvoltar fortune → `I.fortune_ticket` (2 Groten or 8 tokens) | PARTIAL | P2.07 | Watcher | The card types out, but the code says *"none yet: free"* even though `LibraryState` has a purse. There's no ticket item. The ticket text P2.09 reads (*"WHAT THE SEA SWALLOWS…"*) isn't among the 10 draft cards. |
| A2-TH4 | `I.meat_nuggets` (1 Groten at the MEAT Clown counter) | MISSING | P2.08 → P2.09 | Watcher | |
| A2-TH5 | Hire the fishermen → **`F_FISHERMEN_HIRED` (KEY B)** | MISSING | P2.09 | Watcher | Fortune ticket plus nuggets, given to Hiram and Morwenna. |
| A2-TH6 | Groten income sources | PARTIAL | P2.15 system | Watcher | The purse and the Arcade tokens/tickets are BUILT. Missing: the Victrola tip, the tide-line finds, and the crows' Groten a Day. |
| A2-TH7 | P2.10 night lenses → `J.lamp_number` (43) | PARTIAL | P2.10 | Watcher | The lighthouse blink view and the journal entry are BUILT (code status PROPOSAL). The Watcher's night hand-over line is missing. |
| A2-TH8 | P2.11 Jelly Joy under the booth door → Caller topic | MISSING | P2.11 | Watcher | |
| A2-TH9 | Interrogation slang match (the lead digger) | MISSING (unverified) | P2.12 | Watcher [Dali] | The slang entries exist; I found no matching system. PZ doesn't name the word yet. |
| A2-TH10 | P2.13 ring of hoods → `beach_line_cut`, CS.04 | PARTIAL | P2.13 | Watcher [Arthur] | The helpline already reads `beach_line_cut`, but nothing sets it. |
| A2-TH11 | Dial the lamp number → **`W_FOG_LIFT` (KEY C)** | MISSING | P2.14 | Watcher | Needs A2-PL5. |
| A2-TH12 | Act 2 world events: `W_CRATE`, `W_SEAHORSE`, `W_SALVOLTAR_ARRIVES`, `W_SCI_n` search, `W_FROG_RAIN` (move its clear trigger to P2.48), `W_ATLANTEANS`, `W_TOURISTS_n`, `T_NIGHT` / `T_DEEP_NIGHT` | PARTIAL | many rows | Watcher | Part of S3. The crate's own Act 2 spawn exists (`psycorp_crate.gd`); the rest are missing. |
| A2-TH13 | P2.17 new lens views (Sea Lab, inside the blimp, pirate ship) → `J.rummage_ship` | PARTIAL | P2.17 | Watcher [Arthur] | `J.rummage_ship` exists, but via Mordecai's mask (P2.274). The three views are missing. |
| A2-TH14 | P2.19 clean the plaque with a neon jar → `I.inscription` | MISSING | P2.19 | Watcher | The inscription text is still TBD. |
| A2-TH15 | Canoe launch (KEYS A + B + C) → `W_WHALE`, `I.polaroid_whale` | MISSING | P2.20 | Watcher | |
| A2-TH16 | Rummage: his rules, the barter, the specific-question menu → `F_RUMMAGE_TRADE`, `I.lighthouse_key`, the P2.23 answers, CS.05 | MISSING | P2.21–P2.23 | Watcher [Dali] | Item-gated question choices. Per t345u, the "what the light is for" answer lands in P3.03 and Ending 1. |
| A2-TH17 | Hawthorne's note and number `F_NOTE_READ`; phoning Hawthorne; P2.71 the Watcher rows the key (`I.knot_book` tie-off, gated by `F_SELKIE_KNOWN`) | MISSING | P2.25, P2.18, P2.71 | Watcher | |
| A2-TH18 | Tour → `Globals.set_act(3)`, CS.11 | PARTIAL | P2.26 | Watcher | `set_act` and the Act 3 player swap exist (`popochiu_globals.gd`, `demo_world.gd`, `test_act3_swap.gd`). Nothing triggers them from the tour. |
| A2-TH19 | Lookout key-route journal text | PARTIAL | P2.35 | Dali [Watcher] | The route works. `J.wrong_number_lookout`, `lookout_open`, `lookout_key` and `stairs_repaired` are still PLACEHOLDER text, and the helpline Lookout rows are PLACEHOLDER too. |
| A2-TH20 | `I.brother_lantern` handed over at the Lookout; Vane hangs and lights the signal; `J.keeper_tale`; CS.06 | MISSING | P2.42 | Watcher [Arthur CS.06] | Alistair gives the lantern at the Lookout (CEC Q1). |
| A2-TH21 | P2.36 telescope at dusk → `J.watcher_supplies` | MISSING | P2.36 | Watcher | Opens P2.37 without the telescope's cave view. |
| A2-TH22 | P2.94: the first look shows the single saucer sky crossing (LOCK 1) | PARTIAL | P2.94 | Watcher [Arthur saucer] | The telescope is BUILT, first look free. The code gates on the Lookout being reachable, not on `vane_seen_watching`, so the A2 §4 break 4 lock doesn't happen in code. The saucer crossing is missing; a hidden saucer mesh exists only on draft PR #15. |
| A2-TH23 | Cave items: the Watcher's lamp for the inner dark, `I.white_lace`, the III marks, `cave_path_open` | MISSING | P2.37, P2.38 | Watcher [Brautigan] | The lamp is reused for the ember at P3.07. |
| A2-TH24 | P2.39 Atlanteans → `J.siren_buoy`, CS.08 | MISSING | P2.39 | Watcher [Arthur] | |
| A2-TH25 | P2.40 → `F_SELKIE_KNOWN`, CS.09 | MISSING | P2.40 (gates P2.71) | Watcher [Arthur] | `lief_stand.gd` already **reads** `F_SELKIE_KNOWN`, but nothing sets it. |
| A2-TH26 | P2.97 `selkie_room_seen`, `J.selkie_room`; P2.98 `selkie_wall_worry` | MISSING | P2.97, P2.98 | Watcher | |
| A2-TH27 | **Set-point switch** (Revenant → Watcher and back) | MISSING | P2.98, P2.99 only (t342u) | Watcher | Reuse the Act 3 swap code, but bounded: switch in at the room, switch back after. No free `F_DUAL`. The Watcher is collected so there are never two of him. |
| A2-TH28 | P2.79 path → `J.echo_payroll` | PARTIAL | P2.79 | Watcher | `lief_stand.gd` unlocks `hooded_echo_hideout_path`. There's no journal entry and no path in the cave. |
| A2-TH29 | P2.99 hideout → `I.echo_robe`; the Revenant's *"a cold that isn't mine"* turn-back | MISSING | P2.99 | Watcher | |
| A2-TH30 | P2.197 seeds for tokens; feed any crow on 3 different Days → `crows_taught`, 1 Groten a Day, `F_EBENEZER` | MISSING | P2.197 | Watcher | Draft PR #13 has a feeding hotspot only. CEC t356u: any crow, any place. |
| A2-TH31 | P2.228 corvid kinship, 0–5 | MISSING | P2.228 | Watcher | Lore only, on branch `inspira-corvid-kinship-v42`. |
| A2-TH32 | **Crow rapport counter:** `crow_feeds` (uncapped) + `corvid_kin` (0–5, +1 per Day); crows spawn near the player in any room, one per point | MISSING | P2.197, P2.228; no CORE depends on it | Watcher | New (CEC t356u). Feed by dragging `I.birdseed` onto a crow. No CORE row breaks; every payoff has a low-rapport route (v42 soft-lock check). PRs #13 / #14 should call the shared counter. |
| A2-TH32 | Act 2 cutscenes CS.03, 04, 05, 06, 08, 09, 11 | MISSING | P2.16, P2.13, P2.21, P2.42, P2.39, P2.40, P2.26 | Arthur | CS.18 and CS.19 are BUILT. |
| A2-TH33 | Act 2 hint rows, T1 / T2 for the 39 | PARTIAL | all 39 | Watcher | About 7 Act 2 rows exist; the Lookout ones are PLACEHOLDER. Part of S7 / S8. |
| A2-TH34 | Act 2 Ferris hangers retargeted (drop P2.144's motor; P2.147 and P2.102 Ferris alternatives to Pier 4; H29 at Act 3 start; covered-wheel tease on Pier 4) | PARTIAL | optional rows; wheel cut | Watcher [Brautigan] | The `covered_wheel` telescope view exists. Brautigan reports it points at Pier 4 on PR #25. The rest is text for when `PUZZLES.md` is next edited. |
| A2-TH35 | **Ending 2 feeder:** P2.59, a raven note warns Selkie (needs `F_RAVENS` from P2.58) | MISSING | Ending 2 (optional) | Watcher [Dali ravens] | |
| A2-TH36 | **Ending 3 feeders:** P2.44 / P2.45 tourist Polaroids; P2.53 Magdalene's gauge; P2.57 canvass or P2.61 letter; P2.66 the memo in the spittoon | MISSING (one marker) | Ending 3 (optional) | Watcher [Brautigan, Dali] | The only trace is an `EvidencePolaroid` marker on a pier (`pier_shells.gd`, P2.45). |
| A2-TH37 | **Ending 4 feeders:** P1.08 bottle → P2.47 Rowena's ink; P2.50 Specimen 23; P2.62 raven to Oliver | MISSING | Ending 4 (optional) | Watcher [Dali] | Needs A1-TH11 and the `octo_note_*` entries. |
| A2-TH38 | **Ending 5 feeders:** P2.60 letters by raven; P2.72 closing the whale's mouth | MISSING | Ending 5 (optional; also needs P2.42) | Watcher [Brautigan] | |

### BUILT in Act 2 (short list)

**People:**
- Vane Brackett: rig at the Lookout, lines. [Dali]
- Professor Pages and the silent Hooded Echo at the Liquid Lief stand. [Dali]
- Plume's wrong-number call (voiced). [Watcher]
- Sirena on the buoy, with lyric clues and the Pale Child silhouette for the moonbath. [Dali]
- The Marvelous Finkman: rig and lines, including `act3`. Needs an act gate (A1-PE8). [Dali]
- Ingrid on the Plaza (optional). [Dali]
- Miss Dorcas Pica's counter and Mordecai Crowley (optional, P2.240, P2.274). [Dali]
- Seven Tavern patron models and five MEAT Clown convention models. [Dali]

**Places:**
- Arcade interior with Salvoltar's cabinet. [Brautigan]
- Tavern interior with the Victrola prop. [Brautigan]
- Times interior. [Brautigan]
- Old Quay / Plaza. [Brautigan]
- Cliff stairs, gate and Lookout, plus the second-solution stair repair. [Brautigan]
- Vane's coin telescope (first look free; `selkie_cave` and `pages_stand` views). [Brautigan]
- Pier shells 1–5, the Pier 5 slipway, and the Pier 4 T-head. [Brautigan]
- Lighthouse exterior and peninsula, with the saucer hollow. [Brautigan]
- Grey Harbour Halt (optional, P2.224–P2.226). [Brautigan]
- The roaming whale (exterior). [Brautigan]

**Things:**
- P2.16 crate and lock → `I.neon_jar` ×3. [Watcher]
- P2.35 key and gate route: Plume errand plus Alistair. [Watcher]
- P2.77 / P2.78 `I.liquid_lief`, Echo fragments, `observe_pier_long_enough`, CS.19. [Watcher]
- GHA tokens and tickets economy at Dorcas's counter. [Watcher]
- Library loop (P2.80–P2.84, optional). [Watcher]
- MEAT Clown flyer and Convention (P2.30, optional). [Watcher]
- `J.slang_landlubber`, `J.slang_splice`. [Watcher]
- CS.18 the old man's cover (the Watcher reading). [Arthur]

---

## Act 3 — the Watcher's night, 21:00 to 02:00 (18 CORE, plus key optionals)

The Act 3 note's §13 BUILD HANDOFF has 56 lines. Each is folded into a row below and checked against main.

### People — MISSING and PARTIAL

| ID | Who | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A3-PE1 | Hawthorne: lighting the lamp, the logbook, the spare lens, his reaction at the choice | MISSING | P3.01, P3.03, P3.17 | Dali | Same body as A2-PE15. |
| A3-PE2 | Rowena at night (the knock exchange, a night bark) | PARTIAL | P3.04, P3.05 | Dali | Still the placeholder octopus, and its `act3` line is the same placeholder. |
| A3-PE3 | Old Magpie Moss, the lamplighter | MISSING | P3.07 (also an Act 3 T0) | Dali | 0 hits. His lines exist in PZ and DL. |
| A3-PE4 | **The Widow Ravensworth / the Pale Child** (one person, young and old; the cues are hat, rose and song) | PARTIAL | P3.08, P3.09, P3.15, P3.16 | Dali | Only a one-time Pale Child silhouette on the Sirena buoy (moonbath ballad). No singing child under Pier 2, no Widow. CEC t356u: her late husband is **Baudelaire** (surname Ravensworth assumed); he is the proposed piano-ghost walker. |
| A3-PE5 | **The Grey Fedora** (Keeper of Unfinished Moments) | MISSING | P3.15 | Dali | 0 hits. |
| A3-PE6 | Mr. Nimbus leading the procession | PARTIAL | P3.11 | Dali | Only the thought-cloud head demo on a placeholder body. His ledger closes on the spot if P2.204 was skipped. |
| A3-PE7 | The Echoes with hoods down (the Caller, the count-keeper) and the third walker | PARTIAL | P3.11; P3.15 count (first three passed) | Dali | One Echo body exists. CEC t356u asked for my pick: **Baudelaire** (the piano-husband ghost; needs the locked Eighth Channel piano, CEC's go-ahead) with Michael or Kaye + Old Hoodie as alternates (answers §3a). |
| A3-PE8 | The Pirate on the Moon as the Red Booth operator | PARTIAL | P3.12 | Watcher (audio) [Dali] | The deep-burr voice and clips exist. The sky-booth call lines are missing. |
| A3-PE9 | The Woods (a voice only) | MISSING | P3.13 | Watcher (audio) | The question and answer exist in the docs only. |
| A3-PE10 | The Wheelman | PARTIAL | #17 | Dali | His lines are in `carnival_play.gd` (PROPOSED). There's no figure; the top-look camera works without him. |
| A3-PE11 | The Sea Scorpions fisherman | PARTIAL (draft PR #22) | #18 | Dali | The v4 game model is on draft PR #22 (and in `wgh-fisherman-canoe-preview`), not on main. His thank-you and *"the other end is under the dead tree"* lines are missing. |
| A3-PE12 | The Revenant as counsel only (the unseen weight in the next seat) | PARTIAL | every Act 3 row | Watcher [Dali lines] | The Act 3 swap exists, and `ferris_unseen_seat` / `UNSEEN` exist. The counsel lines keyed to the open "What must be done" row are missing, except P3.09. |
| A3-PE13 | Act 3 T0 / T1 night people (Corbie, Moss, Lynn, the Lantern Market booths; Michael and the Stork optional) | PARTIAL | hints and foreshadow | Dali | The crabs, Finkman, the bench Tobias and Ingrid have `act3` lines. Patron and clown defaults are "(placeholder)". Corbie and Michael have 0 hits. |
| A3-PE14 | Abel Kaye and Old Hoodie at Lighthouse Beach | MISSING | P3.21 (optional) | Dali | Both variants: leading at the head, or watching from the landing. |
| A3-PE15 | Procession walkers, roster ×4–6 (no Valiant) | MISSING | P3.14 (optional) | Dali | CEC slots; no lines yet. |

### Places — MISSING and PARTIAL

| ID | Where | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A3-PL1 | **Lamp room and gallery (interior), the Act 3 hub** | MISSING | P3.01, P3.17, P3.18 | Brautigan | Only the exterior `GH_LHLampRoom` / `GH_LHGallery` meshes exist. PR #24's interior is the keeper's room, with the spiral stair look-only. Measure the eye against LOCK 2 (and P2.117's great glass). |
| A3-PL2 | Keeper's room | PARTIAL (draft PR #24) | P3.03 | Brautigan | PR #24 has the chair and logbook. Land it, then add Hawthorne's chipped spare lens. |
| A3-PL3 | Library night door (knock until the latch is drawn; no key prop) | MISSING | P3.04 | Brautigan | Shares the door state from A1-PL3. |
| A3-PL4 | Library back carrel: the wet-ink desk, the pen under the desk, a long object already in the room | MISSING | P3.05 | Brautigan | |
| A3-PL5 | The 41st lamp at the Alley mouth | MISSING | P3.07 | Brautigan | The Alley exists only as an art and mood layer. The lamp takes an ember and opens. |
| A3-PL6 | Under Pier 2: ladder and/or grating, and a black-water surface | MISSING | P3.08, P3.09 | Brautigan [Arthur water] | The Pier 2 deck is walkable (MiddlePier reused). There's no way under it. |
| A3-PL7 | Beach tideline: the Folded Messengers, the three stuck boats | PARTIAL | P3.02 | Brautigan | `act3_tideline.gd` (PROPOSED) has the photo captions and the Return When Ready crate. The paper boats and the stuck-boat beat are missing. |
| A3-PL8 | Boathouse slip: an oar already there, a pin to draw, a rowboat | PARTIAL | P3.02, P3.11b | Brautigan | The slipway and empty `Pier5_BoatSlot_A/B` markers exist. No live rowboat there (`pier_shells.gd` says so itself). |
| A3-PL9 | Procession path: Pier 3 → Pier 5 slip → Lighthouse Beach | MISSING | P3.11, P3.11b | Brautigan | |
| A3-PL10 | Pier 1 booth rings at midnight, plus a red booth in the sky | PARTIAL | P3.12 (and optional P2.206) | Brautigan [Arthur sky booth] | The booth is BUILT and rings for hints. The midnight ring and the sky booth are missing. The beach booth rings too only if spliced. |
| A3-PL11 | Woods-edge ask spot | PARTIAL | P3.13 | Brautigan | Woods-edge dressing exists (`world_detail.gd`, alley mood). No hotspot. |
| A3-PL12 | Lighthouse Beach groyne with the tide-bell, and the sentence spot (left-click hold) | MISSING | P3.15, P3.16 | Brautigan | A Polyfork `hand-bell` prop exists to reuse. |
| A3-PL13 | Sea Scorpions ship on MiddlePier: the popcorn-throw hotspot | PARTIAL | #18 | Brautigan | The ship mesh (`q_small_ship`) is there; there's no throw hotspot. |
| A3-PL14 | Remove the MiddlePier wheel and carnival layer | PARTIAL (PR #25 open) | the t344u cut | Brautigan | Puzzle-checked OK and pushed (`5f5e3c2`). It waits on CEC's merge. Until then `carnival_pier.gd` stays attached, hidden. |
| A3-PL15 | Saucer-glint screens (boardwalk, Pier 3 mid, lighthouse apron) and the LOCK 2 measure | MISSING | the saucer lock (all acts) | Brautigan | Brautigan's pending screen proposal still needs CEC's yes. |
| A3-PL16 | Hollow gate on the saucer path, shut until `ferris_saucer_spot` | MISSING | LOCK 4 close-up (optional) | Brautigan | The saucer clearing is BUILT (`peninsula_extension.gd`); there's no gate. |
| A3-PL17 | Emporium lab door opens in Act 3 | PARTIAL | BAL optional | Brautigan | `BackWallDoor` is a locked marker with no unlock code (correct for Act 2). The Act 3 unlock is missing. |

### Things — MISSING and PARTIAL

| ID | Thing | Status | Serves | Lane | What's needed |
|---|---|---|---|---|---|
| A3-TH1 | **`A3_NIGHT` and the hour clock** (21:00 → 02:00; gates at 22:00, 23:00, 00:00, 01:00, 01:30) | MISSING | every Act 3 row | Watcher | The code uses `act >= 3` / `world.act3` only. There's no `A3_NIGHT` and no hours. |
| A3-TH2 | `set_act(3)`: Watcher-only, one inventory, journal to the Watcher, switch state dropped | PARTIAL | Act 3 entry | Watcher | `set_act` and the swap are BUILT (`test_act3_swap.gd`). Missing: the inventory merge, the journal move and the lock. |
| A3-TH3 | P3.01 the lamp is lit → `A3_NIGHT`; CS.23 transition to the beach | MISSING | P3.01 | Arthur [Watcher] | CS.23 runs from the lamp room to a paper boat touching the Watcher's boot (t345u). |
| A3-TH4 | P3.02 lift the wet ones, draw the three stuck boats in with the oar → `messenger_photo_a/b/c` | PARTIAL | P3.02 | Watcher [Arthur photos] | The journal entries and captions are BUILT (PROPOSED). The beat and the photo art are missing. |
| A3-TH5 | P3.03 logbook → `J.logbook_maker`; Hawthorne's spare lens as the `F_SPECS` / `F_LOUPE` fallback | MISSING | P3.03 (and P3.05) | Watcher | The logbook prop is on draft PR #24 only. |
| A3-TH6 | P3.04 → `library_night_open` | MISSING | P3.04 | Watcher | |
| A3-TH7 | P3.05 note 30 → `J.note30_hand`, `I.future_pen`, CS.24 | MISSING | P3.05 | Watcher [Arthur CS.24] | |
| A3-TH8 | P3.07 an ember from the Watcher's lamp → `lamp41_lit` (or 22:00) | MISSING | P3.07 | Watcher | Needs the lamp from A2-TH23. |
| A3-TH9 | P3.08 the song and its lyric → `heard_pale_song` | MISSING | P3.08 | Watcher (audio) | The lyric is CEC's song and isn't written (C7). Sirena song audio exists but isn't this song. |
| A3-TH10 | P3.09 → `J.older_reflection`, CS.25 | MISSING | P3.09 | Watcher [Arthur CS.25] | |
| A3-TH11 | P3.11 → `procession_on`, CS.26; the first three walkers passed add to `procession_met_n` automatically | MISSING | P3.11, P3.15 | Watcher [Arthur CS.26] | |
| A3-TH12 | P3.11b crossing gates (`procession_on` + (`ferris_saucer_spot` or 01:00) + `J.red_booth_voice` + `J.woods_last`) → `crossing_done`, the row | MISSING | P3.11b | Watcher | |
| A3-TH13 | P3.12 → `J.red_booth_voice`; looking up with his own binoculars | MISSING | P3.12 | Watcher | One call, two receivers if the line was spliced. |
| A3-TH14 | P3.13 → `J.woods_last` | MISSING | P3.13 | Watcher | |
| A3-TH15 | P3.15 "Stand and hear him out" (one click, about 20 s hold, cancelable, progress kept) → `sentence_finished`; `I.black_rose` (the Widow gives it if missing); CS.27 | MISSING | P3.15 | Watcher [Arthur CS.27] | Only `crate_rose_petal` exists. |
| A3-TH16 | P3.16 ring the tide-bell → `tide_right`; the rose opens; they walk into the surf (no line) | MISSING | P3.16 | Watcher [Arthur] | |
| A3-TH17 | P3.17 the choice at the lamp: journal give-back cutscene → `revenant_rest` / `revenant_stay` (01:30 fallback) | MISSING | P3.17 | Watcher [Arthur] | |
| A3-TH18 | **P3.18 ending menu: Endings 1–5, Ending 6 coda, CS.12, CS.28, epilogue cards (with the CEC SLOT card)** | MISSING | P3.18 | Watcher [Arthur cards] | Only the key reveal lines exist. No ending scripts in any file. |
| A3-TH19 | #18 popcorn throw: already in the pocket → a thrown flag → `I.copper_wire` plus the dead-tree line | MISSING | Act 3 CORE #18 | Watcher | "popcorn" and "copper_wire" have no hits in game code. |
| A3-TH20 | H29 *"Copper Wheel Rises on Pier 4"* at Act 3 start | PARTIAL (unverified) | #17 flavour | Watcher | The Times front-page system exists; I couldn't confirm H29's timing. |
| A3-TH21 | Act 3 hint rows (T1 / T2) and Revenant counsel | MISSING | all 18 | Watcher [Dali] | No Act 3 rows in the helpline or soft hints. The old split-hint line is retired. |
| A3-TH22 | Optional same-night rows: P2.205 splice, P2.206 midnight ring, P3.19 telegraph (`F_TELEGRAPH`, read once in code), P3.21 the Widow's rope at Lighthouse Beach | MISSING | optional | Watcher | |

**Do not build (paper closes):**
- Valiant's glow and the Silversliver cue on the procession (Q5).
- P2.118 view (3) `silversliver_close`.
- Registrar Pinchbeck (Pinchley stands).
- Dolly Winkle's motor-power beat.
- The after-hours Library key.
- `pale_song_finished`.
- `W_FERRIS` as an event.
- The split-hint line.
- Any Act 3 switch button.

### BUILT in Act 3 (short list)

**People:**
- The Watcher as the Act 3 player body (the swap). [Watcher]
- Bureau-Crab `act3` lines addressing *"Watcher"*. [Dali]

**Places:**
- Pier 4 copper Ferris on the T-head (`pier4_ferris.gd`). [Brautigan]
- The saucer clearing on the peninsula. [Brautigan]

**Things:**
- #17 ride: `carnival_play.gd`, first look free then 1 Groten, aimed at `SaucerSpot`; `ferris_saucer_spot`, `ferris_unseen_seat`. Opens at `act >= 3` today; switch it to `A3_NIGHT` once that exists. [Watcher]
- Bureau-Crab tax live in Act 3: one warning, then 1 Groten, Revenant never charged. PROPOSED status. [Watcher]
- Return When Ready crate with `crate_*` entries (optional). [Watcher]

---

## C. Ambiguous, needs CEC (updated after t359u)

**Closed by CEC t357u:**
- **C2 (place):** one silver pail only, at Pier 3 **beside** the bench; P2.140 / CS.22 retarget here. **t359u ruled the size:** Old Tobias full size in front; the other seven at half his size; pail **1.26 m outer / 1.18 m inner / 0.82 m water**. Still to build: hide it in Act 1 (A1-PE8), move the pail off the bench and widen it, seven half-size Humanfish (A2-PE26). Chauncy = Brother Felix remains the t357u pick (CEC has not named Felix separately).
- **C4:** Andria is a pot-girl, **voice only**. The built "Peg" body is recommended for **Vespera** (A2-PE5); Brandy is the fallback.
- **C6:** no Bureau interior *room*. Forms are left on the lunch table. Crabs **can** see the Revenant. **t359u:** a receptionist is kept. Thomasina Pâris (reuse an existing clerk rig) comes out the front door and delivers the card to `BUREAU_LunchSpot`. Counter and walk-in stay dropped. Reuse the built open roof, arched doorway, `BUREAU_Interior` mesh, and clerk work loops; do not add windows or an enterable office.
- **C8 surnames:** Ishmael **Klimson**; Archivist Marlowe keeps Marlowe. **Baudelaire Ravensworth** confirmed (no one else has the surname).
- **C3 verbs:** still the context-click model; see the directive-vs-build audit. Least-resistance path: keep the hidden 9-verb bar.

**Still open for CEC:**
1. **Foreshadowing from "Pier 1 in Act 1" (t355u).** Option (a) beach and Pier 3 only (recommended), or (b) a Pier 1 figure heard from the Pier 3 end.
2. **The P3.08 lyric** (CEC's song, not written).
3. **Act 3 two-character play vs Watcher-only.** The directive describes Dual-Character Synthesis; t345u / t407u say Watcher-only. **Not decided here.**
4. **Piano / Eighth Channel stage** if Baudelaire walks as the third walker.
5. **P2.12 slang word, P2.19 plaque, epilogue card:** proposals in the t356u answers file; CEC to pick.
6. **Chauncy:** I picked Brother Felix (t357u rulings §1); say if another eel should take the name. CEC's t359u "good idea about the Humanfish" closed the packing, not this rename by name.
7. **Eight Humanfish in the pail — closed by t359u.** All eight stay; the other seven are half Old Tobias's size; the pail is 1.26 / 1.18 / 0.82 m. Cut-to-3 is retired.
8. **Ambrose → Mordecai**, still in some docs.
9. **Giles is one man; Pip and Pip Doyle stay two people** (t356u proposals). CEC has not separately confirmed Giles; Pip / Pip Doyle is confirmed by "keep Pip Doyle."

---

## 6. Method and limits

- **Searched:** `game/game/**`, `game/scripts`, `game/rooms`, `game/scenes`, `game/dialogue`, `game/npc_config.cfg`, `game/assets/**/*.json` on `origin/main` (`95889cd`).
- **"0 hits"** means the case-insensitive name or flag doesn't appear in those files.
- **Open PRs** count as PARTIAL, never BUILT.
- **Models:** what's in `game/assets` and placed by a layout counts as BUILT. A model in `harbour-finish` or used only in a preview test is PARTIAL.
- **Not checked:**
  - Whether each BUILT layer actually runs in the current build (no Godot run, to save disk and time).
  - The contents of LFS GLBs other than node names.
  - Line-level correctness of the 160 Watcher lines.
- **Counts:** every table row is counted by its first status word (MISSING or PARTIAL) and its first lane word. Every bullet under a "BUILT" heading is counted as BUILT, by the lane in brackets. "Shared" rows are counted once, not per act.
- **Paper only.** No repo or game edit, no commit, no new worktree. The scratch extract is at `/workspace/inspira-gaplist/main` (4.5 MB, text files only).
