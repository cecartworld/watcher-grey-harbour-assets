extends SceneTree
## Headless: godot --path game -s res://tests/test_world_detail.gd
## CEC 23 Oct: world detail pass 1 (rooftops, pier, simple structures, Woods edge). Placement, no blocking, cap, no shadows.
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
	var before := w.find_children("GH_COL_*", "StaticBody3D", true, false).size()
	var areas_before := w.find_children("*", "Area3D", true, false).size()
	GHNpcHooks.attach(w)
	await physics_frame
	var d := w.main.get_node_or_null("WorldDetail") as GHWorldDetail
	ok(d != null, "WorldDetail attached by GHNpcHooks")
	ok(GHWorldDetail.attach(w) == d, "attach is idempotent")
	var src := FileAccess.get_file_as_string("res://game/npc/npc_hooks.gd")
	var i_tc := src.find("GHTroupeCamp.attach"); var i_wd := src.find("GHWorldDetail.attach"); var i_am := src.find("GHAlleyMood.attach")
	ok(i_tc < i_wd and i_wd < i_am, "hooked after GHTroupeCamp, before Arthur's lines")
	var kinds := {}
	for x in d.placed: kinds[x.kind] = kinds.get(x.kind, 0) + 1
	print("kinds ", kinds)
	for k in ["chimney", "weathervane", "gutter", "rook_nest", "rook", "rook_bridge", "piling_cap", "bollard", "lamp_post", "rope_coil", "lobster_pots", "net_pile", "fence", "crate_stack", "railing", "undergrowth", "fallen_log", "tall_tree", "egg_roots_in_its_crown"]:
		ok(kinds.get(k, 0) > 0, "placed %s (%d)" % [k, kinds.get(k, 0)])
	ok(kinds.get("chimney", 0) >= 8, "chimneys on most roofs")
	ok(d.instances <= GHWorldDetail.MAX_INSTANCES, "instance cap (%d <= %d)" % [d.instances, GHWorldDetail.MAX_INSTANCES])
	ok(d.mm_count <= 60, "MultiMesh count phone-light (%d)" % d.mm_count)
	var shadows := 0
	for m in d.find_children("*", "MultiMeshInstance3D", true, false):
		if m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: shadows += 1
	ok(shadows == 0, "no shadows")
	ok(d.find_children("*", "MeshInstance3D", true, false).is_empty(), "MultiMesh only")
	ok(d.find_children("*", "CollisionObject3D", true, false).is_empty(), "no colliders added")
	ok(w.find_children("GH_COL_*", "StaticBody3D", true, false).size() == before, "world colliders untouched")
	ok(w.find_children("*", "Area3D", true, false).size() >= areas_before and d.find_children("*", "Area3D", true, false).is_empty(), "no interaction areas added")
	var segs := GHWorldDetail.route_segments()
	ok(segs.size() > 50, "routes loaded (%d segs)" % segs.size())
	var bad := []
	for x in d.placed:
		if x.area in ["roof", "pier"] or x.get("free", false): continue
		var p: Vector3 = x.pos
		if GHPropDressing.in_keep_out(p.x, p.z) != "": bad.append("%s keep-out %s" % [x.kind, p])
		var rd := INF
		for s in segs: rd = minf(rd, GHWorldDetail.seg_dist(Vector2(p.x, p.z), s[0], s[1]))
		if rd < GHWorldDetail.ROUTE_CLEAR: bad.append("%s on route %s" % [x.kind, p])
		if p.x > GHWorldDetail.SCREEN_X: bad.append("%s in camp screen %s" % [x.kind, p])
	ok(bad.is_empty(), "ground detail clear of doors/stairs/cave/routes/camp " + str(bad))
	var pier_bad := []
	for x in d.placed:
		if x.area != "pier": continue
		if x.pos.z < 16.0 and absf(x.pos.x) < GHPropDressing.PIER_WALK + 0.2: pier_bad.append(x)
		if GHPropDressing.in_keep_out(x.pos.x, x.pos.z) != "": pier_bad.append(x)
	ok(pier_bad.is_empty(), "pier walk line + pier keep-outs clear " + str(pier_bad))
	for x in d.placed:
		if x.kind == "chimney" or x.kind == "weathervane": ok(x.pos.y > 2.0, "%s up on a roof (y %.1f)" % [x.kind, x.pos.y])
	ok(d.placed.filter(func(x): return x.area == "woods").all(func(x): return x.pos.x < -30.0), "Woods edge stays at the Alley's west end")
	ok(not FileAccess.get_file_as_string("res://game/layout/world_detail.gd").contains("GHAlleyMood"), "Arthur's alley layer not referenced")
	# camp/Vane screen: nothing of ours east of the screen line
	var east := 0
	for m in d.find_children("*", "MultiMeshInstance3D", true, false):
		for i in m.multimesh.instance_count:
			if m.multimesh.get_instance_transform(i).origin.x > GHWorldDetail.SCREEN_X + 1.0: east += 1
	ok(east == 0, "no instances in camp/Vane forest screen (%d)" % east)
	# pass 1b (CEC "some roofs look rough"): every rooftop piece seated on the VISUAL roof surface
	var fit_bad := []
	for f in d.roof_fit:
		var gap: float = f.base_y - f.surface_y
		var lim := Vector2(-0.45, -0.25) if f.piece == "chimney" else Vector2(-0.15, 0.06)
		if gap < lim.x or gap > lim.y: fit_bad.append("%s %s gap %.2f" % [f.roof, f.piece, gap])
	ok(d.roof_fit.size() >= 25 and fit_bad.is_empty(), "rooftop pieces sit on the real roof (%d fits) %s" % [d.roof_fit.size(), fit_bad])
	ok(d.roof_fit.filter(func(f): return f.piece == "chimney").size() == kinds.get("chimney", 0), "every chimney roof-fitted")
	ok(d.find_children("*", "StaticBody3D", true, false).is_empty(), "roof probe bodies freed after build")
	var inked := d.find_children("*", "MultiMeshInstance3D", true, false).filter(func(m): return m.material_overlay != null).size()
	ok(not w.main.has_meta("crosshatch") or inked == d.mm_count, "crosshatch ink on world detail (%d/%d)" % [inked, d.mm_count])
	print("placed ", d.placed.size(), " skipped ", d.skipped.size(), " instances ", d.instances, " MM ", d.mm_count)
	for s in d.skipped: print("  skip ", s)
	print("RESULT %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)
