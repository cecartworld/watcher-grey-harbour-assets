# Inspira — Act 3 puzzles, characters and dialogue, connected — PROPOSED, 2026-12-02

**Status: PROPOSED only. Paper only.** This note edits no repo file, no game file, no `PUZZLES.md`, no lock / trim / act-balance file, and not the Act 1 or Act 2 notes. It writes **no new dialogue**: every slot that has no existing line is marked `[PROPOSED PLACEHOLDER]` and left empty. No puzzle ids or names are invented; where a prop or flag has no id in the sources it is called "(no id)". No moon logic; PSY-CORP is hints only; 1840–1920; add-only canon.

**Why this note:** CEC t343u (2 Dec 2026, 12:48 AM PT), after Act 2 closed: "Are you finished with Act 2 puzzle tests? If so, let's move onto Act 3 puzzles." This is the Act 3 twin of the Act 1 and Act 2 notes. The order is the same: entry, the CORE rows with gates and flags, the spine, the order-breaks and soft-locks, the cast and dialogue slots per beat, the saucer check, then questions.

**Counts kept:** 8 / 39 / 18 = 65 CORE (t414u). Act 3 = 18 rows: 16 `P3.*` rows from the trim, plus the Pier 4 Ferris ride (P2.137, moved in by t414u) and the Sea Scorpions popcorn throw (no id, BAL §2.3). **Nothing below changes that count.** CEC closed all five Act 3 picks on 2 Dec 2026, 7:51 AM PT, and at 7:52 AM PT (t344u) cut the extra MiddlePier wheel (§11). CEC t345u (7:59 AM PT) approved the remaining cleanup: *"I say yes to your advice. You know best about the inner workings."* Applied in the rows below and recorded in §12. A short Act 2 retarget companion is `inspira_act2_wheel_retarget_PROPOSED_20261202.md` (the Act 2 note itself was not edited).

**Short names for sources:**
- **PZ** = `game/PUZZLES.md` ("Act 3: The Procession Night (v35)", lines ~1150–1226, plus the v39 Kaye chart) · **STR** = `game/STRUCTURE.md` (§5A endings and cutscenes, §5B) · **DL** = `game/DIALOGUE_LORE.md` (§1.52–1.54 Act 3 and Ending 6; §1.55 Halt; §1.58 Kaye)
- **TRIM** = `inspira_puzzle_trim_PROPOSED_20261119.md` · **BAL** = `inspira_act_balance_PROPOSED_20261119.md` · **LOCK** = `saucer_visibility_LOCKED_20261201.md` · **A1 / A2** = the Act 1 / Act 2 PROPOSED notes · **LED** = `lore/IDEA_LEDGER.md`
- **A3-PROP** = `lore/act3-proposals-v41.md` (S1–S7, PROPOSED, not canon) · **A3-PKG** = `lore/act3-procession-photos-crate-v42.md` (walkers, photos, crate; PROPOSED) · **MICH** = `lore/michael-character-v41.md` + `lore/v41-michael-marlowe-band-sundial-dig-v42.md`
- **GAME** = `game/game/npc/npc_lines.json`, `game/game/journal/journal_entries.json`, `game/game/npc/{helpline_lines,soft_hints}.json` read on `origin/main` `95889cd` (the working tree is missing some entries that main has).

**Rules in force (from the briefs):** Revenant plays Acts 1–2, **Watcher plays Act 3, no free swapping** (t407u). The Act 2 set-point switch (t342u) **ends at `set_act(3)`**. The TRIM rewrote P3.04 / P3.06 / P3.08 / P3.17 as Watcher solves; the Act 3 rows below that it did **not** rewrite are flagged in §2 and §4. The long-open two-wheels question is **closed** (Pier 4 only, Q2; MiddlePier wheel **CUT**, t344u). The Act 2 note's two-wheels mention is settled by that close; **the Act 2 note was not edited**.

---

## 1. Entry — A3.0, the Watcher's night

