# The Watcher of Grey Harbour: harbour walk through a dressed Polyfork set

The Watcher (MPFB rig with the CMU "DepressedWalk" mocap, reused unchanged from `../rig-walk/`) walks 4.9 m down the foggy pier.
The pier is now dressed with **11 FREE Polyfork assets** that were reshaped and restyled in Blender, plus a few Grey Harbour
landmarks I modelled myself where Polyfork has nothing close. Everything was rendered headless with EEVEE on the CPU box.
Nothing needed an account, payment or browser.

> **v2 (Sep 30, 2026):** an ashen-grey Watcher plus *the Pier Thing* in the fog. See **"v2: ashen skin + the Pier Thing"** at the end. All v1 files below are unchanged.

## Deliverables
| File | What |
|---|---|
| `watcher-harbour-walk.mp4` | H.264 High, yuv420p, CRF 17, **1080×1920**, 24 fps, 150 frames = **6.25 s**, no audio |
| `watcher-harbour-walk-contact-sheet.png` | frames 1, 30, 60, 90, 120 and 150 (3×2, labelled) |
| `watcher-harbour-hero.png` | hero still, frame 132 re-rendered at full res with 32 TAA samples (the video uses 8) |
| `harbour-set.blend` | full animated scene: Watcher + walk, dressed set, fog, lights, camera, ink compositor. Images packed. `blender -b harbour-set.blend -a` renders to `work/frames/` |
| `harbour-set.glb` | **set only** for game use: pier, props and landmarks, no character, camera, fog or water. The restyle is baked into COLOR_0 (see below) |
| `polyfork/` | the 11 original GLBs (untouched), plus `meta/` (API detail JSON, showing `free: true`) and `renders/` (Polyfork's hero PNGs) |
| `SOURCES.md` | id, name, kit, URL and licence for each asset, and what the licence allows |
| `scripts/` | `build_harbour.py` (the whole set), `export_set.py`, `verify_glb.py`, `contact_sheet.py`, `hero_still.py`, `finish_video.sh`, `run_all.sh`, plus the check tools `check_frame.py`, `intersect_check.py`, `render_test.py` |
| `work/` | frames, render log, test renders, reference thumbnails, the first render pass (`work/v1/`) |

## How CEC's reference art drove the choices
| Reference | What I took from it |
|---|---|
| `flow-images/09-fog-galleon` | **Dense fog** (world density 0.034 plus drifting ground mist at the waterline). A **dark galleon with torn sails and a serpent emblem emerging from the fog** (hand-built; it drifts 3 m toward the pier during the shot). **Barrels in the frame corners**. **Unlit lantern posts receding up the pier**. **Wet, near-black planks** (roughness lowered to 0.18–0.72) |
| `flow-images/08-telephone-booth` | **Weathered wooden TELEPHONE booth** with glazing bars, a sign and a wall phone, **overgrown with vines**. The vines are the one green in the frame. A hanging **hurricane lantern on a bracket post** is why I picked Polyfork's *Dock Lantern Post* as the single warm light |
| `flow-images/01-pier-sentinel` + still `Ii0GPplYMSE` | **Rope-wrapped piling with a gull** as the foreground object. **Rust-brown sails** on the moored boats (not white). The lantern is the motivated warm key |
| still `extra-2-CrHTv0x5rUE` | the long pier with **masts moored on both sides**, rope rail and pilings, and a **gull crossing the sky** |
| still `hCw359uEJ2w` + prompt 04 (crate shoreline) | the canon **"RETURN WHEN READY" crate** with iron corner brackets (the hero crate has a worn stencil and 16 iron straps). The **distant lighthouse** |
| `flow-images/03-easel-sailboats` | grey **storehouses on stilts** at the pier. The Polyfork beach hut was reshaped into one |
| `pier-pirate/watcher-reference.jpg` + the "graphic novel / comic ink" line in `flow-images/PROMPTS.md` | an **ink-line compositor pass** (edges from the normal and depth passes) and a desaturated, slate-grey grade |
| `notes/WORLD-BIBLE-SUMMARY.md` | motifs: **gulls as omens**, **fog returning ships**, **message bottles** (a bottle with a rolled note lies by the barrels), the **lighthouse**, the **telephone booth**, and the **greyscale Watcher against colour anomalies**. The only chroma is the amber lantern, the green vines and the faded-red buoy |
| `07-grey-harbour-arcade` | deliberately **not** used. Its neon would break the one-warm-light rule and doesn't belong on the pier |

Palette, from the images: planks near-black grey-brown (linear 0.022–0.085), prop timber desaturated brown-grey, rope dull beige-grey, iron
near-black, fog and sky neutral slate with only a slight blue cast (fog 0.61/0.645/0.69), sails dark rust, and the one amber lantern (1.0/0.55/0.22).

## Camera: two techniques from `reference/cinematic-techniques.md`
1. **Foreground Interest** (composition; *"a near object sits between lens and subject and does a job: depth, scale, entry"*).
   A rope-wrapped mooring post with a gull sits at the right edge at the start. Barrels and the message bottle enter bottom-left
   at the end. The crates, sacks and booth form a midground frame around him, and the galleon and lighthouse sit behind in the
   fog. That gives **Layered Depth** in three planes.
2. **Parallax** via a **lateral trucking move** (camera movement; *"near things racing, far things crawling"*). The camera slides
   1.3 m across the pier, right to left (x +0.75 → −0.55, 1.35 → 1.30 m high, 30 mm lens on a 24 mm vertical sensor, f/2.8 focused on
   `spine_03`, Track-To an aim point that follows his chest). He walks 4.9 m toward the lens, from about 26 % to about 46 % of frame height.
   The post exits right and the barrels enter left while the galleon barely moves.
- Supporting lighting (appendix / lighting section): **Practical / Motivated Lighting** (the Polyfork lantern is the only warm source and rims him),
  **Eye Light** (a narrow soft cold spot beside the lens, aimed at his head, so the white eyes read), and **Fog**.

## Polyfork pieces and how each was reshaped
Polyfork colour lives in the glTF **COLOR_0** attribute (named `Color` after import). It is **used, not dropped**: every Polyfork material
reads that attribute, then desaturates it (×0.2–0.5), darkens it (×0.3–0.66), multiplies a neutral-cool tint, adds cloudy grime and a darker, wetter band toward the
base, with a noise bump. Faces are split onto separate materials by their vertex colour (rope, iron hoops, lantern glass, sail, label).
Every asset gets a wear pass: bevel, then simple subdivision, then cloud-noise displacement, applied to the mesh so the low-poly faceting breaks up.

| Asset (id) | Reshaping in Blender |
|---|---|
| Mooring Post (`mooring-post-2b83a4`) ×2 | slimmed to 72 %, stretched to 118 % height (1.30 m), 1 cm bevel, subdiv ×2 + 3.5 cm displacement (split, eroded wood), **bent 9°** so it sags. Rope wrap on its own material. The foreground copy carries the gull |
| Barrel (`barrel-8d63c4`) ×3 | 6 mm bevel, subdiv ×2 + 3 cm displacement (**dented, out-of-round staves**). One copy squashed to 104/95/93 % scale. One **knocked over on its side** by the booth. Hoops → metallic iron |
| Cargo Crate (`cargo-crate-9afc44`) ×3 | 12 mm bevel, 1.2 cm displacement, **sheared 4 cm out of square**. Stacked askew (the top one scaled to 90/85 % and rotated 11°), a third **tipped 12° back onto** the stack. **16 iron corner straps** added. **"RETURN WHEN READY"** stencil as a thin text mesh with 6 % of faces dropped (worn paint) |
| Cargo Sack (`cargo-sack-3cd3ab`) ×2 | subdiv ×2 + 4 cm displacement, squashed to 78 % height and widened, **bent −25° (slumped)**, smooth-shaded. One lies on its side |
| Dock Lantern Post (`dock-lantern-post-5e58a4`) ×4 | bevel + displacement, post **bent −7°**. The amber glass faces (found by vertex colour) become emissive, with a 110 W point light and a ±noise flicker. **Three copies left unlit** up the pier (ref 09) |
| Drying Net Rack (`drying-net-rack-93ec3b`) | subdiv ×2 + 5 cm displacement, **net sagged 14 cm** in the middle and rippled, frame **twisted 6° and racked** |
| Bottle (`bottle-ca0f79`) | subdivided and smoothed, dark green glass, label faces turned into a **rolled paper note** (message bottle), lying on the deck |
| Sailboat (`sailboat-3ee283`, a 24 cm toy) ×2 | hull vertices **deepened and flared 25 %**, **mast and sail raked aft**, **scaled ×27** to about 6.5 m sloops, subdiv ×2 + 12 cm displacement, **listing 5–7°**, sunk to the waterline, rust-brown sail |
| Dive Marker Buoy (`dive-marker-buoy-21beb7`) | ×1.6, smoothed, faded rust-red, **bobbing and rocking** keyframes, chain under the water |
| Beach Hut (`beach-hut-fc7649`) → fish storehouse | **ridge sags up to about 45 cm**, **stilts lengthened** down into the water, 5 cm displacement, **twisted 4°** and leaning 2.5°, pastel teal siding → weathered grey |
| Sea Stack (`sea-stack-369791`) → headland | scaled 5 × 4.2 × 2.6 (about 9 × 7.5 × 11.7 m), subdiv ×2 + **0.9 m displacement** (eroded), smoothed. The lighthouse stands on it |

Hand-built in Blender (no free Polyfork equivalent):
- **Telephone booth**: about 40 joined parts, bevelled, leaning slightly. 14 random-walk vine curves with leaf quads. Two TELEPHONE sign boards. A wall phone. See-through (dithered) glass and a weak **cold** bulb, so the lantern stays the only warm light.
- **Fog galleon**: lofted, solidified and displaced hull (22 m) with a stern castle, 3 masts, 6 yards, 6 bellied sails with torn hems and holes, bowsprit, 11 rigging lines and a serpent S-emblem. It drifts toward the pier and rolls.
- **Lighthouse**: tapered tower with iron bands, gallery, cold lamp room and cap.
- **Gulls**: one perched gull that turns its body. One flying gull that crosses the fog with flapping wings.
- **Ground mist**: a volume slab over the water with drifting 4-D noise.
- The old procedural pier (planks, posts, rope rail, water) from `rig-walk` is kept and restyled: darker, neutral, wetter. The old placeholder bollards, crate and lantern were deleted.

Scale: Polyfork is real-world metres (barrel 0.9 m, crate 0.8 m, lantern post 2.6 m), which matches the pier (deck at z = 0) and the 1.85 m Watcher.
Every prop is dropped onto the deck by its lowest vertex after rotation.

## Render settings and time
- Blender 4.5.14 LTS, **EEVEE Next**, headless, CPU software GL. 1080×1920 at 100 %, **8 TAA samples** (10 before). Volumetrics: tile 8, 32 samples, end 120 m, volumetric shadows. No ray tracing, no motion blur.
- AgX Medium High Contrast, exposure +0.3.
- Compositor:
  - Fog Glow and vignette, kept from rig-walk.
  - **Ink lines**: Sobel on the normal pass and on inverse depth, thresholded, faded out in the defocused foreground and in deep fog, then multiplied in at 70 %.
  - RGB curve (slight S, a touch of blue pulled from the mids), saturation 0.95.
- Time, final pass: **150 frames in about 65 min wall clock** (3:16–4:21 PM PT, 30 Sep 2026). That is 3,926 s of frame time, **26.2 s per frame on average** (range 21.8–42.2 s). Log: `work/render.log`.
  The first pass (with the weaker eye light) took 3,826 s, 25.5 s per frame, 2:06–3:10 PM PT. It is kept as `work/v1/` (video, sheet and hero only).
  Blender logs a GL-teardown crash **on exit** after the last frame is saved (`/tmp/blender.crash.txt`). All 150 frames are complete and valid.
- Encode, sheet and 32-sample hero still: about 2 min.

## Checks done
- **Occlusion** (`check_frame.py`): the Watcher's screen rectangle against every nearer prop, every 10 frames. It was used to lay out the set so he stays clear. The crate and sack bounding rectangles still clip the edge of his rectangle, but the frames show them beside him, below his feet line or level with his legs, never over his torso or face.
- **Intersection** (`intersect_check.py`): body, coat, boots and flaps against every prop's bounding box every 5 frames: **0 vertices inside**. Closest horizontal gaps: stacked crate 0.10 m, tipped crate 0.13 m, sacks 0.18 m, hero crate 0.22 m, lantern post 0.63 m.
- **Grounding**: every prop is placed on its lowest vertex. The gull sits on the post's top vertices. The crates and sacks rest on the deck or on each other.
- **Eyes**: `WatcherEyesWhite` is untouched: fully white, no iris or pupil. Face crops at frames 1, 60, 100, 132 and 150 are in `work/test/face_crops_final.png`. The eyes are two pale points from about frame 60 and read clearly as white from about frame 100 (4 s) to the end.
  After the first pass I raised the eye light from 38 to 200 W and re-rendered all 150 frames. The gain was small (about +10 % in the face region at frame 150). A test with a forced light cutoff distance changed nothing, so the dark face comes from the head pitched down under the beanie, not from light culling.
- **Colour not white/missing**: every prop renders in its restyled Polyfork colours. `verify_glb.py` re-imports `harbour-set.glb`: 72 meshes, about 174k tris, every mesh has COLOR_0, only 132 of 522k corners are white (the lantern and lamp glass), mean linear luminance 0.117 (dark, as intended). A workbench vertex-colour preview of the GLB is in `work/test/glb_preview.png`.

## Game GLB notes
- The Blender look uses nodes (attribute → HSV → grime), which glTF can't carry. `export_set.py` **bakes the restyle into COLOR_0**. It uses one vertex-colour material plus one emissive material for the lantern and lighthouse glass.
- It is a static set: no animation, no water, fog or mist, no lights. Waterline is at y = −1.7 (Y up), so boat hulls, buoy chain and storehouse stilts hang below the deck level.
- Heavy for a game: **about 174k triangles**, because the wear subdivision and the 300-plank pier are baked in. Decimate for real-time use. Polyfork's own GLBs are about 0.5k tris each.
- **Licence**: modified Polyfork geometry can ship *inside* CEC's game. Don't publish the GLB or blend as a standalone asset (see SOURCES.md).

## Known issues / honest flaws
1. **The face is dark for the first ~2.5 s.** The mocap holds his head about 12° down, and the beanie and brow shade the eye sockets. The white eyes read as small pale points in the middle of the shot and clearly only in the last ~2 s. More eye light barely helped. A real fix would be a slight head-up edit in the retarget or a closer or later camera.
2. **The beanie can read as a hard helmet** at distance: the ink pass outlines its fold and the dark knit has little texture at that size.
3. **The ink lines are screen-space.** They don't blur with the depth of field (they're masked out in the near foreground instead), and the thin plank lines can shimmer slightly as the camera trucks. It's "crosshatch-adjacent": outlines only, no true hatching.
4. **The landmarks are simple.**
   - The galleon is a blocky silhouette (box stern castle, grid sails), and its serpent emblem is almost lost in the fog.
   - The lighthouse lamp reads as a flat white rectangle. The rotating beam didn't show through this much fog, so I dropped it.
   - The booth's TELEPHONE sign is too small to read at 1080 wide, and the green of the vines is very subdued after the grade.
