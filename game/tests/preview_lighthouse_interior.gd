extends SceneTree
## godot --rendering-driver opengl3 --path game -s res://tests/preview_lighthouse_interior.gd -- OUTDIR
## Outside door on GH_LHTower, then the keeper interior after enter().
func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var out := "/tmp"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280, 720)
	for n in root.get_children():
		if n is CanvasLayer:
			n.visible = false
		for c in n.get_children():
			if c is CanvasLayer:
				c.visible = false
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 20:
		await process_frame
	var door: Node3D = world.main.get_node("InteriorDoorLighthouse")
	var face: Vector3 = door.get("DOOR")
	var stand: Vector3 = door.get("exterior_spawn")
	world.place_player(stand + Vector3(0, 0.3, 0))
	for i in 20:
		await physics_frame
	var look := face + Vector3(0, 1.3, 0)
	world.set_camera(stand + Vector3(2.4, 2.2, 4.2), look, 48.0)
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var outside := root.get_texture().get_image()
	outside.save_png(out.path_join("lighthouse_door_outside.png"))
	print("[shot] outside ", outside.get_width(), "x", outside.get_height(), " ", _ink(outside))
	door.enter()
	for i in 240:
		await process_frame
		if door.inside and not door.busy:
			break
	for i in 30:
		await physics_frame
	await RenderingServer.frame_post_draw
	var inside := root.get_texture().get_image()
	inside.save_png(out.path_join("lighthouse_interior_entered.png"))
	print("[shot] inside ", inside.get_width(), "x", inside.get_height(), " ", _ink(inside), " player ", world.player.global_position)
	quit()

func _ink(img: Image) -> String:
	if img == null or img.is_empty():
		return "empty"
	var acc := 0.0
	var n := 0
	for y in range(0, img.get_height(), 16):
		for x in range(0, img.get_width(), 16):
			var c := img.get_pixel(x, y)
			acc += c.r + c.g + c.b
			n += 1
	return "mean %.3f" % (acc / maxf(n, 1) / 3.0)
