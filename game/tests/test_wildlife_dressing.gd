extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_wildlife_dressing.gd
## Polyfork wildlife batch 1: props only, own layer, stage and landscape stay put.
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
	var land := w.find_child("GH_COL_Land", true, false) as Node3D
	var plaza := w.find_child("GH_COL_Plaza", true, false) as Node3D
	var land_xf := land.global_transform if land else Transform3D()
	var plaza_xf := plaza.global_transform if plaza else Transform3D()
	var cols_before := w.find_children("GH_COL_*", "StaticBody3D", true, false).size()
	GHNpcHooks.attach(w)
	await physics_frame
	var wild := w.main.get_node_or_null("WildlifeDressing_v1") as GHWildlifeDressing
	ok(wild != null, "WildlifeDressing_v1 attached")
	ok(GHWildlifeDressing.attach(w) == wild, "attach is idempotent")
	var expect := 0
	var ids := {}
	for spec in GHWildlifeDressing.CREATURES:
		ids[spec.id] = 0
		expect += spec.spots.size()
	for p in wild.placed:
		ids[p.name] = int(ids.get(p.name, 0)) + 1
		var pos: Vector3 = p.pos
		ok(not (pos.x > GHWildlifeDressing.STAGE_MIN.x and pos.x < GHWildlifeDressing.STAGE_MAX.x and pos.z > GHWildlifeDressing.STAGE_MIN.y and pos.z < GHWildlifeDressing.STAGE_MAX.y), "%s %s off the stage" % [p.name, p.tag])
		ok(GHPropDressing.in_keep_out(pos.x, pos.z) == "", "%s %s clear of keep-outs (%.2f, %.2f)" % [p.name, p.tag, pos.x, pos.z])
	for id in ids:
		ok(int(ids[id]) >= 1, "placed %s (%d)" % [id, int(ids[id])])
	ok(wild.skipped.is_empty(), "no skipped spots %s" % wild.skipped)
	ok(wild.placed.size() == expect, "every staged spot placed (%d / %d)" % [wild.placed.size(), expect])
	ok(wild.find_children("*", "CollisionObject3D", true, false).is_empty(), "wildlife adds no colliders")
	var mobile_n := 0
	for spec in GHWildlifeDressing.CREATURES:
		if spec.id in GHWildlifeDressing.STILL:
			ok(wild.get_node_or_null("Prop_" + String(spec.id)) != null, "sessile MultiMesh " + String(spec.id))
		else:
			mobile_n += spec.spots.size()
	ok(wild.movers.size() == mobile_n, "one path node per mobile spot (%d / %d)" % [wild.movers.size(), mobile_n])
	ok(wild.mm_count >= GHWildlifeDressing.STILL.size(), "MultiMesh only for sessile props (%d)" % wild.mm_count)
	ok(wild.find_children("*", "GHPolyforkPathFollow", true, false).is_empty(), "wildlife does not reuse the town path-follow")
	for m in wild.movers:
		m.set_process(false)
		ok(m is GHWildlifePathFollow, m.name + " uses the slim path helper")
		ok(m.points.size() >= 2, m.name + " has a loop")
		ok(m.points[0].distance_to(m.home) < 0.001, m.name + " home is the staged spot")
		ok(m.find_children("*", "Label3D", true, false).is_empty(), m.name + " has no speech")
		var cid := String(m.get_meta("creature"))
		ok(GHWildlifeDressing.MOTION[cid].motion == m.motion, "%s motion %s" % [m.name, m.motion])
		if cid == "crow":
			ok(m.name == "LookoutCrow" and m.is_in_group("lookout_crow"), "lookout crow node is LookoutCrow in group lookout_crow")
		_path_clear(m, cid)
	var crows := get_nodes_in_group("lookout_crow")
	ok(crows.size() == 1 and crows[0].name == "LookoutCrow", "group lookout_crow is only LookoutCrow")
	var dress_src := FileAccess.get_file_as_string("res://game/layout/wildlife_dressing.gd")
	var path_src := FileAccess.get_file_as_string("res://game/layout/wildlife_path_follow.gd")
	ok(not dress_src.contains("func feed") and not path_src.contains("func feed") and not dress_src.contains("friendship") and not path_src.contains("kinship"), "no feeding or friendship system")
	for p in wild.placed:
		if p.name in GHWildlifeDressing.STILL:
			ok(p.kind == "prop", p.name + " stays a static prop")
		else:
			ok(p.kind == "mover", p.name + " is a mover")
	ok(wild.find_children("*", "GeometryInstance3D", true, false).all(func(g): return g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF), "no shadows")
	ok(w.find_children("GH_COL_*", "StaticBody3D", true, false).size() == cols_before, "landscape colliders not added or removed")
	if land: ok(land.global_transform == land_xf, "GH_COL_Land transform unchanged")
	if plaza: ok(plaza.global_transform == plaza_xf, "GH_COL_Plaza transform unchanged")
	var spec: Array = GHPolyforkDressing.PIECES["band_stage"][1][0]
	ok(is_equal_approx(float(spec[0]), 44.8) and is_equal_approx(float(spec[1]), 31.7), "stage constant still 44.8, 31.7")
	ok(wild.find_children("BannerText_v4", "MeshInstance3D", true, false).is_empty(), "wildlife did not re-dress the stage")
	var lib := Vector2(GHLayoutV4.LIBRARY.x, GHLayoutV4.LIBRARY.z)
	var rig := Vector2(GHLayoutV4.RIG4.x, GHLayoutV4.RIG4.z)
	var bench := Vector2(GHLayoutV3.BENCH.x, GHLayoutV3.BENCH.z)
	for p in wild.placed:
		var pos: Vector3 = p.pos
		var xz := Vector2(pos.x, pos.z)
		if p.name == "octopus":
			ok(xz.distance_to(lib) > 2.2 and p.tag == "scale_ref", "octopus is a scale-ref off the librarian keep-out")
			ok(pos.y < 2.0, "octopus sits on the approach, not a roof")
		if p.name == "moon_jellyfish":
			ok(xz.distance_to(rig) > 200.0 and pos.y < -1.5, "jellyfish stay in the harbour fog, away from the sea lab")
		if p.name == "pigeon":
			ok(xz.distance_to(bench) < 3.2 and pos.x < 39.0 and pos.z < GHLayoutV3.BENCH.z, "pigeon waits in front of the mail bench")
		if p.name == "shore_crab":
			ok(pos.x < 39.0 and xz.distance_to(Vector2(39.26, 30.6)) < 14.0, "shore crab is a bureau-beach crawl extra")
		if p.name == "crow":
			ok(p.band == "cliff" and pos.y > 10.0 and xz.distance_to(Vector2(-2.4, 52.7)) > 2.5, "crow is a lookout stand-in, clear of Vane")
		if p.name == "earthworm":
			ok(xz.distance_to(Vector2(39.26, 30.6)) < 14.0 and pos.x < 39.0, "worms sit on the bureau beach sand")
	var glbs: PackedStringArray = []
	var dir := DirAccess.open("res://assets/props/polyfork_wildlife")
	for n in dir.get_files():
		if String(n).ends_with(".glb"):
			glbs.append(n)
	ok(glbs.size() == 15, "15 staged GLBs (%d)" % glbs.size())
	for spec2 in GHWildlifeDressing.CREATURES:
		ok(glbs.has(spec2.file), "file " + String(spec2.file))
	for ban in ["whale", "lobster", "stork", "gull", "dragon", "dino", "turtle"]:
		var hit := false
		for n in glbs:
			if String(n).to_lower().contains(ban):
				hit = true
		ok(not hit, "did not import " + ban)
	var lic := FileAccess.get_file_as_string("res://assets/props/polyfork_wildlife/LICENSES.md")
	ok(lic.contains("No reselling") and lic.contains("shore-crab-base") and lic.contains("sea-urchin-base"), "LICENSES sits with the GLBs")
	var notes := FileAccess.get_file_as_string("res://assets/props/polyfork_wildlife/NOTES.md")
	ok(notes.contains("IMPORTED") and notes.contains("Archives"), "NOTES record the import and the Archives rule")
	ok(wild.get_node_or_null("Move_moon_jellyfish_fog_east") != null and wild.find_children("*", "Label3D", true, false).is_empty(), "jellyfish have no explanatory label")
	var still_sig := _mm_sig(wild)
	var far := {}
	var origin := {}
	var stray := 0
	for m in wild.movers:
		origin[m.name] = m.global_position
		far[m.name] = 0.0
	for _step in 90:
		for m in wild.movers:
			m.advance(1.0 / 30.0)
			far[m.name] = maxf(float(far[m.name]), m.global_position.distance_to(origin[m.name]))
			var live := m.global_position
			if GHWildlifeDressing.xz_why(String(m.get_meta("creature")), live.x, live.z) != "":
				stray += 1
				print("STRAY ", m.name, " ", live, " ", GHWildlifeDressing.xz_why(String(m.get_meta("creature")), live.x, live.z))
	ok(stray == 0, "scrubbed positions stay clear (%d)" % stray)
	for m in wild.movers:
		ok(float(far[m.name]) > 0.08, "%s travels its loop (%.3f)" % [m.name, float(far[m.name])])
	ok(still_sig == _mm_sig(wild), "sessile MultiMesh transforms do not move")
	print("RESULT %s" % ("OK" if fails == 0 else "FAIL %d" % fails))
	quit(fails)

