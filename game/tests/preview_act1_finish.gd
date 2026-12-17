extends SceneTree
## xvfb: godot --rendering-driver opengl3 --path game -s res://tests/preview_act1_finish.gd -- OUTDIR
## Contact-sheet sources: night beach (FishermanOilskin), Bureau east + crabs, journal, shoreline gull.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, eye: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(eye, at, fov)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(path)
	print("[act1-finish] ", path)

func _run() -> void:
	var a := OS.get_cmdline_user_args()
	var out := a[0] if a.size() > 0 else "/tmp/act1_finish"
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1280, 720)
	for n in root.get_children():
		if n is CanvasLayer: n.visible = false
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 50: await process_frame
	var gulls: Node = world.main.get_node_or_null("Gulls")
	if gulls and gulls.get("enabled") != null: gulls.set("enabled", false)
	world.main.day_night.set_period("dark", true)
	for i in 12: await process_frame
	var folk = world.main.get_node("Townsfolk")
	var amos = folk.npcs["FishermanOilskin"]
	amos.set_physics_process(false)
	amos.global_position = Vector3(45.25, -0.57, 28.9)
	world.place_player(Vector3(30, 0.2, 28))
	# journal: the beach prop if the art pass placed one, else the brown lump the room used to drop in
	var journal: Node3D = world.main.get_node_or_null("WaterloggedJournal")
	var journal_script := "res://game/props/waterlogged_journal.gd"
	if journal == null and ResourceLoader.exists(journal_script):
		journal = load(journal_script).place(world.main, Vector3(37.7, 0.03, 31.5), Vector3(18, 35, 0))
	elif journal == null:
		var lump := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(0.22, 0.05, 0.3)
		var m := StandardMaterial3D.new(); m.albedo_color = Color("#4a3426"); bm.material = m
		lump.mesh = bm
		lump.position = Vector3(37.7, 0.03, 31.5)
		lump.rotation_degrees = Vector3(18, 35, 0)
		world.main.add_child(lump)
		journal = lump
	for i in 6: await process_frame
	var b = world.main.bureau
	b.lunch_in = 9999.0
	var bp: Vector3 = b.global_position
	print("[act1-finish] bureau ", bp, " amos ", amos.global_position, " journal ", journal.global_position)
	await _shot(world, out + "/night_beach.png", Vector3(41.5, 3.6, 36.5), Vector3(44.2, 0.2, 27.5), 48.0)
	await _shot(world, out + "/night_figure.png", Vector3(47.4, 1.35, 30.6), Vector3(45.25, 0.55, 28.6), 36.0)
	await _shot(world, out + "/bureau_east.png", bp + Vector3(2.35, 1.15, 1.15), bp + Vector3(0.15, 0.38, 0.0), 42.0)
	b.peek_forced = 1
	b.set_peek(true)
	for i in 4: await process_frame
	var shown := 0
	for k in b.crabs:
		if shown >= 1: break
		var cp: Vector3 = b.crab_pos(k)
		print("[act1-finish] crab ", k, " ", cp)
		await _shot(world, "%s/crab_%s.png" % [out, String(k).trim_prefix("BureauCrab_").to_lower()], cp + Vector3(0.28, 0.55, 0.22), cp + Vector3(0, 0.02, 0), 36.0)
		shown += 1
	world.main.day_night.set_period("noon", true)
	for i in 8: await process_frame
	await _shot(world, out + "/journal.png", Vector3(38.15, 0.55, 32.15), Vector3(37.7, 0.05, 31.5), 26.0)
	await _shot(world, out + "/bureau_east_day.png", bp + Vector3(2.1, 0.95, 0.35), bp + Vector3(0.05, 0.32, 0.0), 40.0)
	var shore := world.main.get_node_or_null("ShoreRescue") as Node3D
	var sp: Vector3 = shore.global_position if shore else Vector3(42.2, -0.9, 21.4)
	print("[act1-finish] shore ", sp, " node ", shore != null)
	await _shot(world, out + "/shore_gull.png", sp + Vector3(1.35, 0.85, 1.15), sp + Vector3(0.1, 0.12, 0.0), 34.0)
	print("[act1-finish] done")
	quit()
