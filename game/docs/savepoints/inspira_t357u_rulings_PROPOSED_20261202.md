# CEC t357u rulings (PROPOSED, paper only)

**Status: PROPOSED, paper only.** Written 2 Dec 2026, 11:55 PM PT. Authorizing owner messages: pt357u (CEC t357u) and pt358u ("Continue please", 11:54 PM PT). No commit, no push, no repo or game edits, no PUZZLES.md edits.
Backups of every note I changed: `/tmp/<name>_pre_t357u.bak`.

Source short names: PZ = `game/PUZZLES.md`, DL = `game/DIALOGUE_LORE.md`, STR = `game/STRUCTURE.md` (as on `origin/main` `95889cd`); LED = `lore/IDEA_LEDGER.md`. Built models and placement: `old_tobias_bench.gd`, `prop_tobias_pail_polish.glb`, `old-tobias-lod1_rig_v1.glb`.

The Interaction UX Directive (verbatim, CEC t356u) is at `reference/INTERACTION_UX_DIRECTIVE_CEC_20261202.md` (4,414 B). The read-only build audit against it is `inspira_directive_vs_build_PROPOSED_20261202.md`.

**Amended 3 Dec 2026 by CEC t359u** (authorizing id pt359u; paper only): see `inspira_t359u_rulings_PROPOSED_20261203.md`. All eight Humanfish stay; the other seven are half Old Tobias's size; the pail widens to **1.26 m outer / 1.18 m inner / 0.82 m water**. A Bureau-crab receptionist (Thomasina Pâris, reuse an existing clerk rig) exits the front door and leaves the notecard on the lunch table. No interior room. The packing question is closed. Act 3 two-character vs Watcher-only is still open.

