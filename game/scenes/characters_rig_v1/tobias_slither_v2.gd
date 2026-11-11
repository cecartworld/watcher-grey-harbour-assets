extends Node3D
## Old Tobias v2: a stronger walk-slither on the existing spine, plus a tail spring
## in the Finkman v8 style (one chain, not a new cloth solver). The eel rig is only
## spine_01..spine_09, so the chain reuses those bones. Nothing here runs until
## play_walk() — standing idle stays the rest pose.
@export var slither_deg := 24.0
@export var yaw_deg := 11.0
@export var hz := 0.85
@export var spring_stiffness := 0.9
@export var spring_drag := 0.38
var sim: SpringBoneSimulator3D
var skel: Skeleton3D
var walking := false
var _t := 0.0
var _pitch := Vector3(1, 0, 0)
var _yaw := Vector3(0, 0, 1)

func _ready() -> void:
	skel = _find_skel(self)
	if skel == null:
		push_warning("tobias v2: no Skeleton3D")
		return
	_pick_axes()
	sim = SpringBoneSimulator3D.new()
	sim.name = "SlitherSpring"
	skel.add_child(sim)
	sim.set_setting_count(1)
	sim.set_root_bone_name(0, "spine_05")
	sim.set_end_bone_name(0, "spine_09")
	sim.set_extend_end_bone(0, true)
	sim.set_end_bone_length(0, 0.06)
	sim.set_stiffness(0, spring_stiffness)
	sim.set_drag(0, spring_drag)
	sim.set_gravity(0, 0.0)
	sim.set_radius(0, 0.02)

## Turn the walk slither on or off. Off snaps the spine back to rest.
func play_walk(on := true) -> void:
	walking = on
	if not on:
		_t = 0.0
		_clear_pose()

func _process(delta: float) -> void:
	if skel == null or not walking:
		return
	_t += delta
	for i in 9:
		var idx := skel.find_bone("spine_%02d" % (i + 1))
		if idx < 0:
			continue
		var along := float(i) / 8.0
		var amp := deg_to_rad(slither_deg) * lerpf(0.28, 1.0, along)
		var phase := TAU * hz * _t - float(i) * 0.78
		var pitch := sin(phase) * amp
		var yaw := sin(phase + 0.7) * deg_to_rad(yaw_deg) * along
		skel.set_bone_pose_rotation(idx, Quaternion(_pitch, pitch) * Quaternion(_yaw, yaw))

func _clear_pose() -> void:
	if skel == null:
		return
	for i in 9:
		var idx := skel.find_bone("spine_%02d" % (i + 1))
		if idx >= 0:
			skel.set_bone_pose_rotation(idx, Quaternion.IDENTITY)

## Local axis that lifts the tail is the slither pitch. The other horizontal axis is the yaw.
func _pick_axes() -> void:
	var idx := skel.find_bone("spine_04")
	var tip := skel.find_bone("spine_09")
	if idx < 0 or tip < 0:
		return
	skel.force_update_all_bone_transforms()
	var base := skel.get_bone_global_pose(tip).origin
	var best_up := Vector3(1, 0, 0)
	var best_dy := 0.0
	var scored: Array = []
	for axis in [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]:
		skel.set_bone_pose_rotation(idx, Quaternion(axis, 0.45))
		skel.force_update_all_bone_transforms()
		var d: Vector3 = skel.get_bone_global_pose(tip).origin - base
		scored.append([axis, d])
		if abs(d.y) > best_dy:
			best_dy = abs(d.y)
			best_up = axis
		skel.set_bone_pose_rotation(idx, Quaternion.IDENTITY)
	skel.force_update_all_bone_transforms()
	_pitch = best_up
	var best_yaw := Vector3(0, 0, 1)
	var best_lat := -1.0
	for row in scored:
		var axis: Vector3 = row[0]
		if axis == best_up:
			continue
		var d: Vector3 = row[1]
		var lat: float = Vector2(d.x, d.z).length()
		if lat > best_lat:
			best_lat = lat
			best_yaw = axis
	_yaw = best_yaw
	print("[tobias] pitch axis ", _pitch, " yaw axis ", _yaw, " tip lift ", best_dy)

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var s := _find_skel(c)
		if s:
			return s
	return null
