extends SceneTree
## Walk-cloth v2: Ingrid skirt+apron chains, Pages coat chains, Tobias slither spring.
## Finkman v8 stays the five-chain cape and is only read here.
func _find(n: Node, cls: String) -> Array:
	var out: Array = []
	if n.is_class(cls):
		out.append(n)
	for c in n.get_children():
		out.append_array(_find(c, cls))
	return out

func _skel(inst: Node) -> Skeleton3D:
	var sk: Array = _find(inst, "Skeleton3D")
	return sk[0] if sk.size() else null

func _initialize() -> void:
	var fails := 0
	fails += await _check_chains("res://scenes/characters_rig_v1/ingrid_rig_v2.tscn", "ClothSpring", 8, ["skirt_c_01", "skirt_c_03", "apron_c_01", "apron_l_03"])
	fails += await _check_chains("res://scenes/characters_rig_v1/pages_rig_v2.tscn", "CoatSpring", 5, ["coat_c_01", "coat_r2_03", "coat_l2_01"])
	fails += await _check_tobias()
	fails += await _check_finkman_untouched()
	var v1: PackedScene = load("res://scenes/characters_rig_v1/ingrid_rig_v1.tscn")
	var old := v1.instantiate()
	root.add_child(old)
	await process_frame
	var old_skel := _skel(old)
	if old_skel == null:
		fails += 1
		print("FAIL v1 ingrid did not load")
	elif old_skel.find_bone("skirt_c_01") >= 0:
		fails += 1
		print("FAIL v1 ingrid gained skirt bones")
	print("CLOTH RESULT fails=", fails)
	quit(fails)

func _check_chains(path: String, sim_name: String, count: int, bones: Array) -> int:
	var fails := 0
	var ps: PackedScene = load(path)
	if ps == null:
		print("FAIL load ", path)
		return 1
	var inst := ps.instantiate()
	root.add_child(inst)
	await process_frame
	await process_frame
	var skel := _skel(inst)
	if skel == null:
		print("FAIL no skeleton ", path)
		return 1
	for b in bones:
		if skel.find_bone(b) < 0:
			fails += 1
			print("FAIL missing ", b)
	var sims: Array = _find(inst, "SpringBoneSimulator3D")
	if sims.size() != 1 or sims[0].name != sim_name or sims[0].get_setting_count() != count:
		fails += 1
		print("FAIL spring ", path, " ", sims.size(), " ", sims[0].get_setting_count() if sims.size() else -1)
	else:
		print("OK ", path, " settings ", count, " collisions ", _find(sims[0], "SpringBoneCollisionSphere3D").size())
	inst.queue_free()
	return fails

func _check_tobias() -> int:
	var fails := 0
	var ps: PackedScene = load("res://scenes/characters_rig_v1/old_tobias_rig_v2.tscn")
	var inst := ps.instantiate()
	root.add_child(inst)
	await process_frame
	await process_frame
	var skel := _skel(inst)
	if skel == null:
		print("FAIL tobias no skeleton")
		inst.queue_free()
		return 1
	var sims: Array = _find(inst, "SpringBoneSimulator3D")
	if sims.size() != 1 or sims[0].get_setting_count() != 1:
		fails += 1
		print("FAIL tobias spring")
	elif sims[0].get_root_bone_name(0) != "spine_05" or sims[0].get_end_bone_name(0) != "spine_09":
		fails += 1
		print("FAIL tobias chain ", sims[0].get_root_bone_name(0), sims[0].get_end_bone_name(0))
	var tip := skel.find_bone("spine_09")
	inst.play_walk(true)
	var ys: Array = []
	for _i in 150:
		await process_frame
		ys.append(skel.get_bone_global_pose(tip).origin.y)
	var lo: float = ys[0]
	var hi: float = ys[0]
	for y in ys:
		lo = min(lo, y)
		hi = max(hi, y)
	var span: float = hi - lo
	print("tobias tail Y span ", span)
	# Rest pose is nearly straight. A stronger slither lifts the tail well clear of that.
	if span < 0.10:
		fails += 1
		print("FAIL tobias slither too small ", span)
	else:
		print("OK tobias slither span ", span)
	inst.queue_free()
	return fails

func _check_finkman_untouched() -> int:
	var ps: PackedScene = load("res://scenes/characters_rig_v1/finkman_rig_v8.tscn")
	var inst := ps.instantiate()
	root.add_child(inst)
	await process_frame
	await process_frame
	var sims: Array = _find(inst, "SpringBoneSimulator3D")
	var skel := _skel(inst)
	var fails := 0
	if skel == null or sims.size() != 1 or sims[0].get_setting_count() != 5 or skel.find_bone("cape_c_03") < 0:
		fails = 1
		print("FAIL finkman v8 changed")
	else:
		print("OK finkman v8 still 5 cape chains")
	if skel.find_bone("skirt_c_01") >= 0 or skel.find_bone("coat_c_01") >= 0:
		fails += 1
		print("FAIL finkman gained other cloth bones")
	inst.queue_free()
	return fails
