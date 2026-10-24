extends SceneTree
## Headless: godot --path game -s res://tests/test_cliff_foliage.gd
## CEC 22 Oct: foliage along the whole cliff wall: covers the span, phone-light, no colliders, clear of walks/hotspots,
## and nothing new near the Selkie cave (gating intact).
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
	var f := w.main.get_node_or_null("CliffFoliage") as GHCliffFoliage
	ok(f != null, "CliffFoliage attached by GHNpcHooks")
	var n := f.instance_count()
	ok(n >= 80, "enough foliage for the span: %d instances" % n)
	ok(f.find_children("*", "MeshInstance3D", true, false).is_empty() and f.find_children("*", "MultiMeshInstance3D", true, false).size() == 3, "phone-light: 3 MultiMeshes, no loose meshes")
	ok(f.find_children("*", "CollisionObject3D", true, false).is_empty(), "no colliders")
	var mats := {}
	for mm in f.find_children("*", "MultiMeshInstance3D", true, false):
		ok((mm as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s casts no shadow" % mm.name)
		mats[mm.material_override] = true
	# coverage: every 10 m section of the span outside the cave stretch has foliage (where the wall foot is dry land)
	var secs := {}
	for s in f.spots: secs[int(floor((s.pos.x - GHCliffFoliage.SPAN.x) / 10.0))] = true
	var want := 0; var have := 0; var missing := []
	for k in int((GHCliffFoliage.SPAN.y - GHCliffFoliage.SPAN.x) / 10.0):
		var x0 := GHCliffFoliage.SPAN.x + k * 10.0
		if x0 + 10.0 > GHCliffFoliage.SKIP.x and x0 < GHCliffFoliage.SKIP.y: continue
		want += 1
		if secs.has(k): have += 1
		else: missing.append(x0)
	ok(have >= want - 1, "covers the wall span: %d/%d 10 m sections (missing %s)" % [have, want, missing])
	var xs := f.spots.map(func(s): return s.pos.x)
	ok(xs.min() < -60.0 and xs.max() > 40.0, "reaches both ends (%.1f .. %.1f)" % [xs.min(), xs.max()])
	# natural: density varies (gaps and clumps)
	var per := {}
	for s in f.spots: per[int(floor(s.pos.x / 5.0))] = per.get(int(floor(s.pos.x / 5.0)), 0) + 1
	var vals := per.values(); vals.sort()
	ok(vals[-1] >= vals[0] + 3, "density varies (%d .. %d per 5 m)" % [vals[0], vals[-1]])
	# clear of walks / hotspots / buildings / stairs, hugging the wall
	var sp := w.get_world_3d().direct_space_state
	var bad_hs := 0; var bad_band := 0; var bad_body := 0; var bad_cave := 0
	var hp := []
	for a in w.main.find_children("*", "Area3D", true, false):
		hp.append((a as Node3D).global_position)
		var wt = a.get("walk_to")
		if wt is Vector3 and wt != Vector3.INF: hp.append(wt)
	for s in f.spots:
		var p: Vector3 = s.pos
		for h in hp:
			if Vector2(p.x - h.x, p.z - h.z).length() < GHCliffFoliage.HOTSPOT_CLEAR: bad_hs += 1
		if Vector2(p.x - s.face.x, p.z - s.face.z).length() > GHCliffFoliage.BAND + 0.4: bad_band += 1
		if Vector2(p.x - GHCaveFoliage.CAVE_POS.x, p.z - GHCaveFoliage.CAVE_POS.z).length() < GHCliffFoliage.CAVE_CLEAR: bad_cave += 1
		var fol: Array[RID] = []
		for fc in w.get_tree().get_nodes_in_group("gh_foliage_col"): fol.append(fc.get_rid())   # troupe screen = solid planting, not a prop
		var g := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 6, 0), p + Vector3(0, -3, 0), 0xFFFFFFFF, fol))
		if g.is_empty() or String(g.collider.name) != "GH_COL_Land": bad_body += 1
	ok(bad_hs == 0, "clear of every hotspot + walk-to spot (%d hits)" % bad_hs)
	ok(bad_body == 0, "never on stairs, buildings or props, only open land (%d)" % bad_body)
	ok(bad_band == 0, "hugs the wall foot, walkway left open (%d out of band)" % bad_band)
	ok(bad_cave == 0, "nothing new near the Selkie cave (%d)" % bad_cave)
	var stair: Vector2 = GHCaveFoliage.STAIR_X
	ok(f.spots.filter(func(s): return s.pos.x > stair.x and s.pos.x < stair.y).is_empty(), "stair foot clear")
	var cave := w.main.get_node("CaveFoliage") as GHCaveFoliage
	ok(not cave.mouth.visible and cave.plug.visible and not cave.clickable(), "cave gating intact before unlock")
	print("RESULT: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(fails)