5. **Some reshaped pieces are barely visible in the shot.** The fog swallows the storehouse, the buoy, the dead lantern posts and the sloop hulls, so only the sloops' masts and sails read. They exist in the blend and GLB, and a wider or higher camera would show them. As in rig-walk, the water is barely visible from pier height.
6. **Gulls are crude and brief.** The perched gull is visible, half cut by the right edge, only in the first ~1 s, as the foreground post slides out. Its "head turns" are whole-body yaw ticks. The flying gull is a small silhouette with rigid flapping wings.
7. **The props are still recognisably low-poly in silhouette.** The wear displacement is only 1–5 cm, so the barrels, crates and sacks keep flat facets. The sacks look a little like crumpled paper bags. The rope wrap on the mooring post shows light/dark banding from its vertex colours.
8. **The grade is very monochrome.** That is intentional (greyscale Watcher, muted world), but the midground can read flat. The fog is uniform except for the waterline mist.
9. **The composition is right-heavy.** The crate stack fills the right third all the way through, and hides the lantern post's base and the net rack.
10. The message bottle's "note" is the recoloured label band (on the glass, not rolled up inside).
11. **Inherited from rig-walk** (unchanged character): skinned, unsimulated coat (rigid skirt swing, small hem kinks), residual foot drift of about 4 mm per frame, soft knees, synthetic head motion.
12. **Game GLB**: about 174k tris (decimate it for real-time use). No water, fog or animation. Hulls, stilts and the buoy chain hang below deck level to the y = −1.7 waterline. The pier planks are baked as one tone per plank (no wood grain).


