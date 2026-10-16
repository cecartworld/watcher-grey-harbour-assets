extends SceneTree
## xvfb: godot --path game -s res://tests/preview_nobar.gd -- OUTDIR
## CEC 16 Oct: verb bar hidden (default) - Pier Library desk view + the beach main view, full frame.
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	var lib: Node3D = world.main.get_node("PierLibrary")
	var oc: Node3D = lib.find_child("OctopusLibrarian", true, false)
	var bz := lib.global_transform.basis.z.normalized(); var bx := lib.global_transform.basis.x.normalized()
	var op := oc.global_position
	world.place_player(op + bz * 2.5 + Vector3(0, 0.3, 0))
	for i in 120: await physics_frame
	await _shot(world, o + "/library_interior_2_nobar.png", op + bz * 1.1 - bx * 0.2 + Vector3(0, 0.25, 0), op + Vector3(0, -0.05, 0), 60.0)
	world.place_player(Vector3(36.5, 0.3, 36.0))
	for i in 60: await physics_frame
	await _shot(world, o + "/beach_nobar.png", Vector3(33, 9, 47.5), Vector3(36.5, 0, 32), 55.0)   # room_beach main camera
	print("[nobar] done")
	quit()
