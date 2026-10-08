# The Watcher of Grey Harbour: slow heavy walk on the foggy pier

Rigged MPFB character (`../3d-mpfb/watcher-mpfb.blend`, 53-bone `game_engine` rig) driven by a retargeted
free CMU mocap walk (not CC0, but free for commercial use), rendered headless on the CPU box with Blender 4.5.14 LTS EEVEE.
Nothing paid, nothing needing a login, no browser used.

## Deliverables
| File | What |
|---|---|
| `watcher-pier-walk.mp4` | H.264 (High, yuv420p, CRF 17), **1080×1920 vertical**, 24 fps, 150 frames = **6.25 s**, no audio |
| `watcher-pier-walk-contact-sheet.png` | frames 1, 30, 60, 90, 120, 150 (3×2) |
| `watcher-walk.blend` | Full animated scene: character + action `Watcher_Walk`, pier, fog, lantern, camera, EEVEE and compositor settings. Images packed. Render with `blender -b watcher-walk.blend -a` (frames go to `work/frames/`) |
| `watcher-walk-anim.glb` / `.fbx` | Character only, for game use. 53 bones, 13 meshes. Two clips: **`Watcher_Walk`** (150 f, root motion on `pelvis`, travels 4.9 m along −Y) and **`Watcher_WalkCycle_InPlace`** (36 f / 1.5 s seamless loop, forward travel removed) |
| `scripts/` | `retarget_walk.py`, `build_pier_scene.py`, `export_game.py`, `contact_sheet.py`, `finish_video.sh`, `run_all.sh` (whole pipeline in order) |
| `mocap/` | The BVH used (`91_14.bvh`) + other candidates, CMU index and the conversion's `READMEFIRST.txt` (licence text) |
| `work/` | Frames, test renders, probes, logs |

## Motion source and licence
- **CMU Graphics Lab Motion Capture Database**, subject **91**, trial **14 "DepressedWalk"**, in Bruce Hahne's (cgspeed.com)
  MotionBuilder-friendly BVH conversion, fetched from the GitHub mirror `una-dinosauria/cmu-mocap` (`data/091/91_14.bvh`).
- Licence: CMU states *"This data is free for use in research and commercial projects worldwide."* Hahne places no
  extra restrictions on his conversion (both quoted in `mocap/READMEFIRST.txt`). Not formally CC0, but free, including
  commercial use, with no attribution required. CMU asks, if you publish, for this credit: *"The data used in this project was obtained from
  mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217."* Adding it to video credits is a nice touch.
- Why this take: it's a slow (~0.75 m/s after scaling), heavy, knees-soft walk with small arm swing, which suits the coat
  (the build notes warn that big arm moves stretch it) and has a straight 6+ s stretch. I compared these others (also in `mocap/`): 08_04 and 08_11 slow walk, 37_01,
  91_10 SlowWalk, 91_13 SadWalk, and 137_29/33/42 (normal / Old Man / Strong Man). The Old Man walk curves the whole time, with no
  straight 6 s section.
- Used: source frames 1580–2325 at 120 fps, taking every 5th frame to get 24 fps (150 frames). The end of the take (the actor turns) is cut off.

## Retarget (own script, `retarget_walk.py`)
- Blender's built-in BVH importer, then a **world-space rotation-delta retarget**: for each mapped bone,
  `target_world = heading · (src_world(f) · src_ref⁻¹) · target_rest`. `src_ref` is the BVH's T-pose frame, with each bone
  swung onto the target's A-pose direction, so the T-pose → A-pose difference cancels. 22 bones are mapped (pelvis, 3 spine,
  neck, head, clavicles, arms, hands, legs, feet, balls). The fingers keep the build's relaxed curl.
- The root translation is scaled by leg length (0.0708 m per BVH unit). The heading is aligned to −Y.
- **Feet**: sole contact points (heel and toe from the boot mesh) are found per frame, and contacts are detected
  (height < 3.5 cm and speed < 0.35 m/s). They're pinned where the contact starts and solved with an **analytic 2-bone leg IK**
  (the knee stays in its mocap bend plane, the foot keeps its mocap rotation). The planted soles are put on the deck
  (global −5.7 cm shift, because the source walks with bent knees). A 3-tap smoothing on the correction prevents pops.
  Measured on the final action: soles go at most **2 mm** below the deck. Planted-foot drift is about 1.5 mm/frame (left) and
  4.2 mm/frame (right).
- **Posture edits** (because the depressed take stares at the floor):
  - The head is held about 12° down and keeps 25 % of the mocap nod. The neck keeps its MPFB rest offset.
  - Head/neck side-tilt is cut by 60–75 %, so the chin doesn't sink into the high stand collar.
  - 50 % of the spine slump is removed.
  - The upper arms stay at least 13° away from the body, and arm swing is scaled to 85 %, to keep the coat shoulders and sleeves calm.
- **Coat re-weighting**: the coat's k-NN skin weights made the skirt follow each thigh and calf separately, so it tore open between the legs.
  Below the crotch the calf weights now go to the thigh, left and right thigh weights blend smoothly across the centre line,
  and 12 % goes to the pelvis. This is blended in over the hip zone. It applies to `Coat` and `CoatButtonsFlaps` (and is saved in the scene and the exports).