---

## v2: ashen skin + the Pier Thing
CEC asked for two changes and nothing else. v2 is built **on top of** `harbour-set.blend` by `scripts/build_v2.py`, so every v1
setting carries over (camera, fog, compositor, set, mocap, lantern). All v1 files are untouched.

### v2 deliverables
| File | What |
|---|---|
| `watcher-harbour-walk-v2.mp4` | H.264 High, yuv420p, CRF 17, 1080×1920, 24 fps, 150 frames = 6.25 s (same encode as v1) |
| `watcher-harbour-walk-contact-sheet-v2.png` | frames 1, 30, 60, 90, 120 and 150 |
| `watcher-harbour-hero-v2.png` | frame 132 at 32 TAA samples: pale face, white eyes, and the Pier Thing over his right shoulder (screen left) with its two cold glints |
| `harbour-set-v2.blend` | full v2 scene, compressed, all 14 images packed. `blender -b harbour-set-v2.blend -a` renders to `work/frames_v2/` |
| `watcher-walk-anim-v2.glb` | the game Watcher (same rig, meshes and both actions, `Watcher_Walk` and `Watcher_WalkCycle_InPlace`) with the **ashen skin and grey brows embedded**. I checked the embedded skin image: chroma 0, so it is pure greyscale. A matching FBX is in `work/glb_v2/` |
| `textures/watcher_skin_ashen.png`, `textures/watcher_brows_grey.png` | greyscale copies of the MPFB diffuse textures, made by `scripts/make_ashen_skin.py`. The originals in `../3d-mpfb/work/tex/` are untouched |
| `scripts/` | new: `build_v2.py`, `creature.py`, `make_ashen_skin.py`, `glb_v2_skin.py`, `finish_video_v2.sh`. `contact_sheet.py` now takes optional `frames_dir out_png` arguments; with no arguments it still does v1 |

