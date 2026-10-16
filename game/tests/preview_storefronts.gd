extends SceneTree
## xvfb: [GH_STOREFRONTS=0] godot --path game -s res://tests/preview_storefronts.gd -- OUTDIR TAG
## Quay views walking up to the Times, the Arcade and the Tavern (before/after the storefront see-through).
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(1280, 720)
	for n in root.get_children():
		if n is CanvasLayer: n.visible = false
		for c in n.get_children(): if c is CanvasLayer: c.visible = false
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	for d in world.main.interior_doors:
		var dp: Vector3 = d.DOOR
		for dist in [7.0, 3.5]:
			world.place_player(dp + Vector3(-1.2, 0.1, -dist + 1.0))
			world.set_camera(dp + Vector3(1.0, 1.6, -dist - 1.0), dp + Vector3(0.6, 1.3, 2.5), 62.0)
			for i in 40: await process_frame
			await RenderingServer.frame_post_draw
			var tag := String(d.prefix).trim_prefix("INT_").to_lower()
			root.get_texture().get_image().save_png("%s/%s_%dm_%s.png" % [a[0], tag, int(dist), a[1]])
	quit()
