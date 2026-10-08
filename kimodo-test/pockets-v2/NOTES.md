# Watcher: coat pockets + hands-into-pockets motion (pockets-v2)

Done 2026-10-08. **Cost: $0.** Everything ran on the box plus NVIDIA's free official Kimodo HF Space (nvidia-kimodo.hf.space). No Runpod, no paid APIs.
I never wrote to the originals in `rig-walk/`, `polyfork-harbour/` or `3d-mpfb/`: `3d-mpfb/watcher-mpfb.blend` was opened read-only and saved as a new file here.

## 1. What changed on the coat (`model/watcher_pockets.blend`, `model/watcher_pockets_model.glb`)
Built by `scripts/build_pocket_model.py`. You can rerun it from the original file.
- **Position**: two pockets at hip height. Slit centre is at z = 1.05 m (pelvis head 1.03, crotch 0.95). They sit slightly forward of the side seams: the coat-surface normal is about 67° from the front on the left and about 74° on the right (side seam = 90°). This matches the slanted welts in `reference/watcher-turnaround-grid.jpg`, which shows the only pocket hint in the references.
- **Opening**: each slit is a slanted cut through the Coat mesh, 16 cm × 1.2 cm, top forward and bottom back, 22° off vertical. It was cut with bisect + delete, so UVs and skin weights are interpolated and the coat's Solidify modifier gives the slit a real fabric edge.
- **Welt**: each slit has a slim welt strip about 1.8 cm wide (overlapping the slit edge by 2 mm), standing 3 mm proud on the front lip. There are no flaps. **The old box pocket flaps were removed** from `CoatButtonsFlaps` (108 faces).
- **Depth**: a new object `CoatPocketBags` with near-black `PocketLining` material. Each bag is a lens-shaped pouch closed at the sides and bottom. It hangs 24 cm down and slightly forward from the slit, inside the coat, with a slot up to 3.4 cm thick. Near the mouth the lining stays in front of the trousers, so the slit never shows trousers. It shows dark lining instead.
- **Room for the hand**: a gentle ease bulge over each bag (up to 1.6 cm, smooth falloff). With it there are about 3.9–4.3 cm between the coat and the trousers at the bag centre. The coat's cloth-wrinkle displacement is masked around the slits (vertex group `WrinkleMask`) so the edges stay clean.
- **Rig/weights**: the MPFB game_engine rig is unchanged (no bones added). The bags and welts are skinned from the surrounding coat weights (about 0.55 thigh, 0.36 pelvis, 0.1 spine_01), so they follow the hips and coat. The coat-skirt re-weighting the Kimodo retarget always applies is baked in once, flagged `skirt_reweighted`. Non-pocket clips (pier_weary_walk, sidestep_dodge) retarget to exactly the same numbers on this model as before, and the slit only ever shows the lining.

## 2. Motion: phrasings tried (Kimodo, free Space). Full list with verdicts in `prompts.json`
| clip | prompt | result |
|---|---|---|
| **pockets_J (best)** | "a person slowly puts both hands deep in their pockets and slouches." (5 s) | relaxed start, hands slide in at about 2–3 s, slouched hold |
| pockets_G | "a person puts both hands in their pockets." (4 s) | clean approach and hold, but the arms are oddly raised at frame 1 |
| pockets_F | chained 2 + 2 + 3 s: stand / "slowly puts both hands into his coat pockets" / hold | longest hold, but the hands fumble at the belly first |
| pockets_A | your phrasing: "A man slowly slides both hands deep into his coat pockets and slouches." | messy: hands go in, wander to the front, then return late |
| B, C, D, E, H, I | variants with "coat", "front pockets", "feels cold", 3-segment chains | rejected (crossed arms, hands at the waist, broken timeline) |
| **walk_pockets_A (best walk)** | "A person walks forward slowly with both hands in the pockets, shoulders slumped and leaning slightly forward." (6 s) | hands in for the whole walk, 0.85 m/s, slumped |
| walk B–E | "...hands in his coat pockets", chained stand → insert → walk, etc. | rejected: hands behind the back, or never settled |

The word "coat" made Kimodo worse; it read it as behind the back or at the chest. Short phrasing in the style of its training captions ("a person ... their pockets") worked best.

