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
- gordo_diver_lamprey.tscn: instances gordo_diver.glb, with a BoneAttachment3D on **spine_02** (the belly bone, between the belt and the corselet) holding an instance of ../../creature/lamprey/lamprey.glb. The two GLBs stay separate meshes and separate rigs. Its AnimationPlayer autoplays **Idle**, so it squiggles. Not placed in a level.

## v4 (CEC, 10 Dec 2026, 1:14 PM PT)
CEC: "Give him a tank on his back, so the hose connected to his head, is connected to the air tank on his back. Attach the lamprey to his side, but in the front, near his belly, in front of his arm. Also, erase the blocks beneath his feet."
- **Air tank:** new separate mesh `air_tank`, brass with verdigris, on his back, weighted 100% to spine_03. 600 tris.
- **Hose:** rebuilt as a short hose from the helmet's rear fitting up and over to the tank valve. Still its own mesh, weighted along head, neck_01 and spine_03.
- **Boot soles:** the blocks under his feet were the thick rectangular lead soles in the boots mesh (not render plinths). They are now slim, rounded boot soles in leather colour.
- **Lamprey:** moved to the front-left of the belly, in front of his left arm, sucker pressed to the front-side of the belly, body curling down and forward. Instance scale 0.55 (was 0.45), still on spine_02.
- Source file: `/workspace/harbour-finish/act1-gordo-diver/gordo_diver_v4.glb` (v2 kept).

## v5 (17 Dec 2026): shoreline-roll animation + corselet/belt clipping pass
- gordo_diver.glb is now v5 (source `/workspace/harbour-finish/act1-gordo-diver/gordo_diver_v5.glb`). Same 12 meshes, 11,981 tris, 53-bone Human.rig_export.
- New clips: **ShorelineRoll** (4.0 s, Gordo on his back in the sand, rolling side to side +/-62 deg, kicking, flailing, head shaking as if yelling muffled) and **Idle** (3.0 s, standing, subtle breathing).
- Clipping fix: belt re-weighted to follow the suit (its sides no longer sink in), and the suit under the rigid corselet is weighted to spine_03 so it keeps its fit during spine twists.
- gordo_diver_lamprey.tscn unchanged: the lamprey stays on the BoneAttachment3D on spine_02 and rides along with both clips. The scene loads headless in Godot 4.7 and lists Idle and ShorelineRoll on the diver's AnimationPlayer.
- The clips import with loop mode off (glTF has no loop flag). Set them to loop in the AnimationPlayer or import settings when wiring the rescue. Nothing placed.

## v6 (18 Dec 2026): faceplate match to render_v2_faceplate
CEC: "This look specifically, is what I like," referring to render_v2_faceplate.png ("I can see his face/hat clearly through the helmet window!").
- gordo_diver.glb is now v6 (source `/workspace/harbour-finish/act1-gordo-diver/gordo_diver_v6.glb`; v5 kept). 12 meshes, 11,971 tris, same 53-bone rig.
- Faceplate only: Gordo's head and red top hat now use the v2 head/hat shape (from the v2 build that made render_v2_faceplate), so the hat sits on his head under the helmet and reads clearly through the front window. Nothing pokes out of the dome (checked in Idle and across ShorelineRoll).
- The hat uses the brighter v2 `GordoHat` material; the front glass uses the v2 clear settings (alpha 0.02, base colour 0.9/0.97/0.97).
- Unchanged from v5: suit, helmet, glass shape, tank, hose, belt, corselet, boots, gloves, bow tie, lamprey, and the Idle and ShorelineRoll clips (identical keyframes).