**Still open, not decided here:** Act 3 two-character play (as the directive's "Dual-Character Synthesis") vs Watcher-only Act 3 (t345u / t407u). CEC has not answered.

---

## 1. Chauncy (Humanfish rename)

**Choice: Brother Felix → Chauncy.** Pip Doyle, the Times newsboy, is unchanged.

The eight Humanfish (DL §1.32, line 676) are Augustus, Mabel, Pip, Squeak, Old Tobias, Constance, Brother Felix, and Dolly Winkle (dialogue speaker `nell`; leftover "Nell → Dolly Winkle").

All eight have **scripted** lines in DL (first sight, and the three feedings). I found **no recorded voice clips** for any of them (`game/audio/voice` has no Humanfish / eel / Felix / Mabel assets). The "avoid one with recorded lines" test therefore did not rule anyone out by audio. I still avoided:

- **Pip** the eel: scripted lines ("We don't eat raw—" / "We came from Tank Room B—") and the twin gag with Squeak; renaming him would also re-open the Pip Doyle clash CEC just closed.
- **Squeak:** the other half of that gag.
- **Old Tobias:** the named pail figure (P2.153).
- **Dolly Winkle / Nell:** she is the one who stays (P2.144, `I.eel_nell`).
- **Mabel, Constance:** Chauncy is a male name.

That leaves **Augustus** (pompous alderman; the MEAT Clown secret) or **Brother Felix** (whispering monk; PSY-CORP / Liquid Lief / octopus-letter secrets). I picked Felix because "Augustus the alderman" is tightly bound to his name, while Felix's lines can be spoken by **Chauncy** without losing the sense. His monastic flavour can stay as a thought line ("Chauncy, who was a monk") if wanted; it is not required.

Lines to retag in a later source pass (not done here; PUZZLES.md / DL untouched): `felix:` in `:humanfish_first`, `:humanfish_fed_1`, `:humanfish_fed_3`.

---

## 2. One pail: where, and do eight fit?

### One pail, recommended spot: Pier 3 end, **beside** the bench (R1.02)

There must be only one silver bucket / pail of Humanfish (CEC t357u).

**Keep it at Pier 3, on the deck beside the Pier 3 end bench, not on the bench.** Reasons:

- The only built figure is already there: `old_tobias_bench.gd` (CEC yes, 5 Nov; look line still says "on the bench" and must move to "beside").
- The picture is the one CEC wanted: a man on the bench (Tobias the bench man, optional, with Mr. Nimbus) and the pail beside him. All three Tobiases stay separate. Hide the pail until `act >= 2` (t333u).
- Cookie’s grill (P2.141–P2.154) is reached from town either way; the feeding chain does not need Pier 2.

**P2.140 / CS.22 retarget (paper only):** the Watcher finds the same pail at Pier 3, not a second bucket behind the PSY-CORP crate stacks on Pier 2. `cs22_humanfish_seen`, `I.eel_bucket` / the pail hotspot, and `J.humanfish` all fire here. The first close look is CS.22 (heads pop up, "Supper?"). The Pier 2 `HumanfishBucket` shell marker (in `test_pier_shells.gd`) should be dropped or left empty; it is not a second prop.

What that costs: the "escaped from Tank Room B, hidden behind PSY-CORP crates" staging. Keep it as talk (Pip and Squeak already say they came from Tank Room B). P2.141–P2.144 and P2.153–P2.154 are otherwise unchanged: take the pail (or walk with it) to Cookie’s grill, feed, one eel stays.

### Do eight fit at the current scale?

Measured from the built meshes and `old_tobias_bench.gd` (no game edits):

| | Raw mesh | In-game scale | World size |
|---|---|---|---|
| Pail (`prop_tobias_pail_polish.glb`) | 0.316 × 0.486 × 0.314 m (0.486 includes the handle arc; zinc rim is local y 0.35) | `PAIL_SCALE` (3.7, 2.55, 3.7) | ~1.17 m across, rim ~0.89 m high |
| Inner radius (code comment) | 0.148 at the top, 0.117 at the base | × 3.7 | inner diameter ~1.10 m at the rim, ~0.87 m at the base; water at local 0.32 → ~0.82 m deep |
| Old Tobias (`old-tobias-lod1_rig_v1.glb`) | ~1.00 m long, 0.22 m "tall", 0.28 m wide (eel laid out) | `MODEL_SCALE` 0.95, tilted 55° so the head peeks above the rim | ~0.95 m long; head ~0.21–0.26 m |

The pail was clearly built for **one** large Tobias (head and ear trumpets peeking out).

- **Eight heads of Tobias's size** can just ring the 1.10 m rim (needed radius ≈ 0.44 m; inner radius ≈ 0.55 m), with only modest gaps.
- **Eight full-size bodies** only just pack into 0.82 m of water (one already uses a 55° tilt to fit). Volume-wise they can be stuffed in; visually it would be a tangle, and the "giant pail with one deaf fish" joke would be lost.

Only Old Tobias has a built mesh. The other seven are not modelled yet.

### Options, and what each breaks

| Option | What it does | What it breaks |
|---|---|---|
| **A. Cut the pail to 3 visible Humanfish** | Easiest to stage. Keep Old Tobias plus two others (I'd keep Pip and Squeak, or Pip/Squeak and Dolly if P2.144 stays). | CS.22's "eight heads pop up in a ring" and "all say Supper?". The unused four names and their secrets (Mabel's "can't count past eighty-three", Augustus's MEAT Clown line, Chauncy's PSY-CORP / Liquid Lief / letter secrets, Constance's "Allegedly", Dolly's stay if she is cut). P2.144 (`I.eel_nell`) breaks if Dolly is not one of the three. Feeding secrets can be reassigned to whoever remains, but the chorus is gone. |
| **B. Make the pail bigger** | A wider tub would let eight Tobias-sized eels ring comfortably. | The pail is already ~1.17 m across and 0.89 m tall, a "giant pail" next to a bench. Much larger and it dominates Pier 3 and fights the crab-scale Bureau / lunch table nearby. A small widen (scale ~4.2 instead of 3.7, about 15%) helps only a little. |
| **C. Keep eight, make the other seven smaller than Old Tobias (recommended)** | Old Tobias stays the large head with ear trumpets (front or centre). The other seven are about half to three-fifths his scale, peeking around him. CS.22 still has eight heads and "Supper?". All names, secrets, the twin gag, and Dolly's stay survive. | Needs seven smaller meshes (or one mesh instanced at a smaller scale with different heads). Slight crowding at the rim, which is readable as a joke ("a pail of opinions"). |

**Recommendation: C**, with the single pail at Pier 3 beside the bench. Do not cut to three unless art cannot deliver seven small heads. Do not enlarge the pail much.

**t359u amendment (ruled):** CEC kept option C and asked for a little bigger pail. Final size: `PAIL_SCALE` (4.0, 2.55, 4.0) — **1.26 m outer, 1.18 m inner at the rim, 0.82 m water, 0.89 m rim**. Height unchanged. The other seven are half his size. Cut-to-3 and "do not enlarge" are retired. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md` §1.

---

## 3. Bureau forms (lunch table, no interior)

CEC t357u: Bureau-Crabs **can see the Revenant**. Nobody goes inside the tiny sandcastle. Clerks leave the notecard form on the **lunch table outside, in front of the Bureau of Sand**.

The table already exists (`BUREAU_LunchSpot`, dressed by `bureau_beach.gd`). The hand-off beat already exists in spirit: a crab walks up and hands the Watcher a late notice (`library_loop.gd`, `CRAB_HANDS`).

**Rewritten Form 8 (P1.06) and Form 12 (P2.04) flow:**

1. The player is at the lunch table (already on the Act 1 beach). Left-click a clerk (Nipper or Pinchley) when the form is needed.
2. Form 8: drag `I.tide_table` onto the clerk (then the journal when asked). Form 12: the widower's closure is done at this same table (he lunches here, P2.01); drag `I.shell_anklet` onto him, then a clerk brings Form 12. Wrong item: a close-but-wrong line ("Number, please. That is a shell.") and it returns to the bag.
3. A clerk leaves a **notecard-sized** form on the table. Right-click the card: read it. Left-click the "X" line: the signature appears. (The Revenant is seen, so he can sign.)
4. The clerk takes the signed card, the stamp thumps (on the table, or the clerk stamps it himself), and `I.harbour_pass` / `I.canoe_permit` is left on the table.

- Form 8 line stays: *"Cause of death?" "Pending." "Excellent."*
- Form 12 line stays: *"Form 12: Widowed, Regrettably."*
- **Thomasina Pâris** as an interior receptionist is dropped (she remains a book-title trace only). No walk-in office, no counter, no queue, no "TAKE A NUMBER" window.

**t359u amendment (ruled):** a Bureau-crab receptionist is kept. Reuse the name **Thomasina Pâris** and an existing clerk rig (no unique mesh in the extract). She comes out the front door and leaves the card on `BUREAU_LunchSpot`. Still no walk-in office, counter, queue, or interior room. The clerks remain visible from outside through the already-built open roof, arched doorway, and `BUREAU_Interior` mesh. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md` §2.
- Open question from t356u (does the Bureau see him?) is **closed**: yes.

---

## 4. Andria, and the built "Peg" body

Andria is a **pot-girl, heard only** (voice behind the kitchen door, R2.06k; DL line 1263). She is not a seated regular and not behind the bar. The A2-PE20 "seated regular vs pot-girl" choice is closed: voice only. No body.

The built figure `INT_TAVERN_Patron_Peg` (`patrons.json`: title "Peg (barmaid, behind the bar)", seat behind the bar, standing, faces the room, clip **"Wipe"**) therefore needs a bartender.

**Recommendation: reassign that body to Vespera Thoms**, the owner.

- Vespera's own line puts her behind the bar: "Gran. Behind this very bar, when it was the old Tavern" (DL `:vespera_locket_return`).
- P2.06's hint is the bartender who hums while wiping a glass; the built clip is literally `Wipe`.
- She is the person the player should always find at the bar (hum hint, drinks, gossip).

**Brandy** is the fallback if the mesh reads as a younger barmaid. She has the token subplot (P2.75) and the opener "What'll it be, love?" She can be added later as a second figure, or heard from the side, without taking the only bar body.

"Peg-leg's ship" is unrelated and stays.

---

## 5. Ishmael Klimson

**Ishmael Marlowe → Ishmael Klimson.** Archivist Marlowe keeps Marlowe. They are two people with different surnames; the t356u "cousins or merge" question is closed.

Paper-only in these notes. Code and data still say "Ishmael Marlow" (`personalities.json`, `dialogue/lines.json`, PZ line 1146). That is a later source pass, not done here.

---

## 6. Baudelaire Ravensworth — surname check

**Confirmed: no one else has the surname Ravensworth.** Baudelaire Ravensworth stands.

I searched notes, `lore/` (including LED, PKG, act3 proposals, v40-staged), `reference/`, repo docs on `origin/main` (`PUZZLES.md`, `DIALOGUE_LORE.md`, `STRUCTURE.md`), and game code / JSON.

Every hit is either:

- **The Widow Ravensworth** (canon), or
- **Captain Elias Ravensworth**, the old PROPOSED name for her late husband (LED line 153; `lore/act3-proposals-v41.md`), now replaced by Baudelaire.

No other character, file, or line uses the surname. The Widow and Baudelaire sharing it is the intended marriage name.
