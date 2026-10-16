extends SceneTree
## xvfb capture: the player walks through the townsfolk; frames -> OUTDIR/f#####.jpg (follow cam).
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	for n in root.get_children():
		if n is CanvasLayer: n.visible = false
		for c in n.get_children(): if c is CanvasLayer: c.visible = false
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 120: await physics_frame
	var npcs: Array = world.main.get_node("Townsfolk").npcs.values()
	var pl: CharacterBody3D = world.player
	var best = npcs[0]
	for n in npcs:   # a walking townsperson
		if n.flat_velocity().length() > 0.3: best = n; break
	world.place_player(best.global_position + best.flat_velocity().normalized() * 5.0 + Vector3(0, 0.2, 0))
	for f in 360:
		if f % 60 == 0: world.walk_to(best.global_position - (pl.global_position - best.global_position).normalized() * 3.0)
		world.set_camera(pl.global_position + Vector3(0, 5.5, 6.5), pl.global_position + Vector3(0, 0.8, 0), 55.0)
		await physics_frame
		if f % 2 == 0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s/f%05d.jpg" % [out, f / 2], 0.85)
	quit()
