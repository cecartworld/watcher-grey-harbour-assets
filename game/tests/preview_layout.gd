extends SceneTree
## xvfb: [GH_LAYOUT=0] GH_SIRENA=1 godot --path game -s res://tests/preview_layout.gd -- OUTDIR TAG
## CEC 16 Oct layout: lighthouse west, Bureau by the bench, three piers + booths, Library pier, buoy + Sirena, whale.
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	world.main.bureau.lunch_in = 9999.0
	world.place_player(Vector3(30, 0.2, 34))
	var shots := [
		["overview_west", Vector3(15, 32, 40), Vector3(-55, 4, -35), 62.0],
		["piers_overview", Vector3(22, 26, 48), Vector3(16, -1, 0), 68.0],
		["bureau_bench", Vector3(36.0, 1.5, 27.0), Vector3(38.4, 0.0, 30.8), 50.0],
		["bureau_close", Vector3(38.6, 0.8, 28.9), Vector3(39.3, 0.1, 30.6), 50.0],
		["library_pier", Vector3(41, 3.5, 8), Vector3(32.6, -0.8, 17), 55.0],
		["booths", Vector3(19, 30, 38), Vector3(19, 0, 10), 60.0],
		["buoy_sirena", Vector3(35.0, 1.2, -26.5), Vector3(37.0, 0.3, -32.0), 45.0],
		["lighthouse", Vector3(-18, 9, -12), Vector3(-48, 9, -44), 55.0],
	]
	for s in shots:
		world.set_camera(s[1], s[2], s[3])
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [a[0], s[0], a[1]])
	var wc = world.main.get("whale")
	if wc and wc.has_method("appear") and wc.appear([]):
		for i in 90: await process_frame
		var wn: Node3D = wc.get("whale")
		var wp := wn.global_position
		print("[preview] whale at ", wp, " dist to rig ", wp.distance_to(Vector3(2, -1.7, -236)))
		world.set_camera(Vector3(0, 4, -42), wp, 20.0)
		for i in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/whale_%s.png" % [a[0], a[1]])
	quit()
