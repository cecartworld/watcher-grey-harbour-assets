# The Watcher of Grey Harbour: Game Structure Plan

Status: **DRAFT v2 (Oct 16, 2026)**: modeled on *Thimbleweed Park*'s pacing (§8), and big through conversations rather than a big world [CANON]. Matches `PUZZLES.md` v13. Not committed.
Tags: **[CANON]** = CEC; **[PROPOSAL]** = mine. Ids (`R…`, `P…`, `W_…`, `F_…`) are from `PUZZLES.md`.

## 1. Targets [CANON]
- **Feel huge through rich character conversations and fun puzzles, not a huge world** [CANON v2]. Depth per NPC beats scene count.
- **Playtime:** up to ~15 hours. Longer only if there's real replay value or multiple endings.
- **Scenes:** 60–100+ locations (v2 aims at the low end, ≈ 70, and spends the saved effort on dialogue). Popochiu **alternate views and close-up scenes count**, and they're cheap to build.
- **Progressive unlocking** like *Return to Monkey Island*: a contained opening (all of Act 1 on and around the beach), then a couple of new areas open after each milestone, and the player returns to earlier places with new information.

## 2. Unlock order (tied to PUZZLES milestones) [PROPOSAL]
| Stage | Unlocked by | New areas | Returns with new info |
|---|---|---|---|
| **A1. The beach** (contained) | Start | Beach R1.01, Pier 3 end R1.02 (Watcher) | — |
| A1b | `T_DAY1_HIGH` (P1.04) | Pier Library R1.03 | — |
| A1c | P1.05 (tide table) | Bureau of Sand interior R1.04 | Beach (bottle P1.08) |
| **A2.0 Into town** | P1.06 harbour pass, `T_DAY1_DUSK` | Old Quay/Plaza R2.04, Market along Pier 3 R2.03, Grey Harbour Arcade R2.05, Grey Harbour Tavern R2.06 | Pier 3 (scientist, Thread A), Bureau lunch table |
| A2.1 The outer piers | First Act 2 Day (`W_CRATE`) | Pier 1 R2.01 (dial-out booth), Pier 2 R2.13, Pier 4 R2.13b | Beach (crate P2.16, Finkman, tourists) |
| A2.2 The cliff | Plume's wrong number (`J.wrong_number_lookout`) + `I.lookout_key` (Alistair) [built] | Cliff stairs & Lookout R2.10 (coin telescope: first look per story view free, then 1 Groten; plate *Property of The Bureau of Sand*) | Market (Brackett brothers), beach (telescope view) |
| A2.2b Pages' stand | `telescope_saw_pages_stand` (coin telescope view) [v25] | Liquid Lief stand appears on the Market deck (CS.19, P2.77) → jars, Echo fragments P2.78, 3rd reading sighting P2.88, then `hooded_echo_hideout_path` P2.79 | Market pier |
| A2.2c Vane's shack | `met_vane_lookout` [v25] | Red stilt shack R2.10a at the stair foot by the thicket (P2.103–P2.105) | Pier Library (overdue almanack) |
| A2.3 The cave | P2.37 (which bush?) | Foot of the rock wall R2.11, torch-lit cave R2.12 | Market (`W_ATLANTEANS`), Watcher |
| A2.4 Night harbour | `T_NIGHT` after Thread C starts | Night variants: beach booth, Echoes' dig, buoy/Sirena lens view | Beach booth, Pier 1 |
| A2.5 Frog rain | `W_FROG_RAIN` | Frog-rain variants of the exteriors (overlay) | Arcade, Tavern, Library, Bureau (P2.48–P2.50) |
| **A2.6 Beyond the harbour** | P2.20 (keys A + B + C) | Pier 5 Boathouse slipway R2.02 → Canoe R2.07 → Whale belly R2.08 (Rummage) → Lighthouse Beach R2.09 | Arcade/beach/piers (detector sweeps P2.27) |
| A2.7 The light | P2.26 (key handed to Hawthorne) | Lighthouse interior (tour) → **Act 3** | — |
| **A3. The Watcher's night** | `Globals.set_act(3)` | Lighthouse floors, lamp room, gallery; harbour at night as the Watcher | Earlier places, now as the Watcher (Act 3 to be designed) |
| **Later update** | Post-launch | Pirate ship RL.01 (PL.01–PL.02) | Rummage (compass payoff) |
| **Part two** | — | PSY-CORP Sea Lab (seen only in v1) [CANON] | — |

