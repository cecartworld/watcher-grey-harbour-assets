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
		["five_piers_high", Vector3(-15, 80, 55), Vector3(-25, 0, -15), 70.0],
		["boardwalk", Vector3(20, 9, 14), Vector3(-25, 0, 0), 60.0],
		["building_pier_ship", Vector3(-22, 12, 12), Vector3(-52, 2, -38), 60.0],
		["cave_pier", Vector3(-40, 7, 14), Vector3(-72, 3, 1), 55.0],
		["lighthouse_spit", Vector3(-60, 35, 10), Vector3(-140, 4, -160), 55.0],
		["psycorp_horizon", Vector3(0, 6, 20), Vector3(-10, 20, -470), 30.0],
		["bureau_top", Vector3(39.4, 2.3, 31.3), Vector3(39.3, -0.3, 30.6), 45.0],
		["library_under", Vector3(11.0, -0.5, 15.5), Vector3(11.0, -0.9, 7.2), 55.0],
	]
	for s in shots:
		world.set_camera(s[1], s[2], s[3])
		for i in 12: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [a[0], s[0], a[1]])
	quit()
