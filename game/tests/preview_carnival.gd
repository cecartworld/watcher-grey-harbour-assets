extends SceneTree
## xvfb: godot --path game -s res://tests/preview_carnival.gd -- OUTDIR
## CEC 23 Oct: roofs after the fit pass + MiddlePier carnival views (day, night, wide).
## The MiddlePier wheel was removed (CEC 2 Dec 2026); carnival-aimed shots now show the empty MiddlePier deck.
const ROOFS := {
	"14_roofs_after": [Vector3(-14.0, 14.0, 10.0), Vector3(-18.0, 6.0, 28.0), 55.0],
	"14_roofs_after_times": [Vector3(4.0, 10.5, 16.0), Vector3(8.0, 6.5, 29.0), 55.0],
}
const CARN := {
	"14_carnival_day": [Vector3(-4.5, 4.5, 4.0), Vector3(-12.5, 3.5, -20.0), 60.0, "noon"],
	"14_carnival_night": [Vector3(-4.5, 4.5, 4.0), Vector3(-12.5, 3.5, -20.0), 60.0, "dark"],
	"14_carnival_deck": [Vector3(-12.0, 1.7, 1.5), Vector3(-12.0, 1.8, -20.0), 65.0, "noon"],
	"14_wide": [Vector3(10.0, 18.0, 18.0), Vector3(-12.0, 3.0, -16.0), 60.0, "twilight"],
}
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, o: String, k: String, s: Array) -> void:
	world.set_camera(s[0], s[1], s[2])
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [o, k])
	print("[cp] ", k)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	world.main.day_night.set_period("noon", true)
	for i in 20: await process_frame
	for k in ROOFS: await _shot(world, o, k, ROOFS[k])
	await _shot(world, o, "14_carnival_pre_act3", [Vector3(-4.5, 4.5, 4.0), Vector3(-12.5, 3.5, -20.0), 60.0])
	world.apply_act(3)
	for i in 10: await process_frame
	for k in CARN:
		world.main.day_night.set_period(CARN[k][3], true)
		for i in 10: await process_frame
		await _shot(world, o, k, CARN[k])
	quit()
