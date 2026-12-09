# Interiors - notes (2026-10-02)

Coordinates are Godot world (x, y up, z). Each GLB is world-aligned: with an identity transform it sits inside its exterior shell, and the game adds its POCKET offset.
The full data for each room is in `glb/<ROOM>.json`.

## INT_TAVERN v2 - v6 graphic-novel ink look
- v1 was a warm, flat, low-poly cartoon. v1 files are in `work/tavern_v1/`; v1 previews are `glb/compare/INT_TAVERN_preview*_before.png`.
- The compare sheet is `glb/compare/INT_TAVERN_before_after.jpg` (v1 on the left, v2 on the right).
- Palette: muted mauve-brown timber (oak 0.20/0.155/0.165, beams 0.085/0.068/0.076), grey plaster, dull brick and brass.
- Bake: lantern, hearth and window colours were muted; neutral-cool ambient; tone 1-exp(-alb*L*3.6); saturation x0.8. The atlas is muted (colour x0.55) and its text is unchanged, including the MEAT Clown Convention banner.
- Outlines: the v6 exterior GLBs have no outline geometry. The v6 ink is post-process only (`godot-pier/shaders/ink_v6.gdshader` + `ink_post`), so the interior relies on the same shader.
- Previews use `scripts/ink_v6_comp.py`, the v6 compositor rebuilt node for node from `harbour-world-v6.blend` (the dump is `scripts/v6_compositor.json`), with GH_FogK 0.015 indoors. They are rendered by `scripts/render_interior_v6.py`.
- Geometry is unchanged: 12,758 tris, 21 draw calls, 21 colliders, 26 empties. Godot walker 13/13.
- Aside: in `harbour-world-v6.blend` the sky-fog branch (`Math.010`) is not linked. Its `L.new` line in `look_v6.py` is inside a comment, so GH_SkyFog has no effect.

## INT_TIMES v1 - Grey Harbour Times office (v6 look from the start)
- Files:
  - `glb/INT_TIMES.glb`, `INT_TIMES.json`, `INT_TIMES_atlas.png`
  - `INT_TIMES_preview{,_b,_c,_d,_e}.png`
  - `INT_TIMES_walker_report.json`
  - `blend/INT_TIMES.blend`
  - scripts `build_int_times.py`, `int_times_atlas.py`, `door_check_times.py`, `write_int_times_json.py`
- **Door: measured, not taken from the brief.** The visible door in the exported `V4F_GreyHarbourTimes_Front` is at x 14.66..15.70, centre **15.18**, h 2.15, face z 26.42..26.47.
  - The brief value of 15.4 (14.85..15.95) comes from the hidden, unexported `PF_TimesDoor` prop. That is an offset of -0.22 m.
  - All INT_TIMES door empties use 15.18. The ray check confirms that the interior opening (14.66..15.69), the glazing bars and the press window (10.92..12.99) line up with the exterior.
- Totals: 11,548 tris (budget 40k), 17 draw calls, 29 colliders, 29 empties. Godot walker 20/20 (13 reach and 7 blocked legs).
- Layout changes from the DESIGN.md sketch:
  - The press is 1.4 m deep (not 1.6), so the aisles in front of it and behind it stay at least 0.6 m wide.
  - The stair runs along the west half of the partition and is 0.7 m wide.
  - The roll-top desk is on the east wall.
  - The drying lines hang from a batten, with no floor posts.
- Not done: glass in the partition, the pigeon, a walkable loft. Both desk-lamp glows share one node. The press hall is dark.

## Townsfolk v6.2 clipping (world-expansion-v6)
See `../world-expansion-v6/NOTES.md`, section "Townsfolk v6.2".

## Brightness pass (2 Oct 2026): INT_TAVERN v3, INT_TIMES v2
- Both rooms re-baked brighter (densify 0.45 m, amb_gain 4.2 / 4.0, light_gain 15, falloff r 0.85, luminance-only tone, saturation 0.6; raised albedos). Times desk lamps split into `INT_TIMES_TypistLamp_Glow` / `INT_TIMES_EditorLamp_Glow`.
- Tavern 26,994 tris / 21 draw calls, walker 13/13. Times 25,054 tris / 18 draw calls, walker 20/20.
- Preview median luminance went from about 0.04-0.11 to about 0.16-0.31 (v6 street = 0.255). Sheets: `glb/compare/INT_TAVERN_before_after_v3.jpg`, `INT_TIMES_before_after_v2.jpg`; stats `glb/compare/brightness_stats.json`.
- Multiplier equivalent (`scripts/vc_gain_compare.py` -> `glb/compare/vc_gain_compare.json`, linear median VC): Tavern x4.49, Times x6.28 (means x2.4 / x2.0: highlights compressed, lamps do not clip). **Use bake_gain 1.0** (0.8-0.9 if too bright, never above 1.0).
- Backups: `work/tavern_v2/`, `work/times_v1/`. Checked in Blender previews only, not in the running game.

