extends SceneTree
## xvfb: [GH_LAYOUT4=0] GH_SHIP_DEPART=0 godot --path game -s res://tests/preview_layout_v4.gd -- OUTDIR TAG
## CEC 16 Oct five-pier map (GHLayoutV4). "cec_view" is framed like reference/maps/cec-view-sketch-2026-10-16.jpg.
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
		["cec_view", Vector3(15, 32, 40), Vector3(-55, 4, -35), 62.0],
		["five_piers_high", Vector3(-10, 70, 60), Vector3(-30, 0, -20), 70.0],
		["building_pier_ship", Vector3(-5, 12, 18), Vector3(-30, 2, -20), 60.0],
		["cave_pier", Vector3(-48, 9, -16), Vector3(-72, 3, 1), 55.0],
		["lighthouse_spit", Vector3(-30, 25, 10), Vector3(-90, 4, -90), 55.0],
		["psycorp_horizon", Vector3(0, 6, 20), Vector3(-10, 20, -470), 30.0],
	]
	for s in shots:
		world.set_camera(s[1], s[2], s[3])
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [a[0], s[0], a[1]])
	quit()
