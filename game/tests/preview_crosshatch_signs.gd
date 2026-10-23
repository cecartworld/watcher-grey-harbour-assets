extends SceneTree
## xvfb: godot --path game -s res://tests/preview_crosshatch_signs.gd -- OUTDIR
## CEC 22 Oct 9 PM: every readable sign / card / label close-up, noon + dark, before (c3761d8 hatch) / after (readable kept clean).
func _init() -> void: _run.call_deferred()
func _shot(world: Node3D, path: String, a: Array) -> void:
	world.set_camera(a[0], a[1], a[2])
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
func _run() -> void:
	var o: String = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(800, 450)
	var world: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(world)
	for i in 60: await process_frame
	var m: Node3D = world.main
	m.bureau.lunch_in = 9999.0
	world.place_player(Vector3(-20.0, 0.3, 2.0))
	for i in 30: await physics_frame
	var shots := {}   # name -> [eye, target, fov]
	var taken: Array[Vector3] = []
	var cand: Array = []
	for t in m.find_children("*", "GeometryInstance3D", true, false):
		var g := t as GeometryInstance3D
		if not g.is_visible_in_tree(): continue
		var path := String(m.get_path_to(g))
		if path.begins_with("Townsfolk") or path.contains("Victrola") or path.contains("RecordStack"): continue
		if g is Label3D or g is Sprite3D:
			cand.append([path, g.global_position, g.global_transform.basis.z.normalized(), 1.0])
		elif g is MeshInstance3D and GHCrosshatch._kind(g, m) != 0 and GHCrosshatch._readable(g, m):
			var bb: AABB = g.global_transform * (g as MeshInstance3D).get_aabb()
			var s := bb.size; var ax := Vector3(1, 0, 0) if s.x <= s.y and s.x <= s.z else (Vector3(0, 0, 1) if s.z <= s.y else Vector3(0, 1, 0))
			var c := bb.get_center(); var away := (c - Vector3(c.x, c.y, c.z) - ax)  # placeholder
			var side := ax if (c + ax).distance_to(Vector3(10, 0, 10)) < (c - ax).distance_to(Vector3(10, 0, 10)) else -ax
			cand.append([path, c, side, max(1.2, max(s.x, max(s.y, s.z)) * 1.1)])
	for c in cand:
		var p: Vector3 = c[1]
		var dup := false
		for q in taken: if q.distance_to(p) < 1.2: dup = true
		if dup: continue
		taken.append(p)
		var key := String(c[0]).replace("/", "_").replace("@", "").left(48)
		var d: float = c[3]
		shots[key] = [p + (c[2] as Vector3) * (1.1 * d + 0.4) + Vector3(0, 0.15, 0), p, 45.0]
		print("[signs] ", key, " <- ", c[0], " at ", p)
	# whole shop fronts from the quay (any sign baked into the town mesh shows here) + top-down card / flyer
	var lunch: Node3D = m.bureau.get_node_or_null("OutToLunchSign")
	if lunch: shots["BureauOfSand_OutToLunchSign_Text"] = [lunch.global_position + Vector3(0, 0.9, 0.0) + lunch.global_transform.basis.z.normalized() * 0.35, lunch.global_position + Vector3(0, 0.05, 0), 35.0]
	for k in shots.keys(): if String(k).begins_with("MeatClownFlyer"):
		var t: Vector3 = shots[k][1]; shots[k] = [t + Vector3(0.0, 0.9, 0.35), t, 35.0]
	shots["Facade_Times"] = [Vector3(9.5, 2.2, 20.0), Vector3(9.5, 2.4, 26.4), 55.0]
	shots["Facade_Arcade"] = [Vector3(-17.0, 2.2, 20.0), Vector3(-17.0, 2.4, 26.7), 55.0]
	shots["Baked_Times_sign"] = [Vector3(13.0, 3.6, 22.5), Vector3(13.0, 3.55, 26.1), 40.0]
	shots["Baked_QuayShop_sign"] = [Vector3(-26.4, 4.6, 22.0), Vector3(-26.4, 4.6, 25.6), 40.0]
	shots["Baked_West_sign"] = [Vector3(-41.6, 5.0, 0.3), Vector3(-42.0, 5.0, 3.85), 40.0]
	shots["Facade_Quay_wide"] = [Vector3(-4.0, 3.0, 14.0), Vector3(-4.0, 2.5, 27.0), 70.0]
	for period in ["noon", "dark"]:
		m.day_night.set_period(period, true)
		for i in 20: await process_frame
		for k in shots:
			GHCrosshatch.remove(m); GHCrosshatch.readable_exclusion = false; GHCrosshatch.apply(m)
			await _shot(world, "%s/%s_%s_before.png" % [o, k, period], shots[k])
			GHCrosshatch.remove(m); GHCrosshatch.readable_exclusion = true; GHCrosshatch.apply(m)
			await _shot(world, "%s/%s_%s_after.png" % [o, k, period], shots[k])
	quit()
