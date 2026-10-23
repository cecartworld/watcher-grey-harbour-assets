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
	ok(c.colliders == 2, "screen adds no colliders (can't trap the player)")
	var shed := GHCliffWindows.body_aabb(w.find_children("GH_COL_CoalShed", "StaticBody3D", true, false)[0])
	var p := w.main.get_node("PropDressing") as GHPropDressing
	var radio: Vector3 = p.placed.filter(func(x): return x.name == "vane_radio")[0].pos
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
		var q := PhysicsRayQueryParameters3D.create(a, b); q.exclude = [shed_body.get_rid()]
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
	# shoreline route stays open: no screen foliage on the wet-sand strip, floor is walkable land
	var sp := w.get_world_3d().direct_space_state
	var path_ok := true
	for x in range(30, 46):
		for z in [21.5, 23.0, 24.5]:
			var g := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 40, z), Vector3(x, -8, z)))
			if z == 23.0 and (not g or String(g.collider.name) != "GH_COL_Land"): path_ok = false   # one continuous open lane (net rack/booth/driftwood sit either side)
			for t in c.screen_trees + c.screen_bushes:
				if Vector2(t[0].x, t[0].z).distance_to(Vector2(x, z)) < 1.2: path_ok = false
	ok(path_ok, "shoreline route open: lane z 23 is bare land x 30-46, no screen foliage z 21.5-24.5")
	ok(c.screen_trees.filter(func(t): return Vector2(t[0].x, t[0].z).distance_to(Vector2(35.5, 46.5)) < 2.0).is_empty(), "cliff-path foot left clear")
	ok(c.screen_trees.all(func(t): return t[0].x > 30.0 and t[0].x < 42.5), "screen sits between the shack and the camp")
	print("RESULT %s (%d fails)" % ["OK" if fails == 0 else "FAIL", fails])
	quit(fails)
