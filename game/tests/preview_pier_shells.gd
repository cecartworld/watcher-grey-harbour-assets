extends SceneTree
## xvfb: GH_SHIP_DEPART=0 godot --path game -s res://tests/preview_pier_shells.gd -- OUTDIR
## High overview of the pier shells (five_piers_high camera from preview_layout_v4). Stills only to the given dir.
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	var outdir := a[0] if a.size() > 0 else "/tmp"
	root.size = Vector2i(1280, 720)
	OS.set_environment("GH_SHIP_DEPART", "0")
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	# Fog down so the five piers read in the still.
	var we := world.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if we and we.environment:
		we.environment.fog_density = 0.001
		we.environment.fog_enabled = false
		if we.environment.volumetric_fog_enabled:
			we.environment.volumetric_fog_density = 0.0
	if world.main and world.main.get("bureau"):
		world.main.bureau.lunch_in = 9999.0
	world.place_player(Vector3(15.5, 0.2, 8.0))
	# Copy of preview_layout_v4 five_piers_high
	world.set_camera(Vector3(-15, 80, 55), Vector3(-25, 0, -15), 70.0)
	for i in 16: await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/pier_shells_five_piers_high.png" % outdir
	root.get_texture().get_image().save_png(path)
	print("WROTE ", path)
	quit()