## 3. Retarget + pocket IK (`scripts/retarget_pockets.py`)
This is the same retarget as `kimodo-test/scripts/retarget_kimodo.py`, plus a pass that only runs for clips whose name contains "pocket":
- An in-pocket weight b(f) per hand comes from the source: how close the hand is to where it settles. Each rise is turned into one smooth slide with no hovering.
- The pocket frame is skinned with the coat's own weights, so the target moves with the hips and thighs while walking.
- The wrist path goes from the retarget pose to an approach point 16 cm up and back from the slit, then slides **fingers-first, down and slightly forward** along the bag to about 4 cm under the coat surface. The wrist ends past the slit, hidden.
- Analytic 2-bone arm IK. The elbow pole blends toward **out/back**. The wrist is nudged so the forearm crosses the coat near the slit. Palm faces the thigh, fingers are tilted 20° toward the body, half the wrist twist goes into the forearm, and fingers relax 55% toward straight.
- **Slumped shoulders**: the clavicles drop up to 9° and roll forward 6°. Per frame, the amount is chosen, along with up to 4 cm of extra hand depth, to keep the **elbow near 135°**, then smoothed over time so nothing pops. Measured in-pocket elbow angles: pockets_J 133–140°, walk 128–144°.

## 4. Honest quality verdict
- **Hands hidden?** I ray-tested every hand and finger vertex against the coat and bags for every frame (`qa/pokethrough_*.json`):
  - pockets_J, pockets_G and pockets_F: **0% of hand vertices visible** on any in-pocket frame, both hands.
  - walk_pockets_A: the left hand is 0%. The right hand pokes out on 17 of 138 frames, at most 1.9% of its vertices (fingertips at full stride).
- **Where it falls short:**
  - The coat is rigid and has no cloth sim, so the slit cannot open around the wrist. The sleeve cuff and forearm pass into the coat surface at and just below the slit instead of pushing the fabric open. At preview distance this reads as "arm in pocket", but in close-up the cuff intersecting the coat edge is visible, especially on the right side. There is no visible pocket bulge from the hand beyond the static ease bulge.
  - The hand is clearly visible outside the coat while it approaches and enters, which is intended.
  - pockets_J's hands first reach back and down before coming forward into the pockets; that comes from Kimodo, not the IK.
- **Coat stretching** (`qa/coat_stretch.json`, base-mesh edges near the slits, armature only):
  - Standing insertion: up to 1.29× within 5 cm of the slits.
  - Walk: up to 1.45× at full stride.
  - These match the plain weary walk on the same model (1.45×), so the pockets add no new stretching. The slit just gapes slightly at full stride, the same skirt-skinning stretch the coat always had.
- Foot locking is unchanged from the earlier Kimodo test (labelled-contact slide 0.1–0.6 mm/frame).

## 5. Files
- Model: `model/watcher_pockets.blend` (pocket model, no animation), `model/watcher_pockets_model.glb` (rest pose, no animation), `model/pocket_frames.json`
- Retarget: `retarget/watcher_pockets_kimodo.blend` (actions pockets_J/G/F/A + walk_pockets_A), `retarget/retarget_report.json`, `retarget/retarget_report_iklog.json`
- Exports: `exports/glb/watcher_pockets_<clip>.glb` (full character + pockets + 1 clip) and `exports/fbx/watcher_pockets_<clip>_anim.fbx` (rig + clip), for pockets_J, pockets_G, pockets_F, walk_pockets_A
- Previews (Workbench, same look as before, coat at subdivision level 1 so the slits read):
  - **best: `previews/clips/pockets_J_close.mp4`** (wearer's left hip, 3/4), `pockets_J_closeR.mp4`, `pockets_J_full.mp4`, `walk_pockets_A_close.mp4`, `walk_pockets_A_full.mp4`, plus G/F/A full clips
  - Contact sheets: **`previews/contact_sheet_insertion_closeup.png`**, `previews/contact_sheet_pockets_v2.png` (all 5 clips), `previews/contact_sheet_walk_closeup.png`
- Old vs new: `comparison/sbs_old_vs_new_pockets_J.mp4`, `comparison/sbs_old_vs_new_walk_pockets_A.mp4`
- Raw Kimodo output for all 15 generations: `raw/*.npz|bvh|log.json`. Scripts: `scripts/`. `kimodo-test/prep/space/drive.py` gained an optional `KIMODO_OUT` env var; its default is unchanged.

## Not done / next
- The coat is still buttoned double-breasted, matching the turnaround. The video's open-front coat would be a separate change.
- Making the slit open around the wrist would need a cloth sim or two small helper bones. I avoided helper bones because they would change the game skeleton.
