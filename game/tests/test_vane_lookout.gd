extends SceneTree
## Headless: godot --headless --path game -s res://tests/test_vane_lookout.gd
## Vane @ Lookout R2.10 beside coin telescope; rest pose (no anim clips); forest belt no-enter.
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
	for i in 20: await process_frame  # includes deferred Vane rest pose
	var lk := w.main.get_node_or_null("Lookout") as GHLookout
	ok(lk != null, "GHLookout attached")
	if lk == null:
		print("fails=", fails); quit(fails); return
	ok(lk.keeper.get_node_or_null("Vane") != null, "vane_rig_v1 instanced")
	ok(GHVaneRestPose.bone_count(lk.keeper) >= 50, "skeleton bone count >= 50 (got %d)" % GHVaneRestPose.bone_count(lk.keeper))
	ok(GHVaneRestPose.has_clips(lk.keeper).is_empty(), "no AnimationPlayer clips on vane_rig_v1 (T-pose mesh; rest pose applied)")
	# Arms hang via global-pose override (Arthur rigs ship no idle clips)
	var dy := GHVaneRestPose.upperarm_dir_y(lk.keeper, "l")
	ok(dy < -0.45, "left upperarm hangs down after rest pose (world dir.y=%.2f)" % dy)
	var floor_nm := String(lk.placed.get("floor", ""))
	ok(not lk.placed.is_empty() and GHNpcPlacement.is_floor_name(floor_nm), "placed on walkable floor (%s)" % floor_nm)
	var scope := Vector3(-9.0, 0, 48.75)
	var d_scope: float = Vector2(lk.keeper.global_position.x - scope.x, lk.keeper.global_position.z - scope.z).length()
	ok(d_scope >= 1.35 and d_scope < 5.0, "beside coin telescope (%.2fm)" % d_scope)
	ok(GHNpcPlacement.is_clear(w, lk.keeper.global_position, 0.65), "standing clear")
	# Coin telescope present + reachable once lookout open
	var ct = w.main.get_node_or_null("CoinTelescope")
	ok(ct != null, "GHCoinTelescope attached")
	ok(ct.get_node_or_null("Barrel") != null or ct.find_child("Barrel", true, false) != null, "telescope barrel mesh present")
	lk.open_gate()
	ok(ct.reachable(), "telescope reachable after gate open")
	var lens = w.main.get_node_or_null("Lens")
	ok(lens != null and lens.telescope_views().has("selkie_cave"), "selkie_cave in telescope views")
	ok(lens.telescope_views().has("bureau_shells"), "bureau_shells in telescope views")
	# Forest belt
	var ff = w.main.get_node_or_null("LookoutForest") as GHLookoutForest
	ok(ff != null, "LookoutForest attached")
	ok(ff.trees.size() >= 20, "dense forest belt (%d trees)" % ff.trees.size())
	ok(ff.barrier != null and ff.barrier_boxes >= 3, "no-enter barrier boxes=%d" % ff.barrier_boxes)
	# Barrier blocks a ray into the belt from Lookout
	for i in 5: await physics_frame
	var from: Vector3 = lk.keeper.global_position + Vector3(0, 1.0, 0)
	var to: Vector3 = Vector3(lk.keeper.global_position.x, 13.5, 58.0)
	var q := PhysicsRayQueryParameters3D.create(from, to)
	var hit: Dictionary = w.get_world_3d().direct_space_state.intersect_ray(q)
	var hit_nm := ""
	if hit.get("collider"):
		hit_nm = String(hit.collider.name)
		if hit.collider.get_parent():
			hit_nm += "/" + String(hit.collider.get_parent().name)
	var blocked := (not hit.is_empty()) and ("LookoutForest" in hit_nm or "Barrier" in hit_nm)
	ok(blocked, "ray into forest hits barrier (got %s)" % (hit_nm if hit_nm else "none"))
	ok(ff.barrier.get_child_count() == ff.barrier_boxes, "barrier child shapes match count")
	print("PLACE ", lk.keeper.global_position, " scope_dist=", d_scope, " trees=", ff.trees.size())
	print("fails=", fails)
	quit(fails)
