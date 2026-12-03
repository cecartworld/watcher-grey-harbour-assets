# Interaction audit, crow rapport and Bureau forms (CEC t356u)

**Status: PROPOSED, paper only.** Written 2 Dec 2026 (PT). Authorizing owner message: pt356u (CEC t356u, 11:44 AM PT). No commit, no push, no repo or game edits, no PUZZLES.md edits.
Backups of every note I changed: `/tmp/<name>_pre_t356u.bak`.

**Caveat on the directive:** I could not save CEC's directive verbatim (see `reference/INTERACTION_UX_DIRECTIVE_CEC_20261202.md`). This audit follows the instructions as relayed to me: left-click main contextual action, right-click examine / thought, per-character hover labels, `on_interact` / `on_look` / `on_item_used`, close-but-wrong feedback, generous hotspots, no dead ends, swap-order-safe state. If the directive says more than that, re-check this file against it.

**Method limit:** the verbs come from the Act 1–3 note tables (the CORE verb columns) and PZ; I mapped them, I did not re-read every PZ cell. Names of code objects (`on_interact` etc.) are Popochiu 2.2.0 conventions; nothing here is built.

## 1. Result

All **65 CORE rows** (8 / 39 / 18) audited.

| Verdict | Count | Meaning |
|---|---|---|
| OK | 43 | maps one-to-one to left-click / right-click / item-drag |
| WIRE | 11 | no design change; an explicit contextual-label or menu decision is needed (mostly "left-click the Watcher is both talk and binoculars", and the character swaps) |
| FIX | 6 | worked only via the **Anchor** verb; replacement below |
| REWRITE | 4 | rewritten by CEC t356u (Bureau forms ×2, crow feeding ×2) |
| N/A | 1 | P2.207 Valiant, parked |

- **Touched: 21 of 65** need an edit in the wiring, 43 map as they stand.
- **Needing real redesign: none.** The six FIX rows (P2.12, P2.20, P2.36, P2.77, P3.08, P3.15) change *how the player waits*, not what the puzzle asks. The four REWRITE rows are CEC's own changes.
- Nothing depended on **Eye vs Mouth vs Hand** to be solvable: every such split becomes right-click (look) / left-click (talk or take) / item-drag (give or use).
- Also depended on Anchor but not in the 65: Act 1 `T_DAY1_HIGH` shortcut (CEC t335u), the Tavern hearth night wait (Thread C `T_NIGHT`), Tavern/pier-end night waits, the "run out of things, Anchor to the next Day" safety valve, P2.44 (stand next to a posing tourist). All move to rest-spot hotspots.

## 2. The interaction model (proposed)

| Input | Does | Notes |
|---|---|---|
| Left-click hotspot / NPC | The one best contextual action: talk, take, open, use, climb, knock, wait | `on_interact`. If an NPC has several options, left-click opens their topic menu (no second verb) |
| Right-click hotspot / NPC | Examine, or the active character's thought | `on_look` |
| Drag inventory item onto a hotspot / NPC | Use or give | `on_item_used`; wrong item returns to the bag with a **close-but-wrong line** (never "That doesn't work") |
| Left-click a rest spot | "Sit and wait ..." when something is pending (tide, dawn, dusk, night); otherwise a thought line | replaces **Anchor**. Rest spots: beach bench, Tavern hearth, Lookout bench, Pier 3/4 end, Lighthouse Beach groyne. Never a verb, never a menu |
| Character swap (Act 2 only) | At the two set points P2.98 / P2.99 | CEC t342u. Act 3 is Watcher-only, see section 8 |

**Hover labels, per active character** (examples, PROPOSED; the string table is data-only):

| Hotspot | Revenant (ghostly) | Watcher (investigative) |
|---|---|---|
| Lunch table | "Listen in" | "Take a note" |
| Bench | "Rest a while" | "Sit" |
| Picnic table (Giles) | "Linger" | "Observe" |
| Lock | "Press against the cold iron" | "Try the key" |
| Crow (with seed) | "Scatter seed" | "Feed the crow" |
| Library door | "Drift through the gap" | "Knock" |
| Plaque | "Trace the letters" | "Read the plaque" |

Right-click always names or thinks the hotspot in the active character's voice (one line each, `look_text` split into `look_text_revenant` / `look_text_watcher`).

**Generous hotspots:** hit-box at least 1.4 times the visual, extended to the walkable floor in front; a hotspot never needs a pixel-precise click.
**No dead ends:** every gate has a left-click that explains what is missing (close-but-wrong line) and, where it is time, a rest-spot offer.

