extends SceneTree
## xvfb-run -a -s "-screen 0 1600x1200x24" godot --path game -s res://tests/preview_sets_round1.gd -- OUTDIR [--bench]
## Brautigan sets Round 1 stills: Old Tobias's pail landward of the Pier 3 end bench spot (Act 2, he is hidden in Act 1),
## the Bureau lunch table with Thomasina and a Form 8 card, the Emporium door locked / open.
## Round 1b: the reused Pier 3 end bench is ON (Inspira's ruling); --bare shows the old bench-less end (GH_PIER3_END_BENCH=0).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("[preview_sets_round1] ", path)
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var o: String = args[0]
	var bare := args.has("--bare")
	DirAccess.make_dir_recursive_absolute(o)
	OS.set_environment("GH_SHIP_DEPART", "0")
	if bare: OS.set_environment("GH_PIER3_END_BENCH", "0")
	root.size = Vector2i(1280, 720)
	var g := root.get_node_or_null("Globals")
	if g: g.act = 2   # Old Tobias shows from Act 2
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 40: await process_frame
	GHNpcHooks.attach(world)
	for i in 20: await process_frame
	# 1. the pail
	var ot := world.main.find_child("OldTobiasBench", true, false) as Node3D
	var p := ot.global_position if ot else Vector3(0.64, 0, -38.8)
	world.place_player(p + Vector3(-0.6, 0.3, 9.0))   # well back, out of the stills
	for i in 30: await physics_frame
	await _shot(world, o + ("/r1_pail_no_bench.png" if bare else "/r1_pail_by_bench.png"), Vector3(-1.0, 1.9, p.z + 3.4), Vector3(0.9, 0.55, p.z - 1.3), 48.0)   # from the west walk: pail, then the bench at the east rail
	if bare:
		quit()
		return
	await _shot(world, o + "/r1_pail_closeup.png", p + Vector3(-0.9, 1.6, 2.2), p + Vector3(0, 0.75, 0), 40.0)
	# 2. lunch table + Thomasina + Form 8 card (Act 1 set)
	if g: g.act = 1
	for i in 10: await process_frame
	var lt := world.main.find_child("LunchTable", true, false) as GHBureauLunchTable
	var b: Node3D = world.main.bureau
	b.set("_lunch_t", -1.0); b.set("lunch_in", 999.0)
	lt.deliver("form8")
	Engine.time_scale = 6.0
	var n := 0
	while lt.state == "out" and n < 2000:
		await process_frame
		n += 1
	Engine.time_scale = 1.0
	var t := lt.table_world()
	var bk := (b.global_transform.basis * Vector3(0, 0, 1)).normalized()
	world.place_player(b.global_position + Vector3(-3.5, 0.3, 3.0))   # as preview_bureau_beach: out of the close-up frame
	for i in 30: await physics_frame
	var cpos := t - bk * 0.55 + Vector3(0.05, 0.32, 0)
	for gn in world.main.find_children("*", "GeometryInstance3D", true, false):
		var vi := gn as GeometryInstance3D
		if vi.is_visible_in_tree():
			var ab := vi.global_transform * vi.get_aabb()
			if ab.size.length() < 12 and ab.intersects(AABB(cpos.lerp(t, 0.4) - Vector3(0.12, 0.12, 0.12), Vector3(0.24, 0.24, 0.24))):
				print("[preview_sets_round1] in frame: ", vi.get_path())
	print("[preview_sets_round1] player ", world.player.global_position, " table ", t, " crab ", lt.crab_world())
	var tf := world.main.get_node_or_null("Townsfolk") as Node3D
	if tf: tf.visible = false   # preview only: a wandering townsperson stood in the close-up
	await _shot(world, o + "/r1_lunch_table.png", t - bk * 0.55 + Vector3(0.05, 0.32, 0), t + Vector3(0, -0.03, 0), 45.0)   # from the castle side (the sand side has the Watcher ghost in frame)
	if tf: tf.visible = true
	# 3/4. Emporium door, locked (Act 1, before P1.06) then open (pass granted)
	if g: g.act = 1
	GHHarbourPass.set_granted(false)
	for i in 40: await process_frame
	var d0 := GHGordoEmporium.local_to_world(Vector3(0, 1.05, 0))
	var eye := GHGordoEmporium.local_to_world(Vector3(1.2, 1.7, -5.0))
	world.place_player(GHGordoEmporium.local_to_world(Vector3(-1.4, 0.3, -2.6)))
	for i in 20: await physics_frame
	await _shot(world, o + "/r1_emporium_door_locked.png", eye, d0, 50.0)
	GHHarbourPass.set_granted(true)
	for i in 45: await process_frame
	await _shot(world, o + "/r1_emporium_door_open.png", eye, d0, 50.0)
	GHHarbourPass.set_granted(false)
	quit()
