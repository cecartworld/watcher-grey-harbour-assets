extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_pier_dressing.gd -- OUTDIR
## Four three-quarter stills, one per dressed pier, camera on the walk path.
func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var outdir := args[0] if args.size() > 0 else "/opt/cursor/artifacts"
	root.size = Vector2i(1280, 720)
	OS.set_environment("GH_SHIP_DEPART", "0")
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40:
		await process_frame
	var we := world.find_child("WorldEnvironment", true, false) as WorldEnvironment
	if we and we.environment:
		we.environment.fog_enabled = false
		we.environment.fog_density = 0.0
		if we.environment.volumetric_fog_enabled:
			we.environment.volumetric_fog_density = 0.0
	if world.main and world.main.get("bureau"):
		world.main.bureau.lunch_in = 9999.0
	world.place_player(Vector3(48.0, 0.2, 42.0))
	# Pier 2, three-quarter from the walk, toward the sloop.
	var a2 := GHPierShells.PIER2_A
	var b2 := GHPierShells.PIER2_B
	var side2 := GHPierShells.harbour_side(a2, b2)
	world.set_camera(GHPierShells.along(a2, b2, 0.14) + Vector3(0.0, 3.4, 0.0), GHPierShells.along(a2, b2, 0.48) + Vector3(0.0, 0.35, 0.0) + side2 * 3.2, 46.0)
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var pier2 := "%s/pier_dressing_pier2.png" % outdir
	root.get_texture().get_image().save_png(pier2)
	print("WROTE ", pier2)
	# Pier 4 walk, looking seaward at the T-head wheel. Deck is y 0 past the sea ramp.
	var deck_y := GHPierShells.pier4_deck_y(1.0)
	world.set_camera(Vector3(GHPierShells.PIER4_X - 1.6, deck_y + 3.8, 1.4), Vector3(GHPierShells.PIER4_WHEEL_C.x, 6.5, GHPierShells.PIER4_WHEEL_C.z + 2.0), 42.0)
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var pier4 := "%s/pier_dressing_pier4.png" % outdir
	root.get_texture().get_image().save_png(pier4)
	print("WROTE ", pier4)
	quit()
