# Great Gordo, Act 1 brass-helmet diver (assets only)

**CEC approved v2 in his own words: "YES I APPROVE!" (10 Dec 2026, 12:12 PM PT).** Assets only: nothing is placed in a scene, and there is no puzzle or gameplay hook-up.

## Files
- gordo_diver.glb: the diver (v2). 11 separate meshes, 10,973 tris. Built new in Blender (no Polyfork geometry, no Tripo credits).
- ../../creature/lamprey/lamprey.glb: the lamprey stand-in (Polyfork moray eel, recoloured and reshaped). Credit line is in ../../props/polyfork/LICENSES.md.

## Diver details
- **Head scale 1.6x.** Gordo's real head, cropped from the shop Gordo model, sits inside the helmet. (v1 used 2.0x; it was lowered so the hat fits and shows.)
- **Hat inside the helmet.** His red top hat is inside the brass helmet, on his head, visible through the front glass port. Nothing pokes out above the dome. The hat is its own mesh (gordo_diver_tophat), weighted 100% to head.
- **Glass pane is hideable.** gordo_diver_glass (front port and side ports, alpha about 0.02) is a separate mesh. Hide it for a fully open faceplate.
- **Rig:** the project's 53-bone Human.rig_export skeleton (same bone names as the Watcher), refitted to Gordo's stout shape. Separate meshes: suit, corselet, helmet, glass, belt, boots, gloves, hose, bow tie, head, hat.

## PROPOSED: shoreline-roll staging (not built, needs CEC's own yes)
Planned staging: the lamprey is latched onto Gordo's side while he rolls in the sand at the shoreline, kicking and yelling muffled.
- **Latch socket:** add a socket/empty on a spine or pelvis bone at the suit's side (belly/hip) so the eel rides with Gordo. The sucker disc is weighted to the eel's Head bone; latching means aligning the disc normal to the suit surface.
- **Corselet poke-through:** the corselet is rigid on spine_03 and the belt copies the suit weights, so at big twists during a roll they can poke through or clip the canvas suit. Check the roll range, or blend the corselet between spine_02 and spine_03.
- **Sand contact:** in a roll the belly, corselet rim, helmet and lead boot soles will intersect the sand; the back air hose will sweep through it. Needs a ground offset or sand-dent decal.
- **Rigs:** the eel has its own 23-bone rig, separate from Gordo's 53-bone rig. Its Idle/Swim clips can be reused for wriggling while latched.

## Attached scene
- gordo_diver_lamprey.tscn: instances gordo_diver.glb, with a BoneAttachment3D on **spine_02** (the belly bone, between the belt and the corselet) holding an instance of ../../creature/lamprey/lamprey.glb. The two GLBs stay separate meshes and separate rigs. The sucker disc is pressed to the left side of the belly, and the body trails down and back. The lamprey instance is scaled to 0.45 so its curled Idle pose stays clear of the suit, belt and corselet. Its AnimationPlayer autoplays **Idle**, so it squiggles. Not placed in a level.
