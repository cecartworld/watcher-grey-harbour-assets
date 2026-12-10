# The Watcher of Grey Harbour: Puzzle Design (Acts 1–2)

Status: **DRAFT v21** (Liquid Lief + the pier Echo, P2.77–P2.79; COO-EE-OH, the stolen ship's old name, P2.76; Brandy, P2.75; eavesdropping P2.73–P2.74, detector to the Watcher, whale-mouth rework, pirate hint line; Watcher's tools, journal pickup, dual play P2.68–P2.71, Squid-Like Ocean Loaf + whale P2.72, whale build-up; brainstorm in `BRAINSTORM.md`; Professor Pages, P2.64–P2.67; ravens Huginn & Muninn, P2.58–P2.63; investigator Magdalene Corvus, P2.53–P2.57) on top of **v13 (Oct 16, 2026)**: Rowena and Oliver Mantleby canon, PSY-CORP lab bottles, section order fixed, on top of v1–v12. Not committed. Game structure (unlock order, scene counts, hours, endings): see `STRUCTURE.md`.
Owner: puzzle design. Builders: Watcher bot (code), Harbour Finish (art).

**How to read this doc**
- **[CANON]** = from CEC (brief of Oct 16, `SCOPE.md`, `HANDOFF.md`, `lore/CITIZENS.md`, `interiors/DESIGN.md`, `notes/CANON.md`).
- **[PROPOSAL]** = my invention to make a puzzle work. CEC can cut or change any of it. Proposals are never canon until CEC says so.
- Stable ids: rooms `R1.xx` / `R2.xx` (later updates `RL.xx`), puzzles `P1.xx` / `P2.xx` (later updates `PL.xx`), items `I.xxx`, flags `F_xxx`. Keep ids stable when renaming text.
- Spellings: **Selkie** (the Swim-away Bride), **Sirena** (the buoy singer), **Hawthorne Melody** (he/him), **Juniper** (the crab wife), **Salvoltar**, **MEAT Clown**, **PSY-CORP**, **Groten**, **Grey Harbour Arcade**, **Grey Harbour Tavern**.

---

## 1. Overview and design rules

**Present day [CANON v25b]:** about **1895**, two years after the **1893 hurricane**. No in-world date, document or line may sit after 1900 (designer references like Bernays 1928 stay out-of-world; *The Old Man and the Sea* is CEC canon as a prop, see open conflicts).

**Revenant interaction rule [CANON v25b]:** the Revenant **can't pick things up physically**. He can (1) **tip or knock things over** (Hand: things fall, roll, drift, open), and (2) **nudge impulses**: stand near an NPC and Mouth a suggestion; the NPC "suddenly has an idea" and does it (fetches, carries, delivers, writes). Least resistance for the existing inventory: the Revenant's pocket UI stays, but reads as **"things he's set in motion"**: "taking" an item knocks it loose and marks it; "using" it nudges the nearest NPC (or the Watcher) to bring it to the target. Big things still can't be moved at all. After the hand-off, the Watcher carries normally.

**Revenant carry exception [CEC v28c; layered on the v25b rule]:** nudge and tip stay the **default** and cost nothing. New: the Revenant may **carry a small item briefly**, paid from a **spirit-energy meter** (UI: a pale wick beside the pocket). Carry drains it per second (about 10 s full to empty); at zero the item drops where he stands (never lost: it lands on the floor/pier and can be knocked or nudged on, so no soft-lock). Recharges slowly by **waiting** (Anchor/idle) or fast by **standing in a spirit vortex** (P2.145). Big things still can't move. Every existing tip/nudge solution stays valid; carry is a shortcut, never required.


**Premise for play.** In Acts 1–2 the player is **the Revenant**, a hooded ghost that only the Watcher can see [CANON: `Globals.can_see_revenant` = Watcher only]. The Revenant gathers what the Watcher can't: his soggy lost journal, the views through his binoculars (the Watcher keeps them and raises them for you), and the harbour's secrets. All of it points at the lighthouse on the western peninsula. At the end of Act 2 the Revenant reaches the lighthouse, and play switches to **the Watcher** for a linear Act 3 climax [CANON].

**Tone.** Mysterious, metaphoric, supernatural, dreamy, moody, poetic and witty. Puzzle logic should feel like a dream that makes sense once you wake up: odd, but fair.

### Design rules
1. **No dead ends.** You can't lose a required item, miss a required event, or die.
   - Consumables respawn. The Jelly Joy drop happens again every Day, and the blimp drifts past again (P1.07); Groten has three repeatable daily sources (see Thread B).
   - Night and tide events repeat every cycle until they've been used.
   - One-time events (whale, MEAT Clown Convention, Bureau-Crabs' 83rd Annual Company Party) fire only after their prerequisites are met, so you can't miss them.
2. **Fair LucasArts logic.** Every required solution is hinted at least twice: once in the world (Eye on a hotspot, an overheard line) and once in the journal. No pixel hunts: required hotspots glow faintly under Eye, and in the Watcher's lens views.
   - **Inventory cap [CANON]:** the Revenant carries only a limited number of **small** items (proposed: 6 slots; the journal doesn't count). Big things (the binoculars, the seahorse statue) stay in the world. The loaned `I.metal_detector` **does** take a slot while carried (P2.27). A full pocket gets a Gag line, never a dead end: items can be put back where they were found and are still there.
3. **Parallel threads in Act 2.** Three threads (A, B, C) can be done in any order and can be interleaved. Each ends with one **key token**, and the canoe trip (P2.20) needs all three.
4. **Verbs** [CANON]: **Eye** (look / look closer), **Hand** (take / use / push), **Mouth** (talk / eat / blow), **Anchor** (stay / wait / tie / "drop anchor here").
   - Anchor is the **time verb**. Anchoring at a rest spot (the beach bench, the Tavern hearth, the pier end) skips to the next event milestone, but only once something is waiting on that milestone.
5. **Dialogue** [CANON]: gated choices are **Direct**, **Flavor**, **Gag** and **Item-gated**. Topics are **persistent** (stay in the menu) or **one-time** (gone once used).
   - **Local Credibility / Interrogation:** some NPCs only talk straight once you match their harbour slang. Slang words are collected as journal entries (see §1.2).

### 1.1 How journal hints work [CANON: auto-updating clue board, like the Grail Diary]
- `I.journal` is a clue board with pages: **Tides**, **Faces**, **Light**, **Debts**, plus one page per Act 2 thread.
- Every puzzle has 1–3 **hint lines**. Each line has a trigger and appears automatically in the Watcher's handwriting (voice: dry, poetic).
  - **H1 (goal):** appears when the puzzle becomes active.
  - **H2 (nudge):** appears after the player Eyes the key hotspot, or after 2 failed attempts.
  - **H3 (near-answer):** appears after Anchoring twice, or after Eyeing the journal page 3 times.
- Solved lines get inked over with a little sketch, so the board also works as a progress tracker.
- **Journal entries unlock puzzles [CANON].** Every key clue or code the Revenant hears or sees is written into the Watcher's Journal automatically: overheard NPC info, Sirena's lyrics, lens sightings (e.g. the crate combination, P1.07; the lamp number, P2.10; Rummage's ship, P2.17), inscriptions (P2.19). Later puzzles check for **the journal entry, not an inventory item**, so codes never take an inventory slot and can't be lost. Entries are ids `J.xxx` (e.g. `J.crate_code`); the `I.crate_code` / `I.lamp_number` / `I.inscription` rows in §4 are journal entries.
- Build: `Globals.journal_add(puzzle_id, hint_level)` for hints, `Globals.journal_entry(id)` for clue/code entries, saved in `Globals.watcher_flags`.

### 1.2 Slang words (Local Credibility) [CANON list; who-says-what PROPOSAL]
Grey Harbour talks in period sea slang (full glossary in §6). The placeholder words from v1 are replaced:
- *"hard up"* (broke, in debt; was "tide-owed"): from the Bureau-Crab lunch table (P1.04).
- *"scuttlebutt"* (gossip; was "fog-folded"): from the Octopus Librarian's lesson (P1.05).
- *"landlubber"* (here: a PSY-CORP person; was "brass-eyed"): from the scientist scene (P2.02).
- *"splice the main brace"* (a drink round, a celebration; was "lamp-sick"): from the Tavern song tip (P2.06).
- An **Interrogation match** = choosing the right slang word in a dialogue. A wrong pick costs nothing except a Gag line.

### 1.3 Time: Days, Tides, Fog and Weather (event-driven, no real-time clocks) [CANON]
Time moves forward only through **milestones**, fired by story events or by Anchoring at a rest spot.

| Milestone | Fired by | Unlocks |
|---|---|---|
| `T_DAY1_LOW` | Start | Beach, Pier 3 end, Bureau lunch table |
| `T_DAY1_HIGH` | P1.04 solved, or Anchor at the bench | Pier Library entrance (high tide floods the underpier steps into a doorway) [PROPOSAL] |
| `T_DAY1_DUSK` | Act 1 end | Act 2 opens; map fast travel |
| `T_NIGHT_n` | Anchor at the Tavern hearth or the pier end after dusk | Hooded Echoes, Midnight Caller in the beach booth (night only) |
| `T_DEEP_NIGHT_n` | Anchor again at night | Hooded Echoes dig the beach sand with shovels |
| `W_CRATE` | First `T_DAY_n` of Act 2 | PSY-CORP Pharmaceuticals crate falls off the **PSY-CORP Sea Lab** and floats ashore [CANON] |
| `W_SCI_n` | Each `T_DAY_n` after `W_CRATE` | **PSY-CORP scientists escalate [CANON]:** more of them each Day on the piers and beach, searching for the jars (n=1: one on the beach; n=2: Pier 3 and Pier 1; n=3+: a search party). Ambient pressure and gags only; they never take the player's jars [PROPOSAL] |
| `T_DAY_n` | Anchor at night | New Jelly Joy event (candies dropped on the beach, a crowd rushes in) [CANON]; NPC schedules reset; some Days are **Market Day** (`W_MARKET_DAY`, every 2nd Day [PROPOSAL]) |
| `W_FOG_LIFT` | P2.14 solved, then the next dawn | Canoe window (P2.20) |
| `W_WHALE_BREACH` | Every tide milestone from Act 1 [CANON build-up] | The whale breaches briefly far out (beach, Pier 3, Lookout views); the **Grey Harbour Times** runs whale headlines that escalate each Day: *"WHALE SIGHTED OFF PIER 5"*, *"SAME WHALE? EXPERTS: 'PROBABLY'"*, *"WHALE SEEN YAWNING; MAN SEEN INSIDE?"*, *"BUREAU DENIES WHALE PERMIT"* (hawker barks + int_times front page); reading 2 headlines logs `J.whale_headlines` (*"Lazy feeder; ignores fish; seen nosing a MEAT Clown cart"*), which gates P2.72 |
| `W_WHALE` | Canoe launch | Whale surfaces mid-trip (one-time) |
| `W_FLYER` | Day after the whale | MEAT Clown Convention flyer washes up (optional event) |
| `W_FINKMAN_n` | Each `T_DAY_n` (from Act 1) | **The Marvelous Finkman roams [CANON]:** Market Day → his Market booth (R2.03); tourist Day → the beach, selling to tourists (R1.01); other Days → a random pier (1–5, seeded per Day [PROPOSAL]) with a crowd watching him pitch a new gadget. The journal always notes where he was last seen (*"Finkman: Pier 4, hollering."*), so finding him is never a hunt |
| `W_TOURISTS_n` | Every 3rd `T_DAY_n` [PROPOSAL "every few days"; baseline kept v26c, waves `W_TOURIST_WAVE_1..5` add on top] | **Tourists arrive [CANON]** and snap Polaroids everywhere. Count grows per act [CANON]: Act 1: 3, Act 2: 6, Act 3: 9 [PROPOSAL numbers] |
| `W_BOTTLE_n` | Act 1: once (`T_DAY1_HIGH`); Act 2: every 2nd `T_DAY_n`, 4 bottles; Act 3: 1 final bottle [PROPOSAL counts] | **[CANON]** A message in a **PSY-CORP laboratory bottle** [CANON v13] (stoppered lab glass, PSY-CORP label and etched logo) washes up along the shoreline (beach tide line, Lighthouse Beach, boathouse slipway) with a rolled-up note from **Brother Octopus**, trapped at the PSY-CORP Sea Lab |
| `W_FROG_RAIN` | Once in Act 2: the morning after `W_SCI_2` (crate opened, scientists searching) [PROPOSAL timing] | **[CANON]** The buoy announces *"Today's weather forecast: there is a 23 percent chance of frog rain today."* Thousands of frogs fall from murky clouds across Grey Harbour (piers, beach, bouncing into the water). Outdoor NPCs cover their heads or hold umbrellas; frogs don't affect the ghost. Lasts until P2.49 is done (event-driven), then clears |
| `W_CORVUS` | The morning after frog rain clears (P2.49) [PROPOSAL] | **[CANON]** A paranormal investigator arrives in Grey Harbour, chasing the frog-rain reports. Leaves the morning after P2.26 (before the finale) |
| `W_SEAHORSE` | Second `T_DAY_n` of Act 2 | Tall pearl seahorse statue (55 ft, v26b) washes up on the beach and stays for good [CANON]; → `W_TOURIST_WAVE_3` |
| `W_SILVERSLIVER` | Random `T_NIGHT_n` with fog (≈1 in 3), from Act 1 [PROPOSAL v26b] | **Silversliver** (local word for a sky-light; "UFO"): a thin silver light slides through the fog and stops dead, then is gone. Locals shrug; tourists gasp; tip topic |
| `W_TENTACLE` | Random `T_DAY_n` after P2.47 (≈1 in 4) [PROPOSAL v26b] | A huge tentacle rises far out past the rig and splashes down; buoy speaker: *"Please disregard the tentacle."* |
| `W_WALRUS_DIVE` | Every `T_DAY_n` from Act 2, far right of the Sea Lab | Walruses climb the tall rock and dive; a speck by binoculars, clear in the great glass (P2.118) |
| `W_GREY_SHARK_SEASON` | From `cs20_ape_escape` | Grey Shark fins in the harbour mouth; bathers cross the beach in bathing machines; drives headline H2 |
| `W_FERRY_n` | Tourist Days (1 boat) and Market Days (2 boats, wave arrivals) [PROPOSAL v27] | Paddle-ferry tender to the Pier 1 ferry stage (P2.131) |
| `W_SALVOLTAR_ARRIVES` | First `W_MARKET_DAY` of Act 2 | Salvoltar wheeled from the ferry to the Arcade (P2.132) → `W_TOURIST_WAVE_S` |
| `W_HBOTTLE_n` | Each `T_DAY_n` after R2.09 or R2.11 is reached (one at a time, ~4) [PROPOSAL v28] | Hawthorne's wax-sealed lamp-oil bottles, typed pages, far shores only (P2.133) |
| `W_FERRIS` | After `W_TOURIST_WAVE_3` [v28b] | Copper Ferris wheel on Pier 4 (P2.137) |
| `W_STEAM_RACER` | After `W_TOURIST_WAVE_2` [v28b] | Puffington's steam racer runs from Pier 1, tube rider loops the buoy (P2.138) |
| `W_PIRATE_TOURS` | After `W_TOURIST_WAVE_S` [v28b] | Pirate sloop tours from Pier 2 (P2.139) |
| `W_LOBSTER` | `T_NIGHT_n`, ≈1 in 2 | The lobster unicyclist on Pier 4 (P2.129) |
| `W_PAPER_n` | Each `T_DAY_n` | Newspaper system: 1–2 NPCs read the Times; Eye over the shoulder to read the headline (DIALOGUE_LORE §1A) |

Rule: if the player Anchors with nothing pending, the Watcher's journal says something like *"The tide went out and came back. It forgot why, too."* and nothing changes, so time can't be wasted.


### 1.4 The buoy speaker [CANON]
The big buoy, where Sirena sits and sings at night, has a speaker that plays random announcements in a calm, HAL 9000-like voice, and a sticker ad: **"PSY-CORP: Better Pharmaceuticals For Better Living."** Audible from the beach, the piers and the Lookout; one line plays at each milestone. It also announces events (frog rain, P2.48). Ambient lines [PROPOSAL]:
- *"Good morning, Grey Harbour. The tide is going out. Please do not follow it."*
- *"Reminder: Jelly Joy is a gift. Gifts are not optional."*
- *"PSY-CORP thanks you for your continued calm."*
- *"The fog is scheduled to lift at an undisclosed time. Thank you for your patience."*
- *"If you see a glowing jar, do not open it. Do not drink it. Do not tell anyone. Thank you."*
- *"It is now night. Please enjoy the singing. The singing is not affiliated with PSY-CORP."*
- *"Lost: one pharmaceutical crate. Reward: continued wellness."*


### 1.5 Raven messages: Huginn & Muninn [CANON ravens; mechanic PROPOSAL]
The Watcher has a raven on each shoulder, **Huginn** and **Muninn** (Odin's ravens) [CANON]. He sends them like carrier pigeons.
- **Unlock:** P2.58 (after the cave, P2.38). Until then they're flavour: they watch the Revenant and comment.
- **How:** Mouth on the Watcher → "Send a raven" → pick a raven, a recipient, and a payload. One raven out at a time each; they return at the next milestone (Anchor), so it's never a real-time wait.
- **Payload:** a **note** (copy of any journal entry, so nothing is lost) or **one small item** (lace, pearl, token, photo, a stub of chalk). Big items are refused: *"I'm a raven, not a removal van."*
- **Recipients (out of reach on foot):** Vane at the Lookout (before P2.35, or any time), Rummage in the whale (before the canoe, or for bounty updates), Selkie in the cave, Magdalene after she leaves, **Oliver Mantleby at the PSY-CORP Sea Lab** (Muninn only; the player never goes there).
- **Returns:** a reply note (journal entry), sometimes a small item, sometimes nothing but a feather.
- **Personalities:** **Huginn (thought):** quick, cheeky, impatient, asks "why?" a lot; best for questions and fast replies. **Muninn (memory):** slow, solemn, never forgets; can **replay any journal entry** or skipped cutscene (P2.63), and is the only one who'll fly to the Sea Lab.


### 1.6 The Watcher's pocket tools [CANON v17; uses PROPOSAL]
The Watcher carries these; the Revenant can ask him to use them (and, after the hand-off, P2.68, the player uses them directly):
- **Binoculars** (`F_LENSES`, P1.02): views at a distance.
- **Brass lie compass** (`I.watcher_compass`): the needle swings away from a lie. In dialogue, Use on an NPC after a line → *"Needle's turning. He's lying."* (P2.70). **Not** Rummage's engraved ship compass (`I.brass_compass`, PL.01–PL.02): the two are a pair from the same maker [PROPOSAL; see BRAINSTORM], so PL.02 still pays off.
- **Very bright light** (`I.watcher_lamp`): a pocket lamp that cuts through fog; uses: the torch-lit cave's dark inner chamber (P2.38), signalling Rummage/Vane at night, dazzling the pirate guard (alternative to Jelly Joy in PL.01 [PROPOSAL]).
- **Knot-tying dictionary** (`I.knot_book`): unlocks Anchor/tie solutions (tie the canoe at the slipway, P2.20; the rowboat, P2.71; lash the crate open, P2.16 alt) and Gag lines (*"The Hangman's Apology. Page 9."*).
- **His journal** (`I.journal`, P1.01): carried by the Revenant after the pickup; it's the clue board (§1.1).
- **Metal detector** [CANON v18]: **Rummage lends it to the Watcher**, not the Revenant (P2.27). Before dual play the Revenant points out a glowing sweep spot and the Watcher walks over and sweeps it; after P2.68 the player sweeps as the Watcher. It sits in the Watcher's pockets, so it doesn't use the Revenant's inventory slots.

---

## 2. Rooms per act

### 2.0 Pier mapping
**[CANON v6] All 5 piers are walkable for now** (no look-only piers). Numbered 1–5 west to east [CANON]. **Placement follows what's already built** [CANON: CEC, "place where easiest"], using `world-expansion-v6/piers_berths.json` and `game/scripts/market_pier.gd`:

| Pier | Built geometry (Godot x) | Status | Contents |
|---|---|---|---|
| 1 | `PIER_SLOT_W2` (x −33.5, 9 m) | Walkable (R2.01) | Telephone booth: the **dial-out** booth for Thread C |
| 2 | `PIER_SLOT_W1` (x −18, 24 m) | Walkable (R2.13, new) | Pirates and sailors loading crates; fishermen at the end; crate-loading gossip clue (P2.33) |
| 3 | `PierMain` (x 0, 62 m, longest) + `PierShack` + `MarketPier` | Walkable (R1.02 pier end, R2.03 Market) | **The building pier [CANON v7]:** the **Market booths run along it** (the built 7-booth `MarketPier` already joins PierMain's east side, so it counts as part of Pier 3); pier shack building on its west side; Pier Library underneath; Watcher and scientist's picnic table at the end. It runs farthest out toward the galleon water; the later **back path to the ship (RL.01)** leaves from its far end past the shack (§7) |
| 4 | `PIER_SLOT_E1` (x 15.5, 20 m, already built) | Walkable (R2.13b, reuses R2.13 setup) | Crate loading, sailors, fishermen (like Pier 2). Zero new build |
| 5 | **Boathouse slipway** [CANON v9] (built, `ZONES.md` zone 16, x −46..−38) | Walkable (R2.02) | Fishermen; **canoe launch** from the slipway; barnacled boathouse piles. If it gets crowded, a smaller pier can be built here later. Note: it sits west of Pier 1, so "Pier 5" is a label kept for id stability, not strict west→east order |

**Build tasks (v7):** (1) treat `MarketPier` as part of Pier 3 in room/zone naming (no mesh move needed; optional: shift booths so they line PierMain itself, `market_pier.gd` X0/X1); (2) ~~`PIER_SLOT_E2` stub~~ dropped v9: Pier 5 = Boathouse slipway (canoe + launch props only); (3) relabel E1 as Pier 4 with crate-loading props; (4) later update: gangplank at PierMain's far end past the shack for RL.01.

Resolved: the booth is on Pier 1 and the Library under Pier 3. **v7 [CANON]:** the Market runs along the building pier (Pier 3). We don't force the layout to match CEC's sketch exactly [CANON: use what works]. **Resolved:** the westmost pier that comes out past the ledge cliff on the sketch is not modelled; our Pier 1 keeps the phone booth. Build note: check `PIER_SLOT_*` positions in the scene against west→east numbering (`SCOPE.md` called `PIER_SLOT_W2` Pier 5).

### 2.1 Item sources: washed-up and stuck-to-the-beams [CANON idea; specifics PROPOSAL]
- **Washed ashore (Beach, after tide milestones):** messages-in-bottles from Brother Octopus (`W_BOTTLE_n`), the PSY-CORP Pharmaceuticals crate (off the Sea Lab), the pearl seahorse statue (stays), the MEAT Clown flyer and a respawning **1 Groten in the tide line** (once per Day).
- **Stuck to the pier beams (Hand on the beams at low tide, from Pier 3 / Pier 5):** a Groten in the barnacles on Pier 5 (once per Day) and a bottle cork on the Pier 3 beams (gag item).

### Act 1: "The Half-Buried Book" (4 rooms)
| id | Room | Key hotspots | NPCs |
|---|---|---|---|
| R1.01 | **Beach** | Wooden beach bench; Bureau of Sand exterior (2.5 ft sandcastle, 3 ft from the bench) + lunch table; **beach telephone booth** with dead tree; tide line (washed-up items); Jelly Joy drop zone (crowd scramble); lighthouse (far west); 1840s PSY-CORP blimp; (Act 2) pearl seahorse statue | Bureau-Crabs at lunch; Jelly Joy crowd; (night) Hooded Echoes digging, Midnight Caller |
| R1.02 | **Pier 3 (end)** | The Watcher looking toward the lighthouse, binoculars in hand; picnic table; ladder down to the Library, with the **soggy journal** at its foot; beams; Piers 2 and 4 visible with crate loading; horizon: PSY-CORP Sea Lab, rig, blimp, pirate ship | The Watcher; (Act 2) PSY-CORP scientists, more each Day |
| R1.03 | **Pier Library** (under Pier 3) | Soggy shelves; returns slot; library card drawer; little crabs' desks; lantern | **Librarian Rowena** (octopus); little crabs |
| R1.04 | **Bureau of Sand interior** (crab scale) | Reception window; stamp desk; filing cabinets; typewriters; "TAKE A NUMBER" shell | Crab office workers; Receptionist Crab [PROPOSAL] |

### Act 2: "Three Lights in the Fog" (13 new rooms + 4 revisited = 17 playable)
| id | Room | Key hotspots | NPCs |
|---|---|---|---|
| R2.01 | **Pier 1** | **Dial-out telephone booth**; mooring posts; fishermen at the far end | Pier fishermen (friends of the canoe fishermen) |
| R2.02 | **Pier 5 = Boathouse slipway** | Canoe on the slipway; barnacled piles (Groten); rowboat; fishing spot | Hiram Skiff and Morwenna Tide (after they're hired) |
| R2.03 | **Market** (along the building pier, Pier 3; built `MarketPier`, 7 booths) [CANON: fully interactive] | Clues, barter, curiosities. A row of little booths and tents, incl. the built Selkie-and-Sirena curio booth, witches' charms, bottled fog, specimen jars: bottle of laughter, shell necklaces, food, trinkets, odd things; **some tents are enterable** (proposed: 2 tent interiors as sub-rooms R2.03a/b); noticeboard; view of Pier 2 crate loading | Merchants; pirates (ambient); on Market Day, the **MEAT Clown** walking the pier; after `W_ATLANTEANS`, three Atlantean men going booth to booth with a sign: *"Squid-like MEAT Food Available NOW!"* |
| R2.04 | **Old Quay / Plaza** | Arcade door (old TAVERN sign building); Tavern door; Grey Harbour Times (look-only) | Hooded Echoes walk through at night |
| R2.05 | **Grey Harbour Arcade ("GHA")** [CANON, expanded v12] | **Groten coin machine** (1 Groten → 4 GHA Tokens); **skee ball**; **bowling**; **pinball** ×2 (one MEAT Clown-themed); 2 very simple videogames; **Salvoltar** fortune machine (purple crystal ball); **ticket counter** with prizes; Groten exchange booth; MEAT Clown food counter; mutoscopes | Change-booth cashier; ticket-counter clerk; Salvoltar (machine); **Mordecai Crowley**, Salvoltar addict [PROPOSAL]; the Watcher during frog rain |
| R2.06 | **Grey Harbour Tavern** | Victrola + records; bar; hearth (Anchor spot); noticeboard | **Vespera Thoms** (owner, bartender) and **Brandy** (bartender) [CANON v19]; 5 patrons, 2 of them the canoe fishermen [CANON] |
| R2.07 | **Canoe** | Paddles; Polaroid camera; the whale | Two fishermen |
| R2.08 | **Whale Belly** | Rummage's little office/lab **and bedroom, permanently wet**: water flows steadily in through the open mouth, so the floor is ankle-deep, the bed is a hammock, papers are pegged on lines to dry, and Rummage wears **deep-sea diving attire** (brass helmet under his arm) [CANON v18]; shelves of unique objects to look at (contents TBD), a barter counter, an armchair, a lamp, a Groten jar labelled "SHIP FUND", the lighthouse key on a hook, the metal detector by the door. **The whale patiently keeps its mouth open; you walk straight in from the pier** [CANON] | **Rummage** [CANON]: can see the Revenant; never leaves the whale |
| R2.10 | **Cliff stairs & Lookout** [built: `world-expansion-v6/ZONES.md` zones 12–14, Stair Alley → Cliff stairs (y 0–13.2) → Lookout (bench, shed, flagpole, y ≈ 13)] | Stair gate (chained); coin telescope at the top; view over the harbour, the buoy and the bush row | **Lookout keeper** [CANON-approved], present at the top: by the shed and the bench, minding the flagpole. His brother, the **lantern merchant** [CANON-approved], runs a Market booth |
| R2.11 | **Foot of the rocky wall** (base of the cliff stairs) | A row of bushes along the bottom of the rock wall; behind one, a small cave entrance you duck and climb into | — |
| R2.12a | **Selkie's room** [v24] (inner chamber) | Driftwood settee and table, shell lamp, barnacled chart, tide clock (23), III by the door | Selkie (night, after P2.40) |
| R2.12b | **Echo hideout** [v24] (dark side, past the second torch; Watcher only) | Robe pegs, Lief crates, damp ledger | — (Echoes away by day) |
| R2.12 | **Torch-lit cave hallway** | Hallway lit by burning torches; blankets, food bowls, a scrap of white lace; deeper chamber (Selkie, later) | Selkie (after the reveal) |
| R2.14 | **Grey Harbour Alley ("The Alley")** [CANON v29; layout PROPOSAL] | Narrow path behind the town buildings: building backs, bins, the Tavern kitchen back door (R2.06k) and Curio City's back room door on one side; tall trees of the **Grey Harbour Woods** up to the cliff wall on the other. Fog pools here first. Not the built Stair Alley (zone 12), which it meets at the cliff end | walkers (story barks, DIALOGUE_LORE §1.35); the Woods (never entered in Act 2) |
| R2.14s | **Bait & Tackle General Store** (an Alley shack) [CEC v29b; PROPOSAL] | Buy / trade / sell counter: fishing poles, line, hooks, bait tins, dock clothing (oilskins, sou'westers, boots), an ice chest of **frozen MEAT Clown MEAT Nuggets**, lamp oil, rope, chalk, twine, a tin opener | Proprietor **Mrs. Hepzibah Crumb** |
| R2.14s-note | **[CEC approved v37] Location note (add-only):** Carrion Row (v32 naming, the lane off the Plaza) runs from the Plaza into the Alley; Mrs. Crumb's shack (R2.14s) fronts onto Carrion Row at the Alley mouth. Its sign, **THE CARRION CROW: BAIT, TACKLE & SUNDRIES**, faces the Row (named for Old Hoodie, who roosts there); its back is in the Alley. No canon changes | — |
| R2.15 | **The Stagecoach** (far west end of the beach) [CEC v31; PROPOSAL] | A huge old **Overland Express** coach sunk axle-deep in the dunes: a porch built onto the side, steps, a lantern; inside a corridor and **four bedrooms** (bunks, trunks, instruments), a parlour with a pump organ | The Eighth Passengers |
| R2.15p | **Coach pier** [CEC v31] | A short plank pier off the dunes beside the coach; a small boat, the *Tuppenny Tern*, tied at the end | — |
| R2.16 | **Grey Harbour Halt** (buried depot waiting room under Pier 1) [CEC approved v36] | Dry, sealed; benches, ticket window, cold stove, one fan of sand under the door. Station clock stopped at 9:15 (echoes the 0915 waltz, P2.218). Departure board: last train's destination rubbed out, platform chalked "Later". A depot telegraph sounder (no key) in the ticket window: with `F_TELEGRAPH` it answers once in Morse. Lost-property shelf: 3 unclaimed cases [CEC SLOT]. Drawer of unpunched third-class singles, no year | — |
| R2.15h | **The Tern's hull** (visitable later) [CEC v31] | Down a hatch: a snug cabin in the hull, harness brass, coach lamps, a driver's whip on a hook | Absalom Wick |
| R2.06k | **Tavern kitchen** [v28b, P2.141] | Cookie's grill; MEAT Clown crates; back door to the Old Quay | Bartholomew "Cookie" Grout |
| R2.03c | **Curio City back room** [v28b, P2.142] | Private stock: Atlantean combs, PSY-CORP specimen tags in a case | Curio City proprietor |
| R2.13c | **Pier 2 fish cellar** [v28b, P2.143] | Empty PSY-CORP holding tanks; *Specimens: Return to Sea Lab* crate | — |
| R2.13 | **Pier 2** (and **Pier 4**, same setup, R2.13b) | Crate loading; fishermen; mooring posts | Pirates, sailors, fishermen |
| R2.09 | **Lighthouse Beach** | Worm-digging spot; locked lighthouse door with **Hawthorne Melody's note**; bushes and sand around the lighthouse hiding clues [CANON] | Fishermen (looking for worms); later Hawthorne Melody |

Revisited: R1.01 Beach (washed-up crate, seahorse statue, night booth scenes, Echo dig), R1.02 Pier 3 (scientist), R1.03 Library, R1.04 Bureau.

---

## 3. Puzzle dependency charts

### 3.1 Act 1

```mermaid
flowchart TD
  START(["Act 1 start: Revenant on the Beach, Day 1 low tide"])
  P101["P1.01 Unearth the journal"]
  P102["P1.02 Through the Watcher's lenses"]
  P103["P1.03 Catch Jelly Joy x3"]
  P104["P1.04 Lunch-table gossip"]
  P105["P1.05 The overdue card"]
  P106["P1.06 Form 8: Leave to Wander"]
  P107["P1.07 The blimp window"]
  I_J[/"I.journal"/]
  I_B[/"F_LENSES: Watcher raises binoculars"/]
  I_JJ[/"I.jelly_joy x3"/]
  I_TT[/"I.tide_table"/]
  I_G1[/"I.groten_bookmark"/]
  I_CC[/"I.crate_code"/]
  I_PASS[/"I.harbour_pass"/]
  G_HIGH{{"Gate: T_DAY1_HIGH"}}
  END(["Act 1 end: Day 1 dusk, map unlocked"])

  START --> P101 --> I_J
  START --> P103 --> I_JJ
  I_J --> P102 --> I_B
  I_B --> P107 --> I_CC
  I_JJ --> P104
  I_B --> P104
  P104 --> G_HIGH --> P105
  P105 --> I_TT
  P105 --> I_G1
  I_TT --> P106
  I_J --> P106
  P106 --> I_PASS --> END
  I_CC -. "used in Act 2" .-> END
  P108["P1.08 The first bottle (optional)"]
  START -.-> P108
  P108 -. "J.octo_note_1" .-> END
```

The journal is found soggy at the foot of the Library ladder and can't be given back (P1.01). The binoculars are never carried: `F_LENSES` lets the player look through them whenever the Watcher raises them at R1.02. P1.07 is optional in Act 1: the blimp passes again every Day, so the code can be read in Act 2.

### 3.2 Act 2: three parallel threads converge

```mermaid
flowchart TD
  A2(["Act 2 start: harbour_pass, Day 2"])

  subgraph TA["Thread A: The Missing Wife"]
    P201["P2.01 The widower's complaint"]
    P202["P2.02 Eye on the picnic plate"]
    P203["P2.03 Sweeten the scientist"]
    P204["P2.04 Return the anklet"]
    IA1[/"I.shell_anklet"/]
    IA2[/"I.psycorp_badge"/]
    KA[/"KEY A: I.canoe_permit"/]
    P201 --> P202
    P202 -. "nearly forgotten until clues meet" .-> P203
    P203 --> IA1 --> P204 --> KA
    P203 --> IA2
  end

  subgraph TB["Thread B: Fortunes and Groten"]
    P205["P2.05 Coin of the realm"]
    P206["P2.06 The right record"]
    P215["P2.15 Beachcombing and beams"]
    P207["P2.07 Ask Salvoltar, 2 Groten"]
    P208["P2.08 MEAT Clown bait, 1 Groten"]
    P209["P2.09 Sign up the fishermen"]
    IB1[/"I.groten x3 total"/]
    IB2[/"I.fortune_ticket"/]
    IB3[/"I.meat_nuggets"/]
    KB[/"KEY B: F_FISHERMEN_HIRED"/]
    P205 --> IB1
    P206 --> IB1
    P215 --> IB1
    IB1 --> P207 --> IB2
    IB1 --> P208 --> IB3
    IB2 --> P209
    IB3 --> P209 --> KB
  end

  subgraph TC["Thread C: The Midnight Caller"]
    P210["P2.10 Lamp code through the lenses"]
    P211["P2.11 Scene A: whispers in the beach booth"]
    P212["P2.12 The Echoes dig"]
    P213["P2.13 Scene B: the ring around the booth"]
    P214["P2.14 Ring the light from Pier 1"]
    IC1[/"I.lamp_number"/]
    KC[/"KEY C: W_FOG_LIFT"/]
    N{{"Gate: T_NIGHT"}}
    ND{{"Gate: T_DEEP_NIGHT"}}
    P210 --> IC1
    N --> P211 --> P212
    ND --> P212 --> P213
    IC1 --> P214
    P213 --> P214 --> KC
  end

  subgraph TX["Washed ashore"]
    P216["P2.16 PSY-CORP Pharmaceuticals crate"]
    IX1[/"I.neon_jar x3"/]
    P219["P2.19 The pearl seahorse inscription"]
    IX2[/"I.inscription"/]
    P216 --> IX1
    IX1 --> P219 --> IX2
  end

  subgraph TD4["Thread D: The Cliff and the Cave"]
    P233["P2.33 Market rumours"]
    P234["P2.34 The laughter trade"]
    P235["P2.35 The lookout gate"]
    P236["P2.36 The Watcher's errands"]
    P237["P2.37 Which bush?"]
    P238["P2.38 The torch-lit hallway"]
    P239["P2.39 Three men from the sea"]
    P240["P2.40 The Swim-away Bride"]
    JD1[/"J.blanket_buyer"/]
    JD2[/"J.watcher_supplies"/]
    JD3[/"J.siren_buoy"/]
    ID1[/"I.lookout_key"/]
    GATL{{"Gate: W_ATLANTEANS"}}
    P233 --> JD1
    P242["P2.42 The keeper's trade"]
    ID2[/"I.brother_lantern"/]
    JD5[/"J.keeper_tale"/]
    P234 --> ID1 --> P235 --> P242
    P234 --> ID2 --> P242
    P243["P2.43 Finkman's gadget pitch (optional)"]
    GF{{"Gate: W_FINKMAN_n"}}
    GF --> P234
    GF -.-> P243 -. "free bottle" .-> P234
    P242 --> JD5 --> P237
    P242 --> P236 --> JD2
    JD1 --> P237
    JD2 --> P237 --> P238
    P241["P2.41 The wrong green woman (buoy misdirect)"]
    JD4[/"J.not_sirena"/]
    P238 --> GATL --> P239 --> JD3
    JD3 -. "false lead" .-> P241 --> JD4
    JD4 --> P240
    P238 --> P240
  end
  A2 --> P233
  A2 --> P234

  subgraph TT["Tourists (W_TOURISTS_n)"]
    P244["P2.44 The ghost in the photo"]
    P245["P2.45 Evidence on film"]
    IGP[/"I.ghost_photo"/]
    IPP[/"I.psycorp_photo"/]
    P244 --> IGP
    P245 --> IPP
  end
  A2 --> P244
  P216 --> P245
  IGP -. "proof for Vane" .-> P242
  IPP --> P223

  subgraph TO["Bottles from under the glass"]
    P246["P2.46 Bottles along the shore"]
    P247["P2.47 The ink she knows"]
    JON[/"J.octo_note_1..5"/]
    GB{{"Gate: W_BOTTLE_n"}}
    JM[/"J.mantleby"/]
    GB --> P246 --> JON --> P247 --> JM
  end
  A2 --> GB
  JM -. "part two cliffhanger" .-> HAND

  subgraph TF["Frog rain"]
    GFR{{"Gate: W_FROG_RAIN"}}
    P248["P2.48 Follow the Watcher to the Arcade"]
    P249["P2.49 Three more shelters"]
    P250["P2.50 Specimen 23, the surviving frog"]
    JFP[/"J.frog_pattern"/]
    GFR --> P248 --> P249 --> JFP --> P250
  end
  P216 --> GFR
  P250 -. "counts as a note" .-> P247
  P248 -. "seeds" .-> P225

  subgraph TG["Arcade (optional)"]
    P251["P2.51 GHA tokens and tickets"]
    P252["P2.52 The Salvoltar addict"]
    ITK[/"I.gha_token"/]
    P251 --> ITK --> P252
  end
  IB1 -. "1 Groten = 4 tokens" .-> P251
  ITK -. "8 tokens" .-> P207
  P252 -. "ship name" .-> JSHIP

  subgraph TM["Magdalene Corvus (mid-Act 2)"]
    GCV{{"Gate: W_CORVUS"}}
    P253["P2.53 The investigator who sees ghosts"]
    P254["P2.54 Interview Giles"]
    P255["P2.55 Talk to the Atlanteans"]
    P256["P2.56 Seance at Salvoltar"]
    P257["P2.57 Canvass the witnesses"]
    ICR[/"I.corvus_report"/]
    GCV --> P253
    P253 --> P254
    P253 --> P255
    P253 --> P256
    P253 --> P257 --> ICR
  end
  P249 --> GCV
  IGP -.-> P253
  P239 -.-> P255
  ICR -. "alt route" .-> IPP

  subgraph TR["Ravens: Huginn and Muninn"]
    P258["P2.58 Two ravens"]
    P259["P2.59 A note for the cave"]
    P260["P2.60 Letters to Lookout and whale"]
    P261["P2.61 Write to Magdalene"]
    P262["P2.62 Under the glass (Oliver)"]
    P263["P2.63 Muninn remembers"]
    JOR[/"J.oliver_reply"/]
    P258 --> P259
    P258 --> P260
    P258 --> P261
    P258 --> P262 --> JOR
    P258 -.-> P263
  end
  P238 --> P258
  P247 --> P262
  P239 --> P259

  subgraph TLL["Liquid Lief and the pier Echo"]
    P277["P2.77 Free samples (Liquid Lief)"]
    P278["P2.78 The Echo who keeps count"]
    P279["P2.79 The Echoes' hideout path"]
    OPL{{"observe_pier_long_enough"}}
    HEP[/"hooded_echo_hideout_path"/]
    P277 --> P278 --> OPL --> P279 --> HEP
  end
  P216 --> P277
  TPS{{"telescope_saw_pages_stand"}}
  P235 --> TPS --> P277
  TPS -. "stand appears" .-> P288
  P238 --> P279
  P240 -. "or F_SELKIE_KNOWN" .-> P279
  P212 -. "dig nights" .-> P278
  P266 -. "batch 23 / Harbour Calm" .-> P278

  subgraph TLB["Library book loop"]
    P280["P2.80 Recess book haul"] --> P281["P2.81 Borrow / return"]
    P281 --> P283["P2.83 Margin readings"]
    P282["P2.82 Late chain"] --> P281
    P283 --> P284["P2.84 Cross-reference (optional)"]
    P280 --> P285["P2.85 MISSING: Juniper signs"]
  P201 --> P285
  end
  P268 --> P280
  P284 -. "shortcut" .-> P279
  P238 -. "context" .-> P283

  subgraph TRS["Watcher reading sightings + brother pamphlet"]
    P286["P2.86 Sighting 1 (CS.18)"] --> P287["P2.87 Sighting 2: late notice"] --> P288["P2.88 Sighting 3: Groten map"]
    P289["P2.89 MISSING: Oliver pamphlet"]
  end
  P286 --> P280
  P287 --> P282
  P277 --> P288
  P280 --> P289
  P289 --> P247

  subgraph TVS["Vane at the Lookout"]
    P290["P2.90 Someone watching back"] --> P293["P2.93 Vane's opening"]
    LKU{{"lookout_unlocked (Plume + Alistair's key)"}} --> P293 --> P294["P2.94 Vane's telescope"]
    TSC{{"telescope_saw_selkie_cave"}}
    P294 --> TSC
  end
  subgraph TCR["Selkie's room, the hideout and the robe (v24)"]
    P297["P2.97 Selkie's living room"] --> P298["P2.98 Watcher visits"] --> P299["P2.99 Dark hideout: I.echo_robe"]
    P299 --> P2100["P2.100 Robe disguise"]
    P299 --> P2101["P2.101 Pocket number 2-3-0-3"]
    P2100 --> P2102["P2.102 Safe under the dead tree"]
    P2101 --> P2102
  end
  TSC --> P297
  P102 --> P290
  TSC --> P237
  TSC -. "cave context" .-> P279
  P268 --> P298
  P238 --> P297
  P279 --> P299
  P227 -. "metal detector" .-> P2102

  subgraph TVSH["Vane's shack and the overdue almanack (v25)"]
    MVL{{"met_vane_lookout"}} --> P2103["P2.103 Red stilt shack"] --> P2104["P2.104 Trade for the almanack"] --> P2105["P2.105 Return to Rowena"]
  end
  P293 --> MVL
  P2104 -. "vane_echo_lore" .-> P299
  P2104 -. "2-3-0-3 hint" .-> P2101
  P242 --> MVL
  P210 -. "lamp number" .-> P2104
  P297 -. "clock at 23" .-> P2104
  P282 --> P2105
  P2106 -. "A: token, Part two lab ID" .-> P247
  P2105 --> P2107["P2.107 A typewriter washes up (Watcher carries)"]
  P2107 --> P2108["P2.108 Pulley into the shack"]
  P2108 --> P2109["P2.109 Vane types the forged transfer"]
  P2106 -. "No. 8" .-> P2109
  P266 -. "memo style" .-> P2109
  P2109 --> P2110["P2.110 Posted via the Bureau → Part two"]
  P2108 --> P2111["P2.111 Letter C: overdue borrower No. 8"] --> P2112["P2.112 Reply in Oliver's ink"]
  P2112 -. "sharpens" .-> P2110
  P2108 --> P2113["P2.113 Letter B: coded 2-3-0-3 reply"] --> P2114["P2.114 Wrong beach: hideout empty"]
  P2104 -. "Echo code" .-> P2113
  P2114 -. "alt way in" .-> P299
  P2108 --> P2115["P2.115 Anonymous Tips box"] --> P2116["P2.116 Tips change the town"]
  P226 --> P2117["P2.117 The great glass"] --> P2118["P2.118 Far views"]
  P2118 --> CS20(["CS.20 Ape Escape on the rig"]) --> P2119["P2.119 Ten in the net"]
  P2118 -. "walrus cliff" .-> TW4{{"W_TOURIST_WAVE_4"}}
  TW5{{"W_TOURIST_WAVE_5"}} --> P2120["P2.120 Minstrels' clue songs"]
  P241 --> TW5
  TW1{{"W_TOURIST_WAVE_1..3"}} --> P2121["P2.121 Tourist questions"]
  GF -.-> P2122["P2.122 Finkman's tuning forks"] --> CS21(["CS.21 The Fountain of Finkman"])
  CS21 --> P2123["P2.123 The beam as a tool"]
  CS21 --> P2124["P2.124 Pages in the beam"]
  P234 --> P2125["P2.125 Laughter against Lief"]
  P279 -.-> P2125
  P243 --> P2126["P2.126 Reading glasses"] --> P2128["P2.128 Micro views"]
  P226 --> P2127["P2.127 Magnifying glass"] --> P2128
  P2128 -. "dial wear 2-3-0" .-> P2102
  P2128 -. "faint margins" .-> P283
  P2128 -. "green fingertips" .-> P247
  P2129["P2.129 The Lobster on Pier 4"] -- "password" --> P2130["P2.130 The Lantern Market (night)"]
  P2130 -. "night bottle" .-> P2125
  P2130 -. "old rope" .-> P2123
  P2131["P2.131 The ferry"] --> P2132["P2.132 Salvoltar arrives"] --> TWS{{"W_TOURIST_WAVE_S"}}
  P2132 --> P207
  P224 --> P2133["P2.133 Hawthorne's bottles (far shores)"]
  P2133 -. "H. M., Keeper" .-> P225
  P297 --> P2134["P2.134 Selkie's bottle archive"]
  P2133 -.-> P2134
  P2135["P2.135 Fishermen head out (Pier 5)"] -. "worm-spot nudge" .-> P224
  P226 --> P2136["P2.136 The second typewriter"]
  P2136 -. "2nd station" .-> P2109
  TW3{{"W_TOURIST_WAVE_3"}} --> P2137["P2.137 Copper Ferris wheel (Pier 4)"]
  P2137 -. "dig pattern" .-> P2102
  TW2{{"W_TOURIST_WAVE_2"}} --> P2138["P2.138 Steam racing-boat"]
  TWS --> P2139["P2.139 Pirate-ship tours"]
  P2140["P2.140 Silver bucket"] --> CS22(["CS.22 The Humanfish"]) --> P2141["P2.141 Feeding 1: Kelp-and-Kipper Hash"]
  P2141 --> R206K[["R2.06k Tavern kitchen"]]
  P2141 --> P2142["P2.142 Feeding 2: Scurvy-Orange Sea Pie"] --> R203C[["R2.03c Curio City back room"]]
  P2130 -. "scurvy orange" .-> P2142
  P2142 --> P2143["P2.143 Feeding 3: Deep Supper"] --> R213C[["R2.13c Pier 2 fish cellar"]]
  P2143 --> P2144["P2.144 Nell powers the wheel"]
  P2137 --> P2144
  P2144 --> P2149["P2.149 Nell's lantern"] -. "alt route" .-> P299
  P2103 --> P2145["P2.145 Vortex 1: Juniper Hollow"] --> P2148["P2.148 Spirit sight"]
  P2146["P2.146 Vortex 2: Weeping Cleft"] --> P2148
  P2137 --> P2147["P2.147 Vortex 3: Keeper's Ledge"] --> P2148
  P2127 --> P2150["P2.150 Pirate paintings"] --> P2151["P2.151 Tavern safe"]
  P2148 --> P2151
  P2147 -. "the lie" .-> P2151
  P2152["P2.152 Jelly Joy jar"]
  CS22 --> P2153["P2.153 Herring-Aid Chowder (Tobias)"] --> P2154["P2.154 Specials board"]
  P2141 --> P2154
  P2155["P2.155 Alley walkers"] --> P2156["P2.156 Listening Trees"] --> P2157["P2.157 Woods supply KEEPER"]
  P2149 --> P2157
  P2148 -. "figures" .-> P2156
  P2155 --> P2158["P2.158 General store"] --> P2160["P2.160 Cook the nuggets"]
  P2159["P2.159 Sasquatch Surfers (night fire)"] --> P2160
  WWD{{"W_WALRUS_DIVE"}} --> P2161["P2.161 Exhausted walrus"]
  P2160 --> P2161 --> P2162["P2.162 Surfers owe you"]
  P2161 -. "whistle" .-> TW4
  P2159 -. "wanderer near" .-> P2162a(["P2.162a Surfers swim off"])
  P2103 --> P2163["P2.163 Vane's radio"] --> P2164["P2.164 Music channels"]
  P2163 --> P2165["P2.165 Ships at sea"]
  P2101 --> P2166["P2.166 SEAlab rig line (2303, band B)"]
  P2113 --> P2166
  P2163 --> P2166
  P2166 -. "new moon drop" .-> P2157
  P2163 --> P2167["P2.167 Silversliver channel"]
  P2127 --> P2168["P2.168 MEAT Clown billboard"] --> P2164
  P2169["P2.169 Passengers in the stagecoach"] --> P2170["P2.170 Coach backstory"] --> P2172["P2.172 Absalom Wick in the hull"]
  P241 --> P2171["P2.171 Sirena sings along"]
  P2169 --> P2171
  P2171 -. "verse" .-> P2120
  P2165 --> P2173(["P2.173 Soundtrack reveal"])
  P2164 --> P2173
  P2171 --> P2173
  P2169 --> P2174["P2.174 Instruments"]
  P2166 --> P2175["P2.175 Fennimore's tonic"]
  P2165 --> P2175
  P2171 --> P2176["P2.176 Lottie's chant book"]
  P2148 --> P2177["P2.177 Bones, the eighth passenger"]
  P2170 --> P2177
  P2156 --> P2178["P2.178 Hezekiah's beat"]
  P2172 --> P2178
  P2164 --> P2179["P2.179 Wren's rhymes → 0842"]
  P2126 --> P2180["P2.180 The Watcher's margins"]
  P2126 --> P2181["P2.181 Library marginalia"]
  P2181 -. "overdue" .-> P2111
  P2181 -. "booth" .-> P2101
  P2158 --> P2182["P2.182 Gorm's bowline"] -. "alt route" .-> P2147
  P2183["P2.183 Mr. Corbie (night sweeper)"]
  P2169 --> P2184["P2.184 Wren's beach rig (0606)"]
  P2163 --> P2185["P2.185 Vane's small voice"]
  P2184 --> P2186{"P2.186 One whistle, two places"}
  P2185 --> P2186
  P2186 -- "tell" --> P2187a["P2.187a They meet at the Lookout"]
  P2186 -- "keep secret" --> P2187b["P2.187b Anonymous friends"]
  P2189["P2.189 Lynn's moon story"] --> P2190["P2.190 Castaway's fire 2-7-2-8"]
  P2199["P2.199 Little Rook's bell"] -. "alt digits" .-> P2191
  P2190 --> P2191["P2.191 Moon line, Pier 1 booth (3 free calls)"]
  P2194["P2.194 Coffee wakes the sleeper"] --> P2191
  P2191 --> P2192["P2.192 Operator = Pirate on the Moon (Pier 1)"]
  P2192 --> P2205["P2.205 Mend the beach wire (Act 3)"]
  P213["P2.13 wire found cut"] --> P2205
  P2205 --> P2206["P2.206 Moon rings TELLEFONE (free calls)"]
  P2193 --> P2207{"P2.207 Valiant & the silver ones (2 of 3)"}
  P2206 --> P2207
  P2188["P2.188 Silversliver forecast"] --> P2207
  P2193["P2.193 Valiant buys shells"] --> G((Groten))
  P2196["P2.196 Market selling"] --> G
  P2197["P2.197 Seeds -> crows"] --> G
  G -. "1 Groten/call after 3" .-> P2191
  P2198["P2.198 Ingrid's frights"] --> P2200["P2.200 Flowers (Act 3)"]
  P2195["P2.195 Ravenhill in the tide"]
  P2186 --> P2188["P2.188 Silversliver forecast"] -.-> P2167

  subgraph TPP["Professor Pages"]
    P264["P2.64 The Professor's questionnaire"]
    P265["P2.65 Last orders for the Professor"]
    P266["P2.66 The paper he missed"]
    P267["P2.67 Show the memo around (optional)"]
    IPM[/"I.pages_memo"/]
    P264 --> P265 --> P266 --> IPM
    IPM -.-> P267
  end
  P216 --> P264
  P253 -. "Magdalene counter-interviews" .-> P264

  subgraph TDU["Dual play and the whale"]
    P268["P2.68 The baton (dual play)"]
    P269["P2.69 Two places at once"]
    P270["P2.70 Distract and search"]
    P271["P2.71 The Watcher rows to the lighthouse"]
    P272["P2.72 Feed the whale"]
    JRF[/"J.rummage_final"/]
    P268 --> P269
    P268 --> P270
    P268 --> P271
    P273["P2.73 Silent at the stalls"]
    P274["P2.74 Lunch with PSY-CORP"]
    P272 --> JRF
  end
  P222 --> P268
  P239 --> P273
  P264 --> P274
  P269 --> P218
  P271 --> P226
  P227 --> P272
  P223 --> P272

  P217["P2.17 Lens views: Sea Lab, blimp, pirate ship"]
  A2 --> P217

  A2 --> P201
  A2 --> P205
  A2 --> P206
  A2 --> P215
  A2 --> P210
  A2 --> N
  A2 --> ND
  A2 --> P216

  P220["P2.20 Canoe at dawn"]
  P221["P2.21 Meet Rummage"]
  P222["P2.22 Rummage's barter"]
  P223["P2.23 Ask the right question"]
  P224["P2.24 Worms or home"]
  P225["P2.25 The note on the lighthouse door"]
  P218["P2.18 Phone Hawthorne Melody"]
  P226["P2.26 Hand over the key, the tour"]
  IP[/"I.polaroid_whale"/]
  IW[/"I.lighthouse_key"/]
  HAND(["HAND-OFF: Act 3, play switches to the Watcher"])

  KA --> P220
  KB --> P220
  KC --> P220
  P220 --> IP
  P220 --> P221 --> P222
  IX1 --> P222
  IX2 --> P223
  IP -. "fallback trade" .-> P222
  P227["P2.27 Rummage's Groten bounty (metal detector)"]
  IMD[/"I.metal_detector (loaned)"/]
  JSHIP[/"J.rummage_ship"/]
  P221 --> IMD --> P227
  P227 -. "alt route to key" .-> P222
  P217 --> JSHIP --> P223
  P222 --> P223 --> IW
  IW --> P224 --> P225 --> P218 --> P226 --> HAND

  OPT["Optional P2.30 MEAT Clown Convention"]
  P221 -. "W_FLYER next Day" .-> OPT
  OPT2["Optional P2.31 Market Day: the MEAT Clown sign"]
  OPT3["Optional P2.32 Bureau-Crabs' 83rd Annual Company Party"]
  A2 -.-> OPT2
  P204 -.-> OPT3
```

Shapes: rounded = act boundary, rectangle = puzzle, slanted = item/token, hexagon = time gate, dotted = optional or fallback.

### 3.3 Puzzle tables

#### Act 1
| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P1.01 | R1.02 (ladder foot, by the Pier Library) | **[CANON v17]** The soggy journal washed ashore near the Pier Library: the Revenant spots it and **tells the Watcher where it is**; the player waits while the Watcher walks over (slowly, coat flapping) and picks it up; he wrings it out, reads a page, then hands it to the Revenant to carry | Eye on the sodden lump by the Library ladder → Mouth to the Watcher: "Your journal's by the ladder." (the Revenant can't lift waterlogged things yet; tutorial for "ask the Watcher") | `I.journal`. Trying to return it: the Watcher says *"Keep it, until some of my questions are answered."* (repeatable Flavor line) | H1 *"Something of mine drowned by the Library. It still talks in ink."* H2 *"Wet pages keep secrets badly."* | Mouth: *"Tastes of salt and regret. Mostly regret."* |
| P1.02 | R1.02 | **[CANON reworked]** Look through the Watcher's binoculars: he keeps them, and the player sees through the lenses whenever he raises them | `I.journal`; Mouth → "May I see what you see?" (Item-gated) | `F_LENSES`: from now on Mouth/Hand on the Watcher → he raises the binoculars and the player picks a view (lighthouse, Bureau lunch table, blimp, PSY-CORP Sea Lab, pirate ship) | H1 *"My eyes stay with me. Stand close and borrow the view."* H2 *"Ask him, when you have the book in your pocket. He raises the glasses; he does not lend them."* | Hand on the binoculars: *"Mine. You may look; you may not keep."* |
| P1.03 | R1.01 | **[CANON]** The Jelly Joy event: candies are dropped on the beach and a crowd runs around grabbing them; grab yours | Hand on the drop spots before the crowd does (3/Day, respawn; can't fail, the crowd just leaves a few) | `I.jelly_joy` ×3 (the event repeats every Day, so the player can always hold a spare; the 3/Day cap is for the beach pick-up only, not a carry limit) | H1 *"PSY-CORP is raining sweets again. Joy, they call it. Sedation, the tide calls it."* H2 *"The crowd is greedy and brief. A sweet left on the sand is still a sweet."* | Eat one: *"I feel... adequately serene."* |
| P1.04 | R1.01 | Get the Bureau-Crabs talking | `I.jelly_joy` + a lens view (`F_LENSES`) of their lunch | Topic "Library hours"; slang *"hard up"*; → `T_DAY1_HIGH` | H1 *"The clerks lunch at noon and talk at no one."* H2 *"Even bureaucrats have a sweet tooth."* | *"We'd tell you, but you didn't take a number."* |
| P1.05 | R1.03 | Clear Salvoltar's overdue library card | `T_DAY1_HIGH`; Eye on the card drawer ("Salvoltarr, due Jul 30, 1822"); Mouth: "Forgive his debt" **[v22: Ingrid borrowed the book in his name; see Act 1 additions A1.1]** | `I.tide_table`; `I.groten_bookmark`; slang *"scuttlebutt"* | H1 *"She'll lend the sea to anyone who pays their debts."* H2 *"Someone mechanical owes her a lifetime."* | *"A is for Abyss. B is for... also Abyss."* |
| P1.06 | R1.04 | Get a Bureau permit to leave the beach | `I.tide_table` + `I.journal` (Form 8) **[v22: and the Gordo rescue (P1.09) done first; Thomasina holds her stamp until then, see Act 1 additions A1.3]** | `I.harbour_pass`; `T_DAY1_DUSK`; **Act 1 ends** | H1 *"Nobody leaves the beach without a form. The sand insists."* H2 *"Take what the librarian lent you, and the book, to the lunch table. They stamp what is written."* | *"Cause of death?" "Pending." "Excellent."* |
| P1.07 | R1.01 / R1.02 | **[CANON]** Read the number the scientist writes in the blimp window | The 1840s blimp drifts left to right a couple of times per Day (at each tide milestone); look through the Watcher's lenses (`F_LENSES`) while it passes: the view goes **inside the blimp** [CANON] | `I.crate_code` (inked into the journal) **[v22: foreshadowing only, not needed to end Act 1]** | H1 *"A man in the airship window is writing a number very carefully. People only do that with secrets."* H2 *"Watch the window, not the balloon."* | Missed it: *"Gone. It'll drift back; everything here does."* |
| P1.08 | R1.01 | **[CANON]** The first bottle: a stoppered PSY-CORP laboratory bottle (label and etched logo) in the tide line | `W_BOTTLE_1`; Hand on the bottle, Hand again to pull the glass stopper; the PSY-CORP logo is the first hint it came from the Sea Lab | `J.octo_note_1` (rolled-up note in odd purple-black ink, signed with a smudged tentacle print: *"If found, I am under the glass. Not drowned. Kept."*). Optional; seeds the thread | H1 *"The sea posts letters. This one has no stamp and too many fingerprints."* | Mouth on the bottle: *"Lab glass. Tastes of 'Better Living'. Don't."* |

#### Act 1 additions (CEC decisions and approvals, 10 Dec 2026)
Added by Inspira on branch inspira/act1-puzzles-20261210, **for CEC review; not merged**. Additive only (canon is add-only; no existing text removed). Sources: Inspira's savepoints 20261210 (Act 1 scope §0, the P1.05 card note, the Act 1 hints note). Items marked **[PROPOSED]** await CEC's pick; everything else was approved by CEC on 10 Dec 2026 (t386u / t387u / pt389u).

**A1.0 Decisions that apply to Act 1**
| # | Decision | Effect on the tables above |
|---|---|---|
| D1 | **Act 1 is the free release.** Acts 2–3 are a later paid unlock. Payment, price and stores are deferred. | No puzzle change. Act 1 saves carry over into the paid acts (default; no objection). |
| D2 | **The library-card date stays 1822, everywhere** (CEC: "keep 1822 instead of 1922"). | P1.05 "Salvoltarr, due Jul 30, 1822" is correct as written. Nothing to fix. |
| D3 | **The Gordo lamprey rescue is required before the harbour pass.** His *"Help!"* is heard only after the journal (P1.01). | P1.06 now also needs the rescue done (see the gate below). The rescue is numbered **P1.09** (CEC, 10 Dec 2026). |
| D4 | **P1.07 (the blimp number) is foreshadowing only.** It is not needed to end Act 1. | P1.07 stays as an optional look; no hint or flag gates the act on it. |
| D5 | **Background extras stay on the Beach and Pier 3 only** (plus the Library once high tide opens it). | No extras on other ground in Act 1. |
| D6 | **Gordo's diving suit:** the free Polyfork brass-helmet diver and moray eel may be used. **Gordo's face must be visible within the helmet.** | Art note only (Dali). |

**A1.1 P1.05 — the card was borrowed in Salvoltar's name (CEC-approved explanation)**
Salvoltar is a fortune-telling automaton, bolted to the Arcade floor; he cannot check out a book. **Ingrid the florist, a member of "Salvoltarr's Fan Club", borrowed the book in his name** to read aloud beside his cabinet, then forgot it. The card keeps its text *"Salvoltarr, due Jul 30, 1822"*; only the name on it is the machine's. Clearing the card points the player toward the Arcade (Act 2). **Ingrid and the Arcade are only mentioned in Act 1; neither is seen or entered.** No new item, flag, room or puzzle id: the reveal is dialogue only, inside the existing "Forgive his debt" exchange.
- **The borrowed book (new title, approved):** *The Lamplighter's Dream Almanack: Omens, Fortunes and Tides for the Coming Year*. It is not Vane's *Wanderers' Almanack* (P2.103–P2.105); the two stay distinct.
- **Rowena's exchange (6 approved lines):**
  1. **Revenant → Rowena** (Mouth, "Overdue cards"): *"There's a card in the drawer with a machine's name on it. Forgive his debt."*
  2. **Rowena:** *"Salvoltarr. Due the thirtieth of July, 1822. An automaton does not borrow books, dear. It has no pockets, and it is bolted to the floor of the Arcade."*
  3. **Rowena:** *"A fan of his did. Miss Ingrid, the florist, one of 'Salvoltarr's Fan Club'. She took out The Lamplighter's Dream Almanack in his name, to read aloud beside his cabinet. Then she forgot it. Fans remember the fortune and forget the due date."*
  4. **Watcher:** *"So the machine owes nothing, the florist owes a book, and the card owes an apology. Scuttlebutt, dear."* (slang word "scuttlebutt", as in P1.05)
  5. **Revenant** (thought, right-click): *"Somewhere past the beach there's an Arcade, a purple machine, and a florist who reads to it. I'd like to hear what it says."*
  6. **Rowena** (hands over the items): *"The tide table, for the Bureau. And a bookmark, an old Groten. Old money still spends. Return what you borrow. Even the silence."*
- The H1/H2 of P1.05 still work: Rowena's joke is that the machine's *name* owes her.

**A1.2 P1.09 — The Gordo lamprey rescue (CORE #8 of Act 1; numbered P1.09 by CEC, 10 Dec 2026)**
A gull tries at first to dig at the lamprey. **Gordo, in his deep-sea diving suit (face visible in the brass helmet), shouts *"Help!"* once the journal (P1.01) is in hand.** That inspires the Watcher to yank the lamprey off; the lamprey is thrown to the seagulls. The Revenant cannot yank it. **Required before the harbour pass.** Before P1.01 the rescue is not open, so no rescue hint fires. Extras glance at it; they never describe the yank.

**A1.3 The rescue gate on Form 8 (P1.06) — CEC chose "Thomasina holds the stamp"**
If the player brings Form 8 to the lunch table **before Gordo is rescued**, Thomasina does not stamp it. She holds her stamp with a quip until he is safe, then stamps as normal (the stamp, the pass and `T_DAY1_DUSK` then follow). The other option on the table, to stamp it but make dusk wait, was **not** chosen.
**Quip chosen by CEC (10 Dec 2026, pt398u)** (Thomasina Pâris, Bureau of Sand receptionist):
- **Quip A (CHOSEN / APPROVED):** *"Form Eight is in perfect order, dear, but the Bureau does not stamp a departure while a citizen is in distress. The ink would never forgive me. See to the gentleman in the helmet, and I shall see to the paperwork."*
- ~~**Quip B:** *"I never stamp over a person in difficulty. First the rescue, then the paper; the form will keep, and the gentleman in the helmet is making rather a point of it."*~~ **Not used.**

**A1.4 Hint ladders for the five required Act 1 rows that had none in the build**
Two tiers only (CEC 2 Dec 2026): **T1** direction; **T2** stronger, still short of the verb-plus-object answer. Pirate delivery: the first answered hint-call for an unsolved row speaks T1; a later call on the same row speaks T2. "Journal" lines are the journal H1/H2 (also now in the Act 1 rows above). Pirate lines keep his "Arr/ye/matey" burr. Wording is for CEC to approve or cut; the rescue is numbered P1.09 (see A1.2). Proposed `until` keys are listed per row for Watcher's build (the progress check must read item and story flags as well as journal entries).

| Row | Tier | Mouth | Line | Proposed until / kinds |
|---|---|---|---|---|
| P1.01 journal | T1 | journal / R1.02 extras | *"Something of mine drowned by the Library. It still talks in ink."* | `I.journal`; townsfolk, crab |
| P1.01 | T1 | pirate | *"Arr. There's a lump o' paper by the Library ladder, matey, wetter than a mermaid's pillow. It belongs to the fellow in the long coat. Tell him so."* | |
| P1.01 | T2 | journal | *"Wet pages keep secrets badly."* + *"He will fetch what a ghost cannot lift."* | |
| P1.01 | T2 | pirate | *"The sea soaked it, and ghosts don't lift soaked things. Go tell the coat-wearer where his book lies, and stand back while he wrings it."* | |
| P1.01 | ambient | R1.02 docker or tourist | *"Something of the Watcher's came in with the tide, by the ladder. Sodden, but it still looks like a book."* / *"I'd tell him, if I were a man who talks to that coat."* | |
| P1.02 binoculars | T1 | journal / R1.02 extras | *"My eyes stay with me. Stand close and borrow the view."* | `F_LENSES`; townsfolk |
| P1.02 | T1 | pirate | *"That coat on the pier end has a pair o' brass eyes round his neck, matey. They see farther than any gull. Ask him polite-like."* | |
| P1.02 | T2 | journal | *"Ask him, when you have the book in your pocket. He raises the glasses; he does not lend them."* | |
| P1.02 | T2 | pirate | *"Got his book, have ye? Now ask the man what he sees. Stand at his shoulder. He'll not hand the glasses over, but he'll let ye look."* | |
| P1.02 | ambient | R1.02 tourist | *"He never lends those glasses. Stand close and you might borrow the view."* / *"Whatever he sees, he keeps the seeing to himself."* | |
| P1.03 Jelly Joy | T1 | journal / R1.01 tourists | *"PSY-CORP is raining sweets again. Joy, they call it. Sedation, the tide calls it."* | `I.jelly_joy`; townsfolk, crab |
| P1.03 | T1 | pirate | *"Sky's droppin' sweets again, matey. PSY-CORP calls it joy. The crowd calls it theirs. Quick feet, or a patient gull."* | |
| P1.03 | T2 | journal | *"The crowd is greedy and brief. A sweet left on the sand is still a sweet."* | |
| P1.03 | T2 | pirate | *"Let the crowd trample each other, matey. They never get 'em all. What's left on the sand is still a sweet, and still yours for the pickin'."* | |
| P1.03 | ambient | R1.01 tourist / local | *"PSY-CORP is raining sweets again. Don't ask why."* / *"The crowd is greedier than the gulls. There's always one left in the sand."* | |
| P1.06 Form 8 | T1 | journal / crab at the Bureau door / tourist | *"Nobody leaves the beach without a form. The sand insists."* | `I.harbour_pass`; crab, librarian, townsfolk |
| P1.06 | T1 | pirate | *"Want off the sand, matey? The crabs'll want paper for it. They always want paper. Try the lunch table in front o' their sandcastle."* | |
| P1.06 | T2 | journal | *"Take what the librarian lent you, and the book, to the lunch table. They stamp what is written."* (softened from "into the Bureau": nobody goes inside) | |
| P1.06 | T2 | pirate | *"The octopus under the pier gave ye a tide table, didn't she? And ye've got the coat's book. Bring 'em both to the lady with the quill at the lunch table. She likes a signature she already knows."* | |
| P1.06 | T2 | Thomasina (tide table given, journal missing; already in the build) | *"And the book, dear. The sand likes a signature it already knows."* | |
| P1.06 | ambient | crab at the Bureau door, tourist | *"Nobody leaves the beach without a form. The sand insists."* / *"They stamp what is written. Bring writing."* | |
| P1.09 Gordo rescue | world | Gordo, after P1.01 | *"Help!"* (the shout is the beat's world hint) | P1.09 rescue done; townsfolk |
| P1.09 Gordo rescue | T1 | journal / R1.01 extras | *"A man in a diving-suit is shouting on the sand. Even the gulls have noticed."* | |
| P1.09 Gordo rescue | T1 | pirate (after P1.01) | *"Hear that, matey? Brass helmet, loud lungs, somethin' long an' hungry stuck to him. Even the gulls have noticed, an' they've seen worse."* | |
| P1.09 Gordo rescue | T2 | journal | *"The Watcher has hands. The fellow in the suit does not, just now."* | |
| P1.09 Gordo rescue | T2 | pirate | *"Ye can't pull it off, ghost-hands. Tell the coat on the pier end about the fellow in the helmet. He's got hands, and he likes a good yank."* | |
| P1.09 Gordo rescue | ambient | R1.01 beach extra, after the shout | *"A man in a diving-suit is making a fuss on the sand. Even the gulls have an opinion."* / *"I wouldn't put my hands in that. Someone with hands might."* | |

**A1.5 Pirate line fix (CEC approved):** the Library hint (`helpline_library`, P1.05) said the library was "under the Market pier"; the Pier Library is under **Pier 3**. The line now reads *"Under Pier 3, in the dark where the stilts drip, there's a librarian with more arms than a kraken. Talk soft. She files loud folk under 'Overdue'."* (text in `game/npc/helpline_lines.json`; the recorded voice clip `helpline_library.ogg` still says "Market pier" and needs a re-record).

**A1.6 Open points for CEC:** ~~pick Quip A or B (A1.3)~~ **RESOLVED: Quip A chosen (CEC, pt398u).** ~~whether the rescue gets a puzzle id (suggest **P1.09**)~~ **RESOLVED: numbered P1.09 (CEC).** Still open: how the player starts the rescue (a Mouth line to the Watcher, or he acts on the shout alone; the hint lines point at "tell the coat" without naming a verb).

#### Act 2, Thread A: The Missing Wife
| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P2.01 | R1.01 lunch table | Hear the widower | Act 2 start | Topic "Juniper" [CANON name] | H1 *"A clerk's wife went for a walk on the pier. The pier came back alone."* | *"She said I'd lose my head over paperwork. She was half right."* |
| P2.02 | R1.02 | **[CANON staging]** Watch the PSY-CORP scientist eat a crab: close-ups, loud crunching, his deep satisfaction | Eye at the picnic table | `F_ANKLET_SEEN` (logged quietly, no fanfare); slang *"landlubber"*. The player should nearly forget it; it clicks a little later when the widower's topic and the anklet clue meet (H2 on P2.03 fires only after P2.01) | H1 *"A man enjoying lunch rather too much."* (deliberately mild) | *"Lunch. Probably. I'm not getting closer."* |
| P2.03 | R1.02 | Get the anklet and badge | `F_ANKLET_SEEN` + P2.01 (the clues come together) + `I.jelly_joy` on his tray (he dozes off) | `I.shell_anklet`; `I.psycorp_badge` | H1 *"Juniper wore shells on her ankle. That man's plate had shells. Oh."* H2 *"PSY-CORP builds calm. Let him have a taste of it."* | *"Mmm... delicious... compliance..."* |
| P2.04 | R1.04 | Give the widower closure | `I.shell_anklet` | **KEY A** `I.canoe_permit` | H1 *"Grief is a form, too. Somebody has to stamp it."* | *"Form 12: Widowed, Regrettably."* |

#### Act 2, Thread B: Fortunes and Groten
**Groten budget [CANON: Salvoltar costs 2] (v12: unchanged; tokens are optional):** tokens only come from changing Groten (1 → 4), so Salvoltar at 2 Groten or 8 tokens costs the same and the required total stays 3 Groten. Ticket prizes and the addict are optional sinks; all Groten sources stay daily, so overspending never dead-ends. 3 Groten are needed (2 for Salvoltar + 1 for Nuggets). There's one one-off source (the bookmark, 1) and three **repeatable** sources (Victrola tip 1/Day, the tide-line coin 1/Day, the Pier 5 barnacle coin 1/Day). That's up to 3 per Day, so a player who spends Groten elsewhere (MEAT Clown snacks, extra fortunes) only has to Anchor for the next Day. No dead end.

| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P2.05 | R2.05 | Change the 1822 bookmark coin | `I.groten_bookmark` → cashier | `I.groten` +1 (one-off) | H1 *"Old money still spends, if you smile at it."* | *"A ghost asking for change. We get that more than you'd think."* |
| P2.06 | R2.06 | Play the right record for a tip | Right record on the Victrola | `I.groten` +1 (1/Day); slang *"splice the main brace"* | H1 *"Pick the song with a lighthouse in it."* H2 *"The bartender hums it when he wipes the third glass."* | Wrong record: all 5 patrons sigh in unison |
| P2.15 | R1.01 tide line; R2.02 beams | **[CANON idea]** Beachcombing and beams | Hand on the tide line after any tide milestone; Hand on the Pier 5 beams at low tide | `I.groten` +1 each (1/Day each) | H1 *"The sea pays in small change. Check the tide line and the barnacles."* | Barnacle: *"Finders keepers. Barnacles weepers."* |
| P2.07 | R2.05 | Get a fortune from Salvoltar, the Arcade's fortune machine | **2** `I.groten` [CANON] in his Groten slot, **or** 8 `I.gha_token` (same value, P2.51) | `I.fortune_ticket` ("WHAT THE SEA SWALLOWS, IT KEEPS IN A CABINET.") [PROPOSAL text] | H1 *"Salvoltar sees nothing and says everything. Two Groten makes him chatty."* | Mouth on the ball: *"Purple. Tastes purple."* |
| P2.08 | R2.05 | Buy bait | 1 `I.groten` | `I.meat_nuggets` | H1 *"MEAT Clown makes something that fish might respect."* | *"Ingredients: yes."* |
| P2.09 | R2.06 | Hire the two fishermen | `I.fortune_ticket` + `I.meat_nuggets` | **KEY B** `F_FISHERMEN_HIRED` | H1 *"Give them a sign and a snack."* | *"We don't row for ghosts. ...Unless the machine says so."* (They're regulars at the Tavern and friends with the pier fishermen [CANON], who vouch for the Revenant if asked [PROPOSAL].) |

#### Act 2, Thread C: The Midnight Caller [CANON reworked]
**[CANON]** The Midnight Caller is a Hooded Echoes cultist who uses the **beach** booth. The Hooded Echoes appear only at night, and very late at night they dig in the beach sand with shovels. The dial-out puzzle happens at the **Pier 1** booth.
| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P2.10 | R1.02 | Read the lighthouse lamp as a number | Eye through `I.binoculars` at the lighthouse at night | `I.lamp_number` | H1 *"The light blinks like it's counting something. Count with it."* | Day: *"It's sleeping. Lighthouses are nocturnal."* |
| P2.11 | R1.01 | **Scene A [CANON]:** the Caller alone in the beach booth, shaking; only whispers are audible | `T_NIGHT`; Eye/Mouth at the booth. Calm him with a `I.jelly_joy` slipped under the door [PROPOSAL] so the whispers turn into words | Topic: *"The light stopped answering. We dig for the line."* | H1 *"Someone shivers in the beach booth, whispering to nobody. Or to somebody very far away."* | Mouth: he whispers back *"...shhh... it's listening..."* |
| P2.12 | R1.01 | Join the Echoes' late-night dig | `T_DEEP_NIGHT` (Anchor again after night); Interrogation slang match with the lead digger | They're digging for the **telephone wire** [CANON]; they find it cut, running west toward the light; invitation to the ring | H1 *"After midnight the hoods dig. They aren't burying anything. They're looking."* | Hand on a shovel: *"Ghosts don't dig. We haunt holes professionally."* |
| P2.13 | R1.01 | **Scene B [CANON]:** the hooded group around the booth while one shakes inside with the phone | P2.12 done; next `T_NIGHT` | They learn the beach line is dead (wire cut); only the Pier 1 booth still reaches the light [PROPOSAL] | H1 *"The beach line is cut. The pier still has a voice."* | Echoes in chorus: *"Do not answer when it rings."* "It isn't ringing." *"...Do not answer anyway."* |
| P2.14 | R2.01 | Ring the lighthouse from Pier 1 | `I.lamp_number` + P2.13 | Nobody answers (Hawthorne Melody is locked out, see P2.25), but the lamp answers: it blinks back and the fog lifts next dawn [PROPOSAL] → **KEY C** `W_FOG_LIFT` | H1 *"Every lighthouse has a number. The light has been telling me."* | Wrong number: breathing, *"Wrong tide."* |

#### Act 2, Thread D: The Cliff and the Cave [CANON setting/reveal; puzzles PROPOSAL]
Optional for the Act 2 canoe (not a key thread), but it sets up the Selkie reveal. Every clue is written into the journal (§1.1).
| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P2.33 | R2.03, R2.13 | Market rumours: Eye the booths, talk to merchants and the Pier 2 loaders | Talk to 3 of the 7 merchants (any order); the Curio City Curio Shop seller and the blanket/slops seller are the key ones | `J.blanket_buyer`: *"The Watcher buys a blanket and a loaf every few days. Says it's for his feet."*; flavour clues about the bottle of laughter, shell necklaces, odd things | H1 *"Markets know everything. They just charge for it."* | Bottled fog: *"Vintage 1903. Very foggy year."* |
| P2.34 | R2.03 (or wherever Finkman is, `W_FINKMAN_n`) | The laughter trade (barter chain): get the stair-gate key from the gloomy lantern merchant (the lookout keeper's brother; they fell out and haven't spoken in years) | `I.jelly_joy` → **The Marvelous Finkman** [CANON: he sells the Bottles of Laughter], snake-oil man with a sweet tooth → `I.bottle_of_laughter` (or free via P2.43); open it at the gloomy merchant → he laughs for the first time in years | `I.lookout_key` + `I.brother_lantern` ("Take him this. Tell him... tell him it still lights.") | H1 *"The lantern man hasn't smiled since his brother left the lookout. The Marvelous Finkman sells laughter by the bottle, if you can find where he's hollering today."* H2 *"Finkman takes payment in sweets. Snake-oil men always do."* | Open the bottle yourself: *a ghostly giggle.* *"Wasted. Worth it."* |
| P2.35 | R2.10 | The lookout gate: the cliff stairs are chained at the bottom ("LOOKOUT CLOSED: KEEPER NOT RECEIVING"); the keeper chained himself in after the falling-out | `I.lookout_key` | Access to the Lookout; the coin telescope | H1 *"There's a lookout up the rock wall. Someone chained the stairs."* | Hand on the chain: *"Ghosts walk through walls. Not through padlocks. Union rules."* |
| P2.36 | R2.10 | **[CANON clue]** The Watcher's errands: from the telescope, at dusk, watch the Watcher carrying blankets and food along the foot of the rock wall | P2.42 (keeper's telescope permission) + `T_DAY_n` dusk (Anchor on the Lookout bench) | `J.watcher_supplies`: he stops at the bush row and is gone a while | H1 *"From up here you see who goes where. The Watcher goes somewhere."* | Telescope at the blimp: *"They're waving. Or drowning. Hard to say."* |
| P2.42 | R2.10 | **[CANON exchange; design PROPOSAL]** The keeper's trade: he won't talk to anyone, until the Revenant gives him something | `I.brother_lantern` given to the keeper (he can't see the Revenant; v25b: the Revenant **tips the lantern off Alistair's stall hook into the canoe-bound crate/at Vane's feet** or nudges Alistair to send it up, see Revenant rule) | He hangs it on the flagpole and lights it (the brothers' old signal; the lantern merchant sees it from the Market, gag); **info:** `J.keeper_tale`: *"Every dusk the Watcher comes along the foot of my wall with a basket and a blanket, and goes into the bushes. Not my business. Neither was the ship."*; **item/permission:** free use of his telescope (P2.36). Bonus hint toward Rummage: he watched someone sail off in a peg-legged man's ship (ship thief, details TBD) | H1 *"A man alone at the top of the stairs, talking to his flag. He has a brother at the Market."* H2 *"The lantern merchant sent something up with me."* | Mouth before the lantern: *"Lookout's closed. I'm looking out. Go away."* |
| P2.43 | any pier / R1.01 / R2.03 (Finkman's spot) | **[PROPOSAL gag-puzzle, optional]** Finkman's gadget pitch: his newest invention, the *Patented Spectral Revealing Spectacles*, doesn't work, and the crowd jeers | `W_FINKMAN_n` on a pier Day; Hand on the spectacles while a volunteer wears them (the Revenant waves) | The volunteer shrieks, the crowd buys out his stock; grateful Finkman gives a free `I.bottle_of_laughter` (skips the Jelly Joy in P2.34) | H1 *"A salesman selling spectacles that see ghosts. I could make an honest man of him."* | Finkman: *"Ladies, gentlemen and the recently deceased!"* |
| P2.44 | R1.01 / any tourist spot | **[CANON idea (a); design PROPOSAL]** The ghost in the photo: a tourist's Polaroid captures the Revenant | `W_TOURISTS_n`; stand in the frame (Anchor next to a posing tourist) | `I.ghost_photo` (the tourist drops it, spooked) + `J.ghost_photo`. **Use:** proof for someone who can't see him: show **Vane Brackett** (P2.42) and he talks to the Revenant directly and adds his submerged-city dream (`J.vane_dream`, Selkie/Atlantis hint). Also a Gag with the Watcher: *"You photograph terribly."* | H1 *"The tourists photograph everything. Even things that aren't there."* | Tourist: *"Gerald, there's a man in a hood behind you." "There's nobody behind me."* |
| P2.45 | R1.01 beach / R2.13 Pier 2 / Pier 4 | **[CANON idea (b); design PROPOSAL]** Evidence on film: a tourist's Polaroid catches PSY-CORP doing something evil: scientists pouring glowing neon jars into the sea off the Sea Lab, the night after `W_CRATE` | `W_TOURISTS_n` after `W_SCI_2`; Eye the tourists' snapshots board (they pin duplicates at the Market) or trade the tourist a Jelly Joy for it | `I.psycorp_photo` + `J.psycorp_photo`. **Uses:** (1) item-gated question in P2.23 (Rummage explains what the jars do to the sea); (2) shown to the searching scientists, they back off (ends `W_SCI_n` pestering) [PROPOSAL]; (3) Act 3 evidence alongside the jars and badge [carryover approved] | H1 *"A tourist photographed the Sea Lab at night. Something green was going into the water."* | Tourist: *"Is that part of the tour?"* |
| P2.46 | R1.01, R2.09, R2.02 (shoreline) | **[CANON]** Bottles along the shore: collect Brother Octopus's notes across Act 2 | `W_BOTTLE_n` (one per 2nd Day, at a different shore spot each time; the journal marks where the tide is "posting") | `J.octo_note_2..5` (journal only; the empty PSY-CORP lab bottles stay on the beach, so no inventory cost). Notes describe tanks, "brass-eyed men", the glowing jars being brewed, a window that sees the pier lights | H1 *"Another letter from under the glass. Someone is counting on the tide being a postman."* | Fifth bottle: *"PS. Please hurry. PPS. Bring snacks."* |
| P2.47 | R1.03 | **[CANON reveal]** The ink she knows: show Librarian Rowena the notes; she recognises her brother's handwriting and ink | ≥ 3 `J.octo_note_*` + P1.05 done; Mouth → "Do you know this ink?" (Item-gated, journal) | Her surname comes out: **Rowena Mantleby** [CANON v13]; "Brother Octopus" (how the player thinks of him until now) = her brother **Oliver Mantleby** [CANON v13], trapped at the PSY-CORP Sea Lab. `F_ROWENA_BROTHER`, `J.mantleby`. She asks the Revenant to keep watch for more bottles. Lens view of the Sea Lab (P2.17) now shows a faint tentacle at one window [PROPOSAL]. **No Sea Lab visit in v1** [CANON]; rescue is part two | H1 *"The Librarian keeps ink in jars. The bottles are written in ink like hers."* | Rowena: *"He always did press too hard on the downstrokes."* |
| P2.48 | outdoors → R2.05 | **[CANON]** Frog rain: shelter, and follow the Watcher to the Arcade, where he plays skee ball; overhear him | `W_FROG_RAIN`; follow the Watcher (he heads for the Arcade with his coat over his head) | Overheard while he plays skee ball with the cashier [PROPOSAL content]: (1) *"Hawthorne locked himself out of his own light, the fool"* → seeds P2.25; (2) *"PSY-CORP rains frogs when a test goes wrong. Last time it was sardines."* → `J.frog_tests`; (3) *"I need more blankets. Don't ask."* → seeds `J.watcher_supplies` (P2.37). All into the journal | H1 *"It's raining frogs. Everyone's going indoors. I should hear what indoors says."* | Frog lands on the Revenant: passes straight through. *"Rude."* |
| P2.49 | R2.06, R1.03, R1.04 | **[CANON structure; clues PROPOSAL]** Three more shelters: during the rain, visit 3 indoor places to learn clues (least build: existing interiors) | P2.48 done; any order | **Tavern:** Hiram and Morwenna: frogs smell of the Sea Lab outflow; the frogs came from the east, where the Sea Lab sits → `J.frog_tavern`. **Pier Library:** Rowena's records: frog rain in 1871 and 1887, both the week PSY-CORP *"expanded"*; plus a damp line about her brother (*"he hated rain"*) → `J.frog_library`. **Bureau of Sand:** crabs file Form 23, "Act of Frog"; gossip that one frog escaped a tagged batch, "Specimen 23", and is hiding under the beach booth → `J.frog_bureau`. All 3 → rain clears; `J.frog_pattern` | H1 *"The Tavern, the Library, the Bureau: everyone's sheltering somewhere, and everyone's talking."* | Bureau: *"Frogs are not a recognised weather category. File under Fish, Vertical."* |
| P2.50 | R1.01 (under the beach booth) | **[CANON]** The surviving frog: a frog tested on at the PSY-CORP Sea Lab (tag "SPECIMEN 23") who answers questions | `J.frog_pattern` (or `J.frog_bureau`); Q&A puzzle: questions are Item-gated choices built from journal entries; right question → real answer, vague question → *"Ribbit."* | Answers [PROPOSAL]: the jars are "Better Living" (a calm-maker, the same as Jelly Joy, only stronger) → `J.frog_answers`; *"The one with eight arms writes letters at night. They don't know."* (counts toward P2.47); the Sea Lab has a tank room with a window to the pier lights. **Kept open:** what PSY-CORP is making it all *for*, who runs it, how to get in: the frog doesn't know (*"I'm a frog."*) | H1 *"A frog with a number on its leg. It's been somewhere a frog shouldn't."* | *"Can you talk?" "Can you be dead? We all have our things."* |
| P2.51 | R2.05 | **[CANON games; economy PROPOSAL; optional]** GHA tokens and tickets: change Groten for tokens, play, win tickets, redeem prizes | `I.groten` → coin machine → 4 `I.gha_token`. Each game costs 1 token and pays tickets by performance | `I.gha_ticket` (a counter, not slots); prizes below; all minigames skippable: a "Let the machine play" option pays the minimum tickets | H1 *"Four tokens for a Groten. Grey Harbour has a lot of ways to lose a coin happily."* | Pinball tilt: the MEAT Clown face says *"Ingredients: yes."* |
| P2.52 | R2.05 | **[CANON idea; name PROPOSAL]** The Salvoltar addict: **Mordecai Crowley** (maps tarot to harbour currents; a sailor hooked on Salvoltar) does favours and gives information for tokens | 2 `I.gha_token` per favour (max 3 favours) | Favours [PROPOSAL]: (1) the stolen pirate ship's new name and mooring → `J.rummage_ship` early; (2) the Hooded Echoes' dig night → skips one Anchor for P2.12; (3) he plays Salvoltar for you and hands over the fortune (alternative to P2.07 if you'd rather spend tokens) | H1 *"That man feeds Salvoltar like it owes him a future. Maybe it does."* | *"The cards say the tide turns at four. Salvoltar says three. I'm going with Salvoltar."* |
| P2.53 | R2.06 Tavern | **[CANON character; trigger PROPOSAL]** The investigator who sees ghosts: **Magdalene Corvus** sets up her spirit gauge in the Tavern; it twitches near the Revenant, but she isn't sure | `W_CORVUS`; show her `I.ghost_photo` (P2.44), **or** Hand on her gauge so the needle points straight at you | She can see and talk to the Revenant [CANON] → `F_CORVUS_ALLY`; new verb option "Ask Magdalene about…" (she interviews NPCs the Watcher can't or won't) → **CS.13** | H1 *"A woman with a brass gauge is measuring the Tavern's ghosts. It's me. I'm the ghosts."* | *"Either you're a spirit or a very cold draught with opinions."* |
| P2.54 | R1.02, R2.06 | **[PROPOSAL]** Ask Magdalene to interview **Giles Weatherwax** (PSY-CORP staff won't talk to the Watcher) | `F_CORVUS_ALLY` + P2.02 done; she poses as a "wellness journalist" | `J.giles_slip`: *"Tank Room B is off-limits. Something in there writes on the glass."* (points toward Oliver; no way in, Sea Lab stays closed) | H1 *"PSY-CORP's men clam up around the Watcher. Not around a lady with a notebook."* | Giles: *"Better living! Also, no comment."* |
| P2.55 | R2.03 | **[PROPOSAL]** Ask Magdalene to talk to the **Atlanteans** (they ignore the Watcher, who's hiding Selkie and won't go near them) | `F_CORVUS_ALLY` + P2.39 | `J.atlantean_word`: *"She was promised. A promise in Atlantis outlives the sea."* (half an answer; the full reason stays open) | H1 *"The green men won't speak to a man who looks guilty. Magdalene looks curious."* | *"Have you seen her?" "I've seen a lot of things." "That is not a no."* |
| P2.56 | R2.05 | **[PROPOSAL]** A séance at Salvoltar: Magdalene reads the machine itself (the Watcher refuses: *"I don't take advice from furniture."*) | `F_CORVUS_ALLY` + P2.07 done; 2 `I.groten` or 8 `I.gha_token` | `J.salvoltar_reading`: a second fortune aimed at the Watcher, *"The watched one is watching back."* (flavour; mysteries untouched) | H1 *"Salvoltar talks to everyone. Magdalene thinks it might listen, too."* | Salvoltar: *"Salvoltar says so."* |
| P2.57 | R1.01, R2.06 | **[PROPOSAL]** Canvass the tourists and Tavern regulars for photos and sightings | `F_CORVUS_ALLY` + `W_TOURISTS_n` | Her file `I.corvus_report` (signed testimony + 3 sightings); alternative route to `I.psycorp_photo` (P2.45); counts for Ending 3 | H1 *"Witnesses talk to an investigator. They just stare at a ghost."* | Tourist: *"I'll tell you everything if you're on the telly."* |
| P2.58 | R2.12 → R1.02 | **[CANON ravens; trigger PROPOSAL]** Two ravens: the Watcher catches the Revenant leaving the cave, decides to trust him, and lends Huginn and Muninn | P2.38 | `F_RAVENS`: "Send a raven" option (§1.5) | H1 *"He knows I found the cave. He's handing me his birds instead of a lecture."* | Huginn: *"Why's he see-through?"* Muninn: *"He always was."* |
| P2.59 | R2.12 (by raven) | **[PROPOSAL]** A note for the cave: warn Selkie when the Atlanteans reach the Market | `F_RAVENS` + P2.39; send Muninn with `J.siren_buoy` | Selkie's reply `J.selkie_reply` (*"They won't find me. Tell him thank you for the blankets."*) + **I.atlantean_pearl** (one pearl from her hair, for safekeeping) → Ending 2 | H1 *"She can't come out. A raven can go in."* | Huginn: *"Why can't I go? I'm faster." "She likes Muninn."* |
| P2.60 | R2.10, R2.08 (by raven) | **[PROPOSAL]** Letters to the Lookout and the whale: ask Vane and Rummage what they know about the stolen ship. Old name = **COO-EE-OH** [PROPOSAL, see P2.76]. | `F_RAVENS` + `J.rummage_ship`; send Huginn to each | `J.vane_reply` (the night the ship was cut loose) + `J.rummage_reply` (the ship's old name, carved on a feather tag) → Ending 5 | H1 *"Two men who never leave their posts. One bird who never sits still."* | Rummage: *"Tell the ghost the bounty's still open. And to stop sending birds into my whale."* |
| P2.61 | (by raven, off-map) | **[PROPOSAL]** Write to Magdalene after she leaves | Magdalene gone (after P2.26) + `F_RAVENS`; send Huginn with any `J.*` she asked about | `J.corvus_postscript` (her conclusions; *"Your harbour's haunted by more than you."*); counts as **I.corvus_report** for Ending 3 if the report was missed | H1 *"She left her card. Ravens read cards."* | — |
| P2.62 | (by raven, Sea Lab; never visited) | **[CANON idea; PROPOSAL]** Under the glass: send Muninn to Oliver Mantleby with Rowena's letter and the pier-light count | `F_RAVENS` + `J.mantleby` (P2.47) + Rowena's letter (asked for in her tree) | Muninn returns late, wet, with an ink-stained feather: `J.oliver_reply` (cryptic [CANON for the cliffhanger]: *"Count the lights. Not yet. They hear the glass."*). **Required for Ending 4** → **CS.14** | H1 *"Rowena can't swim out. The glass can't be opened. But it has a window, and Muninn remembers windows."* | Muninn: *"It was dark. Something knocked back."* |
| P2.63 | anywhere (optional) | **[CANON idea]** Muninn remembers: replay any journal entry or skipped cutscene | `F_RAVENS` | Recap / replay menu (Journal "Scenes" page) | H1 *"Muninn never forgets. Useful, for a bird. Tiring, for a ghost."* | Muninn: *"You've asked me that four times."* |
| P2.64 | R1.01, R1.02, R2.03, R2.06 | **[CANON character; content PROPOSAL]** The Professor's questionnaire: **Professor Pages** (PSY-CORP), always clutching a stack of loose papers, interviews locals and tourists | `W_SCI_2` (scientists searching); follow him, Eye/listen to 3 interviews (overheard) | `J.pages_questions` (his odd questions: *"Do you hear the buoy in your sleep? Rate your calm after Jelly Joy, 1 to 10. Have you seen any frogs that look… educated?"*). With `F_CORVUS_ALLY`: Magdalene counter-interviews him and he calls Giles over to vouch for him (overheard: Giles: *"He's… a colleague. Loosely."*) | H1 *"A man with more papers than hands is asking the harbour how calm it feels."* | Pages to the Revenant (can't see him): *"Strange. The questionnaire says 'no one here'."* |
| P2.65 | R2.06 | **[CANON ejection; trigger PROPOSAL]** Last orders for the Professor: get him thrown out of the Grey Harbour Tavern | `J.pages_questions`; tell Vespera (or have Magdalene tell her) what he's been asking her regulars; then he asks Harold about his "37 missing years" and Hiram whether he "caught anything in a human coat" | The regulars freak, Vespera throws him out (echoes the scientists' skirmish, Ep154); his papers spill on the floor; he scoops them up and thinks he has them all → **CS.15** → `F_PAPERS_EJECTED` | H1 *"The regulars don't like being studied. Vespera likes it even less."* | Vespera: *"Out. And take your clipboard's friends with you."* |
| P2.66 | R2.06 | **[CANON find; spot PROPOSAL]** The paper he missed: one sheet slid **into the brass spittoon** under the corner table | `F_PAPERS_EJECTED` + next milestone (Anchor at the hearth); Eye the spittoon (a corner of paper sticks out); Hand (the Revenant fishes it out: *"The things I do for evidence."*) | **I.pages_memo** + `J.pages_memo` (contents below) → Evidence ending | H1 *"He counted his papers. He didn't count the spittoon."* | Mouth on the spittoon: *"No."* |
| P2.67 | R1.02 (Giles) / R2.06 (Magdalene) | **[PROPOSAL, optional]** Show the memo around: Giles panics (*"That's not mine. That's Pages'. I never saw it. Give it back."*) → `J.giles_panic`; Magdalene copies it into her report (counts toward `I.corvus_report`) | `I.pages_memo` | Confirms the memo is genuine PSY-CORP | H1 *"A paper is only evidence if somebody flinches."* | — |
| P2.68 | R2.08 → R1.02 | **[CANON idea; timing PROPOSAL]** The baton: near the end of Act 2, once the key is won (P2.22), the Watcher says *"Two of us. Two places. Let's be clever."* → **dual play**: switch between the Revenant and the Watcher (Maniac Mansion-style) | `I.lighthouse_key` | `F_DUAL`: switch button; each character keeps their own inventory (the Watcher holds his tools; the Revenant holds the journal and small items). **Revenant only:** walks through walls/doors, unseen by most, floats over water short distances. **Watcher only:** lifts heavy/wet things, uses his tools, talks to people who can't see ghosts (Hawthorne, Professor Pages, Giles), rows boats | H1 *"He can't walk through walls. I can't lift a teacup. Between us, we're one competent detective."* | Swap gag: *"Your turn to be dead."* |
| P2.69 | R2.01 + R2.09 | **[PROPOSAL]** Two places at once: the Watcher waits at the Pier 1 booth while the Revenant reads Hawthorne's number off the clues in the lighthouse bushes and on the beach (P2.24), then switch and dial (feeds P2.18) | `F_DUAL` + `F_NOTE_READ` | The number, read live; P2.18 can be completed | H1 *"One of us reads the bushes. One of us holds the phone."* | Wrong order: *"Hello? Hello? It's a bush."* |
| P2.70 | R1.02 / R2.06 | **[PROPOSAL; eavesdrop CANON v18]** Distract, search, and listen: the Watcher keeps Professor Pages talking (lie compass needle swinging), while the Revenant walks through the pier shack wall to search his satchel, then **sits silently by the shack window** as Pages, rattled, whispers to Giles what he nearly said; switch back and pass it on | `F_DUAL` + P2.64 | `J.pages_lie` (compass catches him lying about Tank Room B) + a second copy of his questionnaire with Specimen 23's tag number; alternative route to `J.papers_memo` content if P2.66 was missed | H1 *"He talks, the needle turns, and the shack has no lock a ghost respects."* | Pages: *"I have nothing to hide." (needle spins like a weathervane)* |
| P2.71 | R2.02 → R2.09 | **[CANON decision]** Who rows to the lighthouse: **the Watcher** takes the Boathouse rowboat with the key (Hawthorne needs a person to hand it to; ghosts and oars don't mix), while the Revenant drifts ahead through the fog | `F_DUAL` + P2.18; tie off with `I.knot_book` | Watcher at Lighthouse Beach → P2.26 | H1 *"The light's keeper wants a handshake. Mine go through people."* | Watcher rowing: *"I watch tides. I don't row them."* |
| P2.72 | R2.03 / pier → R2.08 | **[CANON v18]** Close the whale's mouth: the whale arrives by the pier, pops its head up and opens wide; Rummage frets it will stay open for years (*"We just got that thing closed, and before that it was 11 years wide open!"*). Through a dialogue chain he admits the only way to close it is the right food: the whale is a picky, lazy eater, and oddly it craves the **MEAT Clown Squid-Like Ocean Loaf** [PROPOSAL product]. Feed it; the mouth closes and the whale floats away. GREY MERCY was renamed from **COO-EE-OH** [CANON: the Oz-named ship is Rummage's; name PROPOSAL]. | P2.22, P2.23 and P2.27 done (nothing lost). **Gating chain (Rummage):** "Why the diving suit?" (water pours in) → "Can't you close it?" ("once it's fully open it stays open") → "What does it eat?" [needs `J.whale_headlines` from the Times or 2 `W_WHALE_BREACH` sightings] → he admits the Loaf (1x, reluctant: *"Don't laugh. It's the MEAT Clown's loaf. Squid-like. She won't touch actual squid."*). Then `W_MARKET_DAY` → MEAT Clown sells it for **3 Groten** (daily sources; no dead end) | As the jaws close, through the gap: *"My ship's renamed the GREY MERCY. She runs to the PSY-CORP Sea Lab every new moon. Find her, find what they're hiding."* → `J.rummage_final` (Ending 5; Act 3 seed). The whale drifts out to nap, then follows the ship; returns for the later update (PL.02) [PROPOSAL] | H1 *"Rummage wants the whale's mouth shut before his office becomes an aquarium. It's a fussy eater."* H2 *"Something squid-like, but not squid."* | MEAT Clown: *"Squid-like! Loaf-like! Legally food-like!"* |
| P2.73 | R2.03 | **[CANON mechanic; puzzle PROPOSAL]** Silent at the stalls: the Watcher wants to know what the Atlanteans really want but won't go near them (he's hiding Selkie). The Revenant sits silently beside the booth where they regroup and overhears them | `W_ATLANTEANS` (P2.39); Anchor (sit) by the Curio City Curio Shop booth while they talk; works without `F_DUAL` (report back by talking to the Watcher) | `J.atlantean_whisper`: *"If the bride stays ashore past the next black tide, the promise breaks."* (half a reason; the full why stays open) → Ending 2 | H1 *"They'd never speak in front of him. In front of me, they don't know they're speaking in front of anyone."* | Atlantean: *"Did you feel a draught?" "We live underwater. Everything's a draught."* |
| P2.74 | R1.02 picnic table | **[CANON mechanic; puzzle PROPOSAL]** Lunch with PSY-CORP: Giles and Professor Pages share a sandwich and secrets at the picnic table; the Revenant sits on the bench end, unseen | P2.64 + `W_SCI_2`; Anchor (sit) at the picnic table at noon | `J.tank_b_overheard`: *"Subject B tapped the glass in rhythm again. Counting, Pages. It's counting."* (feeds Ending 4; no rescue) | H1 *"Men who whisper over sandwiches always say the important thing with their mouth full."* | Giles, mid-chew: *"Better living."* |
| P2.75 | R2.06 ↔ R2.08 | **[CANON characters; puzzle PROPOSAL, gentle]** The one that got away: carry a keepsake between Rummage and Brandy. Rummage talks about Brandy ("a fine girl… what a good wife she'd be, but I am married to the sea"); Brandy still keeps his **ship's token**. The token reads **COO-EE-OH** [PROPOSAL, see P2.76]. | Rummage's topic "The one that got away" (after P2.21) + Brandy's topic "That token"; she asks the Revenant to send it back by raven (`F_RAVENS`) or carry it (before the whale leaves, P2.72) | Rummage holds it a long time, then sends it back with a note: *"Keep it. Somebody ashore should."* No romance resolved. Reward: the token is carved with the ship's **old name** → `J.rummage_reply` (alternate route to P2.60) + `J.brandy_token` | H1 *"A man married to the sea, and a woman who kept his token. I'm only the postman."* | Huginn: *"Why don't they just talk?"* Muninn: *"They are."* |
| P2.76 | R2.06 | **[CANON ship; name PROPOSAL]** "She's a proud one": in the Tavern, **Mortimer Gorm**, the GREY MERCY's diver (an unknowing crewman, not the thief), talks fondly about "Coo-ee-oh" as if she were a sweetheart, until the reveal that she's his ship | After P2.21 (Rummage met); sit by him at the bar or buy him a grog (1 Groten via Brandy); chain in `DIALOGUE_LORE.md` §1.17 | `J.cooeeoh`: the ship's **old name was COO-EE-OH**; the crew still call her that because renaming a ship is bad luck; she's moored off the **NW cliff beyond the end of Pier 3** and runs to the PSY-CORP Sea Lab every new moon; the gangway guard *"would sell his mother for a sweet"*. → Tips off Rummage's quest (P2.60/P2.75/P2.72) and the later pirate-ship visit (RL.01, the Jelly Joy guard in PL.01) | H1 *"A diver in love with someone called Coo-ee-oh. Rummage carved a name on a token once."* | Mortimer, helmet on the bar: *"She hums when the tide turns. Like a hymn."* |
| P2.77 | R2.03 Market pier deck (open stretch beside the empty booths, far end away from the Pier Library, above it) [Watcher-placed; table decision v22: no canon puts a crab-leg scientist's table here (the scientists' picnic table is on Pier 3 end, R1.02), so Pages uses **his own folding table** on this spot; reusing the scientists' table on a non-picnic Day stays a CEC alternative] | **[CANON product; scene PROPOSAL]** Free samples: **Professor Pages** hands out free jars of **Liquid Lief** from a crate stamped LIQUID LIEF; a **Hooded Echo** stands by, silent, supervising | `W_SCI_2` (after the crate, P2.16) + `telescope_saw_pages_stand` (v25: stand absent until seen through the coin telescope); Mouth on Pages (dialogue `pages_lief_table`, DIALOGUE_LORE §1.18) | `I.liquid_lief` (optional minor restorative: one sip calms a rattled NPC once, e.g. Pages after P2.65, or steadies the Revenant in frog rain; **never required**; flags `lief_taken`, `lief_drunk` / `lief_kept`, `lief_refused`) + `J.liquid_lief` (*"PSY-CORP's tonic, brewed from the glowing jars"*). Pocketing an extra jar makes the Echo step closer (Gag; no penalty). Optional **CS.19** (skippable) | H1 *"Free tonic for tired nerves, from a man who never turns his back on his crate."* | Pages: *"One per customer! Two per ghost, if ghosts drank."* (he can't see the Revenant) |
| P2.78 | R2.03 (same spot) | **[CANON idea; PROPOSAL]** The Echo who keeps count: linger near the Hooded Echo without aggression (Anchor beside the crate); each visit it mutters 1–2 coded fragments. Different characters and visits catch different ones (fragment table below) | P2.77 active; Anchor near the Echo ≥ 1 milestone without Hand/Mouth on it; repeat on later visits (Revenant, Watcher after P2.68, Magdalene after P2.53) | Persistent flags `echo_frag_*`; any **2** fragments → `observe_pier_long_enough`. Fragments are journal entries (`J.echo_fragments` page); the knot dictionary (`I.knot_book`) decodes the knot fragment; the lie compass stays still on every fragment (they're true) | H1 *"It says almost nothing. What it does say, it says to the crate."* | Hand on the Echo: it turns its hood, once. Nothing else. |
| P2.79 | R2.12 → beyond the second torch | **[PROPOSAL; Selkie thread]** The Echoes' hideout path: decode the fragments against the cave and Selkie's story to find the Echoes' cache past the cave's second torch, where PSY-CORP's Liquid Lief crates are hidden | **REQ:** `observe_pier_long_enough` + (`P2.38` cave found **or** `F_SELKIE_KNOWN` **or** `telescope_saw_selkie_cave`) → **UNLOCK:** `hooded_echo_hideout_path` | `J.echo_payroll`: a damp Groten ledger, *"PSY-CORP: Echoes paid to bury, unbury, hide, carry"*, with dig nights matching P2.12; the cache sits one wall from Selkie's chamber, so the Watcher moves her blankets (Ending 2 line: *"They were digging next door."*); I.liquid_lief crate stash (optional) | H1 *"Three turns, the tide book, the second echo, the one with the seals. It's a route, not a riddle."* | Revenant at the cache: *"Buried, unburied, buried again. Busy for a cult."* |
| P2.80 | R1.01 → R1.03 | **[CANON idea; PROPOSAL]** Recess book haul: student crabs gather washed-up books near the Bureau; Rowena dries and lends them | P2.68 (Watcher playable) | `library_borrowing` (3 books, one at a time) | H1 *"The crabs carry books like they carry crumbs: proudly, and sideways."* | Crab: *"Book! Wet book!"* |
| P2.81 | R1.03 | **[PROPOSAL]** Borrow, read, return (B1 → B3 any order) | `library_borrowing`; previous book returned **or** `late_chain_complete` | `I.book_B1/B2/B3`; borrow_next_book | H1 *"She lends one at a time."* | *"Your card shows a book already out, dear."* |
| P2.82 | R1.01 Bureau + R1.03 | **[PROPOSAL]** The late chain: fine (1 Groten/Day, cap 5) → `I.late_notice` → Library stamp → Bureau 2 Groten processing fee + stamp | overdue book | `late_chain_complete`; extra margin note legible if ≥ 3 Days late | H1 *"Two stamps, and the paper lets you go."* | Bureau-Crab: *"Fee is fee."* |
| P2.83 | anywhere (Eye on a book) | **[PROPOSAL]** Margin readings (see book table) | examine_book_N + context | `clue_fragment_1..3` (journal `J.margins`) | H1 *"Someone read this before you, and argued with it."* | *"Damp. Words run like the tide."* |
| P2.84 | journal | **[OPTIONAL]** Cross-reference all three borrower lists | all 3 `clue_fragment_*` | `cross_reference`: enriches Endings; may substitute for `later_cave_or_selkie_context` (P2.79 shortcut) | H1 *"Same initial, three books."* | — |
| P2.85 | R1.01, R1.02, R2.03 | **[CANON idea; PROPOSAL]** MISSING signs for **Juniper**, the missing crab wife [CANON name; P2.01–P2.04] | P2.01 (widower heard) + P2.80 | readable posters (*"MISSING: JUNIPER. Crab. Wife. Went for a walk on the pier. Please bring her home."*); supports Thread A (P2.02–P2.04), her fate stays a cliffhanger | — | — |
| P2.86 | R1.01 beach bench | **[PROPOSAL]** Sighting 1: the Watcher reads on the beach bench (**CS.18**) | first sighting (Act 1/2, any Day) | `know_pier_library`, `book_recognized` | H1 *"A library stamp. Under Pier 3, it says."* | Revenant: *"Reading. In this weather."* |
| P2.87 | R1.02 Pier 3 end bench | **[PROPOSAL]** Sighting 2: a Bureau-Crab fines the Watcher a Groten a day and hands him a late notice | P2.86 | `know_late_fee_and_groten` (teaches P2.82 before it's needed) | H1 *"One Groten a day. Two stamps. Even for him."* | — |
| P2.88 | R2.03 Pages' table, off-hours | **[PROPOSAL]** Sighting 3: the crab taps his shoe with a claw, fines him again, points to where Groten can be earned | P2.87 + P2.77 seen | `reinforced_late_loop`, `groten_locations` (journal `J.groten_map`: Market Day, Tavern, Arcade, shore) | H1 *"His note lists where money washes up."* | — |
| P2.89 | R1.03 returns slot | **[CANON fact; PROPOSAL]** The missing brother pamphlet | Hand on the returns slot after P2.80 → `find_missing_brother_pamphlet`; + ≥1 `J.octo_note` or Sea Lab seen | `librarian_brother_thread` (feeds P2.47; Tank Room B noted) | H1 *"Someone has been looking for him a long time."* | Rowena (if shown early): *"Put that back, dear. Gently."* |
| P2.90 | R1.02 (Watcher's binoculars, P1.02) | **[CANON v26; relocated v25b]** Someone watching back: as the **Revenant**, look through the Watcher's binoculars at the cliff **Lookout**: Vane at the coin telescope, pointed straight back. First time anyone up there is noticed | F_LENSES + Act 2, before P2.68 | `vane_seen_watching`; `J.vane_roof` → renamed in text to *the Lookout sighting* (*"He wasn't surprised to be seen."*) | H1 *"Ask the Watcher for the cliff."* | Watcher (NPC): *"Brackett. Don't wave."* |
| P2.91 | — | **[SUPERSEDED v25b]** Warehouse stairs retired; the way up is the built Lookout route (Plume's wrong number + Alistair's key → chain → cliff stairs, P2.35) | — | `lookout_unlocked` (built) | — | — |
| P2.92 | — | **[SUPERSEDED v25b]** Ezra Quill repair / Form 12 routes retired with the warehouse stairs. Ezra stays as a Market-side chandler NPC (robe lines, §1.23); Form 12 unused | — | — | — | — |
| P2.93 | R2.10 Lookout | **[PROPOSAL]** Vane's opening exchange at the coin telescope (DIALOGUE_LORE §1.21); he can't see the Revenant but hears him close by | `lookout_unlocked` + `vane_seen_watching` | `vane_dialogue_chain`, `met_vane_lookout` | — | — |
| P2.94 | R2.10 Lookout coin telescope | **[CANON v26]** Vane's coin telescope (first look per view free, then 1 Groten): closer airship, lighthouse, Sea Lab rig; looking down, Selkie's cave behind the bushes with the path | P2.93 | `telescope_saw_selkie_cave` → next time on the ground P2.37/P2.38 open directly; counts as `later_cave_or_selkie_context` | H1 *"The beach shows bushes. The roof shows what's behind them."* | Telescope at the sky: *"Clouds. Watching. Same as him."* |
| P2.95 | — | **[SUPERSEDED v24 → P2.98]** | — | — | — | — |
| P2.96 | — | **[SUPERSEDED v24 → P2.99]** | — | — | — | — |
| P2.97 | R2.12a Selkie's room | **[CANON idea v24; PROPOSAL]** Selkie's living room: a small chamber set up like an Atlantean parlour, driftwood settee and table. Props that seed later clues: **shell lamp** (lit only when she's home), **barnacled chart** (a pencil ring "past the second echo", EF3), **tide clock stopped at 23** (batch 23 / Specimen 23 / EF4), **III** scratched by the door (cave tally, EF1), and through the back wall a muffled scrape and a jar shard stencilled **LIEF** (the hideout next door) | `telescope_saw_selkie_cave` + P2.38 (Revenant). Canon reconcile: this **is** P2.38's inner chamber; by day it's empty (lamp dark, props readable), at night after P2.40 Selkie is home and talks | `selkie_room_seen`; `J.selkie_room` (5 prop notes); short Selkie exchange (DIALOGUE_LORE §1.22) | H1 *"She has made a home of a hole. Everything in it is pointing somewhere."* | Hand on the tide clock: *"Stopped. Or waiting."* |
| P2.98 | R2.12a | **[PROPOSAL]** The Watcher visits (replaces P2.95): Selkie asks him to find out what scrapes behind her wall at night | F_DUAL + `selkie_room_seen` | `selkie_wall_worry` | H1 *"The noise comes from the dark side of the cave."* | — |
| P2.99 | R2.12 → dark entrance | **[PROPOSAL]** The Echoes' dark hideout entrance (replaces P2.96): a robe-curtained gap past the second torch; **Watcher only** (the Revenant feels "a cold that isn't mine" and turns back) | F_DUAL + `hooded_echo_hideout_path` + `selkie_wall_worry`; play as the Watcher | `I.echo_robe` (a druid's hooded wrap, warm as a blanket) on a peg; Lief crates; `J.echo_payroll` (P2.79) | H1 *"The Echoes keep spare robes. Cults need laundry."* | Watcher: *"Smells of tallow and lies."* |
| P2.100 | anywhere in town (day or night) | **[PROPOSAL]** The robe disguise: the Watcher wears `I.echo_robe` (Use on self; take off any time). Townsfolk treat him as a Hooded Echo; alt dialogue chains (DIALOGUE_LORE §1.23). Puzzle: at Pages' table he's handed the week's order without a word | `I.echo_robe` worn (`robe_worn`) | `J.psycorp_orders` (overheard: Lief carries, dig nights, "the tree that doesn't grow"); `psycorp_orders_heard` | H1 *"Dress as a cultist and the town tells you its errands."* | Revenant: *"Suits you. Horribly."* |
| P2.101 | R2.01 Pier 1 dial-out booth | **[PROPOSAL]** The number in the pocket: `I.robe_slip` (a folded paper in the robe pocket: **2-3-0-3**). Dial it at the Pier 1 booth: a coded PSY-CORP line | `I.echo_robe` (Eye the pocket) | `robe_number_known`; `J.psycorp_line`: *"Harbour Calm desk. Carry by Thursday. The tree keeps the rest. Same figures."* | H1 *"A number in a cult's pocket wants a telephone."* | Wrong number: the gritty pirate hint line picks up instead |
| P2.102 | R1.01 beach booth, under the dead tree | **[PROPOSAL]** The tree that doesn't grow: sweep the dead tree's roots with Rummage's metal detector (P2.27, Watcher) → a buried iron safe; same figures **2-3-0-3** open it | `robe_number_known` + `psycorp_orders_heard` (either clue points to the tree) + `I.metal_detector` | `safe_opened`; inside: 3 Groten, a Lief stencil, a PSY-CORP order *"Relocation of Subject B: Tank Room B, date pending"* (`J.safe_order`; Oliver's rescue stays a cliffhanger) | H1 *"A dead tree beside a telephone. Someone liked the landmark."* | Detector at the trunk: *"Ping. Of course."* |
| P2.103 | R2.10 foot of the cliff stairs, beside the thicket | **[CANON v25; PROPOSAL]** Vane's red stilt shack: Vane the stargazer lives below his Lookout; ladder up, a door painted with planets | `met_vane_lookout` (first talk with Vane at the Lookout, P2.42 or the built lookout chain) | `vane_shack` (enterable); Vane's astrology talk (DIALOGUE_LORE §1.24); the long-lost book on his table | H1 *"The keeper sleeps below what he watches."* | Hand on the stilts: *"Red paint over red rust."* |
| P2.104 | R2.10a shack | **[PROPOSAL]** The overdue almanack: trade Vane **information or an item** for Rowena's book. Either works: tell him the **lighthouse lamp number** (`I.lamp_number`, P2.10: *"Hawthorne's light is the one star I can't read"*) **or** give him a **Liquid Lief jar** (*"For the night damp"*) **or** the hour Selkie's tide clock stopped (`J.selkie_room`, 23) | `vane_shack` + any one of the three | `I.almanack`; `J.almanack`; **Watcher visits** (v25b): `vane_echo_lore` (Echo lore: once lamp-men; robes from a dead order's chest; PSY-CORP pays in Groten and quiet; Thursday/Sunday; spares where the second echo answers; *"Two, three, nought, three"*), hints P2.99 and P2.101 | H1 *"A stargazer trades for anything that shines or counts."* | Vane: *"Mine by possession, hers by stamp."* |
| P2.105 | R1.03 Pier Library → R1.04 Bureau | **[PROPOSAL]** Return it to Rowena: due 1891. The late chain caps at 5 Groten + 2 Bureau = **7 Groten max** (never unpayable); Bureau-Crab: *"Late since 1891. Cap applies. Five."* Two stamps close it | `I.almanack` + late chain (P2.82) | `almanack_returned`; Rowena's thanks + `J.rowena_almanack` + **`I.oliver_token`** (P2.106 option A) (her brother Oliver once read it to her; Selkie's constellation) | H1 *"Four years late costs the same as five days. The Bureau is merciful by accident."* | Rowena: *"Four years, and a hurricane in between. I'd started to take it personally."* |
| P2.107 | R1.01 tide line | **[PROPOSAL v26]** A typewriter washes up: after `almanack_returned` and the hand-off (F_DUAL), next `T_DAWN` a salt-crusted typewriter lies at the tide line (a *Caligraph No. 2*, plate *"Property of PSY-CORP, Sea Lab Typing Pool"*). Too big for the Revenant (no pickup); he can only **knock it upright** so the keys clack and the Watcher looks over. **The Watcher** carries it (slow walk, no running; set down/pick up anywhere, never lost; drops reset to the shack ladder foot) | `almanack_returned` + F_DUAL + `T_DAWN` | `typewriter_found`, `I.typewriter` (Watcher-only, big item), `J.typewriter` | H1 *"Something heavy came in with the tide."* H2 *"The Revenant can't lift it. The Watcher can."* | Watcher: *"Heavy as a sermon. Who drowns a typewriter?"* |
| P2.108 | R2.10a shack | **[PROPOSAL v26]** Up the ladder: Vane hauls it in on his rope pulley (no ladder-carry puzzle; Hand on the pulley). He cleans the keys by the stars; the ribbon still holds PSY-CORP ink | `I.typewriter` + `vane_shack` | `typewriter_at_shack` (I.typewriter leaves inventory) | H1 *"Vane's shack has a pulley."* | Vane: *"Mercury's machine. He talks too fast and lies in neat rows."* |
| P2.109 | R2.10a shack | **[PROPOSAL v26; CHOSEN purpose]** **The forged transfer letter:** Vane types a PSY-CORP inter-office order on the typing-pool paper, copying the style of Pages' memo (`J.pages_memo`/`I.pages_memo`, P2.66) and citing **specimen No. 8** from Oliver's token (`I.oliver_token`): *"Specimen No. 8 to be presented to the Bureau of Sand for weighing and inspection. By order."* Give him **either** source and he fills the rest from guesswork (least resistance: token **or** memo; both = a cleaner forgery, flavour only). Signed with the Bureau's own rubber stamp? No: Vane signs "by order of the Third House" (an astrologer's joke the Lab never reads) | `typewriter_at_shack` + (`I.oliver_token` **or** `J.pages_memo`) | `I.forged_transfer`, `forged_letter_typed`, `J.forged_transfer` | H1 *"Vane can type in anyone's voice."* H2 *"Show him Oliver's token, or the memo."* | Vane: *"There. Saturn signs for nobody, so I signed for him."* |
| P2.110 | R2.10a → Part two | **[PROPOSAL v26]** Posting it: the Watcher drops it in the Bureau's outgoing basket (R1.04, Bureau-Crab stamps without reading: *"Stamped. Not read. Never read."*) → in Part two the Sea Lab expects a Bureau inspector and **opens Tank Room B's door** for the Watcher; the token then IDs Oliver (P2.106A). Doesn't resolve the rescue | `I.forged_transfer` + Bureau basket | `forged_letter_posted` → `sea_lab_expects_inspector` (Part two), `J.letter_posted` | H1 *"Letters go out through the Bureau."* | Bureau-Crab: *"Outgoing. Stamped. Not read."* |

**Wren & Vane endings (v32b, CEC):** P2.187a and P2.187b are equally valid; neither is canonical. The Act 3 recap reflects the player's choice.

**Journal (v33 additions):** `J.ingrid_flowers`, `J.moon_digits`, `J.moon_pirate`, `J.moon_rumour`, `J.moon_view`, `J.nimbus_ledger`, `J.nimbus_vision_1..3`, `J.nimbus_wants`, `J.ravenhill_clipping`, `J.silversliver_forecast`, `J.valiant_silver`, `J.valiant_silver_1`, `J.watcher_book`.

**Journal (v32b additions):** `J.wren_starman`, `J.vane_small_voice`, `J.silversliver_forecast`.

**Journal (v32 additions):** `J.watcher_margins_n`, `J.marginalia_1..30`, `J.corbie_rumour_n`.

**Corvid naming (v32, NEW or unnamed things only):** Mr. Corbie (night sweeper); shop/bank signs: **Jackdaw & Daughters, Apothecary** (Market side street), **The Rookery Savings & Trust** (Plaza), **Carrion Row** (the unnamed lane off the Plaza), Mrs. Crumb's ledger titled ***The Magpie Book***; Tavern chorus regulars *Old Kaye* and *the Daw sisters*. No existing name changes.

**Journal (v31b additions):** `J.band_instruments`, `J.fennimore_tonic`, `J.lottie_chantbook`, `J.eighth_passenger`, `J.hezekiah_beat`, `J.wren_rhyme_1..2`, `J.passengers_channel`.

**Journal (v31 additions):** `J.troupe_tune_n`, `J.coach_story`, `J.sirena_verse`, `J.wick_tale`.

**Journal (v30 additions):** `J.radio_log`, `J.ship_contact_1..3`, `J.lief_drift`, `J.rig_line`, `J.silversliver_air`, `J.billboard`.

**Journal (v29b additions):** `J.surfers`, `J.sir_reginald`.

**Journal (v29 additions):** `J.woods_story_1..4`, `J.woods_figures`, `J.woods_keeper`.

**Journal (v28d additions):** `J.tobias_story`.

**Journal (v28c additions):** `J.vortex_lore`, `J.echo_novice`, `J.battle_lie`, `J.echo_ledger`, `J.painting_1..5`.

**Journal (v28b additions):** `J.dig_pattern`, `J.anchored_ships`, `J.guide_slip`, `J.humanfish`, `J.eel_secret_1..3`.

**Journal (v28 additions):** `J.hawthorne_bottle_n`, `J.keeper_hm`, `J.selkie_archive`, `J.hurricane_log` (*"Lamp out at the third bell. I did not put it out."*), `J.fishermen_dory`, `J.hawthorne_reply`.

**Journal (v27 additions):** `J.lobster_rhyme`, `J.echo_tallow`, `J.ferry_times`, `J.tolley_young`, `J.dark_before_wind` (*"The lighthouse went dark before the wind came."*), `J.first_keeper_log`, `J.groom_name`, `J.lief_route`, `J.echo_face`, `J.micro_n`, `J.crab_ledger`.

**Journal (v26b additions):** `J.letter_c`, `J.oliver_reply` (*"Still borrowed. Tank Room B."*), `J.letter_b`, `J.wrong_beach`, `J.great_glass`, `J.far_views`, `J.ballad_n`, `J.headline_n` (each headline read is logged).

**Journal (v26):** `J.typewriter` (P2.107): *"Came in on the tide, keys first. PSY-CORP's plate. Too heavy for a ghost."* · `J.forged_transfer` (P2.109): *"Vane wrote the Lab a letter in its own voice. Specimen No. 8, to be weighed. Oliver."* · `J.letter_posted` (P2.110): *"Stamped, not read. Now we wait for the Lab to open a door."*

| P2.111 | R1.03 Library → R2.10a shack | **[PROPOSAL v26b] Letter C: "Overdue: one borrower, No. 8."** Rowena, holding the token she just gave away, asks the Watcher whether *"that astrologer's machine"* could write to the Lab *"as the Library, dear, which is a thing they cannot fine."* At the shack Vane types her dictation (typewriter stays at the shack, reusable). Post via the Bureau basket (as P2.110) | `typewriter_at_shack` + `almanack_returned` + `I.oliver_token` shown to Rowena | `letter_c_typed`, `letter_c_posted`, `J.letter_c` | H1 *"Rowena has a letter in her, if someone has the keys."* | Rowena: *"Overdue is not the same as lost. Write that."* |
| P2.112 | R1.01 tide line | **[PROPOSAL v26b]** The reply in Oliver's ink: the next `W_BOTTLE_n` after `letter_c_posted` carries a Library return card, blank but for octo-ink: *"Still borrowed. Tank Room B. Glass door sticks at the shift bell. Tell R. I kept the card."* Folds the old option B hidden line into this reply; Rowena reads it with her ink (no extra item) | `letter_c_posted` + next `W_BOTTLE_n` | `J.oliver_reply`, `oliver_reply_read` → strengthens P2.110 in Part two (`sea_lab_route_known`) | H1 *"Bottles answer letters, if the sender has arms enough."* | Rowena: *"He always did write back. Eventually."* |
| P2.113 | R2.10a shack → R2.01 Pier 1 booth | **[PROPOSAL v26b] Letter B: the coded reply.** With the Echoes' code from Vane (`vane_echo_lore`: Thursday/Sunday, *"two, three, nought, three"*), Vane types a telegram-style message in their own figures: *"SUNDAY MOVED. DIG AT LIGHTHOUSE BEACH. BRING ALL ROBES. 2303."* The Watcher reads it into the Pier 1 dial-out booth at night (the 2-3-0-3 line, P2.101) | `typewriter_at_shack` + `vane_echo_lore` + (`J.psycorp_orders` **or** P2.101 heard) | `letter_b_sent`, `J.letter_b` | H1 *"A cult that takes orders by telephone will take wrong ones."* | Vane: *"Mercury retrograde, by appointment."* |
| P2.114 | R2.12 hideout / R2.09 | **[PROPOSAL v26b]** The wrong beach: the next `T_DEEP_NIGHT_n` the Hooded Echoes troop to Lighthouse Beach with shovels and every robe. Their hideout (P2.99) stands **empty** for that night: an alternate way in without the robe disguise, and a free search (Lief crates, `J.echo_payroll`, the spare robe gone with them, so `I.echo_robe` stays a P2.99 route). Hawthorne, woken: *"Thirty monks digging my worms."* Never soft-locks: the robe route still works | `letter_b_sent` + `T_DEEP_NIGHT_n` | `echo_hideout_empty` (one night; repeatable by resending), `J.wrong_beach`; headline H11 | H1 *"Somewhere else tonight, they are very busy."* | Watcher: *"Quiet as a vestry on Monday."* |
| P2.115 | R2.04 Old Quay, outside the Grey Harbour Times | **[PROPOSAL v26b]** The Anonymous Tips box: a brass slot by the Times door (*"TIPS. NO NAMES. NO FROGS."*). The Watcher types a tip at the shack (pick 1 of the unlocked tip topics; each is a flag you already have) and posts it. **Rule:** a tip prints next `T_DAY_n` only if its flag is true and no other tip printed that Day (one per Day, the rest wait in the box; never lost) | `typewriter_at_shack` | `tip_n_posted` → headline next Day (see DIALOGUE_LORE §1A headline table) | H1 *"The Times prints what it's told. Mostly."* | Editor (through the slot): *"Spelling counts. Truth's extra."* |
| P2.116 | town | **[PROPOSAL v26b]** Tips that change the town: **(a)** cryptid sighting tip → +2 tourists next wave and a Corvus line; **(b)** "PSY-CORP dumping" tip (needs `I.psycorp_photo`) → scientists double-search (`W_SCI_n`+1) but Pages leaves his satchel at the Tavern (P2.70 hint); **(c)** "Free supper at the Tavern" tip → Brandy furious, Tavern full, the Revenant can sit anywhere unseen; **(d)** "Lookout reopens" (after P2.35) → tourists climb to the Lookout and pay Vane's coin telescope (+Groten trickle via Vane) | `tip_n_posted` + its flag | `tip_effect_n`, NPC chatter swap | H1 *"Read the paper. You wrote it."* | Tourist: *"Says here there's a sea serpent. Which way's the sea?"* |
| P2.117 | R2.09 lighthouse top | **[PROPOSAL v26b]** The great glass: after the tour (P2.26), Hawthorne mentions *"the old keeper's long glass, rusted to its pin."* Oil it with Hawthorne's lamp oil (**Hand** on the oil can tips it over the pivot; no carrying) and nudge Hawthorne to swing it (Mouth: *"Try east."*). Stronger than the binoculars and the Lookout scope: sees past the fog bank | P2.26 + revisit | `lighthouse_scope_free`, `J.great_glass` | H1 *"Old keepers watched farther."* H2 *"Spill the oil where it squeaks."* | Hawthorne: *"Huh. It moves. Grandfather swore it never did."* |
| P2.118 | R2.09 lighthouse top (view) | **[PROPOSAL v26b]** Far views (each one-time, journal-logged): **(1)** the PSY-CORP rig deck (triggers CS.20 once `W_SCI_3`); **(2)** the tall rocky cliff right of the Sea Lab, walruses climbing and diving (`walrus_cliff_seen`, wave 4); **(3)** a Silversliver hanging low in the fog (`silversliver_close`); **(4)** a tentacle tip **waving** from a Sea Lab window (`oliver_wave_seen`, after P2.47) | `lighthouse_scope_free` | flags as listed; `J.far_views` | H1 *"Look where the fog's thinnest."* | Revenant: *"That window waved back."* |
| P2.119 | R2.09 → R1.01 | **[PROPOSAL v26b]** After the ape escape: the 10 scientists bob in a ring of Grey Shark fins. Next dawn they wash up one by one, soaked and alive, in lifebelts thrown from the fishing boats (the Watcher tips the fishermen off, or a tourist does if wave 2 has arrived). Grey Sharks only circle and sulk (their mating season; they're "busy") | `cs20_ape_escape` | `scientists_returned` (W_SCI_n pauses 1 Day), `W_GREY_SHARK_SEASON`; headlines H2, H3 | H1 *"Someone should tell the boats."* | Fisherman: *"Ten in the net and not one fish."* |
| P2.120 | R1.01 beach / R2.06 | **[PROPOSAL v26b]** The minstrels' clue songs (wave 5): a travelling minstrel pair sings ballads of things *about to* happen (next `W_` event in the queue). Listen (Anchor beside them) to log `J.ballad_n`; each ballad names a time and place, so a rare event (Silversliver, tentacle, walrus dive, the whale breach) can be caught and photographed by a tourist for Rummage's or Corvus' trades | `W_TOURIST_WAVE_5` | `J.ballad_n`, `ballad_event_n_caught` | H1 *"The songs are early. The events catch up."* | Minstrel: *"I only sing what the gulls tell me, sir."* |
| P2.121 | any tourist spot | **[PROPOSAL v26b]** Tourist questions: each wave's tourists ask the Watcher one question about a past event; answering truthfully (journal entry) earns a **Polaroid** of that event (spare evidence for P2.22/P2.23/P2.57, and the ghost-photo route P2.44 stays). Lies (lie compass) send them somewhere funny and print a silly headline next Day | a `W_TOURIST_WAVE_n` + any journal fact | `I.polaroid_n`, tourist chatter | H1 *"Tourists trade pictures for stories."* | Tourist: *"Is the ghost included in the tour price?"* |

| P2.122 | Finkman's pier spot (`W_FINKMAN_n`, any pier Day) | **[PROPOSAL v27]** **Finkman's Tuning Forks of Tempus Reversus** (his wares work, unpredictably): clacked together they throw a shimmering **vibration beam** along the boards; whatever walks into it grows younger very fast, and staying too long risks going all the way back to babyhood. Signature pitch → **CS.21**: Mrs Euphemia Tolley, 90 (the canon "What Year Is It?" woman who wanders the pier asking), toddles into the beam and comes out in her twenties. The crowd screams, then buys. Young again, she still asks what year it is, but now she **remembers** | `W_FINKMAN_n` (pier Day) + watch the pitch (Anchor in the crowd) | `cs21_forks_seen`, `F_FORKS` (the beam can be called for on any later pier Day); `J.tolley_young`; Tolley remembers the hurricane night: *"The lighthouse went dark before the wind came."* → `J.dark_before_wind` (Act 3 spine; H17) | H1 *"Finkman's newest racket makes people younger. Possibly too young."* | Finkman: *"Step right up, step right in, step right out again, madam, OUT!"* |
| P2.123 | Finkman's beam | **[PROPOSAL v27]** **The beam as a tool (timing):** the Watcher carries an old thing into the beam and must step out on the right beat (a 3-stage shimmer: *mellow → bright → white*; out on *bright*). Too long and it overshoots (rope back to a hank of flax, a lock to a lump of ore, a plant to a seed); it **reverts at the next Anchor**, so just try again (no soft-lock). The Revenant can't carry, but can **nudge** an NPC into the beam (Mouth) or **knock** something into it (Hand). Uses: **(a)** Hawthorne's grandfather's water-blurred **keeper's log** → crisp ink, the first keeper's name and the night of '93 (`J.first_keeper_log`, Act 3); **(b)** Selkie's **wilted wedding bouquet** → fresh; she smells it and names the groom's family (`J.groom_name`, P2.40 thread); **(c)** Rummage's **frayed old rope** → new rope, a unique-item trade for P2.22 (alt) | `F_FORKS` + the object (`I.keeper_log` from Hawthorne after P2.26; `I.wilted_bouquet` from Selkie after P2.98; `I.old_rope` at Pier 5) | `J.first_keeper_log`, `J.groom_name`, `I.new_rope`; `forks_used_n` | H1 *"Out on the bright note."* H2 *"Too young? Wait for the tide; it wears off."* | Watcher: *"Brand new. It smells of the year it was made."* |
| P2.124 | Finkman's pier spot | **[PROPOSAL v27]** **PSY-CORP wants the forks:** Professor Pages haggles, then steps into the beam to "test the product" and won't step out (he's measuring). The Revenant nudges him out (Mouth: *"You've dropped your pencil."*) or knocks Finkman's sign into his path (Hand). Too slow: he shrinks to a bawling infant in a professor's coat until the next Anchor (comic; the satchel stays on the boards: free search, P2.70 alt) | `F_FORKS` + P2.64 (Pages in town) | `pages_beam_saved` (he owes the Watcher a favour: one honest questionnaire answer, P2.64) **or** `pages_babied` (satchel search; H21) | H1 *"Pages never knows when to stop measuring."* | Pages (infant): *"Wah. Write that down. WAH."* |
| P2.125 | Pier 2 / R2.13 or anywhere a Lief carrier stands | **[PROPOSAL v27]** **Laughter against Lief (Bottles of Laughter, canon goods):** a Lief-calmed dockworker on Pier 2 stares at the sea and won't say where the crates go. The Revenant **knocks the cork** out of an `I.bottle_of_laughter` set near him (no carrying: the Watcher sets it down, or Finkman is nudged to "give the gentleman a free sample"). Laughter beats Lief's calm: he snaps out, laughing, and blurts the crates' route (`J.lief_route`). **Alt target:** uncork beside a Hooded Echo: he loses his composure, the hood slips and shows a familiar townsman (Ezra Quill, §1.23), who begs you keep quiet (`J.echo_face`). Bottles re-buyable (Jelly Joy) | `I.bottle_of_laughter` (repeatable; P2.34 / P2.43) + a Lief-calmed NPC (after P2.77) **or** a Hooded Echo at night | `J.lief_route`, `lief_broken_n` **or** `J.echo_face`; headline H22 | H1 *"Lief makes them calm. What makes them not?"* | Dockworker: *"Ha! HA! Down the ladder, Pier 2, after dark, ha!"* |
| P2.126 | Finkman's cart (P2.43) / R1.03 Library | **[PROPOSAL v27]** **Micro tier 1: reading glasses.** The *Patented Spectral Revealing Spectacles* from P2.43 don't see ghosts; they are excellent **reading glasses**. Finkman gives the Watcher a pair after the pitch (*"They didn't sell. Read something with them."*). Fallback: Rowena's lost-property tray (*"Someone always leaves a pair."*). Like the binoculars, they're the Watcher's: **not carried by the Revenant**; Mouth *"Put your glasses on"* opens the close view | P2.43 **or** any visit to Rowena after `F_DUAL` | `I.reading_glasses`, `F_SPECS` (micro view 1) | H1 *"Small print wants spectacles."* | Watcher: *"I'm not old. The print is young."* |
| P2.127 | R2.06 Tavern (Corvus) / R2.09 | **[PROPOSAL v27]** **Micro tier 2: the magnifying glass.** Magdalene Corvus lends her brass loupe (*"for ectoplasm, mostly"*) once she's an ally; fallback: Hawthorne's chipped spare lamp lens after P2.26 (*"Lens from the old light. Makes ants look like admirals."*) | `F_CORVUS_ALLY` **or** P2.26 | `I.magnifier`, `F_LOUPE` (micro view 2) | H1 *"Smaller still: an investigator's loupe, or a lighthouse lens."* | Corvus: *"Bring it back. It's seen things."* |
| P2.128 | many (close views) | **[PROPOSAL v27]** **Micro views** (each optional or an alternate; nothing requires them): see the micro table below | `F_SPECS` / `F_LOUPE` | `J.micro_n` | — | — |

| P2.129 | R2.13b Pier 4 (night) | **[CANON figure (CITIZENS "Lobster-costume unicyclist", LORE "on a unicycle with a sandwich"); hook PROPOSAL v27]** **The Lobster on Pier 4:** on `T_NIGHT_n` (≈1 in 2) a man in a lobster costume and bowler hat rides slow circles on a unicycle down the least-used pier, eating a sandwich. He's **Mr Barnabas Pinch**, the night-market crier: each pass he calls a rhyme. Anchor on the mooring post to hear a full round: the rhyme names **tonight's password** for the back of Finkman's after-hours cart and, on Echo dig nights, slips in *"Thursday's shovels, Sunday's spade"* (`J.lobster_rhyme`). He can't see the Revenant but wobbles when it passes (*"Draughty for October"*); a Hand-tip on his bowler sends him wobbling into the water: he comes up laughing and tells the Watcher where he got the costume (*Finkman's, "from the zeppelin days"*) | `T_NIGHT_n` + Pier 4 + Anchor (mooring post) | `lobster_seen`, `J.lobster_rhyme`, `night_password_n`; headline H24 | H1 *"Someone circles Pier 4 after dark, calling."* | Pinch: *"Claws to the left of you, lamps to the right!"* |
| P2.130 | R2.03 Market (night) | **[PROPOSAL v27]** **The Lantern Market (night):** of the Market's 7 booths, 3 are **always open at night**: **Alistair** the lantern merchant (canon gloomy lantern man; sells oil, wicks, and after P2.34 a lantern "that still lights"), the **Curio City Curio Shop** seller (shells, sea-glass, buoy-song sheet music), and **Finkman's after-hours cart** (*"Moonlight Remainders"*: goods that misfired by day, cheaper and odder). Traders: night fishermen, sailors off the outer-harbour ship, the odd Hooded Echo buying tallow. Puzzle use: give Pinch's password at Finkman's back hatch to buy a **Bottle of Laughter for 1 GHA token** (night re-buy for P2.125, no Jelly Joy needed) and the **frayed old rope** (`I.old_rope`, the P2.123 source); a robed buyer haggling for tallow drops `J.echo_tallow` (*"Candles for the hideout, double for Sunday"*, P2.99 hint) | `T_NIGHT_n` (Market always reachable) + `night_password_n` for the back hatch | `I.bottle_of_laughter`, `I.old_rope`, `J.echo_tallow` | H1 *"Some booths never close."* H2 *"Finkman's back hatch wants a password. Ask the lobster."* | Alistair: *"Lamps don't sleep, so neither do I."* |
| P2.131 | R2.01 Pier 1 (ferry stage) | **[PROPOSAL v27; canon "ship at anchor in the outer harbour, boats ferry in" (piers_berths.json)]** **The ferry:** tourists come in on the paddle-ferry tender to the Pier 1 ferry stage. Baseline tourist Days (every 3rd Day, canon) get one boat; **every Market Day** the ferry runs twice and brings that Day's **wave** arrivals. Arrival beat (~5 s, skippable): bell, gangplank, a porter calling *"Mind the gap, mind the gulls!"*, tourists spill onto Pier 1 with Polaroids up. Use: ferry passengers can be asked what they saw at sea (P2.121 questions with sea answers: Silversliver, tentacle, walruses) and the purser sells the **day timetable** (`J.ferry_times`), which predicts the next wave | Market Day (`W_MARKET_DAY`) or tourist Day | `W_FERRY_n`, `J.ferry_times` | H1 *"Tourists come by water."* | Purser: *"Return tickets, ladies; one-ways for the gentlemen who've seen the menu."* |
| P2.132 | R2.05 Arcade | **[PROPOSAL v27]** **Salvoltar arrives:** at the start of Act 2 the Arcade's fortune corner is a tarpaulin-covered crate (*"SALVOLTAR. THIS SIDE UP. DO NOT CONSULT."*). He arrives on the **first Market Day ferry** of Act 2: porters wheel him off Pier 1 and through the Plaza (crowd follows), the tarp comes off, the crystal ball lights. Fans queue (canon). Fires **`W_TOURIST_WAVE_S`** (between waves 1 and 2). Least resistance: P2.07 works from the same Day; on Day one of Act 2 the crate's coin slot already takes 2 Groten (*"Muffled: your future is... muffled."*) so nothing waits | First `W_MARKET_DAY` of Act 2 | `W_SALVOLTAR_ARRIVES` → `W_TOURIST_WAVE_S`; headline H25 | H1 *"The Arcade is waiting on a delivery."* | Porter: *"Heavy as a bishop and twice as smug."* |

| P2.133 | R2.09 Lighthouse Beach, R2.11 foot of the rock wall (the far shores) | **[CANON idea v28; PROPOSAL]** **Hawthorne's bottles:** on the far shores, separate from Oliver's PSY-CORP lab bottles (`W_BOTTLE_n`, town beach), wax-sealed **lamp-oil bottles** wash up holding **typewritten** pages: light logs, weather verses, a recipe for kippers, letters *"to whoever is keeping watch."* Signed **H. M., Keeper.** Our first sense of Hawthorne before his door note (P2.25). Each is journal-logged; none is required | reach R2.09 or R2.11 (after P2.20 / P2.37) + Eye the tide line | `W_HBOTTLE_n`, `J.hawthorne_bottle_n`; 2+ read → `J.keeper_hm` (*"H. M. keeps the light. He types."*) | H1 *"Not PSY-CORP glass. Someone out here writes to the sea."* | Revenant: *"Same hand every time. Same worn E."* |
| P2.134 | R2.12a Selkie's room | **[CANON idea v28; PROPOSAL]** **Selkie's archive:** a driftwood shelf of corked lamp-oil bottles, dozens, every one still holding its page: Selkie has saved all of Hawthorne's work in the original bottles for years (*"He writes to the sea. I am the sea's nearest reader."*). Eye the shelf (as the Watcher, P2.98 visit) to read three of the oldest; one is typed the night of the '93 hurricane: *"Lamp out at the third bell. I did not put it out."* (pairs with `J.dark_before_wind`, Act 3) | `selkie_room_seen` (P2.97) + Watcher visit (P2.98) | `selkie_archive_seen`, `J.selkie_archive`, `J.hurricane_log` | H1 *"Selkie keeps more than blankets."* | Selkie: *"I never answered. One doesn't answer the tide."* |
| P2.135 | R2.02 Pier 5 slipway (dawn) | **[CANON idea v28; PROPOSAL]** **The fishermen head out:** on a dawn before the canoe trip, two of the Lighthouse Beach worm-diggers (R2.09, canon) load buckets and spades into their dory at Pier 5, bound for the lighthouse sands. Anchor on the bollard to overhear: they grumble about the keeper (*"Wanders the shingle talking to bottles"*), and that the worms are best where the bushes meet the sand (a nudge toward the P2.24 digit clues). Same men, same lines at R2.09 later (*"These worms are union."*) | `T_DAY_n` dawn + Pier 5 (before or after P2.20) | `fishermen_heading_out`, `J.fishermen_dory` | H1 *"The fishermen know the way to the lighthouse sands."* | Fisherman: *"Tide waits for no worm."* |
| P2.136 | R2.09 lighthouse, lamp room | **[CANON idea v28; PROPOSAL]** **The second typewriter:** after the tour (P2.26), the lamp room holds Hawthorne's own machine, a black **Remington No. 2** with the same worn E as the bottle pages (`J.keeper_hm` confirms the author). He lets the Watcher use it: a **second typing station** for letters A/B/C and Times tips (P2.109–P2.115), so the player needn't row back to Vane's shack. Optional extra: carry Selkie's latest bottle back (Watcher) and Hawthorne types her a reply, *"To the sea's nearest reader"*; the next `W_HBOTTLE_n` at R2.11 is addressed to her (`J.hawthorne_reply`, a gentle thread, no rescue implied) | P2.26 | `lighthouse_typewriter`, optional `J.hawthorne_reply` | H1 *"The keeper has a typewriter too."* | Hawthorne: *"Mind the E. It's been through a lot."* |

| P2.137 | R2.13b Pier 4 | **[CANON idea v28b; PROPOSAL]** **The copper Ferris wheel:** after `W_TOURIST_WAVE_3` (the excursion steamer), carpenters bolt up a second-hand **copper Ferris wheel** on Pier 4, bought off a bankrupt pleasure pier (*"Patented 1852, patinated since"*). 8 gondolas, 1 Groten a ride. A fourth vantage between the binoculars and the Lookout scope: at the top the Revenant **knocks the brake lever** (Hand) and the gondola stops. Views: the whole beach from above, showing the **pattern of the Echoes' dig holes** (they spiral toward the dead tree: alt hint for P2.102, `J.dig_pattern`), Pier 2's night loading, and Pages' satchel left on the picnic table. At night the wheel stalls (no power) until P2.144 | `W_TOURIST_WAVE_3` + 1 Groten | `W_FERRIS`, `ferris_top_view`, `J.dig_pattern` | H1 *"Higher than the pier, lower than the cliff."* | Wheelman: *"Hold your hats, ladies. Hold your ladies, gents."* |
| P2.138 | R2.01 Pier 1 | **[CANON idea v28b; PROPOSAL]** **The steam racing-boat:** *Puffington's Patent Steam Racers*: the *Harbour Hare*, a 5-crew wooden 1840s steam launch (captain, stoker, helmsman, lookout, rope-boy) towing a rubber tube on a long rope with one rider, 2 Groten a run, after `W_TOURIST_WAVE_2`. Use: the run loops past **Sirena's PSY-CORP buoy**; the rider can snatch what's snagged on the buoy chain. The Watcher rides (the Revenant can't hold a rope), or the Revenant **nudges** a tourist rider (*"Grab it!"*): either way a stranded `W_BOTTLE_n` (Oliver's) or `W_HBOTTLE_n` that drifted out is recovered, so no bottle is ever lost at sea | `W_TOURIST_WAVE_2` + 2 Groten (or a nudged tourist) | `W_STEAM_RACER`, `buoy_bottle_recovered`; headline H27 | H1 *"Things snag on the buoy chain."* | Captain Puffington: *"Full steam, and mind the mermaid!"* |
| P2.139 | R2.13 Pier 2 | **[CANON idea v28b; PROPOSAL]** **Pirate-ship tours:** the Pier 2 pirates (canon) turn honest-ish and run **Grey Harbour tours** for tourists on their sloop (*"Thrills! Chills! Very Few Kills!"*), after `W_TOURIST_WAVE_S`. The guide tells wrong legends (each a joke), but the route passes **close to the ships at anchor in the outer harbour**: Anchor aboard to log a near view of the anchored ships (`J.anchored_ships`, a clue for Rummage's ship thread P2.60/P2.76, no change to it) and overhear the guide's real slip: *"...and don't ask about the one we didn't steal."* | `W_TOURIST_WAVE_S` + 1 Groten | `W_PIRATE_TOURS`, `J.anchored_ships`, `J.guide_slip` | H1 *"Pirates who sell tickets still know things."* | Guide: *"On your left, a rock. On your right, a better rock."* |
| P2.140 | R2.13 Pier 2, by the crate stacks | **[CANON idea v28b; PROPOSAL]** **The Humanfish (CS.22):** the Watcher finds a dented **silver bucket** behind the PSY-CORP crate stacks. Inside: **8 electric eels with small human heads**, crackling. First sight = **CS.22** (~25 s, skippable): lid lifts, eight heads pop up in a ring, blink, and all say *"Supper?"* at once; the bucket lid sparks shut. They're escaped PSY-CORP Sea Lab subjects. They beg to be fed **a special prepared food** (not raw fish: *"We have standards, and we have heads"*) and trade secrets per feeding. The Watcher carries the bucket (Revenant can't; it hums when he's near) to the **Grey Harbour Tavern**, where the new grill cook, **Bartholomew "Cookie" Grout**, will cook what's brought | `F_DUAL` (or the Watcher's own errand) + Pier 2 | `cs22_humanfish_seen`, `I.eel_bucket` (Watcher only), `J.humanfish` | H1 *"The bucket is talking."* | Watcher: *"Eight small faces... and all of them hungry. I've known hunger like that."* |
| P2.141 | Beach / Pier 1 / Pier 5 → R2.06 Tavern grill | **[PROPOSAL v28b]** **Feeding 1: Kelp-and-Kipper Hash.** Ingredients: **kippers** (Pier 1 fishermen, for a worm tip from P2.135), **kelp** (Pier 5 piles; the Revenant **knocks** a swatch loose), **one Jelly Joy** (beach, P1.03 repeats). Cookie grills it. Eels' secrets: *"PSY-CORP experiments on the sea life. Don't drink the Liquid Lief."* + one more (see DIALOGUE_LORE §1.32). **Unlocks:** the **Tavern kitchen** (R2.06k; Cookie's grill, MEAT Clown crates, a back door to the Old Quay) | `I.eel_bucket` + 3 ingredients | `humanfish_fed_1`, `J.eel_secret_1`; room R2.06k | H1 *"Cookie cooks anything you bring him. Anything."* | Cookie: *"Kippers, kelp and a sweet. I've grilled worse for the Bureau."* |
| P2.142 | Lantern Market / Curio City / R2.06 bar → grill | **[PROPOSAL v28b]** **Feeding 2: Scurvy-Orange Sea Pie.** Ingredients: a **scurvy orange** (Finkman's magic oranges, canon CITIZENS; night cart P2.130), **sea-glass salt** (Curio City Curio Shop), **a tot of rum** (Brandy, at the bar; the Revenant nudges her to pour a spare). Secrets: *"MEAT Clown MEAT Products are made with Landlubbers."* + one more. **Unlocks:** **Curio City's back room** (R2.03c; the proprietor's private stock: Atlantean combs, a glass case of PSY-CORP specimen tags) | `humanfish_fed_1` + 3 ingredients | `humanfish_fed_2`, `J.eel_secret_2`; room R2.03c | H1 *"The eels want pudding this time. With rum."* | Cookie: *"Orange, salt, rum. That's a pie or a mutiny."* |
| P2.143 | R2.09 / beach seahorse / R2.08 → grill | **[PROPOSAL v28b]** **Feeding 3: Deep Supper.** Ingredients: **lugworms** (the Lighthouse Beach fishermen, *"union worms"*), a **pearl flake** off the 55 ft seahorse (Hand knocks one loose at low tide, `W_SEAHORSE`), **Rummage's pickled sea-cucumber** (he trades it for any journal fact he lacks, P2.23 style). Secrets: the eels say where they came from (*"Tank Room B, the shelf below the Octopus"*: a Tank Room B tie, no rescue) + one more. **Unlocks:** the **Pier 2 fish cellar** (R2.13c, under the boards: PSY-CORP's holding tanks, empty; a crate stencilled *Specimens: Return to Sea Lab*) | `humanfish_fed_2` + 3 ingredients | `humanfish_fed_3`, `J.eel_secret_3`; room R2.13c | H1 *"The last supper comes from three far places."* | Cookie: *"Worms, pearl and pickle. My mother made that. She was a strange woman."* |
| P2.144 | R2.13b Pier 4 (night) | **[PROPOSAL v28b]** **One eel stays:** after feeding 3, the smallest eel, **Nell**, asks to stay with the Watcher (the other seven slide off the pier, home). Lowered into the Ferris wheel's dead night motor box, she **powers the wheel at night**: a night vantage for Silversliver close views, the Echoes' dig in progress and the lobster's circles (`ferris_night_view`). Nell can be fetched again for any later dead machine (part-two hook) | `humanfish_fed_3` + `W_FERRIS` + `T_NIGHT_n` | `I.eel_nell` (Watcher, in a jar), `ferris_night_view`; headline H28 | H1 *"Something has to make the wheel turn at night."* | Nell: *"Hold tight, mister. I'm about to have an idea."* |

| P2.145 | R2.10t thicket behind Vane's shack (hidden) | **[CEC idea v28c; PROPOSAL]** **Vortex 1, the Juniper Hollow:** behind Vane's shack the thicket hides a ring of **Twisted Juniper Trees** around a slow spinning column of pale air. *Hidden because:* Vane cut the path to the Lookout away from it and planted brambles; he says the stars *"go wrong"* above it. Access: Hand knocks the bramble screen's rotten stake; the Watcher can push through. *Learn:* the ghost of **Vane's grandfather**, a surveyor, who explains vortexes (*"where the harbour's old grief pools"*) and that there are **three** | `vane_shack` + bramble stake knocked | `vortex_1_found`, `J.vortex_lore`; full Revenant recharge here | H1 *"The thicket breathes behind the shack."* | Ghost surveyor: *"Three wells of the dead, lad. I mapped two. The third mapped me."* |
| P2.146 | R2.12 Selkie's cave approach, the cleft above the tideline (hidden) | **[CEC idea v28c; PROPOSAL]** **Vortex 2, the Weeping Cleft:** a crack in the rocks above the cave path opens on a ledge with two Twisted Junipers and a vortex. *Hidden because:* only visible at **low tide** with the cave mouth dry, and the Echoes hang a robe over the cleft. *Learn:* the ghost of a drowned **Echo novice** (Revenant talk only) who tells why the Echoes dig: they're searching for the spot where *"the sea first spoke"*; clue that the dark hideout (P2.99) is lit by nothing, *"bring your own light"* | low tide + `selkie_room_seen` | `vortex_2_found`, `J.echo_novice` | H1 *"A robe hangs where no one would hang a robe."* | Echo novice: *"We dig for the first word. I found it. It was 'down'."* |
| P2.147 | R2.09 lighthouse rocks, seaward side (hidden) | **[CEC idea v28c; PROPOSAL]** **Vortex 3, the Keeper's Ledge:** below the lighthouse gallery a ledge with one huge Twisted Juniper growing sideways out of the rock. *Hidden because:* reached only by the old keeper's rope rungs, covered by the wrecks' netting; visible from the Ferris wheel top (P2.137) or the lamp-room glass. *Learn:* a **sailor ghost from a ship lost before the light was built**, who names the pirate battles in the Tavern paintings (P2.150) and which one *"lies"*: the clue for the safe | `ferris_top_view` or P2.26 + netting knocked | `vortex_3_found`, `J.battle_lie` | H1 *"A tree grows sideways where the light can't see."* | Sailor ghost: *"The painter was paid to lie. Look at the flag."* |
| P2.148 | any vortex (Watcher) | **[CEC idea v28c; PROPOSAL]** **Spirit sight (Watcher):** the Watcher standing in a vortex gains timed **spirit sight** (own meter, about 60 s, drains like the Revenant's; recharges only at a vortex). While it lasts: (a) **see more ghosts** (extra ghost NPCs around town, optional lore barks); (b) **talk with other Revenants** (other lost dead, extra info/hints); (c) **see through walls** (outlines of rooms, hidden spaces, the Tavern safe); (d) **small telekinesis** (lift keys, coins, cards within a few metres); (e) **see the hidden safe** behind a Tavern painting (P2.151). Running out just ends the sight; nothing is lost | `vortex_n_found` | `F_SPIRIT_SIGHT` (timed) | H1 *"The Watcher's eyes go grey at the edges."* | Watcher: *"So this is the world you walk through... grey at the edges, and crowded."* |
| P2.149 | R2.12 → dark entrance → hideout depths | **[CEC idea v28c; PROPOSAL]** **Nell's lantern (new route into P2.99, the old route stays):** Nell (`I.eel_nell`, P2.144) glows in her jar; carried into Selkie's cave, her light reaches past the second torch where the dark used to stop the player, revealing the robe-curtained gap **and a deeper shelf** of the Hooded Echo robe area (extra robes, a ledger of Lief deliveries). Alternative gate for P2.99: `has_eel_nell` replaces the need for `hooded_echo_hideout_path` (both work) | `I.eel_nell` + Watcher in R2.12 | sets `hooded_echo_hideout_path`; `J.echo_ledger` | H1 *"Nell glows when she's nervous. Dark caves make her very nervous."* | Nell: *"Ooh, it's dark. Hold me up, mister, I'll do the rest."* |
| P2.150 | R2.06 Tavern walls | **[CEC idea v28c; PROPOSAL]** **The pirate-battle paintings:** five old oils of famous harbour pirate battles (see DIALOGUE_LORE §1.33). Each has a **close-up cutaway** (look). With the magnifier (`F_LOUPE`, P2.127) tiny details answer open questions: a flag pattern on the GREY MERCY (formerly COO-EE-OH) for Rummage's thread, a crab in a bonnet (Juniper egg, no answer), Finkman's cart on the quay, a Sea Lab buoy painted out | `F_LOUPE` | `J.painting_1..5` | H1 *"Old battles, small brushes."* | Brandy: *"Don't breathe on the paintings, they're older than the beer."* |
| P2.151 | R2.06 Tavern | **[CEC idea v28c; PROPOSAL]** **The safe behind the painting:** with spirit sight (P2.148) the Watcher sees an iron safe behind the painting that *"lies"* (P2.147 clue: the wrong flag). Dial: the year on the true flag, read with the loupe. Contents: a **pirate captain's log page** (lore), 10 Groten, a pass for Brandy's cellar. Telekinesis can spin the dial without lifting the painting; or the Revenant knocks the painting aside | `F_SPIRIT_SIGHT` (or `J.battle_lie`) + `J.painting_n` | `tavern_safe_open`, `I.pirate_log_page` | H1 *"One battle never happened."* | — |
| P2.152 | R2.06 Tavern bar | **[CEC idea v28c; PROPOSAL]** **The bubblegum jar:** a tall glass gumball jar of **wrapped Jelly Joy candies** on Brandy's bar, 1 Groten a twist. Use: endless supply of `I.jelly_joy` (no more beach repeats for the lull/doze puzzles, P2.03, P2.141); the wrappers carry tiny printed fortunes (eggs). The Revenant can't turn the crank (too heavy) but can carry one candy with energy | 1 Groten | `I.jelly_joy` (renewable) | H1 *"Candy on the bar. The calm kind."* | Brandy: *"One twist. Don't chew it near the eels."* |

| P2.153 | R2.06 Tavern grill (any time after CS.22) | **[CEC idea v28d; PROPOSAL]** **Old Tobias's own supper: Herring-Aid Chowder** (a pun on hearing aid). Until he's fed it, Tobias's chain is limited: he shouts *"WHAT?"* and one line per feeding. Ingredients: **herring** (Pier 1 fishermen), **one ear-trumpet** (Curio City Curio Shop; Cookie uses it as a funnel, *"for the acoustics"*), **cream** (Tavern dairy crate, nudge Brandy). Once fed, he hears for the first time in years and opens a full chain; each of the three feedings (P2.141–143) then unlocks a new Tobias chain (`tobias_chain_1..3`). Never required: other eels still trade their secrets | `cs22_humanfish_seen` + 3 ingredients | `tobias_fed`, `tobias_chain_1..3`, `J.tobias_story`; Cookie adds the Specials board (P2.154) | H1 *"Tobias can't hear a thing. Maybe something in his supper."* | Tobias: *"WHAT? SUPPER? WHAT KIND?"* |
| P2.154 | R2.06 Tavern | **[CEC idea v28d; PROPOSAL]** **Cookie's Specials board:** each dish discovered (Herring-Aid Chowder + the 3 feedings) adds menu specials (recipes, not eel meat). Buyable for Groten; eating one gives a short tip bark or nothing. Diners comment (DIALOGUE_LORE §1.34) | `tobias_fed` / `humanfish_fed_n` | `tavern_specials_n`; headline H34 | — | Cookie: *"New on the board. Don't ask where I got the idea. A bucket gave it me."* |

| P2.155 | R2.14 The Alley | **[CANON v29; PROPOSAL]** **The Alley walkers:** as the player nears, 4 walkers (one at a time, by time of day) tell ghost stories about the Woods (§1.35). Each story drops a journal fragment: the missing walk in, and **the trees answer questions** if you stand at the tree line at dusk and say nothing | `T_DUSK` or any visit after P2.80 | `J.woods_story_1..4` | H1 *"Everyone on the Alley has a story about the trees."* | Walker: *"Don't stop by the trees, love. They like a listener."* |
| P2.156 | R2.14 tree line | **[PROPOSAL v29]** **The Listening Trees:** at dusk the Revenant stands at the tree line and Anchors (says nothing). The Woods "listen back": the energy meter (v28c) **fills on its own**, a vortex-like pull with no visible vortex (the Woods are not one of the three; the surveyor's *"the third mapped me"* stays open). The Watcher can't hear it; with spirit sight (P2.148) he sees **figures standing between the trunks**, still, facing the town | `J.woods_story_n` ≥ 2 + `T_DUSK` | `woods_listened`, `J.woods_figures` | H1 *"Stand still by the trees. Say nothing."* | Watcher (spirit sight): *"There are people in there. They're not walking."* |
| P2.157 | R2.14 tree line → R2.12 Echo hideout ledger | **[PROPOSAL v29]** **The Woods supply an answer:** the **Echo ledger** (P2.149) has one page locked with a word-cipher: *"Deliveries to the one who keeps them."* Ask the Woods (Revenant Mouths the journal question at the tree line): the answer comes back as a whisper of **names**, the missing, ending on one word: **"KEEPER."** It unlocks the page: the Echoes deliver Liquid Lief crates to the edge of the Woods, every new moon, signed only *"K."* Keeps open: who K is (a keeper, the Woods, PSY-CORP, the third vortex), and whether the missing walked in or were *kept*. Juniper and Oliver are **not** named among the whispered names (their threads stay untouched); one name matches a Times headline (H36) | `woods_listened` + `J.echo_ledger` | `echo_ledger_page_open`, `J.woods_keeper`; Act 3 hook | H1 *"The ledger wants a word. The trees know a lot of words."* H2 *"Ask the trees what the ledger asks."* | Woods (whisper): *"...Ada... Silas... the Pruett boys... the drummer... KEEPER."* |

| P2.158 | R2.14s General Store | **[CEC idea v29b; PROPOSAL]** **Mrs. Crumb's store:** buy, trade or sell. Sells puzzle-useful stock (pole 2, line 1, hooks 1, bait 1, oilskins 3, rope 1, twine 1, lamp oil 1, chalk 1 Groten) and a box of **frozen MEAT Clown MEAT Nuggets** (2 Groten; distinct from the Arcade bait tin `I.meat_nuggets`, P2.08, which stays). Buys back any spare Bottle of Laughter, Jelly Joy or sea-glass for 1 Groten (a soft Groten tap so no soft-lock). Trades rope for a found item. The Revenant can't buy (she can't see him) but can carry a small item for her (energy) | Alley reached (R2.14) | `store_open`; `I.frozen_nuggets` | H1 *"The Alley shack sells everything a fisherman forgets."* | Mrs. Crumb: *"Cash, swap or a good story. Not all three, I'm not made of string."* |
| P2.159 | R1.01 beach (night) | **[CEC idea v29b; PROPOSAL]** **The Sasquatch Surfers:** on `T_NIGHT_n` a beach fire with **four Sasquatch Surfers** toasting s'mores on driftwood sticks. They **can see the Revenant** (he's startled; they're delighted). Ask for a pan: they lend **frying pans** (a Watcher carry; or a Revenant carry with energy) to cook the frozen nuggets on their fire | `T_NIGHT_n` + beach | `met_surfers`, `I.frying_pan` (lent), `surfers_see_revenant` | H1 *"Somebody's having a fire on the beach. Somebody very tall."* | Surfer: *"Whoa. Little dead dude. Want a s'more?"* |
| P2.160 | R1.01 beach | **[CEC idea v29b; PROPOSAL]** **Cooked nuggets:** frozen nuggets + frying pan + the Surfers' fire = `I.cooked_nuggets` (a box of 12; nothing else cooks them: Cookie won't, *"I don't heat MEAT Clown frozen, only MEAT Clown warm"*) | `I.frozen_nuggets` + `I.frying_pan` + `met_surfers` | `I.cooked_nuggets` | H1 *"Frozen nuggets need a fire and a pan."* | — |
| P2.161 | R1.01 beach (morning, tideline) | **[CEC idea v29b; PROPOSAL]** **The exhausted walrus:** after a `W_WALRUS_DIVE` (canon, the tall rock by the Sea Lab), one walrus, **Sir Reginald**, washes up too tired to swim back. He blocks the beach path to the Lighthouse Beach strip (an alt path is kept, so no soft-lock). Feed him the cooked nuggets: he perks up, belches, and humps back to sea; leaves a **brass whistle** caught on a tusk (a lost Walrus Society whistle, wave 4) | `W_WALRUS_DIVE` ≥ 1 + `I.cooked_nuggets` | `walrus_fed`, `I.walrus_whistle`; headline H38; the Walrus Society (wave 4) arrives sooner (+counts toward `W_TOURIST_WAVE_4`) | H1 *"A very tired walrus. What do walruses eat at night?"* | Sir Reginald: *"Hrrumph."* |
| P2.162 | R1.01 beach (night) | **[CEC idea v29b; PROPOSAL]** **Share the rest:** give the leftover nuggets to the Surfers. Flag `surfers_owe`: later they **help once** per need: (a) lift the Watcher out of a tough spot (a fallen ladder, the cave at high tide, the Woods' edge at dusk if he lingers, P2.156), or (b) run an errand (fetch a big item the Revenant can't carry; take a message to Pier 2). Always an extra way out, never required | `walrus_fed` + `I.cooked_nuggets` (leftover) | `surfers_owe` (one rescue + one errand per night) | H1 *"Share with the tall folk. They remember."* | Surfer: *"Gnarly nuggets. We owe you, little dead dude. Holler."* |
| P2.162a | R1.01 beach (night) | **[CEC v29c; behaviour]** **The Surfers' swim exit:** the Surfers come from the Woods (CEC: keep the origin hint). When another night wanderer (Echoes, the Silversliver watchers, the lamplighter, a Bureau-Crab patrol) comes within a few metres of the fire, the Surfers **suddenly sprint into the dark water and swim off**; the fire is left burning (pans stay; the lent pan is never lost). They return the next `T_NIGHT_n`. Help (`surfers_owe`) is **once per night**: a rescue or an errand, then `surfers_helped_tonight` until dawn | `met_surfers` + wanderer near | `surfers_swimming` (until next night), `surfers_helped_tonight` (resets at `T_DAY_n`) | H1 *"The tall folk don't like company. Come back alone tomorrow."* | Big Dune: *"Swim time! Swim time!"* |

| P2.163 | R2.10a Vane's shack | **[CANON v30 (CEC via Arthur); PROPOSAL]** **Vane's radio:** a brass-and-valve steampunk shortwave/HAM/CB set (*"The Marconi-Vane Aetherphone, Mk. III"*) beside the typewriter. A big dial, a frequency drum (4 brass digits) and a band switch. **Channel 1 (always):** music: a gramophone waltz station. Vane lets the player play once `met_vane_lookout`. Dial = Hand on the knob (the Revenant can turn it, no carry); the Watcher can too. Each channel found logs to `J.radio_log` | `met_vane_lookout` | `radio_on`, `J.radio_log` | H1 *"Vane's set hums like a beehive with opinions."* | Vane: *"Mind the valves. Mind the dial. Mind the ships; they mind you."* |
| P2.164 | radio, music band | **[PROPOSAL v30]** **Music channels** (each a new tune, a free find; codes printed on stray things): **0888** ragtime piano from an ocean liner (No. 8 thread: Oliver's token count; code on token No. 8's rim); **1840** sea shanties sung by a ghost crew (the Tavern painting frame plate, P2.150); **1920** a hot-jazz dance band (Arcade ticket stub, deliberate anachronism); **0023** an eerie theremin-like hymn (it's Mister Bones's musical saw, P2.174) (Specimen 23, P2.50; eerie, no clue). Cosmetic + journal; finding all four = H40 | code found + `radio_on` | `radio_music_n`; headline H40 at 4 | H1 *"Numbers turn up everywhere in this harbour. Try them on the dial."* | — |
| P2.165 | radio, ships band | **[PROPOSAL v30]** **Ships at sea** (Vane talks; the player picks topics). Three contacts, each a clue: (1) **SS *Gloriana***, liner wireless operator *Mr. Ffoulkes* (Edwardian, clipped): sighted *"a grey sloop with no lights flying a ship's name not its own"*: Rummage's GREY MERCY (formerly COO-EE-OH) hint, no change; (2) **trawler *Brave Agnes***, skipper *Ma Tregarthen* (Cornish, 1860s): her nets came up with **empty Liquid Lief bottles, hundreds, all north of the rig**: `J.lief_drift`; (3) **whaler *Patience***, *Captain Obadiah Fell* (Nantucket, 1840s, Bible-quoting): has heard *"a woman singing under the buoy, counting"*: Sirena / Tobias chain 3 tie. Ship call-codes come from the harbour master's chalkboard on Pier 1 (ships at anchor list) | `radio_on` + board read | `J.ship_contact_1..3`, `J.lief_drift` | H1 *"Ships have call-signs. The harbour master writes them down."* | Ffoulkes: *"Gloriana to shore. Do go on, shore."* |
| P2.166 | radio, hidden band | **[PROPOSAL v30]** **The PSY-CORP SEAlab rig line:** frequency **2303** (the Echoes' 2-3-0-3, P2.101/P2.113) on the band switch set to **B** (Tank Room B). A private line between the rig and the Sea Lab: night operator **Helena Vesper** (rig wireless, dry, overworked; she's heard things *"from beneath the seabed"*). Overheard (listen only; Mouth won't carry over wire): *"Phase 3 Lief batch to the Echoes, new moon, usual drop"* (ties P2.157 *K.*), *"Subject B still counting. Tell the Director he's at 8."* (Oliver thread, no resolution), *"Don't let the tourists drink the green."* Optional reply: the Revenant can **tap Morse** on the key (Hand, no carry): Helena answers *"Who is this? ...Is this the Woods again?"* (Woods tie, ambiguous) | `robe_number_known` (P2.101) or Letter B (P2.113) + `radio_on` | `rig_line_heard`, `J.rig_line`; headline H41 | H1 *"Two-three-oh-three. Not just a phone number."* H2 *"Switch the band to B."* | Helena: *"Rig to Lab. It's raining frogs again. Twenty-three percent."* |
| P2.167 | radio, foggy nights | **[PROPOSAL v30]** **The Silversliver channel:** on `W_SILVERSLIVER` nights the dial drifts by itself to a band with no number: soft chiming in a 2-3-0-3 rhythm. Stays a mystery (no dialogue; journal only *"They're on the air."*). Optional: the Watcher with spirit sight (P2.148) sees the dial needle held by a cold hand | `W_SILVERSLIVER` + `radio_on` | `J.silversliver_air` | H1 *"On fog nights the radio tunes itself."* | Vane: *"Leave it. It's company."* |
| P2.168 | R2.14 edge of town / Alley end | **[CANON prop v30 (Arthur); egg + clue PROPOSAL]** **The MEAT Clown Products billboard:** a weathered hoarding at the edge of town where the Alley meets the road, peeling poster layers: *"MEAT Clown MEAT Products: Taste the Harbour!"*. With the loupe (`F_LOUPE`), the small print gives **"Listen to MEAT Clown Radio Hour: 0451"**: a fifth music channel (a cheery jingle; under it, a slowed second voice says *"don't eat the nuggets"*; ambiguous, the MEAT Clown Convention P2.30 untouched) | `F_LOUPE` | `radio_music_5`, `J.billboard` | H1 *"Billboards have small print. Bring a glass."* | — |

| P2.169 | R2.15 the Stagecoach | **[CEC idea v31; PROPOSAL]** **The Passengers at home:** the vaudeville band **The Eighth Passengers** (1840s look) lives in the stagecoach. Every visit (each `T_DAY_n`) they're working on a **new tune**: tribal-ish drum, simple folk melody, chanted refrains (§1.38). Anchor on the porch to listen: logs `J.troupe_tune_n`. Each tune hums a hint for the next `W_` event (lighter twin of the minstrels' ballads, P2.120, unchanged) | beach reached | `met_troupe`, `J.troupe_tune_n` | H1 *"Music from the dunes. Somebody's rehearsing in a coach."* | Fennimore: *"Gather round, gather round! Admission free, applause compulsory!"* |
| P2.170 | R2.15 | **[CEC idea v31; PROPOSAL]** **The coach's backstory:** the porch plaque and Wick's tale (P2.172): the *Grey Harbour & Inland Overland Express* made its last run in **1842** in a storm, carrying a party of passengers who *"wanted to see the sea"*; the horses bolted onto the sand and the coach never moved again. The passengers stayed; nobody's sure when they stopped being passengers. The Passengers found it empty and moved in. A bedroom trunk holds the **1842 passenger list** (8 names, one rubbed out; No. 8 egg, no resolution) | `met_troupe` + Hand on the trunk | `I.passenger_list`, `J.coach_story` | H1 *"The coach has been parked a long time. Ask who drove it."* | — |
| P2.171 | R2.15 / R2.11 buoy | **[CEC idea v31; PROPOSAL; respects P2.41]** **Sirena sings along:** only after the Sirena reveal (`J.not_sirena`, P2.41; the same gate as `W_TOURIST_WAVE_5`), on some nights the Passengers play the chant facing the sea and **Sirena's voice answers** from the buoy. While she sings the Passengers's chant has an extra verse: a clue line (the next ballad's place, ties P2.120 minstrels and the Patience radio contact, P2.165). Before P2.41 the Passengers only says *"There's a lady out there who knows this one. We'll wait."* | `J.not_sirena` + `T_NIGHT_n` | `sirena_duet_heard`, `J.sirena_verse` | H1 *"The band waits for a voice from the sea."* | Larkspur: *"Hush. She's taking the high part."* |
| P2.172 | R2.15p → R2.15h | **[CEC idea v31; PROPOSAL]** **The man in the hull:** **Absalom Wick**, the Overland's driver, lives below in the *Tuppenny Tern* (*"A driver don't sleep in his passengers' beds"*). Visitable later: the hatch is latched until `met_troupe` + the passenger list; the Revenant **knocks the hatch pin** (Hand) or the Watcher knocks. He tells the 1842 run, and that the horses ran **into the Woods**, not the sea (Woods tie, ambiguous). Gives `I.coach_horn` (a brass post horn; blowing it on the pier calls the Passengers out to play anytime, a least-resistance repeat for P2.169) | `I.passenger_list` | `met_wick`, `I.coach_horn`, `J.wick_tale` | H1 *"Someone lives in the little boat. Knock first."* | Wick: *"Mind your head. Mind my head too, it's all I've got left."* |
| P2.173 | R2.15 (late Act 2) | **[CEC idea v31; PROPOSAL; meta]** **The soundtrack reveal:** after all three ship contacts or 5 radio channels (P2.164–165) and `sirena_duet_heard`, the Passengers play the **game's title theme** on the porch. Fennimore winks: *"You've been hearing us the whole time, friend. Who did you think was playing?"* The pause menu's music credit changes to *"Music: The Eighth Passengers"*; radio channel 1840's shanty is revealed as their old recording, and 0023's eerie hymn is Mister Bones on the musical saw (no change to P2.164; flavour) | (`J.ship_contact_1..3` or `radio_music_n` ≥ 5) + `sirena_duet_heard` | `troupe_soundtrack_reveal`; headline H42 | H1 *"Haven't you heard this tune before?"* | Mister Bones: *"Every step you took, we took the beat."* |

| P2.174 | R2.15 (porch / parlour) | **[CEC v31b; PROPOSAL]** **The Eighth Passengers' instruments** (each a hook): **Dr. Ambrose Fennimore**: pump organ in the parlour (the *"Theme (Grey Harbour)"* sheet) + concertina on the porch, barker verses; **Lottie "Larkspur" Fennimore**: fiddle, leads the chants, the Sirena duet (P2.171); **Mister Bones**: bones, washboard, **musical saw** (he is the player on the eerie **0023** radio channel; the code still comes from Specimen 23, P2.164); **Hezekiah Drum**: bass drum + frame drum, his pulse is the **2-3-0-3** rhythm; blows Wick's post horn (`I.coach_horn`) when the band is summoned; **Little Wren**: penny whistle, jaw harp, seashell horn; whistles the radio's ragtime/jazz tunes back **wrong**, as rhyming clues | `met_troupe` | `J.band_instruments` | H1 *"Everyone in the coach plays something. One of them plays a saw."* | Bones: *"The saw sings. I just hold it."* |
| P2.175 | R2.15 parlour | **[CEC v31b; PROPOSAL]** **Fennimore's shame:** after `J.lief_drift` (P2.165) or `J.rig_line` (P2.166), Fennimore at the organ confesses he once sold *"Dr. Fennimore's Restorative Tonic"* from a medicine wagon and invented **the free-table trick**: a free tasting table that makes a crowd queue for more; PSY-CORP's Liquid Lief giveaways use it now. Lie compass (`I.watcher_compass`) stays still: true | `met_troupe` + (`J.lief_drift` or `J.rig_line`) | `J.fennimore_tonic` | H1 *"The barker knows a free sample when he sees one."* | Fennimore: *"Give 'em one for free and they'll pay for the rest of their lives. I said that. God forgive me, I said that."* |
| P2.176 | R2.15 porch (night) | **[CEC v31b; PROPOSAL]** **Lottie's chant book:** after `sirena_duet_heard`, Lottie shows that she writes each chant from Sirena's replies. She alone knows **what Sirena counts to**, and won't say (answer reserved; no reveal). The book is readable (close-up) but the last page is folded shut | `sirena_duet_heard` | `J.lottie_chantbook` | H1 *"Lottie writes down what the sea sings back."* | Lottie: *"She's counting to something. When she gets there, I'll tell you. Not before."* |
| P2.177 | R2.15 coach / passenger list | **[CEC v31b; PROPOSAL]** **The eighth passenger:** with spirit sight (`F_SPIRIT_SIGHT`, P2.148) at the coach, Mister Bones shows as a **ghost**: he is the rubbed-out eighth name on the 1842 passenger list (`I.passenger_list`), dead since the storm. He shrugs and keeps playing. Gentle reveal; the band know and don't mind | `F_SPIRIT_SIGHT` + `I.passenger_list` | `bones_ghost_seen`, `J.eighth_passenger` | H1 *"Count the band. Count the names. One's rubbed out."* | Bones: *"Eighth passenger. Never got off. Best seat in the house."* |
| P2.178 | R2.15 porch (dusk) | **[CEC v31b; PROPOSAL]** **Hezekiah's beat:** after `woods_listened` (P2.156) or `J.wick_tale` (P2.172), Hezekiah says he learned the 2-3-0-3 pulse **from the Woods** the night the horses ran in (1842): it came out of the trees and he's kept time to it since. Ties the Echoes' 2-3-0-3, the Silversliver chime (P2.167), the Woods; nature left open | `met_troupe` + (`woods_listened` or `J.wick_tale`) | `J.hezekiah_beat` | H1 *"Ask the drummer where he got his beat."* | Hezekiah: *"Two, three, nought, three. The trees beat it first. I only answered. Amen."* |
| P2.179 | R2.15 → R2.10a radio | **[CEC v31b; PROPOSAL]** **Wren's wrong tunes:** play 0888 or 1920 on Vane's radio (P2.164), then visit the coach: Wren whistles it back wrong with a rhyme. Collect 2 rhymes (`J.wren_rhyme_1..2`); together they decode to **0842** (the Overland's last year, 1842, with the 1 *"left on the road"*): a hidden channel on Vane's radio: a faint coach-horn call and **the 1842 passengers chatting**, cheerful, as if still on the road (lore: their names, the storm, *"we wanted to see the sea"*) | `radio_music_n` (0888 or 1920) + `met_troupe` | `J.wren_rhyme_1..2`, `radio_0842`, `J.passengers_channel` | H1 *"Wren gets the tune wrong on purpose."* | Wren: *"Nought for the road and eight for the seat, four for the horses, two for their feet."* |

| P2.180 | R1.01 bench / inventory | **[CEC spec v32; PROPOSAL]** **The Watcher's margins:** with the reading glasses (`F_SPECS`, P2.126) the Watcher's own battered copy of *The Old Man and the Sea* (canon book, Ep37) shows his **black-ink marginalia** beside the chapters (paraphrased beats only, no quotes: the old man's long luck, the great fish, the sharks, the walk home). Each Day one new note appears that he doesn't remember writing (§1.39). Two are clues: beside the sharks, *"The money is where the fish was lashed"* (alt hint, P2.88 Groten note); beside the walk home, *"Count the lamps on the Alley; the last isn't ours"* (P2.155) | `F_SPECS` + book | `J.watcher_margins_n` | H1 *"Your own book has new writing in it."* | Watcher: *"My hand. Not my memory."* |
| P2.181 | R1.03 Pier Library | **[CEC spec v32; PROPOSAL]** **Library marginalia** (30 notes, 9 groups; black ink, an unknown hand): soggy returned books in the Library loop (P2.80–84) carry notes in their margins, readable with `F_SPECS`; the tiniest need the loupe (`F_LOUPE`). Groups placed by shelf (§1.39). Clues: the library/bureaucracy group (*"checked out before it was printed"*) points to Rowena's overdue-borrower letter (P2.111); the telephone-booth group (*"no line connected, still breathing"*) to the Pier 1 dial-out booth (P2.101); the PSY-CORP group (*"chimpanzees have learned door codes"*) hints the Sea Lab door uses a code (CS.20 Ape Escape tie, no change). Note 30 (*"KEEP TURNING PAGES. IT GETS CLOSER."*) appears only after all 29 are read: an Act 3 hook | `F_SPECS` (+`F_LOUPE` for 5 notes) + Library loop | `J.marginalia_n` (1..30), `marginalia_complete` | H1 *"Someone writes in the Library's books. Not Rowena."* | Rowena: *"Black ink. Not mine. I'd never. Well. Not in black."* |
| P2.182 | R2.13 Pier 2 → R2.09 rocks | **[CEC spec v32; PROPOSAL]** **Gorm's bowline (light knot puzzle):** Mortimer Gorm (the GREY MERCY's diver, Tavern) teaches a bowline with his three words (*"working end, standing part, the bight"*). The Watcher ties `I.rope` (Mrs. Crumb, P2.158) on the bitts at the lighthouse rocks: pick the 3 steps in order (rabbit out of the hole, round the tree, back down the hole; wrong order just slips, retry free). Unlocks a **second way down** to the Keeper's Ledge (vortex 3, P2.147) without knocking the netting | `I.rope` + `met_gorm` | `bowline_tied`; alt route to `vortex_3_found` | H1 *"Gorm ties knots in his sleep. Ask him nicely."* | Gorm: *"Rabbit up, round the tree, back down. Belay that face, it's only rope."* |
| P2.183 | R2.04 Plaza (night) | **[CEC spec v32; PROPOSAL; psychopomp archetype]** **Mr. Corbie the night sweeper:** a new minor NPC (corvid name), sweeps the Plaza and polishes shop windows after dark; sees **reflections others miss**: he can see the Revenant in glass (not in person). Talk (Mouth) via a window: he passes one rumour per night from the Tavern chorus, and reads aloud the corvid shop signs (eggs) | `T_NIGHT_n` + any shop window | `met_corbie`, `J.corbie_rumour_n` | H1 *"The sweeper talks to windows. One talks back."* | Corbie: *"Evenin', sir in the glass. Mind the step, you never do."* |

| P2.184 | R2.15 dunes behind the coach | **[CEC idea v32b; PROPOSAL]** **Wren's beach rig:** a little HAM set in a seaside picnic hamper on a driftwood stool behind the stagecoach: a tea-tin tuning box, a brass key, an umbrella-rib aerial strung to a fishing pole, a seashell glued over the speaker. Call-sign ***"Jenny Wren, Over Again"*** (Jenny Wren in short). She calls on **0606** (*"six for the sticks and six for the nest"*; not used elsewhere). She doesn't know who answers; she calls him **"the star-man in the sky box"** | `met_troupe` + night | `wren_rig_seen`, `J.wren_starman` | H1 *"Wren has a little radio of her own."* | Wren: *"Jenny Wren, over again, calling the star-man up in his den."* |
| P2.185 | R2.10a Vane's shack | **[CEC idea v32b; PROPOSAL]** **Vane's small voice:** after P2.163, Vane mentions *"a small voice that only speaks in rhyme"* on a band he found years ago; he tells her star names, she tells him about the sea. He's never asked who she is (*"One doesn't ask the stars their names; one gives them"*). He tunes 0606 for the player; it adds the channel to `J.radio_log` | `radio_on` + `met_vane_lookout` | `J.vane_small_voice`, `radio_0606` | H1 *"Vane talks to someone every night. He doesn't know who."* | Vane: *"She calls me the star-man. I've never corrected her. It's the nicest thing I've been called."* |
| P2.186 | R2.10a ↔ R2.15 (night) | **[CEC idea v32b; PROPOSAL]** **Making the link (light puzzle):** with `J.wren_starman` + `J.vane_small_voice`, the Revenant stands by Vane and **Mouths a nudge**: *"ask her to whistle"*. Vane asks on air; at the same moment the Watcher on the beach hears **the same penny-whistle tune live from behind the coach**. Link confirmed (`wren_vane_linked`). The player then chooses (Mouth to either): **(a) tell them**, or **(b) keep it secret** | `J.wren_starman` + `J.vane_small_voice` + `T_NIGHT_n` | `wren_vane_linked` | H1 *"One whistle, two places."* | Watcher: *"The same tune, in two places at once... no echo carries that far."* |
| P2.187a | R2.10 Lookout (dawn) | **[CEC idea v32b; PROPOSAL; payoff A]** **They meet:** Wren climbs the cliff stairs with Hezekiah; Vane comes down from the Lookout with his telescope. He shows her *"her"* star (the one he named for the small voice); she plays it a tune. After: the Lookout telescope is free at dawn (no coin) | `wren_vane_linked` + choice (a) | `wren_vane_met`; headline H46 | — | Wren: *"Star-man, star-man, down from your tower, you're smaller than stars but you're taller than flowers."* |
| P2.187b | radio 0606 | **[CEC idea v32b; PROPOSAL; payoff B]** **Kept anonymous by choice:** neither is told; the player leaves a pressed flower on Vane's radio and a star-chart corner in Wren's hamper (no names). They keep talking each night; the closing exchange becomes *"Goodnight, whoever you are. You're the best of my friends."* Both payoffs give the same traded clue (P2.188) | `wren_vane_linked` + choice (b) | `wren_vane_secret_kept` | — | Vane: *"Some friends you keep by not asking."* |
| P2.188 | radio 0606 | **[CEC idea v32b; PROPOSAL]** **The traded clue:** Wren tells the star-man which nights *"the silver ones come"* (she hears them hum in the dunes first); Vane writes it in his almanac margin: a **forecast** for the next `W_SILVERSLIVER` night (journal), so the Silversliver channel (P2.167) and close views can be planned instead of waited for | `wren_vane_linked` | `J.silversliver_forecast` | H1 *"The small voice hears the silver ones first."* | — |

| P2.189 | R2.06 Tavern | **[CEC idea v33; PROPOSAL]** **Lynn's story: "the man who rings from up there."** Lynn tells the Watcher a fisherman swore the Pier 1 booth rang at midnight and *"a pirate asked him what day it was, and could he send rum."* She noticed the fisherman dialled no number: the booth rang **him**. | `met_lynn` (talk once) | `J.moon_rumour` | H1 *"Lynn hears everything. Buy something and listen."* | Lynn: *"Uff da, Mister Watcher, the moon has a telephone and I do not!"* |
| P2.190 | R1.02 Pier 3 / binoculars | **[CEC idea v33; PROPOSAL]** **The castaway's fire:** at full moon, the Watcher looks through `I.binoculars` at the Moon: a wreck in a crater, a campfire, and a tiny booth. The fire is fanned in groups (like the lamp, P2.10): **2·7·2·8** each night. Journal writes the digits. | `J.moon_rumour` + `T_NIGHT` (full-moon night, every 3rd night; Anchor skips to it) | `J.moon_digits` | H1 *"Someone up there is counting with a fire."* | Watcher: *"A fire... on the Moon. Somebody keeps it lit. I know that kind of waiting."* |
| P2.191 | R2.01 Pier 1 booth | **[CEC idea v33; PROPOSAL]** **The Moon line:** the booth's exchange card lists **CRATER** under "Far Exchanges (by arrangement)". Ask the operator for *"Crater, two-seven-two-eight"*. **First 3 calls free**; then 1 Groten a call (cost never rises; Groten always earnable, §C). A sleeping fisherman blocks the door on the first night until woken (P2.194). | `J.moon_digits` (exchange card is always readable) | `moon_line_open`, `moon_calls_n` | H1 *"Every number needs an exchange. Read the card in the booth."* | Operator voice: *"Crater exchange. Mind the static, it comes a long way."* |
| P2.192 | R2.01 booth | **[CEC idea v33; PROPOSAL]** **Who is the operator?** On the 3rd call the voice slips (*"...arr, I mean, connecting you"*). Ask *"Who is this?"*: it's the Pirate on the Moon; he's been the operator, the hint voice, all along (he patched into the line from his crater booth). From now on each call he gives one hint for the furthest open thread, plus one bit of moon gossip. | `moon_calls_n >= 3` | `J.moon_pirate`, `moon_pirate_known` | — | Pirate: *"Ye caught me, matey. There's no operator. There's only me and a great deal of rock. Mend the beach line, and I'll ring ye proper."* |
| P2.193 | R1.01 beach → Valiant | **[CEC idea v33; PROPOSAL]** **Valiant buys shells:** Valiant pays **1 Groten per `I.seashell`** (max 3 per Day; shells respawn on the tide line, 3/Day). He thinks he is learning the economy. **Early clue:** he only buys *silver-white* shells on the morning after a fog night, and holds each up to the sky first (journal: `J.valiant_silver_1`). | `met_valiant` | `I.groten` (+1 each) | H1 *"The man in red seems to think shells are money."* | Valiant: *"A spiral one. Excellent. Your treasury is most generous with its beaches."* |
| P2.194 | R2.01 Pier 1 bench | **[CEC idea v33; PROPOSAL]** **The Coffee-Headed Man wakes sleepers:** a fisherman asleep against the booth door won't budge (Mouth only makes him snore in rhyme). Nudge the Coffee-Headed Man (on the pier with the Rookbys mornings, the Plaza otherwise): he pours a cup from his head and wakes him. Same mechanic wakes any sleeper in town (Tobias napping, a dozing Bureau-Crab, Lynn on her break) for one extra line each. | `T_NIGHT` + booth blocked; Coffee-Headed Man present (any morning) | `fisherman_awake`, `F_COFFEE` (repeatable wake) | H1 *"Somebody in town carries his own coffee."* | Coffee-Headed Man: *"Drink up. It's always fresh. I don't know how either."* |
| P2.195 | R1.01 surf | **[CEC idea v33; PROPOSAL]** **Ravenhill in the tide:** Barnaby Ravenhill stands waist-deep reading the Times; his sister Prudence begs him out *"before the tide comes up"*. He won't move until he's finished, and the tide floats his pages away. Solution (either): bring **today's Times** from the hawker and lay it on dry sand (he wades out to read it), **or** Revenant gust turns his page to the last one (*"Finished."*). The tide never drowns him: if ignored, it reaches his chest and he wades out at noon, grumbling (no fail state). | `W_PAPER_n` + Ravenhill present (tourist Days) | `ravenhill_saved`, `J.ravenhill_clipping` | H1 *"He'll go wherever the newspaper goes."* | Prudence: *"Barnaby! The tide! Barnaby, the obituaries can wait, you'll be in them!"* |
| P2.196 | R2.03 Market | **[CEC idea v33; PROPOSAL]** **Selling found things:** Market merchants buy or barter found items: seashells (Curio City, 1 for 2 shells), sea glass, bottle stoppers, frog-rain frogs (returned to the pond, the witch pays a Groten). Lynn's ledger tip: who pays best which Day. | Market open | `I.groten` | H1 *"Mrs. Crumb buys rope; Curio City buys shells; the witch buys frogs."* | Curio seller: *"Two spirals for a Groten. I'm practically a charity."* |
| P2.197 | R2.04 Plaza / R2.06 | **[CEC idea v33; PROPOSAL]** **Seeds for tokens; crows for Groten:** Cookie trades a sack of **birdseed** (`I.birdseed`, 3 feeds) for 4 `I.gha_token` (he plays Salvoltar after his shift). Feed the crows by the Plaza fountain on **3 different Days**; Old Hoodie's flock then leaves **1 Groten a Day** on the Watcher's bench (plus odd trinkets). The Market raven Ebenezer, fed once, brings dropped items back that the player lost (spare-item safety). | `I.gha_token` x4 (or 1 Groten at the coin machine) | `crows_taught`, daily `I.groten`, `F_EBENEZER` | H1 *"Feed the crows and they'll remember you. Crows always pay their debts."* | Cookie: *"Seed for tokens. Salvoltar says my fortune's coming. He's said it nine nights running."* |
| P2.198 | R2.04 Plaza | **[CEC idea v33; PROPOSAL]** **Ingrid's frights:** Ingrid has 3 frights (the cold draught = the Revenant; frog rain; the Coffee-Headed Man). For each, the Watcher (not the Revenant) tells her plainly what it was. Each named fright = one flower bed planted (Plaza, Pier 1, booth). Revenant Mouth before the first talk scares her off for the Day (she returns next Day, no lock). | `met_ingrid` | `ingrid_calm_n` (0–3), `J.ingrid_flowers` | H1 *"She's not afraid of ghosts. She's afraid of not knowing."* | Ingrid: *"Ach. So it was only a ghost. Eins, zwei, drei. Good. A ghost I can plant around."* |
| P2.199 | R2.13 Pier 2 end (high tide) | **[CEC idea v33; PROPOSAL]** **Little Rook fetches his owners:** after the pirate-ship wreck (H47), the town fears the creature. The Rookbys want to go home but won't swim. At high tide, walk them to the end of Pier 2 (both must be there; Coffee-Headed Man wakes the Major if he's napping): Little Rook surges up, scoops one in each tentacle, and swims off happily. Before he goes he drops what he took from the wrecked ship: the pirate's **brass ship's bell**, engraved *"CRATER 2728"* (an **alternative** to P2.190 for the Moon digits). | `W_TENTACLE` seen + `met_rookbys` + high tide | `rook_home`, `I.pirate_bell`, `J.moon_digits` (if not yet) | H1 *"The beast isn't hunting. It's looking for someone."* | Mrs. Rookby: *"He only wants his mother. Don't we all, Alaric."* |
| P2.200 | town (late Act 3) | **[CEC idea v33; PROPOSAL; Act 3 open]** **Ingrid plants the town:** once `ingrid_calm_n = 3` and Act 3 has begun, Ingrid plants marigolds and forget-me-nots wherever the Revenant has walked (Revenant path history). Purely visual, works with every ending; on the last Day she leaves a pot by the Pier 1 booth *"for the man on the telephone"*. | `ingrid_calm_n = 3` + `ACT_3` | `town_flowers`; headline H50 | — | Ingrid: *"Where the cold walked, now something grows. So."* |
| P2.205 | R1.01 beach booth → dead tree roots | **[CEC canon v33c; PROPOSAL]** **Mend the beach line (late game):** the Echoes left the cut ends in their dig (P2.12). Rummage's metal detector (P2.27, Watcher) finds the buried seaward end under the dead tree; Mrs. Crumb sells a coil of **copper telegraph wire** and twine (1 Groten each, P2.158); the Watcher twists and binds the ends (a plain splice, one action, no minigame). The TELLEFONE light comes on. If the player has no detector, the Echoes' dig trench still shows the end at low tide. | `P2.13` done + `moon_pirate_known` + `ACT_3` + `I.copper_wire` | `beach_line_live` | H1 *"The beach wire was cut, not stolen. Cut wire can be mended."* | Watcher: *"Two ends of the same line... waiting a long while, down in the dark, to touch again."* |
| P2.206 | R1.01 beach booth (night) | **[CEC canon v33c; PROPOSAL]** **The Moon rings TELLEFONE:** the first night after the splice, the beach booth rings by itself at midnight. The Pirate on the Moon, clear for once: calls on the beach line are **free for good** (he pays "the moon rate"), and he tells the Watcher what he sees from up there on Silversliver nights (feeds P2.207). Through the binoculars, his tiny booth's light blinks in answer. Headline H53. | `beach_line_live` + `T_NIGHT` | `moon_line_beach` (free calls), `J.moon_view` | — | Pirate: *"There ye are, matey, loud as a bosun! Now, about them silver ones..."* |
| P2.207 | R1.01 beach (Silversliver night) | **[CEC canon v33c; PROPOSAL; Act 3 open]** **Valiant and the silver ones:** with 2 of 3 clues (`J.valiant_silver_1` from P2.193, `J.moon_view` from P2.206, `J.silversliver_forecast` from Wren & Vane, P2.188), the journal links them: *"He came the dawn after a silver night. He waits for the next one."* On the forecast night, the Watcher finds Valiant on the sand facing the fog as the Silversliver passes over; he glows, salutes it, and it dips once. He admits only: *"They know I am here. That is enough, for now."* Why he came stays open. | 2 of {`J.valiant_silver_1`, `J.moon_view`, `J.silversliver_forecast`} + `W_SILVERSLIVER` | `valiant_silver_known`, `J.valiant_silver` | H1 *"Ask Wren and Vane when the silver ones come. Then watch the man in red."* | Valiant: *"You saw it dip. Good. Then I am not the only one who waits."* |
| P2.201 | R1.02 Pier 3 bench | **[CEC idea v33b; PROPOSAL]** **"What's the bright idea?"** Watch Tobias and the stranger (cutscene beat); the Watcher can then ask him what he wants. | `met_tobias` + Day | `met_nimbus`, `J.nimbus_wants` | H1 *"He's collecting something. Ask him what."* | Nimbus: *"I AM. I AM. I AM."* |
| P2.202 | wherever he walks (piers, Plaza) | **[CEC idea v33b; PROPOSAL]** **Give him a fact:** pick a journal entry from the Watcher's journal (dialogue choice). A right-type fact plays a picture in his cloud; a wrong one just makes the cloud rain a little (*"Rumour. Declined."*), no penalty, try again. | `met_nimbus` + any one fact from the 3 lists | `nimbus_fact_n` (+1, max 3) | H1 *"He only wants what you saw yourself."* | Nimbus: *"Item. A fact. Received with thanks."* |
| P2.203 | same | **[CEC idea v33b; PROPOSAL]** **What the cloud shows:** each accepted fact replays it with **one detail the player missed**: (1) a face: a second figure kneeling on a block in the background (foreshadow the Echoes' ring, P2.13); (2) a number: the cloud counts it out, then keeps going one digit (a free Moon-line call voucher, `moon_calls_n` −1); (3) a name: a procession carrying someone on a litter toward the lighthouse (Act 3 foreshadow, open). | `nimbus_fact_n` increments | `J.nimbus_vision_1..3` | — | Watcher: *"He gives it back to you... and there is always... one thing more in it than you remember."* |
| P2.204 | same | **[CEC idea v33b; PROPOSAL; Act 3 open]** **The eye:** after 3 facts, the cloud fills with the halftone eye, which looks at the Watcher. Nimbus bows, says *"Ledger closed,"* and walks off the end of Pier 3 into the fog (seen again only on fog nights). Headline H52. | `nimbus_fact_n = 3` | `nimbus_eye_seen`, `J.nimbus_ledger` | — | Watcher: *"It looked at me... the way the fog looks at the harbour. As though it remembered me... from somewhere beneath."* |
| P2.208 | R1.03 Pier Library | **[CEC idea v33d; PROPOSAL]** **Tobias returns it, the Watcher takes it:** after the bench beat, Tobias drops the book in the returns slot; Rowena stamps it and lends it straight to the Watcher (seen through the returns slot or by the Revenant). Ties CS.18 to a source. | `met_nimbus` (P2.201) or `book_recognized` (CS.18), either order | `watcher_book_borrowed`, `watcher_tally_n` starts | H1 *"Ask Rowena who has the soggy book now."* | Rowena: *"Due in a fortnight. He'll keep it a year. He always does."* |
| P2.209 | R1.03 overdue board | **[CEC idea v33d; PROPOSAL; running gag]** **The tally:** each Day the chalk tally under *"W. (Pier 3)"* goes up by 1 Groten; Bureau-Crabs leave a fresh overdue slip on his bench (P2.87 flavour). Looking at the board gives a new Rowena line at 5, 10, 25, 50 and 100. | `watcher_book_borrowed` | `watcher_tally_n` (+1/Day, display only) | — | Rowena (at 25): *"Twenty-five Groten. I could buy a new copy. I won't."* |
| P2.210 | R1.02 / R1.01 bench | **[CEC idea v33d; PROPOSAL; optional]** **Ask him about it:** at any tally, the Watcher explains (once per milestone). | `watcher_tally_n >= 5` | `J.watcher_book` | — | Watcher: *"I keep meaning to bring it back... and then the tide comes in, and the old man is still out there, with his fish... and I can't leave him alone."* |
| P2.211 | R1.03 | **[CEC idea v33d; PROPOSAL; optional payoff]** **Paying it (or not):** the player may pay off the tally with Groten crows bring (P2.197) or let it grow. Paid: Rowena stamps the slip *"FORGIVEN"* and lends it to him again the same day (it never leaves him). Unpaid: nothing happens; the tally keeps growing, purely for laughs. Headline H55 either way at 100. | `watcher_tally_n >= 5` + optional `I.groten` | `watcher_tally_forgiven` (optional) | — | Rowena: *"Paid. Stamped. Borrowed again. That's the whole of the law, dear."* |
| P2.212 | harbour master's board / Plaza | **[CEC approved v34; PROPOSAL]** **Thorne's ledger:** show Pages' memo to Mr Josiah Thorne after hearing who signs the fees | `I.pages_memo` + `heard_fee_signer` | `thorne_shaken`, `J.thorne_ledger` | — | Thorne: *"Entered in my hand. I don't remember writing them."* |
| P2.213 | harbour master's board | **[v34]** **Crates before ships:** compare 3 ship dates on the board vs the ledger (in place, no outside knowledge) → Thorne hands over a duplicate page | `thorne_shaken` + board read (P2.165) | `J.ledger_before_ships`, `I.thorne_page`, H57 | — |  |
| P2.214 | R2.14 Alley / Woods edge / R2.01 booth | **[v34]** **Elsie's moon shells:** 3 missing shells, signposted ("where the lamp won't light", "where the trees listen", "where the phone sleeps") | `elsie_quest` | `I.moon_shells_7` | — |  |
| P2.215 | R1.01 surf, night | **[v34; Act 3 open]** **The Pale Child comes ashore:** Elsie gives her the shells; she is never explained | `I.moon_shells_7` + night | `J.pale_child_moon`, H58 | — |  |
| P2.216 | R2.04 Plaza / Times door | **[v34]** **The cut column:** Pip's scraps + Thorne's page complete Augusta Jay's trimmed column | `heard_jay_scraps` + `I.thorne_page` | `jay_column_whole`, `J.cut_column` | — |  |
| P2.217 | R2.10a radio, night | **[v34]** **On air:** Augusta reads the column over Vane's radio; reprinted next day | `jay_column_whole` + radio on (P2.163) | H59 | — | Vane: *"...Somebody's brave tonight."* |
| P2.218 | R1.02 Pier 3 / radio | **[v34]** **Quarter past nine:** tune Vane's radio to 0915 (new channel, unused) so the Merriweathers' waltz can finish | `heard_0915` | `radio_0915`, `J.merriweather_waltz` | — |  |
| P2.219 | R1.02 Pier 3, fog night | **[v34; Act 3 open]** **The last bow:** the couple fade; dance card left; the Grey Fedora tips his hat and leaves a hatband stitched *"Later."* | `radio_0915` + fog night | `I.dance_card`, `I.fedora_band`, H56 | — |  |
| P2.220 | R2.08 Whale belly | **[CEC approved v35]** **The baton, early:** `F_DUAL` (free switching) now arrives right after meeting Rummage (P2.21). P2.68 stays as "The baton, part two" (no new flag if `F_DUAL` set); charts treat P2.68 as satisfied by `F_DUAL` or `I.lighthouse_key`. See Act 3 / v35 amendment section | P2.21 completed (`W_WHALE`) | `F_DUAL`, CS.29 | — | Watcher: *"...Walk where I cannot. I will stand where you cannot."* |
| P2.221 | R1.0x Times (`int_times`) → Tavern | **[CEC approved v36]** **Borrowing the wire:** Magdalene Corvus (met, P2.53): *"A spirit box hears them, sir. A key lets them answer. The Times has the only wire in town."* The unseen editor (slot): *"We lend the wire for news, sir. Bring me news."* Either one accepted tip in the Tips box (P2.115) OR Augusta Jay vouches (v34). Editor: *"Received. One telegraph, on loan. Return it with a story, or don't return at all."* The Watcher carries the set (body; the Revenant cannot) to Magdalene's Tavern table. Morse chart pasted in the case lid; second copy in the Pier Library almanack | P2.53 + (`tip_n_posted` OR `augusta_met`) | `I.telegraph_set`, `I.morse_card`, `F_TELEGRAPH` | Optional return to the Times → H61 |
| P2.222 | Tavern, Magdalene's table | **[CEC approved v36; M1]** **The Revenant taps back:** Magdalene asks if anyone is here. As the Revenant, nudge the key: short = dot, held = dash. Spell any 3-letter journal word (e.g. ROW, KEY); chart on screen. She believes | `F_TELEGRAPH` + Revenant | `F_CORVUS_ALLY` (earlier route) | — |
| P2.223 | Lawn chair (Here's A Sleeper) | **[CEC approved v36; M2]** **The sleeper's snore:** Magdalene wires the Times sounder by the lawn-chair snorer; long and short breaths click as Morse. Read against the chart: 4 digits = a new channel on Vane's radio (digits set at implementation; must not collide with existing channels) | `F_TELEGRAPH` | `radio_sleeper` channel | — |
| P2.224 | R1.02 Pier 1 planks | **[CEC approved v36]** **The depot rumour + sweep:** an old man: *"Pier was a train depot once. The old rails ran under the planks."* A woman: *"Something's buried. Where the sand sounds hollow."* Sweep the Pier 1 plank line with Rummage's metal detector (P2.27): beeps follow buried rails to a sand-choked iron hatch and a brass plate **GREY HARBOUR HALT · WAITING ROOM · KEEP SHUT**. Before `F_DUAL`, the Revenant points at the beep spot | P2.27 detector | `I.halt_plate`, `depot_hatch_found` | — |
| P2.225 | R2.08 Whale belly | **[CEC approved v36]** **A red kipper:** show Rummage the plate. He collects unique objects (canon) and trades the canon brass key (tag *"what door kept shut"*, Ep429) for it. Still not the lighthouse key (canon stands) | `I.halt_plate` | `I.depot_key` (the brass key) | — |
| P2.226 | R2.16 Grey Harbour Halt | **[CEC approved v36]** **The waiting room:** the Watcher lifts the hatch (body); the key opens the door. Optional, no ending needs it. Contents in R2.16 | `I.depot_key` + `depot_hatch_found` | `W_HALT`, journal page | Act 3 night variant |
| P2.227 | R2.14s (Carrion Row) | **[CEC approved v37]** **The Carrion Crow:** the store's sign (see R2.14s-note). Mrs. Crumb adds `I.birdseed` at 1 Groten (second renewable source; Cookie's token trade, P2.197, stays). Crumb: *"Seed's a Groten. The crow on the sign gets his free. He's never paid. He says he's family."* | P2.158 | `I.birdseed` | — |
| P2.228 | town | **[CEC approved v37]** **Corvid kinship:** `corvid_kin` 0–5, diegetic, starts after `crows_taught`. Kind (+1, max once per Day): feeding, returning a fallen fledgling, freeing a crow from twine. Mean (−1): scattering a fed flock with the Revenant's cold draught; taking a trinket from Old Hoodie's roost. Feedback: 1 crow on a nearby roof per point; bench gifts (button, sea-glass, bent pin, Groten). Kin 4+: caws warn of a Bureau crab inspector or PSY-CORP clinician; the flock mobs a pickpocket. Kin 0 after a mean act: comedic harassment (they pinch the Watcher's hat, one feed returns it; caw at the Revenant). No fail state; one feed always lifts kin +1 | `crows_taught` (P2.197) | `corvid_kin` | — |
| P2.229 | R2.04 Plaza fountain | **[CEC approved v37]** **Seed scatter I, the clinicians:** two PSY-CORP clinicians stand over a page blown off Professor Pages' stack (CS.15) and won't budge. Hints: Cookie *"Clinicians hate birds. Scatter and step back."*; clinician bark *"Mind the crows, they bite."* Use `I.birdseed` on the cobbles (kin 0: one crow peeks and leaves; Revenant: *"They don't know you yet."*). ~20 s later the flock swoops, the clinicians flee, clipboards over heads. The page: *Observation 75, page 4: Subject W. does not cast a shadow at noon. Recommend: ask the crows.* | `I.birdseed` + `corvid_kin` ≥1 | `J.pages_page4`; H62 | — |
| P2.230 | R2.08 Whale belly → R2.04 | **[CEC approved v37]** **Twenty years without a flower:** Rummage: *"Twenty years in a whale. I've not smelled a flower in twenty years. Fish, brass polish, and regret."* Ingrid (`ingrid_calm_n` ≥1): *"Ach, a man inside a fish needs Lavendel. So."* | `ingrid_calm_n` ≥1 | `I.posy` (1 per Day, renewable) | — |
| P2.231 | R2.04 Plaza | **[CEC approved v37]** **Ingrid's cart days:** from her first named fright, on cart Days Ingrid sets out buckets by the Arcade; Plaza barks in sight swap to a lifted pool (DIALOGUE §1.56). P2.200 unchanged (the big Act 3 version) | `ingrid_calm_n` ≥1 | `ingrid_cart_day` | — |
| P2.232 | R2.08 | **[CEC approved v37]** **Posy for Rummage:** the sweet-pea garland memory (DIALOGUE §1.56); journal note toward the stolen ship (P2.21) | `I.posy` | `J.rummage_garland` | — |
| P2.233 | R2.14s | **[CEC approved v37]** **Posy for Mrs. Crumb:** marigolds, logged in *The Magpie Book*; repaid once with a free birdseed sack + a hint to the furthest open thread (reuses Lynn's hint table) | `I.posy` | `I.birdseed`, hint | — |
| P2.234 | town (night) | **[CEC approved v37]** **Posy for Mr. Corbie:** he names what he swept up last night: an object clue for one open puzzle (reuses the hint table). Optional 4th: forget-me-nots for Widow Ravensworth (Act 3, flavour; her black rose stays her own flower) | `I.posy` | hint; `widow_forgetmenot` | — |
| P2.235 | R1.01 tideline | **[CEC approved v37]** **Nevermore stranded (seed scatter II):** morning after a storm Day, a big squid lies on the tideline, tide far out; tourists and Kit Jackdaw ring her with Polaroids. Hint bark: *"Shoo those crows off my picnic!"* Scatter `I.birdseed` by the crowd; ~20 s later the flock swoops, the tourists flee, Polaroids over their heads | `I.birdseed` + `corvid_kin` ≥1 + storm Day | `squid_reachable` | — |
| P2.236 | R1.01 | **[CEC approved v37]** **Back to sea:** she dulls (Revenant: *"She's drying out. The sea is a long way off."*). Crumb lends a bait bucket free (`I.bait_bucket`); the Watcher douses her 3 times (she never worsens past pale). **Featured route, the Surfers' longboard:** the Revenant fetches the Sasquatch Surfers from the night fire (P2.159); they carry her out on their longest longboard and tip her in on Big Dune's count of three (DIALOGUE §1.56). Hint if not met: *"There's a fire on the beach at night. Big folk. Strong arms."* **Fallbacks:** (a) evening high tide + `I.rope` (1 Groten), the Watcher hauls; (b) `I.walrus_whistle`, Sir Reginald nudges her in | `squid_reachable` + 3 douses + (`met_surfers` OR `I.rope` + high tide OR `I.walrus_whistle`) | `squid_freed` (+ `surfers_squid`); H63 | — |
| P2.237 | Pier 2 end; P3.11b | **[CEC approved v37]** **She remembers:** once a Day a shell or sea-glass waits on the Pier 2 end (renewable trade-in). On the procession night one great arm steadies the rowboat (P3.11b). Flavour, no gate | `squid_freed` | daily gift | — |
| P2.238 | R2.05 Arcade | **[CEC approved v38]** **Salvoltar's slips:** first slip stays canon ("WHAT THE SEA SWALLOWS, IT KEEPS IN A CABINET."); after it each 2-Groten fortune (P2.07) draws one of 10 slips, most pointing at a puzzle (DIALOGUE_LORE §1.57) | P2.07 done once | `I.fortune_ticket` (slip text varies) | — |
| P2.239 | R2.05 Arcade | **[CEC approved v38]** **Machines and ticket tiers** (canon rate kept: 1 Groten = 4 GHA Tokens, 1 token a play, §3.4). Skee-ball <100:2 · 100–250:5 · 250–400:8 · 400+:10. Pinball <5k:3 · 5–15k:7 · 15–30k:11 · 30k+:15. NEW Ring the Bell (hold/release in the green band, 3 swings; low 1 · mid 4 · high 7 · BELL 10; Watcher only, Revenant energy rule). NEW Tin Gulls (cork gun, 20 shots; 0–5:2 · 6–10:5 · 11–15:8 · 16+:12, golden gull +3). NEW The Kraken Claw (2-axis move, one drop; prize under the claw, miss pays 1 ticket; P2.248). NEW Sea-Horse Derby (ball-roll race vs 3 rivals; 4th 2 · 3rd 4 · 2nd 7 · 1st 12). Mutoscopes look-only. Every game has "Let the machine play" (2–3 tickets); nothing required sits behind a score. **No grind:** Dorcas's daily errand pays 5 tickets; 1–3 dropped tickets lie under the machines each Day | `I.gha_token` | tickets | — |
| P2.240 | R2.05 counter | **[CEC approved v38]** **Miss Dorcas Pica**, the canon ticket-counter clerk named (change-booth cashier stays unnamed). Pica = magpie; brisk Cockney, counts aloud, loves a shiny thing (§1.57). Prize shelf additions: tin gull whistle 12 (`I.prize_gullwhistle`, calls Old Hoodie's flock without seed once per Day; alt for P2.229/P2.235), celluloid magnifier 18 (`I.prize_magnifier`, reads Pelican Mailman letters and a crab note), paper Salvoltar mask 22 (`I.prize_mask`, one free Ambrose favour, P2.52), birdseed 8 (`I.birdseed`, third source), **silver locket 120** (`I.locket`). Canon shelf unchanged | tickets | prizes | — |
| P2.241 | R2.06 Tavern → R2.05 | **[CEC approved v38]** **The lost locket:** Day 1 Vespera Thoms: "Dropped my gran's locket on the Plaza. Silver, with a hinge." Old Hoodie took it and swapped it with Dorcas for a button; top shelf, 120 tickets (≈3 casual Days or 1 good Day). Hints: Salvoltar slip 4, Dorcas, the Revenant | 120 tickets | `I.locket` | — |
| P2.242 | R2.06 | **[CEC approved v38]** **Returning it:** inside, a tintype of her gran behind the bar of the old TAVERN (the Arcade building, canon sign): "the best bottle was under the third board from the till." Vespera's grog free from then on | `I.locket` | `locket_returned` | — |
| P2.243 | R2.05 | **[CEC approved v38]** **The third board** from Dorcas's counter is loose: Gran's dusty bottle (gift for Rummage or Brandy) and a **tavern ledger page**: a second, optional clue route to the Tavern safe (v28; existing solution unchanged). H64 | `locket_returned` | `I.gran_bottle`, `I.gran_ledger_page` | — |
| P2.244 | R2.05 | **[CEC approved v38]** **Groten spot:** under the Arcade coin machine, 1/Day (Mordecai Crowley nearby) | — | 1 Groten | — |
| P2.245 | R2.04 Plaza | **[CEC approved v38]** **Groten spot:** fountain wish-coin, 1/Day (Cookie; clinicians, P2.229) | — | 1 Groten | — |
| P2.246 | R2.14s Carrion Row | **[CEC approved v38]** **Groten spot:** Carrion Row gutter, 1/Day at night (Mr. Corbie sweeping; P2.234 posy hint) | `T_NIGHT_n` | 1 Groten | — |
| P2.247 | R2.06/Times | **[CEC approved v38]** **Groten spot:** Times Tips box reward, 1 per printed tip (Augusta Jay; P2.115, P2.221). With P2.244–246 the daily Groten cap rises from 3 to up to 7, so overspending never dead-ends | `tip_n_posted` | 1 Groten | — |
| P2.248 | R2.05 | **[CEC approved v38]** **The Kraken Claw, fair odds:** a well-aimed grab holds 1 time in 3; any prize guaranteed by the 3rd grab at it (hidden miss counter per prize). Specials in the back corner need a tidy drop, same guarantee; each special stocked once and restocked if lost. A miss pays 1 ticket | `I.gha_token` | claw prize | — |
| P2.249 | R2.05 → town | **[CEC approved v38]** **Plushes:** `I.plush_raven` on Old Hoodie's Carrion Row roost: one-time `corvid_kin` +1, the flock adopts it (appears on the sign). `I.plush_octopus` to Rowena: waives one late fine (cap holds). `I.plush_whale` to Rummage: one free trinket | claw | kin +1 / fine waived / trinket | — |
| P2.250 | Pier 2 end | **[CEC approved v38]** **Silver kelp** (`I.silver_kelp`, glows faintly): toss in after `squid_freed`; Nevermore leaves a pearl (`I.pearl`, sells 3 Groten). Alternatives: Sir Reginald perks up; Ingrid plants one extra bed | claw + `squid_freed` | `I.pearl` | — |
| P2.251 | Pier 3 | **[CEC approved v38]** **Message in a bottle** (`I.old_bottle`, old green glass, NOT a PSY-CORP bottle): the Merriweathers' note (§1.57); show it to the waltzing couple for a new line and an extra hint for radio 0915 (P2.218). Their first names, Albert and E., are new (add-only) | claw | `J.merriweather_note` | — |
| P2.252 | R2.06 Tavern | **[CEC approved v38]** **Old Crowther can't dream** (canon regular, v34): Lief barks from Act 2 Day 1; give `I.dream_helmet` (PSY-CORP brass skullcap, dial SLEEP / DREAM / RECORD) | claw | `crowther_helmet` | — |
| P2.253 | R2.06 | **[CEC approved v38]** **What he dreamt** (next meeting): Pages moved Thorne's pen to sign the crates; explains P2.212 ("Entered in my hand"). Names no Employer | `crowther_helmet` + next meeting | `J.crowther_dream` | — |
| P2.254 | harbour office | **[CEC approved v38]** **Thorne's slate** (`I.slate_board`): he writes a list (§1.57); next Day two items ticked, the third done while you watch | claw | `thorne_list` | — |
| P2.255 | harbour office | **[CEC approved v38]** **The plan cabinet:** lends `I.pier_plan` (1840s survey, old depot rails under Pier 1): a second route to the Halt hatch (P2.224), no detector needed. With `J.crowther_dream`, Act 3 flavour line | `thorne_list` + next Day | `I.pier_plan` | — |
| P2.256 | R2.14s Carrion Row (night) | **[CEC approved v39]** **The bowing:** on `T_NIGHT_n` Hooded Echoes crossing Carrion Row bow to Old Hoodie's roost. Corbie: "They do that. Manners, I suppose." Revenant: "They bow... to a bird." The count-keeper (P2.78) gains a fragment: "...the grey one carries..." | `T_NIGHT_n` | `seen_bowing` | — |
| P2.257 | R2.14s roost → R2.10a | **[CEC approved v39]** **The dropped note:** at `corvid_kin` ≥2 a curl of paper under the roost in the Echoes' figures (2-3-0-3, P2.113); Vane reads it (old messenger's note; crows carried before the wire). It moves the night's dig: a hint for P2.114 | `corvid_kin` ≥2 | `J.hoodie_messenger` | — |
| P2.258 | Carrion Row (robe) | **[CEC approved v39]** **Clue, the robe (P2.100):** robed, Echoes passing murmur "Elder" toward the steps. Kaye: "Not me, son. Mistook." | `robe_worn` | `clue_elder_robe` | — |
| P2.259 | Carrion Row, next Day | **[CEC approved v39]** **Clue, the empty steps (P2.114):** on the wrong-beach night Kaye's steps and the roost are empty; next Day sand in his cuffs: "Walked the shore. Old men do." | P2.114 night | `clue_empty_steps` | — |
| P2.260 | R1.01 booth (night) | **[CEC approved v39]** **Clue, the Midnight Caller:** "...the grey one's late. The Elder will want it in his hand." Mood only | Thread C booth | `clue_caller_elder` | — |
| P2.261 | Carrion Row (night) | **[CEC approved v39]** **The tell:** at `corvid_kin` ≥4 Old Hoodie drops the night's folded order (sealed with his white feather) at the Watcher's feet. Low-kin route: `J.hoodie_messenger` + any 2 of P2.258–260, wait on the steps at night and see the hand-off. Either route; no soft-lock | kin ≥4 OR (messenger + 2 clues) | `I.echo_order` | — |
| P2.262 | Carrion Row steps | **[CEC approved v39]** **Confronting Abel Kaye:** he takes his hood down: "Forty year I've led 'em... I hand on what the table gives. I don't ask whose table." On who the Professor answers to: "Ask the crow. He don't know either." (unanswered). H66 | `I.echo_order` | `J.kaye_elder`, H66 | — |
| P2.263 | Carrion Row steps | **[CEC approved v39]** **The rope debt (motive):** years ago a rope Kaye made failed and a woman was lost at sea (revealed late, P3.21). The table promised the nightly digging would bring back what the sea took; he dulls the guilt with Liquid Lief (Thorne's forgetting). Old Hoodie stays because he fed the crows through the bad years. Confession §1.58 | `J.kaye_elder` + talk | `J.kaye_rope` | — |
| P2.264 | Carrion Row | **[CEC approved v39]** **Widow clue 1:** Kaye won't look at the black rose: "Put that away, sir. Roses and rope, I've had enough of both." | `I.black_rose` | — | — |
| P2.265 | journal | **[CEC approved v39]** **Widow clue 2:** the black rose's journal tide time (canon payoff) is the hour the Echoes start digging each night; noted, never explained | `I.black_rose` + P2.256 | `J.rose_tide_dig` | — |
| P2.266 | R2.09 Lighthouse Beach (dusk) | **[CEC approved v39]** **Widow clue 3:** a frayed end of tarred rope tied round the rose's stem: "It held. Until it didn't. Ropes are like promises, sir." | dusk + Widow met | — | — |
| P2.267 | Carrion Row (dusk) | **[CEC approved v39]** **Widow clue 4:** at `corvid_kin` ≥3 Old Hoodie drops a black rose petal on Kaye's step; he pockets it without a word | `corvid_kin` ≥3 | — | — |
| P2.268 | R2.04 Plaza (Day 1–2) | **[CEC approved v40]** **Mister's flask:** the Coffee-Headed Man (canon: no name, answers to "Mister") fills a dented tin vacuum flask (a Dewar's flask) from his head, unasked: "Somebody'll want it tonight." Keeps hot till dawn; refilled any Day | Plaza, Day | `I.coffee_flask` | — |
| P2.269 | R1.01 Surfers' fire (night) | **[CEC approved v40]** **Tiny is done in:** if `squid_freed`, he paddled Nevermore round the point all night; otherwise he stayed up stamping the Echoes' digging back out from under the fire. "Coffman" is only the Surfers' nickname for Mister | `met_surfers` + `T_NIGHT_n` | `tiny_tired` | — |
| P2.270 | R1.01 | **[CEC approved v40]** **Coffee for Tiny:** give the flask; he perks up and hands over the "where the trees listen" moon shell (one of Elsie's 3 missing, P2.214), saving the Woods-edge trip. H67 | `I.coffee_flask` + `tiny_tired` | `tiny_perked`, shell toward `I.moon_shells_7` | — |
| P2.271 | R1.01 → Woods | **[CEC approved v40]** **No coffee, no soft-lock:** Tiny mopes into the Woods; the shell stays at its canon Woods-edge spot and P2.214 is unchanged | `tiny_tired`, no flask | — | — |
| P2.272 | town | **[CEC approved v40]** **Extra lines** (§1.59) | — | — | — |
| P2.273 | R2.14 Alley | **[CEC approved v40]** **A Hundred Eyes (the Alley's one scare):** first night visit to the Alley with `corvid_kin` ≥ 1. Dozens of glowing eyes open in the crates and the music goes silent; then Old Hoodie's whole flock caws at once and bursts up past the lamps. Old Hoodie lands, bows, and drops a button or 1 Groten; `corvid_kin` +1 (outside the once-per-Day cap). One-time (`J.hundred_eyes`); never needed for progress; no soft-lock (with kin 0 nothing happens) (§1.59 :hundred_eyes) | `corvid_kin` ≥ 1, night, first visit | `J.hundred_eyes`, button or Groten, kin +1 | AU.R2.14 cue |
| P2.274 | R2.05 counter → R2.05 | **[CEC approved 2026-11-01]** **Mordecai's mask:** Mordecai Crowley (P2.52) longs for the paper Salvoltar mask on Dorcas Pica's shelf (`I.prize_mask`, 22 tickets, P2.240), sure it would let Salvoltar "see him back"; every token goes into Salvoltar, so he never saves the tickets. Redeem the mask and give it to him: his free favour is the stolen pirate ship's new name and mooring, early. Not a Kraken Claw prize. | `I.prize_mask` (22 `I.gha_ticket`, P2.240/P2.51) | `J.rummage_ship` early (P2.52 favour 1, no tokens) | — |
| P2.275 | R2.05 counter | **[CEC approved 2026-11-01]** **Dorcas's new stock** (adds to P2.240's shelf; P2.240 text unchanged): rubber squid 5, bag of PSY-CORP Jelly Joys 6 (3 `I.jelly_joy`, restocks), souvenir shell "A Present from Grey Harbour" 9, MEAT Clown whistle 10, Finkman's Wonder Kazoo 15, tide-proof pouch 30 (`I.tide_pouch`, +1 slot, P2.51). Live in code: redemption, shelf display, Jelly Joy count, pouch flag | tickets (P2.51) | prizes | — |
| P2.276 | R2.03 Market | **[CEC approved 2026-11-01; NOT BUILT]** **Rubber squid for nuggets:** show the rubber squid to the MEAT Clown on Market Day (P2.31) and he hands over `I.meat_nuggets` free (the P2.08 alternative); the MEAT Clown whistle (P2.51) calls him. TODO: needs Market Day + MEAT Clown | rubber squid, `W_MARKET_DAY` | `I.meat_nuggets` | — |
| P2.277 | R2.04 Plaza | **[CEC approved 2026-11-01; NOT BUILT]** **Souvenir shell for Ebenezer:** leave the shell on the Plaza bench and Ebenezer, the Market raven (P2.197), brings back one lost item early. Adds to P2.197, doesn't change it. TODO: needs Ebenezer | souvenir shell | a lost item back | — |
| P2.278 | R2.03 (Finkman) | **[NOT BUILT]** **Kazoo back to Finkman:** P2.51's Wonder Kazoo trade (bonus Bottle of Laughter, alt for P2.34), now buyable at Dorcas (P2.275). TODO: needs Finkman + Bottle of Laughter. Jelly Joy uses (P1.04, P2.03, P2.11, P2.34) also wait on their puzzles; the pouch's +1 slot waits on an inventory cap | Wonder Kazoo | `I.bottle_of_laughter` | — |
| AU.R2.14 | R2.14 Alley | **[CEC approved v40]** **Alley ambient (audio note for the Watcher bot):** slow loop (~60 bpm, 90–120 s, no clear downbeat): glass harmonica or bowed saw, muted cello pedal, distant harmonium with one sticking reed, a 3-note music box that stops; drips, gas hiss, loose shutter, mixed under footsteps. Stingers every 40–90 s at random, never two in a row, never paying off (bass pluck, latch that lifts but doesn't open, music box restarting a bar late, a breath in the strings, one caw). Rare tie-ins (flavour): Jory's glass eye at the dead lamp drops the bed for a 3 s low choir; under the dead lamp the stuck reed sounds alone; Echoes near add a faint shovel-scrape; procession night, when the 41st lamp lights, the loop resolves to a major chord and the music box finishes. Revenant: high-passed bed, stingers at half rate. **Exactly one real scare: 'A Hundred Eyes'** (P2.273; CEC pick v40). Cue: the bed drops to silence for two bars, a single low harmonium note, then a hundred caws at once as a sting, which breaks into the music box playing a jaunty bar. Never needed to solve anything | — | — | — |
**v38 Arcade chart [CEC approved v38]:**
```
P2.239 | I.gha_token | tickets
P2.241 | 120 tickets | I.locket
P2.242 | I.locket | locket_returned
P2.243 | locket_returned | I.gran_ledger_page (safe clue 2)
P2.248 | I.gha_token | claw prize (3rd grab guaranteed)
P2.250 | I.silver_kelp + squid_freed | I.pearl
P2.251 | I.old_bottle | J.merriweather_note
P2.253 | crowther_helmet + next meeting | J.crowther_dream
P2.255 | thorne_list + next Day | I.pier_plan (Halt route 2)
```

**v33 (Inspira; CEC approved 2026-10-23) notes:**
**Canon reconciliations (no edits, only notes):**
- **[CEC canon v33c]** The purple Jelly Joy gumball machine **is** the bubblegum jar on Brandy's bar (P2.152): a purple-capped glass jar of wrapped Jelly Joys, 1 Groten a twist, the endless `I.jelly_joy` source.
- The Tavern chef = **Cookie Grout** (canon). His Salvoltar habit is new flavour, consistent with Salvoltar's canon price (2 Groten / 8 `I.gha_token`, P2.07).
- **[CEC canon v33c]** Early Moon calls go through the working **Pier 1 dial-out booth (R2.01)**. The late-game moment is the **reconnected beach booth (R1.01, TELLEFONE)**: the wire the Echoes found cut (P2.12–P2.13) is spliced in P2.205, and the Pirate rings it himself (P2.206). The Moon number never collides with 2-3-0-3 or the lamp number.
- **[CEC canon v33c]** Valiant's arrival is tied to **Silversliver nights** (`W_SILVERSLIVER`); clues are planted early, the connection is learned late (P2.207). Why he came stays Act 3 open.
- **[CEC approved v33c]** New names (Terrific Lynn's nickname history, Major Alaric & Mrs. Hester Rookby, Little Rook, Barnaby & Prudence Ravenhill, Old Hoodie, Ebenezer) and the Moon number **2-7-2-8 / CRATER** are approved.
- The Pirate on the Moon is new to the docs (refs: tripo-refs/pirate-on-the-moon 05–08). His moon booth has no ref yet; drafted to match the R1.01 booth (TELLEFONE sign).

**Soft-lock check:** the Moon line is optional hints only; the beach splice has two ways to find the wire end and needs only 1 Groten; P2.207 needs any 2 of 3 clues. Its digits have two sources (P2.190, P2.199). Groten have 4 renewable sources (Valiant 3/Day, Market, crows 1/Day, plus canon P2.06 Victrola tip), so the 1-Groten calls are never out of reach. Ravenhill can't drown. Ingrid returns daily. No timers fail.

**Soft-lock check:** each list has 2–3 qualifying facts from separate threads; wrong answers cost nothing; he's optional.

**The gag:** the Watcher never quite returns it. A **tally** grows on Rowena's overdue board, 1 Groten a Day. **Not a fail state:** the player's late chain (P2.82, cap 5 Groten) is untouched; the Watcher's tally is his own, **chalked but never collected** (Rowena: *"Capped at five. I keep counting for the pleasure of it."*). Any payoff is optional.

**v33 characters:**
#### Terrific Lynn (Tavern, R2.06) [CEC canon 2026-10-23]
- Norwegian, about 35; serves tables and washes up at the Grey Harbour Tavern beside Vespera and Brandy.
- Blonde bob, freckles, cream blouse with lace collar, dark skirt, apron with an embroidered pocket (a red-and-blue rosemaling flower; she keeps a twist of Jelly Joys in it).
- Since she started on the Jelly Joys from the purple gumball machine she is sunny, quick and loud, and nobody remembers why she was ever called "Terrible Lynn" first (egg).
- Voice: bright, run-on, Norwegian turns of phrase ("Uff da!", "Ja, ja", "you know, the one with the face like a wet Sunday"), always "Mister Watcher".
- **Hint source:** she repeats stories overheard from customers. Each Day she has one "story" keyed to the player's furthest open thread (least-resistance hint, never the answer, always where to look).
- Hook: her happiness is the softest Jelly Joy tell in town (her Jelly Joys come from the purple-capped jar on Brandy's bar, P2.152). No puzzle takes it from her.
- Puzzle hooks: P2.189 (first Moon clue), P2.196 (Groten ledger tips), Day stories table (§1.41).

#### Valiant (wanders; first seen R1.01 beach at dawn) [CEC canon 2026-10-23]
- An extraterrestrial who simply turns up one morning; nobody, including Valiant, will say why.
- Light-blue, faintly glowing skin with starry sparkles (01_faces_starry_skin.jpg), long silver-white hair, pale blue eyes; red military tunic with gold embroidery, epaulettes and belt, red trousers, gold boots.
- Voice: formal parade-ground English learned from the wrong book ("I salute your harbour. Kindly direct me to its commander."), no contractions, takes every idiom literally.
- Believes seashells are the local coin and Groten are "decorative". He will **buy shells for Groten** (P2.193), which is how he learns; the town finds this hilarious.
- **Silversliver tie [CEC canon v33c]:** he was first seen the dawn after a `W_SILVERSLIVER` night, and on every Silversliver night he glows brighter and stands on the beach facing the fog. Early clues (P2.193 lines, eggs, H48 date) are planted; the player connects them in P2.207. Why he came, and whether he stays, are Act 3 open.
- Puzzle hooks: P2.193 (shell buyer), P2.199 (the moon line: he alone is not surprised to hear a voice from the Moon), P2.207 (Silversliver reveal).

#### Ingrid (florist; arrives R2.04 Plaza, cart by the Arcade) [CEC canon 2026-10-23]
- German, late 20s, newly arrived by ferry with a flower cart; braids pinned in a crown, apron, sleeves rolled (refs ingrid-florist/01–08, marigolds).
- Startled by everything: frog rain, the Revenant's draught, a man with a coffee mug for a head. Drops her basket at least once a Day.
- Voice: precise, a little stiff, German interjections ("Ach!", "Mein Gott", "So."), names every flower in Latin and German, counts to calm herself ("eins, zwei, drei").
- Grows braver as the player helps her name what scared her; each named fright becomes a flower bed.
- **v34 amendment [Arthur via CEC]:** her hair changes from day to day: some Days long loose double braids, some Days a braided crown. Also glasses, freckles, a grey Nordic sweater, a navy pinafore and yellow flowers. (The v33 line above stands; this adds to it.)
- Near the end of Act 3 she plants marigolds and forget-me-nots around town where ghosts have walked (P2.200), which is the visible "healing" of the town whatever ending is chosen.
- Puzzle hooks: P2.197–P2.198, P2.200.

#### The Pirate on the Moon (moon crater; voice on the Moon line) [CEC canon 2026-10-23]
- A castaway pirate whose galleon crashed into a moon crater; a tiny campfire and a little phone booth stand beside the wreck (Watcher's binoculars at full moon).
- Long grey patched coat, teal bandana, gold hoop, tricorn when he remembers it.
- Voice: old-sea Cornish rumble, rhymes "luv" and "matey", homesick, generous with hints, hungry for gossip ("Tell us the news, I've only got craters to talk to").
- He is the **hint voice** of the phone line; the reveal (P2.192) is that the friendly operator-voice was him all along.
- Never says how he got up there (Act 3 open; ties to Silversliver and Valiant only by rumour).

#### New minor NPCs (corvid names) [CEC approved v33c]
- **Major Alaric Rookby** (pith helmet, khaki, monocle) and **Mrs. Hester Rookby** (older, grey dress, umbrella): owners of the sea creature, seen with the Coffee-Headed Man (ref coffee-head-man/02, sea-creature-puppy/05).
- **Little Rook**: their giant grey sea creature (round shark-toothed face, small dorsal horn, octopus tentacles); wrecked a pirate ship; a puppy at heart.
- **Mr. Barnaby Ravenhill**: the newspaper-addicted man, waist-deep in the surf reading. **Miss Prudence Ravenhill**: his sister on the sand, begging.
- **The Coffee-Headed Man**: no name given (he answers to "Mister" and pours); keep as described in the ref.
- Town crows: a flock led by an old crow the children call **Old Hoodie** (a hooded crow, one white feather; roosts on Carrion Row) and a raven called **Ebenezer** (the Market raven).

---

**Mr. Nimbus (v33b/d):**
#### Bio
- A tall, rigid gentleman in black: suit, buttoned waistcoat, high white collar, bow tie, gloves, thin cane. Where his head should be, a white **thought cloud**.
- He walks the piers asking for **information**: not gossip, *facts*. When given one, it forms inside his cloud like a picture-show thrown on fog (stick-figure scenes, then the great staring eye).
- **The cloud [CEC v33d]:** thick and solid-white, like a schoolroom board you could chalk on; but when a picture forms it **breaks into dots**, stutters like a magic-lantern slide caught in the gate, and its edges smoke off into fog. Townsfolk describe it in their own terms: Lynn, *"like snow on a window, but it moves!"*; Cookie, *"like milk going off, in pictures"*; children, *"a slate that draws itself."*
- He answers to nothing but **"I AM."** Townsfolk call him **Mr. Nimbus** **[CEC approved v33d]** (the children's name for him).
- Voice: deep, echoing, formal, Victorian lecture-hall diction; speaks in definitions and ledgers ("Item. A fact. Received with thanks."). Says "I AM" three times when he has nothing to say.
- He collects; he does not explain. What he is, and whose eye fills his cloud, stays a **mystery** (Act 3 open). **[CEC v33d]** The eye is **never** tied to PSY-CORP.
- Archetype (corvid ref §II): a cousin of the *Night Workers & Window Watchers*, a collector of what is so; his visions use the *Eyes in Pairs* and *Gathering Shadow* symbols (the eye forms from two dots; the fog-edges move like a flock).

#### Canon fit (additions only)
- **The bench beat [CEC canon v33d]** (ref video) = **Tobias** on the Pier 3 bench reading the **Pier Library's** soggy copy of *The Old Man and the Sea* (EGGS R1.02, Ep37). Tobias asks "What's the bright idea?" and, hard of hearing after forty years of gales, never hears the answer. When he's done he returns it to Rowena, and the Watcher borrows it next (P2.208).
- **The staring eye** is its own mystery: no logo, no company, no explanation.
- He is **not a hint-giver** (Lynn and the Moon line already are). He is a **clue amplifier**: he turns a journal fact into a picture that shows one hidden detail.
- Works with the Revenant's canon tools: he can't hear the Revenant's Mouth, but he **can see** what the Revenant has learned once the Watcher speaks it.

#### What he is looking for
Three "facts he lacks", one per thread, any order. He wants things **seen with your own eyes** (journal entries the Watcher witnessed), never rumours:
1. **A face from the sea** (any one of `J.selkie_reply`, `J.moon_pirate`, `J.wren_starman`).
2. **A number that means something** (`I.lamp_number` or `J.moon_digits`).
3. **A true name** (`J.mantleby` / Oliver's name, or Gorm's ship "Coo-ee-oh", `J.cooeeoh`).

**The Watcher's overdue book (v33d):**
**Canon fit (additions only):** CS.18 / P2.86 (`first_watcher_reading_sighting` → `book_recognized`) already shows the Watcher on the beach bench with a soggy, library-stamped *The Old Man and the Sea*; P2.87–P2.88 already have a Bureau-Crab fine him. This adds **where that copy came from**: Tobias returned it, and the Watcher borrowed it next. His own battered copy (P2.180) stays at home; he borrows the Library's because his own *"has lost its last pages... I never learned how it ends."* The Library copy carries one of the 30 marginalia (P2.181, unknown hand): *"He keeps the line. He always keeps the line."*

**The gag:** the Watcher never quite returns it. A **tally** grows on Rowena's overdue board, 1 Groten a Day. **Not a fail state:** the player's late chain (P2.82, cap 5 Groten) is untouched; the Watcher's tally is his own, **chalked but never collected** (Rowena: *"Capped at five. I keep counting for the pleasure of it."*). Any payoff is optional.

**v33 open (Act 3):** Why Valiant came and what the Silversliver wants with him (only the link is known, P2.207); whether Lynn's joy is the candy; how the pirate reached the Moon. None are answered here.

---

**Townsfolk tiers (v34) [CEC approved]:** the figures already in town get characters. T0 ambient (23): Ishmael Marlow, Ned Barrow, Barnaby, Peg (voice-only pot-girl), the MEAT party guests Brisket/Saveloy/Chuckles/Gristle, the Bureau-Crabs Scuttle/Carapace/Hermitage, Old Crowther, Hob Rookwood, Bosun Scaldcrow, Tam Dawlish, Dental Doc, Chester Pockett, Count Sipula, Mister Tuxford (penguin cobbler), Wobblesworth (jellyfish janitor), the Rook Creek Boys, Old Magpie Moss (lamplighter), Mrs. Grackle (window watcher), the market chorus. T1 (12): Tobias Wren, Ned Harrow, Pip Doyle, Silas Piquet, Dozy Dan, Mortadella, Pinchley & Nipper, Kit Jackdaw, Mr. Chough, Brother Corvin (Barnacle Monk), Jack Lumber, the Mail Pelican; plus **Terrific Lynn on the barmaid model** (`INT_TAVERN_Patron_Peg.glb`; file name unchanged) [CEC v34b]. T2 (6): Amos Crane, Mrs Martha Pell, "One-Hook" Harker, Old Jory, the Widow Ravensworth [CANON = the ghost woman with the black rose; ghost status unconfirmed in-world], the Pale Child. T3 (4): Mr Josiah Thorne, Elsie Pell, Miss Augusta Jay, the Merriweathers + the Grey Fedora (P2.212–219). Dialogue: DIALOGUE_LORE §1.48–1.52. *Note: several figures (tripo-refs background, market merchant, dancing couple, Fedora, and CITIZENS-only figures) lack full-body/multi-angle refs; see the lore draft.*

**Items/journal (v34):** `I.jory_eye` (returnable), `I.black_rose`, `I.thorne_page`, `I.moon_shells_7`, `I.dance_card`, `I.fedora_band`; `J.thorne_ledger`, `J.ledger_before_ships`, `J.pale_child_moon`, `J.cut_column`, `J.merriweather_waltz`, `J_pelican_letter`.

## Act 3: The Procession Night (v35) [CEC approved 2026-10-24]
One night, about 2 h of play; dual play (Watcher ⇄ Revenant) throughout; Ending 6 "The End of the Sentence" is an optional coda after any of Endings 1–5 (STRUCTURE §5A). The marginalia-30 hand is the Watcher's future self. **Pale Child reflection = the Widow Ravensworth** (feathered hat, black rose), one person young and old; in-world it stays understated. Guard rails unchanged.
**Tag-team rule:** every P3 puzzle has one obvious split; the hint line always states it. Revenant: walls/doors, unseen, no pickup (nudge/tip), brief carry on the spirit-energy wick, water floats. Watcher: body, spirit sight (P2.148), spectacles, loupe, binoculars, compass.

**Pacing:**
| Clock (in game) | Play time | Block | P3 |
|---|---|---|---|
| 21:00 | 0:00–0:15 | Lamp lit; paper boats arrive | P3.01–03 |
| 22:00 | 0:15–0:40 | The wet-ink desk; the 41st lamp | P3.04–07 |
| 23:00 | 0:40–1:05 | The Pale Child sings under Pier 2; the older reflection | P3.08–10 |
| 00:00 | 1:05–1:30 | The procession forms; Nimbus; booths ring; Woods question | P3.11–14 |
| 01:00 | 1:30–1:50 | The Fedora's sentence; Widow; Revenant's choice | P3.15–17 |
| 02:00 | 1:50–2:00 | Ending choice (1–5); optional Ending 6 coda | P3.18 |
About 25% of the time is dialogue. CEC slot beats (§5) add 5–10 min each.

| id | Room | Puzzle | REQ | UNLOCK | Split |
|---|---|---|---|---|---|
| P3.01 | Lighthouse lamp room | **Night begins:** Hawthorne lights the lamp; its beam crosses the Moon | P2.26, `Globals.set_act(3)` | `A3_NIGHT`, CS.23 | — |
| P3.02 | R1.01 beach | **50 Folded Messengers:** paper boats beach along the tideline; the Revenant floats out for the 3 stuck past the surf, the Watcher lifts the wet ones | `A3_NIGHT` | `J.messenger_1..7` (photos of the Watcher at different ages; **3 left blank [CEC SLOT]**) | R: water float + carry (1 boat per wick). W: wet things |
| P3.03 | Lighthouse keeper's room | **Hawthorne's logbook:** the Watcher reads it with spectacles; one line is in the Revenant's own lamp-maker hand | `J.messenger_3+` + `F_SPECS` | `J.logbook_maker`, Revenant line | W: specs |
| P3.04 | R1.03 Library (after hours) | **Getting in:** the Library is locked; the Revenant passes the door and nudges the latch bar up | `A3_NIGHT` | `library_night_open` | R: walls/nudge |
| P3.05 | Library back carrel | **The wet-ink desk:** note 30 is still wet. With the loupe, the Watcher sees the hand matches his own journal, older and slower | `marginalia_complete` (P2.181) **or** 10+ notes (fallback) + `F_LOUPE` | `J.note30_hand`, CS.24 | W: loupe |
| P3.06 | Same | **The pen:** a pen lies under the desk, too far under for the Watcher. The Revenant tips it out (a nudge, not a pickup) | `J.note30_hand` | `I.future_pen` | R: nudge |
| P3.07 | R2.14 Alley mouth | **The 41st lamp:** it won't take Moss's flame. The Revenant carries one ember from the Tavern hearth (one wick, short route marked by puddle light); the Watcher opens the lamp glass | `I.future_pen` or 22:00 | `lamp41_lit`; Old Magpie Moss: *"...Well. Forty-one."* | R: carry. W: body |
| P3.08 | Under Pier 2 | **The singing:** at 23:00 a child's song comes from under the pier. The Watcher can't get through the pilings; the Revenant drifts in and Anchors | `lamp41_lit` + 23:00 | `heard_pale_song` | R: pilings/unseen |
| P3.09 | Under Pier 2 (water) | **The reflection:** the Revenant sees the Pale Child singing, and in the black water in front of her, **her reflection is much older**: it **is the Widow Ravensworth** [CEC v35b], in the feathered hat, with the black rose at her breast. He can't hold the image. He reports it; the Watcher, at the vortex under the pier steps, uses spirit sight and sees it too | `heard_pale_song` + Watcher at vortex | `J.older_reflection`, CS.25 | R: unseen witness. W: spirit sight |
| P3.10 | Same | **What she sings:** she sings the Merriweathers' waltz (radio 0915) and stops on one bar. The Watcher plays 0915 on Vane's radio, carried down by Vane or left at the pier steps | `J.older_reflection` + (`radio_0915` or Vane met) | `pale_song_finished`; she points at the beam on the Moon | W: radio. (Fallback: the Watcher hums it; the voice line works if no radio) |
| P3.11 | Pier 3 | **The procession forms:** Mr. Nimbus closes his ledger and steps in front. The unfinished follow: the Merriweathers (if P2.219 isn't done), the Echoes with hoods down, Valiant glowing (Silversliver night) | `pale_song_finished` + 00:00 | `procession_on`, CS.26 | — |
| P3.11b | R1.03 Boathouse → water → Lighthouse Beach | **[CEC approved v36]** **The crossing:** the rowboat chain opens on `procession_on`; the Revenant nudges the pin, the Watcher lifts the boat off the slipway and rows from Pier 5. The ghosts follow on the water as a wake of lantern glow; Mr. Nimbus drifts above, ledger closed. Watcher: *"...Row slowly. ...They have waited long enough to be patient."* Landing leads to P3.15. Settles who rows: the Watcher | `procession_on` | `crossing_done` | — |
| P3.12 | R2.01 Pier 1 booth + sky | **Red Booth:** the booth rings, and so does a red booth in the sky. The Watcher answers on the beach; the Revenant, at the Lookout telescope, says when the sky booth is in view | `procession_on` | `J.red_booth_voice` (*"...still breathing. Still here."*: the canon line, now a kind one) | Two places |
| P3.13 | Woods edge | **The last question:** the Woods (KEEPER, P2.157) answer one more question. The Watcher asks it, since the Woods ignore the dead | `procession_on` + P2.157 | `J.woods_last`: *"Who keeps the keeper?" → "Whoever stays."* | W |
| P3.14 | Procession route | **Roster:** walk the line and meet each walker once (one line each). **CEC SLOT ×4–6** | `procession_on` | `procession_met_n` (any 3 is enough) | Either |
| P3.15 | R2.09 Lighthouse Beach | **The Fedora's sentence:** the Grey Fedora waits with the Widow Ravensworth. He has been holding her sentence. The Watcher must **stay** (Anchor, no input, about 20 s). Walking off retries with no penalty | `J.older_reflection` + `procession_met_n >= 3` + `I.black_rose` (or the Widow gives it here: fallback) | `sentence_finished`, CS.27 | W: stillness |
| P3.16 | Same | **The rose opens:** "when it opens, the tide is right." The Revenant tips the tide-bell on the groyne (a nudge) | `sentence_finished` | `tide_right`; the Widow and the Pale Child walk into the surf together | R: nudge |
| P3.17 | Lamp room | **The Revenant's choice:** the Watcher gives back the journal (CS.01 *"until some of my questions are answered"*). The Revenant tends the lamp for one sweep, then rests or stays. The choice is the player's and mirrors P2.187a/b; both are valid | `tide_right` or 01:30 (fallback) | `revenant_rest` / `revenant_stay` | Both |
| P3.18 | Lamp room gallery | **Endings:** pick from unlocked Endings 1–5 (§5A). If `sentence_finished`, the coda **Ending 6** follows any of them, then CS.12 (the bottle, a light out at the Sea Lab) | any | Ending n, Ending 6, CS.12 | — |
| P3.19 | Tavern table (or Times, if returned) | **[CEC approved v36; M3]** **Later, on the wire:** the Times telegraph taps by itself (Magdalene has gone, P2.26): · – · · / · – / – / · / · – · = LATER. Read with the chart before meeting the Fedora. Flavour only, no gate | `F_TELEGRAPH` + Act 3 | `heard_later_wire` | — |
| P3.20 | Carrion Row → procession | **[CEC approved v39]** **Kaye and the procession:** with `J.kaye_elder`, the Watcher can sit and talk with him. If `corvid_kin` ≥4 he stops handing on orders ("The crow's chose you. Happen he knows better than me."); the Echoes walk behind Mr. Nimbus, hoods down, with no master, Kaye watching from the steps with Old Hoodie. Otherwise he walks at their head, hood down, Old Hoodie on his shoulder; at the pier end the crow visits the Watcher's bench for one beat. Epilogue card either way; without the flag the canon procession is unchanged | `J.kaye_elder` | `kaye_stood_down` or `kaye_leads` | W: talk |
| P3.21 | Pier end → Carrion Row | **[CEC approved v39]** **The Widow's rope:** only after P3.15 (`sentence_finished`) and `J.kaye_rope`: the Widow Ravensworth says her finished sentence: "Tell the ropemaker it was the sea, not the rope. Tell Abel." Carry it to the steps; Kaye: "...Forty year. And she sends me that." He sets the rope end on the water. Her ghost status stays unconfirmed; her husband is an open slot | `sentence_finished` + `J.kaye_rope` | `J.widow_rope`, epilogue card | W: carry |
**v39 Kaye chart [CEC approved v39]:**
```
P2.257 | corvid_kin >= 2 | J.hoodie_messenger
P2.261 | corvid_kin >= 4 OR (J.hoodie_messenger + 2 of P2.258-260) | I.echo_order
P2.262 | I.echo_order | J.kaye_elder
P2.263 | J.kaye_elder + talk | J.kaye_rope
P3.20  | J.kaye_elder (+ corvid_kin >= 4) | kaye_stood_down / kaye_leads
P3.21  | sentence_finished + J.kaye_rope | J.widow_rope
```
**Open slot:** the Widow Ravensworth's late husband (unnamed).
**No soft-locks:** every gate has a time or alternative fallback. The wick always drops items safely, and missed beats are saved to the Journal.

```mermaid
flowchart TD
  P301["P3.01 Lamp lit"] --> P302["P3.02 Paper boats"] --> P303["P3.03 Logbook"]
  P301 --> P304["P3.04 Library night"] --> P305{"P3.05 Wet ink = his hand"} --> P306["P3.06 The pen"] --> P307["P3.07 41st lamp"]
  P307 --> P308["P3.08 Song under Pier 2"] --> P309{"P3.09 Older reflection"} --> P310["P3.10 The waltz bar"]
  P310 --> P311["P3.11 Procession"]
  P311 --> P312["P3.12 Red Booth"]
  P311 --> P313["P3.13 Woods: who keeps the keeper"]
  P311 --> P314["P3.14 Roster (CEC slots)"]
  P309 --> P315
  P314 --> P315{"P3.15 The Fedora's sentence"} --> P316["P3.16 Rose opens"] --> P317{"P3.17 Revenant: rest / stay"} --> P318(("P3.18 Endings 1-5 + coda 6"))
  P312 -.-> P318
  P313 -.-> P318
```

**Open slots for CEC:**
- **Procession walkers ×4–6** (P3.14): one line each, no puzzle needed.
- **3 blank messenger photos** (P3.02): memories CEC chooses.
- **Return When Ready crate** (opens at `A3_NIGHT`): contents TBD.
- **One optional side beat per hour** (21:00–01:00): each is a 5–10 min CEC character hook.
- **Epilogue cards** for any new characters.

**Flags (v35):**
- New flags and journal entries: `A3_NIGHT`, `J.messenger_1..7`, `J.logbook_maker`, `library_night_open`, `J.note30_hand`, `I.future_pen`, `lamp41_lit`, `heard_pale_song`, `J.older_reflection`, `pale_song_finished`, `procession_on`, `J.red_booth_voice`, `J.woods_last`, `procession_met_n`, `sentence_finished`, `tide_right`, `revenant_rest`/`revenant_stay`.
- No art or code specs.

### v35 amendment: earlier Watcher unlock (P2.220)
**Change:** `F_DUAL` (free switching) now arrives **right after the whale**: when the player meets Rummage in the whale, **P2.21**, the earliest canon puzzle with him [CANON]. This used to come at P2.68, once the key was won (P2.22). Nothing is deleted. P2.68 stays as a later beat (see below).

| id | REQ | UNLOCK |
|---|---|---|
| P2.220 (new) | P2.21 completed (Rummage met, `W_WHALE`) | `F_DUAL` (switch button), CS.29. Each character keeps his own inventory (as P2.68 says) |
**CS.29, "Two in the whale" (~40 s, skippable):** Rummage squints from the Revenant to the Watcher: *"Two of you. One shadow. Odd sort of crew."* The Watcher, stooping under the whale's ribs, offers the Revenant the journal back, then thinks again and keeps it.
**Watcher line:** *"...He sees you too. ...Then I am not the only one keeping you. ...Go on. Walk where I cannot. I will stand where you cannot."*

**P2.68 (unchanged text, amendment note):** it now plays as **"The baton, part two"**, a dialogue beat once the key is won (P2.22). The line *"Two of us. Two places. Let's be clever."* still plays. If `F_DUAL` is already true, P2.68 grants no new flag; it introduces the two-places puzzles (P2.69–71). Charts treat P2.68 as satisfied by `F_DUAL` **or** `I.lighthouse_key`.

**Downstream references to P2.68 / F_DUAL, and how each still works:**
| Ref | Old REQ | Still works because |
|---|---|---|
| PUZZLES §1.6 tools note ("after the hand-off, P2.68, the player uses them directly") | P2.68 | Read as `F_DUAL`: the Watcher's tools are usable from P2.220 |
| P2.69 Two places at once | after P2.68 | Also needs Hawthorne's clues and the Pier 1 booth state, so it stays in place naturally |
| P2.70 Distract and search | after P2.68 | Needs `J.pages_questions` (P2.64); available earlier and harmless |
| P2.71 Watcher rows to the lighthouse | after P2.68 | Needs `I.lighthouse_key` (P2.22), unchanged |
| P2.73/P2.74 eavesdrop loops | F_DUAL implied | Can start earlier; just more content |
| P2.80 Library book haul (chart `P2.80 \| P2.68`) | P2.68 | Read as `F_DUAL`; the Library loop opens a little sooner |
| P2.87 late notice (`P2.86 + P2.68`) | P2.68 | Read as `F_DUAL`; still needs P2.86 |
| P2.98 / P2.99 Selkie wall, Echo hideout | F_DUAL + flags | Still needs `selkie_room_seen`, `hooded_echo_hideout_path`, `selkie_wall_worry` |
| P2.107 typewriter | almanack_returned + F_DUAL + T_DAWN | Still needs the almanack |
| P2.126 reading glasses | P2.43 or Rowena after F_DUAL | Earlier specs; P2.181 marginalia still needs the Library loop |
| EF1 Echo fragment ("Watcher, 1st visit after P2.68") | P2.68 | Read as the Watcher's first visit after `F_DUAL` |
| PUZZLES §1167 "Revenant phase [CANON v26]: sighting + first Lookout visit before the hand-off" | before P2.68 | Those happen before the whale (A2.2 stage), so they are still before P2.220 |
| DIALOGUE Finkman `[F_DUAL == 1]` beam option | F_DUAL | Simply available sooner |
| STRUCTURE §5B "Hand-off (P2.68)" | P2.68 | Amendment note: the hand-off is P2.220 (after the whale); P2.68 is part two |

**Where an earlier Watcher could skip puzzles, and the gentle gates I propose:**
1. **Boathouse rowboat** (Watcher rows): he could row to the lighthouse before the key. **Gate:** the rowboat stays chained to the slipway until `I.lighthouse_key`. Watcher: *"...Not yet. ...The light has not asked for me."*
2. **Atlantean stalls** (P2.73): the Watcher could just question them directly. **Gate (canon motive):** he won't go near them while hiding Selkie. *"...Not near them. ...Not while she hides."* The Revenant has to eavesdrop.
3. **Hawthorne** (P2.26): the Watcher is a body Hawthorne can see. **Gate:** the lighthouse door stays locked and unanswered until P2.71, as in canon. *"...He does not open the door to knocking. ...Only to the right thing."*
4. **Rummage's barter** (P2.22): the Watcher could carry heavy items in. **Gate:** Rummage takes trades only from the one who asked first, the Revenant. *"Your ghost made the offer, tall fellow. Ghost closes it."*
5. **Library after hours / wet-ink desk:** these are Act 3 only. **Gate:** Rowena locks up at dusk in Act 2, and the Library night state only exists under `A3_NIGHT`.
6. **Spirit sight at vortices** (P2.148): it already needs the vortex finds, so there is no change.
7. **Bureau of Sand / crab-scale rooms:** the Watcher is too big for R1.04 (crab scale), which is the existing logic, so there is no change.
Gates are dialogue refusals with a stated reason, never moon logic. Each one points at the intended route.

**Curio City Curio Shop [CEC rename v28b]:** the Market's curio booth (built *"SELKIE & SIRENA CURIOS"*) is renamed **Curio City Curio Shop** (name only; stock, place and seller unchanged).

**Tuning forks vs. Liquid Lief [note v27]:** Lief bottles calm and forgetting; Finkman's forks bring back youth and **memory**; his Bottles of Laughter break calm. Finkman and PSY-CORP are opposite poles: PSY-CORP wants quiet, Finkman sells noise (BRAINSTORM §1 "Calm vs. laughter"). Pages wants the forks for the Harbour Calm Trial (*"reversible subjects"*), a part-two seed.

**Bottles of Laughter [CANON, reconciled v27]:** item `I.bottle_of_laughter` (existing). Sold by Finkman for a Jelly Joy (P2.34) or free via P2.43; **re-buyable** (one per Day). Uses: P2.34 (cheer the gloomy lantern merchant, canon), P2.125 (break Lief's calm; break an Echo's composure). Archive side effects (*"echoing, duplication, memory bleed; no refunds if it escapes"*) are flavour: an uncorked bottle echoes the laugh three times around the pier.

**CS.21 The Fountain of Finkman [PROPOSAL v27, skippable, ~35 s]:** Finkman on his cart, accordion strapped on, two brass forks held high: *clack*. A ring of air ripples down the boards; gulls in it turn to fluffy chicks and back. Mrs Tolley, 90, shawl and ear-trumpet, wanders in asking *"What year is it?"*; with each step her back straightens, hair darkens, the ear-trumpet drops; at the edge she's 23 and laughing. Finkman yanks her out by the shawl just as she starts to look 12. Beat. *"...What year is it?"* Crowd roars. Uncanny note: her shadow stays old for a second longer. REQ `W_FINKMAN_n` + pier Day; UNLOCK `cs21_forks_seen`, `F_FORKS`, headline H20.

**Micro views [PROPOSAL v27]** (mirrors the macro chain binoculars → Lookout coin telescope → lighthouse great glass):
| Tier | Target | Reveals | Retrofit / use |
|---|---|---|---|
| Glasses | Very-late margin notes (P2.83) | Faint pencil becomes readable | Skips H1 hints; never required |
| Glasses | Bureau of Sand sandcastle door notice | Small print: *"Form 12 abolished 1893. Form 12a required."* | Bureau joke; P2.105 fee explained |
| Glasses | Bureau-Crab badge | Tiny number **23** on one claw-band | `echo_frag_23` (EF4) alt |
| Glasses | Rowena's fingertips | Green ink in the creases | Hint for P2.47 (*"her ink, his ink"*) |
| Loupe | Iron safe dial (P2.102) | Wear on **2, 3, 0** only | Alt route: open with `I.metal_detector` + `F_LOUPE` (no robe number needed) |
| Loupe | Sandcastle windows | Crab clerks at tiny desks; a ledger of fines in Groten | `J.crab_ledger` (Bureau egg) |
| Loupe | Typewriter plate (P2.107) | Microscopic serial **No. 2303** under the PSY-CORP plate | 2-3-0-3 hint, alt |
| Loupe | Lief jar (P2.77) | Glassblower's mark: PSY-CORP Pharmaceuticals, Batch 23 | `J.psycorp_photo` alt evidence for P2.23 |
| Loupe | Oliver's token (P2.106) | Scratched under "No. 8": *"TRB"* | Tank Room B, alt for P2.112 |

**Typewriter letters [CANON v26b: all three]:** A = forged transfer (P2.109–110, Tank Room B), C = Rowena's overdue-borrower letter (P2.111–112, reply in Oliver's ink), B = coded 2-3-0-3 reply (P2.113–114, empties the hideout one night). Any order after `typewriter_at_shack`; the typewriter stays at the shack and is reused for tips (P2.115). Recommended order A → C → B (the reply in C sharpens A; B pays off the Echo thread before Act 3).

**CS.20 Ape Escape on the rig [PROPOSAL v26b, skippable, ~40 s]:** through the lighthouse great glass (or the Lookout scope once `cs20_ape_escape` is due, as a fainter version): fog parts on the PSY-CORP Sea Lab rig deck. Five huge apes in tattered lab smocks burst from a hatch; ten white-coated scientists run in circles, clipboards up, screaming in tiny far-off voices. One by one the apes lift them and toss them neatly off the rail, *plop… plop…*, ten splashes in a row; the last scientist tries to hand an ape a banana-shaped form. Then grey fins rise and circle the bobbing coats. The apes sit on the edge of the deck and swing their feet. Fade. No blood; fate left to P2.119 (all rescued). REQ `lighthouse_scope_free` + `W_SCI_3` (or Lookout fallback after `W_SCI_4`, never soft-locks). UNLOCK `cs20_ape_escape` → headline H2 next Day, `W_GREY_SHARK_SEASON`.

**Tourist waves [CANON v26c]:** the canon baseline stays: tourists arrive every 3rd Day from the start (`W_TOURISTS_n`, a handful of early regulars; Act 1 Jelly Joy and Pier 3 tourist lines kept). The 5 waves are **escalating crowds on top of that baseline**, each adding the arrivals below on every tourist Day; they stack, never leave:
| Wave | Trigger flag | Arrivals | What they do / feed |
|---|---|---|---|
| `W_TOURIST_WAVE_1` | 2 of: P1.03 Jelly Joy, P1.08 first bottle, `W_FROG_RAIN`, `W_CRATE` | +3 day-trippers, a parasol lady, a curate | Headline H3 *Grey Harbour Greets New Friends* (marks the first growth); more Polaroids (P2.44, P2.45 already possible from baseline) |
| `W_TOURIST_WAVE_S` | `W_SALVOLTAR_ARRIVES` (P2.132, first Act 2 Market Day ferry) | +4 Salvoltar devotees, a society palmist, Ambrose's cousin | Queue at the Arcade; Salvoltar costs stay 2 Groten; fortune-sharing gossip (P2.52 hints) |
| `W_TOURIST_WAVE_2` | `W_WHALE` (P2.20) | +3; a whaling-print collector | Whale Polaroids; ask about Rummage; fishermen rescue tips (P2.119) |
| `W_TOURIST_WAVE_3` | `W_SEAHORSE` washes ashore (55 ft pearl seahorse) | Excursion steamer: +6, a brass band | Picnics on the statue; rub the inscription (P2.19 hint) |
| `W_TOURIST_WAVE_4` | `walrus_cliff_seen` (P2.118) or 3rd `W_WALRUS_DIVE` | Bird-watching society with binoculars and Polaroids | Line Pier 3 by day; their binoculars can be borrowed by the Watcher for a second view of the rig |
| `W_TOURIST_WAVE_5` | P2.41 (Sirena sings on the PSY-CORP buoy, revealed) | Minstrels and balladeers | Clue songs (P2.120) |


**The missed paper (`I.pages_memo`) [PROPOSAL contents]:** a PSY-CORP internal memo, coffee- and spittoon-stained: *"HARBOUR CALM TRIAL, PHASE 3. (1) Jelly Joy dosage via blimp: on schedule. (2) Buoy broadcast: maintain calm cadence between announcements. (3) Batch 23 runoff: amphibian precipitation expected; recover tagged specimens. (4) Tank Room B subject (cephalopod, literate): restrict glass access; confiscate writing materials. (5) Disposal: offshore jar release per schedule. (6) Relocation of Subject B: approved, date pending. (7) Liquid Lief sampling, Market pier: continue; Echo handlers paid in Groten. (8) Method: no signs, no officials. Offer, never sell; a refusal must feel rude. Stated reason: a refreshing tonic for the fog. Actual targets: fatigue, loneliness, belonging. The table *is* the event; the Professor's title is the credential. (9) Recur on new piers and days until it is custom. [Design note, not in-world: the method follows Bernays, *Propaganda*, 1928; the present is ~1895, so the memo never cites him.] Distribution: [torn away]."* Ties the frog rain (Specimen 23), Tank Room B and Oliver, the buoy speaker, and the dumping jars together, but says nothing about **why**, **who signed it** (torn), or **where Subject B goes**; item (6) foreshadows the cliffhanger bottle *"They're moving me tonight."*

**Liquid Lief [CANON v21]:** PSY-CORP's tonic, made from the glowing toxic green jars in the crate (P2.16); crates stamped **LIQUID LIEF**. Proposal tie-in: it's the **calming agent of the "Harbour Calm Trial"** in Pages' spittoon memo (P2.66): Jelly Joy is the candy form dropped from the blimp, Liquid Lief the tonic form handed out on the pier, the buoy's cadence the delivery rhythm. Some **Hooded Echoes** are paid by PSY-CORP to bury, unbury, hide and distribute it (P2.79). Optional for the player; never blocks a thread.

**Octopus Librarian book loop (P2.80–P2.84) [CANON idea v22; details PROPOSAL]:** merged with the Pier Library (R1.03, Rowena, P1.05). Rowena collects soggy washed-up books; the **student crabs** (her little crabs) gather them on the shore near the Bureau at recess. Once the Watcher is playable (P2.68), three books can be borrowed, **one at a time**. Each Eye shows: cover, inside-cover borrower names (NPCs met or still to meet), margin notes. CS.18 (the Watcher reading *The Old Man and the Sea*) foreshadows the loop.

| Book | Borrowers (inside cover) | Margin clue (on time) | Extra note legible when very late | Context → `clue_fragment_N` |
|---|---|---|---|---|
| B1 *The Old Man and the Sea* (soggy; Ep37 prop) | Mortimer Gorm, Hawthorne Melody, "S., seal-side" | Pencilled fathom line: *"Line holds at 23"* → batch 23 / crate code (P1.07, P2.66, EF4) | *"She hides with the seals, past the second echo."* (Selkie; EF3/EF5) | + `echo_frag_23` or P2.66 → `clue_fragment_1` |
| B2 *Twenty Thousand Leagues Under the Sea* (Verne, 1870) | Oliver Mantleby, Giles Weatherwax, Vane Brackett | Three tally strokes **III** beside a sketched torch → cave markings (P2.38, EF1) | Purple-black ink: *"The Lab sits on the old wreck's ribs."* (supports P2.47, Sea Lab cliffhanger kept) | + P2.38 or `echo_frag_knot` → `clue_fragment_2` |
| B3 *Tide Tables & Tenancies of Grey Harbour, 1881* (in-world, Bureau of Sand) | Thomasina Pâris, Salvoltar, Professor Pages | Bureau stamp *FORM 23 – RELOCATION* on the Market pier lease page → Bureau paperwork / memo item (6) | Pages' hand: *"Market deck, Thursdays. Echo carries."* (EF6, P2.77) | + P2.77 seen → `clue_fragment_3` |

**Late chain (never destroys a book, never closes the Library):** 1 Groten per Day late, **capped at 5**. A Bureau-Crab hands over `I.late_notice` and collects the fine → Rowena takes the book back and stamps the notice → Bureau reception charges a **2 Groten** processing fee and stamps it again → two stamps close the case (`late_chain_complete`) → next borrow. Very late = more cost and the extra margin note becomes legible. **No soft-lock:** max total 7 Groten; Thread B's three daily sources apply (P2.06 Victrola tip, Pier 5 barnacle, P2.05), plus a guaranteed fallback: Rowena pays **1 Groten per Day** for shelving returns (Hand on the returns slot, repeatable).

**PDC lines (Master Bible §7):**
```
id    | REQ                                          | UNLOCK              | CLUE
P2.80 | P2.68                                        | library_borrowing   | student crabs carrying soggy books from the shore at recess
P2.81 | library_borrowing + (return_book_or_complete_late_chain) | borrow_next_book | Rowena: "One at a time, dear, like grief."
P2.82 | overdue_book                                 | late_chain_complete | I.late_notice with two empty stamp boxes (Library, Bureau)
P2.83 | examine_book_N + context (table)             | clue_fragment_N     | margin notes; very-late extra notes
P2.84 | all_3 (optional)                             | cross_reference     | "S." in B1 + seal note + III → counts as later_cave_or_selkie_context for P2.79 (shortcut only)
P2.85 | P2.01 + P2.80                                | missing_juniper_signs | student crabs hang MISSING: JUNIPER posters
```

**Watcher reading sightings (P2.86–P2.88) [PROPOSAL v23]:** three sightings of the Watcher reading *The Old Man and the Sea* teach the library and late-fee rules before P2.80–P2.82 need them. Each shows a different passage (paraphrased, never quoted at length) and a note readable over his shoulder (Eye) with no borrowing needed.

| id | Where | Passage on the open page (paraphrase) | Readable over his shoulder | UNLOCK |
|---|---|---|---|---|
| P2.86 / CS.18 | R1.01 beach bench | Opening: an old fisherman has gone weeks without a catch, and the boy's parents have sent the boy to a luckier boat | Library stamp on the flyleaf: *"PIER LIBRARY, beneath Pier 3. Ask for Rowena. One book at a time."* No fee | `know_pier_library` (+ `book_recognized`) |
| P2.87 | R1.02 Pier 3 end bench | Far out: the great fish hooked and towing the skiff seaward while the old man holds the line across his back | A Bureau-Crab fines him; he tucks a pink **late notice** (*"1 GROTEN PER DAY. TWO STAMPS REQUIRED."*) into the page | `know_late_fee_and_groten` |
| P2.88 | R2.03 Market pier deck, Pages' table (off-hours, P2.77 spot) | Homeward: sharks come for the lashed fish and he fights them off with what he has | Folded note in his own hand: *"Groten: Market Day booths. Tavern (play the right record). Arcade. Barnacles under Pier 5."* | `reinforced_late_loop` + `groten_locations` |

**Missing brother pamphlet (P2.89) [CANON fact; puzzle PROPOSAL]:** an old, sun-faded pamphlet tucked behind the Library returns slot: *"MISSING: OLIVER MANTLEBY. Octopus, eight arms, ink-stained. Last seen near the Sea Lab."* He is Brother Octopus, held in **Tank Room B** at the PSY-CORP Sea Lab, the sender of the bottle notes. Rescue stays a cliffhanger.

**Coin telescope gating of Pages' stand [CANON v25; built bb35a6f]:** the stand is **not on the pier** until the player has seen it through the **coin telescope at the cliff Lookout** (R2.10): view *pages_stand* (picnic table, sample jars, LIEF crate, Hooded Echo) → `telescope_saw_pages_stand`. The Lookout opens via **Plume's wrong number** (Pier 1 booth, `J.wrong_number_lookout`) + **Alistair's key** (`I.lookout_key`). Coin telescope: brass plate *"Property of The Bureau of Sand"*; the **first look at each story view is free**, then **1 Groten per look** (at 0 Groten a polite refusal; no soft-lock). **Order after the gate:** CS.19 / P2.77 in person → Liquid Lief jars → Echo fragments (P2.78) → `hooded_echo_hideout_path` (P2.79); the 3rd Old Man and the Sea sighting (P2.88, at Pages' table) also comes after.
```
id     | REQ                                        | UNLOCK                     | CLUE
P2.76b | lookout_unlocked (Plume's call + I.lookout_key) + coin look | telescope_saw_pages_stand | coin telescope view: a table, a crate, a hooded figure on the Market deck
P2.77  | P2.16 + telescope_saw_pages_stand          | liquid_lief_table (CS.19)  | stand now on the pier
```

**The method (designer reference: Bernays, *Propaganda*, 1928; in-world the memo predates it) [CANON v24]:** PSY-CORP never advertises. No signs, no officials: Pages **offers** jars, so refusing feels rude. Stated reason: *"a refreshing tonic for the fog."* Real targets: **fatigue, loneliness, belonging**. The table, crate and Echo are a staged event; Pages' title (Professor) lends credibility, the Echo adds unspoken threat. The spelling **"Lief"** is never explained by anyone; it reappears in the Echoes' hideout ledger (P2.79, `J.echo_payroll`: *"LIEF: 40 jars, buried, cave wall 3"*) and chalked on the hideout cave wall beside the III tally, so the misspelling itself marks PSY-CORP's route (`lief_spelling_seen`).

**Recurrence schedule (the table becomes custom) [PROPOSAL]:**
| Order | When | Where | Note |
|---|---|---|---|
| 1 | First Day after `W_SCI_2` | R2.03 Market pier deck (Watcher spot) | First appearance, CS.19 |
| 2 | Next Market Day | Pier 3 end, by the picnic table (R1.02) | Bureau-Crabs queue on lunch break |
| 3 | 2 Days later, dawn | Pier 5 slipway (R2.02) | Fishermen take jars "for the cold" |
| 4 | Every Day after `W_FROG_RAIN` | rotates 1 → 2 → 3 | NPC barks treat it as routine: *"Is it Lief day?"* (`lief_custom`) |
The Echo comes every time; Pages never misses a day. If the player is mid-thread at a spot, the table appears beside it, never on top of a hotspot (no soft-lock).

**Vane at the Lookout (P2.90–P2.94) [CANON v26; revised v25b]:** "Vance" is **Vane Brackett**, the Lookout keeper and stargazer (same person). He stays at the **cliff Lookout coin telescope** (R2.10). The Warehouse No. 3 roof and the broken warehouse stairs are **retired**; the way up is the built route: **Plume's wrong number** + **Alistair's key** → chain → cliff stairs (`lookout_unlocked`). Vane **cannot see the Revenant but hears it when near**.

**Revenant phase [CANON v26]:** the sighting and first Lookout visit happen before the hand-off (P2.68). The Watcher (NPC) already knows the route to feed Selkie and never says so. Binoculars: reuse P1.02 (Mouth/Hand on the Watcher at R1.02; he raises them; pick the cliff view).

**Vane's coin telescope [CANON]:** fixed at the Lookout (plate *Property of The Bureau of Sand*); Vane, hearing the Revenant, steps aside from it. Views: closer airship pass, the lighthouse lamp, the **PSY-CORP Sea Lab rig** (closer than P2.17), and **looking down: Selkie's cave behind the bush row, with the path through the bushes**. From the beach (R1.01/R2.11) the bushes are visible but never the cave. → `telescope_saw_selkie_cave`.
**Next time on the ground:** the bush path (P2.37) and cave-entry scenes unlock directly; the Revenant walks through to the cave (P2.38). The old P2.36/P2.37 hint chain (Lookout telescope at dusk, crumbs, threads) stays as a second route.
**Reconcile:** `telescope_saw_selkie_cave` satisfies `later_cave_or_selkie_context` (P2.79). The Watcher's 5-point aim view (lighthouse, airship, Sea Lab, Lookout, warehouse roof) is kept for **after** the hand-off; by then aim point 5 shows Vane lifting his telescope in greeting (no new flag).

**PDC lines (Master Bible §7):**
```
id    | REQ                                             | UNLOCK                     | CLUE
P2.90 | F_LENSES + Act 2 (Revenant phase)               | vane_seen_watching        | binocular view: a man on the warehouse roof, telescope pointed back
P2.91 | SUPERSEDED v25b (built lookout route)           | stairs_problem_known       | OUT OF ORDER – UNDER REPAIR sign + barricade at the warehouse stairs
P2.92 | SUPERSEDED v25b                                  | —
P2.93 | lookout_unlocked + vane_seen_watching            | vane_dialogue_chain + met_vane_lookout | the coin telescope turned toward the pier
P2.94 | vane_dialogue_chain                            | telescope_saw_selkie_cave  | Vane: "Look down. Left of the bushes."
P2.37 | (J.blanket_buyer + J.watcher_supplies) OR telescope_saw_selkie_cave | cave_path_open | bush path seen from above
P2.97 | telescope_saw_selkie_cave + P2.38           | selkie_room_seen           | shell lamp, chart ring, clock at 23, III, LIEF shard
P2.98 | F_DUAL + selkie_room_seen                       | selkie_wall_worry          | Selkie: "Something scrapes behind my wall."
P2.99 | F_DUAL + hooded_echo_hideout_path + selkie_wall_worry | I.echo_robe        | robe-curtained gap past the second torch
P2.100| I.echo_robe (robe_worn)                         | psycorp_orders_heard       | townsfolk talk to "an Echo"
P2.101| I.echo_robe (pocket slip 2-3-0-3) + Pier 1 booth | robe_number_known         | J.psycorp_line: "The tree keeps the rest. Same figures."
P2.102| robe_number_known + psycorp_orders_heard + I.metal_detector | safe_opened     | dead tree by the beach booth; detector ping
```

**The almanack (P2.103–P2.105) [PROPOSAL]:** *The Wanderers' Almanack for Harbour Folk, being the Seven Planets and their Influence upon Tides, Tempers and Brides* (Grey Harbour, 1868; invented, public-domain style). Contents: a planetary tide table (Saturn "slows the clocks of the drowned"), an engraving of a city under the sea beneath Saturn ("the ones beneath", Ep384), a page of clouds that keep watch (Ep434), and a fold-out sky chart with a constellation pencilled **The Bride Who Swam** (Selkie seed). Inside cover: *"Pier Library. Due 3 Mar 1891. Borrower: V. Brackett."* (four years late in ~1895; the 1893 hurricane in between).
```
P2.103 | met_vane_lookout                              | vane_shack           | red stilt shack at the stair foot by the thicket
P2.104 | vane_shack (as the Watcher) + (I.lamp_number or I.liquid_lief or J.selkie_room) | I.almanack + vane_echo_lore | Vane: "Bring me a light I can't read."
P2.105 | I.almanack + late chain (P2.82)                | almanack_returned    | inside cover: due 1891
```

**Rowena's thank-you for the almanack (P2.106): CEC PICKED A (v25b); B and C kept as alternates** *(it looks like a token thank-you, but it quietly solves a later puzzle)*
| Option | Reward (looks like) | Later payoff | REQ → UNLOCK |
|---|---|---|---|
| **A ✔ CHOSEN** | **Oliver's brass-tagged borrower's token** (*"No. 8, O. Mantleby"*), kept since he vanished: *"Keep it. It only reminds me."* | At the PSY-CORP Sea Lab, the Tank Room B specimen locker takes a brass tag: PSY-CORP re-used his own library number as his specimen ID; the token **identifies** him (lab ID check) without opening the tank | `almanack_returned` → `I.oliver_token`; `I.oliver_token` + Sea Lab Tank Room B (Part two) → `oliver_identified` |
| **B (alternate)** | **A thimble-jar of Rowena's ink**, *"for signing the return book, dear; keep the rest"* (her canon forbidden ink in glass jars) | Ink is memory: brushed over any `J.octo_note`, sibling ink wakes Oliver's **hidden second line** written in the same ink (he knew only she would have it). The final bottle reveals a line such as *"Shift bell at the turn; the glass door sticks"*, a Sea Lab clue for Part two that doesn't resolve the rescue. Also works in Act 2 on note 3 for a small bonus (`J.oliver_hidden_3`). Beats A: it pays off **twice** (now and in Part two), uses existing canon (her ink, his ink, P2.47) and needs no new location | `almanack_returned` → `I.rowena_ink`; `I.rowena_ink` + `J.octo_note_n` → `J.oliver_hidden_n`; all hidden lines → `oliver_hidden_route` (Part two hook) |
| **C (alternate)** | **A blank 1891 late notice, pre-stamped by the Library** (*"I never had the heart to use it"*) | Counts as the Library stamp in any later late chain (P2.82) **or** as the paper the Bureau demands for Form 12 (P2.92 Route 2): skips one step once | `almanack_returned` → `I.prestamped_notice`; used in P2.82 or P2.92 → `stamp_skipped` |
```
P2.106 | almanack_returned                     | I.oliver_token (option A, chosen)
P2.106A| I.oliver_token + Sea Lab Tank Room B   | oliver_identified (Part two; rescue unresolved)
P2.107 | almanack_returned + F_DUAL + T_DAWN    | typewriter_found, I.typewriter (Watcher only)
P2.108 | I.typewriter + vane_shack              | typewriter_at_shack
P2.109 | typewriter_at_shack + (I.oliver_token or J.pages_memo) | I.forged_transfer, forged_letter_typed, J.forged_transfer
P2.110 | I.forged_transfer + Bureau basket      | forged_letter_posted -> sea_lab_expects_inspector (Part two)
P2.111 | typewriter_at_shack + almanack_returned + I.oliver_token | letter_c_typed, letter_c_posted, J.letter_c
P2.112 | letter_c_posted + next W_BOTTLE_n       | J.oliver_reply, sea_lab_route_known
P2.113 | typewriter_at_shack + vane_echo_lore + (J.psycorp_orders or P2.101) | letter_b_sent, J.letter_b
P2.114 | letter_b_sent + T_DEEP_NIGHT_n          | echo_hideout_empty (1 night), J.wrong_beach
P2.115 | typewriter_at_shack + Times tips box    | tip_n_posted -> headline next T_DAY_n
P2.116 | tip_n_posted + tip flag                 | tip_effect_n (chatter, tourists, W_SCI)
P2.117 | P2.26 + oil tipped + Hawthorne nudged   | lighthouse_scope_free, J.great_glass
P2.118 | lighthouse_scope_free                   | walrus_cliff_seen, silversliver_close, oliver_wave_seen, J.far_views
CS.20  | lighthouse_scope_free + W_SCI_3 (fallback Lookout + W_SCI_4) | cs20_ape_escape, W_GREY_SHARK_SEASON
P2.119 | cs20_ape_escape                         | scientists_returned
P2.120 | W_TOURIST_WAVE_5                        | J.ballad_n, ballad_event_n_caught
P2.121 | W_TOURIST_WAVE_n + journal fact         | I.polaroid_n
CS.21  | W_FINKMAN_n (pier Day) + Anchor in crowd | cs21_forks_seen, F_FORKS, J.tolley_young, J.dark_before_wind
P2.123 | F_FORKS + I.keeper_log / I.wilted_bouquet / I.old_rope (step out on "bright") | J.first_keeper_log / J.groom_name / I.new_rope
P2.124 | F_FORKS + P2.64                          | pages_beam_saved OR pages_babied
P2.125 | I.bottle_of_laughter + Lief-calmed NPC (or Hooded Echo) | J.lief_route, lief_broken_n (or J.echo_face)
P2.126 | P2.43 or Rowena after F_DUAL             | I.reading_glasses, F_SPECS
P2.127 | F_CORVUS_ALLY or P2.26                   | I.magnifier, F_LOUPE
P2.128 | F_SPECS / F_LOUPE + target               | J.micro_n (all optional/alternates)
P2.102b| I.metal_detector + F_LOUPE (dial wear 2-3-0) | safe_opened (alt)
P2.129 | T_NIGHT_n + Pier 4 + Anchor              | lobster_seen, J.lobster_rhyme, night_password_n
P2.130 | T_NIGHT_n + night_password_n             | I.bottle_of_laughter (1 token), I.old_rope, J.echo_tallow
P2.131 | W_MARKET_DAY or tourist Day              | W_FERRY_n, J.ferry_times
P2.132 | first W_MARKET_DAY of Act 2              | W_SALVOLTAR_ARRIVES -> W_TOURIST_WAVE_S
P2.133 | R2.09 / R2.11 reached + tide line        | W_HBOTTLE_n, J.hawthorne_bottle_n, J.keeper_hm (2+)
P2.134 | selkie_room_seen + Watcher visit (P2.98) | selkie_archive_seen, J.selkie_archive, J.hurricane_log
P2.135 | T_DAY_n dawn + Pier 5                    | fishermen_heading_out, J.fishermen_dory
P2.136 | P2.26                                    | lighthouse_typewriter (2nd typing station), J.hawthorne_reply (opt.)
P2.137 | W_TOURIST_WAVE_3 + 1 Groten + brake knocked | W_FERRIS, ferris_top_view, J.dig_pattern
P2.138 | W_TOURIST_WAVE_2 + 2 Groten (or nudged tourist) | W_STEAM_RACER, buoy_bottle_recovered
P2.139 | W_TOURIST_WAVE_S + 1 Groten              | W_PIRATE_TOURS, J.anchored_ships, J.guide_slip
CS.22  | Pier 2 crate stacks (Watcher)            | cs22_humanfish_seen, I.eel_bucket, J.humanfish
P2.141 | I.eel_bucket + kippers + kelp + Jelly Joy | humanfish_fed_1, J.eel_secret_1, room R2.06k
P2.142 | humanfish_fed_1 + scurvy orange + sea-glass salt + rum | humanfish_fed_2, J.eel_secret_2, room R2.03c
P2.143 | humanfish_fed_2 + lugworms + pearl flake + pickled sea-cucumber | humanfish_fed_3, J.eel_secret_3, room R2.13c
P2.144 | humanfish_fed_3 + W_FERRIS + T_NIGHT_n    | I.eel_nell, ferris_night_view
P2.145 | vane_shack + bramble stake knocked       | vortex_1_found, J.vortex_lore
P2.146 | low tide + selkie_room_seen              | vortex_2_found, J.echo_novice
P2.147 | ferris_top_view or P2.26 + netting knocked | vortex_3_found, J.battle_lie
P2.148 | any vortex_n_found (Watcher)             | F_SPIRIT_SIGHT (timed)
P2.149 | I.eel_nell + Watcher in R2.12            | hooded_echo_hideout_path (alt), J.echo_ledger
P2.150 | F_LOUPE                                  | J.painting_1..5
P2.151 | F_SPIRIT_SIGHT or J.battle_lie + J.painting_n | tavern_safe_open, I.pirate_log_page
P2.152 | 1 Groten                                 | I.jelly_joy (renewable)
P2.153 | cs22_humanfish_seen + herring + ear-trumpet + cream | tobias_fed, tobias_chain_1..3, J.tobias_story
P2.154 | tobias_fed / humanfish_fed_n             | tavern_specials_n
P2.155 | T_DUSK or visit after P2.80              | J.woods_story_1..4
P2.156 | J.woods_story_n >= 2 + T_DUSK (Revenant Anchor) | woods_listened, J.woods_figures
P2.157 | woods_listened + J.echo_ledger           | echo_ledger_page_open, J.woods_keeper
P2.158 | R2.14 reached                            | store_open, I.frozen_nuggets (2 Groten)
P2.159 | T_NIGHT_n + beach                        | met_surfers, I.frying_pan, surfers_see_revenant
P2.160 | I.frozen_nuggets + I.frying_pan + met_surfers | I.cooked_nuggets
P2.161 | W_WALRUS_DIVE >= 1 + I.cooked_nuggets     | walrus_fed, I.walrus_whistle
P2.162 | walrus_fed + I.cooked_nuggets (leftover)  | surfers_owe (once per night)
P2.162a | met_surfers + night wanderer near        | surfers_swimming, surfers_helped_tonight
P2.163 | met_vane_lookout                         | radio_on, J.radio_log
P2.164 | code found + radio_on (0888/1840/1920/0023) | radio_music_1..4
P2.165 | radio_on + harbour master's board read    | J.ship_contact_1..3, J.lief_drift
P2.166 | (robe_number_known or P2.113) + band B + radio_on | rig_line_heard, J.rig_line
P2.167 | W_SILVERSLIVER + radio_on                | J.silversliver_air
P2.168 | F_LOUPE at the billboard                 | radio_music_5 (0451), J.billboard
P2.169 | beach reached (R2.15)                    | met_troupe, J.troupe_tune_n
P2.170 | met_troupe + trunk                       | I.passenger_list, J.coach_story
P2.171 | J.not_sirena + T_NIGHT_n                 | sirena_duet_heard, J.sirena_verse
P2.172 | I.passenger_list (hatch pin knocked)     | met_wick, I.coach_horn, J.wick_tale
P2.173 | (ship contacts 1-3 or radio_music_n>=5) + sirena_duet_heard | troupe_soundtrack_reveal
P2.174 | met_troupe                               | J.band_instruments
P2.175 | met_troupe + (J.lief_drift or J.rig_line) | J.fennimore_tonic
P2.176 | sirena_duet_heard                        | J.lottie_chantbook
P2.177 | F_SPIRIT_SIGHT + I.passenger_list        | bones_ghost_seen, J.eighth_passenger
P2.178 | met_troupe + (woods_listened or J.wick_tale) | J.hezekiah_beat
P2.179 | radio_music_n (0888/1920) + met_troupe   | J.wren_rhyme_1..2, radio_0842, J.passengers_channel
P2.180 | F_SPECS + I.oldman_book                  | J.watcher_margins_n
P2.181 | F_SPECS (+F_LOUPE) + Library loop        | J.marginalia_1..30, marginalia_complete
P2.182 | I.rope + met_gorm (Gorm talked to, §1.17)                       | bowline_tied (alt to vortex_3_found)
P2.183 | T_NIGHT_n + shop window                  | met_corbie, J.corbie_rumour_n
P2.184 | met_troupe + night                       | wren_rig_seen, J.wren_starman
P2.185 | radio_on + met_vane_lookout              | J.vane_small_voice, radio_0606
P2.186 | J.wren_starman + J.vane_small_voice + T_NIGHT_n (Revenant nudge) | wren_vane_linked
P2.187a | wren_vane_linked + tell them             | wren_vane_met
P2.187b | wren_vane_linked + keep secret           | wren_vane_secret_kept
P2.188 | wren_vane_linked                         | J.silversliver_forecast
P2.189 | met_lynn                                   | J.moon_rumour
P2.190 | J.moon_rumour + full-moon T_NIGHT + I.binoculars | J.moon_digits
P2.191 | J.moon_digits                              | moon_line_open, moon_calls_n
P2.192 | moon_calls_n >= 3                          | J.moon_pirate, moon_pirate_known
P2.193 | met_valiant + I.seashell                   | I.groten (max 3/Day), J.valiant_silver_1
P2.194 | Coffee-Headed Man present                  | fisherman_awake, F_COFFEE
P2.195 | W_PAPER_n + (I.times_today on sand or Revenant gust) | ravenhill_saved, J.ravenhill_clipping
P2.196 | Market open + found items                  | I.groten
P2.197 | I.gha_token x4 -> I.birdseed; 3 feeds on 3 Days | crows_taught, daily I.groten, F_EBENEZER
P2.198 | met_ingrid (Watcher talks)                 | ingrid_calm_n, J.ingrid_flowers
P2.199 | W_TENTACLE + met_rookbys + high tide       | rook_home, I.pirate_bell, J.moon_digits
P2.200 | ingrid_calm_n = 3 + ACT_3                  | town_flowers
P2.205 | P2.13 + moon_pirate_known + ACT_3 + I.copper_wire (+ detector or low-tide trench) | beach_line_live
P2.206 | beach_line_live + T_NIGHT                  | moon_line_beach, J.moon_view
P2.207 | 2 of {J.valiant_silver_1, J.moon_view, J.silversliver_forecast} + W_SILVERSLIVER | valiant_silver_known, J.valiant_silver
P2.201 | met_tobias + Day                           | met_nimbus, J.nimbus_wants
P2.202 | met_nimbus + 1 fact (face/number/name)     | nimbus_fact_n +1
P2.203 | nimbus_fact_n increments                   | J.nimbus_vision_1..3 (vision 2: one free Moon call)
P2.204 | nimbus_fact_n = 3                          | nimbus_eye_seen, J.nimbus_ledger
P2.208 | met_nimbus or book_recognized              | watcher_book_borrowed, watcher_tally_n
P2.209 | watcher_book_borrowed (+1 per Day)         | watcher_tally_n (display; never collected)
P2.210 | watcher_tally_n >= 5                       | J.watcher_book
P2.211 | watcher_tally_n >= 5 (+ optional I.groten) | watcher_tally_forgiven (optional)
P2.212 | I.pages_memo + heard_fee_signer | thorne_shaken, J.thorne_ledger
P2.213 | thorne_shaken + board read (P2.165) | J.ledger_before_ships, I.thorne_page, H57
P2.214 | elsie_quest | I.moon_shells_7
P2.215 | I.moon_shells_7 + night | J.pale_child_moon, H58
P2.216 | heard_jay_scraps + I.thorne_page | jay_column_whole, J.cut_column
P2.217 | jay_column_whole + radio on (P2.163) | H59
P2.218 | heard_0915 | radio_0915, J.merriweather_waltz
P2.219 | radio_0915 + fog night | I.dance_card, I.fedora_band, H56
P2.220 | P2.21 completed | F_DUAL, CS.29
```

**Pier Echo fragments (P2.78) [PROPOSAL]:**
| id | Fragment (Echo, terse) | Who / which visit catches it | Flag | Decodes against |
|---|---|---|---|---|
| EF1 | *"Three turns of the Apology."* | Watcher, 1st visit (after P2.68) | `echo_frag_knot` | Knot dictionary p. 9, *Hangman's Apology* (`I.knot_book`) → three chalk marks **III** on the cave wall (P2.38) |
| EF2 | *"Where the tide book used to sit."* | Revenant, 1st visit | `echo_frag_tidebook` | The empty shelf where the tide table lay (P1.05, Pier Library) → the path runs under the Library pilings, then up into the cave |
| EF3 | *"Past the second echo."* | Revenant, 2nd visit; or Magdalene, any visit | `echo_frag_second_echo` | The cave hallway's second torch, where your voice comes back twice (R2.12) |
| EF4 | *"Twenty-three. Keep it under."* | Watcher, 2nd visit | `echo_frag_23` | Batch 23 in the Harbour Calm memo (P2.66), Form 23 / Specimen 23, the crate combination (P1.07), and the Midnight Caller's dig nights (P2.12) |
| EF5 | *"The one who hides with the seals."* | Magdalene (her spirit gauge twitches), any visit | `echo_frag_seals` | Selkie (P2.40); misdirect: Sirena's buoy seals (Ep219) |
| EF6 | *"Bury Thursday. Raise Sunday. Ask no fog."* | Any character, 3rd visit | `echo_frag_schedule` | The memo's distribution schedule; Echo dig nights (P2.12) |
Rules: fragments repeat on later visits until caught (no miss); flags persist; 2 fragments = `observe_pier_long_enough`. Lock: `REQ: observe_pier_long_enough + later_cave_or_selkie_context → UNLOCK: hooded_echo_hideout_path`.

**PDC lines (Master Bible §7 format):**
```
id    | REQ                                   | UNLOCK                    | CLUE (must exist before the obstacle)
P2.77 | P2.16 + telescope_saw_pages_stand       | liquid_lief_table         | crate stamped LIQUID LIEF on the Market pier; Pages calls out "free tonic"
P2.78 | P2.77 (after telescope_saw_pages_stand)  | observe_pier_long_enough  | the Echo never looks away from the crate; journal: "It talks to the crate"
P2.79 | P2.78 + (P2.38 or F_SELKIE_KNOWN or telescope_saw_selkie_cave) | hooded_echo_hideout_path  | cave chalk III, second torch's double echo, Selkie's seals
P2.86 | (Watcher reading on beach bench)           | know_pier_library   | Library stamp on the flyleaf
P2.87 | P2.86 + P2.68                                | know_late_fee_and_groten | late notice tucked in the page
P2.88 | P2.87 + P2.77 (so after telescope_saw_pages_stand) | reinforced_late_loop + groten_locations | folded Groten note
P2.89 | find_missing_brother_pamphlet + (≥1 J.octo_note or Sea Lab seen) | librarian_brother_thread | pamphlet behind the returns slot; feeds P2.47
CS.18 | sighting_1_beach_bench (= first_watcher_reading_sighting) | book_recognized + know_pier_library | Watcher seen reading on the beach bench (moved from Pier 3 bench, v23)
```

#### Act 2: Washed ashore
| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P2.16 | R1.01 | **[CANON]** Open the PSY-CORP Pharmaceuticals crate that washes ashore | Washes up at the first `T_DAY_n` of Act 2; `I.crate_code` (P1.07) on its combination lock | `I.neon_jar` ×3 (glowing neon-green jars, **toxic**) [CANON]. Uses: 1 barters with Rummage (P2.22); 1 cleans the seahorse plaque (P2.19); 1 carries into Act 3 as lamp/evidence [CANON-approved]. Triggers `W_SCI_n` (scientists hunting the jars) | H1 *"PSY-CORP's Sea Lab dropped something. Its lock wants the number from the window."* | Mouth (drink): *"It's toxic. I'm dead, not reckless."* |
| P2.19 | R1.01 | **[CANON statue; puzzle PROPOSAL]** Read the embossed inscription on the tall pearl seahorse statue that washed up | `W_SEAHORSE`; Eye: plaque is crusted green-black; Hand with `I.neon_jar` cleans the metal so the carved letters show | `I.inscription` (text TBD; proposed: a line naming the lighthouse's first keeper, used as a specific question for Rummage in P2.23) | H1 *"The seahorse has something to say, under the crust."* H2 *"PSY-CORP's poison would eat anything. Even tarnish."* | Hand without jar: *"Pearls don't scrub. They sulk."* |
| P2.17 | R1.02 | **[CANON views; ship tie-in PROPOSAL]** New lens views once Act 2 starts: the **PSY-CORP Sea Lab** from afar only (scientists, the crate's empty cradle; **no visiting the Sea Lab in v1** [CANON]), the **inside of the blimp**, and **pirates on a pirate ship**. After P2.21, the pirate ship is recognisable as **Rummage's stolen ship** (his peg-leg carving on the figurehead), and aboard is something of his: proposed **his engraved brass compass**, hanging by the wheel | `F_LENSES`; ship tie-in needs P2.21 | `J.rummage_ship` journal entry (ship's new name, where it docks, the compass). Telling Rummage (P2.23) earns his trust: a specific Act 3 answer and a promise *"when I buy her back, you ride free"* | H1 *"The Watcher sees further than he lets on. Ask him to look again."* H2 (after P2.21) *"A peg leg carved on that ship's figurehead. I know a man with one of those."* | Pirates wave back. The Watcher lowers the lenses, embarrassed |

#### Convergence and hand-off
| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P2.20 | R2.02 → R2.07 | Launch the canoe from Pier 5 at dawn | KEY A + KEY B + KEY C; Anchor at the launch | Trip; whale surfaces (`W_WHALE`) and settles alongside Pier 5 [PROPOSAL]; fishermen take Polaroids → `I.polaroid_whale` | H1 *"A permit, two anglers and a clear dawn."* | *"You paddled in 1919."* |
| P2.21 | R2.08 | **[CANON]** Meet Rummage, the peg-legged man in the whale | `W_WHALE`; the whale keeps its mouth open by the pier; walk straight in [CANON] | He **can see the Revenant** (the only one besides the Watcher) [CANON]. Rules: collects **unique** objects, **barters**, answers only **specific** questions. Backstory [CANON]: he sailed one of Grey Harbour's pirate ships; it was stolen; he's saving Groten to buy it back and never leaves the whale. Gives the mission → P2.27 | H1 *"A man lives in the whale with a wooden leg and very particular tastes."* | *"Mind the peg. Mind the acid. Mind your manners."* |
| P2.22 | R2.08 | Barter for something he values (still works as in v2) | One unique object: `I.neon_jar` (best), or as a fallback `I.polaroid_whale` ("a picture of my house from outside!"), **or** finishing his bounty (P2.27) [PROPOSAL alt route]. Non-unique items (Groten, Jelly Joy) are refused with a gag | `F_RUMMAGE_TRADE`; `I.lighthouse_key` [CANON: Rummage can give it] | H1 *"He trades only in one-of-a-kinds. What do I have that nobody else does?"* | Offer Jelly Joy: *"I have nine hundred of those. They fall in the blowhole."* Offer Groten: *"That's for the ship fund, not for trade. Find me more."* |
| P2.23 | R2.08 | Ask a specific question | `F_RUMMAGE_TRADE`; Item-gated question choices built from journal entries (lamp number, fortune ticket, badge, `I.inscription`, `J.rummage_ship`, `J.psycorp_photo`). Vague questions get vague answers | Act 3 clues (what the light is for, the rig) [content = open question]; Rummage points out the key on his hook if it hasn't been traded yet | H1 *"He answers exactly what you ask. Ask exactly."* | "What's the meaning of life?" *"Specific, please."* |
| P2.27 | R2.08 → R1.01, R2.09, under Piers 3/5 | **[CANON mission; numbers PROPOSAL]** Rummage's Groten bounty: he lends his metal detector **to the Watcher** [CANON v18] to sweep certain areas | Talk after P2.21; Rummage hands `I.metal_detector` to the Watcher at the whale's mouth (Watcher's pockets, no Revenant slot); the Revenant spots a sweep spot and asks the Watcher to sweep it (or, after P2.68, play as the Watcher); returned when the coins are handed in. Glowing sweep spots: beach dunes, Lighthouse Beach sand, under Pier 3, under Pier 5 | **Detector Groten are a separate pool:** 1 per spot, 4 total, one-time, only findable with the detector. Hand in **3** → `F_BOUNTY_DONE` (alt route to the key in P2.22) + he lets you keep the 4th. Never conflicts with Thread B: Salvoltar (2) + Nuggets (1) are paid before the canoe from the daily sources (P2.05/06/15), and the detector can't reach Act 2 spots until after P2.21 | H1 *"A man saving for a ship he can't sail. He hears coins in the sand; the Watcher can carry the ears."* H2 *"The detector hums near metal. The dunes hum loudest."* | Detector over the Watcher's journal: *beep*. *"Paperclip."* |
| P2.24 | R2.07 → R2.09 or piers | Go back to the piers, or go on to the lighthouse beach | Choice; returning is safe (relaunch any dawn) | Lighthouse Beach: fishermen dig for worms; **clues hidden in the bushes and on the beach** around the lighthouse [CANON] (proposed: the digits of Hawthorne's number, one in a bush, one in a footprint, one under the worm spot) | H1 *"Home is behind me. The light is in front."* | *"These worms are union."* |
| P2.25 | R2.09 | **[CANON]** Read Hawthorne Melody's note on the lighthouse door: he locked it and lost the key; phone him from a telephone booth once it's found | Eye on the door (the key doesn't open it yet: the Revenant won't break in on a man's light [PROPOSAL]) | `F_NOTE_READ`; number from the P2.24 clues | H1 *"The light's keeper locked himself out. He'd like a call."* | Hand on the lock: *"It's his key to turn."* |
| P2.18 | R2.01 | **[CANON]** Phone Hawthorne Melody from the Pier 1 booth | `I.lighthouse_key` + `F_NOTE_READ` + the number | He asks to meet at the lighthouse | H1 *"Found: one key. Owed: one phone call."* | Wrong number: the Midnight Caller, *"...shhh..."* |
| P2.26 | R2.09 | **[CANON]** Meet Hawthorne Melody, give him the key, take the tour (**the Watcher hands it over**: Hawthorne can't see ghosts) | P2.18 + P2.71 (the Watcher rows over) | He opens the lighthouse, gives a tour inside, says *"Come back any time."* → **HAND-OFF**: `Globals.set_act(3)` | H1 *"The lighthouse key came from inside a whale. Naturally."* | *"Mind the stairs. They're older than me, and crankier."* |

#### Optional
| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| P2.30 | R1.01 → R2.06 | MEAT Clown Convention (rare surprise) | `W_FLYER`: flyer washes up the Day after the whale | One-time Tavern event | H1 *"A flyer, wet and grinning."* | *"Ask me about our Angel Wings. No, don't."* |
| P2.31 | R2.03 | **[CANON]** Market Day: the MEAT Clown sometimes walks the Market pier with his sign, *"Squid-like MEAT Food Available NOW!"* | `W_MARKET_DAY` | Gag dialogue; can sell `I.meat_nuggets` as an alternative to P2.08 [PROPOSAL] | H1 *"It's Market Day. Something squid-like is for sale."* | *"Is it squid?" "It's squid-LIKE."* |
| P2.32 | R1.04 | **[CANON]** The Bureau-Crabs' 83rd Annual Company Party at the Bureau of Sand (replaces the dropped 3rd Annual Company Party) | After P2.04 [PROPOSAL] | One-time party scene; the widower's first smile | H1 *"Eighty-three years of paperwork. They're celebrating with more paperwork."* | *"Grog? It's stamped."* |

---

### 3.4 Arcade minigames and prizes (P2.51) [games CANON; numbers PROPOSAL]
| Game | Play | Tickets | Build cost note |
|---|---|---|---|
| Skee ball | Timing bar for power + angle (2 inputs), 6 balls | 0–10 | Small: one 2D scene, 3 sprites |
| Bowling | Same timing-bar code as skee ball, different lane art | 0–10 | Very small (reuses skee ball) |
| Pinball: MEAT Clown | Two flippers, one bumper set, ball physics in a 2D scene | 0–15 | Medium (physics tuning) |
| Pinball: Sea Serpent | Second table layout, same code | 0–15 | Small (reuses MEAT Clown table) |
| Videogame 1: "Gull Dodge" | Move left/right, dodge falling fish | 0–8 | Small |
| Videogame 2: "Tide Rush" | One-button jump | 0–8 | Small |
| Salvoltar | Fortune machine (P2.07), no tickets | — | Exists in the plan |
Every game can be skipped ("Let the machine play" = minimum tickets). Nothing required is behind a score.

**Prize counter (tickets):**
| Prize | Tickets | Use |
|---|---|---|
| Rubber squid | 5 | Gag; MEAT Clown reacts |
| MEAT Clown whistle | 10 | Gag; calls the MEAT Clown on Market Day (P2.31) |
| Finkman's "Wonder Kazoo" | 15 | Gag; Finkman wants it back (bonus Bottle of Laughter, alternative for P2.34) |
| Toy telescope | 20 | Gag (*"Everything is slightly bigger. Except my hopes."*) |
| **Tide-proof pouch** | 30 | **Tool: +1 inventory slot** |
| Mystery box | 25 | Surprise: one random gag item, or an 1822 Groten |

**Saving tokens:** spare tokens pay Ambrose's favours (P2.52) or the Salvoltar alternative (P2.07); they don't expire.

## 4. Item inventory

| id | Item | Found | Used | Consumable? |
|---|---|---|---|---|
| I.journal | Watcher's journal [CANON], soggy | R1.02, by the Pier Library (P1.01); can't be returned until his questions are answered | Always; P1.02, P1.06 | No |
| I.binoculars | Watcher's binoculars [CANON]: **not carried**; `F_LENSES` view while he raises them | R1.02 (P1.02) | P1.04, P1.07, P2.10, P2.17 | n/a |
| I.jelly_joy | Jelly Joy [CANON] | R1.01 Jelly Joy event, 3/Day | P1.04, P2.03, P2.11, P2.34; later update PL.01 (pirate guard) | Yes, respawns daily, so a spare is always available |
| I.crate_code | Crate combination [CANON beat] | Blimp window (P1.07) | P2.16 | No |
| I.tide_table | Tide table [PROPOSAL] | R1.03 (P1.05) | P1.06 | No |
| I.groten_bookmark | 1822 Groten [PROPOSAL] | R1.03 (P1.05) | P2.05 | Yes |
| I.harbour_pass | Form 8 [PROPOSAL] | R1.04 (P1.06) | Map | No |
| I.groten | Groten [CANON] | P2.05 (one-off); P2.06, P2.15 ×2 (1/Day each); detector spots ×4 (P2.27, one-time) | P2.07 (2), P2.08 (1), Rummage's ship fund (3, P2.27) | Yes, repeatable |
| I.metal_detector | Rummage's metal detector [CANON; v17: stays his loan, the Watcher doesn't carry one] | Loaned by Rummage (P2.27) | Sweep spots (P2.27); returned to him | Loan; takes a slot |
| I.watcher_compass | The Watcher's brass lie compass [CANON v17] | Watcher's pocket | P2.70; dialogue checks | No (Watcher) |
| I.watcher_lamp | The Watcher's very bright pocket light [CANON v17] | Watcher's pocket | P2.38, signals, PL.01 alt | No (Watcher) |
| I.knot_book | Knot-tying dictionary [CANON v17] | Watcher's pocket | P2.20, P2.71, gags | No (Watcher) |
| I.squid_loaf | MEAT Clown Squid-Like Ocean Loaf [PROPOSAL product] | MEAT Clown, Market Day, 3 Groten | P2.72 | Yes |
| J.cooeeoh | The stolen ship's old name, mooring, new-moon run, guard's sweet tooth (journal) | P2.76 | P2.60/P2.72/P2.75; RL.01/PL.01 | No |
| J.atlantean_whisper / J.tank_b_overheard / J.whale_headlines | Eavesdrops; Times whale headlines (journal) | P2.73, P2.74, `W_WHALE_BREACH` | Endings 2, 4; P2.72 gate | No |
| J.rummage_final / J.pages_lie | Rummage's last words; Pages caught lying (journal) | P2.72, P2.70 | Ending 5; Endings 3/4 | No |
| I.brass_compass | Rummage's engraved brass ship compass [CANON, later update]; twin of the Watcher's lie compass [PROPOSAL] | RL.01 pirate ship (PL.01) | PL.02, returned to Rummage | Yes (returned) |
| I.bottle_of_laughter | Bottle of Laughter [CANON goods] | The Marvelous Finkman (P2.34, or free via P2.43) | P2.34 | Yes |
| I.ghost_photo | Tourist Polaroid with the Revenant in it | Tourist (P2.44) | Show Vane Brackett | No (journal copy `J.ghost_photo`, so it can be dropped for space) |
| I.psycorp_photo | Tourist Polaroid of PSY-CORP dumping jars | Tourist (P2.45) | P2.23, scientists, Act 3 | No (journal copy `J.psycorp_photo`) |
| J.vane_dream | Vane's submerged-city dream (journal) | P2.44 → Vane | Selkie thread / Act 3 | No |
| I.lookout_key | Stair-gate key [PROPOSAL] | R2.03 lantern merchant (P2.34) | P2.35 | Kept |
| I.brother_lantern | Lantern merchant's peace-offering lantern | R2.03 (P2.34) | P2.42, ends on the Lookout flagpole | Yes |
| J.keeper_tale | Keeper's tale (journal) | P2.42 | P2.37 (second rumour source); Rummage ship hint | No |
| I.white_lace | Scrap of white wedding lace | R2.12 (P2.38) | P2.40 | No |
| J.blanket_buyer | Market rumour (journal) | P2.33 | P2.37 | No |
| J.watcher_supplies | Telescope sighting (journal) | P2.36 | P2.37 | No |
| J.siren_buoy | Overheard line (journal); **false lead** | P2.39 | P2.41 | No |
| J.not_sirena | Buoy theory struck out (journal) + Sirena's lyrics | P2.41 | P2.40 | No |
| J.rummage_ship | Rummage's stolen ship + compass (journal entry) | Lens view (P2.17) | P2.23 | No |
| I.shell_anklet | Anklet [PROPOSAL] | R1.02 (P2.03) | P2.04 | Yes |
| I.psycorp_badge | PSY-CORP badge [PROPOSAL] | R1.02 (P2.03) | P2.23 question; Act 3 [CANON] | No |
| I.canoe_permit | Canoe permit [PROPOSAL] | R1.04 (P2.04) | P2.20 | No |
| I.gha_token | GHA Tokens [CANON] | Coin machine, 4 per Groten (P2.51) | Games, Salvoltar (8), Ambrose (P2.52) | Yes (one slot for the whole stack) |
| I.gha_ticket | Arcade tickets | Games (P2.51) | Prize counter | Counter, no slot |
| I.tide_pouch | Tide-proof pouch (prize) | Prize counter, 30 tickets | +1 inventory slot | No |
| J.frog_tests / J.frog_tavern / J.frog_library / J.frog_bureau / J.frog_pattern / J.frog_answers | Frog-rain clues (journal) | P2.48–P2.50 | P2.50, P2.47, P2.25, P2.37 | No |
| I.corvus_report | Magdalene's signed report + sightings | P2.57 | Ending 3; alt route to I.psycorp_photo | No |
| J.giles_slip / J.atlantean_word / J.salvoltar_reading | Magdalene's interviews (journal) | P2.54–P2.56 | Endings 4 and 2; flavour | No |
| I.atlantean_pearl | Pearl from Selkie's hair | Raven reply (P2.59) | Ending 2 | No |
| J.selkie_reply / J.vane_reply / J.rummage_reply / J.corvus_postscript / J.oliver_reply | Raven replies (journal) | P2.59–P2.62 | Endings 2, 5, 3, 4 | No |
| I.pages_memo | Professor Pages' missed memo (Harbour Calm Trial) | R2.06 spittoon (P2.66) | Evidence ending; P2.67 | No (journal copy `J.pages_memo`) |
| J.pages_questions / J.pages_memo / J.giles_panic | Pages thread (journal) | P2.64–P2.67 | P2.65; endings 3 and 4 | No |
| I.ship_token | Rummage's ship's token, kept by Brandy | R2.06 (Brandy) | P2.75 (carried/sent and returned) | No (returned to Brandy) |
| J.brandy_token | The token's old ship name + Rummage's note (journal) | P2.75 | Ending 5 flavour | No |
| I.book_B1 / I.book_B2 / I.book_B3 | Library books (one out at a time) | R1.03 (P2.81) | P2.83 | Returned |
| I.late_notice | Late notice, two stamp boxes | Bureau-Crab (P2.82) | P2.82 | Yes |
| I.brother_pamphlet | MISSING: Oliver Mantleby pamphlet | R1.03 (P2.89) | P2.47, P2.89 | No |
| I.juniper_poster | MISSING: JUNIPER poster (one tears loose) | R1.01 (P2.85) | Thread A | No |
| ~~I.nails / I.rope~~ [SUPERSEDED v25b] | Stair repair parts (Route 1; small, Revenant-carryable; planks stay in the world, hauled by Ezra's boy) | Brandy or Ezra; Pier 5 fishermen | P2.92 | Yes |
| ~~I.form_12~~ [SUPERSEDED v25b] | Stair Repair form (Route 2) | R1.04 Bureau | P2.92 | Yes |
| I.echo_robe | Hooded Echo robe (druid-style wrap) | R2.12 hideout (P2.99) | P2.100, P2.101 | No (worn/removed) |
| I.robe_slip | Folded slip: 2-3-0-3 | robe pocket | P2.101, P2.102 | No |
| J.selkie_room / J.psycorp_orders / J.psycorp_line / J.safe_order | Journal entries (v24) | P2.97, P2.100–P2.102 | Act 3 hooks | No |
| I.typewriter | Salt-crusted Caligraph No. 2, PSY-CORP typing-pool plate; **big: Watcher carries, Revenant can only knock it upright** | R1.01 (P2.107) | P2.108 → shack | No |
| I.forged_transfer | Typed PSY-CORP order: "Specimen No. 8 to the Bureau for inspection" | R2.10a (P2.109) | P2.110 Bureau basket | No |
| I.letter_c / I.letter_b | Typed letters (C: Library to the Lab; B: Echo telegram text, read aloud) | R2.10a (P2.111, P2.113) | Bureau basket / Pier 1 booth | No |
| I.tip_n | Typed anonymous tip (one at a time) | R2.10a (P2.115) | Times tips box | No |
| I.polaroid_n | Tourist Polaroids of events (spare evidence) | tourists (P2.121) | P2.22, P2.23, P2.57, Corvus | Journal copies |
| I.tuning_forks | Finkman's Tuning Forks of Tempus Reversus: **stay with Finkman** (beam on request, `F_FORKS`) | Finkman (P2.122) | P2.123, P2.124 | — |
| I.keeper_log / I.wilted_bouquet / I.old_rope | Old things for the beam (Watcher carries) | Hawthorne / Selkie / night market (P2.130; or Pier 5) | P2.123 | Revert at Anchor if overshot |
| I.new_rope | Rope made new by the beam (unique to Rummage) | P2.123 | P2.22 alt | No |
| I.reading_glasses | The "Spectral" spectacles: really reading glasses; Watcher's (micro view 1, `F_SPECS`) | Finkman (P2.43/P2.126) or Rowena's tray | P2.128 | Kept |
| I.magnifier | Corvus's brass loupe or Hawthorne's lamp-lens chip (micro view 2, `F_LOUPE`) | P2.127 | P2.128, P2.102 alt | Kept |
| I.hawthorne_bottle | Selkie's latest Hawthorne bottle (Watcher carries, optional) | R2.12a (P2.134) | P2.136 reply | No |
| I.eel_bucket | Silver bucket of 8 Humanfish (Watcher only; hums near the Revenant) | R2.13 (P2.140) | P2.141–143 | No |
| I.kippers / I.kelp / I.lugworms / I.pearl_flake / I.pickled_cucumber / I.scurvy_orange / I.seaglass_salt / I.rum_tot | Feeding ingredients (Watcher carries; the Revenant knocks loose or nudges) | P2.141–143 | Cookie's grill | Re-gatherable |
| I.eel_nell | Nell, the one eel who stays (in a jar; electric) | P2.144 | Ferris night motor; later dead machines | Kept |
| I.pirate_log_page | Pirate captain's log page from the Tavern safe | R2.06 (P2.151) | Lore | Kept |
| I.frozen_nuggets | Box of frozen MEAT Clown MEAT Nuggets (not the Arcade bait tin) | R2.14s (P2.158) | P2.160 | Used |
| I.frying_pan | The Surfers' frying pan (lent) | R1.01 night (P2.159) | P2.160 | Returned |
| I.cooked_nuggets | Pan-fried MEAT Nuggets, box of 12 | P2.160 | P2.161, P2.162 | Used |
| I.walrus_whistle | Brass Walrus Society whistle, off Sir Reginald's tusk | P2.161 | Wave 4 / calls the Surfers (opt.) | Kept |
| I.posy | Ingrid's posy (lavender / marigolds / forget-me-nots) | Ingrid (P2.230) | P2.232–234 | Yes (1 per Day) |
| I.bait_bucket | Mrs. Crumb's bait bucket (lent) | R2.14s (P2.236) | P2.236 | Returned |
| I.radio_codes | Scribbled frequency list (journal page, auto) | P2.164–168 | radio | Kept |
| I.passenger_list | 1842 Overland Express passenger list (8 names, one rubbed out) | R2.15 trunk (P2.170) | P2.172 | Kept |
| I.coach_horn | Brass post horn (calls the Passengers out) | Wick (P2.172) | P2.169 repeat | Kept |
| I.oldman_book | The Watcher's own battered *The Old Man and the Sea* (canon book; margins readable with `F_SPECS`) | carried | P2.180 | Kept |
| I.rope | Coil of rope (Mrs. Crumb, 1 Groten) | R2.14s (P2.158) | P2.182 | Used |
| I.seashell | Seashell | R1.01 tide line, 3/Day | P2.193, P2.196 | Yes |
| I.birdseed | Sack of birdseed (3 feeds) | Cookie, 4 GHA tokens | P2.197 | Yes (re-buyable) |
| I.times_today | Today's Grey Harbour Times | hawker, 1 Groten (or a reader's discard) | P2.195 | Yes |
| I.copper_wire | Coil of copper telegraph wire | Mrs. Crumb, 1 Groten | P2.205 | Yes |
| J.valiant_silver_1 / J.moon_view / J.valiant_silver | Valiant–Silversliver clues | P2.193 / P2.206 / P2.207 | P2.207 | No |
| I.pirate_bell | Brass ship's bell, "CRATER 2728" | Little Rook (P2.199) | alt P2.191 | No |
| J.moon_rumour / J.moon_digits / J.moon_pirate | Moon line clues | P2.189–192 | P2.191 | No |
| J.ravenhill_clipping | Barnaby's clipping: a tide table misprint (flavour, + Tip box line) | P2.195 | Tips (P2.116) | No |
| J.ingrid_flowers | Ingrid's flower list (Latin/German names) | P2.198 | P2.200 | No |
| I.oliver_token | Oliver's brass-tagged borrower's token, No. 8 (Rowena's thank-you, option A chosen) | R1.03 (P2.105/P2.106) | Part two: Sea Lab Tank Room B lab ID check | No |
| I.almanack | *The Wanderers' Almanack for Harbour Folk* (Library copy, due 1891) | Vane's shack (P2.104) | P2.105 | Returned |
| I.liquid_lief | Liquid Lief sample jar [CANON product] | Pages' table (P2.77); cache (P2.79) | Optional restorative (one NPC calm, once); Mouth = drink (`lief_drunk`), else `lief_kept` | Yes (drink consumes it) |
| J.liquid_lief / J.echo_fragments / J.echo_payroll | Liquid Lief; Echo fragments EF1–EF6; Echo payroll ledger (journal) | P2.77–P2.79 | P2.79; Endings 2, 3 | No |
| I.fortune_ticket | Fortune ticket | R2.05 (P2.07) | P2.09, P2.23 | No |
| I.meat_nuggets | MEAT Clown Ocean Nuggets | R2.05 (P2.08) | P2.09 | Yes |
| I.lamp_number | Lighthouse number [PROPOSAL] | P2.10 | P2.14 | No |
| J.octo_note_1..6 | Brother Octopus's (Oliver Mantleby's) notes from PSY-CORP lab bottles (journal) | Bottles (P1.08, P2.46, Act 3 final) | P2.47 | No (journal only) |
| J.mantleby | Rowena's surname + brother (journal) | P2.47 | Ending cliffhanger | No |
| I.neon_jar | Glowing neon-green jars ×3 [CANON] | PSY-CORP crate off the Sea Lab (P2.16); toxic | 1 → P2.22; 1 → P2.19; 1 → Act 3 [CANON] | Partly |
| I.inscription | Seahorse inscription (journal entry) | R1.01 (P2.19) | P2.23 | No |
| I.polaroid_whale | Whale Polaroid (the fishermen's camera; tourists use the same Polaroids, so photos are a known thing in town) | R2.07 (P2.20) | Fallback trade in P2.22 | Yes if traded |
| I.lighthouse_key | Lighthouse key [CANON] | Rummage (P2.22: jar, Polaroid, or bounty) | P2.18, given to Hawthorne in P2.26 | Yes |

---

## 5. Open questions for CEC (all 13 resolved Oct 16, 2026)
1. ~~Pier mapping~~ **Resolved:** 1–5 west to east; mapping stands (§2.0).
2. ~~Market~~ **Resolved:** enterable booths/tents, Market Day MEAT Clown (R2.03, P2.31).
3. ~~Journal and binoculars~~ **Resolved:** journal found soggy near the Library, kept; binoculars stay with the Watcher (P1.01, P1.02, P2.17); inventory cap added.
4. ~~Rummage~~ **Resolved:** he can give the key; office/lab in the whale, walk in through the open mouth from the pier (v3) (P2.21–22). *Still open: his possessions and his Act 3 answers.*
5. ~~Neon jars~~ **Resolved:** toxic; trade + lamp/evidence + seahorse cleaning (P2.16, P2.19). Plant-growing kept as a spare use.
6. ~~Jelly Joy vs. crate~~ **Resolved:** crate falls off the Sea Lab, scientists escalate (`W_SCI_n`); Jelly Joy is a separate crowd event (P1.03).
7. ~~Lighthouse~~ **Resolved:** Hawthorne Melody (he) locked it and lost the key; note, phone call, meeting, tour (P2.25, P2.18, P2.26).
8. ~~Crab wife~~ **Resolved:** Juniper; close-ups/crunch/satisfaction, nearly forgotten (P2.02–03).
9. ~~Fishermen~~ **Resolved:** found in the Tavern; friends with the pier fishermen.
10. ~~Echoes' dig~~ **Resolved:** the telephone wire (P2.12).
11. ~~Act 3~~ **Resolved:** carry over the badge, the jars, the rig.
12. ~~MEAT Clown events~~ **Resolved:** 3rd Annual Company Party dropped; Bureau-Crabs' 83rd Annual Company Party instead (P2.32).
13. ~~Slang~~ **Resolved:** period sea slang (§1.2, §6).

**v3 Rummage canon applied:** metal detector, sees the Revenant, walk-in whale mouth, stolen pirate ship / ship fund, never leaves the whale, Groten bounty (P2.21, P2.22, P2.27, P2.17).

**v12 still open:** frog-rain timing; the overheard Watcher lines and shelter clues are proposals; ticket prices and prizes; whether the Watcher's skee ball partner is the cashier; Ambrose's favours; minigame build budget.

**v10 still open:** Finkman's look and his other gadgets; tourist counts and the every-3rd-Day rhythm; who the photo tourists are (name bank?); whether the PSY-CORP photo stops the scientists or just proves things.

**v6 still open:**
- ~~Selkie vs. Sirena~~ **resolved v7:** different characters (§8); the buoy line is a bystander's mistake (P2.39 → P2.41 misdirect).
- Why the Atlanteans want Selkie back; whether Selkie stays in Act 3.
- ~~Staircase reference image~~ **resolved v8:** it's the built cliff stairs + lookout (`world-expansion-v6/ZONES.md` zones 12–14).
- ~~Market pier label~~ **resolved v7:** Market along the building pier (Pier 3); ~~westmost cave pier~~ resolved (not modelled). ~~Pier 5 build~~ **resolved v9:** Boathouse slipway (smaller pier later if crowded). ~~Lookout keeper / lantern merchant~~ **canon-approved v8.** Named v9: Vane and Alistair Brackett. Open: the ship-thief hint details.
- Where exactly the bush row and cave sit at the stair foot (needs a cave mesh and torch lights).

**Still open (new):** Rummage's possessions on his shelves; ~~whether the compass is ever retrieved~~ **resolved v4:** yes, in a later update (§7, PL.01–PL.02); ~~where the ship docks~~ **resolved v5:** off the NW cliff at the end of the building pier; ~~is the building pier Pier 2?~~ **resolved v6:** building pier = PierMain (Pier 3), placed by built geometry; bounty size (3 of 4) and sweep spots; the ship's new name and who stole it; the seahorse inscription text (P2.19); Hawthorne's phone number and clue placement (P2.24); Market tent interiors and what they sell to the plot; Market Day frequency; inventory slot count; how the key gets to Rummage (backstory).

---

## 6. Slang glossary (dialogue) [CANON list]
Fit each word to who's speaking and where: sailors and fishermen use the water words; Tavern regulars the drink words; Bureau-Crabs the stiff, legalistic ones (*sea lawyer*, *toe the line*); Rummage the salvage words; pirates the *freebooter* lot.

| Group | Words | Best speakers / places |
|---|---|---|
| On the water | three sheets to the wind, splice the main brace, scuttlebutt, dead reckoning, taken aback, know the ropes, cut and run, by the mark, bitter end, hard up | Fishermen, Watcher, piers |
| People | old salt, Jack tar, sea lawyer, landlubber, blowhard, swab, nipper, loblolly boy, freebooter, crimp | Tavern, Bureau, pirates on Piers 2/4 |
| Actions | go on the account, shanghaiing, press gang, peach, strike colours, clap in irons, toe the line, flogging a dead horse, pipe down, belay that | Bureau-Crabs, pirates, Hooded Echoes (*pipe down*, *peach*) |
| Drink and mischief | grog, blue ruin, stingo, wallop, bamboozle, hornswoggle, flimflam, bilge, blind pig, son of a gun | Tavern, MEAT Clown, Market merchants |
| Things and places | scupper, jury-rigged, dunnage, deadlight (eyes), rummage (salvage, water-damaged goods), slops, hooker (an old fishing boat), oakum, lobscouse, smashed to flinders | Rummage, Market, Watcher (*deadlights* for the binoculars) |

---

## 7. Later updates (post-launch content) [CANON idea; details PROPOSAL]
In a later update, part of **Rummage's stolen pirate ship** becomes a visitable area. These ids are reserved now so nothing renumbers later.

| id | Room | Key hotspots | NPCs |
|---|---|---|---|
| RL.01 | **Rummage's stolen ship (deck section)**, docked **off the NW cliff at the far end of the building pier** [CANON, resolved v5; see `reference/maps/cec-pier-map-2026-10-16.jpg`]: the longer pier that continues behind the building toward the ship | Gangplank entrance; deck; the wheel with the **brass compass** hanging by it; crates | **Pirate guard** blocking the entrance [CANON]; pirates (ambient) |

| id | room(s) | goal | needs | gives | hint lines (journal) | optional gag |
|---|---|---|---|---|---|---|
| PL.01 | RL.01 | **[CANON]** Sneak past the pirate guard and grab Rummage's compass. Mortimer's tip (P2.76: the guard's sweet tooth) points here. | `J.rummage_ship` (P2.17) + `I.jelly_joy` given to the guard. Two paths [CANON]: **A** he falls asleep and you sneak aboard; **B** he becomes friendlier and lets you aboard to find something for Rummage | `I.brass_compass` (either path) | H1 *"That pirate guards the plank like it owes him money. PSY-CORP sweets make everyone generous."* | Without candy: *"No ghosts aboard. Ship's rules. ...Since when are there ghosts?"* |
| PL.02 | R2.08 | **[PROPOSAL payoff]** Return the compass to Rummage | `I.brass_compass` | Big Rummage payoff: a unique gift from his shelves (TBD), and he logs the ship-fund progress | H1 *"Something of his came home before he did."* | *"She still points to the whale. Good girl."* |

**Reaching the dock [CANON v7].** The building pier is **PierMain = Pier 3**, with the Market along it. In the later update a back path opens from the Market / far end of Pier 3, past the pier shack, out to RL.01 (galleon water, `ZONES.md` zone 2). CEC's map labels this "pier 2"; per CEC's "place where easiest" we keep the built layout and our numbering.

**PL.01 two paths [CANON].** After eating the Jelly Joy the guard either:
- **A, asleep:** dozes off, and the Revenant sneaks aboard and takes the compass.
- **B, friendlier:** grows chatty and lets the Revenant aboard "to find something for Rummage", and the compass is that something.
Which path happens: proposed by dialogue choice when giving the candy (Gag "Sweet dreams" → A, Flavor "Share it with a friend" → B), so both are reachable on replay. Both give `I.brass_compass`.

**Jelly Joy check:** Jelly Joy is used in P1.04, P2.03, P2.11, P2.34 and PL.01. Every one of these is safe because the Jelly Joy event (P1.03) repeats every Day; a player who has run out just Anchors to the next Day. No dead end.

```mermaid
flowchart TD
  JS[/"J.rummage_ship (P2.17)"/]
  JJ[/"I.jelly_joy (P1.03, daily)"/]
  MK["R1.02 Pier 3 end, past the pier shack"]
  PL01["PL.01 Give the pirate guard a Jelly Joy"]
  PA["Path A: guard falls asleep, sneak aboard"]
  PB["Path B: guard turns friendly, lets you aboard"]
  IC[/"I.brass_compass"/]
  PL02["PL.02 Return the compass to Rummage"]
  JS --> PL01
  JJ --> PL01
  MK --> PL01
  PL01 --> PA --> IC
  PL01 --> PB --> IC
  IC --> PL02
```

---

## 8. Character sheet (v7) [CANON]
- **The Revenant** [CANON 2026-10-16]: in life, Hawthorne Melody's great-grandfather, the lighthouse's first lamp-maker. How he died and the rest of his story are Act 3 proposals (`BRAINSTORM.md`).
| Character | Who | Look | Notes |
|---|---|---|---|
| **Sirena** | A Siren / mermaid who sings on the buoy under the moonlight | Younger (20s); sea-foam-green skin; darker green hair; mermaid tail/fin instead of feet; two arms; shell top | **Not Selkie.** Her lyrics are journal entries (§1.1). Seen through the Watcher's lenses at night (P2.41) |
| **Selkie** | An Atlantean "Swim-away Bride"; the Watcher has been hiding her in the torch-lit cave, bringing food and blankets; he found her on Grey Harbour's beaches | Older; light neon-green skin; Atlantean pearls around her neck and in her hair; the white wedding gown she wore the day she swam away from her wedding; fins on neck, arms and possibly back; humanoid arms; webbed fingers and toes | Revealed in P2.40. Sought by three Atlantean men (P2.39) |
| **Vane Brackett**, lookout keeper [CANON-approved] | Keeper type with waking dreams of submerged cities (seeds the Atlantis/Selkie thread); keeps the Lookout because Hawthorne Melody keeps the lighthouse; fell out with his brother | TBD | P2.42 |
| **Alistair Brackett**, lantern merchant [CANON-approved] | Vane's gloomy brother: melancholic poet who writes on sea-salt parchment; Market booth | TBD | P2.34. Name bank lists "Alistair Vane"; surname changed to Brackett so the brothers match |
| **The Marvelous Finkman** [CANON] | Snake-oil salesman; sells the Bottles of Laughter; roams: Market, a random pier with a crowd watching a new gadget, or the beach selling to tourists | TBD | P2.34, P2.43; `W_FINKMAN_n` |
| **Tourists** [CANON] | Arrive every few days, take lots of Polaroids; more each act | TBD | P2.44, P2.45 |
| **Librarian Rowena** (octopus) | Pier Library's librarian; stores ink in glass jars. Known as just "Rowena" at first; later revealed as **Rowena Mantleby** [CANON v13] | TBD | P1.05, P2.47 |
| **Oliver Mantleby** ("Brother Octopus") [CANON v13] | Rowena's brother, trapped at the PSY-CORP Sea Lab, sending notes in stoppered PSY-CORP laboratory bottles hoping for rescue. The player knows him only as "Brother Octopus" until P2.47 reveals his name with the surname | Not seen in v1, except a tentacle at a window | P1.08, P2.46–P2.47; part two |
| **Specimen 23** [CANON] | The surviving frog, tested on at the PSY-CORP Sea Lab; answers questions (P2.50) | Small frog, faint green glow, numbered leg tag | Knows a lot, not everything |
| **The buoy voice** [CANON] | Calm HAL 9000-like announcer on the big buoy; PSY-CORP sticker ad | — | §1.4 |
| **Mordecai Crowley** [PROPOSAL, name bank] | Sailor addicted to Salvoltar; does favours for tokens | TBD | P2.52 |
| **Magdalene Corvus** [CANON role; name PROPOSAL] | Paranormal investigator passing through; can see the Revenant [CANON] and interviews people for him | 1910s field-investigator look: long charcoal-grey coat over a dark plum walking suit, brass spirit gauge on a strap, wire-rim tinted spectacles, black hair pinned under a narrow-brim hat with a gull feather, leather satchel of glass plates. Muted greys with one colour pop (plum), to match the archive palette | Arrives `W_CORVUS` (after frog rain); leaves the morning after P2.26, before the finale, leaving her card in the journal. Brisk, curious, sceptical-amused; asks direct questions where the Watcher answers in riddles |
| **Huginn** [CANON] | The Watcher's raven of thought (left shoulder [PROPOSAL]); messenger | Black raven, restless, one ruffled crest feather | Quick, cheeky, asks "why?"; P2.58–P2.61 |
| **Muninn** [CANON] | The Watcher's raven of memory (right shoulder); messenger; replays the journal | Black raven, greyer beak, still as a statue | Slow, solemn, never forgets; only one who flies to the Sea Lab (P2.62) |
| **Professor Pages** [CANON] | PSY-CORP researcher who interviews locals and tourists; gets thrown out of the Tavern | [PROPOSAL] Thin, ink-smudged, round spectacles, a lab coat over a tweed waistcoat, a towering stack of loose papers held with both arms and his chin | Fussy, polite, oblivious; can't see the Revenant. P2.64–P2.67 |
| **Brandy** [CANON v19] | Second bartender at the Grey Harbour Tavern (Vespera owns it); sweet, beautiful; "the one that got away" for Rummage | [PROPOSAL] Warm smile, auburn hair tied with a ribbon, sleeves rolled, a ship's token on a cord at her neck | P2.75. Kind, wistful, quick with a joke; never bitter |
| **Mortimer Gorm** [name bank; PROPOSAL role] | The GREY MERCY's diver; doesn't know the ship was stolen; calls her by her old name | Brass helmet (whispers echo inside), barnacled boots | P2.76; Tavern regular when ashore |
| **The three Atlanteans** | Men searching the Market for Selkie, to take her back to Atlantis (reason unstated) | Neon light-green skin; humanoid; fins on their arms | P2.39, P2.41 |

---

## 9. NPC name bank (CEC) [CANON list]
For future characters and dialogue chains. **Used** = assigned in this doc; CEC approved the assignments (v10). The laughter merchant is canon **The Marvelous Finkman** (not from the list), so Orson Blight is free again. Existing canon names (Hawthorne Melody, Rummage, Salvoltar, Juniper, Sirena, Selkie) stay as they are; no list name clashes with them. Note: the townsfolk file `world-expansion-v6/personalities.json` already has an "Amos Crane"; Ignatius Crane is left unused to avoid confusion.

**Assignments (v9, CEC-approved v10):**
| Name | Role in this doc |
|---|---|
| Vane Brackett | Lookout keeper (P2.42) |
| Alistair Brackett (list: Alistair Vane) | Lantern merchant, Vane's brother (P2.34) |
| Hiram Skiff | Canoe fisherman #1, Tavern regular (P2.09, P2.20) |
| Morwenna Tide | Canoe fisherman #2, Tavern regular (P2.09, P2.20) |
| Clementine Pike | Pier fisherman, friend of the canoe pair (Pier 2) |
| Gideon Slake | Pier 2 crate loader who talks in maritime code (P2.33 gossip) |
| Giles Weatherwax | The PSY-CORP scientist who eats the crab (P2.02–P2.03) |
| Rowena (list: Rowena Brackett) | Librarian Rowena, the octopus; list surname dropped [CANON v11], real surname revealed later: Mantleby [CANON v13]. Her brother Oliver Mantleby is CEC's name (not from the list). Brackett now belongs only to Vane and Alistair |
| Thomasina Pâris | Bureau of Sand receptionist crab (R1.04) |
| Vespera Thoms | Grey Harbour Tavern owner and bartender (P2.06) |
| Mortimer Gorm | GREY MERCY's diver, Tavern (P2.76) [v20 proposal] |
| Mordecai Crowley | Salvoltar addict in the Arcade (P2.52) [v12 proposal] |
| Magdalene Corvus | Paranormal investigator (P2.53–P2.57) [v14 proposal] |
| Thistle Mallow | Market witches'-charms herbalist (P2.33) |

**Full list (verbatim from CEC; ✓ = used):**

*Female*
- Aveline Cloutier — Kafkaesque record-keeper whose ledgers record tides that never happened.
- Thomasin Vane — Bradbury-esque autumn child who listens to foghorns for messages from the dead.
- Cressida Grote — Henson-textured salt-maker, fingers stained blue-grey.
- Isolde Crown — Jodorowsky tarot mystic living in an abandoned lighthouse.
- ✓ Vespera Thoms — Lynchian diner owner, coffee tastes of copper and secrets.
- Maud Scurlock — Gilliam-esque clockmaker's daughter trapped in a cathedral of gears.
- Cornelia Finch — Serling-style archivist who cataloged an erased day of the week.
- ✓ Thomasina Pâris — low-level bureaucrat buried under damp maritime permits.
- Elspeth Quade — gothic matriarch with mourning lockets.
- Zelda Kestrel — sideshow automaton operator.
- Gwendolyn Shroud — Gilded Age socialite who vanished during an eclipse.
- Opaline Gormley — puppet-maker whose creations whisper when cold.
- Bernice Hallowell — dark-carnival fortune teller, only warning cards.
- ✓ (first name only) Rowena Brackett — librarian storing forbidden ink in glass jars.
- ✓ Thistle Mallow — folk-horror marsh herbalist.
- ✓ Magdalene Corvus — occultist studying geometry of coastal mists.
- ✓ Clementine Pike — wharf laborer with prophetic intuitions.
- Grizelda Krogh — boiler-room operator of Grey Harbour's steam pipes.
- ✓ Helena Vesper — late-night radio operator intercepting signals from beneath the seabed.
- Prudence Clack — census taker counting residents with no shadows.
- Sylphide Morvath — alchemist's apprentice, amber and deep-sea brine.
- Lavinia Shiver — recluse who won't open shutters after dusk.
- ✓ Morwenna Tide — fisherwoman said to be half-drowned.
- Octavia Skaggs — Victorian inventor obsessed with electrical spirit-cathodism.
- Sybilla Gorse — moorland hermit whose tea leaves spell blueprints of ruin.

*Male*
- Barnaby Kropotkin — Kafkaesque inspector checking permits for invisible cargo.
- Enoch Gasket — steam engineer with wrist fused to a valve.
- Ignatius Crane — Lynchian townsman motionless at every crossroads.
- ✓ Mordecai Crowley — esotericist mapping tarot spreads to harbour currents.
- Orson Blight — melancholy carnival barker, burnt sugar and ozone.
- Thaddeus Crotch — grease-monkey maintaining mechanical leviathans.
- Jonas Quill — Serlingesque narrator and lighthouse keeper with an impossible memory.
- Percival Wormwood — gothic archivist of decaying parish registers.
- ✓ Gideon Slake — salt-crusted wharf laborer who speaks only in maritime code.
- Bartholomew Pox — grotesque carnival oddity, philosophical.
- ✓ Alistair Vane — melancholic poet writing on sea-salt parchment.
- Cornelius Callow — office drone trapped in a bureaucratic loop between piers.
- Zephaniah Crouch — doomsday preacher warning of the grey tide.
- Barnaby Gault — sheriff investigating crimes that haven't happened yet.
- ✓ Mortimer Gorm — deep-sea diver, brass helmet echoes whispers.
- Phineas Sallow — apothecary selling phosphorescent-kelp tinctures.
- Silas Rune — watchmaker whose clocks run backward in storms.
- Ignatius Pith — boiler-tender burning unholy driftwood.
- Ezekiel Crow — maker of scarecrows that move overnight.
- ✓ Vane Brackett — lighthouse keeper with waking dreams of submerged cities.
- Tobias Grist — grindstone operator whose blades sharpen themselves.
- Remington Shroud — undertaker measuring coffins for the living.
- Kasper Kroll — court bailiff presiding over trials of the uncanny.
- ✓ Giles Weatherwax — meteorologist predicting drops in human sanity.
- ✓ Hiram Skiff — old fisherman who caught something wearing a human coat.

---

## 10. Ending & cliffhanger (version 1) [CANON frame; lists PROPOSAL]
Version 1 ends with **most mysteries solved and quite a few deliberately left unanswered** for part two [CANON]. **The PSY-CORP Sea Lab is not visitable in v1** [CANON]; it's seen only from afar (lens views, tourist photo). No v1 puzzle requires entering it (checked v11).

**Resolved in v1:**
- The Watcher's journal, his binoculars, and the light: the lighthouse key, Hawthorne Melody's tour, and the Act 3 climax.
- Juniper's fate (P2.01–P2.04).
- The Midnight Caller and the Echoes' cut telephone wire (Thread C).
- The crate and the jars, Rummage's bounty and the key (P2.16–P2.27).
- Selkie's hiding place and the Swim-away Bride reveal; Sirena is not Selkie (P2.39–P2.41).
- The Brackett brothers reconcile (P2.42).
- Rowena's surname and her brother's fate (P2.47).

**Left open for part two [PROPOSAL list]:**
- **Brother Octopus's rescue** and **the PSY-CORP Sea Lab** itself [CANON]. Final shot: the last bottle (Act 3) reads *"They're moving me tonight."* and a light goes out at the Sea Lab.
- **Why the Atlanteans want Selkie back**, and whether they return.
- **Rummage's stolen ship**: who stole it, and his buy-back (the compass return is the later update, §7).
- What PSY-CORP is brewing in the neon jars, and what Jelly Joy really does.
- The 1840s blimp's scientist and his number (P1.07): who is he signalling?
- Vane Brackett's submerged-city dreams: Atlantis, or something else?
- Sirena's song: who is she singing to?

---

## 11. Game structure (pointer)
Unlock order, scene list (≈ 70 scenes in v1, trimmed in favour of conversation depth), dialogue-chain budget (≈ 175 chains), hours per act (≈ 10 h critical path, ≈ 14.5 h with optional content), endings and replay hooks, build-cost notes, and the *Thimbleweed Park* patterns adopted (hint line on the phones, casual mode, gated/exhausting topics) are in **`STRUCTURE.md`** (same folder). It uses the ids in this doc.

**Act 3 spine:** **[CANON, CEC 2026-10-16] the Revenant in life was Hawthorne Melody's great-grandfather, the lighthouse's first lamp-maker.** The rest (the spirit-box mechanic, the Revenant's origin, inventor options and the birds-and-newspaper finale are drafted in **`BRAINSTORM.md`** ("Act 3 spine"). Everything else there is still a proposal.

**Easter eggs:** world-building details per room, drawn from the series archives, are in **`EASTER_EGGS.md`** (same folder).

**Lore dialogue:** starter NPC topic trees and overheard exchanges drawn from the archives are in **`DIALOGUE_LORE.md`** (same folder).
