# Rebaseline — Ebb And Flow as Model Reference Voice

**Date:** 2026-09-17 PT  
**Trigger:** CEC correction (via Cornelius) — Library Students was incorrectly used as Model Reference Voice. **Ebb And Flow** is the first Watcher episode ever; its VO is the Model Reference Voice.

## Reference change

| | Before (wrong) | After (correct) |
|--|----------------|-----------------|
| Title | Library Students | **Ebb And Flow** |
| Playlist index | 1 | **439** |
| Video id | `pWMZa1Lc7DU` | **`Ii0GPplYMSE`** |
| URL | https://www.youtube.com/watch?v=pWMZa1Lc7DU | https://www.youtube.com/watch?v=Ii0GPplYMSE |
| Local WAV | `reference/ep001-Library-Students.wav` (now archived) | `reference/ep439-Ebb-And-Flow.wav` |

- Archived old reference: `reference/archived-ep001-Library-Students.wav`
- Old group folder renamed: `groups/A-ep1-reference-SUPERSEDED/` (see `SUPERSEDED.md` inside)
- New Group A folder: `groups/A-ebb-and-flow-reference/`
- Group B folder retained/refilled: `groups/B-other-or-unassigned/`
- Threshold unchanged: **≥ 0.78 → A**, **< 0.78 → B**
- Silent rules unchanged; no re-download; reused `_work/audio/` WAVs + Resemblyzer cosine similarity

VO (Ebb And Flow): *“Boats come and go / Same tide, different day / Wonder if I'll ever follow.”*

## Before vs after counts

| Bucket | Before (Library Students ref) | After (Ebb And Flow ref) | Δ |
|--------|------------------------------:|-------------------------:|--:|
| Group A | **369** | **324** | **−45** |
| Group B | **65** | **110** | **+45** |
| Silent | **5** | **5** | 0 |
| Speaking total | 434 | 434 | 0 |
| Public total | 439 | 439 | 0 |

### Did counts actually change?

**Yes.** Net **45** episodes left Group A for Group B (53 A→B minus 8 B→A). Silent list unchanged (ep055, 078, 185, 398, 418). CEC’s “maybe no changes?” hypothesis is **false** for aggregate counts — the new reference is close to Library Students (sim 0.8623 either direction) but enough edge cases flip at the 0.78 threshold.

## Key titles AFTER rebaseline

| Title | Index | Id | Group AFTER | sim → Ebb And Flow | sim → Library Students (archived) | Notes |
|-------|------:|----|-------------|--------------------:|----------------------------------:|-------|
| **Ebb And Flow** | 439 | `Ii0GPplYMSE` | **A** | **1.0000** | 0.8623 | New reference (was A @ 0.8623) |
| **Sea Surprises** | 438 | `-oIpR9-nFVY` | **A** | **0.8406** | 0.8047 | Stays A; closer to Ebb |
| **Sky Ships** | 436 | `mVevBlO2_7A` | **A** | **0.8018** | 0.8181 | Stays A |
| **Breathe While You Can** | 435 | `kUjov3e0B5w` | **B** | **0.7146** | 0.7141 | Stays B (still below 0.78) |
| **Library Students** | 1 | `pWMZa1Lc7DU` | **A** | **0.8623** | 1.0000 | No longer reference; still A |

CEC examples Sea Surprises / Sky Ships land with Ebb And Flow in **A**. **Breathe While You Can** does **not** clear 0.78 vs Ebb And Flow (0.7146) — same holding-bin outcome as before vs Library Students.

## Moves (A↔B)

- **Total moves:** 61  
- **A→B:** 53  
- **B→A:** 8  
- Full CSV: `_work/rebaseline-moves.csv`  
- Full JSONL: `_work/rebaseline-moves.jsonl`  
- All speaking rescores: `_work/rebaseline-ebb-and-flow-all.jsonl`  
- Summary JSON: `_work/rebaseline-summary.json`  
- Pre-rebaseline A/B manifests archived: `_work/archive-pre-ebb-rebaseline/`

### B→A (8) — now closer to Ebb And Flow

