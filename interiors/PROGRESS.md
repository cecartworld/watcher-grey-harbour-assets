# PROGRESS (pass of 2 Oct 2026, PT)
- [done 16:55 PT] 1 Brightness: INT_TAVERN v3 + INT_TIMES v2 rebuilt, previews + before/after (glb/compare/INT_TAVERN_before_after_v3.jpg, INT_TIMES_before_after_v2.jpg), brightness_stats.json, vc_gain_compare.json (median VC x4.5 Tavern, x6.3 Times -> bake_gain 1.0), lamps split, walkers 13/13 + 20/20, JSONs updated.
- [done 16:51 PT] 2 PSY-CORP v6.2 fade-to-fog: Godot render test noon/twilight v61 vs v62 (world-expansion-v6/compare/psycorp_fade_v62.jpg, work/psy62/proj/psy62_report.json).
- [done 16:58 PT] 3 Nipper v6.2: 0.85 baked into GLB, LunchBreak root in world m; test min gap 0.235 m, seat error 0.0 (v61 at 0.85: 0.158 / 0.196); clip lengths = v61; stray Cube removed.
- [done 16:52 PT] 4 Sky fog: Depth -> sky mask linked in harbour-world-v6.blend (look_v6.py fixed); compare/skyfog_v62_before_after.jpg; preview-v6-street.png updated (old in work/skyfog62/).
- [done 17:13 PT] 5a INT_ARCADE atlas (glb/INT_ARCADE_atlas.png) + Salvoltar_Figure_PLACEHOLDER.glb (3,261 tris, 19 bones, Idle + Fortune). Door measured: centre x -15.215 (not -15.5; that is the hidden unexported PF_TavernDoor).
- 17:23 PT 5b DONE: build_int_arcade.py ran (10 s). INT_ARCADE.glb 22,090 tris / 24 draw calls / 23 colliders / 41 empties; INT_ARCADE_Salvoltar_Cabinet.glb 1,726 tris / 5 mats with FigureMount + Orb_Glow + Light_Orb; figure collar raised & rebuilt (3,261 tris, Idle+Fortune clips in GLB). Previews/door/walker/JSON next.
- 17:28 PT 5c DONE: previews glb/INT_ARCADE_preview{,_b,_c,_d,_e,_f,_f_fortune}.png (c/d re-shot; first cams were inside the booth). Median lum a .278 b .52 c/e ~.29 (target .255). Figure clips probed in Blender: jaw 0.21 rad @Fortune 120, hand_L moves @160 (gesture subtle).
- 17:29 PT 5d DONE: door check scripts/int_arcade_doorcheck.json - interior opening rays hit the exterior V4F_Tavern_Front leaf over x -15.73..-14.70 at y .3/1/1.5/2 (leaf -15.74..-14.69); all 3 windows line up to 1 cm.
- 17:33 PT 5e DONE: walker 26/26 (Godot 4.7 headless, 25 collision shapes) -> glb/INT_ARCADE_walker_report.json. Layout fixes first: ropes end z 31.85 (6 posts), island moved +0.25 z, booth collider hollow (3 walls). Cabinet GLB: FigureMount+Orb_Glow found, front faces -Z; figure: 1 Skeleton3D/19 bones, Idle 4 s + Fortune 8 s, jaw 11.2 deg at Fortune 5 s.
- 17:37 PT 5c' DONE: all 7 previews re-rendered after the layout fix (median lum a .278 b .522 c .435 d .341 e .294 f .502 f_fortune .522).
- 17:40 PT 5f DONE: figure now also exports Salvoltar_Sleep/Wake/Gaze/Speak/Dispense (7 clips, Godot import verified: 1 AnimationPlayer, 19 bones); Dispense hand now sweeps out to the slot side; previews f_fortune (Fortune 165) + f_sleep; walker re-run 26/26.
- 17:42 PT 5g DONE: glb/INT_ARCADE.json written (scripts/write_int_arcade_json.py): 26,661 tris all-in, walker 26/26, door x -15.215.
- 17:43 PT 5h DONE: interiors/NOTES.md + world-expansion-v6/NOTES.md updated (brightness, PSY v6.2, Nipper, sky fog, INT_ARCADE). ALL ITEMS DONE.
- 19:47 PT B1-B4 Times v3 built: floor boards cut into <=0.4 m segments + luminance-only jitter + under-floor quad removed (stripes); dado/counter lighter albedo + 5 low office fills (dado mean lin 0.073->0.19, counter 0.096->0.29); paper rolls/reams kraft-wrapped (the white shape behind the counter = bare 0.66-albedo paper rolls x16.2-17.0 z33.5-34.4 seen through the hatch); Cam_Hall moved to (16.9,2.2,30.7) facing (-5.9,0,2.5). 27,360 tris. Previews rendering.
- 23:00 PT CH-T DONE: Times chairs: typist swivel was back-to-desk (yaw 180) -> now faces the desk, seat edge 15 cm off; swivel back post now turns with the back; stray stool inside the linotype footprint removed; editor chair moved to 15 cm off the roll-top. Each chair its own node INT_TIMES_Chair_01..03 (origin = seat centre). Facing measured from geometry: 01 -Z (desk), 02 -X (linotype), 03 +X (roll-top). glb/INT_TIMES_topdown_chairs.png. Arcade: no chairs/stools/benches exist (checked) - nothing to turn.

