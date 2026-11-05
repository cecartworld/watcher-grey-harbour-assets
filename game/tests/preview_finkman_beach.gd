extends SceneTree
## xvfb: godot --path game -s res://tests/preview_finkman_beach.gd -- OUTDIR
## Finkman Beach R1.01 tourist pitch — close + side-wide + booth-approach for CEC.
func _init() -> void: _run.call_deferred()
func _shot(w: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	w.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[finkman_beach] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 60: await process_frame
	GHNpcHooks.attach(w)
	for i in 20: await process_frame
	var fb: Node3D = w.main.get_node("FinkmanBeach")
	var c: Vector3 = fb.global_position + Vector3(0, 1.0, 0)
	var f: Vector3 = fb.global_transform.basis.z
	var r: Vector3 = fb.global_transform.basis.x
	w.place_player(fb.global_position + f * 2.4 + r * 0.6)
	for i in 15: await process_frame
	# Close (known-good from prior shoot)
	await _shot(w, o + "/finkman_beach_close.png", c + f * 2.8 - r * 0.7 + Vector3(0, 0.55, 0), c + Vector3(0, 0.35, 0), 48.0)
	# Side-wide: stay off the rock wall behind him
	await _shot(w, o + "/finkman_beach_wide.png", c + r * 4.2 + f * 2.0 + Vector3(0, 2.8, 0), c + Vector3(0, 0.4, 0), 55.0)
	# From near the beach booth looking toward his pitch
	var booth: Vector3 = GHBoothHelpline.BEACH_BOOTH + Vector3(0, 2.8, 0)
	await _shot(w, o + "/finkman_beach_from_booth.png", booth + Vector3(1.5, 0.4, 2.5), c, 52.0)
	# Elevated sand overview (Archives beach mood)
	await _shot(w, o + "/finkman_beach_overview.png", fb.global_position + Vector3(-4.5, 6.5, 5.5), c, 50.0)
	quit()
