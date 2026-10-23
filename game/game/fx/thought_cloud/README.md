# Thought Cloud Man: head effect (Watcher)

Only the effect lives here. Arthur owns the model, Inspira the bio and canon, Cornelius the voice and sound.
Everything is Godot-side and phone-light: one 28x14 sphere (~780 tris), unshaded, with no raymarching and no textures beyond the flipbook sheet.

| File | What it is |
|---|---|
| `thought_cloud.gd` (`GHThoughtCloud`) | Node3D head volume. API: `show_thought(id) -> bool`, `clear()`, `clear_now()`, `is_showing()`, signals `thought_formed(id)` and `thought_cleared()` |
| `thought_cloud.gdshader` | Murky grey/blue fog with scalloped lumps, pen hatching under the lumps, and a boiling ink contour. It also projects the flipbook as a view-facing movie that fades in from fog noise and dissolves back out |
| `thought_flipbooks.gd` (`GHThoughtFlipbooks`) | Sprite-sheet registry. Ships 3 **PLACEHOLDER** books, `placeholder_walk`, `placeholder_point` and `placeholder_boat` (4x2 sheets of 128 px, 8 fps, procedural, with a "PH" tag in each cell and no story content). Add real art with `GHThoughtFlipbooks.register(id, tex, cols, rows, frames, fps, loop)` (black ink on transparent) |
| `thought_eye_push_in.gd` (`GHThoughtEyePushIn`) | Optional halftone-eye push-in (~2.6 s). `enabled` toggles it. `play(camera, cloud)` starts it, and `skip()`, Esc, Enter or a click end it. It restores the camera and emits `finished(skipped)` |
| `halftone_eye.gdshader` | The halftone-dot staring eye overlay; the iris pulse is stepped |
| `thought_cloud_demo.tscn` | Placeholder head (sphere on a capsule). Keys: 1/2/3 show, C clear, E eye |

Boil timing: lines re-draw at `boil_fps` (10) and flipbook frames step at the book's fps (8), never smoothly, to match the crosshatch ink look.
For tests or captures, set `manual_step = true` and call `advance(dt)`.

## Attaching to Arthur's model (head bone)
```gdscript
var skel: Skeleton3D = model.find_child("Skeleton3D", true, false)
var att := BoneAttachment3D.new()
att.bone_name = "head"            # the head bone in Human.rig_export
skel.add_child(att)
var cloud := GHThoughtCloud.new()
cloud.radius = 0.5                # size of the cloud in metres
cloud.position = Vector3(0, 0.35, 0)  # lift it off the neck, in the bone's local space
att.add_child(cloud)
```
- If the Tripo model ships its own cloud-head mesh, either hide it and use this volume, or put the shader on that mesh (`mesh.material_override = cloud.material`). The projection centre is the mesh origin, so keep it at the cloud's middle.
- Giving him information: `cloud.show_thought(&"some_id")`. Calling it while another thought is showing dissolves the old one first.
- Eye moment: `var eye := GHThoughtEyePushIn.new(); add_child(eye); eye.play(camera, cloud); await eye.finished`. Block player input in the Popochiu cutscene or queue around the `await`. This node doesn't touch game state, and control returns in place, per the skippable-cutscene rule.
- Colours: `fog_light`, `fog_shadow` and `ink` are shader uniforms. They stay in the murky grey/blue slice (COLOR_THEORY_GUIDE rules 1 and 4) and read correctly in grayscale.

Test: `godot --headless --path game -s res://tests/test_thought_cloud.gd`. Capture: `capture_thought_cloud.gd -- OUTDIR` (xvfb).
