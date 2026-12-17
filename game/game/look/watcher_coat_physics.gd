class_name GHWatcherCoatPhysics
extends Node
## Runtime coat for the 47-bone Watcher (8 hem chains × 3 bones).
## Godot 4.7 SpringBoneSimulator3D can do per-joint stiffness, external_force and sphere collisions,
## but it has no angle limit, so a fast turn or a leg push can spike the hem, and its modifier pass
## is not a fixed step we can assert headlessly. This verlet/spring runs after the AnimationPlayer
## (process_priority 100) and overwrites coat poses, so baked coat keys cannot fight it.
## World-space verlet supplies walk trail, stop swing and turn lag. Per-depth stiffness, damping
## and angle limits plus thigh/calf capsules keep the hem cloth-like.

const CHAIN_N := 8
const DEPTH_N := 3
## Per depth, tuned at 60 Hz: upper coat stays with the body, the hem follows through.
const STIFF := [0.40, 0.16, 0.055]
const DAMP := [0.78, 0.86, 0.80]
const ANGLE := [0.40, 0.68, 0.95] # radians, about 23 / 39 / 54 deg
const LEGS := [
	["thigh_l", "calf_l", 0.068],
	["calf_l", "foot_l", 0.052],
	["thigh_r", "calf_r", 0.068],
	["calf_r", "foot_r", 0.052],
]

var _skel: Skeleton3D
var _chains: Array = []
var _pelvis := -1
var _t := 0.0
var _speed := 0.0
var _yaw_rate := 0.0
var _prev_origin := Vector3.ZERO
var _prev_yaw := 0.0
var _ready_kin := false

func _ready() -> void:
	process_priority = 100
	_skel = get_parent() as Skeleton3D
	if _skel == null:
		return
	_pelvis = _skel.find_bone("pelvis")
	for i in CHAIN_N:
		var bones: Array = []
		var ok := true
		for k in DEPTH_N:
			var b := _skel.find_bone("coat_%d_%d" % [i, k])
			if b < 0:
				ok = false
				break
			bones.append(b)
		if not ok:
			continue
		_chains.append({"bones": bones, "pts": [], "prev": []})
	_silence_baked_coat()
	reset()

## Baked coat keys (Walk / StopTurn) would overwrite the simulation every frame. Leave the clips
## on the body bones and turn the hem tracks off.
func _silence_baked_coat() -> void:
	var root := _skel.get_parent()
	if root == null:
		return
	var ap := root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null:
		return
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		for nm in lib.get_animation_list():
			var anim := lib.get_animation(nm)
			for t in anim.get_track_count():
				var bone := str(anim.track_get_path(t)).get_slice(":", 1)
				if bone.begins_with("coat_"):
					anim.track_set_enabled(t, false)

func _process(delta: float) -> void:
	step(delta)

## Snap the hem back to the current rest drape (used after a teleport).
func reset() -> void:
	_ready_kin = false
	_speed = 0.0
	_yaw_rate = 0.0
	if _skel == null:
		return
	_prev_origin = _skel.global_position
	_prev_yaw = _yaw_of(_skel.global_transform.basis)
	for c in _chains:
		var rest: Array = _rest_locals(c["bones"])
		var world: Array = []
		for p in rest:
			world.append(_to_world(p))
		c["pts"] = world
		c["prev"] = world.duplicate()
	_apply_chains()

## One deterministic step. dt is clamped so a hitch cannot explode the hem.
func step(dt: float) -> void:
	if _skel == null or _chains.is_empty():
		return
	dt = clampf(dt, 0.0, 0.05)
	if dt <= 0.0:
		return
	_t += dt
	var origin := _skel.global_position
	if not _ready_kin:
		_prev_origin = origin
		_prev_yaw = _yaw_of(_skel.global_transform.basis)
		_ready_kin = true
		reset()
		_ready_kin = true
		return
	var vel := (origin - _prev_origin) / dt
	_speed = vel.length()
	var yaw := _yaw_of(_skel.global_transform.basis)
	_yaw_rate = wrapf(yaw - _prev_yaw, -PI, PI) / dt
	_prev_origin = origin
	_prev_yaw = yaw
	# Act 3 reparents the body and tests teleport the player. That is not cloth motion.
	if _speed > 8.0:
		reset()
		return
	_skel.force_update_all_bone_transforms()
	for c in _chains:
		_integrate_chain(c, dt)
	_apply_chains()
	_skel.force_update_all_bone_transforms()

