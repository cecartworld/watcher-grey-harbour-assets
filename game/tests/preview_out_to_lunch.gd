extends SceneTree
## xvfb: godot --path game -s res://tests/preview_out_to_lunch.gd -- OUTDIR --lunch_in=0
## CEC 16 Oct: the tiny "Out To Lunch" card on the Bureau-Crabs' lunch bench, from the normal view, top-down and a crab close-up.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	if pos != Vector3.INF: world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	var b = world.main.bureau
	var s: Node3D = b.get_node("OutToLunchSign")
	var sp := s.global_position
	var f := s.global_transform.basis.z.normalized()
	world.place_player(sp + f * 2.0 - f.cross(Vector3.UP) * 2.0 + Vector3(0, 0.3, 0))
	for i in 90: await physics_frame
	await _shot(world, o + "/out_to_lunch_normal.png", sp + f * 1.6 + Vector3(0, 1.1, 0), sp + Vector3(0, 0.15, 0), 50.0)   # standing view, ~3 m off
	await _shot(world, o + "/out_to_lunch_top.png", sp + f * 0.3 + Vector3(0, 0.6, 0), sp + f * 0.05, 45.0)   # top-down over the lunch table
	var cp: Vector3 = b.crab_pos("BureauCrab_Nipper")
	await _shot(world, o + "/out_to_lunch_crab_closeup.png", sp + f * 0.4 + Vector3(0.02, 0.12, 0), sp + Vector3(0, -0.07, 0), 45.0)
	print("[out_to_lunch] done")
	quit()