### 1. Ashen-grey Watcher
- **Texture, not just a shader tweak, so the change exports.** `make_ashen_skin.py` converts `watcher_skin.png` to luminance.
  It then lifts and compresses the broad tone toward pale grey: mean sRGB goes from 0.61 to 0.69, and the output is `0.21 + 0.78·blur + 1.5·detail`.
  The fine detail (stubble, pores, creases, lip line) is **boosted ×1.5**, so the features stay readable even though the skin is lighter.
  The alpha channel is kept. The brows get the same greyscale treatment and stay dark.
- `Human.body`'s `DiffuseTexture` node now points at the ashen image. A Hue/Sat node at saturation 0 is added to the hair
  under the beanie, so nothing warm peeks out. **The eyes are untouched** (`WatcherEyesWhite`).
- **The face reads earlier:**
  - **Head nudge.** The head bone's quaternion keys get a pitch-up of **8° for frames 1–70, eased to 5° by frame 120**. The local −X axis on this rig is pitch-up; I tested that the eyes rise. The neck is not touched, so the collar does not clip.
  - **Eye light.** The camera-parented EyeLight spot is now keyed **270 W at frame 1 → 260 W (f60) → 200 W (f115) → 190 W (f150)**. v1 used a constant 200 W.
  - **Eye light colour.** Nudged a little more neutral, from (0.75, 0.82, 0.95) to (0.82, 0.86, 0.95), so the pale skin reads grey and not blue.