## INT_ARCADE v1 - the Grey Harbour Arcade (fallback site: the quay building)
- Files: `glb/INT_ARCADE.glb` + `.json`, `glb/INT_ARCADE_Salvoltar_Cabinet.glb`, `glb/Salvoltar_Figure_PLACEHOLDER.glb`, `glb/INT_ARCADE_atlas.png`, previews `glb/INT_ARCADE_preview{,_b,_c,_d,_e,_f,_f_fortune,_f_sleep}.png`, `glb/INT_ARCADE_walker_report.json`, blends in `blend/`.
  Scripts: `build_int_arcade.py`, `arcade_kit.py`, `int_arcade_atlas.py`, `build_salvoltar_figure.py`, `door_check_arcade.py`, `write_int_arcade_json.py`. Step log: `PROGRESS.md`.
- **Door measured: x -15.74..-14.69, centre -15.215** (exported `V4F_Tavern_Front` plank leaf). The brief's -15.5 is the hidden, unexported `PF_TavernDoor`: offset **+0.285 m** in x. Ray check: the interior opening and all three windows line up to 1 cm.
- Room 8.7 x 7.4 m inside (x -18.2..-9.5, z 27.1..34.5), ceiling 4.0 m. Checker aisle from the door to Salvoltar's arched alcove on the back wall, velvet-rope queue (6 posts; 8 sealed off the crane corner), 2 skee-ball lanes (third cut), CLAWS R US crane, shell slot, Groten booth (hollow, cashier inside), 2 PSY-CORP pinballs + bagatelle, 3 mutoscopes, 3 magic lanterns, grip tester, prize counter, 4 string-bulb runs + GREY HARBOUR ARCADE marquee.
- Tris: room 21,674 + cabinet 1,726 + figure 3,261 = **26,661** (budget 60k). Draw calls 24 + 5 + 1. 25 colliders, 40 empties. Godot walker **26/26**.
- Cabinet: instance on `INT_ARCADE_Salvoltar_CabinetMount` (-15.215, 0, 34.0) with identity (front faces -Z). Figure on `INT_ARCADE_Salvoltar_FigureMount`. The orb is the cabinet's own `INT_ARCADE_Salvoltar_Orb_Glow`.
- Figure clips: Idle (4 s loop), Fortune (8 s, all-in-one), plus Sleep / Wake / Gaze / Speak / Dispense cut from the same poses. Godot import checked: 1 Skeleton3D (19 bones), 7 animations.
- Not done: orchestrion, carousel, popcorn cart, whale, third skee-ball lane, NPC models, the door trigger in godot-pier (measured door centre x -15.215).

