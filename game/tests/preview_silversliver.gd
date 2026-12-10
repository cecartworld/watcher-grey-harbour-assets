extends SceneTree
## xvfb: xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --path game -s res://tests/preview_silversliver.gd
## Optional: -- OUTDIR. One still through the coin telescope's empty-sky look, saucer forced visible.
func _init() -> void: _run.call_deferred()
func _shot(p: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(p)
	print("[silversliver] ", p)
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var o := args[0] if args.size() > 0 else "/opt/cursor/artifacts"
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	var lens: GHLens = world.main.get_node("Lens")
	world.main.day_night.set_period("morning", true)
	for i in 20: await process_frame
	# Not passing: the scope shows the empty cloud the saucer was placed in.
	lens.blimp_phase = GHLens.BLIMP_CROSS + 40.0
	var saucer := world.main.get_node("SilverSliverSaucer") as GHSilverSliverSaucer
	saucer.show_in_sky()
	for i in 10: await process_frame
	var f := func(): await lens.view_telescope("blimp")
	f.call()
	await create_timer(1.4).timeout
	DirAccess.make_dir_recursive_absolute(o)
	await _shot(o.path_join("silversliver_scope.png"))
	await create_timer(1.6).timeout
	quit()