- **Measured on the hero (same face box as v1):** skin saturation **0.25 → 0.08**, and the mean R−B goes from +0.06 (warm) to −0.02 (neutral, very slightly cool).
  The face is visibly lighter. Its features read from about frame 40 (v1: about frame 90). The eyes still read as pure white dots from frame 60 on.

### 2. The Pier Thing (creature)
Modelled from scratch in `scripts/creature.py`. Every part is a Catmull-Rom skeleton chain → Skin modifier → Subsurf ×2, applied.
There are no Polyfork parts in it.
- **Silhouette.** About **4 m tall** (the model is 3.5 m, scaled 1.15). It stands **on the pier at (1.2, 22, 0)**, about 31 m from the camera and 22–27 m behind the Watcher, turned 4° toward him.
- **Body.**
  - **Legs.** Stilt-thin, with forward-bent knees and three long splayed toes on each foot.
  - **Torso.** An emaciated waist with faint ribs, and a high hunched back with fish-like dorsal spines.
  - **Neck and arms.** The neck thrusts forward. The arms are **far too long**: they hang past the knees, ending in four needle fingers about 0.5 m long.
- **Head.** An **octopus mantle** droops back over the hump. **Gill-frill spines** fan out on both sides. **Six tentacles** (0.7–1.15 m) hang from under the face. It is the Sirena / octopus-library family, gone wrong.
- **Material.** Near-black, wet grey-green Principled (0.022, 0.028, 0.027), roughness 0.42.
  It has **no light of its own**. The only glow is two 2.2 cm emissive **eye glints**, pale cold white-blue at strength 2.4 with shadows off.
  The **one-warm-light rule holds**.