## INT_ARCADE Salvoltar, 1 Groten cabinet (Ep52)
The Ep52 fortune-teller is Salvoltar. Separate GLBs from the alcove machine, so `Salvoltar_Figure_PLACEHOLDER.glb` and `INT_ARCADE_Salvoltar_Cabinet.glb` stay as they are, and the 26/26 walker is unchanged.
- Files: `glb/INT_ARCADE_Salvoltar_1Groten_Cabinet.glb`, `glb/Salvoltar_1Groten_Figure_PLACEHOLDER.glb`, `glb/Salvoltar_1Groten_plaque.png`, `glb/Salvoltar_1Groten_preview.png`, `dialogue/salvoltar_1groten_fortune.ink` (+ compiled `.ink.json`), `glb/Salvoltar_1Groten_godot_report.json`. Blends in `blend/`. Scripts: `build_salvoltar_1groten_cabinet.py`, `build_salvoltar_1groten_figure.py`. Headless check: `godot_salvoltar_1groten/`.
- Same cabinet kit, local space, origin on the floor, front = local +Z. Figure root on `INT_ARCADE_Salvoltar_1Groten_FigureMount` (0, 1.18, 0). Orb is `INT_ARCADE_Salvoltar_1Groten_Orb_Glow` at (0, 1.20, 0.24), radius 0.11, not part of the figure.
- Look: teal suit, black bowler, Salvador Dali face, long thin moustache curled up past the cheeks. Coin plate **1 GROTEN**, crest **SALVOLTAR**. The jar's back is a closed warm wall (complement to the teal) with melting clocks and eyeballs on the back and side walls. The orb is neon purple. Voice plays from `INT_ARCADE_Salvoltar_1Groten_Speaker`. The slip comes out of `INT_ARCADE_Salvoltar_1Groten_TicketSlot`. Groten goes in `INT_ARCADE_Salvoltar_1Groten_CoinSlot`. Clips `Salvoltar_Idle` (4 s), `Fortune` (8 s), `Sleep`, `Wake`, `Gaze`, `Speak`, `Dispense`.
- The alcove machine matches that look: bowler figure in `glb/Salvoltar_Figure_PLACEHOLDER.glb`, closed warm back and the same murals on `glb/INT_ARCADE_Salvoltar_Cabinet.glb`, empties `INT_ARCADE_Salvoltar_Speaker`, `_TicketSlot`, `_CoinSlot`. The room GLB was not rebuilt.
- Instance the cabinet at Godot (-14.10, 0, 33.60), yaw 180, so local +Z faces world -Z. Interaction `INT_ARCADE_IA_Salvoltar_1Groten` at (-14.10, 0, 32.55), facing +Z. Collider to add in the game, not in the room GLB: box x -14.66..-13.54, y 0..2.6, z 33.14..34.06. That sits east of the alcove collider (ends x -14.655), west of the prize counter (starts x -13.6), and in front of the east pilaster (z 34.15).
- Fortune (Ep52), spoken by Salvoltar: "Hear hush, horizon seeker. The tide has been cruel, but its mercy ripens." / "A ship you thought swallowed by time makes for your harbour now, heavy with silver and sweet reunion." / "Keep watch." Pay is 1 Groten. Play Wake, Gaze, Speak, Dispense.
- Godot 4.7 headless: FigureMount and Orb_Glow found, 1 skeleton, 19 bones, 7 clips, jaw 12 deg at Speak t=1 s, ink silver line present.
- Groten coins and printed fortunes: `glb/Groten_Coin.glb`, `glb/Salvoltar_Fortune_Slip.glb` (four slips: THE HIDDEN COVE, HEAVY WITH SILVER, THE TIDE TURNS AT MIDNIGHT, KEEP WATCH). Spots in `glb/Groten_and_fortunes.json`: beach sand, PierMain, beside TelephoneBooth, arcade floor, tavern floor. Paying a Groten at a coin slot plays Wake, Gaze, Speak through the speaker, then Dispense, and the slip prints from the ticket slot.


## MEAT Clown flyer + convention trigger (Watcher)

Flyer root GLB: `glb/MeatClown_Flyer_Beach.glb` (mesh `MeatClown_Flyer_Beach` + sand heaps; empty `FLYER_Interact`).
World placement empties (Godot coords, in the same GLB): `FLYER_Spot_A` (23.0, -1.56, 20.0), `FLYER_Spot_B` (34.0, -1.65, 19.0), `FLYER_Spot_C` (46.0, -1.56, 19.0). Instance the flyer mesh at a spot with identity, or parent under the spot empty. Inspect texture: `glb/MeatClown_Flyer_inspect.png`.

**Flags (story):**
1. Player finds / inspects the beach flyer → set `meat_clown_flyer_found`.
2. On a later tavern visit (or after dark) → set `meat_clown_event_active` and show the convention.
3. After the player has entered the tavern while the event is on → set `meat_clown_event_seen`.

**Tavern hide rule (tavern-scoped):** Watcher's default tavern hides any node whose name contains `MeatClown`, `Convention` or `Banner`. All convention-only geometry and attendee seats live under the single empty `EVENT_MeatClown` (names match that rule). Default-visible nodes must not use those substrings — the ordinary hanging sign is `INT_TAVERN_Sign_Default`. The menu chalkboard and the A-frame sandwich board stay visible by default (they are not under EVENT). While the event is active: enable `EVENT_MeatClown` (and its colliders; set process_mode back), hide `INT_TAVERN_Sign_Default`, hide/disable the five replaced regulars (OldJory, Silas, Ned, Barnaby, DozyDan) and their `COL_*` boxes; Hook and Peg stay. Character GLBs are instanced at the seat empties (`INT_TAVERN_Seat_*` / `EVENT_MeatClown_Seat_*`); seat empty +Z = model front (faces the table). Spelling in player-facing text: **MEAT Clown** (MEAT capitals, Clown title case).
