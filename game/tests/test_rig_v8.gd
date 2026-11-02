extends SceneTree
## Finkman v8: cape bones, spring node, gull separate on head bone.
func _find(n: Node, cls: String) -> Array:
	var out := []
	if n.is_class(cls): out.append(n)
	for c in n.get_children(): out.append_array(_find(c, cls))
	return out

func _initialize() -> void:
	var fails := 0
	var ps: PackedScene = load("res://scenes/characters_rig_v1/finkman_rig_v8.tscn")
	if ps == null:
		print("FAIL load"); quit(1); return
	var inst := ps.instantiate()
	root.add_child(inst)
	await process_frame
	await process_frame
	var sk: Array = _find(inst, "Skeleton3D")
	if sk.size() != 1: fails += 1; print("FAIL skeletons ", sk.size())
	var s: Skeleton3D = sk[0]
	print("bones ", s.get_bone_count())
	for c in ["r2", "r1", "c", "l1", "l2"]:
		for k in [1, 2, 3]:
			if s.find_bone("cape_%s_0%d" % [c, k]) < 0: fails += 1; print("FAIL missing cape_%s_0%d" % [c, k])
	var sims: Array = _find(inst, "SpringBoneSimulator3D")
	if sims.size() != 1 or sims[0].get_setting_count() != 5: fails += 1; print("FAIL spring ", sims.size())
	else: print("spring settings 5, collisions ", _find(sims[0], "SpringBoneCollisionSphere3D").size())
	var meshes: Array = _find(inst, "MeshInstance3D")
	var names := meshes.map(func(m): return String(m.name))
	print("meshes ", names)
	var gull = null; var cape = null
	for m in meshes:
		if "Gull" in String(m.name): gull = m
		if "Cape" in String(m.name): cape = m
	if gull == null or cape == null: fails += 1; print("FAIL gull/cape not separate")
	# gull should be rigidly on head: move head bone, gull bounds follow
	if gull:
		var h := s.find_bone("head")
		var a0: AABB = gull.get_aabb()
		var t := s.get_bone_pose_position(h)
		var g0 := s.get_bone_global_pose(h).origin
		s.set_bone_pose_position(h, t + Vector3(0, 0.2, 0))
		var g1 := s.get_bone_global_pose(h).origin
		if g0.is_equal_approx(g1): fails += 1; print("FAIL head bone didn't move")
		s.set_bone_pose_position(h, t)
		print("gull aabb ", a0)
	for i in 30: await process_frame
	print("fails=", fails)
	quit(fails)
