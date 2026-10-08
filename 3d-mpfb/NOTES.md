# The Watcher of Grey Harbour: MPFB 2 character

Built headless with `build_watcher.py`, using Blender 4.5.14 LTS, MPFB 2.0.17 and the CC0 MakeHuman system assets pack.

```
/workspace/tools/blender/current/blender -b -P build_watcher.py -- /workspace/watcher-grey-harbour/3d-mpfb 128 100 full
#   args: out_dir samples res% mode   (mode "preview" = quick low-res checks written to work/, no exports)
```
A full run takes about 3 min on the CPU box: 3 Cycles renders at 1080×1350 with 128 samples and OIDN denoising, then the .blend save and the GLB/FBX export.

## Files
| File | What |
|---|---|
| `watcher-mpfb.blend` | Full scene: rigged character, studio, camera, light. All 17 images are packed. |
| `watcher-mpfb.glb` / `.fbx` | Export copy of the character only. The A-pose with relaxed hands is baked in as the rest pose. game_engine armature (53 bones) plus 13 meshes. |
| `watcher-front.png`, `watcher-34.png` | Cycles CPU renders at 1080×1350 |
| `watcher-face-closeup.png` | Extra face check render (white eyes, stubble, ears) |
| `build_watcher.py` | The whole build, reproducible |
| `work/` | Previews, logs, generated textures (`work/tex/`) |

## What comes from the pack (CC0) and what is modelled here
**From the MakeHuman system assets pack (all CC0):**
- Base mesh, with MPFB macros: male, age 0.73 (about 55 y), muscle 0.25, weight 0.12, height 0.63 (about 1.89 m)
- About 50 face/body targets: long, thin, pointed nose (nose-scale-vert/depth, point-width-decr, width-decr, point-down, trans-down…); hollow cheeks (cheek-volume-decr, cheek-inner-decr, cheekbones-incr); head-fat-decr and narrow head; temple-decr; droopy, heavy-lidded eyes (eye-corner2-down, eyefold-down, eye-bag-incr); brows angled down; mouth corners down; thin neck
- Skin `old_caucasian_male`, recoloured by the script (see below)
- `game_engine` rig
- `high-poly` eyes (with a new material), `eyebrow009` (darkened), `eyelashes01`, teeth, tongue
- Hair `short02`, recoloured near-black and trimmed by the script
- `male_casualsuit01` (shirt + jeans), recoloured to a dark shirt and dark slim trousers. Mostly hidden under the coat.
- `shoes03` black ankle boots, darkened

**Modelled or generated in the script (own work, same terms as the rest of the project):**
- **Long double-breasted coat**: a lofted shell made from convex hulls of the body and clothes cross-sections. It has ease, flares below the hips, reaches just below the knee, and has procedural hem folds. It also has a raised stand collar, a V opening with rolled lapels, an overlapping front panel, 6 buttons (2×3), pocket flaps, and sleeves lofted along the arm bones to the wrist with cuffs. Modifiers: cloud Displace (wrinkles), Solidify 12 mm, Subsurf. The wool material is very dark charcoal, rough, with a slight sheen and a fibre bump.
- **Knit beanie**: a cap fitted to the skull by sampling the radial envelope. The rim is slanted to sit at the brows in front and pass above the ears, with a folded cuff. A knit rib/stitch **normal map is generated** in the script, so it exports.
- **Inner dark knit high-neck layer** that fills the coat's V, like the dark layers in the reference
- **Skin texture edits** painted into a copy of the diffuse in UV space (so they export): paler/greyer skin, dark stubble on the jaw, chin, upper lip and under the chin, darker tired under-eyes, and painted hollows under the cheekbones and at the temples
- **White eyes**: the whole eyeball, iris and pupil included, is off-white (0.80, 0.79, 0.76). Roughness 0.12, clear-coat 0.8 at roughness 0.02 for a wet highlight. Not emissive.
- **Hair edits**: removed hair that covered the face and the ears (ears fully exposed), tucked hair inside the beanie and collar, dropped hair hidden inside the coat
- **Skinning**: the coat, trim and inner layer get k-nearest (k=8) inverse-distance weights from clean body vertices (MPFB helper geometry excluded). The torso shell uses torso vertices and the sleeves use arm vertices. The beanie is 100 % on `head`.
- **Pose**: MPFB rest is already an A-pose (upper arm 42° from vertical). The forearms are straightened a little, so shoulder→wrist is **45.6°**. The fingers curl 10–16° per joint and the thumb a little.
- **Studio**: dark grey-blue cyclorama, one soft rectangular area key light from the character's right-front (cool 0.86/0.92/1.0), a dim grey-blue world, AgX Medium High Contrast. No fill or rim lights.

## Licences
- MakeHuman system assets: **CC0**. Use freely, including commercially, no attribution needed. MakeHuman treats MPFB-generated base mesh + target output as CC0.
- MPFB add-on: GPL-3 (the tool only, not the output). Blender: GPL (output is yours).
- Nothing was downloaded for this character. No CC-BY or paid assets were used.

## Limits / known issues
- The coat is a procedural shell, not a cloth simulation. The folds are displacement plus sine-wave hem folds. The shoulders are a bit square and the sleeve tops a little lumpy. It deforms fine for small poses, but big arm raises will stretch the shoulder area.
- In the renders the coat reads as dark charcoal on the lit side. The reference is darker and more wrinkled, with visible crosshatch-style wear.
- The illustration's hands-in-pockets pose was replaced by the requested A-pose. The pocket flaps are decorative.
- The procedural wool bump and roughness noise on the coat live only in Blender/Cycles. GLB/FBX get a flat dark base colour and roughness. The beanie knit normal map exports.
- GLB/FBX: the MPFB proxies are exported at base resolution (their Subdivision modifiers are render-only and were dropped on the export copy). Body parts hidden under the clothes are deleted by MPFB's mask bake. The "Icosphere" seen after a GLB import is only Blender's bone-display shape.
- Clear-coat on the eyes goes to glTF as KHR_materials_clearcoat. The FBX conversion is best-effort.
- The jeans texture has a light knee-wear patch that can show as a faint spot on the trousers.
- The face is realistic MakeHuman, not the illustration's stylised caricature. The nose is long and pointed and the cheeks hollow, but it's less extreme than the drawing.
