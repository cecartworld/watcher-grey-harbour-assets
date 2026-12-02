# Inspira — Act 2 Ferris hangers, retargeted to the Pier 4 wheel — PROPOSED, 2026-12-02

**Status: PROPOSED only. Paper only.** This is a short companion to the Act 3 note. It does **not** edit `inspira_act2_connections_PROPOSED_20261201.md`, the repo, the game, `PUZZLES.md`, TRIM, BAL or the lock file.

**Why this file:** CEC closed the two-wheels question (Q2, 2 Dec 2026, 7:51 AM PT, America/Los_Angeles) as Pier 4 only, and at 7:52 AM PT (t344u) cut the extra MiddlePier wheel: *"we only have one Ferris wheel. We can get rid of the extra Ferris wheel that doesn't serve us."* CEC t345u (7:59 AM PT) approved the remaining Act 3 cleanup, including a retarget list for every Act 2 row or flag that hung off that wheel. The Act 2 note's §7 two-wheels mention is settled; that note is left as written.

**Rules:** 8 / 39 / 18 = 65 CORE unchanged. No new ids or names. Nell is Dolly Winkle (v40). The Sea Scorpions ship stays on MiddlePier; only the wheel and its carnival layer are CUT.

| Row / flag | What it was | Retarget (Pier 4) or drop |
|---|---|---|
| **P2.137 text** (the ride is now Act 3 CORE #17) | PZ: after `W_TOURIST_WAVE_3` + 1 Groten + the Revenant knocks the brake; at night the wheel stalls until P2.144; sited on Pier 4 in the text, but live code also had a MiddlePier wheel | **Retarget / rewrite (paper):** Act 3, Pier 4 T-head only. Opens at `A3_NIGHT`. First look from the top is free; later looks cost 1 Groten (already in `carnival_play.gd`). The Watcher rides; the Wheelman (or the built top look) stops at the top. No Revenant brake, no night stall, no wave-3 gate. Sets `ferris_saucer_spot` and `ferris_unseen_seat`. |
| **P2.144** Nell's motor (folded; now Dolly Winkle) | The smallest eel is lowered into the Ferris wheel's dead night motor so the wheel can run at night | **Drop** the night-stall / motor-power beat (the Act 3 wheel runs from `A3_NIGHT`, no dead motor). Dolly Winkle "asks to stay" may remain optional flavour on the Pier 4 deck or in a gondola, with no effect on the wheel. |
| **P2.147** Vortex 3, Keeper's Ledge | Reached by the old keeper's rope rungs, or spotted from the Ferris top (`ferris_top_view`) or the lamp-room glass; also `P2.26` + netting | **Retarget the Ferris alt only:** the Pier 4 Act 3 top view may still hint the ledge (optional journal). The Act 2 route stays `P2.26` + the netting. The Ferris is not required for Vortex 3. |
| **P2.102** dig pattern (`J.dig_pattern`) | The Ferris top shows the Echoes' dig holes spiralling toward the dead tree, an alt hint | **Retarget:** the Pier 4 Act 3 top view may still write `J.dig_pattern` as an optional journal beat. Not a gate. Other Act 2 hints for P2.102 stand. |
| **`W_FERRIS`** (PZ §1.3) | World event: after `W_TOURIST_WAVE_3`, the copper Ferris rises on Pier 4 (written as Act 2) | **Drop** as a separate world event. The wheel is up from `A3_NIGHT`. Hangers that checked `W_FERRIS` (P2.144) follow the drop / flavour line above. |
| **H29** "Copper Wheel Rises on Pier 4" (DL §1A) | An Act 2 headline after wave 3 | **Retarget:** keep the wording. It fires at Act 3 start, or is already on the Times board when the player first sees the Pier 4 wheel that night. Not an Act 2 event. |

**Covered-wheel tease (Act 2, optional).** BAL §2.1 / PR #18 aimed `covered_wheel` at MiddlePier `WHEEL_C`. **Retarget** that tease to the Pier 4 T-head (carpenters, a canvas-covered wheel, no ride). The Act 2 note already flagged this; it is settled here.

**Code still to change when someone next edits the game** (not done here): `carnival_pier.gd` and its attach in `npc_hooks.gd`, `test_carnival_pier.gd`, comments in `pier4_ferris.gd` / `pier_shells.gd` / `pier_shells_map.md` / `carnival_play.gd`. A box folder `/workspace/wgh-remove-middlepier-ferris` already exists for that work; this file does not touch it. Full list: Act 3 note §11 and §12.