- **Motion** (keyed every frame, linear):
  - **Breathing.** A ~4.2 s cycle: torso pitch ±1.2° and chest scale ±2.2 %.
  - **Weight sway.** A ~6.8 s cycle: ±1.8° roll and ±1.2° yaw at the hips. The arms swing ±2° out of phase with it.
  - **Head tilt.** A slow uncanny **cock of the head to 15° between about 0.8 s and 4.4 s**, plus a 6° lift late in the shot (as if watching him leave). There is also a faint 0.8° tremor.
  - **Tentacles.** Each one sways on its own (±6–7°, 2.6–4.1 s periods, different phases).
- **How it reads in the shot.** The fog (density 0.034 over about 31 m) leaves it a mid-grey silhouette: about 62/255 against fog at about 85/255 on the hero frame.
  It comes and goes behind foreground objects as the camera trucks, so its visibility changes through the shot:

  | Frames | What you see |
  |---|---|
  | 1–35 | hidden behind the lantern head (the tips of its spines barely show) |
  | ~40–85 | stands clear between the Watcher and the lantern |
  | ~90–105 | passes behind his head and shoulders; its frill spines peek out beside the beanie |
  | ~110–150 | stands to the left of his head (between him and the booth), glints visible |

  It is about 13 % of frame height against his 30–45 %, so it does not upstage him.

### v2 render
- **Full render:** 150 frames at 8 TAA samples, 1080×1920, **5:15–6:18 PM PT (63 min, about 25 s/frame)**. Log: `work/render_v2.log`.
- **Hero still:** frame 132 at 32 samples, about 1.5 min.
- **Test renders** (`work/test/v2a_*`, `v2b_*`, `pt_close_*`) were made before the final:
  - `pt_close_*` are fog close-ups of the creature from the front and side. Use them to judge the model.
  - `face_v1_vs_v2_final.jpg` puts the v1 and v2 faces side by side at frames 1/60/100/132/150.
- **Rebuild:** `python3 scripts/make_ashen_skin.py`, then `blender -b harbour-set.blend -P scripts/build_v2.py -- save`, then `blender -b harbour-set-v2.blend -a`, then `scripts/finish_video_v2.sh`.
- **Game GLB:** `blender -b ../rig-walk/work/char_anim.blend -P scripts/glb_v2_skin.py -P ../rig-walk/scripts/export_game.py -- work/glb_v2`. This writes the same file names as v1; I renamed the output to `-v2`.

### v2 known issues / honest flaws
1. **Frame 1 is still dim.** At about 0–1.5 s the Watcher is small, far away and in the fog, so the face is grey and readable but not bright. The head nudge only partly undoes the mocap's 12° head-down hold. A larger nudge would start to look posed, and the neck is untouched to avoid collar clipping.
2. **The creature is not visible in every frame.** It is hidden behind the lantern for about the first 1.5 s and partly hidden behind the Watcher for about frames 90–105. During that crossing its frill spines poke out beside his beanie, which is a slight tangent.
   Because of the camera's parallax, no single spot on the pier stays clear of him, the booth and the lantern for the whole shot. I chose it to read best in the middle and the end, including the hero frame.
3. **Creature construction.** The parts are separate rigid pieces (no armature), so the hip joint and the mantle-to-neck junction show small seams or gaps in close-up. At 31 m in fog they are invisible.
4. **The game GLB keeps the original mocap.** It has the ashen skin, but the shot-only head nudge is not baked in.
5. **The creature is only in the `.blend` and the renders.** `harbour-set.glb` (the set-only game file) was not re-exported, because the set itself did not change.
6. **The ashen face has a very slight cool cast** (R−B ≈ −0.02). It comes from the cold sky fill and eye light. The texture itself is pure grey.
7. The v1 known issues still apply (ink-line shimmer, etc.).
