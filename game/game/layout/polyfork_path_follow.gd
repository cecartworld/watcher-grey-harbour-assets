class_name GHPolyforkPathFollow
extends Node3D
## One reusable walker for every Polyfork background extra. No collider, no Popochiu dialogue:
## ping-pongs a polyline, and when it meets its partner at the shared index both stop, face each other,
## and play a murmur with no overhead text (GHAmbientLife). The Walk clip is driven manually so tests can scrub time.
const ARRIVE := 0.16
const CHAT_S := 4.0
const WAIT_S := 2.4
const COOL_S := 8.0
const WALK := 0
const WAIT := 1
const CHAT := 2

var speed := 0.62
var points: PackedVector3Array = PackedVector3Array()
var meet := -1
var partner_name := ""
var murmur := ""
var state := WALK
var did_chat := false
var walk_tracks := 0
var anim: AnimationPlayer
var label: Label3D
var model: Node3D

var _i := 0
var _dir := 1
var _wait := 0.0
var _chat := 0.0
var _cool := 0.0
var _bob := 0.0
var _foot_y := 0.0

func setup(pts: PackedVector3Array, meet_i: int, partner: String, start_i: int, dir: int, line: String, spd: float) -> void:
	points = pts
	meet = meet_i
	partner_name = partner
	speed = spd
	_dir = dir if dir != 0 else 1
	_i = clampi(start_i, 0, maxi(points.size() - 1, 0))
	murmur = line
	if points.size():
		global_position = points[_i]
	if label:
		label.text = ""
		label.visible = false

func _process(dt: float) -> void:
	advance(dt)

func advance(dt: float) -> void:
	if points.size() < 2:
		return
	if _cool > 0.0:
		_cool = maxf(_cool - dt, 0.0)
	match state:
		CHAT:
			_chat -= dt
			_face_partner()
			if _chat <= 0.0:
				_end_chat()
		WAIT:
			_wait += dt
			_face_partner()
			if not _try_chat() and _wait >= WAIT_S:
				state = WALK
				_step()
		_:
			_walk(dt)

func _walk(dt: float) -> void:
	var tgt := points[_i]
	var flat := Vector3(tgt.x - global_position.x, 0.0, tgt.z - global_position.z)
	var dist := flat.length()
	if dist < ARRIVE:
		if _i == meet and _cool <= 0.0:
			if _try_chat():
				return
			# only hold if the partner is already close; a far partner must not freeze the loop
			if _partner_close():
				state = WAIT
				_wait = 0.0
				_hold_pose()
				return
		_step()
		return
	var step := minf(speed * dt, dist)
	var dirv := flat / dist
	global_position += dirv * step
	global_position.y = lerpf(global_position.y, tgt.y, clampf(step / dist, 0.0, 1.0))
	rotation.y = atan2(dirv.x, dirv.z)
	if anim and walk_tracks > 0 and state == WALK:
		anim.advance(dt)
	elif model:
		_bob += dt
		model.position.y = _foot_y + sin(_bob * 7.0) * 0.035

func _step() -> void:
	var n := _i + _dir
	if n < 0 or n >= points.size():
		_dir = -_dir
		n = _i + _dir
	_i = clampi(n, 0, points.size() - 1)

func _partner() -> GHPolyforkPathFollow:
	if partner_name == "":
		return null
	var p := get_parent()
	if p == null:
		return null
	return p.get_node_or_null(partner_name) as GHPolyforkPathFollow

func _at_meet() -> bool:
	if meet < 0 or meet >= points.size():
		return false
	var m := points[meet]
	return Vector2(global_position.x, global_position.z).distance_to(Vector2(m.x, m.z)) <= ARRIVE + 0.08

func _partner_close() -> bool:
	var p := _partner()
	if p == null or p._cool > 0.0 or p.meet < 0:
		return false
	if p.state == CHAT or p.state == WAIT:
		return true
	return global_position.distance_to(p.global_position) < 3.2

func _try_chat() -> bool:
	var p := _partner()
	if p == null or murmur == "" or _cool > 0.0 or p._cool > 0.0:
		return false
	if not (_at_meet() and (p._at_meet() or p.state == WAIT or p.state == CHAT)):
		return false
	_start_chat()
	if p.state != CHAT:
		p._start_chat()
	return true

func _start_chat() -> void:
	state = CHAT
	_chat = CHAT_S
	did_chat = true
	_hold_pose()
	_face_partner()
	if label:
		label.text = ""
		label.visible = false
	if murmur != "":
		GHAmbientLife.play(self, name)

func _end_chat() -> void:
	state = WALK
	_cool = COOL_S
	if label:
		label.visible = false
	_step()

func _face_partner() -> void:
	var p := _partner()
	if p == null:
		return
	var to := p.global_position - global_position
	if Vector2(to.x, to.z).length() > 0.05:
		rotation.y = atan2(to.x, to.z)

func _hold_pose() -> void:
	pass

static func reversed_line(s: String) -> String:
	var out := ""
	for i in range(s.length() - 1, -1, -1):
		out += s[i]
	return out
