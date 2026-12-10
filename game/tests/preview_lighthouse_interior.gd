extends SceneTree
## Noon shots of GH_LHTower with the door layer hidden, then shown. Same camera both times.
## godot --rendering-driver opengl3 --path game -s res://tests/preview_lighthouse_interior.gd -- OUTDIR
const WIDE_EYE := Vector3(-126.0, 22.0, -138.0)
const WIDE_LOOK := Vector3(-156.0, 9.0, -186.0)
const DOOR_EYE := Vector3(-146.5, 8.6, -161.5)
const DOOR_LOOK := Vector3(-150.0, 7.6, -169.0)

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
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 18:
		await process_frame
	var dn = world.main.get("day_night")
	if dn:
		dn.set_period("noon", true)
	for i in 14:
		await process_frame
	var lh := world.main.get_node("Harbour/GH_LHTower") as MeshInstance3D
	var layer := world.main.get_node_or_null("LighthouseInterior") as Node3D
	_show_original(lh, layer, true)
	var before_wide := await _grab(world, WIDE_EYE, WIDE_LOOK, 40.0)
	var before_door := await _grab(world, DOOR_EYE, DOOR_LOOK, 36.0)
	_show_original(lh, layer, false)
	var after_wide := await _grab(world, WIDE_EYE, WIDE_LOOK, 40.0)
	var after_door := await _grab(world, DOOR_EYE, DOOR_LOOK, 36.0)
	before_wide.save_png(out.path_join("lighthouse_outside_before_wide.png"))
	before_door.save_png(out.path_join("lighthouse_outside_before_door.png"))
	after_wide.save_png(out.path_join("lighthouse_outside_after_wide.png"))
	after_door.save_png(out.path_join("lighthouse_outside_after_door.png"))
	_pair(before_wide, after_wide).save_png(out.path_join("lighthouse_outside_before_after_wide.png"))
	_pair(before_door, after_door).save_png(out.path_join("lighthouse_outside_before_after_door.png"))
	print("[shot] wide before ", _ink(before_wide), " after ", _ink(after_wide))
	print("[shot] door before ", _ink(before_door), " after ", _ink(after_door))
	var door: Node3D = world.main.get_node("InteriorDoorLighthouse")
	var stand: Vector3 = door.get("exterior_spawn")
	world.place_player(stand + Vector3(0, 0.3, 0))
	for i in 10:
		await physics_frame
	door.enter()
	for i in 240:
		await process_frame
		if door.inside and not door.busy:
			break
	for i in 25:
		await physics_frame
	await RenderingServer.frame_post_draw
	var inside := root.get_texture().get_image()
	inside.save_png(out.path_join("lighthouse_interior_entered.png"))
	print("[shot] interior ", _ink(inside), " player ", world.player.global_position)
	quit()

func _show_original(lh: MeshInstance3D, layer: Node3D, original: bool) -> void:
	lh.visible = original
	if layer:
		layer.visible = not original

func _grab(world: Node3D, eye: Vector3, look: Vector3, fov: float) -> Image:
	world.set_camera(eye, look, fov)
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _pair(a: Image, b: Image) -> Image:
	var aa := a.duplicate()
	var bb := b.duplicate()
	aa.convert(Image.FORMAT_RGBA8)
	bb.convert(Image.FORMAT_RGBA8)
	var out := Image.create(aa.get_width() * 2 + 8, aa.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Color(0.15, 0.16, 0.18, 1))
	out.blit_rect(aa, Rect2i(0, 0, aa.get_width(), aa.get_height()), Vector2i(0, 0))
	out.blit_rect(bb, Rect2i(0, 0, bb.get_width(), bb.get_height()), Vector2i(aa.get_width() + 8, 0))
	return out

func _ink(img: Image) -> String:
	if img == null or img.is_empty():
		return "empty"
	var acc := 0.0
	var n := 0
	for y in range(0, img.get_height(), 24):
		for x in range(0, img.get_width(), 24):
			acc += img.get_pixel(x, y).get_luminance()
			n += 1
	return "lum %.3f" % (acc / maxf(n, 1))
