# The Watcher of Grey Harbour: pier prototype (Godot 4.7.2)

A tiny free playable prototype. You are a **revenant**, a pale translucent ghost trailing mist, who drifts out of the
**Grey Harbour town (v5: 1840s fronts, Ops' talking townsfolk, the drowned beach booth, the crab-run Bureau of Sand)** and down the foggy pier toward one warm lantern. At the far end stands **the Watcher**. Walk up close,
press **E**, type a line, and he answers through a **small local LLM** running on this machine: 1–4 short poetic, melancholy lines,
grounded in canon lore by a keyword retrieval step, always speaking to you as a ghost. If the LLM can't be reached, he falls back to canned lines.
Far out in the water beyond the pier, the **Pier Thing** from Harbour v2 stands wading in the fog. It's silent and only breathes.

## Changes on 1 Oct 2026 (upgrade pass)
| Area | What changed |
|---|---|
| **Player** | The capsule is gone. `assets/revenant/revenant.glb` (13,958 tris, 53-bone game rig) is a gaunt MPFB figure in a procedural tattered shroud, hood and skirt, built headless by `tools/blender/build_revenant.py`. Clips: `Revenant_Walk` (the CMU 91_14 walk, retargeted) and `Revenant_Float` (procedural 8 s hover idle), crossfaded by speed. `scripts/revenant.gd` + `shaders/revenant_ghost*.gdshader`: translucent pale body, cold fresnel rim, soft inner glow and pulse, frayed edges that drift (vertex colour R = tatter mask), fades to mist at the feet, hovers 13 cm and bobs. Two-pass draw (depth pre-pass, then colour) so you never see eyes or folds through the head. Two CPU mist emitters (a world-space trail and a hem). A faint cold `GhostLight` rides with it; footsteps are muted (ghosts glide) |
| **Watcher idle** | `assets/watcher/watcher-game.glb` carries a real **`Watcher_Idle`** loop (8 s, keyed in `tools/blender/build_watcher_game.py`): breathing, weight shift, slight arm sway, head drift. `watcher_npc.gd` plays it and layers the head-turn toward you on top. The frozen-walk-frame pose is only a fallback now |
| **Watcher decimation** | v2 GLB: **239,936 tris** → game GLB **54,408 tris** (collapse decimate per part: coat 0.15, knit 0.12, beanie 0.22, body 0.75; eyes, brows, lashes and buttons untouched). Large textures downscaled to 512–1024 px. Solid white eyes, pale ashen-grey skin, grey beanie and long charcoal double-breasted coat kept (before/after: `tools/blender/work/dec_compare.png`). The "414k" in the brief was the Watcher (240k) **plus** the pier set (174k); the set itself was not decimated |
| **Face ink** | `ink_post.gdshader` lines are lighter overall (strength 0.55 → 0.45, threshold 0.11 → 0.13), and `main.gd` projects the Watcher's head to the screen each frame so the shader fades its lines to 12 % in a soft circle over his face (full strength again at the edge of his head) |
| **Dialogue** | New system prompt + 2 few-shot examples (`npc_config.cfg`), lore retrieval (`scripts/lore_retriever.gd` over `lore/lore_snippets.json`, 40 canon snippets), 1–4-line verse cleaner, ghost-address rule, cache-friendly prompt layout. Model stays **qwen2.5:1.5b** (see "Model choice"). Transcripts in `docs/dialogue/` |
| **Voice hook** | `main.gd` emits **`reply_ready(text)`** once per final Watcher line (see "Hook for voice / TTS"). `res://voice/` (Cornelius's OmniVoice wiring) connects to it; it was not edited here |
| **Town** | The **Grey Harbour v3 expansion** (`../world-expansion/harbour-world-v3-expansion.glb`, 262,872 tris) is in the scene as `assets/town/town.glb`: same meshes, joined into 41 chunks, trimesh colliders, visibility ranges, 5 warm lamps lit. The pier's landward wall is gone; the game now **starts in the pier-head plaza** and you walk from town down the pier |

## Changes on 1 Oct 2026, afternoon (round 2 + Grey Harbour v4)
Round-2 media (before v4) is kept in `docs/round2/` and the v4 capture in `docs/v4/` (`screenshots/`, `watcher-pier-gameplay-round2.mp4`, 56 s). `docs/screenshots/` and `docs/watcher-pier-gameplay.mp4` are the v4 capture.

| Area | What changed |
|---|---|
| **Reference study** | Stills from CEC's episodes: `docs/reference/episode-frames-a.png`, `-b.png`, list in `episode-frames-sources.txt` |
| **Sea** (`shaders/water.gdshader`) | 3 slow swells + chop, cel-banded shading, inked crest streaks with a small emission so they read through the fog; the water plane is 260 m, 128×128 |
| **Gulls** | `scripts/gulls.gd`: small flocks that flap/glide across the sky over the pier, with 4 CC0 cries (`assets/sounds/gulls/`). Cornelius's `audio/harbour_audio.gd` also plays ambient gull cries, so there are two gull sources |
| **Revenant** | Face softened and fingers curled in Blender, a new `Revenant_Glide` clip (no more trudge), mist/hollow shader, chest ink masked. **Face veil** (`revenant_ghost.gdshaderinc`: `face_veil`, `face_center`, `face_radius`; `revenant.gd` follows the head bone): the face is a soft misty glow with two dark hollow sockets, no doll mouth |
| **Signs** | They were never vertical (the round-1 check camera was degenerate). Boards made solid; ROPE · NETS · OIL and BUREAU OF SAND rebuilt in Crimson Text (OFL); sign text pushed 2.5 cm off its board, so "CHANDLER" no longer clips to ".NDLER" |
| **Town period look** (`tools/blender/build_town.py`, `shaders/town_period.gdshader`) | 1840s palette; surface kinds in vertex alpha; cobbles as flat quads (no more dashed ink lines); glass drawn as 24×30 cm timber multi-pane sashes; modern bits removed (telephone poles and wires — this also removes the lore telephone line); props decimated (v3 dressing 94k → 38k tris); the plaza anchor is now weathered iron so it is outlined instead of a black blob |
| **Grey Harbour v4** | From `../world-expansion-v4/`: Ops' 1840s fronts (`V4F_*`), continuous paving, the drowned **beach telephone booth** at (39.7, −0.98, 25.3), and the v4 colliders (`assets/town/town_colliders_v4.glb`, 144 bodies). `build_town.py` auto-detects v4. `main.gd` swaps the stair-flight hulls for invisible ramps and flattens the landing hulls (their lips stopped the player) |
| **Townsfolk** | 8 MPFB extras (`assets/townsfolk/*.glb`, ~132k tris total) on 7 routes from `waypoints.json`, run by `scripts/townsfolk.gd`: ±8 % pace per person, random cycle offsets, idle at pauses, the two kids half a lap apart, no shadows, fade at 48 m, animation paused past 60 m. No colliders (you pass through them) |
| **Kenney props** (`scripts/town_props.gd`, `shaders/kenney_muted.gdshader`) | CC0 stalls, carts, barrels, crates, lanterns and a tall ship, colour-muted to the palette, moved off the townsfolk routes |
| **Pier shed** (CEC's request; `scripts/pier_shed.gd`) | The gabled storehouse off the pier's west side (x −6.6..−2.03, z −29.3..−24.6) is now connected: a 9-plank landing on bearers and posts spans the 0.64 m gap to the deck edge (x −1.39); the rope rail is cut between the posts at z −27 and −24; a period ledged-and-braced oxblood **plank door** (limewashed frame, 2 strap hinges, iron ring handle, thumb latch and keeper) on the wall facing the pier; a lean-to door hood on brackets and a lit iron lantern beside the door so the entrance reads from up the pier. Colliders: landing floor, side guards, shed body, rail split around the gap. Shots `02c_pier_shed` (close) and `02d_pier_shed_wide` (from up the pier, the old 02b angle) |
| **Music zones** (`npc_config.cfg`, parent-approved) | Town playlists switched on, with zone boxes measured from the town GLB (pier, quay street, plaza, Bureau of Sand, chandler, tavern, warehouse No. 3, Times, net sheds incl. the beach booth, boathouse, cliff lookout). Backup: `../godot-pier-dist/npc_config.cfg.bak-pre-town-zones` |
| **Player** (`scripts/player.gd`) | Step-up of 0.42 m (`_try_step`, test_move based; a far probe so the round foot clears boardwalk edges, with a short-probe fallback) and a 0.45 m floor snap: kerbs, the beach boardwalk (0.3–0.4 m ledges) and ramp/landing seams no longer stop you |
| **Autopilot shots** | `00a` face, `00c` plaza, `00d` quay, `01b` gulls, `02b` sea, `02c` shed, `02d` shed wide (round 3 adds `00e` Tavern awning, `00f` telephone line, `00g` revenant full body, `07` / `07b` / `07c` Market pier at noon, `08_tod_*` day/night set) |


## Changes on 1 Oct 2026, round 3 (revenant robe, Market pier, day/night, Grey Harbour Tavern, polish)
| What | Details |
|---|---|
| **Revenant: hooded burial robe** (`tools/blender/build_revenant.py`, `shaders/revenant_ghost.gdshaderinc`, `scripts/revenant.gd`) | The round-2 shell followed the body and read as an unclothed mannequin. It is now a **loose robe** from a collar and shoulder cape to the ground (40 segments, soft folds, it flares below the hips into a ragged, uneven hem that frays into mist), **bell sleeves** that run past the fingertips with ragged cuffs (the hands are gone, so there is nothing to clip), and a **deep cowl** that projects 12 cm in front of the face, with a drooping brim, a peak at the back, a narrower face opening and a ragged mantle over the shoulders. The face is pressed into a smooth shallow mask (no nose, lips or cheeks) and the shader turns it into a **dark smoky hollow** (`face_shadow`) with a faint cold breath of light. The two **sockets** are wider, deeper black voids with a faint cold glow far inside (`hollow`, `pinpoint` 0.3). The inside of the hood draws as deep shadow (`inner_dark`, back faces, `FRONT_FACING`). Still translucent, glowing and wispy. 9,320 tris (was 13,958). Shots `00a_revenant_face`, `00_revenant_town`, `00g_revenant_full` |
| **Market pier** (`scripts/market_pier.gd`) | No location was given in `MUSIC_MAP.md` / `TIME_OF_DAY_MAP.md` (only "future, bounds TBD"; lively at noon, packing up at twilight, empty after dark). It is built as a **branch off the main pier's east side**, close to the quay: a plank deck x 1.39 → 14.2, z 2.7 → 9.3, top y 0 (flush with the pier), on piles, with a timber hand-rail and a lettered entrance arch (GREY HARBOUR MARKET). **Seven booths** with plank counters, back shelves, striped canvas canopies with scalloped valances, gold-lettered name boards and hanging iron lanterns: SPECIMEN JARS, ODD SHELLS, LAMPS & LANTERNS, GROTEN EXCHANGE (coin stacks, strongbox, balance, ledger), SALVOLTAR'S FORTUNES (crystal ball, cards, charms), SELKIE & SIRENA CURIOS (sealskin, comb, mirror, scales, glass floats) and FOG, BOTTLED across the far end. The pier's east rope is cut at the junction and its rail collider split. Colliders: deck, rails, every booth. Follows the clock: goods out in the morning and at noon, the shelves packed away at twilight (lanterns lit), bare counters after dark. All primitives merged into a few meshes (one per colour). Shots `07_market_pier_noon`, `07b_market_pier_wide`, `07c_market_booths` |
| **Day/night** (`scripts/day_night.gd`) | A game clock with **morning, noon, twilight, dark**: each holds for 240 s of play, then the background sky colour, ambient light, sun/moon colour, energy and angle, fog colour and density, the ink grade (tint, desaturation), the water colours and the town lamps blend over 6 s. **Twilight is the start.** Every change calls `HarbourAudio.set_time_of_day(period)`. **Debug key: F6 (or T)** cycles to the next period (ignored while you type to the Watcher). `-- --tod=noon` starts in a period, `-- --period_seconds=N` changes the hold. Shots `08_tod_morning/noon/twilight/dark` (same camera) |
| **GREY HARBOUR TAVERN** (CEC) | The plaza building's fascia board (the old CHANDLER, in `00c_town_plaza`) now reads **GREY HARBOUR TAVERN**: gold Crimson Text Bold on the same dark plank board, laid on the plaza-facing face (never mirrored) and sized to fit the 5 m board. Its bracket sign now reads ALES · SUPPER. The quay Tavern (x −13.9) keeps its own small TAVERN sign. The music zone for this building is still called `ship_chandler` in `npc_config.cfg` (not renamed here; see the note to Cornelius) |
| **Tavern awning** (`scripts/period_dressing.gd`) | The quay Tavern's v4 porches are dropped (`build_town.py`) and replaced with a period awning: broad bottle-green and cream canvas stripes over a timber wall plate and front rail, five cast-iron wall brackets with struts and scrolls, a dark green valance band lettered ALES · WINES · SPIRITS and a scalloped edge. Shot `00e_tavern_awning` |
| **Telephone line** (`scripts/period_dressing.gd`) | The lore line is back in a 1900s-1920s form: 9 creosoted wooden poles with two crossarms, iron braces, green glass insulators on pins and iron step pegs, carrying sagging wires from the cliff top past the Grey Harbour Tavern to the pier head, out along the pier's west side to the pier telephone booth, and east along the sea wall to the drowned beach booth. Pole bases are found by raycast. Poles on land have colliders. Shot `00f_telephone_line` |
| **Gulls** (`scripts/gulls.gd`) | Duplicate cries fixed. HarbourAudio's ambience bed owns the distant gull cries, and `gulls.gd` only fills in when that bed is absent. Flock birds still cry as they pass. The gulls are about 45 % bigger (scale 1.35–1.6) and fly lower and closer (4.5–10 m up, 40 % less sideways spread) |
| **Townsfolk timing** (`scripts/townsfolk.gd`) | Pace spread ±14 % (was ±8 %), a slow personal ebb and flow in pace (±7 %, 25–60 s period, walk clip scaled with it) and pauses that vary (route pauses × 0.7–1.4, plus a 12 % chance at any waypoint of a 1.5–4 s stop to look at something). The two children share one pace curve and never stop on their own. `tests/test_townsfolk.gd`: closest approach over 15 min of game time is 2.45 m |

### Zone bounds for Cornelius (Godot coords `[cx, cy, cz, sx, sy, sz]`)
- `market_pier=[7.8, 2.0, 6.0, 12.8, 6.0, 6.6]`: the branch deck x 1.4..14.2, y −1..5, z 2.7..9.3. It overlaps the `pier` box (x up to 7), so it must be entered after `pier`. That happens naturally, because you always walk off the pier onto it.
- `phone_booth=[39.7, 0.5, 25.3, 5.0, 5.0, 5.0]`: the drowned beach booth (collider centre 39.7, −0.48, 25.3) and the shingle around it, x 37.2..42.2, y −2..3, z 22.8..27.8. It sits inside `net_sheds`, so it is the smaller box entered last.
- Not enabled in `npc_config.cfg` (left for Cornelius, as asked).

### Shipping notes
- Targets: **Steam (PC), iOS, Android**; Switch is a stretch. The Compatibility renderer and the tri budget (town ≈ 205k, townsfolk ≈ 132k, pier set 174k, Watcher 54k, revenant 14k) are fine on desktop; mobile will want the townsfolk thinned (LOD or fewer on screen) and the town dressing decimated further.
- The **live LLM is prototype-only**. The final game's dialogue should be pre-written branching chains (Dialogic or JSON) mapped to **pre-rendered voice** from a commercial-safe TTS or a voice actor. OmniVoice (`voice/`) must not ship.
- Polyfork assets ship **inside** the game only (see `SOURCES.md`).

### Local models on the box's Ollama (1 Oct 2026)
| Model | Licence | Status |
|---|---|---|
| `qwen2.5:1.5b` | Apache-2.0 | **default** for the prototype |
| `qwen2.5:7b` | Apache-2.0 | present; too heavy next to the other jobs here (OOM risk) |
| `qwen3:4b-instruct-2507` | Apache-2.0 | **removed** this round |
| `llama3.2:3b` | Llama 3.2 Community | removed from the box by someone else (not by this pass) |
| `qwen2.5:3b` | Qwen Research (non-commercial) | deleted earlier, never use |

Everything here is free: Godot (MIT), Kenney's starter kit (MIT code + CC0 assets), Ollama + Qwen2.5 1.5B (Apache-2.0),
and CEC's own Blender assets. No paid API, trial or card was used. **The xAI API was not called.**

## Changes on 1–2 Oct 2026, v5 integration (Ops' townsfolk v5, the Bureau of Sand, the pier fix)
Sources (read only): `../world-expansion-v5-townsfolk/` (`harbour-world-v5-expansion.glb`, `harbour-world-v5-colliders.glb`, the 8 townsfolk, `routes_v5.json`, `personalities.json`, `npc_controller.gd`, `townsfolk_manager.gd`) and Ops' Bureau of Sand package (castle GLB + json, `crab_lunch_route.json`, 5 crabs re-exported as v5.1).
The work started on 1 Oct (about 11:20 AM–1:37 PM PT, when that run stopped without a report) and was finished on 2 Oct (about 12:20 PM PT onwards). v5 media: `docs/v5/screenshots/` and `docs/v5/grey-harbour-v5-tour.mp4`.

| What | Details |
|---|---|
| **Town v5** (`tools/blender/build_town.py`) | Rebuilt from the v5 expansion (`V5` flag). The castle's `GH_BUREAU_*` meshes are left out of `town.glb` (the Bureau is its own node). New colour rules: `V5_PierMain_Bent` (tarred timber), `V5_PierSeabed`, `BoardwalkBerm` (beach). Colliders now come from `assets/town/town_colliders_v5.glb`. Round-3 builds kept as `tools/blender/work/town_r3.glb` / `town_lamps_r3.json` |
| **Pier fix** (`scripts/main.gd`) | **One deck collider only:** the hand-made pier deck box is gone, the deck is Ops' `COL_V5_PierMain_Deck`. The z = 16 wall-gap stand-in boxes are gone too (Ops' WallJoint and Cheeks fill the gap). The rope rails and the seaward end wall stay. The stair ramps now start at the foot of each flight (they started 0.5 m out and made a side wall that snagged the Sailor). The ghost collider `GH_COL_TelephonePole_2` (the v4 pole whose mesh is retired) is dropped. Shots `10_pier_wall`, `10b_pier_wall_close` |
| **PIER_SLOT check** | The Market pier stays the east branch (deck x 1.39–13.7, z 2.7–9.3; shortened by 0.5 m). It is clear of **PIER_SLOT_E1** (x 14.11–16.89) by about 0.4 m. It cannot move into a slot: a slot is 2.78 m wide and the booth rows need about 6.6 m. It does sit on **BERTH_Main_E2** (4, 3) and **BERTH_SlotE1_W** (11.5, 3) (on the Ops list below) |
| **Townsfolk v5** (`scripts/townsfolk_manager.gd`, `scripts/npc_controller.gd`, `assets/townsfolk_v5/`) | Ops' 8 townsfolk replace the v4 extras: Abel Crane, Tobias Wren, Jack Marlow, Ned Harrow, Mr Josiah Thorne, Mrs Martha Pell, Elsie Pell, Pip Doyle. They walk their own routes, meet in pairs at fixed spots and talk (speech lines over their heads): `east_quay` (Thorne buys fish from Tobias), `tavern_quay` (Jack and Ned), `bench` (Abel and Martha) and `net_sheds` (Elsie and Pip). `main.tscn` points the Townsfolk node at the manager (`data_dir = res://assets/townsfolk_v5`, `player_path = ../Player`). Changes to Ops' scripts: the step helper probes a foot-radius ahead like `player.gd` (the Sailor stuck at `GH_COL_StairTopLip` without it), and `reduce_clipping()` grows the worst cloth layers a little (`_CoatTails` 3 cm, aprons and skirts 0.6–1.8 cm, shawl 0.6 cm). Props and poles moved off the v5 routes and meeting spots (`town_props.gd`: red stall, tavern barrels, crates, east barrels, cart; the green stall removed; `period_dressing.gd`: the cliff-top and east poles). The v4 townsfolk (`townsfolk.gd`, `assets/townsfolk/`, `test_townsfolk.gd`) moved to `../godot-pier-retired/`. Shots `09_townsfolk_tavern_chat`, `09b_townsfolk_east_quay`, `09c_townsfolk_bench` |
| **The Bureau of Sand** (`scripts/bureau_of_sand.gd`, `assets/bureau/`) | Ops' crab-run sandcastle office on the shingle at (46.8, −0.23, 32.6), yaw −123°. The castle GLB's own COL hulls are dropped (the world colliders already have them). Vertex colours get a warm sand tint. 5 crab clerks at their desks, each looping its work clip (the extra closing key trimmed). **Lunch breaks:** the first 20–45 s after start, then every 90–180 s; Nipper walks out to the OUT TO LUNCH table, Pinchley follows 3.5 s later, they eat and walk back. A small yield keeps them apart: Pinchley holds still for up to 2.5 s when it closes within 0.14 m of Nipper (then a 3 s cooldown). **Peek:** walk within 2.4 m and the roof, front wall and sign lift away so you can see the clerks inside (they come back past 3.0 m); **F7** forces the peek on or off. The colliders stay, so you still can't walk in. `-- --lunch_in=N` sets the first break. Shots `11_bureau_exterior`, `11b_bureau_peek_inside`, `11c_bureau_lunch_break` (the tour shows the Bureau at noon) |
| **Revenant hood and chin** (`tools/blender/build_revenant.py`) | The cowl is looser cloth instead of a shell: wider at the sides, a soft point that falls back off the crown, slack that sags at the sides, vertical folds and a ragged opening (`tatter_mask` 3). The lower face below the sockets and the neck are deleted, so the old chin edge no longer draws an ink line inside the hood. The tiny open ring at the crown is closed (it showed as a black dot from the front). 7,535 tris (was 9,320). The round-3 GLB is kept as `tools/blender/work/revenant_r3_game.glb`. Shots `00a_revenant_face`, `00h_revenant_hood_side`, `00g_revenant_full` |
| **v5 tour** (`main.gd _v5_tour`, `-- --v5tour --shots=DIR`) | Scripted camera tour of the v5 work (pier wall, the three pair meetings, the Bureau outside / peek / lunch, the revenant), then quits. `MODE=--v5tour OUT=docs/v5 VIDEO=grey-harbour-v5-tour.mp4 tools/capture.sh` records it (`capture.sh` now takes `MODE` and `VIDEO`). `--still_z` gained `--wait_s`, `--peek`, `--lunch_in` and `--npc/--npc_dist/--npc_side` |
| **Tests** | New `tests/test_townsfolk_v5.gd` (real-game sim, 900 s) and `tests/test_bureau.gd`; `test_boardwalk.gd` now uses Ops' `GH_COL_V5_BeachBoardwalkRamp_3`. Debug helpers moved to `../godot-pier-retired/tests_debug_v5/` |

### Zone bounds for Cornelius after v5
- **Changed:** `market_pier=[7.55, 2.0, 6.0, 12.3, 6.0, 6.6]` (was `[7.8, 2.0, 6.0, 12.8, 6.0, 6.6]`): the branch deck is now x 1.4..13.7 (shortened to clear PIER_SLOT_E1). `npc_config.cfg` still has the old value: not edited here, it is Cornelius's file.
- **New (proposed):** `bureau_of_sand_castle=[46.4, 0.5, 32.7, 5.0, 3.0, 5.0]` for the sandcastle and its lunch table (45.6, 32.8). The existing `bureau_of_sand` zone `[7.2, 2.0, 29.25, 4.4, 6.0, 5.0]` covers the old plaza kiosk, not the castle. The proposed box doesn't overlap `phone_booth` or `net_sheds` (x ≤ 45, z ≤ 30). Cornelius can add it or re-point `bureau_of_sand`.
- Unchanged: `phone_booth=[39.7, 0.5, 25.3, 5.0, 5.0, 5.0]` and all other zones. The `ship_chandler` key was not renamed.

### For Ops: breakages (priority false; listed here, not sent from this box)
1. `GH_COL_StairTopLip` has a 0.31 m vertical north face; `npc_controller.gd`'s short step probe left SailorStriped stuck coming down from the lookout. Fixed here with a foot-radius probe (suggest it upstream).
2. Crab lunch overlap: with Pinchley 3.5 s behind, the two crabs walk back nose-to-tail 0.07–0.11 m apart for about 10 s, and Pinchley passes Nipper's seat at about 0.09 m while Nipper eats (bodies are 0.12–0.14 m across). The clips cross both ways. Masked here with a yield (closest gap 0.138 m over 900 s).
3. The crab clips still carry the n+1 closing key (known). Trimmed here.
4. Cloth clipping in the townsfolk GLBs: the Gentleman's coat tails through his trousers, the girl's apron through her skirt (still pokes out at the back in a couple of walk frames here), the woman's boots through her hem. Masked here with a material grow.
5. `bureau_of_sand.glb` carries the same COL hulls as the world colliders (double colliders). The GLB's copy is dropped here.
6. The world colliders still contain `GH_COL_TelephonePole_2` (−4.3, 17.8) for a pole whose mesh is retired (an invisible post). Dropped here.
7. The Market pier sits on BERTH_Main_E2 and BERTH_SlotE1_W.
8. The Gentleman's and Tobias's trips differ (about 114 s vs 144 s), so there is a partner wait timeout every other cycle; they still meet about every 200 s.
9. For context (ours, fixed): godot-pier props stood on the v5 tavern and east_quay meeting spots and blocked 3 NPCs, and godot-pier's stair ramps snagged the Sailor.

## Changes on 2 Oct 2026, v6 / v6.1 integration (Ops' world-expansion-v6, v6.1 fixes, PSY-CORP, INT_TAVERN)
The full report is in `/workspace/scratch-v6/REPORT.md`. In short:
- **v6:** the look (ink/sky v6, F8 toggles back to v5), the whale and spout, GullManager gulls, the sea ring and the water edge fade, Ops' stair ramps and aprons, townsfolk v6, the Bureau collider dedupe, the PIER WITCHES' CHARMS booth, and the Arcade (ex-quay Tavern) with no runtime awning.
- **v6.1 swap:**
  - Re-run with `SRC=../world-expansion-v6 tools/v6/import_ops_v6.sh`, then `godot --headless --import`.
  - Arcade bulbs come from the `TownGlow` chunk (emissive, follows the lamp clock).
  - Bureau: clip lengths = last key + 1/24, a 56 s lunch for both crabs at delay 0 with no yield, and Nipper's 0.85-scale root walk unscaled.
  - PSY-CORP rig via Ops' `psycorp_rig.gd`; its windows are brighter after dark.
  - The pier shed is **Ops' baked shack** (door painted our red) **plus our lantern** (`pier_shed.gd build_lantern_only`); `-- --pier_shed=runtime` forces the old one.
- **INT_TAVERN** (`scenes/int_tavern.tscn`, `scripts/interior_tavern.gd`, `scripts/interior_door.gd`):
  - It loads in the background within 12 m of the plaza door.
  - Walk in or tap the door to enter: a 0.35 s fade, then you spawn at SpawnIn + POCKET (600, 0, 0). The town is hidden and paused, not unloaded, and `HarbourAudio.set_indoors(true)` is called.
  - The 0.8 m exit trigger at DoorOut takes you back to SpawnOut.
### Zone bounds for Cornelius after v6.1
- `grey_harbour_arcade`: unchanged.
- **`int_tavern` = `[600.0, 1.65, 38.2, 9.8, 3.3, 7.4]`, priority 3** (world coordinates, POCKET included). The interior scene already has a `MusicZone_int_tavern` Area3D on that box; it only needs tracks under `[music_zones]`.
- Gulls: `/root/Main/GullManager`, with signals `taken_over`, `gull_landed`, `gull_ate`, `gull_fled` and `gull_state_changed` (declared natively by Ops' v6.1 script).
### Tests after v6.1 (2 Oct 2026, 3:56–4:14 PM PT)
All PASS:
- test_town_walk, test_stairs, test_boardwalk, test_pier_shed, test_day_night, test_market_pier, test_music_zones, test_dialogue, test_dialogue_ingame
- test_bureau_collider_fallback (rewritten for v6.1's collider-free castle GLB)
- test_bureau, test_v6, the new **test_interior_tavern**, test_townsfolk_v5 (600 s), test_llm

## Changes on 2 Oct 2026 (evening), v6.2 + three interiors (Tavern v3, Times v2, Arcade v1 + Salvoltar)

- **Import:** `tools/v6/import_ops_v6.sh` also copies `godot/psycorp_fade.gdshader` (preloaded by `psycorp_rig.gd`) and `Salvoltar_Figure*.glb`. Re-imported townsfolk (GirlPinafore / WomanBonnet re-exports), Nipper, bureau json and the interiors.
- **Doors** (`scripts/interior_door.gd`, now per instance via `configure()`; main.gd `_add_interior_door`). Only one interior can be open at a time; doors and rooms are in the group `interior_sys` and are not hidden with the town.

  | Door node | Room | Door face (x, z) | Enter trigger centre (1.3 × 2 × 0.7) | Pocket |
  |---|---|---|---|---|
  | InteriorDoor | INT_TAVERN | (-0.065, 34.1) | (-0.065, 1, 33.75) | (600, 0, 0) |
  | InteriorDoorTimes | INT_TIMES | (15.18, 26.31) | (15.18, 1, 25.96) | (700, 0, 0) |
  | InteriorDoorArcade | INT_ARCADE | (-15.215, 26.40) | (-15.215, 1, 26.05) | (800, 0, 0) |

  The z values are the probed fronts of the exterior colliders (GH_COL_GreyHarbourTimes 26.31, GH_COL_Tavern 26.396), just in front of Ops' leaves. The x values are Ops' measured centres, not the briefs' 15.4 and -15.5. Exit triggers are 1.2 × 2 × 0.8, at DoorOut + 0.4 m into the room.
- **Rooms:** `scripts/interior_room.gd` is the base (VC/Signs unshaded × bake_gain, Glow emissive with no fog, Glass alpha with no cull and no depth write, WindowCard by period, music zones from either json form, exit trigger, NPC spots, `local_gain()`). `interior_tavern.gd`, `interior_times.gd` and `interior_arcade.gd` extend it.
  - **Tavern v3:** bake_gain 1.0 (the v6.1 1.6× boost is gone). It is not blown out.
  - **Times v2:** bake_gain 1.0, plus a local 1.8× vertex-colour lift on the office face of the counter and partition. Lamps change by period: at dark the typist lamp and `INT_TIMES_TypistLamp_Glow` are off, and the editor lamp and pendant stay on. Interact or tap at IA_Press for a 3 s run of lever, cylinder and bed. The candlestick phone rings every 35–70 s (shake plus a generated bell). The pendant sways.
  - **Arcade v1:** bake_gain 0.88. The cabinet sits on `INT_ARCADE_Salvoltar_CabinetMount`, and the figure loads from `FIGURE_PATH` (one constant, swappable) onto `INT_ARCADE_Salvoltar_FigureMount`. The orb has its own pulsing material, plus a purple OmniLight. Salvoltar sequence: within 1.3 m of IA_Salvoltar, tap or interact plays Wake → Gaze → Speak → Dispense → Idle. The fortune card is text from `dialogue/salvoltar_fortunes.json`, which is a DRAFT pending CEC approval and has no voice. Walking up wakes him to Idle, and after 8 s with nobody within 4 m he Sleeps. Groten: `COST_GROTEN` 2 is charged by `_try_charge()` only if `/root/Groten` or `/root/GrotenWallet` has `spend()`. Neither exists yet, so fortunes are free.
- **Music zones (world):** int_tavern [600, 1.65, 38.2, 9.8, 3.3, 7.4] p3; int_times [713.15, 2.8, 30.65, 8.4, 5.6, 7.6] p3; int_arcade [786.15, 2.0, 30.8, 8.7, 4.0, 7.4] p3; int_arcade_salvoltar [784.785, 1.8, 33.4, 3.2, 3.6, 2.4] p4. int_times and the two arcade zones have no tracks yet, so HarbourAudio keeps the street track playing (indoors muffling still applies).
- **PSY-CORP v6.2:** Ops' script and `psycorp_fade.gdshader` are used unmodified. main.gd still sets `fog_color` and scales only the glow materials (`_mats`) at night. The rig fades to fog grey at noon and twilight, and its windows are lit at night.
- **Bureau:** Nipper's 0.85 is baked into the GLB, so the runtime LunchBreak unscale is removed. test_bureau checks scale 1.0 and `min_gap`.
- **Tests:** new `test_interior_times` and `test_interior_arcade` (shared `tests/interior_test_base.gd`). test_v6 adds the doors, the PSY-CORP fade shader and a player walk over `COL_V61_StairTopApron_W`. test_town_walk disables all three doors.
- **Look-dev args:** `--interior[=Cam_X] --int_door=tavern|times|arcade --int_walk=x,z --salvoltar[=i] --press --int_hide=A,B`.

## Files
| Path | What |
|---|---|
| `project.godot`, `scenes/main.tscn` | the project (open in Godot 4.7.x). Renderer: **Compatibility (OpenGL 3 / WebGL 2)**, so desktop and web look the same and it runs without Vulkan |
| `npc_config.cfg` | **LLM settings**: `base_url`, `model`, `api_key` (blank), timeout, max_tokens, temperature, history, plus the Watcher's system prompt and greeting |
| `scripts/llm_client.gd` | OpenAI-compatible client (`POST {base_url}/chat/completions` via `HTTPRequest`). Lore context, few-shot examples, canned fallback lines, reply cleanup (strips `<think>` blocks, speaker labels, quotes and list marks; one sentence per line, at most `max_lines` = 4, drops a fragment cut off by `max_tokens`) and the ghost-address rule. Signal `reply_ready(text, from_llm)` |
| `scripts/lore_retriever.gd`, `lore/lore_snippets.json` | keyword retrieval: 40 short canon snippets with tags, distilled from `../lore-of-grey-harbour/` (episode refs in the text). Best 2 per question go into the prompt |
| `scripts/watcher_npc.gd` | the Watcher: material fixes, the `Watcher_Idle` loop (frozen-walk fallback), breathing, the head turn toward you, `get_head_position()` for the face-ink mask, and the Area3D talk zone |
| `scripts/revenant.gd`, `shaders/revenant_ghost.gdshader`, `revenant_ghost_depth.gdshader`, `revenant_ghost.gdshaderinc` | the player's ghost: material swap to the two-pass ghost shader, hover/bob/lean, walk↔float crossfade, mist particles |
| `assets/revenant/revenant.glb` | the revenant (built by `tools/blender/build_revenant.py`; work renders in `tools/blender/work/`) |
| `assets/watcher/watcher-game.glb` | the decimated Watcher with `Watcher_WalkCycle_InPlace` + `Watcher_Idle` (built by `tools/blender/build_watcher_game.py` from `../polyfork-harbour/watcher-walk-anim-v2.glb`) |
| `assets/town/town.glb`, `assets/town/town_lamps.json` | the v5 town (built by `tools/blender/build_town.py` from `../world-expansion-v5-townsfolk/harbour-world-v5-expansion.glb`, read only; earlier builds in `tools/blender/work/town_r2.glb` (v3) and `town_r3.glb` (v4)) and its lamp-head positions |
| `audio/`, `voice/`, `tools/watcher_tts/` | music/ambience and the Watcher's voice: **Cornelius's** work, see his notes. Not touched in this pass |
| `scripts/dialogue_ui.gd` | prompt, dialogue box, "the Watcher considers…" state, and a typewriter reveal |
| `scripts/player.gd`, `scripts/view.gd` | third-person walker and orbit camera, **adapted from Kenney's Starter Kit 3D Platformer** (MIT) |
| `scripts/market_pier.gd`, `scripts/day_night.gd`, `scripts/period_dressing.gd` | round 3: the Market pier branch and booths; the morning/noon/twilight/dark clock (F6/T); the telephone line and the Tavern awning |
| `assets/fonts/CrimsonText-Bold.ttf` | sign lettering for Label3D boards (Crimson Text, SIL OFL 1.1) |
| `tests/test_market_pier.gd`, `tests/test_day_night.gd` | round 3 walk / clock tests |
| `scripts/main.gd` | wiring, colliders, the lantern, and the `--autopilot` / `--still_z` capture modes |
| `scripts/pier_thing.gd` | merges the creature's per-part clips into one ping-pong loop |
| `shaders/ink_post.gdshader` | screen-space "ink drawing" pass: luminance Sobel lines, cold desaturated grade, paper grain, vignette |
| `shaders/water.gdshader` | swell + chop sea with cel bands and inked crest streaks |
| `assets/harbour/harbour-set.glb` | Polyfork-based set (copied from `../polyfork-harbour/`) |
| `assets/creature/pier-thing.glb` | the Pier Thing, exported from `harbour-set-v2.blend` by `tools/export_pier_thing.py` (the .blend is opened read-only and never saved) |
| `assets/sounds/kenney_walking.ogg` | Kenney CC0 footsteps |
| `tests/test_llm.gd` | headless LLM round trip, fallback, reply cleaner, ghost-address rule and lore retrieval checks |
| `tests/test_lore_dialogue.gd` | 12 lore questions through the real client; writes a Markdown transcript (`--out=…`, `--model=…`) and checks lines, words, canon spellings, address and voice |
| `tests/test_town_walk.gd` | headless physics walk: stand on the plaza, walk from the town onto the pier, get stopped by the chandlery wall |
| `tests/test_stairs.gd`, `tests/test_boardwalk.gd` | walk up all three cliff-stair flights and back; step from the shingle onto the beach boardwalk, along it and back down |
| `tests/test_pier_shed.gd`, `tests/test_music_zones.gd` | walk onto the shed landing to the door (rail gap, colliders); music zone switching at 22 stops (`-- --audio_headless=true`) |
| `scripts/pier_shed.gd` | the pier-shed landing, rope gap, door, hood, lantern and colliders |
| `scripts/townsfolk_manager.gd`, `scripts/npc_controller.gd`, `assets/townsfolk_v5/` | Ops' 8 v5 townsfolk: routes (`routes_v5.json`), pair meetings and lines (`personalities.json`). The v4 set is in `../godot-pier-retired/` |
| `scripts/bureau_of_sand.gd`, `assets/bureau/` | the Bureau of Sand: castle, 5 crab clerks, lunch breaks, peek (F7) |
| `tests/test_townsfolk_v5.gd`, `tests/test_bureau.gd` | v5: 900 s townsfolk sim (stuck, meetings, spacing, falls, crab gap); Bureau walls, peek and lunch |
| `scripts/gulls.gd`, `assets/sounds/gulls/` | gull flocks and cries |
| `scripts/town_props.gd`, `assets/kenney/` | Kenney CC0 props |
| `shaders/town_period.gdshader`, `shaders/kenney_muted.gdshader` | 1840s town surfaces (cobbles, sashes, timber) and the muted Kenney look |
| `assets/town/town_colliders_v5.glb` | v5 colliders (Ops; `town_colliders_v4.glb` is the previous set) |
| `SOURCES.md` | every third-party asset and its licence |
| `tools/capture.sh` | xvfb + Godot Movie Maker → screenshots + mp4 (llvmpipe capped at 4 threads so the LLM/TTS keep some CPU) |
| `tools/blender/build_revenant.py`, `build_watcher_game.py`, `build_town.py` | headless Blender builds of the three new/changed GLBs (Blender 4.5.14 at `/workspace/tools/blender/current/blender`) |
| `builds/linux/` | Linux x86_64 export (`watcher-pier.x86_64` + `.pck` + `npc_config.cfg`). (`builds/linux-voice/` is Cornelius's) |
| `builds/web/` | Web (HTML5) export |
| `docs/screenshots/`, `docs/watcher-pier-gameplay.mp4` | captured gameplay (round 3) |
| `docs/v5/screenshots/`, `docs/v5/grey-harbour-v5-tour.mp4` | the v5 tour (pier wall, townsfolk talking, the Bureau and its lunch break, the revenant's hood) |

## Distribution zips (`../godot-pier-dist/`, private; rebuilt 2 Oct 2026 about 1:00 PM PT, v5 integration)
Every zip over 49 MB is split into 45 MB parts. Rejoin with `cat name.zip.part1 name.zip.part2 … > name.zip` (Windows: `copy /b name.zip.part1 + name.zip.part2 … name.zip`). The round-3 set is kept in `../godot-pier-retired/dist-round3/`.
| File | Size | What |
|---|---|---|
| `godot-pier-project.zip.part1..5` | 214 MB | project source, NOTES, SOURCES, screenshots (round 3 in `docs/screenshots/`, plus `docs/v5/`, `docs/v4/`, `docs/round2/`), references and dialogue transcripts (no `.godot/`, no builds, no mp4s, no Blender work GLBs). Cornelius's music is 83 MB of it |
| `godot-pier-gameplay-video.zip.part1..2` | 86 MB | `v5/grey-harbour-v5-tour.mp4` (v5 tour, 53 s) + `watcher-pier-gameplay.mp4` (round 3, 71 s) |
| `godot-pier-build-web.zip.part1..3` | 124 MB | Web export (156 MB unpacked: 39.5 MB wasm + 116.4 MB pck) |
| `godot-pier-build-linux.zip.part1..4` | 142 MB | Linux x86_64 export + `npc_config.cfg` (part 4 is tiny) |
| `SHA256SUMS.txt`, `README.txt` | | checksums and rejoin instructions |

## How to run
- **Editor:** `/workspace/tools/godot/godot -e --path /workspace/watcher-grey-harbour/godot-pier`, then press F5.
- **Play from source:** `/workspace/tools/godot/godot --path /workspace/watcher-grey-harbour/godot-pier`
- **Linux build:** `builds/linux/watcher-pier.x86_64`. Edit `builds/linux/npc_config.cfg` next to it to change the LLM without re-exporting.
- **Web build:** serve the folder (`cd builds/web && python3 -m http.server 8060`) and open `http://localhost:8060/`. See "Web build" below.
- **The LLM must be running** for real replies (otherwise you get the canned lines):
  `cd /workspace/tools/ollama && OLLAMA_MODELS=$PWD/models ./bin/ollama serve` (it is already running on this box at `127.0.0.1:11434`).
  Model: `./bin/ollama pull qwen2.5:1.5b` (already pulled, about 1 GB).
- **Tests:** `godot --headless --path . -s res://tests/test_llm.gd` (prints replies, latency and `RESULT: PASS`),
  `… -s res://tests/test_lore_dialogue.gd -- --out=/tmp/t.md [--model=llama3.2:3b]` and `… -s res://tests/test_town_walk.gd`.
  Use `godot --headless --path . --quit-after 200` to check the scene loads without script errors.
- **Capture again:** `tools/capture.sh` (needs `xvfb-run` and `ffmpeg`). For a single look-dev frame:
  `godot --path . -- --still_z=-30 --shots=/tmp/x [--talk] [--closeup] [--revclose] [--cam=x,y,z --at=x,y,z]`.

## Controls
| Input | Action |
|---|---|
| W/S or Up/Down (left stick) | glide forward/back (camera-relative). You start in the town plaza; the Watcher is at the far end of the pier |
| A/D (left stick) | strafe |
| Left/Right arrows, Q/R, right stick, or mouse drag | orbit the camera |
| Mouse wheel | zoom |
| **F6** or **T** | debug: next time of day (morning → noon → twilight → dark) |
| **F7** | debug: force the Bureau of Sand peek on or off (without F7 the roof and front wall lift by themselves when you are within 2.4 m; once you press F7 it stays forced, and each F7 flips it) |
| **E** (gamepad A) | speak with the Watcher (when "[E] speak with the Watcher" shows) |
| Enter | send your line |
| Esc | step back (close the dialogue) |

## The LLM
- **Server:** Ollama 0.35.0, already installed at `/workspace/tools/ollama` (the same one used for OpenShorts). Its OpenAI-compatible endpoint is
  `http://127.0.0.1:11434/v1/chat/completions`. llama.cpp's `llama-server` is bundled inside Ollama too; it was not installed separately.
- **Model:** **`qwen2.5:1.5b`** (Qwen2.5-1.5B-Instruct, Q4_K_M, about 1 GB, **Apache-2.0**: commercial use is OK).
  `qwen2.5:7b` was already on the box, but loading it on top of everything else running here got it OOM-killed.
- **Latency on this 8-core CPU box (no GPU):** 1.5–5 s per reply on a quiet CPU; 4–18 s while the game renders on software OpenGL (llvmpipe) or the TTS runs.
  On a machine with a real GPU the renderer leaves the CPU to the LLM.
- **Important fix (kept):** Godot's `HTTPRequest` with `use_threads = true` slowed CPU inference **about 10×**: its polling thread steals a core from llama.cpp's
  spinning worker threads. The client polls on the main thread (`use_threads = false`).
- **Memory:** this box has 16 GB and no swap, shared with the TTS server (~2.5 GB) and other jobs. Run one heavy job (Blender, Godot export/capture) at a time.

### Model choice (1 Oct 2026)
Licence rule: **no `qwen2.5:3b`** (non-commercial Qwen Research licence; it was pulled briefly for a first look and then **deleted** from the box's Ollama).
Bigger options allowed: `llama3.2:3b` (Llama 3.2 Community Licence) or `phi-3.5-mini` (MIT). Tested with the same 12 questions (`tests/test_lore_dialogue.gd`):
| Model | Avg latency (12 Qs) | Notes | Verdict |
|---|---|---|---|
| **qwen2.5:1.5b** (default) | **8.4 s** while another teammate's video capture + TTS were loading the CPU; **1.5–4.7 s** on a quiet CPU (`test_llm.gd`) | 12/12 real replies, 12/12 address the ghost, canon names right. Sometimes slight nonsense ("I am not dead, little ghost, nor can I remember") | **Used**: the quickest, so the TTS gets the CPU |
| llama3.2:3b | 13.2 s (same load), 2 of 12 timed out (30 s) to the canned fallback | 4.4 GB loaded (16k context). Not better: "My name is Grey Harbour", Salvoltar turned into "she" | Not used. Since removed from the box (not by this pass) |
| qwen3:4b-instruct-2507 | 8.0 s on a quiet CPU | Best lines of the lot (earlier run, `docs/dialogue/qwen3-4b-instruct.md`), but it isn't on the approved list and it's ~3× slower than 1.5b | Not used; removed from Ollama in round 2 (transcript kept) |

Transcripts: `docs/dialogue/qwen2.5-1.5b-final.md` (final prompt), `llama3.2-3b.md`, plus earlier iterations (`run1-*`, `run2-*`, `qwen3-4b-instruct.md`).
The `run1-qwen2.5:3b.md` transcript is the one look at the disallowed model, kept only as a record.

### Prompt, lore and reply rules
- **System prompt** (`npc_config.cfg` → `[npc] system_prompt`): the Watcher in first person, at the end of a foggy pier by the last lantern, talking to a
  **revenant** ("call them revenant, ghost or little ghost"); 1–4 short lines under 45 words; poetic, melancholy, wise and a little dry; tide, fog, salt, gulls,
  lanterns and ledgers; never says he's an AI, never names his employer or what he watches for, never invents names.
- **Few-shot:** `[npc] examples` holds two short visitor/Watcher exchanges that set the voice; a 1.5B model copies tone from examples far better than from rules.
- **Lore retrieval** (`scripts/lore_retriever.gd`): each snippet in `lore/lore_snippets.json` has tags; the player's line is lower-cased, split into words with a light
  stem (`-s/-es/-ed/-ing`), multi-word tags match as phrases. The best `[lore] snippets` (= 2) go into the prompt as "HARBOUR LORE (true facts you know…)".
  If nothing matches, one rotating core image (tide receipts, fog forgives nothing, …) goes in instead. It runs in microseconds, desktop and web.
  Canon covered: Grey Harbour, the **Grey Harbour Arcade**, **Groten**, **Salvoltar**, **Selkie** (green Atlantean woman), **Sirena** (green mermaid), **PSY-CORP**,
  the **Bureau of Sand**, the **Pier Thing** (it is *not* in `../lore-of-grey-harbour/`: a search finds no mention, so it goes in as a "game scene" snippet describing the creature in this scene; he treats it as a fog thing he won't explain), Balthazar, the galleon, the lighthouse, the telephone booth,
  RETURN WHEN READY, the gulls, the tide/receipts and fog lines, and the revenant/player framing. Snippets carry episode refs where the lore has them; "Game scene:" entries (Pier Thing, lantern, revenant) are this prototype's own facts.
- **Prompt layout for speed:** system prompt + few-shot examples never change, so Ollama/llama.cpp reuses its prompt cache for them; the retrieved lore rides on the
  newest user turn ("HARBOUR LORE … The revenant says: …"), and the history keeps only the plain questions.
- **Reply cleaner** (`clean_reply`): strips think blocks, labels, quotes and list marks, one sentence per line, at most `[llm] max_lines` (4), drops a cut-off fragment.
- **Ghost address** (`[llm] ensure_address=true`): if a reply never says revenant / ghost / pale one / spirit / shade, the client tucks ", revenant" (rotating with
  "little ghost", "pale one", "ghost") into its first line. With the few-shot prompt the 1.5B model does it itself in most replies.
- **Fallback:** if the request fails (connection refused, timeout, HTTP error, empty reply), he says a canned line in the same voice, and the log says "canned fallback".

### Hook for voice / TTS: `reply_ready(text)`
- **`scenes/main.tscn` root (`scripts/main.gd`) has `signal reply_ready(text: String)`.** It fires **once per Watcher reply**, with the final cleaned display text
  (1–4 lines joined by `"\n"`, the ghost address already applied), for real LLM replies and canned fallbacks alike, **right after** the dialogue box starts typing it.
  The greeting is not sent through it.
- Connect with `get_tree().current_scene.reply_ready.connect(func(text): …)`. `res://voice/watcher_voice.gd` (Cornelius) already finds and uses it
  (log: `[voice] connected to Main.reply_ready (Watcher Bot hook)`); it holds the typed text back while the TTS renders.
- The lower-level `LLM.reply_ready(text, from_llm)` on `scripts/llm_client.gd` still exists (same text, plus whether it came from the model).
- The NPC/dialogue scripts were otherwise left in their old shape so the voice work doesn't conflict.

### Swapping in Grok (or any OpenAI-compatible API)
Edit `npc_config.cfg`. For an exported build, edit the copy next to the executable, or put one in `user://`.
```
[llm]
base_url="https://api.x.ai/v1"
model="grok-4.7"          ; or grok-4.6 etc. (both are real xAI model ids, see below)
api_key="xai-..."         ; your key; sent as "Authorization: Bearer ..."
```
**This is paid per token** (on 30 Sep 2026, grok-4.7 was listed at $2 per 1M input tokens and $6 per 1M output tokens). It is **not** covered by a SuperGrok subscription.
Don't ship a key inside a public build: anyone can read it from the `.pck` or the web files. For a public game, put a tiny proxy server in front of the API.
You can also override the config with environment variables: `WATCHER_LLM_BASE_URL`, `WATCHER_LLM_MODEL`, `WATCHER_LLM_API_KEY`.

### Web build and the LLM
The web build calls the LLM **from the player's browser**:
- The endpoint has to be reachable from that browser. `127.0.0.1:11434` only works if Ollama runs on the same computer as the browser.
- The endpoint has to allow CORS from the page's origin. Ollama allows `http://localhost:*` and `http://127.0.0.1:*` by default.
  For other origins, start it with e.g. `OLLAMA_ORIGINS=https://your.site`.
- An https page can't call a plain-http endpoint (mixed content).

If it can't reach the LLM, the web build still plays and uses the canned lines. The export is the single-threaded variant, so it needs no special COOP/COEP headers.

## What was verified (30 Sep 2026)
| Item | Real? | Licence | Verdict |
|---|---|---|---|
| [godotengine/godot](https://github.com/godotengine/godot) | yes. **Latest stable is 4.7.2** (released 18 Aug 2026) | MIT | **Used.** `Godot_v4.7.2-stable_linux.x86_64.zip` is installed in `/workspace/tools/godot/` (SHA-512 checked against the release's `SHA512-SUMS.txt`). Only the Linux and Web templates were pulled out of the 1.28 GB `.tpz` with HTTP range reads (`/workspace/tools/godot/fetch_templates.py`) into `~/.local/share/godot/export_templates/4.7.2.stable/` |
| [KenneyNL/Starter-Kit-3D-Platformer](https://github.com/KenneyNL/Starter-Kit-3D-Platformer) | yes (Godot 4.6 template, about 1.2k★) | **code MIT, assets CC0** (the README says so; the repo licence is MIT, not CC0 throughout) | **Used in part:** the player and camera scripts (adapted) and the footstep sound. The cartoon character, coins, jumping and platforms don't fit the mood, so they were left out |
| [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai) | yes (about 2.7k★, active). An MCP server plus editor plugin, 46 tools, needs Godot 4.7+ and `uv` | MIT | Real and free. It's for AI-assisted *editing* of a live editor, not an in-game NPC runtime. Not needed for this headless build. A good later add-on if CEC wants Grok/Claude to edit the scene |
| [MRCalderon3D/everything-game-dev-code](https://github.com/MRCalderon3D/everything-game-dev-code) | yes (about 90★). Agent/command/skill scaffold for AI coding harnesses, multi-engine | MIT | Real. It's prompt and workflow scaffolding, with no game code to reuse. Not used |
| [OpenDCAI/GameFactory-3A](https://github.com/OpenDCAI/GameFactory-3A) | yes (about 820★). Agent skill framework for game assets and code | Apache-2.0 | Real. Its pipelines lean on external generators (e.g. Meshy), and some of those are paid. Not used |
| cubzh **ai-npcs** space ([huggingface.co/spaces/cubzh/ai-npcs](https://huggingface.co/spaces/cubzh/ai-npcs)) | it existed: the 2024 "NPC Playground" (Cubzh + Gigax, Lua). **The Space now shows "No application file / Incorrect SDK configuration", so the demo no longer runs** | MIT (Space README) | Effectively **dead** as a demo. It's a different engine (Cubzh/Lua) anyway. Not used |
| OpenNPC | ambiguous name. The closest match is [LISK819129/OpenNPC](https://github.com/LISK819129/OpenNPC) (about 19★, a personality-based NPC framework, "extendable for Godot/Unity"). Others with the same name are a Minecraft datapack and small experiments | MIT (LICENSE file; GitHub shows NOASSERTION) | Real but tiny. Not Godot-native. Not used |
| local-agents (Godot 4) | yes: [adammikulis/local-agents](https://github.com/adammikulis/local-agents) (about 76★). It began as an in-engine LLM add-on (MindGame, 2024). The current main branch has pivoted to an ecology/voxel simulation that **requires a GPU and a native extension** | MIT | Real, but not a fit: GPU-required, and the LLM part is old. Not used |
| AgentArena | yes: [JustInternetAI/AgentArena](https://github.com/JustInternetAI/AgentArena) (about 5★). Godot 4 C++ module plus a Python harness for LLM agents (llama.cpp/vLLM) | Apache-2.0 | Real, early-stage, and research-oriented (it needs a custom engine build). Overkill. Not used |
| AI-Npc-Town | yes: [lhh737/AI-Npc-Town](https://github.com/lhh737/AI-Npc-Town) (2★, Chinese). Godot 2D, FastAPI, Docker, LLM agents with memory and affinity | MIT | Real but tiny, and a heavy stack (Docker + FastAPI). Not used |
| GladeCore | yes: [Glade-tool/gladecore_godot](https://github.com/Glade-tool/gladecore_godot) and gladecore.com. On-device NPC LLM plugin for Godot 4.4+ | **no licence file**. The plugin is "free", but RAG, actions, grammar and memory are **Pro (subscription)** | **Windows and macOS only, no Linux.** Partly paywalled. Not used |
| xAI `grok-4.7`, `grok-4.6` | **both real.** Listed on [docs.x.ai/docs/models](https://docs.x.ai/docs/models) on 30 Sep 2026, with 500k context and $2/$6 per 1M input/output tokens (doubled at ≥200k prompt tokens). xAI calls grok-4.7 "the most capable model we've built" | paid API | Valid `model` values if CEC ever switches to Grok. Not called here |

## Licences and credits
- **Godot Engine 4.7.2**: MIT, © Juan Linietsky, Ariel Manzur and contributors. https://godotengine.org/license
- **Kenney, Starter Kit 3D Platformer** (https://github.com/KenneyNL/Starter-Kit-3D-Platformer, commit 3fa8a04): code is **MIT © 2026 Kenney** (licence copied to `assets/LICENSE-kenney-starter-kit.md`). Its assets are **CC0**.
  Used: `player.gd` and `view.gd` (adapted) and `walking.ogg`. Kenney's character model was not used.
- **Polyfork** assets inside `harbour-set.glb` (11 free assets, reshaped; ids and URLs in `../polyfork-harbour/SOURCES.md`): commercial use is OK, and they can ship inside CEC's game.
  **Do not redistribute the GLB, the blend or this project zip publicly as standalone asset files.** If you share the game publicly, share the exported build, not the project.
- **Motion:** CMU Graphics Lab Motion Capture Database, subject 91, trial 14 ("DepressedWalk"), used for the Watcher's walk **and the revenant's walk** (`Revenant_Walk`, the same retargeted clip from `../rig-walk/`). Both idles (`Watcher_Idle`, `Revenant_Float`) are hand-keyed in Blender, not mocap. Credit line: *"The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217."*
- **The Watcher** (MPFB / MakeHuman-based rig, CEC's design), **the Pier Thing**, the telephone booth, the galleon and the lighthouse are CEC's own Blender work in `../`.
  MakeHuman/MPFB assets are CC0. The **revenant** is a new MPFB 2 human (CC0 base mesh, `game_engine` rig, low-poly eyes) with a procedural shroud, built by `tools/blender/build_revenant.py`.
- **Grey Harbour v3 town** (`assets/town/town.glb`): built from `../world-expansion/` (67 free Polyfork assets, reshaped, plus hand-built ground and cliff; list in `../world-expansion/SOURCES.md`).
  Same rule as the pier set: it can ship **inside** the game, but **don't redistribute the GLB or the project as standalone asset files**.
- **llama3.2:3b** (tested only): Llama 3.2 Community Licence (Meta). **qwen2.5:3b**: Qwen Research licence (non-commercial) — not used, deleted.
- **Qwen2.5-1.5B-Instruct**: Apache-2.0, © Alibaba Cloud (Qwen team). **Ollama**: MIT. **llama.cpp** (inside Ollama): MIT.

## How it's built (short)
- **Set:** the GLB is imported as is. Godot doesn't apply glTF `COLOR_0` by default, so `main.gd` turns on `vertex_color_use_as_albedo` per surface; that's where the restyled Polyfork colours live.
  The set's one lit lantern post is moved to the far end, beside the Watcher (`LANTERN_SHIFT`, a multiple of the 3 m post spacing). The game GLB has no emissive glass, so a glowing amber pane is added inside it, with the **one warm OmniLight**.
  Box colliders cover the deck, the rails, the two ends and 16 props. The water is a separate plane at the GLB's y = −1.7 waterline.
- **Mood:** grey-blue background, exponential depth fog (0.042) plus height fog, cold ambient light, a cold low "moon" with shadows, a small cold eye light on the Watcher's face, Filmic tonemapping, glow, and the ink post pass.
- **The Watcher:** the decimated game GLB (`watcher-game.glb`, 54k tris), with materials adjusted at runtime. The skin is opaque (it was BLEND). The eyes are pure white with a faint self-glow (no pupils, no iris). The brows and lashes use alpha-scissor.
  The coat and beanie are lifted a little toward cold charcoal, so they don't go pitch black.
  **Idle:** `Watcher_Idle` plays as a loop (advanced manually so the head-look can be layered on top); his head and neck turn toward you within 12 m.
  If the clip is missing (old GLB), the old fallback runs: a frozen walk frame with rest legs and spine breathing.
- **The revenant:** see the "Changes" table. The shroud's vertex colour R marks hems, sleeve ends and the hood rim; the shader frays those into holes and wisps.
  Draw order: ghost depth pass (priority 0) → ghost colour (1, eyes 2) → mist particles (3), all after the opaque world.
- **The town:** `build_town.py` sorts the 411 meshes into Ground / Walls / Solid (collide) and Dressing (nets, grass, moss, wires, sign boards, boats: no collision),
  joins each class per 24 m cell (41 chunks instead of 411 draw calls), names colliding chunks `-col` (Godot's importer then makes trimesh StaticBodies, 31 of them),
  and un-mirrors 5 sign texts that read backwards from the front in the source (BOATHOUSE, SHIP CHANDLER, GREY HARBOUR TIMES, WAREHOUSE No. 3, the back of TAVERN).
  `main.gd::_setup_town()` turns on vertex colours, sets visibility ranges (Dressing ends at 55 m, Solid at 75 m, faded), adds two small blockers in the pier/sea-wall gap,
  and lights 5 of the 12 lamps (the two pier-head lanterns and three quay street lamps) with a warm OmniLight (no shadows) and a glowing pane, flickering slightly.
  If you fall off the quay or the water steps you drift back to the last solid ground. The cliff stairs are walk-tested (`tests/test_stairs.gd`).
- **Dialogue:** E inside the Area3D opens the box. The camera goes to an over-the-shoulder shot of him, and he gets the last 3 exchanges as context (`history_turns`).

## Tests run
- **v5 integration, 2 Oct 2026** (all in the real `scenes/main.tscn` with every godot-pier collider, prop and system; times PT): `test_town_walk` PASS (12:45), `test_stairs` PASS (12:45), `test_boardwalk` PASS (12:45), `test_pier_shed` PASS (12:46), `test_day_night` PASS (12:46), `test_music_zones` PASS (12:46), `test_market_pier` PASS (12:52, after the branch was shortened to x 13.7; it now also checks the **PIER_SLOT** empties: PIER_SLOT_E1 x 14.11..16.89 is clear by 0.41 m), new **`test_bureau`** PASS (12:50, `--fixed-fps 60 -- --lunch_in=2`: 5 crabs, the player stops 0.58 m from the castle centre, the peek opens close and closes after, one lunch break, the crabs go back to their work clips, closest lunch gap 0.138 m), new **`test_townsfolk_v5`** PASS (12:48, `--fixed-fps 60`, 600 s of game time: 0 stuck for all 8, 0 falls, the Sailor's 2 step-ups; meetings east_quay ×4, tavern_quay ×3, bench ×5, net_sheds ×9; closest non-partners 1.47 m; Bureau 4 lunch breaks, closest crabs 0.138 m; a 900 s run on 1 Oct also passed), `test_llm` PASS (12:48; replies in 9.1 s and 2.5 s). `test_lore_dialogue` not re-run (no dialogue changes).
- **Real game:** the v5 tour (`--v5tour`) ran three times under xvfb, twice in real time as dry runs (12:21 and 12:27 PT) and once under Movie Maker (12:30–12:42 PT → `docs/v5/grey-harbour-v5-tour.mp4`, 53 s, 1280×720, H.264/AAC, 11 shots in `docs/v5/screenshots/`). All three pair meetings it waits for happened on time, and the lunch break and the peek ran.
- **Exports** (12:53–12:54 PT): Linux and Web, `.pck` 116.4 MB (was 101.3 MB). The Linux build was smoke-tested headless (`--fixed-fps 60 --quit-after 2400 -- --lunch_in=5`): it loads its `npc_config.cfg`, 161 v5 collider bodies, the Market pier at the new length, the Bureau with 5 crabs and a lunch break, no script errors. The web build was not browser-tested (see Known flaws).
- **Round 3** (about 12:13–12:52 PM PT): `test_stairs` PASS (30 s), `test_boardwalk` PASS, `test_town_walk` PASS, `test_pier_shed` PASS, `test_music_zones -- --audio_headless=true` PASS (22/22), new **`test_market_pier`** PASS (off the pier, down the aisle to the fog booth, stopped by both counter rows, back, east rail holds at z 0.5 / 12 / −20), new **`test_day_night`** PASS (starts twilight; F6 → dark → morning → noon → twilight, each reaches `HarbourAudio.get_time_of_day()`; noon brighter than dark), new **`test_townsfolk`** PASS (15 min game time, the children never closer than 2.45 m; 7 distinct paces). `test_lore_dialogue` and `test_llm` FAIL on LLM latency only (see Known flaws 4). Capture (`tools/capture.sh`): 25 shots, 71 s video, both replies from the LLM (211 s and 92 s wall time; Movie Maker time makes the video short). Linux and Web exports OK; the exported Linux build runs headless and builds the Market pier, telephone line and day/night.
Box times are EDT; converted to PT here.

**1 Oct 2026, round 2 + v4 (about 9:40–11:25 AM PT)**
- Walk tests, all **PASS** on the v4 town (about 10:10–10:40 AM PT): `test_stairs.gd` (foot → landing 1 → 2 → top, along the top and back down, 2–4 s per flight), `test_boardwalk.gd` (shingle → onto the boards in 0.7 s → along → back down), `test_town_walk.gd` (138 town StaticBodies, plaza → pier, stopped by the chandlery), `test_pier_shed.gd`, `test_music_zones.gd` (22 stops; the beach booth sits inside `net_sheds`).
- Round-2 capture (about 9:42–9:56 AM PT, before v4) is kept in `docs/round2/`.
- **v4 capture** (`tools/capture.sh`, about 10:37–10:59 AM PT): 57 s, 1280×720, 39.3 MB. Shots `00`–`06` incl. `02c_pier_shed` and the new `02d_pier_shed_wide`. Both replies came from the LLM, but slowly under the box's load (216 s and 19 s): *"I am the Watcher, little ghost, by Grey Harbour's end. / I stand here, time in my hands, and so does the fog. / The gulls fly, the lanterns still shine, but they never speak."* and *"A tall thing, little ghost, that's the Pier Thing, guarding the fog. / It speaks not, but gazing, it asks for your watch."* The TTS timed out (20 s) on both, so the video is text-only.
- **Exports** (about 11:20 AM PT): Linux and Web, `.pck` 101.5 MB (Cornelius's music is ~68 MB of it). Linux build headless smoke test: loads its `npc_config.cfg`, 144 v4 colliders, shed rope cut, 8 townsfolk, no script errors.
- `test_llm.gd` (about 11:23 AM PT): **FAIL**, two 30 s timeouts → canned fallback; fallback, cleaner, address and lore checks pass. A direct 35-token request to Ollama took 4.9 s, so the shared server is just slow right now (other agents' jobs). Lore test earlier this round: 10/12 from the model, avg 19.8 s → `docs/dialogue/lore-dialogue-r2.md`.

**1 Oct 2026 (upgrade pass, about 6:30–7:25 AM PT)**
- `--headless --import` and `--headless --quit-after 300`: no script errors. Log shows `town: 5 lamps lit` and `[voice] connected to Main.reply_ready`.
- `tests/test_llm.gd`: **PASS** (real replies in 1.5 s and 4.7 s on a quiet CPU, fallback, cleaner, ghost-address and lore-retrieval checks).
- `tests/test_lore_dialogue.gd` (12 questions): qwen2.5:1.5b **PASS**, 12/12 from the model, 12/12 address the ghost, avg 8.4 s under load → `docs/dialogue/qwen2.5-1.5b-final.md`.
  llama3.2:3b: 10/12 (2 timeouts), avg 13.2 s → `docs/dialogue/llama3.2-3b.md`.
- `tests/test_town_walk.gd`: **PASS**. 31 town StaticBodies; stands on the plaza, walks from the plaza onto the pier (z 24 → 8), stopped at z 33.1 by the chandlery front.
- **Scripted capture** (`tools/capture.sh`, Movie Maker, about 7:10–7:20 AM PT): starts in the plaza (revenant close-up with the town behind), walks out past the lit pier-head lanterns,
  down the pier, opens the dialogue and asks two questions; both replies came from the LLM (15–18 s each while llvmpipe rendered):
  *"The Watcher, little ghost, stands still."* / *"It is the Pier Thing, little ghost, who holds his breath in the fog."*
  The voice autoload was live but the TTS server timed out (20 s) on both lines while the capture had the CPU, so **this video is text-only**; see Cornelius's `docs/watcher-voice-demo.mp4` for the voice.
- **Exported Linux build**, headless autopilot: loads `builds/linux/npc_config.cfg`, walks town → pier, two real replies in 4.2 s and 4.3 s:
  *"I mark time, little ghost, where the fog whispers tales of lost ships."* / *"It is the Pier Thing, my guide, revenant."*
- Web build: exported (74 MB) but **not re-tested in a browser** this pass (software WebGL on this box ran at ~1 fps last time).
- Screenshots (`docs/screenshots/`): `00_revenant_town.png` (the revenant in the plaza, chandlery behind), `00b_leaving_town.png` (lit pier-head lanterns, sea wall),
  `01_pier_props.png`, `02_approach_fog.png`, `03_talk_prompt.png`, `04_considers.png`, `05_reply.png`, `06_reply2.png`.
- Video: `docs/watcher-pier-gameplay.mp4`, H.264 + AAC, 1280×720, 24 fps, 44 s (music and sea ambience from `audio/`).

**30 Sep 2026 (first build)**: import clean, `test_llm.gd` PASS, a full scripted run from source and from the Linux export, the web build booted in headless Chrome
(a browser-origin `fetch` to Ollama passed CORS). Older screenshots/video were replaced by the ones above.

## Known flaws
Updated after the v5 integration (2 Oct 2026). Fixed and removed from this list: the mannequin revenant (now a hooded robe), the modern Tavern awning, the missing telephone line, the small gulls and duplicate gull cries, and the shared townsfolk timing.

1. **The revenant's cowl has no cloth simulation.** v5 made it looser (it reads as a draped cowl from the side now, and the chin line is gone), but it still follows the head bone rigidly. A faint curve under the sockets remains, and when the head turns the face opening looks off-centre. The sleeves are straight cones. The mist trail is CPU particles.
2. **The Watcher's idle is hand-keyed**, not mocap: fine from the player camera, a bit mechanical up close.
3. **The ink pass is screen-space luminance Sobel.** Dark-on-dark objects lose their outline; at noon the Market canopies' cream stripes wash out almost to white in the thin fog.
4. **The LLM is small (1.5B)** and CPU-bound. Under the other jobs on this box, replies took 20–210 s this round. `test_llm.gd` (30 s timeout) and `test_lore_dialogue.gd` (hard checks) **failed on latency only** (one fallback at 30 s, 8/12 replies addressed the ghost). Prototype only.
5. **Kenney props are slightly cartoony** even muted (rounded stalls and carts).
6. **Townsfolk (v5)** have no colliders (you pass through them) and don't react to you. Cloth still clips in a few walk frames (the girl's apron at the back). Mr Thorne waits out a partner timeout every other cycle (trip lengths differ). The crabs' lunch yield is ours, not Ops' (their clips cross).
7. **The Market pier has no merchants yet** (the booths are unattended). Its music zone is now on in `npc_config.cfg` (Cornelius), but with the round-3 bounds: the deck ends 0.5 m sooner since v5, so the zone runs 0.5 m past the far rail until he updates it (see "Zone bounds for Cornelius after v5"). The new Bureau sandcastle has no music zone yet.
12. **v5 media:** the Bureau shots are at noon (the pale castle disappears into the twilight fog), and the shingle around it still reads dark. The round-3 Market pier shots in `docs/screenshots/` show the old, 0.5 m longer branch.
8. **Day/night is a colour/light grade, not a sky.** The background is a flat colour (no sun disc or stars), and the lamps' glowing panes stay lit by day (only their lights dim).
9. **Web build not browser-tested** (software WebGL here runs about 1 fps). The `.pck` is 101 MB, mostly Cornelius's album.
10. Fog is depth + height fog only (no volumetrics in the Compatibility renderer). The Pier Thing's clip ping-pongs. The low moon casts long post shadows across the pier deck.
11. Lamps: 8 of 12 town lamps lit + 4 Market lanterns + the shed lantern. The Compatibility renderer caps lights per mesh at 8.

## Next steps (ideas)
- Town: decimate the Props/Signs chunks (~115k tris) or bake the sign letters to a texture, merge the flagstones so the ink pass stops dashing them, and walk-test the cliff stairs. Place NPCs in the 8 open spots listed in `../world-expansion/NOTES.md` (plaza centre, Stair Alley, Net Alley, water steps, beach waterline, boathouse, cliff-top lookout, stair landings).
- A gliding ghost walk (a slower CMU walk, or a procedural drift) to replace the borrowed depressed walk; a ghost face sculpt instead of the MPFB face.
- A depth+normal outline pass instead of luminance Sobel.
- Streaming replies (`"stream": true`) so the voice can start on the first sentence.
- A tiny proxy (e.g. a Cloudflare Worker) if the web build should call Grok without exposing a key.
