extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_lookout_seed_dressing.gd
## Lookout seed dressing under ArthurSeedDressingAnchor. Art only. Keep-outs
## from game/docs/lookout_crow_feeding_placement.md. The perch is the P0 rest
## stop; the dish, scatter, and feathers stay off the glide.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _on_walk(x: float, z: float) -> bool:
	# Corridor along z ≈ 52.2–52.9, plus 0.6 m off that band, on the platform.
	return z > 51.6 and z < 53.5 and x > -12.0 and x < 8.0

func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 20:
		await process_frame
	GHLiefStand.store_override = {}
	var cols_before := w.find_children("GH_COL_*", "StaticBody3D", true, false).size()
	GHNpcHooks.attach(w)
	for i in 8:
		await process_frame
	var feed := w.main.get_node_or_null("LookoutCrowFeeding") as GHLookoutCrowFeeding
	ok(feed != null, "LookoutCrowFeeding attached")
	if feed == null:
		print("RESULT: FAILED (%d fails)" % fails)
		quit(fails)
		return
	var anc: Node3D = feed.get_node_or_null(GHLookoutCrowFeeding.ANCHOR_NAME)
	ok(anc != null, "ArthurSeedDressingAnchor present")
	var dress := anc.get_node_or_null("SeedDressing") as GHLookoutSeedDressing
	ok(dress != null, "SeedDressing is under the anchor")
	ok(GHLookoutSeedDressing.attach(w) == dress, "attach is idempotent")
	ok(dress.get_parent() == anc, "dressing parent is the anchor, nothing else")
	ok(anc.get_node_or_null("DebugMarker") is Marker3D, "DebugMarker still there")
	for nm in ["SeedDish", "SeedDishBed", "SeedDishRim", "SeedScatter", "SeedHusks", "CrowPerch", "FallenFeathers"]:
		ok(dress.find_child(nm, true, false) != null, "node %s" % nm)
	var scatter := dress.get_node("SeedScatter") as MultiMeshInstance3D
	var husks := dress.get_node("SeedHusks") as MultiMeshInstance3D
	ok(scatter.multimesh.instance_count == 10, "ten seed bits (%d)" % scatter.multimesh.instance_count)
	ok(husks.multimesh.instance_count == 5, "five husk bits (%d)" % husks.multimesh.instance_count)
	ok(scatter.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "seed scatter casts no shadows")
	ok(dress.find_children("*", "CollisionObject3D", true, false).is_empty(), "dressing adds no colliders or hotspots")
	ok(dress.get_meta("feather_source") == GHLookoutSeedDressing.FEATHER_FILE, "feathers reuse %s" % dress.get_meta("feather_source"))
	var feathers := dress.get_node("FallenFeathers")
	ok(feathers.get_child_count() == 3, "three fallen feathers")
	for f in feathers.get_children():
		var h := _height(f)
		ok(h < 0.045, "%s lies flat (height %.3f m)" % [f.name, h])
	ok(w.find_children("GH_COL_*", "StaticBody3D", true, false).size() == cols_before, "landscape colliders unchanged")
	var shed := w.find_child("GH_COL_LookoutShed", true, false) as Node3D
	ok(shed != null, "Lookout shed is in the tree")
	var shed_bb: AABB = GHCliffWindows.body_aabb(shed) if shed else AABB()
	var vane := w.main.find_child("VaneBrackett", true, false) as Node3D
	ok(vane != null, "Vane is in the tree")
	var home := GHLookoutCrowFeeding.LOOP_HOME
	var perch_d := 1000.0
	var kinds := {"dish": 0, "scatter": 0, "perch": 0, "feather": 0}
	for p in dress.pieces:
		kinds[p.kind] = int(kinds[p.kind]) + 1
		var pos: Vector3 = p.pos
		var xz := Vector2(pos.x, pos.z)
		var pad := 0.12 if p.kind == "dish" else (0.08 if p.kind == "perch" else 0.02)
		ok(pos.y > 10.0 and pos.y < 16.5, "%s on the Lookout floor (y=%.2f)" % [p.id, pos.y])
		ok(xz.distance_to(Vector2(GHLookout.NEAR_SCOPE.x, GHLookout.NEAR_SCOPE.z)) > 2.5 + pad, "%s clear of Vane at the scope" % p.id)
		ok(xz.distance_to(Vector2(GHLookout.KEEPER_POS.x, GHLookout.KEEPER_POS.z)) > 2.5 + pad, "%s clear of the legacy Vane apron" % p.id)
		if vane:
			ok(xz.distance_to(Vector2(vane.global_position.x, vane.global_position.z)) > 2.5 + pad, "%s clear of Vane's feet" % p.id)
		ok(xz.distance_to(Vector2(-9.0, 48.75)) > 1.6 + pad, "%s clear of the coin telescope" % p.id)
		ok(xz.distance_to(Vector2(-6.7, 51.8)) > 2.4 + pad, "%s clear of the stair top" % p.id)
		ok(xz.distance_to(Vector2(0.79, 52.59)) > 0.85 + pad, "%s clear of the bench" % p.id)
		ok(xz.distance_to(Vector2(4.1, 52.2)) > 0.8 + pad, "%s clear of the flagpole" % p.id)
		ok(xz.distance_to(Vector2(-3.9, 52.7)) > 1.6 + pad, "%s clear of the signpost" % p.id)
		ok(not _on_walk(xz.x, xz.y), "%s off the walk path (%.2f, %.2f)" % [p.id, xz.x, xz.y])
		ok(xz.y < 53.5, "%s south of the forest belt" % p.id)
		ok(GHPropDressing.in_keep_out(xz.x, xz.y) == "", "%s clear of prop keep-outs" % p.id)
		if shed:
			var closest := Vector2(clampf(xz.x, shed_bb.position.x, shed_bb.end.x), clampf(xz.y, shed_bb.position.z, shed_bb.end.z))
			ok(xz.distance_to(closest) > 1.8 + pad, "%s clear of the shed (%.2f m)" % [p.id, xz.distance_to(closest)])
		var loop_d := GHLookoutCrowFeeding.loop_clearance(xz.x, xz.y)
		if p.kind == "perch":
			perch_d = xz.distance_to(home)
			ok(perch_d > 0.08 and perch_d < 0.25, "perch is beside the crow rest (%.3f m)" % perch_d)
			ok(xz.distance_to(Vector2(feed.global_position.x, feed.global_position.z)) > 0.40, "perch is out by the rest, not in the dish")
		else:
			ok(loop_d >= GHLookoutCrowFeeding.LOOP_CLEAR - 0.001, "%s off the crow glide (%.3f m)" % [p.id, loop_d])
		print("PIECE ", p.id, " ", p.kind, " xz=", xz, " y=", snappedf(pos.y, 0.01), " loop=", snappedf(loop_d, 0.001))
	ok(kinds.dish == 1 and kinds.perch == 1 and kinds.feather == 3 and kinds.scatter == 15, "piece counts %s" % kinds)
	ok(feed.hotspot != null, "feeding hotspot still present")
	ok(feed.get_script().resource_path.ends_with("lookout_crow_feeding.gd"), "feeding script is still Brautigan's")
	print("FEATHER_SOURCE ", dress.get_meta("feather_source"))
	print("RESULT: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(fails)

func _height(n: Node) -> float:
	var min_y := INF
	var max_y := -INF
	var nodes: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		nodes.append(n)
	for mi in nodes:
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		var ab := mesh.get_aabb()
		var c := ab.position
		var s := ab.size
		var xf: Transform3D = (mi as MeshInstance3D).global_transform
		for ix in 2:
			for iy in 2:
				for iz in 2:
					var p: Vector3 = xf * Vector3(c.x + s.x * ix, c.y + s.y * iy, c.z + s.z * iz)
					min_y = minf(min_y, p.y)
					max_y = maxf(max_y, p.y)
	if min_y == INF:
		return 0.0
	return max_y - min_y