func _path_clear(m: GHWildlifePathFollow, id: String) -> void:
	var pts: PackedVector3Array = m.points
	for i in pts.size():
		_xz(id, pts[i].x, pts[i].z, "%s pt %d" % [m.name, i])
		if i == 0:
			continue
		for t in [0.25, 0.5, 0.75]:
			var p: Vector3 = pts[i - 1].lerp(pts[i], t)
			_xz(id, p.x, p.z, "%s seg %d" % [m.name, i])

func _xz(id: String, x: float, z: float, label: String) -> void:
	ok(not (x > GHWildlifeDressing.STAGE_MIN.x and x < GHWildlifeDressing.STAGE_MAX.x and z > GHWildlifeDressing.STAGE_MIN.y and z < GHWildlifeDressing.STAGE_MAX.y), label + " off the stage")
	ok(GHPropDressing.in_keep_out(x, z) == "", "%s clear of keep-outs (%.2f, %.2f)" % [label, x, z])
	ok(GHWildlifeDressing.xz_why(id, x, z) == "", "%s clear (%s)" % [label, GHWildlifeDressing.xz_why(id, x, z)])
	if id == "crow":
		ok(Vector2(x, z).distance_to(Vector2(GHLookout.KEEPER_POS.x, GHLookout.KEEPER_POS.z)) > 2.5, label + " clear of Vane's apron")
		ok(Vector2(x, z).distance_to(Vector2(GHLookout.NEAR_SCOPE.x, GHLookout.NEAR_SCOPE.z)) > 2.5, label + " clear of Vane")
	if id == "moon_jellyfish":
		for at in GHPropDressing.PROPS["ocean_buoy"][1]:
			ok(Vector2(x, z).distance_to(Vector2(float(at[0]), float(at[1]))) >= 4.0, label + " clear of buoy")
		ok(Vector2(x, z).distance_to(Vector2(GHLayoutV4.BUOY4.x, GHLayoutV4.BUOY4.z)) >= 4.0, label + " clear of Sirena's buoy")
	if id == "pigeon":
		var bench := Vector2(GHLayoutV3.BENCH.x, GHLayoutV3.BENCH.z)
		ok(x < 39.0 and z < GHLayoutV3.BENCH.z and Vector2(x, z).distance_to(bench) < 3.2, label + " stays in the bench nook")
	if id == "octopus":
		ok(Vector2(x, z).distance_to(Vector2(GHLayoutV4.LIBRARY.x, GHLayoutV4.LIBRARY.z)) > 2.2, label + " stays off the librarian")

func _mm_sig(wild: GHWildlifeDressing) -> Array:
	var sig: Array = []
	for node in wild.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := (node as MultiMeshInstance3D).multimesh
		for i in mm.instance_count:
			var t := mm.get_instance_transform(i)
			sig.append([node.name, i, t.origin, t.basis.x])
	return sig
