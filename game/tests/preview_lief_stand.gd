extends SceneTree
## xvfb: godot --path game -s res://tests/preview_lief_stand.gd -- OUTDIR
## CS.19: Professor Pages' Liquid Lief stand on the Market deck (wide + close, with an Echo mutter showing).
func _init() -> void: _run.call_deferred()
func _shot(w: Node3D, path: String, pos: Vector3, at: Vector3, fov := 50.0) -> void:
	w.set_camera(pos, at, fov)
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[lief_stand] ", path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	GHLiefStand.store_override = {}
	GHLiefStand.set_flag(GHLiefStand.FLAG_SCOPE)   # CEC 22 Oct canon: stand only after the telescope sighting
	GHOldManCover.store_override = {"old_man_cover_cutscene": true}
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 60: await process_frame
	var s := GHLiefStand.attach(w)
	var f := s.global_transform.basis.z
	var r := s.global_transform.basis.x
	w.place_player(s.global_position + f * 2.2 + r * 0.8)
	for i in 20: await process_frame
	var c := s.global_position + Vector3(0, 0.9, 0)
	await _shot(w, o + "/pages_lief_stand_wide.png", c + f * 4.2 + Vector3(0, 3.2, 0), c - f * 0.8, 60.0)
	s.mutter()
	await _shot(w, o + "/pages_lief_stand_close.png", c + f * 2.6 - r * 0.9 + Vector3(0, 0.6, 0), c + Vector3(0, 0.2, 0) - f * 0.6, 55.0)
	quit()
