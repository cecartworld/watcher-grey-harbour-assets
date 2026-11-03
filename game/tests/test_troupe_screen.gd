extends SceneTree
## Headless: godot --path game -s res://tests/test_troupe_screen.gd
## CEC 23 Oct: forest screen between the Tin-Pan Troupe camp and Vane's red stilt shack - neither can see the other
## until the later reveal - while the shoreline route and the cliff-path foot stay walkable.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20: await process_frame
	GHLiefStand.store_override = {}
	GHNpcHooks.attach(w)
	await physics_frame
	var c := w.main.get_node_or_null("TroupeCamp") as GHTroupeCamp
	ok(c != null, "TroupeCamp attached")
	if c == null: quit(1); return
	ok(c.screen_trees.size() >= 40 and c.screen_bushes.size() >= 10, "screen built (%d pines, %d bushes)" % [c.screen_trees.size(), c.screen_bushes.size()])
	for nm in ["ScreenPinesMM", "ScreenTrunksMM", "ScreenUndergrowthMM"]:
		var m := c.get_node_or_null(nm) as MultiMeshInstance3D
		ok(m != null and m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, nm + " MultiMesh, no shadow")
	ok(c.instance_count() < 1500, "camp + screen phone-light (%d instances)" % c.instance_count())
	var col := c.get_node_or_null("ScreenCol") as StaticBody3D
	ok(col != null and c.screen_col_boxes >= 20 and c.screen_col_boxes <= 300, "screen is solid: ScreenCol with %d merged box strips" % c.screen_col_boxes)
	ok(c.colliders == (3 if GHTroupeCamp.OLD_STAGE_ENABLED else 2), "camp colliders (fire ring, screen body; old stage off since CEC t288u)")
	var shed := GHCliffWindows.body_aabb(w.find_children("GH_COL_CoalShed", "StaticBody3D", true, false)[0])
	var p := w.main.get_node("PropDressing") as GHPropDressing
	var radio: Vector3 = p.placed.filter(func(x): return x.name == "radio_crate")[0].pos
	var shack_pts := [radio + Vector3(0, 0.3, 0)]
	for fx in [0.0, 0.5, 1.0]:
		for fz in [0.0, 0.5, 1.0]:
			for fy in [0.15, 0.5, 0.85]:
				shack_pts.append(shed.position + shed.size * Vector3(fx, fy, fz))
	var camp_pts := [c.fire_pos, c.stage_pos, Vector3(51, -1.0, 25), Vector3(49.6, -1.1, 23.0), Vector3(48.5, -1.0, 27.5)] + c.seats
	var sp0 := w.get_world_3d().direct_space_state
	var shed_body = w.find_children("GH_COL_CoalShed", "StaticBody3D", true, false)[0]
	# a sightline is hidden if >= 1.5 m of screen foliage covers it, or solid scenery (ground, buildings) already does
	var depth := func(a: Vector3, b: Vector3) -> float:
		var q := PhysicsRayQueryParameters3D.create(a, b); q.exclude = [shed_body.get_rid(), col.get_rid()]
		var hit := sp0.intersect_ray(q)
		if hit and hit.position.distance_to(b) > 0.6: return 99.0
		return c.screen_depth(a, b)
	var worst := 99.0; var n := 0
	for a in camp_pts:
		for eye in [1.0, 1.7, 2.6]:
			for b in shack_pts:
				var d: float = depth.call(a + Vector3(0, eye, 0), b)
				worst = minf(worst, d); n += 1
				if d < 1.5: ok(false, "sightline camp %s eye %.1f -> shack %s only %.1f m foliage" % [a, eye, b, d])
	ok(worst >= 1.5, "all %d camp->shack sightlines pass >= 1.5 m of foliage (worst %.1f m)" % [n, worst])
	# reverse: from the shack porch (eye 1.7) toward the coach, fire, stage
	var worst2 := 99.0
	for b in shack_pts:
		for a in camp_pts:
			worst2 = minf(worst2, depth.call(Vector3(b.x, shed.position.y + 1.7, b.z), a + Vector3(0, 1.2, 0)))
	ok(worst2 >= 1.5, "shack->camp sightlines blocked too (worst %.1f m)" % worst2)
	# dogleg shoreline route: walk it with the real player capsule (CharacterBody3D autopilot)
	var route := [Vector3(32.5, 0, 17.5), Vector3(34.6, 0, 14.3), Vector3(37.0, 0, 14.3), Vector3(37.0, 0, 17.0), Vector3(37.0, 0, 20.0), Vector3(38.6, 0, 22.8), Vector3(43.5, 0, 22.8), Vector3(45.8, 0, 26.0)]
	var start := Vector3(29, 0, 17)
	var walk := func(pts: Array, from: Vector3) -> bool:
		w.place_player(from + Vector3(0, 0.3, 0))
		for i in 5: await physics_frame
		for t in pts:
			w.walk_to(t)
			var k := 0
			while w.target != Vector3.INF and k < 900:
				await physics_frame; k += 1
			var pp: Vector3 = w.player.global_position
			if Vector2(pp.x - t.x, pp.z - t.z).length() > 0.7:
				print("  stuck at %s heading %s (frames %d)" % [pp, t, k]); w.walk_to(pp); return false
		return true
	ok(await walk.call(route, start), "shack side -> Troupe camp walkable round the dogleg (capsule r 0.28)")
	var back := route.duplicate(); back.reverse()
	ok(await walk.call(back.slice(1) + [start], route[-1]), "camp -> shack side walkable (no trap)")
	ok(await walk.call([Vector3(37.4, 0, 30.9)], Vector3(31, 0, 31)), "Bureau of Sand reachable from the shack side lane")
	ok(await walk.call([Vector3(35.5, 0, 45.5)], Vector3(30, 0, 40)), "cliff-path foot (35.5, 46.5) reachable")
	ok(not await walk.call([Vector3(46, 0, 19)], Vector3(33, 0, 19)), "straight shoreline beeline is blocked by the wing")
	ok(not await walk.call([Vector3(46, 0, 36)], Vector3(32, 0, 36)), "can't walk straight through the screen")
	w.walk_to(w.player.global_position)
	# sightlines from the route at eye height: the shack-side legs never see the camp, no leg sees the shack
	var pts_on := func(a: int, b: int) -> Array:
		var o := []
		for i in range(a, b):
			for f in 6: o.append(route[i].lerp(route[i + 1], f / 6.0))
		return o
	var ground := func(v: Vector3) -> Vector3:
		var g := sp0.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(v.x, 40, v.z), Vector3(v.x, -8, v.z), 0xFFFFFFFF, [w.player.get_rid(), col.get_rid()]))
		return g.position if g else v
	var bad := 0; var m := 0
	for v in pts_on.call(0, 3) + [route[3]]:
		var e: Vector3 = ground.call(v) + Vector3(0, 1.7, 0)
		for a in camp_pts:
			m += 1
			if depth.call(e, a + Vector3(0, 1.2, 0)) < 1.0: bad += 1; print("  path %s sees camp %s" % [v, a])
	ok(bad == 0, "shack-side legs of the path: %d eye-height sightlines to the camp all blocked" % m)
	bad = 0; m = 0
	for v in pts_on.call(0, route.size() - 1):
		var e: Vector3 = ground.call(v) + Vector3(0, 1.7, 0)
		if v.x < 33.0: continue   # open beach well west of the screen: the shack is home ground
		for b in shack_pts:
			m += 1
			if depth.call(e, b) < 1.0: bad += 1; print("  path %s sees shack %s" % [v, b])
	ok(bad == 0, "camp-side legs + corridor: %d eye-height sightlines to Vane's shack all blocked" % m)
	ok(c.screen_trees.filter(func(t): return Vector2(t[0].x, t[0].z).distance_to(Vector2(35.5, 46.5)) < 2.0).is_empty(), "cliff-path foot left clear")
	ok(c.screen_trees.all(func(t): return t[0].x > 30.0 and t[0].x < 42.5), "screen sits between the shack and the camp")
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)