## Camera: techniques from `reference/cinematic-techniques.md`
1. **Low Angle**: the lens sits 0.42→0.46 m above the deck and is tilted up 8°. The verticals converge and the fog-sky fills the frame above him. It suits a
   figure meant to feel monumental and a little threatening ("power, monumentality"). It is not a worm's-eye view.
2. **Tracking Shot, lead variant**: a physical dolly on a track retreats ahead of him with a fixed 30 mm lens (vertical sensor 24 mm, about 44° vertical FOV)
   and no zoom. The camera moves 3.6 m while he walks 4.9 m, so he slowly gains on it. He goes from full body at about 53 % of the frame height to about 67 %.
   The rail posts give foreground parallax.
- Supporting looks from the appendix: **Fog** ("lamps becoming globes") and blue-hour colour, with a **motivated practical**
  (the lantern) as the only warm source. The lantern stands behind him, frame-left, and rims him. His body briefly eclipses it mid-shot.
- DOF: f/2.8, focused on his chest bone (`spine_03`).

## Scene (`build_pier_scene.py`, all procedural)
Wooden pier 2.7 m wide and 62 m long, made of about 300 transverse planks (random width, tint, twist, gaps) on stringers. It has posts every 3 m that run down into the water as pilings,
a sagging rope railing, bollards, a crate, and a dark water plane (glossy, animated 4-D noise ripples).
Lighting:
- Dusk sky gradient world.
- **Homogeneous world fog**: Principled Volume, density 0.055, anisotropy 0.45, faint cold emission for ambient scatter.
- Low cold sun as a backlight.
- Soft cold area "sky" fill that travels with the camera, so the face and the white eyes read.
- **One warm lantern** (point light at 95 W, 1.1× volume factor, ±5 % flicker).

Colour: AgX Medium High Contrast, exposure +0.3. Compositor: Fog Glow on the highlights plus a soft vignette.

## Render settings and time
- **EEVEE Next** running headless through the portable build's software OpenGL (no GPU) at 1080×1920 and 100 %:
  - 10 TAA samples
  - volumetrics: tile 8, 32 samples, volumetric shadows on
  - ray tracing off, soft shadows on
  - no motion blur
- About **26 s per frame**, **about 65 min** for 150 frames (3,881 s of frame time, 25.9 s average; wall clock 10:25–11:29 AM PT on 30 Sep 2026; log in `work/render.log`). Encoding and the sheet take seconds.
  Cycles was not needed.

## Checks done
- Rendered test frames and face/feet crops at several points (`work/test/`), plus workbench side and front views of the walk (`work/pv/`).
- Projected-bounds check: the whole character stays inside the frame in every sampled frame (x 0.23–0.74, y 0.16–0.83 of the frame).
- Eyes: `WatcherEyesWhite` is untouched. The eyes are white, with no iris or pupil, and read clearly in the second half of the shot.
- Exports re-imported in a clean Blender: GLB and FBX each have 1 armature with 53 bones, both clips are present, root motion matches, and the
  in-place loop wraps seamlessly (the joint step across the wrap equals a normal frame step).

## Known issues / honest flaws
1. **The coat is skinned, not simulated.** The skirt swings rigidly with the thighs and has no lag or secondary motion. You can see small kinks and bulges
   at the side hem when a leg swings through. The shoulders are still square/boxy, and the stand collar sits close to the jaw, so the chin brushes it in some frames.
2. **Pocket flaps** are a separate skinned object and can lift a few mm off the coat when the hip bends.
3. **Feet**: small residual drift on the right foot during stance (about 4 mm/frame measured, hard to see under this camera). Toe roll isn't
   pinned separately on the left foot. The source walk is narrow (feet close to one line), so from the front the legs overlap a lot.
4. **Knees stay soft (about 20–30°) in stance.** That comes from the source actor and reads heavy, but in some frames it looks slightly crouched.
5. **The head motion is partly synthetic** (held pitch, damped roll), so it's calmer than the real mocap. In the last second he straightens up
   (the source actor rises as the take ends).
6. **The face is dark** for the first half. The white eyes are small at that distance and read clearly from about 3 s on.
7. **Water is barely visible.** The low camera and the fog hide it past the rails. The lantern cage (wireframe) barely reads, so the lantern looks like a glowing box.
8. **The fog is uniform** (no drifting wisps or ground mist). EEVEE's volumetric grid gives slightly soft light shafts.
9. **No finger mocap.** The hands keep the fixed relaxed curl.
10. **Game export**:
    - The rest pose is the MPFB A-pose rest (not the "relaxed hands" rest baked into `watcher-mpfb.glb`). The forearm and finger pose live in the keys.
    - Root motion is on `pelvis`, not on `Root`. Retarget in your engine if it expects root-bone motion.
    - As before, the procedural coat bump is Blender-only, and the MPFB proxy subdivision is dropped.
    - A GLB import shows Blender's bone-display "Icosphere" as a 14th object.
