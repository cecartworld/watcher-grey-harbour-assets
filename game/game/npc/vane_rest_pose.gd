class_name GHVaneRestPose
extends RefCounted
## vane_rig_v1: 53-bone skin, ZERO AnimationPlayer clips shipped (Arthur phone-LOD = T-pose bind).
## Lookout rest via persistent set_bone_global_pose_override: arms hang, head to horizon.
## No new animation asset files. (Runtime AnimationPlayer alternate tried; override is the reliable deform path.)

static func apply(root: Node3D) -> bool:
	if root == null: return false
	var found: Array = root.find_children("*", "Skeleton3D", true, false)
	if found.is_empty(): return false
	var skel: Skeleton3D = found[0]
	# Drop any prior runtime rest player
	var old := skel.get_node_or_null("VaneRestPlayer")
	if old: old.queue_free()
	for ap in root.find_children("*", "AnimationPlayer", true, false):
		if String(ap.name) != "VaneRestPlayer":
			(ap as AnimationPlayer).stop()
	if skel.has_method("clear_bones_global_pose_override"):
		skel.clear_bones_global_pose_override()
	skel.reset_bone_poses()
	skel.force_update_all_bone_transforms()
	var b := root.global_transform.basis.orthonormalized()
	var F: Vector3 = b.z
	var U: Vector3 = b.y
	var R: Vector3 = -b.x
	for s in [1.0, -1.0]:
		var side := "l" if s > 0 else "r"
		_aim_override(skel, "upperarm_" + side, "lowerarm_" + side, (-U * 1.0 + F * 0.08 - R * s * 0.04).normalized())
		_aim_override(skel, "lowerarm_" + side, "hand_" + side, (-U * 0.7 + F * 0.4 - R * s * 0.06).normalized())
		var finger := "middle_01_" + side
		if skel.find_bone(finger) >= 0:
			_aim_override(skel, "hand_" + side, finger, (-U * 0.35 + F * 0.25).normalized())
	if skel.find_bone("neck_01") >= 0:
		_aim_override(skel, "spine_03", "neck_01", (U * 0.12 + F).normalized())
		_aim_override(skel, "neck_01", "head", (U * 0.28 + F).normalized())
	else:
		_aim_override(skel, "spine_03", "head", (U * 0.2 + F).normalized())
	skel.force_update_all_bone_transforms()
	return true

static func _aim_override(skel: Skeleton3D, b: String, c: String, world_dir: Vector3) -> void:
	var bi := skel.find_bone(b)
	var ci := skel.find_bone(c)
	if bi < 0 or ci < 0: return
	skel.force_update_all_bone_transforms()
	var gp := skel.get_bone_global_pose(bi)
	var d := (skel.get_bone_global_pose(ci).origin - gp.origin).normalized()
	var tt := (skel.global_transform.basis.inverse() * world_dir).normalized()
	if d.is_zero_approx() or tt.is_zero_approx() or d.dot(tt) > 0.9995: return
	var q := Quaternion(d, tt)
	skel.set_bone_global_pose_override(bi, Transform3D(Basis(q) * gp.basis, gp.origin), 1.0, true)
	skel.force_update_all_bone_transforms()

static func has_clips(root: Node3D) -> Array:
	var out: Array = []
	for ap in root.find_children("*", "AnimationPlayer", true, false):
		if String(ap.name) == "VaneRestPlayer": continue
		for nm in (ap as AnimationPlayer).get_animation_list():
			out.append(String(nm))
	return out

static func bone_count(root: Node3D) -> int:
	var found: Array = root.find_children("*", "Skeleton3D", true, false)
	if found.is_empty(): return 0
	return (found[0] as Skeleton3D).get_bone_count()

static func upperarm_dir_y(root: Node3D, side := "l") -> float:
	var found: Array = root.find_children("*", "Skeleton3D", true, false)
	if found.is_empty(): return 999.0
	var skel: Skeleton3D = found[0]
	skel.force_update_all_bone_transforms()
	var ui := skel.find_bone("upperarm_" + side)
	var li := skel.find_bone("lowerarm_" + side)
	if ui < 0 or li < 0: return 999.0
	var u: Vector3 = skel.global_transform * skel.get_bone_global_pose(ui).origin
	var l: Vector3 = skel.global_transform * skel.get_bone_global_pose(li).origin
	return (l - u).normalized().y