Rule: each stage opens **1–4 areas**, never the whole map at once. The map's fast-travel only lists unlocked areas.

## 3. Scene list and counts (v2: trimmed) [PROPOSAL]
**Status:** *Built* = exists now (main 3D harbour world `scenes/main.tscn` + `world-expansion-v6` zones; `rooms/beach`; interiors `int_arcade`, `int_tavern`, `int_times`). *Partial* = geometry elsewhere (e.g. `godot-pier-v63-bureau-lighthouse`). *New* = to build.
**v2 trim rule:** keep an alt view or close-up only if it holds a puzzle, a clue or a conversation. Pure "mood" variants become lighting/overlay states of the same room and are not counted.

### Act 1 (≈ 14 scenes; was 16)
| Kind | Scenes | Status |
|---|---|---|
| Base rooms (4) | Beach; Pier 3 end; Pier Library; Bureau of Sand interior | Beach, Pier 3 built; Library new; Bureau partial |
| Alt views (4) | Beach booth (outside); Bureau lunch table; Library card drawer wall; Pier 3 under-pier ladder | Variants of built rooms |
| Close-ups (6) | Journal; lens view (one shared binoculars mask); blimp window; card drawer; Form 8 desk; lab bottle note | New, cheap 2D |
Cut to states: beach at night, beach high tide.

### Act 2 (≈ 44 scenes; was 58)
| Kind | Scenes | Status |
|---|---|---|
| Base rooms (14) | Pier 1; Pier 2 (+ Pier 4 as the same room re-dressed); Pier 5 Boathouse slipway; Market (Pier 3); Old Quay/Plaza; Arcade; Tavern; Canoe; Whale belly; Lighthouse Beach; Cliff stairs & Lookout; Foot of the rock wall; Torch-lit cave; Lighthouse door/grounds | As in v1 |
| Alt views (12) | 1 Market tent interior (props swapped per tent); night beach booth (Scenes A/B); Echoes' dig; Tavern hearth corner; Arcade prize counter; Lookout bench at dusk; Selkie's chamber; bushes around the lighthouse; Bureau party (P2.32); Finkman pitch crowd; whale mouth from Pier 5; Market Day | Variants |
| Close-ups (18) | Lens views ×5 (one mask, 5 images); telescope view; Pier 1 phone + directory; beach phone; Salvoltar's ball; crate lock; seahorse plaque; Rummage's shelves; Hawthorne's note; Victrola; Specimen 23; Polaroid frame (one scene, swaps whale/ghost/PSY-CORP); arcade cabinet (one scene hosting the minigames); fortune ticket | New 2D; minigames see §6 |
Cut to states: frog rain (overlay on every exterior), tourist crowds, second tent, Market tent ×2 → ×1.

### Act 3 (≈ 12 scenes; was 14; outline only)
Base 5 (lighthouse ground floor, stairwell, keeper's room, lamp room, gallery); alt views 3 (harbour at night as the Watcher: Pier 3/Market, Lookout, cave); close-ups 4 (lamp mechanism, Hawthorne's logbook, final lab bottle, ending shots).

### Later update (≈ 3): RL.01 deck, wheel/compass close-up, Rummage payoff.

**Total v1 ≈ 70 scenes** (14 + 44 + 12), **≈ 73 with the later update**. Still inside 60–100+.

### 3.1 Dialogue-chain budget [PROPOSAL]
A **chain** = one topic tree: 3–5 choices per node, 2–4 levels deep, some topics **gated** (unlock from a journal entry or item, §8) and some that **exhaust** (one-time, then close). Every main NPC gets chains that **change after milestones**, so revisiting is worth it.
| Act | Speaking NPCs | Chains | Avg per NPC | Revisit variants |
|---|---|---|---|---|
| Act 1 | ≈ 8 (Watcher, Rowena, Bureau-Crabs ×3, receptionist Thomasina, Jelly Joy crowd, buoy voice) | ≈ 30 | 3–4 | 1 per NPC at Act 1 end |
| Act 2 | ≈ 30 (Watcher, Rowena, Vane, Alistair, Finkman, Rummage, Hawthorne, Selkie, Specimen 23, Ambrose, Hiram, Morwenna, Clementine, Gideon, Vespera, Thistle, Giles Weatherwax, widower crab, Midnight Caller, Echo digger, Atlanteans, tourists ×3, Salvoltar, cashier, MEAT Clown, merchants ×3) | ≈ 120 | 4 (main cast 6–10, bit parts 1–2) | 2–3 per main NPC (after crate, frog rain, cave, canoe) |
| Act 3 | ≈ 8 | ≈ 25 | 3 | — |
| **Total** | **≈ 40** | **≈ 175** | | |
Main cast with the deepest trees (8–10 chains each): the Watcher, Rummage, Rowena, Finkman, Vane, Selkie.

