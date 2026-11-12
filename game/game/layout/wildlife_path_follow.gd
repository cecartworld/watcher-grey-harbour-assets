class_name GHWildlifePathFollow
extends Node3D
## Ping-pong a short polyline for one unrigged wildlife mesh.
## No partner, no speech, no walk clip. The node rides the path; Bob is a
## type bob (scuttle, hop, wriggle, drift, glide, waddle), not a skeleton.

const ARRIVE := 0.05

var speed := 0.25
var points: PackedVector3Array = PackedVector3Array()
var motion := "scuttle"
var amp := 0.03
var home := Vector3.ZERO
var bob: Node3D

var _i := 0
var _dir := 1
var _phase := 0.0
var _seg_len := 1.0

func setup(pts: PackedVector3Array, kind: String, spd: float, bob_amp: float, phase := 0.0) -> void:
	points = pts
	motion = kind
	speed = spd
	amp = bob_amp
	_dir = 1
	_phase = phase
	_i = 1 if points.size() > 1 else 0
	if points.size():
		home = points[0]
		global_position = points[0]
	_seg_len = _flat_to_target()

func _process(dt: float) -> void:
	advance(dt)

func advance(dt: float) -> void:
	if points.size() < 2:
		_pose(dt, 0.0)
		return
	var tgt := points[_i]
	var flat := Vector3(tgt.x - global_position.x, 0.0, tgt.z - global_position.z)
	var dist := flat.length()
	if dist < ARRIVE:
		_step()
		_pose(dt, 0.0)
		return
	var step := minf(speed * dt, dist)
	var dirv := flat / dist
	global_position += dirv * step
	global_position.y = lerpf(global_position.y, tgt.y, clampf(step / dist, 0.0, 1.0))
	rotation.y = atan2(dirv.x, dirv.z)
	var along := 1.0 - (dist - step) / maxf(_seg_len, 0.001)
	_pose(dt, along)

func _flat_to_target() -> float:
	if points.size() < 2:
		return 1.0
	var tgt := points[_i]
	return maxf(Vector2(tgt.x - global_position.x, tgt.z - global_position.z).length(), 0.001)

func _step() -> void:
	var n := _i + _dir
	if n < 0 or n >= points.size():
		_dir = -_dir
		n = _i + _dir
	_i = clampi(n, 0, points.size() - 1)
	_seg_len = _flat_to_target()

func _pose(dt: float, along: float) -> void:
	_phase += dt
	if bob == null:
		return
	var y := 0.0
	var x := 0.0
	var roll := 0.0
	var u := clampf(along, 0.0, 1.0)
	match motion:
		"scuttle":
			y = absf(sin(_phase * 16.0)) * amp
			roll = sin(_phase * 16.0) * 0.18
		"hop":
			y = sin(u * PI) * amp
		"wriggle":
			x = sin(_phase * 9.0) * amp
			y = absf(sin(_phase * 18.0)) * amp * 0.35
			roll = sin(_phase * 9.0) * 0.22
		"drift":
			y = sin(_phase * 1.3) * amp
		"glide":
			y = sin(u * PI) * amp
		"waddle":
			roll = sin(_phase * 7.0) * 0.22
			y = absf(sin(_phase * 7.0)) * amp
		_:
			y = sin(_phase * 2.0) * amp
	bob.position = Vector3(x, y, 0.0)
	bob.rotation = Vector3(0.0, 0.0, roll)
