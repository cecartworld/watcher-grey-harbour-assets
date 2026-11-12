extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_lookout_seed_dressing.gd -- OUTDIR
## Noon stills: the player stand, then a 3/4 view about 1.5 m out.
func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40:
		await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	for i in 16:
		await physics_frame
	world.place_player(Vector3(48.0, 0.2, 18.0))
	for i in 8:
		await physics_frame
	world.main.day_night.set_period("noon", true)
	for i in 8:
		await process_frame
	var feed := world.main.get_node("LookoutCrowFeeding") as GHLookoutCrowFeeding
	var dress := feed.get_node("ArthurSeedDressingAnchor/SeedDressing") as GHLookoutSeedDressing
	var perch: Node3D = dress.get_node("CrowPerch")
	var eye := Vector3(GHLookoutCrowFeeding.PLAYER_STAND.x, feed.global_position.y + 1.58, GHLookoutCrowFeeding.PLAYER_STAND.z)
	var focus := feed.global_position.lerp(perch.global_position, 0.42)
	focus.y = feed.global_position.y + 0.08
	await _shot(world, eye, focus, 42.0, o + "/lookout_seed_dressing.png")
	var mid := feed.global_position.lerp(perch.global_position, 0.55)
	mid.y = feed.global_position.y + 0.16
	# West of the spot. The east side is the lookout grass, which hides the dish.
	var eye3 := mid + Vector3(-1.05, 0.55, 0.85).normalized() * 1.5
	await _shot(world, eye3, mid, 36.0, o + "/lookout_seed_dressing_three_quarter.png")
	print("FEATHER ", dress.get_meta("feather_source"))
	quit()

func _shot(world: Node3D, eye: Vector3, focus: Vector3, fov: float, path: String) -> void:
	world.set_camera(eye, focus, fov)
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("SHOT ", path, " EYE ", eye, " FOCUS ", focus, " DIST ", eye.distance_to(focus))
