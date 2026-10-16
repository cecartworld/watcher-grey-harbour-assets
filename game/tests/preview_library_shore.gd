extends SceneTree
## xvfb: godot --path game -s res://tests/preview_library_shore.gd -- OUTDIR TAG [walkway]
## The Pier Library's sand spit joining the beach (GHLayoutV4.build_shore).
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	world.place_player(Vector3(30, 0.2, 28))
	world.set_camera(Vector3(34, 9, 32), Vector3(14, -1.2, 8), 55.0)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/library_shore_%s.png" % [a[0], a[1]])
	if a.size() > 2:
		world.place_player(Vector3(17.4, -1.0, 11.0))
		for i in 30: await physics_frame
		world.set_camera(Vector3(23.5, 0.6, 19.5), Vector3(13.5, -1.0, 6.5), 55.0)
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/library_shore_walkway.png" % a[0])
	quit()
