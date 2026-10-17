# The Watcher of Grey Harbour: Lore Brainstorm (PROPOSALS ONLY)

Status: **DRAFT v1 (Oct 16, 2026)**. Not committed. Nothing here is canon until CEC says so. Sources: `lore-of-grey-harbour/GREY-HARBOUR-BIBLE.md`, `lore-pdfs/STRANDS.md`, `EASTER_EGGS.md`, `DIALOGUE_LORE.md`, `PUZZLES.md` v17. Guard rails: never answer the Employer, who the Watcher watches FOR, the coordinates, CHECK THE WAT, or Oliver's rescue.

## Top ideas (strongest first)
1. **The journal is *Folding The Fog* being written.** The soggy journal the Revenant carries is the draft of the paperback promoted in every episode (STRANDS A; the PsyCorp essay calls the book an "externalized journal", STRANDS D). In-game: journal sketches and margin notes gradually look like the book's pages; the final ending card shows the cover. Ties the game to the real book without explaining the Watcher.
2. **Pairs and mirrors run the harbour.** Huginn/Muninn (thought/memory), the Watcher/the Revenant (sees/unseen), Sirena/Selkie (tail/toes), Vane/Alistair (height/dark), Rowena/Oliver (library/glass), twin booths (Ep322), the binocular doppelgänger (Ep382), and now **two brass compasses** from one maker: the Watcher's lie compass and Rummage's ship compass. Proposal: an engraver's mark *"one points true, one points honest"*. Dual play (P2.68) is the mechanical form of this theme.
3. **Observation is the real currency.** The Bureau bills for observing (Ep127), PSY-CORP clinicians run "Observation 74" on the Watcher (Ep348), Professor Pages' questionnaire is stamped **Observation 75**. The watcher is watched. Gives Pages a lore anchor and a quiet reason PSY-CORP cares about the Watcher (without saying why).
4. **Calm vs. laughter.** PSY-CORP's "Harbour Calm Trial" (Jelly Joy, buoy cadence) versus Finkman's Laughter in a Bottle (Ep176). Laughter is the antidote; Finkman is an accidental resistance. Gag/puzzle hook: an uncorked bottle near the buoy makes the announcer glitch into a giggle.
5. **Ink is memory.** Rowena's ink jars, Oliver's purple-black notes, the sea's ink ledger (Ep373), the Watcher's journal ink running when soggy, Muninn (memory) the only raven who reaches the glass. Octopus ink = the harbour's memory leaking out. Visual rule: ink-blue is the colour pop for memory.
6. **Above and below.** The Lookout (Vane, dreams of the ones beneath, Ep384) above; the Pier Library under the pier; the Sea Lab under glass; Atlantis under the sea. The vertical axis is conscious → hidden (the "Fog as Mirror" essay, STRANDS D). Level design: every clue that matters is found by looking **up** or **under**.
7. **The whale remembers Whale Man.** **CANON (CEC 2026-10-16): Ep422's Whale Man IS Rummage**, years ago, before the shelves and the diving suit. The whale keeping its jaw open "eleven years" is loyalty; feeding it (P2.72) is a kindness that frees both. Small epilogue: the whale returns with something in its teeth (later update).
8. **Odin's watcher.** Huginn and Muninn make the Watcher an Odin echo: Odin gave an eye for wisdom. Proposal: the Watcher's binoculars have one cracked lens he never repairs (*"Paid for, long ago."*). Never explained.
9. **The number 23.** 23% frog rain (Ep115), Specimen 23, Bureau Form 23 "Act of Frog". PSY-CORP batch numbering; players who notice get a Gag from Muninn (*"You've counted it four times."*).
10. **Hooded Echoes and the unnamed grave.** The series' "unnamed grave of hooded echoes" (Ep23) and the Echoes digging for the telephone wire: a seed that the wire leads past an unmarked grave on the beach. The Revenant pauses there; no answer given. Pure mood; keeps the ghost's own past open.
11. **Gulls vs. ravens.** SEAGULL LOCAL 7 (Ep173) objects to Huginn and Muninn as non-union couriers. Recurring comic thread; the gulls deliver nothing, loudly.
12. **The Times as a chorus.** Whale headlines (v17), "I AM THE NEWS" (Ep135), frozen Atlantean (Ep253), Harold returns (Ep250): each act's front page shifts with what the player did, a cheap way to show consequences.