## 4. Hours per act (v2) [PROPOSAL]
Time moves from walking to **talking**: fewer scenes, longer conversations.
| Act | Critical path | With optional content | Of which dialogue |
|---|---|---|---|
| Act 1 | 1.5 h | 2 h | ~40% |
| Act 2 | 7 h | 10.5 h | ~45% (incl. dual play and eavesdrops, §5B) |
| Act 3 | 2 h | 2.5 h | ~35% |
| **Total** | **≈ 10.5 h** | **≈ 15 h** | At the 15 h cap |

## 5. Multiple endings and replay hooks [PROPOSAL] (superseded by §5A for endings)
**Ending variants (all end on the part-two cliffhanger: the last PSY-CORP lab bottle, "They're moving me tonight.", and a light going out at the Sea Lab [CANON frame]):**
1. **"The Keeper's Light"** (default): the light is restored; Selkie's secret is known only to the Revenant and the Watcher.
2. **"The Bride Hidden"**: if the player found Selkie (P2.40) and misled the Atlanteans (e.g. let the buoy misdirect stand, P2.41), Selkie stays safe; final shot of her at the cave mouth.
3. **"Evidence"**: if the player kept the PSY-CORP photo (P2.45) and the ghost photo (P2.44), the Grey Harbour Times (built `int_times`) runs the story; PSY-CORP's blimp turns away in the last shot.
- Small epilogue cards for: the Brackett brothers reconciled (P2.42), Rummage's ship fund (P2.27 bounty), Rowena and Oliver (P2.47), Finkman's spectacles (P2.43).

**Replay hooks:**
- **Choice paths:** pirate-guard paths A/B (PL.01, later update); key from jar vs Polaroid vs bounty (P2.22/P2.27); Salvoltar via Groten vs tokens vs Ambrose (P2.07/P2.52).
- **Optional threads:** Thread D (cliff/cave/Selkie), the frog Q&A (different questions, different answers), all 6 bottle notes, Finkman's gadget, tourists' photos, Market Day, MEAT Clown events.
- **Arcade:** high scores and the full prize shelf (tide-proof pouch, whistle, kazoo, mystery box).
- **Collectibles:** slang words, journal sketches, buoy announcements heard, Polaroids.
- **Randomised days:** Finkman's pier, tourist spots, bottle landing spots, buoy lines.

## 5A. Multiple endings and cutscenes (v3, Maniac Mansion-style) [CANON request; content PROPOSAL]
Each ending unlocks only when its **dialogue chain** is completed and its **key reveal** is spoken. At the final beat of Act 3 the Watcher picks from the endings he has unlocked (like *Maniac Mansion*, different paths give different finales). Ending 1 is always available. Replacing the 3 proposals in §5 with 5 endings.

**Shared cliffhanger rule (all endings):** the PSY-CORP Sea Lab is never visited, and Oliver Mantleby is not rescued. Every ending closes on the last PSY-CORP lab bottle (*"They're moving me tonight."*) and a light going out at the Sea Lab (`PUZZLES.md` §10).

