extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_layout_v3.gd
## CEC 16 Oct layout canon (GHLayoutV3): lighthouse far west, 2.5 ft Bureau 3 ft from the bench, 3 piers with the
## Library pier ~20 ft from the Bureau, booths far apart, buoy ~100 ft off a pier, Sirena hooks, whale far out.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 10: await process_frame
	var m: Node3D = w.main
	var L := GHLayoutV3
	var lh := (m.get_node("Harbour/GH_LHTower") as MeshInstance3D)
	var lc: Vector3 = (lh.global_transform * lh.get_aabb()).get_center()
	ok(lc.x < -40.0, "lighthouse far west (x %.1f)" % lc.x)
	ok(Vector2(lc.x, lc.z).distance_to(Vector2(0, lc.z)) > 40.0, "lighthouse > 40 m from the main pier")
	ok(m.get_node_or_null("LighthouseColliders") != null, "lighthouse collider")
	var pens := m.find_children("NorthPeninsula*", "", true, false)
	var pp: Vector3 = (pens[0] as Node3D).global_position + L.LH_OLD if pens.size() == 1 else Vector3.INF
	var lhw: Vector3 = m.get_meta("lighthouse_pos", L.LH_NEW)   # GHLayoutV4 moves it on to the NW spit
	ok(pens.size() == 1 and Vector2(pp.x, pp.z).distance_to(Vector2(lhw.x, lhw.z)) < 0.5, "one peninsula, under the moved lighthouse")
	var hs: Array = load("res://rooms/beach/beach_room.gd").HOTSPOTS
	var piers := 0
	for d in hs: if String(d[0]).ends_with(" pier") and d[6]: piers += 1
	var v4 := m.has_meta("layout_v4")   # GHLayoutV4: Main + Market branch (one pier, two hotspots) + Building + Middle
	ok(piers == (4 if v4 else 3), "3 playable piers reachable (%d hotspots)" % piers)
	var b: Node3D = m.bureau
	var ab := AABB(); var first := true
	for mi in b.get("_castle").find_children("*", "MeshInstance3D", true, false):
		var a: AABB = mi.global_transform * mi.get_aabb(); ab = a if first else ab.merge(a); first = false
	ok(absf(ab.size.y - 0.762) < 0.03, "Bureau 2.5 ft tall (%.3f m)" % ab.size.y)
	var gap := ab.position.x - (L.BENCH.x + L.BENCH_HALF_X)
	ok(absf(gap - 0.914) < 0.25, "Bureau ~3 ft from the bench (%.2f m)" % gap)
	ok(b.crabs.size() > 0 and is_equal_approx(b.scale.x, L.bureau_scale()), "crabs scale with the castle")
	var lib := m.get_node_or_null("LibraryPier")
	ok(lib != null, "Library pier built")
	if v4:   # v4.1: the Library pier is folded into the Main/Market pier (CEC: five piers); the 20 ft canon is v3 only
		ok(lib.get_meta("folded_into", "") != "", "Library pier folded into a map pier")
	var bc := ab.get_center()
	var near := Vector2(clampf(bc.x, L.LIB_X - L.LIB_HALF_W, L.LIB_X + L.LIB_HALF_W), clampf(bc.z, L.LIB_Z.x, L.LIB_Z.y))
	var dl := near.distance_to(Vector2(bc.x, bc.z))
	var dm := Vector2(1.4, clampf(bc.z, -46, 16)).distance_to(Vector2(bc.x, bc.z))
	if not v4:
		ok(absf(dl - 6.1) < 1.0, "Library pier ~20 ft from the Bureau (%.2f m)" % dl)
		ok(dl < dm, "Library pier is the closest pier to the Bureau")
	var pb := (m.get_node("Harbour/GH_TelephoneBooth") as Node3D)
	var pbp: Vector3 = (pb.global_transform * (pb as MeshInstance3D).get_aabb()).get_center()
	ok(Vector2(pbp.x, pbp.z).distance_to(Vector2(39.5, 25.5)) > 40.0, "telephone booths far apart (%.0f m)" % Vector2(pbp.x, pbp.z).distance_to(Vector2(39.5, 25.5)))
	var buoy: Node3D = m.get_meta("layout_buoy")
	var off := Vector2(0, -46) if v4 else Vector2(L.LIB_X, L.LIB_Z.x)   # v4.1: off the Main pier's seaward end
	var db := Vector2(buoy.global_position.x, buoy.global_position.z).distance_to(off)
	ok(absf(db - 30.5) < 3.0, "buoy ~100 ft off a pier (%.1f m)" % db)
	ok(buoy.has_method("set_clue") and buoy.has_method("sing") and buoy.get("sirena") != null, "Sirena + clue/song hooks")
	buoy.call("set_present", true); buoy.call("set_clue", "test_clue", "a note")
	ok(buoy.call("take_clue") == "test_clue", "Sirena hands over a clue")
	var gm := m.get_node("GullManager")
	var n := 0
	for s in gm.get("spots"): if String(s.id).begins_with("lib_") or String(s.id).begins_with("buoy_"): n += 1
	ok(n == 7, "gull spots on the Library pier + buoy")
	var wc = m.get("whale")
	var far := true
	for sg in wc.get("band")["segments"]:
		var c := Vector2((sg.x[0] + sg.x[1]) * 0.5, (sg.z[0] + sg.z[1]) * 0.5)
		if c.distance_to(Vector2(2, -236)) < 250.0: far = false
	ok(far, "whale band far from the PSY-CORP rig")
	print("RESULT: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	quit(fails)
