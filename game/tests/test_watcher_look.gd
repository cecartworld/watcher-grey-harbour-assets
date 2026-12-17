extends SceneTree
## Headless: Watcher v2 look on the demo world's Watcher: 1.905 m, styled surfaces, rig + Kimodo walk intact.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m); if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 5: await process_frame
	var w: Node3D = world.main.get_node("Watcher")
	ok(w.has_meta("look_v2"), "v2 look applied to the pier Watcher")
	ok(absf(GHWatcherLook.height_of(w) - 1.905) < 0.0005, "height %.4f m (6'3\")" % GHWatcherLook.height_of(w))
	var styled := 0
	var mis := w.find_children("*", "MeshInstance3D", true, false)
	for mi in mis:
		for i in mi.mesh.get_surface_count():
			if mi.get_surface_override_material(i) is ShaderMaterial: styled += 1
	ok(styled >= (1 if w.find_child("WatcherTripo*", true, false) else 9), "inked grey materials on %d surfaces" % styled)
	var sk: Skeleton3D = w.find_child("Skeleton3D", true, false)
	ok(sk != null and sk.get_bone_count() == 47 and sk.find_bone("coat_0_0") >= 0, "47-bone coat rig intact")
	world.apply_act(3)
	ok(world._anim.has_animation("Watcher_Walk_Kimodo") and w.has_meta("look_v2") and absf(GHWatcherLook.height_of(w) - 1.905) < 0.0005, "Act 3 body keeps look, height and Kimodo walk")
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)
