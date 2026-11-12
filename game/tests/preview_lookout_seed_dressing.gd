extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_lookout_seed_dressing.gd -- OUTDIR
## One still of the Lookout seed dressing from the player stand.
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
	world.set_camera(eye, focus, 42.0)
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := o + "/lookout_seed_dressing.png"
	root.get_texture().get_image().save_png(path)
	print("SHOT ", path)
	print("EYE ", eye, " FOCUS ", focus, " FEATHER ", dress.get_meta("feather_source"))
	quit()
