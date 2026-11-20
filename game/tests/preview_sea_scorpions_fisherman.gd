extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_sea_scorpions_fisherman.gd -- OUTDIR
## Three stills for CEC: close on the deck, from MiddlePier, wider ship.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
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
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	for i in 20: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for i in 12: await process_frame
	var man := world.main.get_node("SeaScorpionsFisherman") as Node3D
	var feet: Vector3 = man.global_position
	var fwd: Vector3 = man.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var chest := feet + Vector3(0, 1.35, 0)
	print("PREVIEW feet ", feet, " forward ", fwd)
	# On the deck, just above the gunwale, looking at his face and the lobsters.
	await _shot(world, o + "/01_deck_close.png", chest + fwd * 2.6 + Vector3(0, 0.85, 0), chest + Vector3(0, 0.05, 0), 32.0)
	# Where the Watcher stands on MiddlePier (deck y 0, eye about 1.65) looking across at the boat.
	var eye := Vector3(-11.35, 1.65, feet.z)
	await _shot(world, o + "/02_from_middle_pier.png", eye, chest, 38.0)
	# Whole barrel ship, him still readable on the deck.
	var wide_from := feet + Vector3(11.0, 7.5, 9.0)
	await _shot(world, o + "/03_ship_wide.png", wide_from, feet + Vector3(0, 1.2, 0), 42.0)
	quit()
