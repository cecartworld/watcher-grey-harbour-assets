extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_ingrid_plaza.gd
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
	var ig = w.main.get_node_or_null("IngridPlaza") as GHIngridPlaza
	ok(ig != null, "IngridPlaza attached")
	if ig == null:
		print("fails=", fails); quit(fails); return
	ok(ig.body != null and ig.get_node_or_null("Ingrid") != null, "ingrid_rig_v1 instanced")
	ok(ig.hook != null and bool(ig.hook.get_meta("talkable")), "talkable hotspot")
	ok(String(ig.hook.get_meta("npc_id")) == "Ingrid", "npc_id Ingrid")
	ok(String(ig.hook.get_meta("npc_kind")) == "florist", "npc_kind florist")
	ok(not ig.placed.is_empty(), "GHNpcPlacement returned spot")
	var floor_nm := String(ig.placed.get("floor", ""))
	ok(GHNpcPlacement.is_floor_name(floor_nm), "on walkable floor (%s)" % floor_nm)
	var arcade := Vector3(-15.215, 0.0, 26.40)
	var d: float = Vector2(ig.global_position.x - arcade.x, ig.global_position.z - arcade.z).length()
	ok(d > 2.0 and d < 10.0, "near Arcade on Plaza (xz=%.2fm)" % d)
	ok(ig.waypoints_world.size() >= 4, "wander waypoints snapped (%d)" % ig.waypoints_world.size())
	ok(ig.proposed_garden != null and String(ig.proposed_garden.name).begins_with("PROPOSED_"), "PROPOSED garden marker present")
	ok(String(ig.proposed_garden.get_meta("status")) == "PROPOSED", "garden meta status PROPOSED")
	ok(GHRigRestPose.bone_count(ig.body) >= 40, "bones>=40 (got %d)" % GHRigRestPose.bone_count(ig.body))
	var dy := GHRigRestPose.upperarm_dir_y(ig.body, "l")
	ok(dy < -0.35, "arms hang after rest pose (dir.y=%.2f)" % dy)
	ok(GHNpcPlacement.is_clear(w, ig.global_position, 0.5), "standing clear")
	var look: Array = ig.interact("florist", "look")
	ok(look.size() == 1 and String(look[0]).contains("Ingrid"), "look line")
	print("PLACE ", ig.global_position, " floor=", floor_nm, " arcade_dist=", d)
	print("fails=", fails)
	quit(fails)