| index | id | title | old sim (Library Students) | new sim (Ebb And Flow) |
|------:|----|-------|---------------------------:|-----------------------:|
| 21 | `mzHVPObUOVY` | “Derelict Galleon” | 0.7697 | 0.8463 |
| 113 | `1PXe3GLfwtg` | “Terpsichore My Friend” | 0.7769 | 0.7998 |
| 181 | `PA7qT9cL4NA` | “Moonlight On Foam” | 0.7527 | 0.7883 |
| 328 | `0l0eybVzc-g` | The Watcher of Grey Harbour- “Tuxedoed Rider” | 0.7667 | 0.8247 |
| 333 | `radtGpQGcJw` | The Watcher of Grey Harbour- “Wrong Intentions” | 0.7503 | 0.8241 |
| 337 | `su7F_T2rvDM` | The Watcher of Grey Harbour- “That Wave Again” | 0.7604 | 0.7946 |
| 345 | `JbfEC_qf2TA` | The Watcher of Grey Harbour- “What Year Is It?” | 0.7631 | 0.7825 |
| 369 | `DdX3EJSWcFU` | Mid Day Aurora | 0.7742 | 0.8422 |

### A→B (53) — fell below 0.78 vs Ebb And Flow

| index | id | title | old sim (Library Students) | new sim (Ebb And Flow) |
|------:|----|-------|---------------------------:|-----------------------:|
| 11 | `aK6ww-HgtW8` | Surf Crab Circus | 0.7807 | 0.7039 |
| 32 | `nfBjVVQFgsY` | “Youthful Tuning ” | 0.8389 | 0.7792 |
| 50 | `lK4BuFEJ3Cs` | “Giddy Up Tumbleweed” | 0.7871 | 0.7285 |
| 52 | `R_3GTmcMUUk` | “Heavy With Silver ” | 0.7911 | 0.6987 |
| 57 | `6y2_Ym9PHE0` | “Sand Witch” | 0.8191 | 0.7327 |
| 59 | `nqvloYyYKI8` | “Sea Scorpions ” | 0.8217 | 0.6957 |
| 60 | `hOfGKtujTj4` | “Time Chaser” | 0.7961 | 0.7294 |
| 61 | `EdizMMu2rV4` | “Hits The Target” | 0.8195 | 0.7177 |
| 64 | `UpuGcNvFgOQ` | “Mesmerizing Tactics ” | 0.7821 | 0.716 |
| 71 | `-44VpMzx1kQ` | “Famous MEAT Clown” | 0.8167 | 0.7797 |
| 72 | `PMZxlyC8yLg` | “Time Is Ticking ” | 0.7801 | 0.7271 |
| 80 | `R7gzPlDHy0w` | “Sea Anenome Choir” | 0.8012 | 0.7521 |
| 81 | `Ni56dFuqh6U` | “Sandy Shoes” | 0.8129 | 0.756 |
| 85 | `UVfXe8iusDg` | “The Hidden Cove” | 0.7905 | 0.7332 |
| 89 | `i-cA6lsW_eI` | “I’ll Never Return” | 0.8173 | 0.7252 |
| 90 | `vmILIZEEoq8` | “Favourable Fortune” | 0.7896 | 0.7441 |
| 91 | `jC6gHenC8OY` | “Fish-like MEAT Cutlets” | 0.8158 | 0.7376 |
| 97 | `YqCEB-ECgtk` | “Ghost In A Machine” | 0.8062 | 0.7128 |
| 99 | `pHdvGZ6PxMA` | “Quite A Swab” | 0.7988 | 0.7652 |
| 107 | `gZREPKf-Ezk` | “Salvoltarr Fortunes” | 0.7913 | 0.7528 |
| 115 | `MeqQwVH-ux8` | “Chance of Frog Rain” | 0.7841 | 0.6941 |
| 121 | `BfPUmxZJLes` | “Laboratory Sea Coal” | 0.8466 | 0.7779 |
| 137 | `Xspm_zrJNAg` | Reigning Frogs | 0.7915 | 0.7309 |
| 139 | `ttybO87qkEY` | “Buried Treasure” | 0.8043 | 0.709 |
| 144 | `SNO-NeYR0sM` | “Root Beer Barrel?” | 0.8127 | 0.7496 |
| 152 | `KOPNXamYIfA` | “Wheel Of Cheese” | 0.8515 | 0.7764 |
| 154 | `ZZXBEYb5LUY` | “Causing A Skirmish” | 0.7906 | 0.7434 |
| 168 | `bKqhJzcDiQY` | “File A Complaint” | 0.8002 | 0.779 |
| 173 | `Bgc13ww_udg` | “Paints The Air” | 0.8025 | 0.7378 |
| 195 | `BHg9CU-yA8I` | “Instantaneous Karma” | 0.7893 | 0.6811 |
| 196 | `IGIJ4j5oyqg` | “Cure That Scurvy” | 0.8554 | 0.7675 |
| 202 | `BpOHGuXL6r4` | “Spirits and Surprises” | 0.8203 | 0.7755 |
| 216 | `38rMQiYSpYs` | Finally Seeing | 0.8079 | 0.6942 |
| 217 | `6lfawjSCieI` | Lavender | 0.8413 | 0.7655 |
| 226 | `49eIa6DF9uw` | The Duke Approacheth | 0.803 | 0.7558 |
| 238 | `z6w8XvvbXho` | The Watcher of Grey Harbour- “Escape To The Deep” | 0.8464 | 0.7693 |
| 264 | `w-7RVJWH4OI` | “Giggling Pier” | 0.7917 | 0.7469 |
| 266 | `0MvFJ9uw1XU` | “Fish Frenzy” | 0.8214 | 0.7439 |
| 271 | `eqaKTJXPaMk` | “Bye Santa” | 0.8106 | 0.7049 |
| 272 | `U62ae2vAgXg` | “Christmas Miracle” | 0.833 | 0.775 |
| 274 | `KCyXejrupI8` | “Octopus Gift” | 0.8059 | 0.7332 |
| 275 | `dIqGcqQo9u8` | “Games And Toys” | 0.8321 | 0.7565 |
| 277 | `zp55JrK1GB8` | The Watcher of Grey Harbour- “Ketchup Joe Arrives” | 0.8463 | 0.7458 |
| 281 | `W60LGLdSpak` | The Watcher of Grey Harbour- “Finkman Meets Gary” | 0.7843 | 0.7092 |
| 283 | `XnBC96D5qRM` | The Watcher of Grey Harbour- “Santa’s Pizza” | 0.7824 | 0.7169 |
| 286 | `NVwwSxoCYQ8` | The Watcher of Grey Harbour- “Santa’s Patties” | 0.7934 | 0.7154 |
| 287 | `uxhzmOd08is` | The Watcher of Grey Harbour- “Santa’s Sandwiches” | 0.782 | 0.7035 |
| 289 | `bJaeqVaMBXM` | The Watcher of Grey Harbour- “Santa Claus Arrives” | 0.7928 | 0.7345 |
| 308 | `ZHSlhGYsua8` | “Tellin’ Tales” | 0.8324 | 0.7669 |
| 339 | `ywz5u5w2khE` | Barnacle Monk | 0.7928 | 0.7785 |
| 360 | `Bw-utJVJ9Jo` | Some Secrets Sing | 0.781 | 0.7342 |
| 389 | `1_9jXQ5oNpU` | The Watcher of Grey Harbour- “In My Toe”. | 0.7827 | 0.6957 |
| 422 | `ma-yO4LfbUY` | The Watcher of Grey Harbour- “Whale Man”. | 0.7977 | 0.7229 |

## Manifests

- `groups/A-ebb-and-flow-reference/manifest.csv` (+ `.jsonl`) — column `similarity_to_ebb_and_flow`; also keeps `similarity_to_ep1_library_students_archived`
- `groups/B-other-or-unassigned/manifest.csv` (+ `.jsonl`) — same columns
- Audio/transcripts hard-linked or copied from existing `_work/audio/` and archived transcripts (no re-extract / re-transcribe)

## Silent (unchanged)

| index | title |
|------:|-------|
| 55 | Raven's Eye Tour |
| 78 | Popcorn Secret |
| 185 | What A Drag |
| 398 | The Heart Leaves |
| 418 | Butterfly |

## Policy notes

- No British or finer accent clusters invented.
- Page stays gated — no Wix publish from this pass.
- No email / Drive / messaging from this pass.
