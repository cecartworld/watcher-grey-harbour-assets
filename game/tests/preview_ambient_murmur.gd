extends SceneTree
## xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/preview_ambient_murmur.gd -- OUTDIR
## A townsfolk pair and a Polyfork pair on the beach, with a gibberish subtitle.
func _init() -> void: _run.call_deferred()

func _shot(world: Node3D, path: String, pos: Vector3, at: Vector3, fov: float) -> void:
	world.set_camera(pos, at, fov)
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("SHOT ", path)

func _run() -> void:
	var o := "/opt/cursor/artifacts"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		o = args[0]
	DirAccess.make_dir_recursive_absolute(o)
	root.size = Vector2i(1280, 720)
	var g := root.get_node_or_null("Globals")
	if g: g.act = 1
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 20: await process_frame
	GHNpcHooks.attach(world)
	for i in 8: await process_frame
	world.main.day_night.set_period("noon", true)
	world.place_player(Vector3(48.0, 0.4, 18.0))
	var extras := world.main.get_node("PolyforkExtras_v1") as GHPolyforkExtras
	for walker in extras.walkers:
		walker.visible = false
	var folk = world.main.get_node("Townsfolk")
	# Net-shed meet is on the open sand. The bench meet now sits inside the band stage mesh.
	var a = folk.npcs["BoyCap"]
	var b = folk.npcs["GirlPinafore"]
	a.global_position = folk.stands["BoyCap"]
	b.global_position = folk.stands["GirlPinafore"]
	a.start_chat(b.global_position)
	b.start_chat(a.global_position)
	b.set_talking(true)
	var said: String = GHAmbientLife.line("GirlPinafore", 1)
	folk._say(b, said)
	folk.set_physics_process(false)
	for id in folk.npcs:
		folk.npcs[id].set_physics_process(false)
		if id != "GirlPinafore" and folk._subs.has(id):
			folk._subs[id].visible = false
	print("SUBTITLE ", said, " at ", b.global_position, " a ", a.global_position)
	for i in 4: await physics_frame
	var mid: Vector3 = (a.global_position + b.global_position) * 0.5
	await _shot(world, o + "/ambient_beach_townsfolk.png", mid + Vector3(-3.1, 1.7, 2.4), mid + Vector3(0, 1.05, 0), 38.0)
	await _shot(world, o + "/ambient_beach_townsfolk_close.png", mid + Vector3(-1.7, 1.25, 1.15), mid + Vector3(0, 1.15, 0), 34.0)
	folk.visible = false
	for walker in extras.walkers:
		walker.visible = true
		walker.set_process(false)
	extras.scrub(6.0)
	var wa := extras.get_node("fisherman_waders") as GHPolyforkPathFollow
	var wb := extras.get_node("hanga_roa") as GHPolyforkPathFollow
	if wa.state != GHPolyforkPathFollow.CHAT:
		wa._start_chat()
		wb._start_chat()
	print("WALKER ", wa.murmur, " ", wa.global_position, " ", wb.global_position, " chat ", wa.state)
	var wm: Vector3 = (wa.global_position + wb.global_position) * 0.5
	await _shot(world, o + "/ambient_beach_walkers.png", wm + Vector3(-2.6, 1.55, 2.2), wm + Vector3(0, 1.2, 0), 40.0)
	quit()