## Where they plug in (cheap)
- 1, 5: journal UI art; ending card.
- 2: compass engraving (Eye line), dual play intro line.
- 3: Pages' questionnaire header; Bureau receipt.
- 4: P2.43/P2.34 gag at the buoy.
- 6: hotspot placement rule.
- 7: P2.72 dialogue; Rummage's shelf sketch (EASTER_EGGS).
- 8: binocular close-up art.
- 9, 11: Muninn/Huginn barks.
- 10: one beach hotspot near the dig.
- 12: int_times front-page swaps per milestone.

---

## Act 3 spine: the voice in the box (PROPOSALS ONLY, CEC idea v1)
Act 3 should emerge organically; everything below is a draft to pick from. Proposed ids `P3.xx` / `J.evp_xx` are placeholders and can be renumbered. Guard rails: **why PSY-CORP does it** and **Oliver Mantleby's rescue** stay unresolved; the Sea Lab is never entered.

### 1. The spirit-box mechanic
**Magdalene Corvus** hears the Revenant through an **EVP spirit box** (a brass, valve-lit box with a tuning dial, a 1910s "Spiritophone" [PROPOSAL name]). Late Act 2 / Act 3 she returns (by raven invitation, P2.61) and runs sessions at the harbour's haunted and cryptid hotspots:
| Hotspot (existing) | Best time | Why it's "loud" (archive) |
|---|---|---|
| Beach phone booth (TELLEFONE + dead tree) | `T_NIGHT` | Impossible calls (Ep67 "Saltwater Calling", Ep93 "1912") |
| Pier 1 booth | `T_DEEP_NIGHT` | "You, only earlier" (Ep376) |
| The unmarked grave by the Echoes' dig | `T_DEEP_NIGHT`, fog | Unnamed grave of hooded echoes (Ep23) |
| Lookout (flagpole) | Dusk | Vane's dreams of "the ones beneath" (Ep384) |
| Lighthouse lamp room | Any, after P2.26 | The lamp drags yesterday behind it (Ep327 "Memory Keeper") |
| Torch-lit cave | Night | Echo chamber; Selkie hears it too |

**Puzzle loop:** (1) choose a hotspot and time (journal hints which are loud); (2) **tune the box**: the dial needs a number the player already knows (the lamp number, 23, the crate code, the Pier 1 directory joke numbers); the right one turns static into a voice; (3) a broken **fragment** comes through (`J.evp_01..08`, 1–4 words each, half-masked by static); (4) on the Journal's new **"Voices" page**, drag fragments into order to form sentences; a correct pair unlocks the next hotspot hint.
**The twist (not realized at first):** the fragments use the Revenant's own Eye lines from Acts 1–2 (*"Tastes of salt and regret"*, *"I'm dead, not reckless"*). When the player matches the third pair, Magdalene looks up from the box at the Revenant: *"…It's you. It's been you the whole time."* (**CS.16** [PROPOSAL]). Muninn confirms: *"He always talks like that."*

### 2. The fragment chain: how the Revenant died, and why it's here
Proposed 8 fragments, assembled in order (exact words TBD):
1. *"…storm faster than steam…"* (the hurricane phone, Ep359, logged as October 15, 1893 in the Bible; note the transcript ASR reads "1993", verify before use)
2. *"…the light was mine…"*
3. *"…a door nailed from the inside…"* (Ep263 "Philadelphia Incident": "Some doors were never meant…")
4. *"…I turned the dial too far…"*
5. *"…half of me on the other side…"* (trapped between worlds; the body is elsewhere, in another dimension)
6. *"…the fog lets me through…"*
7. *"…they bought the plans…"* (PSY-CORP; **no why**, just that they have them)
8. *"…tell them what it was for…"*
**Reading:** the Revenant was an inventor whose device (see options) opened a door between worlds during the 1893 storm; its body went through and is held there; its consciousness drifts through Grey Harbour's fog, learning who it was. It helps the townsfolk because one of them is its family, and because people must learn what its invention was **for**, before PSY-CORP finishes what they bought.

