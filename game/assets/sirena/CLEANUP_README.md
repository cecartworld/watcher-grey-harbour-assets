# Sirena – Tripo cleanup (Blender 4.5.14, headless)

Outputs (same coordinate frame for all three; drop body + buoy top at the same origin and they line up)
- sirena-lod0.glb – body 15,000 tris, skinned, 2K albedo/normal/ORM embedded (6.7 MB)
- sirena-lod1.glb – body 5,000 tris, same rig and textures (6.3 MB)
- sirena-buoy-top.glb – PSY-CORP buoy-top metal, UNRIGGED, separate meshes BuoyTop_LOD0 (3,000 tris) + BuoyTop_LOD1 (1,000 tris), own 1K albedo/normal/ORM (2.0 MB). Includes the riveted cylinder, back frame/rods, the ring behind her hair and the seat ledge under her tail (all one metal set in the Tripo mesh). Arthur builds the rest of the buoy.
- sirena-contact-sheet.png – front/side/back/3-4 (with buoy top) + tail-curl pose + arm pose, both LODs (Cycles, neutral grey)

Source: single 1.9M-tri island (body and metal fused). Staged decimate 1.9M→800k→300k (prep1.py) keeps RAM low; metal split at 300k by texture colour (copper/rust r>g, purple bandeau and green/hair excluded) + position (z rules for seat slab and above head) + 4-pass neighbour vote + small-cluster flip (prep2.py). Slots where the seat ledge passed through the tail were hole-filled (6 patches, UVs copied from neighbouring verts).
Scale: x2.45 → metres (pelvis-to-head-top 0.69 m, Selkie/1.70 m human proportions). Bbox body ≈ 1.39 m wide × 2.10 m tall in her reclined S-pose; buoy top reaches z 2.40. Faces −Y, +Z up, tail tip at z≈0.

Rig: 61 bones = the 53 Human.rig_export bones (names + hierarchy unchanged, copied from watcher-tripo.glb, read-only) + 8 tail bones.
- Rest pose = her Tripo pose (reclining, arms behind head). Spine/neck/head/clavicle/arm bones re-placed on landmarks from the ortho front view (depth = centre of mesh thickness), rolls rotated with each bone so local axes stay Watcher-like; fingers moved rigidly with each hand (x0.87) and their weights folded into hand_l/r (hands are hidden behind her head).
- Tail chain: tail_01 (parent pelvis, head at the hip point, not connected) → tail_02 … tail_08 (connected), following the tail centreline; tail_08 = fluke. Roll set so local Z faces front, tail curl ≈ rotation about the armature Y axis / local X. Added in rig.py with edit_bones.new(); to re-add to another copy of the skeleton, run the TAIL block in rig.py.
- Legs (thigh/calf/foot/ball _l/_r) are KEPT so shared animations still bind, but collapsed to 5 cm stubs inside the tail root with ZERO weights – leg tracks do nothing on her. Use_deform is True on all bones in the export.
Weights: Blender bone-heat auto weights; finger → hand fold; leg groups stripped; arm weights stripped from tail verts below the hips (0 needed after hole fill); smoothed, max 4 influences, normalised; 0 unweighted verts on both LODs.
Textures 2048²: albedo graded from Tripo 4K: chroma x0.45 overall, up to x0.62 on her greens so the seafoam tail/skin stays her identity read; slate-blue shadows/warm grey-brown lights; max luminance 0.67. Tail/skin green: source HSV(138°, 0.33, 0.56) → graded HSV(145°, 0.14, 0.40) = muted seafoam grey-green. Navy bandeau and dark teal hair keep their hue at low chroma. Normal blurred (σ3) + XY x0.6 to smooth fine creases (ink-outline specks). ORM: R=1, G=roughness (floor 0.6), B=metal (Tripo has ~0; buoy atlas floored to ~0.43).

Scripts (run order): prep1.py → (analyze.py, classify.py: diagnostics) → prep2.py → grade.py (system python3, PIL/scipy) → rig.py → render.py → sheet.py. qv.py = quick workbench views. Work files in work/ (sirena_300k.blend, sirena_lods.blend, sirena_rigged.blend, raw 4K textures).

Known issues
- Rest pose is arms-behind-head and reclined: shared Watcher animations will play relative to this pose, so upper-body clips authored from a T/A-pose will look off; a retarget (or a neutral-pose rest) is needed for anything beyond idle/head turns. Not tested with real animations in Godot.
- Arm fit is from ortho landmarks, not a joint solve; hands sit inside the hair/head volume, so big arm moves pull some hair/head verts (visible in the arm pose). A hair weight cleanup or separate hair bone would help.
- Seat-hole patches leave faint seam lines on the tail's belly side; a short rod stub (a few cm) above her head stayed on the body mesh.
- Body and buoy share one Tripo UV atlas, so each 2K/1K texture contains unused space for the other part.
- LOD1 fluke ribs and hair strands are faceted.
