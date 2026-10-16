extends SceneTree
## xvfb: godot --path game -s res://tests/preview_library_reveal.gd -- OUTDIR
## Pier Library reveal on approach (GHPierLibrary): 15 m (hidden), 6 m (fading in), 2 m (revealed).
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var lib := world.main.get_node("PierLibrary") as GHPierLibrary
	var eye := Node3D.new(); world.main.add_child(eye)
	lib.player = eye                     # the reveal follows this stand-in at the camera spot
	var lp := lib.global_position
	for d in [15.0, 6.0, 2.0]:
		var cp := lp + Vector3(d * 0.94, (0.6 if d > 3.0 else -0.55), d * 0.34)
		eye.global_position = cp
		world.set_camera(cp, lp + Vector3(0, -1.0, 0), 50.0 if d > 3.0 else 60.0)
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/library_reveal_%dm.png" % [a[0], int(d)])
		print("[reveal] %.0f m -> %.2f" % [d, lib.reveal])
	quit()
