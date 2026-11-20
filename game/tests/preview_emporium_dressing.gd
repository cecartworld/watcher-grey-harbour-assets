extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_emporium_dressing.gd -- OUTDIR
## Noon stills of the Emporium placeholder dressing and the candy lab.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(path)
	print("SHOT ", path, " ", img.get_width(), "x", img.get_height())

func _w(local: Vector3) -> Vector3:
	return GHGordoEmporium.local_to_world(local)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var o := "/tmp/emporium_preview" if args.is_empty() else String(args[0])
	DirAccess.make_dir_recursive_absolute(o)
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	var d := GHEmporiumDressing.attach(world)
	print("DRESSING ", d)
	world.place_player(Vector3(20.0, 0.4, 20.0))
	for i in 8: await physics_frame
	if world.main.get("day_night"):
		world.main.day_night.set_period("noon", true)
	for n in root.find_children("*", "CanvasLayer", true, false):
		(n as CanvasLayer).visible = false
	for i in 8: await process_frame
	# Standing in the front doorway, looking north over the counter.
	await _shot(world, o + "/01_shop_door.png", _w(Vector3(-0.1, 1.7, 0.45)), _w(Vector3(-0.15, 1.15, 3.8)), 62.0)
	# Across the counter: jars, register, back shelf.
	await _shot(world, o + "/02_shop_counter.png", _w(Vector3(0.15, 1.5, 1.7)), _w(Vector3(-0.55, 1.15, 3.85)), 42.0)
	# Lab from the doorway: cauldrons, marble table, taffy puller.
	await _shot(world, o + "/03_lab_overview.png", _w(Vector3(1.35, 1.72, 5.15)), _w(Vector3(-0.15, 0.55, 7.15)), 60.0)
	# Copper cauldrons and the green brew.
	await _shot(world, o + "/04_lab_cauldrons.png", _w(Vector3(-0.15, 1.45, 5.45)), _w(Vector3(-1.2, 0.4, 6.45)), 40.0)
	quit()