## 3. The 65-row audit

Legend: L = left-click, R = right-click, item = drag an item, swap = character swap.

| Act | Id | Puzzle | Left-click | Right-click | Item / swap | Verdict | Note |
|---|---|---|---|---|---|---|---|
| A1 | P1.01 | Find the soggy journal; wake-up walk-over | Take journal (label: Revenant 'Gather what the tide left') | Examine journal / shell | — | OK |  |
| A1 | P1.02 | Ask the Watcher to share his binoculars | Left-click the Watcher: dialogue menu, top line 'May I see what you see?' (after `F_LENSES`: 'Look through the binoculars') | Right-click Watcher: Revenant thought | — | WIRE | Talk and lens must not compete for one left-click: lens is a menu entry (Watcher hover: 'Ask the Watcher'). |
| A1 | P1.03 | Jelly Joy drop: pick up one | Take Jelly Joy | Examine candy / crowd | — | OK | Three per Day; the pickup is a left-click on the falling item. |
| A1 | P1.04 | Jelly Joy + lens view of the crab lunch table | Left-click the lunch table with the lens open; or drag Jelly Joy onto the table | Right-click table: thought | Item-use: Jelly Joy -> table (crabs shuffle, hook shown) | WIRE | Wrong item on table: close-but-wrong line (crabs ignore a shell, want sweet). |
| A1 | P1.05 | Library: the drawer and Rowena's debt (tide table) | Left-click Rowena: menu 'Forgive his debt'; left-click drawer to open | Right-click drawer: read the tide ('Eye') | — | OK | Both orders safe: drawer first or Rowena first. |
| A1 | P1.06 | Bureau Form 8 -> `I.harbour_pass` (Act 1 ends) | Left-click Thomasina; clerk crab brings the notecard form; left-click the sign line; left-click the clerk to hand it up | Right-click card: read it | Drag `I.tide_table` onto Thomasina (and the journal when asked) | REWRITE | CEC t356u: crab-sized flow, see 'Bureau forms' below. |
| A1 | P1.07 | Lens view of the blimp window (number) | Left-click Watcher: 'Look through the binoculars', pick the blimp view | Right-click: thought | — | OK |  |
| A1 | Rescue | Gordo in the diving suit ('Help!') | Left-click suit as Revenant: 'Whisper to the Watcher'; the Watcher yanks | Right-click suit: hear the muffled 'Help!' | — | WIRE | Revenant cannot pull; the left-click is a prompt to the Watcher (no dead end: Watcher also notices on a timer). |
| A2 | P2.01 | Hear the widower (Juniper) at lunch | Left-click lunch table (Revenant 'Listen in') | Right-click table | — | OK | Overhear, not conversation. |
| A2 | P2.02 | Giles the crab-eater at the picnic table | Left-click picnic table 'Linger'; he dozes after the dwell | Right-click Giles: examine | — | WIRE | Replace the Eye wait with a dwell timer near the table, no verb. |
| A2 | P2.03 | Take the anklet and the badge while he dozes | Take anklet; take badge | Right-click each | Wrong take (his lunch, notes): 'Not mine to lose.' | OK | One-off items: also re-findable (see safe-state). |
| A2 | P2.04 | Give the widower closure -> Form 12 -> `I.canoe_permit` | Left-click widower; clerk crab brings the Form 12 notecard; sign; hand up | Right-click card | Drag `I.shell_anklet` onto the widower | REWRITE | CEC t356u. |
| A2 | P2.06 | Tavern: Vespera/Brandy, the hum hint | Left-click bartender; left-click the jukebox/hum source | Right-click patron: thought | — | OK |  |
| A2 | P2.07 | Coins for the right-hand man (Hand coins) | Left-click NPC | Right-click | Drag `I.groten` onto NPC; wrong NPC: 'Not for him.' | OK |  |
| A2 | P2.09 | Fishermen: give item, then ask for a row | Left-click fisher (talk) | Right-click | Drag `I.fortune_ticket` / item onto fisher | OK |  |
| A2 | P2.10 | Mouth then lens: the Watcher's view of ... | Left-click Watcher: menu entry | Right-click Watcher | — | WIRE | Same Watcher menu rule as P1.02. |
| A2 | P2.11 | Booth: look, speak, slip Jelly Joy under the door | Left-click booth (listen/knock) | Right-click booth | Drag `I.jelly_joy` onto the booth door | OK | Replaces the Eye/Mouth/Hand split with look / click / item. |
| A2 | P2.12 | Dig site: slang match + interrogation, at deep night | Left-click Echo lead digger: topic menu; left-click rest spot to wait for `T_DEEP_NIGHT` | Right-click shovel / hole | — | FIX | **Anchor.** Replacement: rest-spot hotspots (S2). Slang match is a menu pick, not typed; see answers (b). |
| A2 | P2.13 | Overhear (night) | Left-click the overhearing spot | Right-click | — | OK |  |
| A2 | P2.14 | Dial the lamp number (Hand) | Left-click the dial; digits as sub-clicks | Right-click dial: number already seen? | — | OK | Generous dial hotspot; wrong number: a ring, not a lockout. |
| A2 | P2.16 | Crate code (Hand) | Left-click each combo wheel | Right-click crate | — | OK |  |
| A2 | P2.17 | Inside the blimp (Mouth, then lens) | Left-click Watcher menu: blimp view | Right-click | — | WIRE | Watcher menu rule. |
| A2 | P2.19 | Seahorse plaque: look, then touch (KEY B part) | Left-click the plaque (Revenant: 'Trace the letters') | Right-click plaque: inscription | Drag `I.neon_jar` / cloth to clean | OK | Inscription proposal in answers file. |
| A2 | P2.20 | Launch the canoe at first light (KEY A + B + C) | Left-click canoe 'Push off' (gated by the three keys); before dawn: close-but-wrong thought and a rest-spot offer | Right-click canoe: says what is missing | Drag keys onto the canoe not required (auto-check) | FIX | **Anchor.** Replacement: left-click canoe; if before dawn, the label offers 'Wait for first light' at any rest spot. |
| A2 | P2.21 | Mouth: ask | Left-click NPC | Right-click | — | OK |  |
| A2 | P2.22 | Rummage barter (give) | Left-click Rummage | Right-click | Drag neon jar / photo / bounty onto Rummage | OK | Three routes; wrong item returns to the bag. |
| A2 | P2.23 | Rummage: the first-keeper question | Left-click Rummage: topic menu | Right-click plaque: read the inscription first | — | OK |  |
| A2 | P2.25 | Eye: the lamp mark | Left-click lamp | Right-click lamp: examine | — | OK |  |
| A2 | P2.18 | Dial the number (Hand) | Left-click dial | Right-click | — | OK |  |
| A2 | P2.71 | Ask the fishermen | Left-click fishermen menu | Right-click | — | OK |  |
| A2 | P2.26 | Ask Hawthorne | Left-click Hawthorne menu | Right-click | — | OK |  |
| A2 | P2.35 | Use the key (Hand key) | Left-click lock | Right-click lock | Drag `I.key` onto lock; wrong key: 'Teeth don't line up.' | OK |  |
| A2 | P2.42 | Lantern for the keeper (give / tip it into the cart) | Left-click the hook as Revenant ('Rattle the hook') | Right-click lantern | Drag `I.brother_lantern` onto the keeper (Watcher is the one who gives) | WIRE | Per CEC Q1 Alistair hands the lantern over; confirm the Revenant's role is the hook rattle, not giving. |
| A2 | P2.36 | Lookout bench at dusk | Left-click bench: 'Sit and wait for the light' (only when something is pending) | Right-click bench: thought | — | FIX | **Anchor.** Replacement: bench becomes a rest-spot hotspot. |
| A2 | P2.94 | Vane, coin telescope | Left-click Vane menu; left-click telescope | Right-click | Drag `I.coin` into telescope | OK |  |
| A2 | P2.37 | Eye: the Lookout view | Left-click telescope (coin first) | Right-click | Drag coin | OK |  |
| A2 | P2.38 | Cave: Eye + lamp | Left-click lamp: light; left-click the mark | Right-click walls | Drag the ember/lamp onto the mark | OK |  |
| A2 | P2.39 | Overhear | Left-click the overhearing spot | Right-click | — | OK |  |
| A2 | P2.40 | Selkie (Mouth) | Left-click Selkie menu | Right-click | Drag popcorn onto Selkie (never Hoodie seed) | OK |  |
| A2 | P2.97 | Eye then Mouth: the Lookout reveal | Left-click | Right-click first | — | OK |  |
| A2 | P2.98 | Set-point switch to the Watcher, then ask | Left-click the Watcher swap point; Watcher menu | Right-click | Character swap (S) | WIRE | Swap-order safety: see section 4. |
| A2 | P2.77 | Echo (Pages' stand): Mouth, and Anchor by the Echo | Left-click Echo; left-click bench/rail 'Linger by the stand' | Right-click Echo | — | FIX | **Anchor.** Replacement: dwell near the stand (no verb) or the rail rest-spot. |
| A2 | P2.79 | Eye: the page | Left-click page | Right-click page: read | — | OK |  |
| A2 | P2.99 | Set-point switch back | Left-click swap point | Right-click | Character swap (S) | WIRE | Swap-order safety. |
| A2 | P2.197 | Seed for tokens; feed the crows on 3 Days | Left-click any crow with seed (Revenant: 'Scatter seed'; Watcher: 'Feed the crow') | Right-click crow: examine | Drag `I.birdseed` onto any crow or feeding spot | REWRITE | CEC t356u: anywhere, plus rapport counter. |
| A2 | P2.228 | Corvid kinship `corvid_kin` 0-5 | Same feeding left-click | Right-click | Drag `I.birdseed` | REWRITE | Rapport counter. |
| A2 | P2.207 | Valiant (parked; counted, unbuilt) | — | — | — | N/A | Parked; no interaction to audit. |
| A3 | P3.01 | Hawthorne lights the lamp (cutscene) | — | — | — | OK | No verb. |
| A3 | P3.02 | Folded Messengers: lift, draw in with the oar, photograph | Left-click each messenger; left-click the oar; left-click the camera spots | Right-click messenger: thought | Drag oar onto messengers | OK | Watcher-only. |
| A3 | P3.03 | Hawthorne's logbook; maker's hand | Left-click logbook | Right-click: examine page | Drag specs/lens onto the page | OK |  |
| A3 | P3.04 | Knock at the Library until Rowena opens | Left-click the door: knock; repeat | Right-click door | — | OK | The click repeats the knock; no counter to fail. |
| A3 | P3.05 | Wet-ink desk, loupe, hook the pen | Left-click the pen; loupe on the note | Right-click note | Drag loupe onto note | OK |  |
| A3 | P3.07 | 41st lamp: carry the ember, open the glass | Left-click lamp glass | Right-click lamp | Drag ember lamp onto the 41st lamp | OK | Watcher carries it. |
| A3 | P3.08 | Song under Pier 2: ladder or grating, listen | Left-click ladder (climb) or grating ('Hold still and listen'; cancelable ~20 s) | Right-click grating: thought | — | FIX | **Anchor.** Replacement: a timed 'Listen' left-click on the grating (accumulates if interrupted). |
| A3 | P3.09 | The older reflection in the black water | Left-click the water (Watcher: 'Look into the water') | Right-click: Revenant counsel line | — | OK |  |
| A3 | P3.11 | Procession forms (cutscene) | — | — | — | OK | No verb. |
| A3 | P3.11b | Crossing: draw the pin, lift boat, row | Left-click pin; left-click boat; left-click oars/slip | Right-click | — | OK |  |
| A3 | P3.12 | Red booth rings; binoculars to the sky | Left-click booth (answer); left-click Watcher lens menu or sky hotspot | Right-click sky | — | WIRE | Watcher lens rule: direct sky hotspot is easier than a menu. |
| A3 | P3.13 | Woods edge: 'Who keeps the keeper?' | Left-click the figure: topic menu | Right-click | — | OK |  |
| A3 | P3.15 | The Grey Fedora's sentence: stay about 20 s | Left-click the sentence spot: 'Stand and hear him out' (scripted hold; walking away cancels, progress kept) | Right-click: thought | — | FIX | **Anchor.** Replacement: left-click hold, no input needed afterwards, cancelable. |
| A3 | P3.16 | Ring the tide-bell | Left-click bell | Right-click bell | — | OK |  |
| A3 | P3.17 | The choice at the lamp (rest or stay) | Left-click lamp: choice menu | Right-click | — | OK |  |
| A3 | P3.18 | Ending menu | Left-click choice | Right-click: describe ending | — | OK |  |
| A3 | P2.137 | Copper Ferris, look from the top | Left-click ticket booth; left-click the car; left-click the saucer view | Right-click saucer: thought | Drag `I.groten` onto booth | OK | First look free. |
| A3 | Scorpions | Sea Scorpions: throw popcorn from the pocket | Left-click the ship ('Throw popcorn') | Right-click ship | Pocket item auto-offered | WIRE | The throw needs building (A3 note row 18). |

## 4. Fair replacements for the six Anchor rows, swap-order safety, safe state

**FIX rows (Anchor):**

| Id | Old | New (fair, no hidden verb) |
|---|---|---|
| P2.12 | Anchor till `T_DEEP_NIGHT`, then interrogate | Any rest spot offers "Wait for the small hours". At night the lead digger's topic menu opens with the slang option highlighted in the journal |
| P2.20 | Anchor until first light, then launch | Left-click the canoe with KEY A, B, C: "Push off". Before dawn it says "Not before first light" and the nearest rest spot offers the wait |
| P2.36 | Anchor on the Lookout bench at dusk | The bench is a rest-spot hotspot; label only appears while the Lookout beat is pending (otherwise a thought line) |
| P2.77 / 78 | Anchor by the Echo to catch fragments | Fragments arrive by dwelling within about 3 m of Pages' stand (20 s total, progress kept) or at the rail rest spot; no verb |
| P3.08 | Anchor, listen under Pier 2 | Left-click the grating: "Hold still and listen" (about 20 s, cancel by walking, progress kept). The ladder route is unchanged |
| P3.15 | Anchor about 20 s at the sentence | Left-click the sentence spot: "Stand and hear him out". One click, then no input; walking away cancels and keeps progress |

**Swap-order safety (P2.98 / P2.99, CEC t342u):** the switch is allowed only at the two set points. Either character may do his half first; every gate flag is set by *whichever* character does the action; item ownership is shared (an item picked up by the Revenant is in the shared bag; a Watcher-only item is flagged so the Revenant's drag says "He has it"). If the player switches back before finishing, nothing is lost: state is saved per puzzle, not per character.

**Safe-state check on consumables (nothing required is destroyed without a recovery):**

| Item | Used in | Recovery if spent wrongly |
|---|---|---|
| `I.shell_anklet`, `I.psycorp_badge` | P2.03 / P2.04 | Wrong give is refused and returns to the bag. The anklet is consumed only by the widower; the badge is kept |
| `I.jelly_joy` | P1.04, P2.03, P2.11 | Three fall per Day; always replaceable |
| `I.neon_jar` | P2.19, P2.22 | Three jars; P2.22 has two other barter routes |
| `I.brother_lantern` | P2.42 | Re-given by Alistair if the Revenant's rattle misses |
| `I.birdseed` | crows | Not required by any CORE row (P2.197 uses it for a safe, re-buyable Groten reward) |
| `I.future_pen` / ember | P3.05 / P3.07 | Each has a fallback (22:00 timer for the pen); the ember is a Watcher-only carry |

Wrong item on a wrong hotspot never consumes it. Every "give" is two clicks (drag, then confirm) when the item is unique.

## 5. Crow rapport (CEC t356u: feed anywhere, rapport grows, more crows nearby)

- **One counter, no new system.** Reuse P2.228 `corvid_kin` as the rapport counter and add `crow_feeds` (total feeds, uncapped, saved). Feeding works on **any crow in sight**, not just at feeding spots: drag `I.birdseed` onto a crow, or left-click the seed dish at the Lookout. The Plaza fountain and the Lookout (draft PRs #13 / #14) stay as *fixed* spots, now just two of many.
- **Rapport effect.** Each feed: `crow_feeds` +1; `corvid_kin` +1 once per Day (existing cap, up to 5). Crows near the player = `corvid_kin` (0-5), perching on roofs, rails and lamp posts in whichever room the player is in; they follow across rooms. At 5 they walk the bench at dusk. They never block hotspots (perches are above the hit-box line).
- **No CORE row breaks.** P2.197 (3 different Days) now counts feeding anywhere. P2.228 is optional payoff. No CORE puzzle needs a crow, and every required reward has a low-rapport route (v42 soft-lock check holds). Act 1 has no seed, so crows there are scenery only.
- **Align with PRs #13 / #14:** #13 (`lookout_crow_feeding.gd`) stays valid: it says the Lookout is "an additional feeding spot ... works exactly like the Plaza" (CEC 11 Nov 2026, 11:53 PM PT). What changes: the Plaza is no longer special, and `STUB_NO_PATH` should call the shared `crow_feeds` / `corvid_kin` API instead of a Lookout-only counter. #14 (Arthur's seed dressing) is art only and needs no change. Neither PR should merge before CEC says yes (both are marked "needs CEC's own yes").

## 6. Bureau forms (CEC t356u: crab-sized, notecard forms, handed up to the player)

**Rewrite of Form 8 (P1.06) and Form 12 (P2.04).** The Bureau interior is crab scale. A clerk crab carries the form out on a tray; it is a **notecard-sized** card. The same beat already exists in code: a Bureau-Crab walks up and hands the Watcher a pink late notice (`library_loop.gd`, `CRAB_HANDS`).

Flow (both forms; only the card text and the required item differ):
1. Left-click Thomasina Pâris at the counter (or the "TAKE A NUMBER" shell). She asks for what the form needs.
2. Drag the item onto her: Form 8 needs `I.tide_table` (then the journal when asked); Form 12 needs `I.shell_anklet` handed to the widower first. Wrong item: a close-but-wrong line ("Number, please. That is a shell.") and it returns to the bag.
3. A clerk (Nipper or Pinchley) scuttles out holding the card up. Right-click the card: read it. Left-click the "X" line: the signature appears.
4. The clerk climbs up the counter and takes the card; the stamp thumps; `I.harbour_pass` / `I.canoe_permit` is placed on the counter.
- **Form 8 line:** *"Cause of death?" "Pending." "Excellent."* (existing PZ). **Form 12 line:** *"Form 12: Widowed, Regrettably."*
- **Open canon call (CEC):** the Revenant is seen only by the Watcher. For the Bureau to hand *him* a card, the Bureau must see him. The only support in canon is the shell note ("the Bureau counts the people the sand forgets", `bureau_shell_note`, CEC approved 16 Oct). Proposal: the Bureau, and only the Bureau, files the Revenant as "Forgotten, unclaimed (1)", so the clerks do hand him the card. If CEC prefers the Revenant stay unseen: the card is placed on the counter edge "for the next in line" and the pen signs by itself (no change to the puzzle).

## 7. Conflicts with what is built (need CEC's call)

- `game/game/gui/gui.gd` extends the Popochiu `9_verb_high_res` template; the verb bar is hidden by default (`grey_harbour/show_verb_bar`). Adopting the bundled `simple_click` template regenerates `game/game/gui`, so `gui.gd` and every `V.*` dispatch in `game/npc/npc_hooks.gd` (about 20 checks) and room scripts (for example `rooms/demo/demo_room.gd` `_on_bg_input`, which already maps right-click to `V.LOOK_AT`) would need porting. Lowest risk: keep the hidden verb bar internally and drive the new contextual model on top of it.
- Hover text uses `E.get_current_command_name()` (the active command), so per-character hover labels need a new label source.
- `GHHotspot` has one `look_text`; per-character looks need two fields.
- Peg / Andria, Marlowe, Old Tobias pail position: see the gap list (A2-PE5, A1-PE8, A2-PE19, C8).

## 8. Directive vs canon: Act 3 "Dual-Character Synthesis"

As relayed to me, the directive describes an Act 3 where both characters take part. CEC canon (t345u, t407u, "Q4"): Act 3 is **Watcher-only**; the Revenant counsels (a right-click thought) and does not act. I applied swap-order safety to Act 2 only and left Act 3 Watcher-only. If CEC wants dual play in Act 3, that reopens P3.07, P3.11b, P3.16 and the Q4 fallbacks. **CEC's call.**

## Addendum, CEC t357u (PROPOSED, paper only)

The verbatim directive is now on disk (`reference/INTERACTION_UX_DIRECTIVE_CEC_20261202.md`, 4,414 B). I re-checked this audit against it. The 65-row map and the hidden-verb-bar recommendation still stand. Updates and the full directive-point table are in `inspira_directive_vs_build_PROPOSED_20261202.md`.

**Superseded here:** §6 (does the Bureau see the Revenant? interior / counter flow) is closed by t357u: crabs can see him; forms are left on the lunch table; no interior. §7's Peg/Andria body note is closed: Andria is voice-only; the Peg body is recommended for Vespera. §8 (Act 3 dual-character vs Watcher-only) stays **open**; not decided.

## Addendum, CEC t359u (PROPOSED, paper only)

CEC t359u (3 Dec 2026, 12:59 AM PT; authorizing id pt359u). Paper only. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md`.

The 65-row map, the hidden-verb-bar recommendation, and "crabs can see the Revenant / forms on the lunch table / no interior room" still stand. **Thomasina Pâris is restored as a receptionist**, not at an interior counter: she comes out the front door and leaves the notecard on `BUREAU_LunchSpot`. Reuse an existing clerk rig; do not add an interior room or change the GUI. The office clerks stay visible from outside through the already-built open roof, arched doorway, and `BUREAU_Interior` mesh. §8 stays open.
