extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_lookout_crow_feeding.gd
## Lookout crow-feeding hotspot: layer only, crow optional, feeding stubbed.
const LS := preload("res://game/library/library_state.gd")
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
	for i in 10: await process_frame
	var feed := w.main.get_node_or_null("LookoutCrowFeeding") as GHLookoutCrowFeeding
	ok(feed != null, "LookoutCrowFeeding attached by GHNpcHooks")
	if feed == null:
		print("fails=", fails); quit(fails); return
	ok(GHLookoutCrowFeeding.attach(w) == feed, "attach is idempotent")
	var anc: Node3D = feed.get_node_or_null(GHLookoutCrowFeeding.ANCHOR_NAME)
	ok(anc != null, "ArthurSeedDressingAnchor is present")
	ok(anc.get_node_or_null("DebugMarker") is Marker3D, "invisible DebugMarker only, no art mesh")
	ok(anc.find_children("*", "MeshInstance3D", true, false).is_empty(), "anchor has no art meshes (Arthur adds dressing)")
	ok(is_equal_approx(feed.rotation_degrees.y, GHLookoutCrowFeeding.YAW), "facing yaw 170 (staged crow rest)")
	var xz := Vector2(feed.global_position.x, feed.global_position.z)
	ok(xz.distance_to(Vector2(GHLookoutCrowFeeding.POS.x, GHLookoutCrowFeeding.POS.z)) < 0.05, "hotspot xz at 1.35, 51.22 (got %.2f, %.2f)" % [xz.x, xz.y])
	ok(feed.global_position.y > 10.0 and feed.global_position.y < 16.5, "feet on the Lookout floor (y=%.2f)" % feed.global_position.y)
	var loop_d := GHLookoutCrowFeeding.loop_clearance(xz.x, xz.y)
	ok(loop_d >= GHLookoutCrowFeeding.LOOP_CLEAR - 0.001, "off the PR #12 crow glide loop (%.2fm, need >= 0.50)" % loop_d)
	ok(xz.distance_to(Vector2(-9.0, 48.75)) > 1.6, "clear of the coin telescope")
	ok(xz.distance_to(Vector2(GHLookout.NEAR_SCOPE.x, GHLookout.NEAR_SCOPE.z)) > 2.5, "clear of Vane at the scope")
	ok(xz.distance_to(Vector2(GHLookout.KEEPER_POS.x, GHLookout.KEEPER_POS.z)) > 2.5, "clear of the legacy Vane apron")
	ok(xz.distance_to(Vector2(-6.7, 51.8)) > 2.4, "clear of the stair top apron")
	ok(xz.distance_to(Vector2(0.79, 52.59)) > 0.85, "clear of the Lookout bench")
	ok(xz.distance_to(Vector2(4.1, 52.2)) > 0.8, "clear of the flagpole")
	var shed := w.find_child("GH_COL_LookoutShed", true, false) as Node3D
	ok(shed != null, "baked Lookout shed is in the tree")
	if shed:
		var bb: AABB = GHCliffWindows.body_aabb(shed)
		var closest := Vector2(clampf(xz.x, bb.position.x, bb.end.x), clampf(xz.y, bb.position.z, bb.end.z))
		ok(xz.distance_to(closest) > 1.8, "clear of the Lookout shed body (%.2fm to AABB, door keep-out 1.8)" % xz.distance_to(closest))
	ok(xz.y < 53.5, "south of the lookout forest belt")
	var stand := Vector2(GHLookoutCrowFeeding.PLAYER_STAND.x, GHLookoutCrowFeeding.PLAYER_STAND.z)
	ok(stand.distance_to(xz) > 0.3 and stand.distance_to(xz) < 1.2, "player stand is a short step inland of the dish")
	ok(stand.distance_to(Vector2(0.79, 52.59)) > 0.75, "player stand is off the bench")
	# Crow is optional on this branch (PR #12 may land second).
	var missing := feed.find_lookout_crow()
	ok(missing == null, "no LookoutCrow on this branch (optional, no crash)")
	# A stand-in with the published name + group is found; we do not move it.
	var dummy := Node3D.new()
	dummy.name = "LookoutCrow"
	dummy.position = Vector3(1.4, 13.0, 50.6)
	w.main.add_child(dummy)
	dummy.add_to_group("lookout_crow")
	var found := feed.find_lookout_crow()
	ok(found == dummy, "finds LookoutCrow by name")
	ok(dummy.global_position.is_equal_approx(Vector3(1.4, 13.0, 50.6)), "lookup does not move the crow")
	dummy.free()
	var orphan := Node3D.new()
	orphan.name = "SomeOtherCrow"
	w.main.add_child(orphan)
	orphan.add_to_group("lookout_crow")
	ok(feed.find_lookout_crow() == orphan, "falls back to group lookout_crow")
	orphan.free()
	ok(feed.find_lookout_crow() == null, "lookup is quiet again when the stand-in is gone")
	var hs := feed.hotspot
	ok(hs != null and hs.get_meta("npc_kind") == "lookout_crow_feeding", "hotspot routed as lookout_crow_feeding")
	var lk = w.main.get_node("Lookout")
	lk.gate_open = false
	if w.main.has_meta("lookout_unlocked"):
		w.main.remove_meta("lookout_unlocked")
	await process_frame
	ok(not feed.reachable() and not feed.clickable(), "lookout closed: feeding hotspot not clickable")
	ok(not feed.use().ok and String(feed.use().lines[0]) == GHLookoutCrowFeeding.CLOSED_LINE, "closed: no feed, closed line")
	lk.gate_open = true
	await process_frame
	ok(feed.reachable() and feed.clickable(), "lookout open: feeding hotspot clickable")
	var r: Dictionary = feed.use()
	ok(r.get("stub") == true and not r.ok, "feeding is stubbed (Plaza path not in code; P2.197 / P2.228)")
	ok(r.lines.size() >= 1 and String(r.lines[0]).find("P2.") >= 0, "stub cites the design beats")
	ok(not GHLookoutCrowFeeding.has_birdseed(), "I.birdseed is not a stocked inventory item yet")
	# State must not be invented in the stub.
	var flags: Dictionary = LS.flags() if LS else {}
	ok(not flags.get("crows_taught", false) and int(flags.get("corvid_kin", 0)) == 0, "stub does not write crows_taught / corvid_kin")
	# Probe baked lookout colliders for the placement note (print only).
	print("LOOKOUT_FLOOR y=", feed.global_position.y, " xz=", xz, " yaw=", feed.rotation_degrees.y)
	print("LOOP_CLEARANCE_M=", loop_d)
	print("NEARBY_COLLIDERS")
	for b in w.find_children("*", "StaticBody3D", true, false):
		if not (b is CollisionObject3D):
			continue
		var bb: AABB = GHCliffWindows.body_aabb(b)
		var c := bb.get_center()
		if c.y < 8.0 or c.y > 20.0:
			continue
		if c.x < -16.0 or c.x > 12.0 or c.z < 44.0 or c.z > 60.0:
			continue
		print("  ", String(b.name), " center=", c, " size=", bb.size, " aabb=", bb)
	print("RESULT: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(fails)
