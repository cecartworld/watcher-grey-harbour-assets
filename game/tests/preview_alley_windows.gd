extends SceneTree
## xvfb: godot --path game -s res://tests/preview_alley_windows.gd -- OUTDIR TAG
## CEC 23 Oct "Check windows, then merge": one shot per GHCliffWindows building, noon + dark. TAG = off/on (GH_ALLEY_MOOD).
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; var tag: String = OS.get_cmdline_user_args()[1]
	root.size = Vector2i(1280, 720)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 30: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(world)
	for i in 20: await process_frame
	var m: Node3D = world.main
	var cw = m.get_node_or_null("CliffWindows")
	var am = m.get_node_or_null("AlleyMood")
	print("[win] tag ", tag, " windows node ", cw != null, " alley ", am != null)
	if cw == null: quit(); return
	var groups := {}
	for w in cw.windows:
		var b: String = String(w.building).replace("GH_COL_", "")
		if not groups.has(b): groups[b] = []
		groups[b].append(w)
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for b in groups:
			var c := Vector3.ZERO; var n := Vector3.ZERO
			for w in groups[b]: c += w.pos; n += w.normal
			c /= groups[b].size(); n = n.normalized()
			var span := 0.0
			for w in groups[b]: span = max(span, (w.pos - c).length())
			var cam: Vector3 = c + n * max(4.5, span * 1.6) + Vector3(0, 0.6, 0)
			world.set_camera(cam, c, 60.0)
			for i in 14: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s_%s_%s.png" % [o, b, period, tag])
			print("[win] %s %d windows centre %s normal %s" % [b, groups[b].size(), c, n])
	quit()
