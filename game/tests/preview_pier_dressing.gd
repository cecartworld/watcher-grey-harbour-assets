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
	var slip := GHPierShells.PIER5_SLIP
	var shots := [
		["pier1", GHPierShells.PIER1_A, GHPierShells.PIER1_B, 0.14, 0.46],
		["pier2", GHPierShells.PIER2_A, GHPierShells.PIER2_B, 0.14, 0.48],
		["pier4", GHPierShells.PIER4_A, GHPierShells.PIER4_B, 0.16, 0.50],
	]
	for shot in shots:
		var a: Vector3 = shot[1]
		var b: Vector3 = shot[2]
		var side := GHPierShells.harbour_side(a, b)
		var cam: Vector3 = GHPierShells.along(a, b, shot[3]) + Vector3(0.0, 3.4, 0.0)
		var look: Vector3 = GHPierShells.along(a, b, shot[4]) + Vector3(0.0, 0.35, 0.0) + side * 3.2
		world.set_camera(cam, look, 46.0)
		for i in 14:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/pier_dressing_%s.png" % [outdir, shot[0]]
		root.get_texture().get_image().save_png(path)
		print("WROTE ", path)
	# On the slip, looking down the launch toward the west-side boats.
	var a5 := Vector3(slip.x, 0.0, 15.4)
	var b5 := Vector3(slip.x, 0.0, 5.2)
	var side5 := GHPierShells.harbour_side(a5, b5)
	var cam5 := GHPierShells.along(a5, b5, 0.10) + Vector3(0.0, 3.6, 0.0) + side5 * 0.35
	var look5 := GHPierShells.along(a5, b5, 0.62) + Vector3(0.0, 0.25, 0.0) - side5 * 2.4
	world.set_camera(cam5, look5, 50.0)
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	var pier5 := "%s/pier_dressing_pier5.png" % outdir
	root.get_texture().get_image().save_png(pier5)
	print("WROTE ", pier5)
	quit()
