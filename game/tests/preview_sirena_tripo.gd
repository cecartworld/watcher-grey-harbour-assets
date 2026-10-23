extends SceneTree
## xvfb: godot --path game -s res://tests/preview_sirena_tripo.gd -- OUTDIR
## Standalone Sirena Tripo preview (harbour-finish-sirena-tripo). main.tscn untouched: body + PSY-CORP buoy top are
## instanced at runtime at the same origin, floating on the water ~6 m east of layout_v4's BUOY4, shot noon + dark.
## The rest of the buoy is NOT built yet (Arthur, later).
const BODY := "res://assets/sirena/sirena-tripo.glb"
const TOP := "res://assets/sirena/sirena-buoy-top.glb"
const SPOT := Vector3(24.0, -2.05, -70.0)   # water y ~ -1.85 there; tail tip just under the surface
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	var grp := Node3D.new(); m.add_child(grp); grp.global_position = SPOT
	grp.add_child(load(BODY).instantiate()); grp.add_child(load(TOP).instantiate())
	for n in grp.find_children("BuoyTop_LOD1*", "", true, false): n.visible = false
	var fwd := Vector3(0, 0, 1)   # glTF front (+Z) faces the shore/pier side
	var side := Vector3(1, 0, 0)
	var c := SPOT + Vector3(0, 1.2, 0)
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		await _shot(world, "%s/%s_front.png" % [o, period], c + fwd * 5.0 + Vector3(0, 0.6, 0), c, 40.0)
		await _shot(world, "%s/%s_34.png" % [o, period], c + (fwd + side).normalized() * 5.0 + Vector3(0, 0.6, 0), c, 40.0)
		await _shot(world, "%s/%s_back.png" % [o, period], c - fwd * 5.0 + Vector3(0, 0.6, 0), c, 40.0)
		await _shot(world, "%s/%s_face.png" % [o, period], c + Vector3(0, 0.7, 0) + fwd * 1.8, c + Vector3(0, 0.6, 0), 35.0)
		await _shot(world, "%s/%s_wide.png" % [o, period], c + fwd * 14.0 - side * 4.0 + Vector3(0, 2.0, 0), c, 50.0)
	quit()