**Trigger:** the P2.26 lighthouse tour ends (CS.11, "hand-off to Act 3", Watcher-only after the key is handed over) → `Globals.set_act(3)` (one-way) → **P3.01** Hawthorne lights the lamp → `A3_NIGHT`, CS.23 (STR). The lamp room and gallery become the Act 3 hub; the town is "earlier places, now as the Watcher, at night" (STR's act table, row A3).

**Who the player is:** the Watcher. The Revenant is the Hawthorne family's great-grandfather and first lamp-maker (CANON 2026-10-16) and is **counsel, not a second pair of hands** (t407u). BAL §2.1 shows how he is staged: unseen in the next seat, as the journal line `ferris_unseen_seat` already says. He gives hints and lines; he does not act. No switch button exists in Act 3.

**What the first minute must do (PROPOSED):** put the Watcher in the lighthouse at the end of CS.11 whoever the player last switched to in Act 2, carry the single inventory over (one pocket, not two; the "each keeps his own inventory" rule belonged to free `F_DUAL`, now parked), and drop the set-point switch state. The set-point switch is Act 2 only (A2 §12); nothing from it carries.

### Hand-ins from Act 2 (what Act 3 reads, and what happens if it is missing)

Act 3 CORE rows must work for a player who did **only** Act 2 CORE. Everything below that is optional in Act 2 is therefore an *enricher* with a fallback, never a gate. CEC Q4 (2 Dec 2026, 7:51 AM PT): each required Act 3 CORE beat supplies what it needs in place when the optional Act 2 feeder was skipped. Concrete fallbacks are in §11; the table below is updated to match.

| Carried item / flag | Comes from (Act 2) | Act 2 status | Used in Act 3 | If missing |
|---|---|---|---|---|
| `F_SELKIE_KNOWN` | P2.40 (CORE); P2.71 now waits on it (CEC Q3) | CORE | Ending 2 key | Always set for a CORE player |
| `J.lamp_number`, `I.lighthouse_key` handed over | P2.10, P2.22/P2.26 | CORE | Ending 1 key | Always set |
| Neon jar, Polaroid, badge, `J.psycorp_photo` | P2.16, P2.44/P2.45 | jar CORE, photos optional | Ending 3 (needs more, optional) | Ending 3 simply stays locked |
| `J.keeper_tale`, `I.brother_lantern`, `J.vane_dream` | P2.42 (CORE) | CORE | Ending 5 (also needs P2.60 and P2.72, optional) | Ending 5 stays locked |
| `F_SPECS` (reading glasses) | P2.126 ← P2.43 (optional) **or** "any visit to Rowena after `F_DUAL`" | optional; PZ's Rowena fallback is on the parked flag | P3.03 | **In place (Q4):** Hawthorne's chipped spare lamp lens, already lent after P2.26 (P2.127's existing fallback), reads the one logbook line. Finkman / Rowena paths enrich `F_SPECS` |
| `F_LOUPE` (magnifier) | P2.127 ← Corvus (optional) **or** Hawthorne's spare lens "after P2.26" | optional; fallback is CORE-reachable | P3.05 | Hawthorne gives the lens after the tour, so it is free in Act 3 (the fallback works) |
| `J.marginalia_n`, `marginalia_complete` (note 30) | P2.181 (optional, Library loop P2.80–84) | optional | P3.05 enricher | **In place (Q4):** note 30 is on the desk and readable with the loupe; the earlier notes only enrich |
| `radio_0915`, `J.merriweather_waltz`, `I.fedora_band`, `I.dance_card` | P2.218–P2.219 (optional T3 chain) | optional | P3.10 (the waltz bar), P3.11 | PZ fallback: the Watcher hums it |
| `J.older_reflection` | P3.09 itself | Act 3 | P3.10, P3.15 | n/a |
| `I.black_rose` | the Widow's T2 tree (`:wi_finish`, DL §1.51; no puzzle id) | optional | P3.15 | PZ fallback: the Widow gives it at P3.15 |
| `J.woods_*` / P2.157 KEEPER | P2.157 (optional; PZ has the **Revenant** Mouth the question) | optional | P3.13 enricher | **In place (Q4):** the Watcher asks tonight; P2.157, if done, is "one more" question and unlocks the ledger page |
| Spirit sight (`F_SPIRIT_SIGHT`) | P2.148 ← a vortex found (P2.145–147, all optional) | optional | P3.09 enricher | **In place (Q4):** looking into the black water is enough (CS.25); spirit sight only sharpens or lengthens the hold. No Pier 2 vortex is added |
| `corvid_kin` (0–5), `J.kaye_elder`, `J.kaye_rope`, `I.echo_order` | P2.197/P2.228 (CORE), P2.257–P2.263 (optional) | kinship CORE, chain optional | P3.11 staging, P3.20, P3.21 | Canon procession plays unchanged |
| `crowther_helmet`, `J.crowther_dream` (Old Crowther's dreamcatcher helmet `I.dream_helmet`) | P2.252–P2.253 (optional); P2.255 plan cabinet adds "an Act 3 flavour line" | optional | one P2.255 flavour line; the band pass (proposed, not decided) | Nothing |
| `tiny_perked` and Tiny's moon shell, `I.moon_shells_7` (3 shells), `J.pale_child_moon` | P2.268–P2.270 (flask), P2.214, P2.215 | optional | Ending 6 beat 4 (her moon is the beam); Elsie's one line (P2.214) | Pale Child still gets her moon at P3.16; Elsie's line is skipped |
| `nimbus_fact_n` / `nimbus_eye_seen` (ledger closed) | P2.201–P2.204 (optional; "Act 3 open") | optional | P3.11 Nimbus leads; Ending 6 beat 3 | P3.11 closes the ledger on the spot |
| `moon_pirate_known`, `I.copper_wire`, detector or low-tide trench | P2.192, P2.158, P2.27 / P2.12 (optional) | optional | P2.205 splice (`ACT_3`), P2.206 midnight ring | The CORE throw still hands over the stub; the splice is optional |
| `ingrid_calm_n = 3` | P2.198 (optional) | optional | P2.200 Ingrid plants the town (`ACT_3`) | Nothing |
| `F_TELEGRAPH` | P2.221–P2.223 (optional; Magdalene leaves after P2.26) | optional | P3.19 | Skipped |
| `W_TOURIST_WAVE_3`, `W_FERRIS` | PZ §1.3, "after wave 3" | world event, Act 2 in text | superseded | **t345u:** the ride opens at `A3_NIGHT`. `W_FERRIS` is dropped as a separate event. See the Act 2 retarget companion |
| P2.23 Rummage answers ("Act 3 clues: what the light is for, the rig") | P2.23 (CORE) | CORE | P3.03 (logbook) and Ending 1 (spoken reveal); the rig stays journal flavour for CS.12 | **Landed, t345u** |

**Midnight Caller and the Hooded Echoes leader.** The Midnight Caller is a Hooded Echo nickname (CANON). His Act 2 clue line (P2.260 `clue_caller_elder`, "…the grey one's late. The Elder will want it in his hand") only matters if the player chased the Kaye chain. In Act 3 the Echoes walk the procession with hoods down; the Caller's booth ringing is a procession image (DL §1.54 beat 3). The Elder reveal (Abel Kaye, hood down, P2.262, optional) **lands in Act 3 only through P3.20 / P3.21**, and TRIM merged P3.20 into P3.21 (optional).

---

## 2. Act 3 CORE and optional rows

### Act 3 CORE (18, t414u)

Columns: **Watcher-only** says whether the sources already give a Watcher-only solve (TRIM t407u) or the row still carries a Revenant verb in PZ and needs a rewrite pass (a design note here; no wording written).

| # | Id | What the player does | Room | Verbs | Gate in → gate out | Watcher-only? | Source |
|---|---|---|---|---|---|---|---|
| 1 | P3.01 | Hawthorne lights the lamp; the beam crosses the Moon | Lighthouse lamp room | — | P2.26 + `set_act(3)` → `A3_NIGHT`. CS.23 is the transition into P3.02 (a paper boat touches the Watcher's boot on the beach), not a second location for this row (t345u) | Yes (no verb) | PZ; STR; CEC t345u |
| 2 | P3.02 | The Folded Messengers wash up; lift the wet ones; draw the three stuck past the surf in with an oar already at the Boathouse slip (the same slip as P3.11b); three captioned photos | R1.01 beach | Hand, Eye | `A3_NIGHT` → `messenger_photo_a/b/c` (canonical journal ids, t345u) and the four `crate_*` entries if the crate is opened. The seven ages are a visual count, not a flag name. The Revenant may counsel; he does not float out | **Yes** (Watcher, t345u) | PZ; GAME; BAL §2.8; CEC t345u |
| 3 | P3.03 | Read Hawthorne's logbook; one line is in the lamp-maker's hand; P2.23's "what the light is for" lands here if that journal entry exists | Lighthouse keeper's room | Eye (specs or Hawthorne's spare lens) | `A3_NIGHT` + (`F_SPECS` or the P2.127 lens already lent after P2.26) → `J.logbook_maker`. P2.23's light clue, if held, is read against the log; Ending 1 is the spoken reveal. The rig clue stays journal flavour for CS.12 | Yes (Watcher reads); in-place fallback, Q4; P2.23 landing, t345u | PZ; CEC Q4, t345u |
| 4 | P3.04 | Get into the Library after hours: knock until Rowena draws the latch | R1.03 Library | Mouth (knock) | `A3_NIGHT` → `library_night_open`. The after-hours key is **dropped** (t345u); the knock already works (TRIM t407u) | **Yes (t407u, t345u)** | TRIM Q2; CEC t345u |
| 5 | P3.05 | The wet-ink desk: note 30 is still wet; the hand is his own, older; hook the pen out from under the desk (folds P3.06) | R1.03 back carrel | Eye (loupe), Hand | note 30 is on the desk; `F_LOUPE` (Hawthorne's lens after P2.26 if needed) → `J.note30_hand`, `I.future_pen`, CS.24. `marginalia_complete` / 10+ notes enrich only | **Yes (t407u, P3.06 folded)**; in-place fallback, Q4 | PZ; TRIM; CEC Q4 |
| 6 | P3.07 | The 41st lamp: it won't take Moss's flame; the Watcher carries an ember in his own lamp (the same lamp used in the cave, P2.38) and opens the glass | R2.14 Alley mouth | Hand | `I.future_pen` or 22:00 → `lamp41_lit`. The Revenant may counsel; he does not carry the ember | **Yes** (Watcher, t345u) | PZ; CEC t345u |
| 7 | P3.08 | The song under Pier 2 (climb the ladder or listen at the grating; folds P3.10, the lyric) | Under Pier 2 | Hand, Anchor | `lamp41_lit` + 23:00 → `heard_pale_song`. The orphan flag `pale_song_finished` is **dropped** (t345u) | **Yes (t407u)** | TRIM; CEC t345u |
| 8 | P3.09 | The older reflection (the Widow Ravensworth) in the black water | Under Pier 2 | Eye (look into the water) | `heard_pale_song` → `J.older_reflection`, CS.25. Spirit sight enriches only; no Pier 2 vortex is added. The Revenant may report as counsel (existing DL §1.53 line); the Watcher is the one who sees it | **Yes** (Watcher looks, t345u); in-place fallback, Q4 | PZ; DL §1.53; CEC Q4, t345u |
| 9 | P3.11 | The procession forms: Nimbus closes his ledger and steps in front | R1.02 Pier 3 | — | `J.older_reflection` + 00:00 → `procession_on`, CS.26. The orphan `pale_song_finished` is dropped (t345u). Valiant and the Silversliver cue are **dropped for v1** (Q5). The first three walkers passed on the line count toward `procession_met_n` (Q3) | Yes (no verb) | PZ; CEC Q3, Q5, t345u |
| 10 | P3.11b | The crossing: the Watcher draws the pin, lifts the boat off the slipway, and rows from Pier 5 to Lighthouse Beach | R1.03 Boathouse → Lighthouse Beach | Hand | `procession_on` + (`ferris_saucer_spot` or 01:00) + `J.red_booth_voice` + `J.woods_last` → `crossing_done`. The 01:00 fallback covers only the Ferris reveal, not P3.12 or P3.13 (t345u). The wheel stays rideable after the crossing. The Revenant may counsel; he does not nudge the pin | **Yes** (Watcher, t345u) | PZ v36; CEC Q1, t345u |
| 11 | P3.12 | The Red Booth: the booth rings, and so does a red booth in the sky. The Watcher answers and looks up with his own binoculars (PZ §1.6); no second pair of hands at the Lookout | Pier 1 booth + sky | Hand (answer), Eye (binoculars) | `procession_on` → `J.red_booth_voice`. Same midnight ring as optional P2.206 if the beach line was spliced (t345u): Pier 1 always rings; the beach booth also rings if spliced. One call, two receivers. If the splice was skipped, only Pier 1 rings and this CORE row still works | **Yes** (Watcher, t345u) | PZ; BAL §2.9; CEC t345u |
| 12 | P3.13 | The last question at the Woods edge: "Who keeps the keeper?" | R2.14 Woods edge | Mouth | `procession_on` → `J.woods_last`. P2.157, if done, is an enricher ("one more" question, ledger page) | Yes (the Watcher asks); in-place fallback, Q4 | PZ; CEC Q4 |
| 13 | P3.15 | The Grey Fedora's sentence: stay (Anchor, no input, about 20 s) | R2.09 Lighthouse Beach | Anchor | `J.older_reflection` + `procession_met_n >= 3` (first three walkers passed on the line count automatically, Q3; P3.14 stays optional) + `I.black_rose` (or the Widow gives it here, already in PZ) → `sentence_finished`, CS.27 | Yes; rose and count fallbacks in place (Q3, Q4) | PZ; CEC Q3, Q4 |
| 14 | P3.16 | The rose opens: the Watcher rings the tide-bell that already stands on the groyne at R2.09 (sourced in this row, t345u); the Widow and the Pale Child walk into the surf | Lighthouse Beach (R2.09) groyne | Hand | `sentence_finished` → `tide_right`. No prior item. The Revenant may counsel; he does not tip the bell | **Yes** (Watcher, t345u) | PZ; CEC t345u |
| 15 | P3.17 | **The choice at the lamp (rest or stay):** the Watcher gives back the journal; the Revenant tends the lamp one sweep, as counsel; the player chooses whether he rests or stays | Lamp room | Mouth | `tide_right` or 01:30 → `revenant_rest` / `revenant_stay`. The give-back is a cutscene; the ending menu (P3.18) is a separate screen | **Yes (t407u)**. Label changed, t345u | TRIM Q2; DL §1.53; CEC t345u |
| 16 | P3.18 | Pick an ending from those unlocked (1–5); Ending 6 coda follows if `sentence_finished`; CS.12 | Lamp room gallery | Mouth (menu) | any → Ending n, Ending 6, CS.12 | Yes | STR §5A |
| 17 | P2.137 | Ride the Pier 4 copper Ferris; at the **top** the grounded saucer in the trees near the lighthouse is seen; first story look is free | R2.13b Pier 4 T-head **only** (Q2; MiddlePier wheel **CUT**, t344u) | Hand (ticket), Eye | Opens at `A3_NIGHT`. First look free, later looks 1 Groten (`carnival_play.gd`). The Watcher rides; the Wheelman (or the built top look) stops at the top. No Revenant brake, no night stall, no wave-3 gate. `W_FERRIS` is dropped as a separate world event (t345u). Sets `ferris_saucer_spot`, `ferris_unseen_seat` | **Yes** (Watcher, t345u) | BAL §2.1; PZ; GAME; CEC Q1, Q2, t344u, t345u |
| 18 | (no id) | Sea Scorpions: the popcorn is already in the Watcher's pocket (CEC; lore Ep135; no inventory pickup). He throws it. The thank-you is `I.copper_wire` (already named) and the word that the other end is under the dead tree. **The throw needs building** (not in `95889cd`) | MiddlePier, Sea Scorpions ship (`q_small_ship`) | Hand | `A3_NIGHT` → `I.copper_wire` for optional P2.205 | Yes (CEC; sourced, t345u) | BAL §2.3; TRIM t411u; CEC t345u |

**Merged or cut (not in the 18):** P3.06 → P3.05; P3.10 → P3.08; P3.20 → P3.21; PL.01 / PL.02 parked (TRIM).

### Act 3 optional (OPTIONAL-LORE or unlisted; one line each)

- **P3 table:** P3.14 roster (CEC slots ×4–6; the first three walkers passed on the line already count for P3.15, Q3, so this row stays optional lore) · P3.19 later, on the wire (`F_TELEGRAPH`) · P3.21 the Widow's rope (with P3.20's Kaye variant folded in; delivery is at Lighthouse Beach, no return row, t345u).
- **P2 rows that read Act 3:** P2.200 Ingrid plants the town · P2.205 mend the beach line (same night as the throw; `A3_NIGHT` / `act >= 3`, not a second night) · P2.206 the Moon rings TELLEFONE (same midnight ring as P3.12 if spliced, t345u) · P2.204 Nimbus's eye / ledger closed · P2.215 the Pale Child comes ashore · P2.219 the last bow · P2.226 the Halt's night variant · P2.255 the plan cabinet's Act 3 line · P2.117 / P2.118 the great glass (lighthouse top, after P2.26; **P2.118 view (3) `silversliver_close` is parked**, Q5) · P2.207 Valiant (**parked**, t420u; also dropped from the procession for v1, Q5).
- **BAL Act 3 optionals:** Great Gordo's lab-door (west yard C1) · Michael's night visits (Piers 2 and 5; look-UP beat at the procession if `J.michael_right` ≥ 2) · the band's payoff (not decided) · the ice cube chamber look (option 2, not decided) · the Return When Ready crate (GAME already has `crate_later_slate`, `crate_undated_ticket`, `crate_blank_strip`, `crate_rose_petal`) · the ship-bottle look (`I.ship_bottle`) · the hollow-gate saucer close-up (t424u).
- **Locked systems, not rows:** the Bureau-Crab tax goes live in Act 3 (one free warning, then 1 Groten; BAL §2.5; GAME has the crabs' `act3` lines).
- **A3-PROP S1–S7 and A3-PKG** are PROPOSED seeds. None is a row. Cross-references appear in §3 and §5, no more.

---

## 3. The connected spine (PROPOSED reading of PZ's Act 3 pacing table, Watcher-only)

PZ clocks one night, 21:00 to 02:00, about two hours of play. This is the order a CORE-only Watcher walks it. Each block lists the CORE beat, the free time inside it, and the existing lines that already belong to it.

### 21:00 — lamp lit, boats arrive (P3.01–P3.03)
**P3.01** Hawthorne lights the lamp in the lamp room. **CS.23** is the transition into P3.02: a paper boat touches the Watcher's boot on the beach (t345u). **P3.02** the beach: the Watcher lifts the wet boats and draws the three stuck ones in with an oar from the Boathouse slip; the three captioned photos are `messenger_photo_a/b/c`. The Bureau-Crab tax can fire on this walk (BAL §2.5). **P3.03** the logbook (spectacles, or Hawthorne's spare lens, Q4); P2.23's "what the light is for" lands here if held. **Free time in this hour:** the Pier 4 Ferris ride (#17) opens at `A3_NIGHT` (Q1) and belongs here, before the later crossing. The Sea Scorpions throw (#18; popcorn already in the pocket; the throw needs building) stays on MiddlePier with the ship. Both are CORE; the wheel stays rideable after the crossing so the 01:00 Ferris fallback cannot make the ride missable.

### 22:00 — the Library and the lamp (P3.04, P3.05, P3.07)
**P3.04** the Watcher knocks until Rowena draws the latch (no after-hours key, t345u). **P3.05** note 30 in wet ink; with the loupe the hand is his (CS.24); the pen is hooked out with a long object from the room (TRIM). **P3.07** the 41st lamp at the Alley mouth: the Watcher carries an ember in his own lamp and opens the glass; Old Magpie Moss, "Well. Forty-one." The pen is a soft gate only: P3.07 also opens at 22:00.

### 23:00 — under Pier 2 (P3.08, P3.09)
**P3.08** the song, the ladder or the grating, the lyric. **P3.09** the older reflection is the Widow (CS.25). The Pale Child and the Widow are one person, young and old, and it stays understated: only the hat, the rose and the song say so (DL §1.53, CEC v35b).

### 00:00 — the procession (P3.11, P3.12, P3.13, then P3.11b)
**P3.11** `procession_on` (CS.26) once `J.older_reflection` is set and the clock is 00:00 (`pale_song_finished` dropped, t345u): Nimbus, the Echoes with hoods down (or Kaye's variant), the unfinished things follow. Valiant and the Silversliver cue are not on the line (Q5). The first three walkers passed count automatically (Q3). **P3.12** the Red Booth (Watcher answers; binoculars for the sky booth; same midnight ring as P2.206 if spliced). **P3.13** the Woods question (asked in place, Q4). **P3.14** (optional) roster: further walkers. **P3.11b** the crossing waits for the Ferris reveal (or 01:00) **and** for `J.red_booth_voice` and `J.woods_last`, so P3.12 and P3.13 cannot be left on the town side (t345u). The Watcher draws the pin and rows.

### 01:00 — the sentence (P3.15, P3.16, optional P3.21)
**P3.15** stay to the end of the Widow's sentence (CS.27). **P3.16** the Watcher rings the tide-bell on the groyne; the Widow and the Pale Child walk into the surf, no line. **P3.21** (optional) the Widow's word is given to Abel Kaye **at Lighthouse Beach** (he is there with the procession in both variants); he sets the rope end on that water. No return row (t345u).

### 01:30–02:00 — the choice and the endings (P3.17, P3.18)
**P3.17** the choice at the lamp (rest or stay). **P3.18** the ending menu, Ending 6 if `sentence_finished`, then CS.12 (the last lab bottle, a light out at the Sea Lab; Oliver not rescued, the Sea Lab never visited). Ending 1 also speaks P2.23's "what the light is for" if that clue was held.

### The threads, in parallel (the PZ design rule: several at once, never a corridor)

1. **Thread L, the lamp and the maker:** P3.01 → P3.03 → (P3.05 / P3.07) → P3.17. The Revenant's identity lands in the logbook line (P3.03) and the choice (P3.17). A3-PROP S3 (the Bureau files the lamp-maker) is a PROPOSED soft extra for P3.17, not a row.
2. **Thread H, the hand in the ink:** P3.02 photos → P3.05 note 30 → CS.24 → Ending 6 beat 2. The photos and note 30 are one idea: the future self leaves notes.
3. **Thread W, the Widow and the Fedora:** P3.08 → P3.09 → (P3.10 folded) → P3.11 → P3.15 → P3.16 → optional P3.21. Elsie's line, the rose, the hat and the song are the only cues.
4. **Thread P, the procession:** P3.11 → (P3.12, P3.13, P3.14 in any order) → P3.11b → P3.15. Nimbus leads; Kaye, Michael and the walkers are colour.
5. **Thread S, the saucer, the wheel and the wire:** Pier 4 Ferris top (#17) → `ferris_saucer_spot` → the crossing may open (Q1, and P3.12 / P3.13 must also be done, t345u) and the hollow gate may open (t424u, optional). Sea Scorpions throw (#18, MiddlePier ship) → `I.copper_wire` → optional P2.205 splice, same night → optional P2.206, the same midnight ring as P3.12.

### Convergence and how Act 3 ends

P3.15's sentence and P3.17's choice are the two required endpoints; P3.18 reads what Act 2 and Act 3 unlocked. **A CORE-only player always reaches Ending 1 ("The Keeper's Light") and Ending 6 (coda)**, because `sentence_finished` is a P3.15 flag and P3.15 now has in-place fallbacks for the rose (already in PZ) and the walker count (Q3). Endings 2–5 each need keys from **optional** Act 2 rows (§4 item 10). STR says that is intended ("Endings 2–5 can be replayed from a save before Act 3"), so this note records it and does not ask.

**Ending list (STR §5A, unchanged):**
1. The Keeper's Light (default).
2. The Bride Hidden (Selkie).
3. Evidence (the Times runs it; Magdalene signs).
4. Letters from Under the Glass (Rowena, Oliver's code).
5. The Brothers' Flag (Vane and Alistair, Rummage).
6. The End of the Sentence (coda after any of 1–5; DL §1.54). **Q5, for v1:** drop DL §1.54's "the procession night is a Silversliver night; Valiant glows the whole way and walks at the back" from the line and the cue. Ending 6 itself is otherwise unchanged. P2.118 view (3) is parked with the fog light.

All six close on the shared CS.12 cliffhanger. Epilogue cards (DL §1.54): the existing four, plus the Merriweathers, Elsie and Martha, Thorne's ledger balanced, Augusta's column, Lynn's last story, Ingrid's flower beds, and a CEC SLOT row.

---

## 4. Order-breaks, soft-locks, skippable-CORE gaps and risks found

Severity: **HIGH** = a CORE row can be unreachable or contradicts a lock; **MED** = awkward or order-breaking, a design note fixes it; **LOW** = text or naming.

1. **CLOSED (CEC Q4, 2 Dec 2026, 7:51 AM PT).** CORE rows that were gated on optional Act 2 feeders now supply what they need in place. Concrete fallbacks are in §11. Short form: P3.03 uses Hawthorne's spare lens after P2.26; P3.05 reads note 30 on the desk; P3.09 is a look into the water; P3.13 is asked tonight; P3.15 keeps the Widow's rose fallback and uses Q3 for the walker count. Optional Act 2 work only enriches. 65 unchanged. The diagnoses below are kept as the reason.
   - **P3.03** needed `F_SPECS`. P2.126's fallback ("any visit to Rowena after `F_DUAL`") depends on the parked flag, and P3.03 sits in the lighthouse *before* the Library visit.
   - **P3.05** needed `marginalia_complete` or 10+ notes. Both come from P2.181, optional. The loupe was already fine (Hawthorne's spare lens after P2.26).
   - **P3.09** needed spirit sight (P2.148), which needs a found vortex (P2.145–147, optional). The PZ text says "the vortex under the pier steps", but **no vortex is under Pier 2**: the three are Juniper Hollow, the Weeping Cleft and the Keeper's Ledge.
   - **P3.13** needed P2.157 (optional), and PZ makes the **Revenant** Mouth that Act 2 question.
   - **P3.15** needed `procession_met_n >= 3` from **P3.14**, an optional row (closed separately by Q3, item 6).
2. **CLOSED (CEC t345u, 2 Dec 2026, 7:59 AM PT).** Act 3 CORE verbs are Watcher actions; the Revenant is counsel only. Paper rewrite, for when those source files are next edited (not edited here): **P3.02** — the Watcher draws the three stuck boats in with an oar already at the Boathouse slip. **P3.07** — he carries the ember in his own lamp (P2.38). **P3.09** — he looks into the water; the Revenant may still report as counsel. **P3.11b** — he draws the pin and rows. **P3.12** — he answers and uses his own binoculars; no Lookout two-places beat. **P3.16** — he rings the tide-bell. **P2.137** — he rides; the Wheelman (or the built top look) stops at the top; no Revenant brake. **Split hint** (DL §1.53, *"…I cannot pass through. …He cannot be seen. …Between us, we are one good door."*): **retired**. A Watcher-only hint, if one is still wanted, is a `[PROPOSED PLACEHOLDER]` (he has hands and tools; the Revenant can counsel but cannot act). No new line is written. **PZ Act 3 heading:** drop "dual play (Watcher ⇄ Revenant) throughout"; replace with "Watcher-only; the Revenant is counsel, not a second pair of hands (t407u, t345u)." **STR §5B:** "Act 3 is Watcher-only; the Revenant is present as counsel. The Act 2 set-point switch ends at `set_act(3)`." Those files are not edited here.
3. **CLOSED (Q2, t344u, t345u).** Pier 4 only; MiddlePier wheel **CUT**. The CORE ride opens at `A3_NIGHT`, first look free, Watcher rides, no Revenant brake, no night stall, no wave-3 gate. `W_FERRIS` is dropped as a separate world event. Act 2 hangers are retargeted or dropped in `inspira_act2_wheel_retarget_PROPOSED_20261202.md` and restated in §12: P2.137 text rewritten as above; P2.144 motor-power **dropped** (Dolly Winkle may stay as optional flavour); P2.147 Ferris alt becomes an optional Act 3 hint, Act 2 route stays P2.26 + netting; P2.102 `J.dig_pattern` may still write from the Pier 4 top, not a gate; H29 keeps its wording and fires at Act 3 start (or is already on the Times board). The Act 2 note was not edited. PZ / DL / game files are not edited here.
4. **CLOSED (CEC t345u).** The orphan flag `pale_song_finished` is dropped. P3.11 gates on `J.older_reflection` + 00:00. Same row-count. P3.10's existing lines still play under P3.08 / P3.09 as flavour: *"...She stops on the same bar. Every time. ...Someone else must finish it."* and *"...I have been given that rose before."* (DL §1.53).
5. **CLOSED (CEC t345u), geography half.** The crossing requires `ferris_saucer_spot` (or the 01:00 Ferris-only fallback) **and** `J.red_booth_voice` and `J.woods_last`. P3.12 and P3.13 cannot be left on the town side. The 01:00 fallback does not skip those two CORE beats. **Residual, not a story fork:** the procession can still form on Pier 3 at 00:00 before the ride, so the unbuilt Pier 3 glint screens and the unmeasured lamp-room eye (§4 item 8, §7) remain a landscape / measure job for the handoff.
6. **CLOSED (CEC Q3).** The first three walkers the player passes on the procession line count automatically toward `procession_met_n` (Nimbus, the Echoes, and whoever is third on the line; no new name). P3.14 stays optional lore for any further walkers. P3.15 keeps the `>= 3` gate. 65 unchanged.
7. **CLOSED (CEC Q5).** Valiant and the Silversliver cue are dropped from the procession for v1. P2.118 view (3), `silversliver_close`, is parked with the fog light (A2 Q4). P2.207 stays parked (t420u). PZ P3.11, DL §1.53–1.54 and A3-PKG walker #2 still mention him in those source files (not edited here). The other P2.118 views are untouched. Michael's look-UP beat stays; it must not show the craft.
8. **MED, the lighthouse top is an unmeasured eye for the saucer.** Act 3 spends its end in the lamp room and on the gallery (P3.01, P3.17, P3.18) and optionally at P2.117's great glass. Brautigan measured the apron eye at y 7.20 (up to 9.6% at 12 × 3.5 m) and nothing higher. A2 §7 item 2 already asked for a measure. A taller eye may see the hollow before the Ferris reveal, which breaks LOCK 2. **A measure, not a decision.** The same data (Brautigan, 1 Dec) says the wheel itself also shows the dome from hub-height seats (about 29%, dome only), not only the top; that is the existing LOCK residual, not new.
9. **CLOSED (CEC t345u).** There is no second night. P2.205 is a same-night splice (`A3_NIGHT` / `act >= 3`). P2.206 is the same midnight ring as P3.12, not a later night. **Which booth:** Pier 1 (R2.01) always rings for CORE P3.12. If the beach TELLEFONE line was spliced, the beach booth (R1.01) also rings on that same call (the mended line carries it). One call, two receivers. If the splice was skipped, only Pier 1 rings and P3.12 still works. The optional Moon / "moon rate" gossip rides on that call when the splice was done. No new moon logic. The older Pier 1 / Pier 3 booth mismatch in A2 (P2.14 / P2.18 / P2.191) is unchanged and is not reopened here: P3.12 stays at Pier 1, as PZ already has it.
10. **MED, Endings 2–5 need optional Act 2 keys.** Ending 2 also needs P2.59 (the pearl); 3 needs P2.57 or P2.61, P2.66, P2.44/45; 4 needs P2.47, P2.50, P2.62; 5 needs P2.60 and P2.72. A CORE-only player sees Ending 1 and Ending 6. STR §5A calls this replay by design; recorded, not a defect. **A mismatch worth fixing in text:** STR lists Ending 6's chain as "P2.219, P3.15", but PZ's P3.15 does not require P2.219.
11. **CLOSED (CEC t345u).** P2.23's "what the light is for" lands in **P3.03** (the logbook is read against that journal entry, if held) and is spoken in **Ending 1** (*"The light was never for ships. It's for whoever is still out there."*). The rig clue stays journal flavour for the shared CS.12 cliffhanger (a light out at the Sea Lab). No new row and no new name. Every CORE player has P2.23, so Ending 1 can always speak the reveal; the logbook comparison is richer if the specific question was about the light.
12. **CLOSED (CEC t345u), sourced in existing rows, no new names.** **After-hours key:** dropped. P3.04 is knock until Rowena draws the latch (already a complete solve in TRIM t407u). **Tide-bell:** it already stands on the groyne at R2.09; P3.16 is ringing it. No prior item, no new id. **Popcorn:** already in the Watcher's pocket (CEC; lore Ep135). No inventory pickup. The thank-you is the existing `I.copper_wire`. **The throw itself needs building** (not in `95889cd`); noted in the handoff.
13. **CLOSED (CEC t345u).** P3.21 is delivered at **Lighthouse Beach**, after P3.15 and before or just after P3.16. Kaye is there with the procession in both variants: at the head if `kaye_leads`, watching from the landing if `kaye_stood_down`. He sets the rope end on that water. No return row to Carrion Row. PZ's "Pier end → Carrion Row" is a paper retarget for when that file is next edited, not a new id.
14. **CLOSED (CEC t345u), label.** The row is labelled **"The choice at the lamp (rest or stay)."** The player is the Watcher; the Revenant's will is counsel; both rest and stay remain valid (and still mirror P2.187a/b). The journal give-back is a cutscene; the ending menu (P3.18) is a separate screen. Which of the Revenant's questions count as answered stays unsaid (add-only; no new lore).
15. **CLOSED (CEC t345u).** P3.01 stays the lamp room. CS.23 is the transition into P3.02: the Watcher is on the beach, and a paper boat touches his boot.
16. **LOW, the tax and the Groten.** The Revenant was immune in Act 2; the Watcher is not. One free warning, then 1 Groten if he lingers, and it can fire on the P3.02 beach walk (BAL §2.5, a locked system, not a row). Fine, but the first Ferris look is free in code, so the CORE ride never needs the Groten.
17. **LOW, Act 3 time waits.** P3.08 waits for 23:00, P3.11 for 00:00, P3.17 has a 01:30 fallback. A player who has nothing left in an hour needs a way to wait or something to do (the Ferris, the throw, the optional beats fill it). No fix proposed.
18. **CLOSED (CEC t345u), one canonical choice each.** These are paper names for when those files are next edited; nothing in the repo is renamed here.
   - **Journal photos:** canonical ids are the GAME ones, `messenger_photo_a/b/c` (and the four `crate_*` entries). PZ's `J.messenger_1..7` is retired as a flag name. The seven ages remain a visual count on the boats, not a flag.
   - **Bands:** they are **two troupes**. Keep both full names: the **Eighth Channel** (v41, locked Tavern stage) and **The Eighth Passengers** (v31, stagecoach). Never shorten either to "the Eighth."
   - **Crabs:** **Pinchley** stands (existing Bureau-Crab, GAME `act3` lines). A3-PROP's *Registrar Pinchbeck* is not used. If a registrar is ever added, the newer name is changed (CEC's name rule); that is not done here.
   - **Act 3 flags:** the night state is **`A3_NIGHT`** (set at P3.01). The act index is the existing **`Globals.act >= 3`** / `world.act3`. `ACT_3` is retired as a separate name and read as `act >= 3`. `A3` stays a short label in STR's act table only.
   - **P3.17 label:** "The choice at the lamp (rest or stay)." **P3.01 / CS.23:** lamp room, then CS.23 transitions into P3.02 on the beach.
   - **Three Tobiases, kept separate:** Tobias, the bench man with Nimbus (P2.201); Old Tobias, the Humanfish; Tobias Wren, the young pier fisherman (DL §1.52). Wren of the coach troupe is no kin to Tobias Wren. **Mister** (Coffee-Headed Man / "Coffman"), Mister Tuxford and Mister Bones stay three Misters. Old Magpie Moss is not Old Mossback.
   - **Leftovers, unchanged:** Nell → Dolly Winkle; Ambrose → Mordecai Crowley; Pip / Pip Doyle (CEC t356u: two characters, keep both). "Marlowe" is the proper spelling (CEC t356u). The Widow's late husband is **Baudelaire Ravensworth** (CEC t357u; surname confirmed, no one else has it). The earlier *Captain Elias Ravensworth* suggestion is retired. `I.dream_helmet` is the item; "dreamcatcher" is the lore nickname.

---

## 5. Cast per beat (Act 3) — every name has a source

"Existing" means a line in a file today (id given). `[PROPOSED PLACEHOLDER]` means the slot is real and empty; nothing is written for it.

| Beat | Who is there | Existing lines | `[PROPOSED PLACEHOLDER]` slots |
|---|---|---|---|
| P3.01 lamp | Hawthorne Melody (cranky, warm; cannot see ghosts); the Watcher; the Revenant (counsel) | Watcher, DL §1.53: *"...The light is lit. The sea... will want to say things tonight."* CS.23 has no speech | Hawthorne lighting the lamp; the Revenant's one line as his great-grandson works |
| P3.02 beach | The Folded Messengers; the three Bureau-Crabs and others on the apron (tax); Finkman if present; beach T0 | Watcher, DL §1.53: *"...I do not remember being this young. ...I remember being remembered."* Photo captions in GAME `messenger_photo_a/b/c`: *"I have been here. I have not yet been here."* / *"Keep the line."* / *"Return when ready."* Crab `act3` lines in GAME (`BureauCrab_Nipper`, `_Pinchley`, `_Carapace`, `_Hermitage`, `_Scuttle`); Finkman's two `act3` lines | the Watcher freeing the three stuck boats; the tax-charge line (BAL has only the Act 1 warning *"Loitering tax, if you please."*); `_patron_default` and `_clown_default` `act3` are literal "(placeholder)" |
| P3.03 logbook | Hawthorne (his room) | none for Hawthorne; `J.logbook_maker` has no text | the maker's-hand line; Hawthorne's reaction; the Revenant's response |
| P3.04 Library | Rowena (Librarian, genteel); the locked door | Rowena's Act 2 lines only (DL §1.3, §1.19, §1.47) | the knock exchange; Rowena at night. The after-hours key is dropped (t345u) |
| P3.05 desk | Rowena if present; the Watcher | Watcher, DL §1.53: *"...My hand. ...Older. ...Slower. ...It has been waiting for me to catch up."* Note 30 text *"KEEP TURNING PAGES. IT GETS CLOSER."* (PZ P2.181) | what the pen does; Rowena's night bark |
| P3.07 41st lamp | Old Magpie Moss (lamplighter); the Watcher | Moss, PZ unlock: *"...Well. Forty-one."*; DL §1.48: *"Forty-one lamps. Forty, some nights. The forty-first won't take a flame."* Watcher: *"...Forty-one. Some lamps wait for the right night."* | Moss at the lamp before it lights |
| P3.08–P3.10 under Pier 2 | The Pale Child (sings, never explained); the older reflection (the Widow Ravensworth); the Revenant (counsel); Elsie if met | Watcher: *"...She sings young. ...The water... sings her old."* and the hint *"...She stops on the same bar. Every time. ...Someone else must finish it."* and *"...I have been given that rose before."* Revenant, reporting: *"...The water had a hat on. Feathers. And a rose."* | **the lyric** (the CEC song; DL names only the waltz and the bar); the Pale Child has no speech |
| P3.11 procession | Mr. Nimbus (cloud-headed; "Three facts. Ledger closed. Good evening."); the Echoes, hoods down (Midnight Caller, count-keeper); Kaye and Old Hoodie by variant; the Merriweathers if P2.219 is not done. Valiant is **not** on the line (Q5) | Nimbus, DL §1.46 `:nimbus_close`; Echo fragments (DL §1.58): count-keeper *"...the grey one carries..."*, Caller *"...the grey one's late. The Elder will want it in his hand."* | Nimbus closing the ledger **if P2.204 was not done**; any walker speech |
| P3.11b crossing | The ghosts' wake; Nimbus above | Watcher (PZ v36): *"...Row slowly. ...They have waited long enough to be patient."* | the Watcher drawing the pin (Revenant no longer nudges it) |
| P3.12 Red Booth | The Pirate on the Moon (the operator) | `J.red_booth_voice` *"...still breathing. Still here."* (canon, "now a kind one"); Pirate in P2.206: *"There ye are, matey, loud as a bosun! Now, about them silver ones..."* | the sky-booth call itself; the Watcher's answer; he looks up with his own binoculars, not a Lookout two-places beat (t345u) |
| P3.13 Woods | The Woods (unseen; answers only the living) | Q *"Who keeps the keeper?"* A *"Whoever stays."* Watcher: *"...Whoever stays. ...Yes. ...That I can do."* | none (the Watcher asks) |
| P3.14 roster (optional) | CEC SLOT ×4–6; A3-PKG's walkers except #2 Valiant (dropped for v1, Q5); Michael (look UP; "when the 41st…" only if `J.michael_right` ≥ 2). The first three walkers passed already count for P3.15 (Q3) | none for any walker | **all of them** (A3-PKG gives descriptions, not lines) |
| P3.15 sentence | The Grey Fedora (Keeper of Unfinished Moments); the Widow Ravensworth; the Watcher | Widow (CS.27 / DL §1.54): *"Do you remember my funeral?"* ... *"...There. Now you've been."* Watcher: *"...I always leave... before the end of a sentence. ...Not tonight."* Fedora: `:fedora_after` (Act 2) and his hatband *"Later."* | the Widow's line if the rose fallback fires |
| P3.16 rose / surf | The Widow and the Pale Child; Elsie (if met) | none by design ("They hold hands, then there is one figure, then none. No line.") Elsie if met (P2.214): *"She's getting older from the bottom up."* | none |
| P3.17 the choice at the lamp | The Revenant (counsel); the Watcher; Hawthorne | Watcher: *"...You may rest. ...Or stay. The light does not mind... which."* CS.01 echo *"Keep it, until some of my questions are answered."* | the Revenant's answer (rest or stay); Hawthorne's reaction |
| P3.18 endings | the ending's own cast | Key reveals per STR §5A (Ending 1: *"The light was never for ships. It's for whoever is still out there."*; Ending 2: *"Atlanteans don't hunt runaways. They hunt heirs."*); Ending 6 last line *"...Later. ...Yes. I will be here, later."*; CS.12 *"They're moving me tonight."* | per-ending epilogue-card text; the CEC SLOT card |
| P2.137 Ferris (#17) | The Wheelman; the Revenant (the weight in the next seat) | Wheelman, PZ and code: *"Hold your hats, ladies. Hold your ladies, gents."* Code lines (PROPOSED in `carnival_play.gd`): `FREE_LINE`, `PAID_LINE`, `UNSEEN` (*"The next seat takes a weight I cannot see. He does not name the hollow."*). PZ H1 *"Higher than the pier, lower than the cliff."* | the Watcher at the top; the Revenant's whisper (BAL: "may whisper") |
| Sea Scorpions (#18) | The Sea Scorpions fisherman (Dali's v4 figure) | none (the thank-you was "unnamed" until t411u) | the throw (needs building); the fisherman's thank-you and "the other end is under the dead tree"; popcorn already in the pocket (t345u) |
| P3.19 (optional) | the Times sounder | taps only (·–·· / ·– / – / · / ·–· = LATER) | none |
| P3.20 / P3.21 (optional) | Abel Kaye and Old Hoodie at Lighthouse Beach (leads at the head, or watches from the landing); the Widow | DL §1.58: `kaye_stand_down` *"The crow's chose you. Happen he knows better than me."* · `widow_rope_dusk` *"It held. Until it didn't. Ropes are like promises, sir."* · `widow_rope_sentence` *"Tell the ropemaker it was the sea, not the rope. Tell Abel."* · `kaye_widow` *"...Forty year. And she sends me that."* | the `kaye_leads` walk (no line); delivery at the beach, no return row (t345u); the Widow's husband (open slot, no name) |

### Random people with a bit of information, in Act 3 (CEC t338u idea, carried over)

Same rule as A1 §12 and A2 §5: T0 / T1 people give one line that **points at an open thread**, never take items, never gate a CORE row. Sources and existing lines only; no new lines written.

- **Moss** (P3.07 flavour), **Mr. Corbie the night sweeper** (P2.183; he can see the Revenant in glass and passes one rumour a night; in Act 3 he is the likeliest person to nod toward the Library or the Alley lamp), **the Wheelman** (the ride's hook), **the Sea Scorpions fisherman** (#18's hook), **Terrific Lynn** (hint-giver, DL), **Ingrid** (P2.200 line *"Where the cold walked, now something grows. So."*), **Michael** (night-only; look-UP; MICH), **the Stork mailman** (CANON; A3-PKG walker #6; carries the crate), **the Lantern Market's three night booths** (P2.130: Alistair's lantern booth, the Curio City Curio Shop seller, and Finkman's after-hours cart). Their Act 3 lines: `[PROPOSED PLACEHOLDER]` except the ones quoted above.
- GAME's `act3` lines are the pattern: the crabs address the player as "Watcher" (*"Watcher, sir. Your sand permit is... still pending."*). Every Act 3 T0 bark should use that address.

### Flags (Act 3)

**In PZ, as used after t345u:** `A3_NIGHT` (canonical night flag), `J.logbook_maker`, `library_night_open`, `J.note30_hand`, `I.future_pen`, `lamp41_lit`, `heard_pale_song`, `J.older_reflection`, `procession_on`, `crossing_done`, `J.red_booth_voice`, `J.woods_last`, `procession_met_n`, `sentence_finished`, `tide_right`, `revenant_rest` / `revenant_stay`, `heard_later_wire`, `kaye_stood_down` / `kaye_leads`, `J.widow_rope`. **Dropped / retired:** `pale_song_finished`, `J.messenger_1..7` as a flag name, `W_FERRIS` as a separate world event, `ACT_3` as a separate name.
**In GAME journal (main):** `messenger_photo_a/b/c`, `crate_later_slate`, `crate_undated_ticket`, `crate_blank_strip`, `crate_rose_petal` (all tagged P3.02, PROPOSED), `ferris_saucer_spot`, `ferris_unseen_seat` (tagged "P3 Ferris", PROPOSED).
**Needed and without an id:** the hollow-gate open flag (t424u), the after-hours key, the tide-bell, the Sea Scorpions "thrown" flag and the stub item. The crossing's Ferris check is the existing `ferris_saucer_spot` (or 01:00); no new id (Q1). Not invented here.
**Canonical Act 3 names (t345u):** night state = `A3_NIGHT`; act index = `Globals.act >= 3` / `world.act3`; `ACT_3` is read as `act >= 3`; `A3` is only STR's short label. Nothing in the repo is renamed here.

---

## 6. Dialogue status (what exists → what is missing). No lines written.

- **Exists:** the Watcher's nine Act 3 lines (DL §1.53), the Revenant's one P3.09 line, the Widow's CS.27 lines, Moss's "Well. Forty-one.", the Woods' question and answer, `J.red_booth_voice`, the Wheelman, the Ending 1–5 key reveals (STR §5A), Ending 6's last line and beats (DL §1.54), the Kaye / Widow lines (DL §1.58), Nimbus's Act 2 lines, and GAME's `act3` lines for the Bureau-Crabs and Finkman. The three photo captions and four crate entries exist as journal text (PROPOSED).
- **Missing entirely, by row:** P3.01 Hawthorne; P3.03 the maker's-hand line; P3.04 the whole exchange; the P3.08 lyric; every P3.14 walker; the P3.17 Revenant answer; #17 at the top; #18 the throw and the thank-you; the tax charge; T0 / T1 Act 3 barks (`_patron_default` and `_clown_default` are "(placeholder)").
- **Silent by design:** P3.16 (no line), P3.19 (Morse), the Pale Child.
- **Retired or retargeted, t345u (no new lines written):** DL §1.53's **split hint** is retired (a Watcher-only hint, if still wanted, is a `[PROPOSED PLACEHOLDER]`). Revenant-as-actor beats in P3.12 and P3.16 are Watcher actions; any Revenant line there is counsel only. PZ's dual-play heading and STR §5B's "dual play carries over" are paper-rewritten in §4 item 2; those files are not edited here.
- **The Revenant as counsel:** every Revenant line in Act 3 is a placeholder slot except P3.09. He may speak; he does not act.
- **Endings:** 1–5 have key reveals but **no ending scripts** in any file; Ending 6 has beats but no line script beyond the quoted ones. The epilogue-card text is not written for any ending.

---

## 7. Saucer lock check for Act 3 (LOCK; t420u, t424u, t429u)

The lock's Act 3 half is: the grounded saucer is seen **only from the top of the Pier 4 Ferris**, a gate on the hollow path stays shut until after that reveal, walking in is then the player's optional choice (not CORE, no landing, no ending needs it), Valiant is parked.

1. **The ride is CORE and sets the reveal.** Journal `ferris_saucer_spot` ("From the Pier 4 wheel, past the lighthouse: a wooded hollow on the far headland.") does not name the craft, which is consistent with "know it is in the trees". `ferris_unseen_seat` keeps the Revenant unseen. Nothing in either entry opens the gate.
2. **The gate needs a flag.** t424u's gate opens "after the Ferris reveal"; the reveal's flag is `ferris_saucer_spot`. The gate-open flag has no id and nothing is built (t429u liked Brautigan's siting, design only). **Not invented here.**
3. **Pre-reveal exposure, partly closed by Q1.** Brautigan's measured residuals (boardwalk 4.8–6.2%, Pier 3 mid 8.2–12.3% dome glints, lighthouse apron 2.7–9.6%) are **screen proposals, unbuilt**. The crossing now waits for the Ferris reveal (or 01:00), so Lighthouse Beach and the lamp room are reached before the reveal only if the player uses the 01:00 fallback. **Residual:** the procession still forms on Pier 3 at 00:00 with no Ferris gate, so the Pier 3 mid glint can still be in play before the ride. The unmeasured lamp-room eye (item 4) remains a measure.
4. **The lamp room, gallery and P2.117's great glass are unmeasured eyes** (item 8 above). A measure, not a decision.
5. **CLOSED (Q5).** P2.118 view (3), `silversliver_close`, is parked with the fog light.
6. **CLOSED (Q5).** Valiant is dropped from the procession line for v1. P2.207 stays parked (t420u).
7. **Michael** (MICH: "foreshadows Silversliver sightings and Valiant's arrival near the end of Act 3"). His Act 3 look-UP beat is fine; his Valiant foreshadow must not show the craft.
8. **The popcorn / copper-stub / splice chain** stays on MiddlePier with the Sea Scorpions ship. That is not a wheel, and it does not touch the saucer lock. The extra MiddlePier *wheel* is CUT (t344u).

### Two wheels (MiddlePier vs Pier 4) — CLOSED (CEC Q2, 2 Dec 2026, 7:51 AM PT; t344u, 7:52 AM PT)

**Pier 4 T-head only.** This closes the long-open two-wheels question. CEC t344u, his own words: *"we only have one Ferris wheel. We can get rid of the extra Ferris wheel that doesn't serve us."* On paper, the MiddlePier wheel (and its carnival layer: ticket booth, stalls, tents) is **CUT**, not merely hidden behind `GH_MIDDLE_FERRIS=1`. The Sea Scorpions ship and the popcorn throw stay on MiddlePier. The lock sightline already measured from the Pier 4 wheel stands. The Act 2 note's two-wheels mention is settled by this close; **that note was not edited**. Every Act 2 / Act 3 row, flag or doc line that still mentions a MiddlePier wheel or two wheels, to be retargeted to Pier 4 or dropped, is listed in §11.

---

## 8. Questions for CEC — all five closed

Closed by CEC's widget answers, 2 Dec 2026, 7:51 AM PT (America/Los_Angeles), and by t344u at 7:52 AM PT. Applied in the rows above; full wording and the Q4 fallbacks are in §11.

- **Q1, closed.** Ferris reveal before the crossing: the crossing waits for `ferris_saucer_spot`, with a 01:00 fallback.
- **Q2, closed.** Pier 4 wheel only. This closes the long-open two-wheels question. **t344u:** the MiddlePier wheel is CUT.
- **Q3, closed.** The first three procession walkers passed count automatically for P3.15; roster P3.14 stays optional; 65 unchanged.
- **Q4, closed.** Each required Act 3 CORE beat supplies what it needs in place when the optional Act 2 feeder was skipped.
- **Q5, closed.** Drop Valiant and the Silversliver cue from the procession for v1; park P2.118 view (3).

No new pick is raised here. CEC t345u (7:59 AM PT) approved the remaining cleanup; see §12. The leftover landscape measure (unbuilt glint screens, unmeasured lamp-room eye) is a build job, not a story fork.

---

## 9. Design follows the spine (CEC t331u)

CEC t331u: design waits on puzzles, characters and dialogue. **No design work has started or been asked for here.** What Act 3 design would later match, from sources only:

- **Interiors:** the lighthouse (keeper's room, lamp room, gallery); the Library's night state (back carrel, the wet-ink desk); the Alley mouth lamp (the 41st); Gordo's lab-door (optional).
- **Exteriors:** the beach tideline and the crate; under Pier 2 (ladder, grating, black water); Pier 3 (the procession); Pier 5's slipway and rowboat; Lighthouse Beach, the groyne and the tide-bell; the Woods edge; the Pier 1 booth; the Pier 4 T-head wheel (the only wheel, Q2 / t344u); MiddlePier's Sea Scorpions ship (no wheel); the hollow gate (Brautigan's proposal only).
- **Characters needing a detailed pass before Act 3 is playable:** the Widow Ravensworth and the Pale Child (one person young and old; the cues are hat, rose, song), the Grey Fedora, Mr. Nimbus in procession, Abel Kaye and Old Hoodie, Old Magpie Moss, the Wheelman, the Sea Scorpions fisherman, the procession walkers (CEC slots), Michael (night-only), the Stork. Extras get Polyfork, named NPCs get Tripo (LED standing rule).

---

## 10. What this note did not do

- No repo, game, `PUZZLES.md`, lock, trim, act-balance, Act 1 or Act 2 file was edited. No commit or push. No new dialogue was written (retired lines are marked; new hint slots are placeholders). No new puzzle id or canon name was invented. No git state was changed. The MiddlePier wheel is **CUT on paper only**; the live `carnival_pier.gd` layer is untouched. A box folder `/workspace/wgh-remove-middlepier-ferris` already exists for that work; this note does not touch it.
- The Act 2 note was not edited. Wheel hangers are in the companion `inspira_act2_wheel_retarget_PROPOSED_20261202.md`.
- Counts kept: 8 / 39 / 18 = 65.
- Sources read-only: PZ and DL (working tree and `95889cd`), TRIM, BAL, LOCK, A1, A2, STR, GAME on `95889cd`, A3-PROP, A3-PKG, MICH, and Brautigan's 1 Dec saucer notes.

## 11. Addendum — CEC picks, 2 Dec 2026, 7:51 AM PT, and t344u, 7:52 AM PT (his own words)

Recorded from the Act 3 picks widget (7:51 AM PT, America/Los_Angeles) and from CEC t344u (7:52 AM PT). Paper only. The close for each question was applied in the rows, gates, spine, endings and §4 / §7 / §8 above. Backup of this note from before the fold: `/tmp/act3_pre_picks.bak`.

Does not change CORE 8 / 39 / 18. Still paper only. `PUZZLES.md`, the repo, the game, the lock file, TRIM, BAL and the Act 1 and Act 2 notes were not edited.

- **Q1, closed.** Ferris reveal before the crossing, with a 1 AM fallback: the crossing waits for `ferris_saucer_spot`, or opens at 01:00. The ride itself opens at `A3_NIGHT`. The 01:00 fallback is so P3.15 cannot soft-lock; the Pier 4 wheel stays rideable after the crossing, so the CORE ride is not missed. Q1 does not also wait on `J.red_booth_voice` or `J.woods_last` (the geography strand in §4 item 5 remains).

- **Q2, closed.** Pier 4 wheel only. This **closes the long-open two-wheels question** (MiddlePier vs Pier 4), which the Act 2 note left open in its §7. That Act 2 mention is now settled; **the Act 2 note was not edited**.

- **t344u, 7:52 AM PT, his own words:** *"we only have one Ferris wheel. We can get rid of the extra Ferris wheel that doesn't serve us."* On paper the MiddlePier wheel is **CUT**, not merely hidden. The Sea Scorpions ship and the popcorn throw stay on MiddlePier. What still mentions a MiddlePier wheel or two wheels, and should be retargeted to Pier 4 or dropped when those files are next edited, is listed at the end of this addendum.

- **Q3, closed.** The first three walkers the player passes on the procession line count automatically toward `procession_met_n` (Nimbus, the Echoes, and whoever is third on the line; no new name). Roster P3.14 stays optional lore. P3.15 keeps the `>= 3` gate. 65 unchanged.

- **Q4, closed.** Each required Act 3 CORE beat supplies what it needs in place when the optional Act 2 feeder was skipped. Optional Act 2 work only enriches (an extra line, a richer journal). No new rows, and no new canon names. Concrete fallbacks:

  - **P3.03 (specs).** If `F_SPECS` is not set, the Watcher reads the one logbook line with Hawthorne's chipped spare lamp lens, already lent after P2.26 (P2.127's existing fallback: *"Lens from the old light. Makes ants look like admirals."*). That lens is CORE-reachable because every player finishes P2.26. Finkman's glasses (P2.43) and Rowena's lost-property tray remain the richer paths to `F_SPECS`. The tray is not the in-place fallback: P3.03 is in the lighthouse, before the Library visit, and its old gate used the parked `F_DUAL`.

  - **P3.05 (note 30).** Note 30 is on the wet-ink desk and is readable there with the loupe (Hawthorne's lens if `F_LOUPE` was not set in Act 2). The `marginalia_complete` / 10+ notes gate is dropped for CORE. Having read the earlier notes in P2.181 only enriches the journal (the future-self trail is longer). The desk supplies the one note that matters (`J.note30_hand`, CS.24).

  - **P3.09 (spirit sight).** Looking into the black water is enough to see the older reflection and set `J.older_reflection`. CS.25 already shows it: *"the water shows an older woman singing the same note."* Spirit sight (P2.148) and any vortex found in Act 2 are enrichers (a sharper or longer hold). No vortex is added under Pier 2. The Revenant may still report as counsel (the existing DL §1.53 line); he does not have to be the one who first sees it. The PZ Revenant-as-witness verb is still a text fix (§4 item 2).

  - **P3.13 (KEEPER / P2.157).** The Watcher asks *"Who keeps the keeper?"* at the Woods edge on the procession night, and the Woods answer *"Whoever stays."* If P2.157 was done, this is "one more" question and the Echo ledger page is already unlocked (enricher). If it was skipped, this is the one question they will answer tonight. No new name.

  - **P3.15 (rose and count).** The rose fallback already in PZ stands: the Widow gives `I.black_rose` here if it was not taken in Act 2. The `procession_met_n >= 3` count is supplied by Q3. The optional P2.219 chain is not required (already noted against STR §5A's Ending 6 chain).

  - **Already in the sources, and confirmed by Q4:** P3.10 / the waltz — the Watcher hums it if `radio_0915` was skipped. P3.11 — Nimbus closes the ledger on the spot if P2.204 was skipped; the Merriweathers follow if P2.219 was not done. P3.07 — opens at 22:00 without the pen. P3.17 — the 01:30 fallback stands.

- **Q5, closed.** Drop Valiant and the Silversliver cue from the procession for v1, and park P2.118 view (3) `silversliver_close` with the visible fog light (A2 Q4). P2.207 stays parked (t420u). The other P2.118 views are untouched. PZ, DL §1.53–1.54 and A3-PKG walker #2 still mention him in those files; this note does not edit them.

### MiddlePier wheel CUT — retarget list (t344u)

Paper only. These lines still mention a MiddlePier wheel, a hidden Act 3 MiddlePier carnival wheel, or two wheels. Retarget to the Pier 4 T-head, or drop, when those files are next edited. **Not a list of the Sea Scorpions ship**, which stays on MiddlePier.

**Game / code, read on `origin/main` `95889cd` (not edited here):**

- `game/game/layout/carnival_pier.gd` — the 10.8 m copper wheel, ticket booth, two stalls and two tents on MiddlePier; hidden until Act 3; later left attached but hidden unless `GH_MIDDLE_FERRIS=1`. `WHEEL_C` (−12.0, 6.6, −30.6) is this wheel's centre. **CUT** this layer.
- `game/game/npc/npc_hooks.gd` (around line 128) — `GHCarnivalPier.attach`: *"Act 3 Ferris wheel + carnival slots on the Middle pier (hidden until Act 3)."*
- `game/tests/test_carnival_pier.gd` — tests that Middle pier carnival.
- `game/game/layout/pier4_ferris.gd` header — *"The hidden Act 3 wheel on MiddlePier is not moved or changed."*
- `game/game/layout/pier_shells.gd` and `game/docs/pier_shells_map.md` — the same "not moved or changed" notes, and the `GH_PIER4_FERRIS` / MiddlePier toggles.
- `game/game/layout/carnival_play.gd` — the ride already targets the Pier 4 wheel; comments still contrast it with MiddlePier. The Act 2 `covered_wheel` tease from PR #18 was aimed at MiddlePier `WHEEL_C`; retarget to the Pier 4 T-head (BAL §2.1 already said this).

**Design notes (not edited here):**

- **A2** `inspira_act2_connections_PROPOSED_20261201.md` §7, "Two-wheels (MiddlePier vs Pier 4) — CEC's open pick, not decided here," and its three bullets (the covered-wheel tease at `WHEEL_C`; `W_FERRIS` / H29 vs a MiddlePier wheel hidden until Act 3; Pier 4 roamers). **Settled by Q2 / t344u; this Act 2 file was not edited.**
- **BAL** `inspira_act_balance_PROPOSED_20261119.md` §1 and §2.1 (`carnival_pier.gd` still on MiddlePier; PR #18 hook; "turn off the MiddlePier wheel"); the t414u / t420u / t424u addenda that leave two-wheels open.
- **TRIM** `inspira_puzzle_trim_PROPOSED_20261119.md` siting addendum: "PR #18 MiddlePier ride hook", "Two wheels", "t414u does not answer two-wheels."
- **LED** `lore/IDEA_LEDGER.md` t301u (12 Nov 2026, 1:52 AM PT): *"the Ferris code stays on MiddlePier"* — superseded by t344u.
- Earlier siting and audit notes, now historical: `brautigan_ferris_gordo_siting_PROPOSED_20261119.md`; `brautigan_ferris_arcade_fit_PROPOSED_20261112.md` (the 10.8 m MiddlePier wheel "can stay the Act 3 Ferris"); `brautigan_20261112_pier_shells_savepoint.md`; `inspira_t302u_proposals_PROPOSED_20261112.md`; `inspira_pier_rebalance_PROPOSED_20261112.md`; `inspira_brainstorm_audit_20261112.md`; `watcher-carnival-pier.json`.

**What stays on MiddlePier, and is not cut:** the Sea Scorpions ship (`q_small_ship`) and Act 3 CORE #18, the popcorn throw.

### Remaining problems — closed by t345u

CEC t345u (2 Dec 2026, 7:59 AM PT) approved the cleanup. The closes are applied in the rows above and written out in §12. What is still a build or measure job, not a story fork, is in the BUILD HANDOFF: unbuilt saucer-glint screens, the unmeasured lamp-room / gallery eye, and building the popcorn throw.

## 12. Addendum — CEC t345u, 2 Dec 2026, 7:59 AM PT (his own words)

CEC's own words: *"I say yes to your advice. You know best about the inner workings."* He approved the remaining Act 3 cleanup, on paper only. Backup of this note from before the fold: `/tmp/act3_pre_cleanup.bak`. Applied in the rows, gates, spine, §4, flags and §6 above. Counts stay 8 / 39 / 18 = 65. No new canon names. No moon logic. PSY-CORP remains hints only. 1840–1920. The repo, the game, `PUZZLES.md`, TRIM, BAL, the lock file, and the Act 1 and Act 2 notes were not edited.

He also said the builders should build or take down the people, places and things that serve the puzzles and storyline once these paper closes are committed. This file does not commit or push. The BUILD HANDOFF below is the checklist for that later pass.

1. **Watcher actions, Revenant as counsel only.** See §4 item 2 for the per-row verbs and the paper rewrites of the split hint, the PZ Act 3 heading, and STR §5B.

2. **`pale_song_finished` dropped.** P3.11 gates on `J.older_reflection` + 00:00.

3. **Crossing strand.** Least resistance: the crossing also requires `J.red_booth_voice` and `J.woods_last`. The 01:00 fallback covers only the Ferris reveal, so P3.12 and P3.13 cannot be skipped.

4. **Props, sourced in existing rows.** After-hours key dropped (knock only). Tide-bell already on the R2.09 groyne; P3.16 rings it. Popcorn already in the pocket; thank-you is `I.copper_wire`; the throw needs building.

5. **P2.205 / P2.206 and P2.23; P3.21.** Same-night splice; the midnight ring is the same call as P3.12 (Pier 1 always, beach booth too if spliced). P2.23's "what the light is for" lands in P3.03 and Ending 1; the rig stays journal flavour for CS.12. P3.21 is delivered at Lighthouse Beach; no return row.

6. **Canonical names.** Journal photos: `messenger_photo_a/b/c` (and `crate_*`). Eighth Channel and The Eighth Passengers stay two troupes, full names only. Pinchley stands; Pinchbeck is not used. Night flag: `A3_NIGHT`; act index: `Globals.act >= 3`; `ACT_3` is retired as a separate name. P3.17 label: "The choice at the lamp (rest or stay)." P3.01 is the lamp room; CS.23 transitions into P3.02 on the beach. The three Tobiases stay separate.

7. **Act 2 Ferris hangers.** Listed with Pier 4 wording or "drop" in `inspira_act2_wheel_retarget_PROPOSED_20261202.md` (the Act 2 note was not edited): rewrite P2.137; drop P2.144's motor-power beat and `W_FERRIS`; retarget P2.147's Ferris alt, P2.102's `J.dig_pattern`, and H29 to the Pier 4 Act 3 wheel.

**Still a build or measure job, not a CEC fork:** unbuilt saucer-glint screens, the unmeasured lamp-room / gallery eye (§4 item 8), and building the popcorn throw.

---

## 13. BUILD HANDOFF

Paper checklist for the later build pass. Nothing here is built or removed in this fold. Grouped by owner lane. The MiddlePier wheel and its carnival layer are to be **removed** from the game. A box folder `/workspace/wgh-remove-middlepier-ferris` already exists; this note only mentions it and does not touch it.

**Counts:** Brautigan 16 · Dali 14 · Arthur 12 · Watcher build 14.

### Brautigan — places and puzzle props (16)

1. Remove the MiddlePier Ferris and carnival layer (`carnival_pier.gd`, stalls, tents, ticket booth, `WHEEL_C`). Use or ignore `/workspace/wgh-remove-middlepier-ferris` as the builders see fit; do not treat this note as a change to that folder.
2. Keep one wheel: the Pier 4 T-head (`pier4_ferris.gd` / `carnival_play.gd`). Turn off any MiddlePier attach (`npc_hooks.gd`, `GH_MIDDLE_FERRIS`).
3. Library night door: knock until the latch is drawn. No after-hours key prop.
4. Tide-bell hotspot on the Lighthouse Beach groyne (R2.09).
5. Under Pier 2: ladder and/or grating, and a black-water surface for the older reflection (CS.25).
6. 41st lamp at the Alley mouth, able to take an ember from the Watcher's lamp and open.
7. Boathouse slip: an oar already there (P3.02), a pin the Watcher can draw, the rowboat to Lighthouse Beach (P3.11b).
8. Tideline: Folded Messengers (one beat, not fifty chores) and the optional Return When Ready crate.
9. Library back carrel: wet-ink desk and a pen under the desk, hooked out with a long object already in the room.
10. Keeper's room: Hawthorne's logbook; his chipped spare lamp lens (already the P2.127 fallback).
11. Hollow gate on the saucer path, shut until `ferris_saucer_spot` (Brautigan siting, liked, not built).
12. Measure the lamp-room / gallery eye (and P2.117's great glass) against LOCK 2; unbuilt screens for leftover glints (boardwalk, Pier 3 mid, lighthouse apron).
13. Beach TELLEFONE splice at the dead-tree cut ends (optional P2.205); Pier 1 booth always rings at midnight for P3.12; beach booth rings on the same call only if spliced.
14. Sea Scorpions ship stays on MiddlePier: popcorn-throw hotspot (needs building).
15. Woods-edge ask spot for P3.13; procession path Pier 3 → Pier 5 slip → Lighthouse Beach.
16. Act 2 covered-wheel tease, if shipped, aims at the Pier 4 T-head, not MiddlePier `WHEEL_C`.

### Dali — characters (14)

1. Widow Ravensworth and the Pale Child (one person, young and old; cues are hat, rose, song).
2. The Grey Fedora.
3. Mr. Nimbus leading the procession (ledger closes on the spot if P2.204 was skipped).
4. Abel Kaye and Old Hoodie: both variants appear at Lighthouse Beach for P3.21 (leads at the head, or watches from the landing).
5. Old Magpie Moss at the 41st lamp.
6. The Wheelman (existing line).
7. Sea Scorpions fisherman: thank-you and "the other end is under the dead tree" (throw needs building).
8. Rowena at night (the knock exchange).
9. Hawthorne: lighting the lamp, the logbook, the spare lens.
10. Procession walkers (CEC slots; first three passed count automatically). No Valiant on the line.
11. Michael, night-only, look-UP beat; must not show the craft.
12. The Revenant in Act 3: counsel only (unseen in the next Ferris seat, journal `ferris_unseen_seat`); no acting verbs.
13. Bureau-Crabs: Act 3 tax live (GAME `act3` lines already address the Watcher).
14. Do not build Registrar Pinchbeck; Pinchley stands. Dolly Winkle's motor-power beat is dropped; she may remain optional flavour at Pier 4, with no effect on the wheel. The Stork mailman stays optional.

### Arthur — art and scenes (12)

1. CS.23 as a transition: lamp room (P3.01) to a paper boat touching the boot on the beach (P3.02).
2. CS.24 wet-ink desk; CS.25 older reflection; CS.26 procession; CS.27 the sentence; CS.28 Ending 6 coda; CS.12 shared cliffhanger.
3. Three captioned messenger photos (`messenger_photo_a/b/c`) and the four crate journal props (text already in GAME, status PROPOSED).
4. 41st lamp taking a flame; the rose opening; the Widow and the Pale Child walking into the surf (no line).
5. Red Booth: a red booth in the sky, looked at with the Watcher's binoculars.
6. Ferris-top saucer look, as already aimed in `carnival_play.gd`; Revenant as a weight in the next seat, not a visible actor.
7. H29 "Copper Wheel Rises on Pier 4" at Act 3 start, or already on the Times board that night; not an Act 2 event.
8. Retire the split-hint line from the Act 3 hint set. A Watcher-only hint, if still wanted, is a placeholder (no new line in this fold).
9. Ending 1–5 key reveals exist; ending scripts and epilogue-card art / text are still to be made (including the CEC SLOT card).
10. T0 / T1 Act 3 barks: GAME `_patron_default` and `_clown_default` are still "(placeholder)"; crabs and Finkman already have `act3` lines.
11. Optional hollow-gate close-up of the grounded saucer after the reveal (no landing).
12. Drop or do not ship a Valiant glow or a Silversliver night cue on the procession, and do not ship P2.118 view (3).

### Watcher build — systems and flags (14)

1. `set_act(3)` locks to the Watcher; no Act 3 switch. The Act 2 set-point switch ends there.
2. P3.11 gates on `J.older_reflection` + 00:00. Drop `pale_song_finished`.
3. P3.11b gates on `procession_on` + (`ferris_saucer_spot` or 01:00) + `J.red_booth_voice` + `J.woods_last`. The 01:00 fallback is Ferris-only. The wheel stays rideable after the crossing.
4. Ferris: open at `A3_NIGHT`; first look free; later looks 1 Groten; no wave-3 gate, no night stall, no Revenant brake. Drop `W_FERRIS` as a separate world event.
5. Detach or remove the MiddlePier carnival layer from the running game.
6. Ship the Q4 in-place fallbacks (Hawthorne's lens, note 30 on the desk, look into the water, Woods question tonight, rose and walker-count fallbacks).
7. P2.205 is a same-night splice. P2.206 is the same midnight ring as P3.12 (Pier 1 always; beach booth too if spliced).
8. P3.21 completes at Lighthouse Beach; no second crossing.
9. Flags: `A3_NIGHT` for the night; `Globals.act >= 3` / `world.act3` for the act; read `ACT_3` as `act >= 3`. Journal photos use `messenger_photo_a/b/c`.
10. Bureau-Crab tax is live in Act 3 (one free warning, then 1 Groten).
11. Build the popcorn throw; grant existing `I.copper_wire`.
12. Q3: the first three walkers passed increment `procession_met_n` automatically; P3.14 stays optional.
13. Retarget or drop the Act 2 hangers as in `inspira_act2_wheel_retarget_PROPOSED_20261202.md` when `PUZZLES.md` and headlines are next edited (not in this fold).
14. Keep 8 / 39 / 18 = 65 CORE. No moon-logic gates.

**Not in this handoff (still CEC slots or earlier unpicked optionals, not reopened here):** unwritten walker lines and the epilogue CEC SLOT; the Widow's late husband's name; the ice-cube option; the band's Act 3 payoff; ending scripts.

## Addendum, CEC t356u (PROPOSED, paper only)

CEC t356u (2 Dec 2026, 11:44 AM PT; authorizing id pt356u). Interaction model, verb audit, crow rapport and Bureau forms are in `inspira_interaction_audit_PROPOSED_20261202.md`; canon answers, plaque and epilogue options are in `inspira_t356u_canon_answers_PROPOSED_20261202.md`. Where this note's body still says Eye / Mouth / Hand / Anchor, read it as: **Eye = right-click (examine / thought); Mouth = left-click an NPC (talk / topic menu); Hand = left-click a hotspot (take / use) or drag an item onto it; Anchor = left-click a rest-spot hotspot ("sit and wait")**. Nothing in the 65 CORE rows needs a redesign; six rows change how they wait.

- **Act 3 stays Watcher-only.** The relayed directive mentions Act 3 dual-character play; that conflicts with CEC t345u / t407u / Q4. Left as is; CEC's call (audit §8).
- **Anchor rows:** P3.08 becomes a timed left-click "Hold still and listen" on the grating (about 20 s, cancelable, progress kept); P3.15 becomes a left-click "Stand and hear him out" hold (about 20 s, cancelable, progress kept).
- **Third procession walker (P3.11 / P3.14):** proposed **Baudelaire** (piano-husband ghost); alternates Michael, Kaye with Old Hoodie (answers §3a). Needs CEC's go-ahead on the piano / Eighth Channel stage.
- **Crow rapport and Kaye (P3.20):** `corvid_kin` >= 4 still lets Kaye stand down; no CORE row depends on it.
- **Epilogue card for the [CEC SLOT] characters:** three options in answers §5.

## Addendum, CEC t357u (PROPOSED, paper only)

CEC t357u (2 Dec 2026; authorizing ids pt357u, pt358u). Paper only. Detail: `inspira_t357u_rulings_PROPOSED_20261202.md`. Directive-vs-build audit: `inspira_directive_vs_build_PROPOSED_20261202.md`. Act 3 two-character vs Watcher-only is still open; not decided here.

- **Baudelaire Ravensworth** confirmed (rulings §6). He remains the proposed third walker; the piano / Eighth Channel stage still needs CEC's go-ahead.
- **Ishmael Klimson**; Archivist Marlowe unchanged.
- **Chauncy** is a Humanfish (was Brother Felix); Pip Doyle is unchanged.
- Act 3 remains Watcher-only in these notes until CEC answers the directive's dual-character wording.

## Addendum, CEC t359u (PROPOSED, paper only)

CEC t359u (3 Dec 2026, 12:59 AM PT; authorizing id pt359u). Paper only. Detail: `inspira_t359u_rulings_PROPOSED_20261203.md`.

- The Humanfish pail (Chauncy among the half-size seven; slightly larger pail at Pier 3) and the Bureau receptionist (Thomasina, door to lunch table, no interior room) are Act 1–2 build notes; they do not change the Act 3 CORE rows.
- Act 3 two-character vs Watcher-only is still open; not decided here.


## Addendum t360u (2026-12-03)
Act 3 stays **Watcher-only** (CEC left the choice to Inspira: "I don't want to break the game"). No Act 3 character switching. Reason: all 18 Act 3 CORE puzzles, the Ferris reveal, the procession and Endings 1-6 were designed for The Watcher alone, and the Act 2 swap is not built yet. Re-adding the Revenant would mean redesigning those puzzles and re-auditing them for dead ends. The Revenant may still appear in cutscenes and as a hint voice. The directive's two-character hover labels apply to Act 2 only.