### 3. Who is the inventor? [CANON choice: Option A, CEC 2026-10-16]
**Option A [CANON, CEC 2026-10-16]: the first lamp-maker of the Grey Harbour lighthouse, Hawthorne Melody's great-grandfather.** The lamp is a "memory keeper" that drags yesterday across the tide (Ep327). The inventor built it to let the drowned be seen again; on the storm night of 1893 he turned it too far and stepped half out of the world. Hawthorne keeps the light without knowing what it really does; the Revenant's pull toward the lighthouse since Act 1 finally makes sense. *Strongest fit for the existing spine (lighthouse, key, tour, Ending 1).*
**Option B [unused alternative]: Octavia Skaggs, Victorian inventor of electrical spirit-cathodism** (unused, CEC name bank §9), **Magdalene Corvus's great-grandmother**. She built the first spirit box, the very model Magdalene carries; a storm-night test made her the ghost her own machine was built to hear. Magdalene came to Grey Harbour "chasing frog rain" but was really following family papers. *Strongest emotional twist for the spirit-box mechanic; ties Magdalene's ending role (Evidence).* (Note: the Revenant is "he" in the docs; this would make the Revenant a woman, or make the Revenant **Octavia's assistant/son**, keeping "he".)
**Option C [unused alternative]: the real inventor behind the Marvelous Finkman's gadgets, his grandfather "Barnaby Finkman"** [PROPOSAL name]. Finkman sells copies of inventions he doesn't understand (Spectral Revealing Spectacles, P2.43, which worked once, on the Revenant); the "pier keeps inventing spectacles" (Ep24). The grandfather's last machine opened the door. *Funniest and most LucasArts; gives Finkman depth (snake-oil heir of a genius).*
**Decision:** **A** is canon. Magdalene's box stays a **Skaggs patent** as flavour only (Octavia Skaggs is not the Revenant). The rest of this Act 3 section (spirit box, fragments, finale) is still a proposal. The Ep359 date stays flagged: Bible says 1893-10-15, transcript ASR reads "1993"; verify.

### 4. The finale: the Grey Harbour Times and the birds
- The Revenant (with Magdalene's transcripts and whatever evidence the player holds) gets the **Grey Harbour Times** (built `int_times`) to print the story of the invention: what it was for, and that PSY-CORP bought the plans.
- The press runs all night; the Revenant calls the birds: **Huginn and Muninn** lead, then **pigeons** (Bureau tower, Ep65), **gulls** (SEAGULL LOCAL 7 finally agrees to work, Ep173), **crows/ravens** (dockhands, Ep114/141), **pelicans** (the pelican on a tower of paper, Ep24), **flamingos** (Ep24, Ep37), **storks**. Each species carries papers to a different place (inland, along the coast, out to sea, up to the blimp, down to the buoy).
- **Ending tie-ins:** the front-page headline and which birds fly depend on the ending chosen (STRUCTURE.md §5A):
  1. *Keeper's Light:* "THE LIGHT WAS NEVER FOR SHIPS"; gulls and pelicans carry it along the coast.
  2. *Bride Hidden:* the paper says nothing of Selkie; storks carry a decoy edition out to sea for the Atlanteans.
  3. *Evidence:* "HARBOUR CALM TRIAL" with Pages' memo; every bird flies; the blimp turns away.
  4. *Letters from Under the Glass:* Muninn carries a single copy to the Sea Lab window; something taps back.
  5. *Brothers' Flag:* crows follow the GREY MERCY out past the Sea Lab.
- **Cliffhanger kept:** in every ending, the last paper lands, the last PSY-CORP lab bottle arrives (*"They're moving me tonight."*), a light goes out at the Sea Lab, and the Revenant's other half is still on the other side. Why PSY-CORP wants the invention is never printed.
- **CS.17** [PROPOSAL]: the night of the birds (~2 min, skippable, replays from the Journal).
