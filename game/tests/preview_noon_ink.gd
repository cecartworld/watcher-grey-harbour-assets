extends SceneTree
## xvfb: godot --path game -s res://tests/preview_noon_ink.gd -- OUTDIR
## CEC 1 Nov "Lighten the noon ink": noon before (0.52) / after (STRENGTH.noon) in the same view, plus a readable check:
## no Label3D/Sprite3D and no readable mesh carries the hatch overlay.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, a: Array) -> void:
	world.set_camera(a[0], a[1], a[2])
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _set_ink(m: Node3D, s: float) -> void:
	for sm in m.get_meta("crosshatch"): sm.set_shader_parameter("strength", s * float(sm.get_meta("mult")))
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	m.bureau.lunch_in = 9999.0
	m.day_night.set_period("noon", true)
	for i in 20: await process_frame
	var bad := 0
	var mats: Array = m.get_meta("crosshatch") if m.has_meta("crosshatch") else []
	for g in m.find_children("*", "GeometryInstance3D", true, false):
		if g.material_overlay in mats and (g is Label3D or g is Sprite3D or (g is MeshInstance3D and GHCrosshatch._readable(g, m))):
			bad += 1; print("[noon_ink] INKED READABLE ", m.get_path_to(g))
	print("[noon_ink] readable_inked=", bad, " noon_strength=", GHCrosshatch.STRENGTH.noon)
	var views := {"quay_times": [Vector3(9.5, 2.2, 20.0), Vector3(9.5, 2.4, 26.4), 55.0], "quay_wide": [Vector3(-4.0, 3.0, 14.0), Vector3(-4.0, 2.5, 27.0), 70.0]}
	for k in views:
		_set_ink(m, 0.52); await _shot(world, "%s/%s_before.png" % [o, k], views[k])
		_set_ink(m, GHCrosshatch.STRENGTH.noon); await _shot(world, "%s/%s_after.png" % [o, k], views[k])
	quit(1 if bad else 0)
