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
	print("PLACE ", ot.global_position, " floor=", floor_nm, " watcher_dist=", d)
	print("fails=", fails)
	quit(fails)