func _integrate_chain(c: Dictionary, dt: float) -> void:
	var bones: Array = c["bones"]
	var rest: Array = _rest_locals(bones)
	if rest.size() != DEPTH_N + 1:
		return
	var pts: Array = c["pts"]
	var prev: Array = c["prev"]
	if pts.size() != rest.size():
		var world: Array = []
		for p in rest:
			world.append(_to_world(p))
		c["pts"] = world
		c["prev"] = world.duplicate()
		return
	var nxt: Array = []
	nxt.resize(rest.size())
	nxt[0] = _to_world(rest[0])
	for j in range(1, rest.size()):
		var cur: Vector3 = pts[j]
		var old: Vector3 = prev[j]
		var keep := pow(DAMP[j - 1], dt / (1.0 / 60.0))
		var delta := (cur - old) * keep
		if delta.length() > 0.22:
			delta = delta.normalized() * 0.22
		var acc := _accel(rest[j])
		var predicted := cur + delta + acc * dt * dt
		if not (is_finite(predicted.x) and is_finite(predicted.y) and is_finite(predicted.z)):
			predicted = _to_world(rest[j])
		nxt[j] = predicted
	var local: Array = []
	for p in nxt:
		local.append(_to_skel(p))
	for j in range(1, local.size()):
		var k := 1.0 - pow(1.0 - STIFF[j - 1], dt / (1.0 / 60.0))
		local[j] = (local[j] as Vector3).lerp(rest[j], k)
	for _i in 3:
		for j in range(1, local.size()):
			var L: float = (rest[j] as Vector3).distance_to(rest[j - 1])
			local[j] = _along(local[j - 1], local[j], L)
			local[j] = _clamp_angle(local[j - 1], local[j], rest[j - 1], rest[j], ANGLE[j - 1])
			local[j] = _collide(local[j])
			local[j] = _along(local[j - 1], local[j], L)
			local[j] = _clamp_angle(local[j - 1], local[j], rest[j - 1], rest[j], ANGLE[j - 1])
	c["prev"] = pts
	var world_out: Array = []
	for p in local:
		world_out.append(_to_world(p))
	c["pts"] = world_out
	c["local"] = local

func _apply_chains() -> void:
	for c in _chains:
		var local: Array = c.get("local", [])
		if local.size() != DEPTH_N + 1:
			var rest: Array = _rest_locals(c["bones"])
			if rest.size() != DEPTH_N + 1:
				continue
			local = rest
		_aim_chain(c["bones"], local)

func _aim_chain(bones: Array, pts: Array) -> void:
	var parent := _skel.get_bone_parent(bones[0])
	var parent_xf := _skel.get_bone_global_pose(parent) if parent >= 0 else Transform3D.IDENTITY
	for j in DEPTH_N:
		var rest := _skel.get_bone_rest(bones[j])
		var dir: Vector3 = pts[j + 1] - pts[j]
		# Godot 4.7 stores the pose rotation as the full local rotation (it starts equal to
		# the rest basis), not as an offset. Swing the rest basis onto `dir` and write that.
		var parent_b := parent_xf.basis.orthonormalized()
		var rest_b := (parent_b * rest.basis).orthonormalized()
		var swung := _swing_y(rest_b, dir)
		var q := (parent_b.inverse() * swung).get_rotation_quaternion()
		_skel.set_bone_pose_rotation(bones[j], q)
		_skel.force_update_all_bone_transforms()
		parent_xf = _skel.get_bone_global_pose(bones[j])