| # | Ending | Gating dialogue chain | Key reveal | Required journal entries / items | Cliffhanger fit |
|---|---|---|---|---|---|
| 1 | **The Keeper's Light** (default) | Hawthorne Melody: "The light" → "The tour" (P2.26) | *"The light was never for ships. It's for whoever is still out there."* | J.lamp_number; I.lighthouse_key handed over (P2.26) | Lamp relit; its beam sweeps the Sea Lab, a window flickers back, then the bottle |
| 2 | **The Bride Hidden** | Selkie: "Why did you run?" → "The men at the Market" → "Will you go back?" (P2.40), then the Watcher: "Blankets" | *"Atlanteans don't hunt runaways. They hunt heirs."* (why they want her, half-told; the full reason stays open) | J.watcher_supplies, J.siren_buoy, J.not_sirena; I.white_lace; F_SELKIE_KNOWN; **J.selkie_reply + I.atlantean_pearl** (P2.59) | Selkie stays hidden; she hears the bottle land and says *"Your octopus friend writes like a prisoner."* |
| 3 | **Evidence** | Grey Harbour Times hawker (int_times): "A story for the paper" → shows photos; Watcher: "I am the news"; **Magdalene Corvus** signs as witness | PSY-CORP is dumping glowing jars into the harbour, on film, and the Professor's memo proves it's a planned "Harbour Calm Trial" | J.psycorp_photo, J.ghost_photo; I.psycorp_photo (kept); I.neon_jar ×1; **I.corvus_report** (P2.57) or J.corvus_postscript by raven (P2.61); **I.pages_memo** (P2.66) | Front page runs; the PSY-CORP blimp turns away; the Sea Lab goes dark (they're moving Oliver) |
| 4 | **Letters from Under the Glass** | Rowena: "This ink" (P2.47) → "My brother" → Specimen 23: "The one with eight arms?" (P2.50) | Oliver is alive and has been counting the pier lights to signal (the notes are a code) | J.mantleby, J.octo_note_1..5, J.frog_answers, **J.oliver_reply** (raven to the Sea Lab, P2.62); optional J.pages_memo adds the line *"Relocation of Subject B: approved"* | Rowena lights a lantern answer at the Library window; the last bottle replies *"They're moving me tonight."* |
| 5 | **The Brothers' Flag** | Vane Brackett: "Your brother" → "The ship" (P2.42); Alistair: "Your brother"; Rummage: "Your ship" | The freebooter who stole Rummage's ship sails for PSY-CORP | J.keeper_tale, J.rummage_ship, J.vane_dream, **J.vane_reply, J.rummage_reply** (P2.60), **J.rummage_final** (P2.72); I.brother_lantern hung (P2.42) | The brothers' flag-lantern signals Rummage; the stolen ship is seen leaving the Sea Lab; then the bottle |
| 6 | **The End of the Sentence** (optional coda after any ending) [CEC approved v35] | Widow/Fedora (P2.219, P3.15) → Pale Child under Pier 2 (P3.08–10) → the Watcher stays (P3.15) | *"...Later. ...Yes. I will be here, later."* (how he watches, never what he watches FOR) | `sentence_finished`, `J.older_reflection`, `J.note30_hand`, `I.black_rose` | Coda CS.28, then the shared CS.12 bottle |

**Magdalene's role:** she leaves before the finale (the morning after P2.26) but her report is required for Ending 3, and her interviews (J.giles_slip, J.atlantean_word) add lines to Endings 4 and 2. Her card stays in the journal.

Rules: the journal shows each ending as a locked page with a hint once its chain starts (Thimbleweed-style hint, §7). Endings 2–5 can be replayed from a save before Act 3.

### Cutscenes (skippable, ~2 min each)
Prerecorded scenes between characters that show a new discovery. **Every cutscene is skippable; a skipped cutscene is saved to the Journal ("Scenes" page) and can be replayed any time.**
| id | Trigger | Characters | Beat | Length |
|---|---|---|---|---|
| CS.01 | P1.01 (journal found) | Watcher, Revenant | The Watcher can see the ghost; *"Keep it, until some of my questions are answered."* | ~2 min |
| CS.02 | P1.07 (blimp window) | PSY-CORP scientist in the blimp (Giles Weatherwax), Watcher | A number written carefully on the glass; the blimp drifts on | ~1.5 min |
| CS.03 | P2.16 (crate opened) | Revenant, PSY-CORP scientists, buoy voice | Glowing jars; scientists start searching the harbour (W_SCI_n) | ~2 min |
| CS.04 | P2.13 (Scene B, the ring around the booth) | Hooded Echoes, Midnight Caller | The cut telephone wire; *"Do not answer anyway."* | ~2 min |
| CS.05 | P2.21 (meet Rummage) | Rummage, Revenant, the whale | Walking into the whale; Rummage sees the ghost; his stolen ship | ~2 min |
| CS.06 | P2.42 (the keeper's trade) | Vane Brackett, Alistair Brackett (at a distance) | The flag-lantern lit; across the harbour, Alistair laughs | ~2 min |
| CS.07 | P2.48 (frog rain) | Buoy voice, the Watcher, Arcade cashier | Forecast, the downpour, skee ball and overheard news | ~2 min |
| CS.08 | P2.39 (Atlanteans at the Market) | Three Atlanteans, merchants, bystander | Booth to booth; *"Is she the Siren who sings on the buoy under the Moonlight?"* | ~2 min |
| CS.09 | P2.40 (Swim-away Bride reveal) | Selkie, Watcher, Revenant | The torch-lit cave; why the Watcher brings blankets | ~2 min |
| CS.10 | P2.47 (the ink she knows) | Rowena Mantleby, Revenant | She knows the ink: her brother Oliver, at the PSY-CORP Sea Lab | ~2 min |
| CS.11 | P2.26 (the lighthouse tour) | Hawthorne Melody, Revenant, Watcher | The key handed over; inside the light; hand-off to Act 3 | ~2 min |
| CS.13 | P2.53 (Magdalene arrives) | Magdalene Corvus, Revenant, Vespera, Tavern regulars | Her brass gauge swings to the Revenant; she looks right at him: *"Well. You're new."* | ~2 min |
| CS.14 | P2.62 (Under the glass) | Muninn, Huginn, the Watcher, Rowena (waiting at the Library window) | Muninn flies out over the fog to the Sea Lab window (seen from outside only); a tentacle taps the glass; she returns wet with an ink-stained feather and a reply that says almost nothing | ~2 min |
| CS.15 | P2.65 (Tavern ejection) | Professor Pages, Vespera, Harold, Hiram, Morwenna, regulars | His questions go too far; the regulars bristle; Vespera bundles him out; papers everywhere; he gathers them, counts, nods, leaves. Camera lingers on one sheet sliding into the spittoon | ~2 min |
| CS.18 | `sighting_1_beach_bench` (= `first_watcher_reading_sighting`; the Watcher seen reading on the **beach bench**, moved from the Pier 3 bench v23) → `book_recognized` | Watcher, Revenant | Short close-up: the soggy cover of *The Old Man and the Sea* in the Watcher's hands (Ep37 reading prop); the Revenant recognises it; control returns in place; foreshadows the Library book loop (P2.80–P2.85) | ~20 s, skippable |
| CS.19 | P2.77 (first in-person visit to the Liquid Lief table; optional; **locked until `telescope_saw_pages_stand`**, the coin-telescope view from the Lookout, v25) | Professor Pages, Hooded Echo | Pages offers (never sells); the Echo's hood turns to the crate, never to Pages; returns control in place | ~30 s, skippable |
| CS.23 | P3.01 | The beam crosses the Moon. A paper boat touches the Watcher's boot | ~40 s |
| CS.24 | P3.05 | Close-up: wet ink, the loupe, two hands of the same writing, one older. No explanation | ~30 s |
| CS.25 | P3.09 | Under the pier: the child sings; the water shows an older woman singing the same note. Ripples. The child doesn't look down | ~45 s |
| CS.26 | P3.11 | Nimbus closes his ledger; lanterns; the line begins, slow | ~60 s |
| CS.27 | P3.15 | The Widow: *"Do you remember my funeral?"* A long pause. He stays. *"...There. Now you've been."* The Fedora tips his hat and is gone | ~90 s |
| CS.28 | Ending 6 coda | Dawn grey. The Watcher on the beach bench, the journal empty, a new note in wet ink: *"Later."* *"...Yes. I will be here, later."* Then CS.12 | ~90 s |
| CS.29 | P2.220 (after meeting Rummage) | "Two in the whale": Rummage: *"Two of you. One shadow. Odd sort of crew."*; the Watcher nearly gives back the journal, keeps it | ~40 s |
| CS.12 | Act 3 finale (any ending) | Ending cast + last lab bottle | The chosen ending, then *"They're moving me tonight."* and a light out at the Sea Lab | ~2 min |

## 5B. Dual-character play and the Watcher's tools (v3) [CANON idea; design PROPOSAL]
- **Acts 1–2a:** play the Revenant; the Watcher is an ally you ask to act (fetch the journal, raise binoculars, send ravens, use his tools).
- **Hand-off (P2.68):** once Rummage's key is won, switch freely between the two (Maniac Mansion-style). Each keeps his own inventory. Revenant: walls, doors, unseen, short water floats. Watcher: heavy/wet things, tools, people who can't see ghosts, rowing.
- **v35 amendment [CEC approved]:** the hand-off now happens at **P2.220**, right after meeting Rummage in the whale (P2.21). P2.68 stays as "The baton, part two". Gentle gates (rowboat chained until key; Watcher avoids the Atlanteans; lighthouse door until P2.71; Rummage closes trades with the Revenant) are in PUZZLES "Act 3 / v35 amendment".
- **Eavesdropping [CANON v18]:** when the player controls the Watcher, the Revenant stays **visible but silent** when nearby. Core loop: the Watcher wants information about someone → switch to the Revenant → **sit silently** (Anchor) near people sharing secrets → overhear → switch back; the Revenant passes it on and it becomes a journal entry. Before the hand-off the same works by reporting to the Watcher in conversation. Puzzles: P2.70, P2.73, P2.74.
- **Two-places puzzles:** P2.69 (booth + bushes), P2.70 (talk + search), P2.71 (the Watcher rows the Boathouse rowboat to the lighthouse; the Revenant drifts ahead).
- **Act 3 spine:** [CANON 2026-10-16] the Revenant was Hawthorne Melody's great-grandfather, the lighthouse's first lamp-maker; the rest is a proposal; see `BRAINSTORM.md` "Act 3 spine" (spirit box, fragment chain, inventor options, Times + birds finale).
- **Act 3:** stays **open and organic** [CANON]: dual play carries over by default, with the Watcher in front; no forced structure yet.
- **Tools:** binoculars, brass lie compass, very bright light, knot-tying dictionary, journal (`PUZZLES.md` §1.6), plus Rummage's metal detector, **lent to the Watcher** (P2.27).
- **Build note:** the switch is one Popochiu "active character" toggle; both characters already exist; no new rooms.
- **Hours:** dual play and eavesdrops add ~0.5 h to Act 2 (≈ 7 h critical / 10.5 h full); total ≈ 10.5 h critical, ≈ 15 h full (§4).

**Brainstorm:** symbolic and lore connections are in **`BRAINSTORM.md`** (proposals only).

## 6. Build-cost notes (least-token) [PROPOSAL]
- **Reuse first.** Exterior base rooms come from the existing 3D harbour (`main.tscn`, `world-expansion-v6`): a new Popochiu room is mostly a camera, walkable area and hotspots, not new art.
- **Alt views = state variants**, not new rooms: night, Market Day, frog rain (particle overlay + NPC umbrella pose), tourist crowds. One room script, several looks.
- **Close-ups = 2D scenes** with 1 image + a few hotspots (lens views share one binoculars mask; Polaroids share one frame).
- **Interiors:** Arcade, Tavern, Times are built. Library, Bureau interior, whale belly, cave, lighthouse interiors are the main new builds (5–6 rooms). Market tents can reuse one tent interior with swapped props.
- **Minigames:** skee ball and bowling share one timing-bar script; the 2 pinball tables share physics; the 2 videogames are one-button. Total ≈ 4 small builds. All skippable.
- **Act 3** uses night variants of Act 1–2 rooms plus the lighthouse interiors.

## 6A. World systems (v26b) [PROPOSAL]
- **Tourist waves:** canon baseline kept (a handful of regulars every 3rd Day from the start, `W_TOURISTS_n`); 5 stacking waves add crowds on top, keyed to outlandish events (oddities → whale → 55 ft seahorse → walrus cliff → Sirena's P2.41 buoy reveal). Tourists ask one question per wave, trade Polaroids, and wave 5 minstrels sing clue ballads. Cost: reuse 3 tourist meshes + palette swaps; barks from DIALOGUE_LORE §1.27. See PUZZLES P2.119–P2.121.
- **Newspaper (Grey Harbour Times):** `W_PAPER_n` each Day; 1–2 NPCs read it, the player reads over the shoulder; headline table in DIALOGUE_LORE §1A keyed to flags (reactive, foreshadow, filler, player tips). Exterior **Anonymous Tips** box at R2.04 (interior stays look-only). One printed tip per Day, never lost.
- **Typewriter:** lives at Vane's shack after P2.108; reused for letters A/B/C and tips.
- **Ambient events:** `W_SILVERSLIVER` (foggy nights), `W_TENTACLE` (days after P2.47), `W_WALRUS_DIVE`, `W_GREY_SHARK_SEASON`. Sky/sea billboards only, no colliders.
- **Lighthouse great glass:** third, strongest view tier (binoculars < Lookout coin telescope < lighthouse glass). CS.20 (Ape Escape, ~40 s, skippable) plays there.
- **Micro tiers (v27):** reading glasses (`F_SPECS`) < magnifying glass (`F_LOUPE`), the Watcher's like the binoculars; close views reuse one zoomed decal per target. All micro clues are optional or alternates.
- **Night & ferry (v27):** Lantern Market = 3 Market booths open every night (`T_NIGHT_n`); lobster unicyclist on Pier 4 (`W_LOBSTER`); ferry tender to Pier 1 on tourist and Market Days (`W_FERRY_n`); Salvoltar's ferry arrival fires `W_TOURIST_WAVE_S` (between waves 1 and 2, on top of the baseline).
- **Spec fold-in (v32):** marginalia (Watcher's book + 30 Library notes, `F_SPECS`/`F_LOUPE`), Folding The Fog poems as eggs/verses, corvid names for new things only, sailor glossary in dialogue, Gorm's bowline (alt route to vortex 3), Mr. Corbie the night sweeper (psychopomp).
- **Townsfolk tiers (v34):** T0 ambient barks/pass-bys, T1 single exchanges, T2 trees, T3 chains P2.212–219 (Thorne, Elsie, Augusta Jay, Merriweathers + Grey Fedora), H56–H60; Lynn on the barmaid model; Widow = canon black-rose ghost; Ingrid hair amendment. All optional, no soft-locks, Act 3 open.
- **Act 3, the Procession Night (v35):** one night, ~2 h, P3.01–P3.18, CS.23–29; dual play throughout; Pale Child's reflection = the Widow; Ending 6 coda; CEC slots (procession walkers, blank messenger photos, Return When Ready crate, hourly side beats). Total play 10–14+ h; Act 2 not trimmed.
- **Inspira v33 (CEC approved):** Terrific Lynn (Tavern hint stories), Valiant (Silversliver tie, P2.207), Ingrid (flowers, late Act 3), Moon telephone (Pier 1 early, reconnected TELLEFONE beach booth late; CRATER 2-7-2-8), Groten round (Valiant shells, Market, crows via Cookie's seed), Ravenhill, Little Rook & the Rookbys, Coffee-Headed Man wakes sleepers, Mr. Nimbus (P2.201–204), the Watcher's overdue book gag (P2.208–211); P2.189–P2.211, H47–H55, dialogue §1.41–1.47.
- **Eighth Passengers (v31):** R2.15 coach on the beach's west end (porch, 4 bedrooms), R2.15p pier, R2.15h hull (Absalom Wick). New tune each Day; Sirena sings along only after P2.41; late meta reveal that the Passengers play the soundtrack (P2.173).
- **Vane's radio (v30):** steampunk shortwave in R2.10a; codes found around town unlock music (0888/1840/1920/0023/0451), ship contacts (3 clues), the PSY-CORP rig line (2303 band B) and a Silversliver drift channel; MEAT Clown billboard at the Alley end (loupe clue).
- **Store & Surfers (v29b):** R2.14s general store (buy/trade/sell, soft Groten tap); night beach fire with the Sasquatch Surfers (they see the Revenant; lend pans); frozen nuggets → walrus (P2.161) → `surfers_owe` one rescue + one errand per night (always optional).
- **The Alley & the Woods (v29):** R2.14 Grey Harbour Alley behind the town (canon); walker ghost stories P2.155; the Woods recharge the Revenant at dusk and answer one question (KEEPER, P2.157) unlocking the Echo ledger page; the Woods' nature stays an Act 3 mystery.
- **Spirit energy & vortexes (v28c):** Revenant carry meter (exception on the v25b rule; nudge/tip stay default); 3 hidden vortexes by Twisted Junipers (thicket behind Vane's shack, cleft above Selkie's cave, lighthouse rocks) recharge it and give the Watcher timed spirit sight (ghosts, other Revenants, see-through walls, small telekinesis, Tavern safe). Nell's lantern is an alt route into P2.99. Tavern paintings + safe (P2.150–151); Jelly Joy jar at the bar (P2.152).
- **Attractions (v28b):** wave-gated: steam racer (wave 2, Pier 1), pirate tours (wave S, Pier 2), copper Ferris wheel (wave 3, Pier 4; day vantage, night via Nell). New small rooms: R2.06k Tavern kitchen, R2.03c Curio City back room, R2.13c Pier 2 fish cellar (Humanfish feedings P2.141–143). CS.22 (~25 s, skippable).
- **Finkman's beam (v27):** tuning-fork beam at his roaming pier spot (`F_FORKS`); 3-stage timing shimmer; overshoot reverts at the next Anchor. CS.21 (~35 s, skippable) stays a cutscene.

## 7. Thimbleweed Park patterns adopted
Public sources only; patterns, not content.

| # | Pattern | Source | Grey Harbour use |
|---|---|---|---|
| 1 | **Puzzle dependency chart, not a flowchart**; work backwards from each chain's goal; a "diamond" shape: one solve opens 2–3 puzzles that later collapse to one | Ron Gilbert, "Puzzle Dependency Charts", https://grumpygamer.com/puzzle_dependency_charts/ | `PUZZLES.md` §3 Mermaid charts. Act 2 opens 4 threads (A–D) that collapse into the canoe (P2.20), then the key/Hawthorne, then Act 3 |
| 2 | **Acts end in a bottleneck** (sense of completion; inventory can be culled) | same | Act 1 ends at P1.06 (Form 8); Act 2 at P2.26 (key handed over). Act-end inventory cull: spent items drop, journal keeps clues |
| 3 | **Never linear, never too much choice**; always several open puzzles so a stuck player can switch | Gilbert (same); and Hardcore Gaming 101 review, https://www.hardcoregaming101.net/thimbleweed-park/ | Each unlock stage (§2) keeps 2–4 puzzles open; Thread D and the optional events are always available as a side track |
| 4 | **Contained opening that teaches the basics, then the world opens** (TWP: a small self-contained area first; the rest after a map) | "Tutorials", https://blog.thimbleweedpark.com/tutorials.html; Hardcore Gaming 101 | Act 1 confined to the beach (§2 A1); the harbour pass is the "map" moment (A2.0), fast travel lists only unlocked areas |
| 5 | **Dialog trees ("dialog puzzles"): 3–5 choices**, the conversation itself moves forward; written as plain text | "Dialog Puzzles", https://blog.thimbleweedpark.com/dialog_puzzles.html | Chains of 3–5 choices (§3.1); dialogue written in plain-text files (`game/dialogue/`), Direct/Flavor/Gag/Item-gated choices, persistent vs one-time topics (`PUZZLES.md` §1) |
| 6 | **Topics gate and exhaust**: new choices appear from items/knowledge, used ones close | same | Topics unlock from journal entries (`J.*`) and items; one-time topics vanish; Interrogation slang matches (§1.2 of PUZZLES) |
| 7 | **Revisit NPCs with new info** | Hardcore Gaming 101 (to-do list / open tasks) | Each main NPC has 2–3 revisit variants keyed to milestones (§3.1); the journal acts as the to-do list (auto-updating clue board) |
| 8 | **Free, context-aware hint line on the in-game phone** (TWP added a hint number you dial from any phone; it knows where you are, can be disabled) | "Dialogs, Hints and more...", https://blog.thimbleweedpark.com/hints_and_dialogs.html | Grey Harbour has phones (beach booth, Pier 1 booth): booths ring at random and **a gritty old pirate on a crackly line** gives the next hint [CANON v18: CEC's pick; already in the build]; reads the same H1–H3 journal hint state; free; option to switch off |
| 9 | **Casual and hard modes**, tutorial only in easy | "Tutorials"; Hardcore Gaming 101 | **Casual:** fewer steps (e.g. P2.37 bush chain shows smoke at once; Groten 2 needed not 3; no Interrogation fails), tutorial prompts in Act 1. **Standard:** full design |
| 10 | **Phone as content** (TWP: calling numbers solves things) | Hardcore Gaming 101 | Thread C (lamp number, P2.14), Hawthorne (P2.18), plus a booth directory close-up with joke numbers and the hint line |
| 11 | **Examine-everything humor** | (LucasArts tradition; seen throughout TWP) | Every hotspot gets an Eye line, many get Mouth/Hand gags (already in every PUZZLES table row) |
| 12 | **Talking playable/companion characters** (TWP update added PC-to-PC chats) | "Dialogs, Hints and more..." | The Revenant and the Watcher banter whenever they share a screen; the Watcher comments on the journal |

**Easter eggs:** world-building details per room, drawn from the series archives, are in **`EASTER_EGGS.md`** (same folder).

**Lore dialogue:** starter NPC topic trees and overheard exchanges drawn from the archives are in **`DIALOGUE_LORE.md`** (same folder).

## 8. Open
- The Widow Ravensworth's late husband: unnamed open slot (v39).
- Act 3 content (only outlined here).
- Which ending variants CEC wants, and whether endings show as epilogue cards or full scenes.
- Hour estimates need a paper playtest once Act 1 is playable.
