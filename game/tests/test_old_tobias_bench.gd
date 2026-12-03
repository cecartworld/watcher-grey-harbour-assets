extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_old_tobias_bench.gd
## Old Tobias (NOT Tobias Wren) at Pier 3 end R1.02.
var fails := 0
func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var w: Node3D = load("res://rooms/demo/demo_world.gd").new()
	root.add_child(w)
	for i in 50: await process_frame
	GHNpcHooks.attach(w)
	for i in 20: await process_frame
	var ot = w.main.get_node_or_null("OldTobiasBench") as GHOldTobiasBench
	ok(ot != null, "OldTobiasBench attached")
	if ot == null:
		print("fails=", fails); quit(fails); return
	ok(ot.body != null and ot.get_node_or_null("OldTobias") != null, "old_tobias_rig_v1 instanced")
	ok(ot.body.get_node_or_null("Pail") != null, "pail kept on rig scene")
	ok(ot.hook != null and bool(ot.hook.get_meta("talkable")), "talkable hotspot")
	ok(String(ot.hook.get_meta("npc_id")) == "OldTobias", "npc_id OldTobias")
	ok(String(ot.hook.get_meta("not_id")) == "TobiasWren", "explicitly not Tobias Wren")
	# Round 1 (A1-PE8): hidden in Act 1, shown from Act 2.
	var g := root.get_node_or_null("Globals")
	if g: g.act = 1
	for i in 3: await process_frame
	ok(not ot.body.visible and ot.hook.collision_layer == 0, "Act 1: Old Tobias + pail hidden, hotspot off")
	ok(ot.interact("pier_elder", "look").is_empty(), "Act 1: no lines while hidden")
	if g: g.act = 2
	for i in 3: await process_frame
	ok(ot.body.visible and ot.hook.collision_layer != 0, "Act 2: shown, hotspot on")
	ok(not ot.placed.is_empty(), "GHNpcPlacement returned spot")
	var floor_nm := String(ot.placed.get("floor", ""))
	ok(GHNpcPlacement.is_floor_name(floor_nm), "on walkable floor (%s)" % floor_nm)
	var watcher := Vector3(-0.35, 0.0, -43.6)
	var d: float = Vector2(ot.global_position.x - watcher.x, ot.global_position.z - watcher.z).length()
	ok(d > 2.0 and d < 12.0, "near Pier 3 end / Watcher post (xz=%.2fm)" % d)
	ok(ot.global_position.z < -30.0, "seaward of mid-pier (z=%.1f)" % ot.global_position.z)
	ok(GHNpcPlacement.is_clear(w, ot.global_position, 0.6), "standing clear")
	# Round 1 (t359u): beside the bench spot, landward of it, toward the east rail; 1.26 m outer, height unchanged.
	ok(ot.global_position.z > GHOldTobiasBench.BENCH_HINT.z + 0.9, "landward of the bench spot (z %.2f vs bench %.2f)" % [ot.global_position.z, GHOldTobiasBench.BENCH_HINT.z])
	ok(ot.pail.scale.is_equal_approx(Vector3(4.0, 2.55, 4.0)), "pail widened, height kept (scale %s)" % ot.pail.scale)
	# Round 1b (Inspira, 3 Dec): bench ON, the repo's own bench mesh; pail landward of it and toward the east rail.
	var bn: Node3D = ot.end_bench
	ok(GHOldTobiasBench.end_bench_on() and bn != null and bn.name == "Pier3EndBench", "end bench ON by default")
	ok(GHLibraryLoop.BENCH_GLB.ends_with("wooden-bench-02e2c8.glb") and bn.scene_file_path == GHLibraryLoop.BENCH_GLB, "bench reuses the existing wooden-bench-02e2c8.glb (no new model)")
	if bn:
		ok(bn.global_position.is_equal_approx(GHOldTobiasBench.END_BENCH_SPOT), "bench at the Pier 3 end bench spot %s" % bn.global_position)
		ok(ot.global_position.z > bn.global_position.z + 0.9, "pail landward of the bench (z %.2f vs %.2f)" % [ot.global_position.z, bn.global_position.z])
		var bb := AABB()
		var first := true
		for mi in bn.find_children("*", "MeshInstance3D", true, false):
			var ab: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
			bb = ab if first else bb.merge(ab)
			first = false
		var cx := clampf(ot.global_position.x, bb.position.x, bb.end.x)
		var cz := clampf(ot.global_position.z, bb.position.z, bb.end.z)
		var gap := Vector2(ot.global_position.x - cx, ot.global_position.z - cz).length()
		ok(gap >= 0.63, "pail clear of the bench (%.2f m from the bench box, pail radius 0.63)" % gap)
		ok(bb.end.x <= 1.40 and bb.position.x > ot.global_position.x - 0.7, "bench on the east rail side (x %.2f .. %.2f)" % [bb.position.x, bb.end.x])
		ok(bb.position.x > -0.2, "bench leaves the west walk clear (bench starts x %.2f)" % bb.position.x)
	var pab: AABB = ot.pail.get_node("Prop_TobiasPail").get_aabb() if ot.pail.has_node("Prop_TobiasPail") else AABB()
	var outer: float = 0.316 * ot.pail.scale.x
	ok(absf(outer - GHOldTobiasBench.PAIL_OUTER_M) < 0.02, "outer diameter ~1.26 m (%.3f)" % outer)
	var east_edge: float = ot.global_position.x + outer * 0.5
	var west_gap: float = (ot.global_position.x - outer * 0.5) - (-1.36)   # west rail inner face
	ok(east_edge <= 1.36, "pail inside the east deck edge (%.2f)" % east_edge)
	ok(west_gap >= 1.2, "west walkway >= 1.2 m (%.2f)" % west_gap)
	ok(Vector2(ot.global_position.x - 1.0, ot.global_position.z + 42.6).length() > 1.4 + outer * 0.5, "clear of the lantern")
	ok(Vector2(ot.global_position.x + 0.35, ot.global_position.z + 43.6).length() > 2.4 + outer * 0.5 - 0.2, "clear of the Watcher post")
	ok(ot.hook.walk_to.z > ot.global_position.z + 1.0, "talk spot on the landward side, in front of his face")
	ok(String(ot.interact("pier_elder", "look")[0]).contains("beside the Pier 3 end bench"), "look line: beside the bench")
	var bent: bool = ot.bend_down(0.3)
	ok(bent, "the player bends down to talk to him")
	for i in 60: await process_frame
	# old_tobias_rig_v1 is Humanfish-scale: 12-bone spine+head+jaw (no arm bones). Rest = reset poses only.
	ok(GHRigRestPose.bone_count(ot.body) >= 10, "fish-rig bones>=10 (got %d)" % GHRigRestPose.bone_count(ot.body))
	ok(GHRigRestPose.has_clips(ot.body).is_empty(), "no shipped idle clips")
	ok(GHRigRestPose.apply(ot.body), "rest pose apply succeeds (spine reset; no arms to hang)")
	var look: Array = ot.interact("pier_elder", "look")
	ok(look.size() >= 1 and String(look[0]).begins_with("Old Tobias"), "look line names Old Tobias")
	ok(String(look[0]).contains("Not Tobias Wren"), "look line disambiguates Wren")
	# CEC 2026-11-10: face peeks from the TOP of the pail; pail rattles when the player walks past.
	ot._pose()  # restore in-game pail pose after the raw GHRigRestPose.apply() check above
	for i in 5: await process_frame
	var sk: Skeleton3D = ot.body.find_children("*", "Skeleton3D", true, false)[0]
	var head_y: float = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head")).origin).y - ot.global_position.y
	var tail_y: float = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("spine_09")).origin).y - ot.global_position.y
	# Zinc body rim (the mesh AABB top is the handle arc, not the lip).
	var rim_y: float = (ot.pail.global_transform * Vector3(0, ot.PAIL_RIM_LOCAL, 0)).y - ot.global_position.y
	ok(head_y > rim_y + 0.08, "head above pail rim (head %.2f rim %.2f)" % [head_y, rim_y])
	ok(tail_y < rim_y - 0.25, "body/tail down in the pail (spine_09 %.2f)" % tail_y)
	var water := ot.pail.get_node_or_null("PailWater") as MeshInstance3D
	ok(water != null, "pail filled with water")
	if water:
		# CEC 2026-11-10 3:54 PM PT: water a tiny bit below the rim — not flush, not drained.
		var water_y: float = (water.global_transform * water.get_aabb()).end.y - ot.global_position.y
		ok(water_y < rim_y - 0.03 and water_y > rim_y - 0.20, "water just below rim (water %.2f rim %.2f)" % [water_y, rim_y])
		ok(head_y > rim_y + 0.08 and head_y < rim_y + 0.45, "face peeks a little above rim (head %.2f)" % head_y)
	ok(ot.has_method("_apply_vibe") and ot.NEAR_R > 1.5 and ot.NEAR_R < 6.0, "walk-past rattle radius %.1fm" % ot.NEAR_R)
	w.place_player(ot.global_position + Vector3(9.0, 0.3, 9.0))
	for i in 40: await process_frame
	var far_d: float = ot.player_xz_distance()
	ok(not ot.player_near and ot.vibe < 0.01 and ot.pail.transform.is_equal_approx(ot.pail_base), "far: pail still (d=%.1f vibe=%.2f)" % [far_d, ot.vibe])
	w.place_player(ot.global_position + Vector3(-0.5, 0.3, 1.6))   # on the deck, landward (Round 1: east of him is off the deck)
	var max_off := 0.0
	for i in 40:
		await process_frame
		max_off = maxf(max_off, ot.pail.position.distance_to(ot.pail_base.origin))
	ok(ot.player_near and ot.vibe > 0.5, "near: rattle on (d=%.1f vibe=%.2f)" % [ot.player_xz_distance(), ot.vibe])
	ok(max_off > 0.002 and max_off < 0.04, "rattle subtle (max offset %.3fm)" % max_off)
	w.place_player(ot.global_position + Vector3(-0.5, 0.3, 12.0))   # back up the deck (off-deck spots fall + recover)
	for i in 90: await process_frame
	ok(ot.vibe < 0.01 and ot.pail.transform.is_equal_approx(ot.pail_base), "walked away: pail settles (vibe=%.2f)" % ot.vibe)
	print("PLACE ", ot.global_position, " floor=", floor_nm, " watcher_dist=", d)
	print("fails=", fails)
	quit(fails)
