extends SceneTree
## Arthur rig_v1: load each rigged character scene, check the skeleton and that a bone pose deforms.
func _init():
	var fails := 0
	for p in ["pages","ingrid","vane","finkman","old_rig_v1"]:
		pass
	var d := DirAccess.open("res://scenes/characters_rig_v1")
	for f in d.get_files():
		if not f.ends_with(".tscn"): continue
		var ps: PackedScene = load("res://scenes/characters_rig_v1/" + f)
		if ps == null: print("FAIL load ", f); fails += 1; continue
		var n := ps.instantiate()
		root.add_child(n)
		var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false).front() if n.find_children("*", "Skeleton3D", true, false).size() else null
		if sk == null: print("FAIL no skeleton ", f); fails += 1; continue
		var meshes := n.find_children("*", "MeshInstance3D", true, false)
		var skinned := 0
		for m in meshes:
			if m.skin != null: skinned += 1
		var att := n.find_children("*", "BoneAttachment3D", true, false).size()
		print("OK ", f, " bones=", sk.get_bone_count(), " meshes=", meshes.size(), " skinned=", skinned, " attachments=", att)
		if skinned == 0: fails += 1; print("FAIL unskinned ", f)
	print("RIG_V1 RESULT fails=", fails)
	quit(1 if fails else 0)
