extends SceneTree
## xvfb: godot --path game --rendering-driver opengl3 -s res://tests/preview_great_gordo.gd -- OUTDIR
func _init() -> void: _run.call_deferred()

## Rot 180 about Y: local +Z (the false front) becomes world -Z.
func _w(p: Vector3, lx: float, ly: float, lz: float) -> Vector3:
	return Vector3(p.x - lx, p.y + ly, p.z - lz)

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("SHOT ", path)

func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	var g := world.main.get_node("GreatGordo_v1") as GHGreatGordo
	print("GORDO placed=", g.placed, " skipped=", g.skipped)
	world.place_player(Vector3(48.0, 0.2, 18.0))
	for i in 12: await physics_frame
	var p: Vector3 = g.placed[0].pos if g.placed.size() else Vector3(-30.0, 0.0, 21.6)
	# Shell rot 180: local (lx, ly, lz) -> world (p.x - lx, p.y + ly, p.z - lz). Front is local +Z.
	world.main.day_night.set_period("twilight", true)
	for i in 6: await process_frame
	await _shot(world, o + "/01_exterior_twilight.png", _w(p, 0.2, 3.4, 11.5), _w(p, 0.0, 2.6, 0.4), 42.0)
	await _shot(world, o + "/02_facade_sign.png", _w(p, 0.0, 3.6, 6.6), _w(p, 0.0, 4.15, 2.05), 32.0)
	await _shot(world, o + "/03_interior_door.png", _w(p, 0.15, 1.55, 3.35), _w(p, 0.0, 1.35, -1.4), 52.0)
	await _shot(world, o + "/04_interior_jars.png", _w(p, -0.7, 1.7, 0.6), _w(p, 0.5, 1.35, -2.4), 48.0)
	world.main.day_night.set_period("noon", true)
	for i in 6: await process_frame
	await _shot(world, o + "/05_exterior_noon.png", _w(p, 6.5, 2.5, 8.2), _w(p, 0.0, 2.2, 0.5), 42.0)
	await _shot(world, o + "/06_row_context.png", _w(p, 12.0, 5.2, 9.0), _w(p, -1.0, 2.0, 0.0), 55.0)
	quit()
