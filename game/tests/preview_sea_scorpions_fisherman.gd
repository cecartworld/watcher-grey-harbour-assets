extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_sea_scorpions_fisherman.gd -- OUTDIR
## Real harbour: three-quarter, MiddlePier deck, side profile, hull texture.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(path)
	print("shot ", path, " ", img.get_width(), "x", img.get_height())

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var o := args[0] if args.size() > 0 else "/tmp/sea_scorpions_preview"
	DirAccess.make_dir_recursive_absolute(o)
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	for i in 12: await process_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var cur := root.get_node_or_null("Cursor")
	if cur:
		cur.set("visible", false)
	for i in 8: await process_frame
	var man := world.main.get_node("SeaScorpionsFisherman") as GHSeaScorpionsFisherman
	var chest: Vector3 = man.to_global(Vector3(0, 0.95, 0.05))
	print("PREVIEW canoe ", man.global_position, " water ", man.water_y, " clips ", man.clip_count)
	await _shot(world, o + "/01_three_quarter.png", man.to_global(Vector3(1.9, 1.35, 3.1)), chest, 42.0)
	await _shot(world, o + "/02_from_middle_pier.png", Vector3(-11.7, 1.65, -10.0), chest, 28.0)
	await _shot(world, o + "/03_side_profile.png", man.to_global(Vector3(5.2, 0.9, 0.05)), man.to_global(Vector3(0, 0.7, 0.0)), 32.0)
	await _shot(world, o + "/04_hull_texture.png", man.to_global(Vector3(0.72, 0.32, 0.55)), man.to_global(Vector3(0.05, 0.2, 0.55)), 24.0)
	quit()
