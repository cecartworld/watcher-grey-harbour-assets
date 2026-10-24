extends SceneTree
## xvfb: godot --path game -s res://tests/preview_world_detail.gd -- OUTDIR
## CEC 23 Oct: stills of world detail pass 1 (rooftops, piers, alley/woods edge, wide).
const SHOTS := {
	"13_rooftops": [Vector3(-14.0, 14.0, 10.0), Vector3(-18.0, 6.0, 28.0), 55.0],
	"13_rooftops_times": [Vector3(4.0, 10.5, 16.0), Vector3(8.0, 6.5, 29.0), 55.0],
	"13_piers": [Vector3(3.2, 2.4, 16.0), Vector3(0.0, 0.2, -12.0), 60.0],
	"13_alley_woods_edge": [Vector3(-44.0, 9.0, 22.0), Vector3(-60.0, 1.0, 40.0), 60.0],
	"13_wide": [Vector3(-2.0, 24.0, -16.0), Vector3(-10.0, 2.0, 30.0), 60.0],
}
func _init() -> void: _run.call_deferred()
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
	for k in SHOTS:
		var s: Array = SHOTS[k]
		world.set_camera(s[0], s[1], s[2])
		for i in 14: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [o, k])
		print("[wd] ", k)
	quit()
