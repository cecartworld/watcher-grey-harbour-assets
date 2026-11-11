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
	ok(not ot.placed.is_empty(), "GHNpcPlacement returned spot")
	var floor_nm := String(ot.placed.get("floor", ""))
	ok(GHNpcPlacement.is_floor_name(floor_nm), "on walkable floor (%s)" % floor_nm)
	var watcher := Vector3(-0.35, 0.0, -43.6)
	var d: float = Vector2(ot.global_position.x - watcher.x, ot.global_position.z - watcher.z).length()
	ok(d > 2.0 and d < 12.0, "near Pier 3 end / Watcher post (xz=%.2fm)" % d)
	ok(ot.global_position.z < -30.0, "seaward of mid-pier (z=%.1f)" % ot.global_position.z)
	ok(GHNpcPlacement.is_clear(w, ot.global_position, 0.6), "standing clear")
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
	w.place_player(ot.global_position + Vector3(1.4, 0.3, 1.4))
	var max_off := 0.0
	for i in 40:
		await process_frame
		max_off = maxf(max_off, ot.pail.position.distance_to(ot.pail_base.origin))
	ok(ot.player_near and ot.vibe > 0.5, "near: rattle on (d=%.1f vibe=%.2f)" % [ot.player_xz_distance(), ot.vibe])
	ok(max_off > 0.002 and max_off < 0.04, "rattle subtle (max offset %.3fm)" % max_off)
	w.place_player(ot.global_position + Vector3(9.0, 0.3, 9.0))
	for i in 90: await process_frame
	ok(ot.vibe < 0.01 and ot.pail.transform.is_equal_approx(ot.pail_base), "walked away: pail settles (vibe=%.2f)" % ot.vibe)
	print("PLACE ", ot.global_position, " floor=", floor_nm, " watcher_dist=", d)
	print("fails=", fails)
	quit(fails)