## 12:59 PT — Oct 8 finish pass (tavern EVENT/patrons, flyer, arcade playfields, Salvoltar hair, spelling)
- Times atlas + GLB regenerated (headline spelling → "MEAT Clown Convention Comes to Town").
- Salvoltar figure v3: hair back-shell keep p.z < -0.35 (no side ring). ?
- Arcade rebuilt (playfield winding faces up). TRIS 21674 DRAWCALLS 25 CAB 1726 FIG 3519 COLS 25 EMPTIES 40. Walker 26/28.
- Tavern rebuilt (Peg seat +Z faces room). TRIS 27968 DRAWCALLS 50 COLS 22 EMPTIES 38. Patrons re-seated: SEATED 12.
- Two-state walker: default None event None all=None.
- Flyer beach preview: glb/MeatClown_Flyer_Beach_preview.png; JSON glb/MeatClown_Flyer_Beach.json; NOTES trigger flags documented.
- Spelling sweep outside work/ and godot-pier: MEAT Clown. EVENT_MeatClown node names kept (hide rule).
- Previews: INT_TAVERN_preview_default_patrons{,_b}, _event{,_b}, INT_TAVERN_topdown_chairs (earlier), arcade d/playfields/f/salvoltar_face/f_fortune, MeatClown_Flyer_Beach_preview.

## 13:04 PT — walker + Salvoltar v3 confirmed
- Salvoltar FIGURE tris 3507 / 19 bones (hair back-shell p.z < -0.35).
- Arcade walker 26/26. Tavern two-state walker: default 13/13, event 13/13, all_pass True.
- default summary {'all_pass': True, 'pass': 13, 'state': 'default', 'total': 13}; event {'all_pass': True, 'pass': 13, 'state': 'event', 'total': 13}.

## 13:08 PT — close-out
- Peg/Mortadella seat forward_godot = (0,0,-1) into the room. Tavern GLB + seated preview re-exported.
- Playfields atlas lift v3 (pin mean ~181/192/206, bag ~162/182/156) + VC white; arcade rebuilt.
- Walkers unchanged: tavern 13+13, arcade 26/26, times 20/20.
- godot-pier untouched. TTS untouched.

## Oct 12 2026 — Salvoltar's 1 Groten cabinet (Ep52)
- The Ep52 machine is Salvoltar. Files are `INT_ARCADE_Salvoltar_1Groten_*` so the alcove Salvoltar GLBs stay put. Room GLB untouched (walker 26/26).
- Mount Godot (-14.10, 0, 33.60) yaw 180. IA `INT_ARCADE_IA_Salvoltar_1Groten` at (-14.10, 0, 32.55). Collider documented, not baked: x -14.66..-13.54, y 0..2.6, z 33.14..34.06.
- Crest SALVOLTAR, coin plate 1 GROTEN. Ink `dialogue/salvoltar_1groten_fortune.ink` (heavy with silver / Keep watch). Clips `Salvoltar_*`.
- Bowler, Dali moustache, teal suit, closed warm jar back, clock and eye murals, neon purple orb. Alcove cabinet dressed the same way without rebuilding INT_ARCADE.glb. Groten coins and four fortune slips: glb/Groten_and_fortunes.json.
- Still open: orchestrion, carousel, popcorn cart, hanging whale, third skee-ball lane, NPC models, door trigger at x -15.215.