func _accel(local_p: Vector3) -> Vector3:
	var idle := clampf(1.0 - _speed / 1.3, 0.22, 1.0)
	var breeze := Vector3(
		sin(_t * 1.55) * 0.62 + sin(_t * 0.43 + 1.1) * 0.28,
		0.0,
		cos(_t * 1.07 + 0.4) * 0.48)
	var acc := Vector3(0, -1.6, 0) + breeze * 6.5 * idle
	if absf(_yaw_rate) > 0.35 and _pelvis >= 0:
		var pel: Vector3 = _skel.get_bone_global_pose(_pelvis).origin
		var off := Vector3(local_p.x - pel.x, 0.0, local_p.z - pel.z)
		var radius := off.length()
		if radius > 0.03:
			var dir := _skel.global_transform.basis * off
			dir.y = 0.0
			if dir.length() > 0.001:
				# omega^2 * r, lightly, so a turn opens the hem without turning it into a bell
				acc += dir.normalized() * (_yaw_rate * _yaw_rate) * radius * 0.55
	return acc

func _rest_locals(bones: Array) -> Array:
	var parent := _skel.get_bone_parent(bones[0])
	var xf := _skel.get_bone_global_pose(parent) if parent >= 0 else Transform3D.IDENTITY
	var pts: Array = []
	for b in bones:
		xf = xf * _skel.get_bone_rest(b)
		pts.append(xf.origin)
	var leaf: float = _skel.get_bone_rest(bones[DEPTH_N - 1]).origin.length()
	if leaf < 0.02:
		leaf = 0.17
	pts.append(pts[DEPTH_N - 1] + xf.basis.y.normalized() * leaf)
	return pts

func _collide(p: Vector3) -> Vector3:
	for spec in LEGS:
		var a := _skel.find_bone(spec[0])
		var b := _skel.find_bone(spec[1])
		if a < 0 or b < 0:
			continue
		p = _push(p, _skel.get_bone_global_pose(a).origin, _skel.get_bone_global_pose(b).origin, float(spec[2]))
	return p

func _push(p: Vector3, a: Vector3, b: Vector3, radius: float) -> Vector3:
	var ab := b - a
	var ab2 := ab.length_squared()
	var t := 0.0 if ab2 < 1e-8 else clampf((p - a).dot(ab) / ab2, 0.0, 1.0)
	var c := a + ab * t
	var d := p - c
	var dist := d.length()
	if dist >= radius:
		return p
	if dist < 1e-5:
		d = Vector3(p.x - a.x, 0.0, p.z - a.z)
		if d.length() < 1e-4:
			d = Vector3.RIGHT
	return c + d.normalized() * radius

func _along(a: Vector3, b: Vector3, length: float) -> Vector3:
	var d := b - a
	if d.length() < 1e-6:
		d = Vector3.DOWN
	return a + d.normalized() * length

func _clamp_angle(a: Vector3, b: Vector3, ra: Vector3, rb: Vector3, max_ang: float) -> Vector3:
	var dir := b - a
	var rest := rb - ra
	var L := dir.length()
	if L < 1e-6 or rest.length() < 1e-6:
		return b
	var q := Quaternion(rest.normalized(), dir.normalized())
	if _q_angle(q) <= max_ang:
		return b
	var axis := Vector3(q.x, q.y, q.z)
	if axis.length() < 1e-6:
		return a + rest.normalized() * L
	return a + (Basis(axis.normalized(), max_ang) * rest.normalized()) * L

func _q_angle(q: Quaternion) -> float:
	return 2.0 * acos(clampf(absf(q.w), 0.0, 1.0))

## Rotate `rest_b` so its Y axis points along `dir`, keeping the bone's roll.
func _swing_y(rest_b: Basis, dir: Vector3) -> Basis:
	if dir.length() < 1e-6:
		return rest_b
	var want := dir.normalized()
	var from := rest_b.y.normalized()
	var d := clampf(from.dot(want), -1.0, 1.0)
	if d > 0.9999:
		return rest_b
	var swing := Quaternion.IDENTITY
	if d < -0.9999:
		var axis := rest_b.x.normalized()
		swing = Quaternion(axis, PI)
	else:
		swing = Quaternion(from, want)
	return (Basis(swing) * rest_b).orthonormalized()

func _to_world(p: Vector3) -> Vector3:
	return _skel.global_transform * p

func _to_skel(p: Vector3) -> Vector3:
	return _skel.global_transform.affine_inverse() * p

func _yaw_of(b: Basis) -> float:
	var f := b.z
	return atan2(f.x, f.z)
