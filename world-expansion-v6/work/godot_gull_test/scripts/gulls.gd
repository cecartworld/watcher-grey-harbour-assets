extends Node3D
## Seagulls: every 20-90 s (random) a single gull or a small flock (up to 5) flies past the player, high over the
## water, alternating flapping bursts and glides, banking a little, now and then crying (CC0 BigSoundBank cries in
## assets/sounds/gulls/). Between flocks an occasional distant cry drifts in from the fog.
## Cheap on purpose (mobile): each gull is 7 tiny MeshInstances built in code (~150 tris), no shadows, one shared
## material, no physics; at most one flock alive at a time.

@export var target: Node3D                       ## usually the Player; flocks are aimed to pass near it
@export var interval_min := 20.0
@export var interval_max := 90.0
@export var distant_cry_min := 25.0
@export var distant_cry_max := 70.0
@export var cry_volume_db := -6.0
@export var enabled := true

const CRIES := [preload("res://assets/sounds/gulls/gull_cry_1.ogg"), preload("res://assets/sounds/gulls/gull_cry_2.ogg"),
	preload("res://assets/sounds/gulls/gull_cry_3.ogg"), preload("res://assets/sounds/gulls/gull_cry_4.ogg")]

var _next := 0.0
var _next_cry := 0.0
var _flock: Array = []        # [{node, wings:[l_in, l_out, r_in, r_out], phase, flap_t, gliding, offset}]
var _flock_root: Node3D
var _dir := Vector3.ZERO
var _speed := 8.0
var _t := 0.0
var _flock_cries := 0
var _mat: StandardMaterial3D
var _distant: AudioStreamPlayer3D


func _ready() -> void:
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.roughness = 0.9
	_distant = AudioStreamPlayer3D.new()
	_distant.unit_size = 12.0
	_distant.max_distance = 140.0
	_distant.volume_db = cry_volume_db - 6.0
	add_child(_distant)
	_next = randf_range(6.0, 20.0)    # the first pass comes a bit sooner
	_next_cry = randf_range(distant_cry_min, distant_cry_max)


# ---------------------------------------------------------------- the bird

static func _wing_mesh(span: float, root_w: float, tip_w: float, c_root: Color, c_tip: Color) -> ArrayMesh:
	# a flat tapered quad along +X, swept back a little; vertex colours darken toward the tip
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(0, 0, -root_w * 0.5); var b := Vector3(0, 0, root_w * 0.5)
	var c := Vector3(span, 0, tip_w * 0.5 + 0.03); var d := Vector3(span, 0, -tip_w * 0.5 + 0.05)
	for v in [[a, c_root], [b, c_root], [c, c_tip], [a, c_root], [c, c_tip], [d, c_tip]]:
		st.set_color(v[1]); st.set_normal(Vector3.UP); st.add_vertex(v[0])
	return st.commit()


func _part(mesh: Mesh, parent: Node3D, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos; mi.rotation = rot; mi.scale = scl
	parent.add_child(mi)
	return mi


func _colored(m: PrimitiveMesh, col: Color) -> ArrayMesh:
	var am := ArrayMesh.new()
	var arr := m.get_mesh_arrays()
	var n: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var cols := PackedColorArray(); cols.resize(n); cols.fill(col)
	arr[Mesh.ARRAY_COLOR] = cols
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


func _make_gull(s: float) -> Dictionary:
	var root := Node3D.new()
	root.scale = Vector3.ONE * s
	var white := Color(0.86, 0.88, 0.9); var grey := Color(0.55, 0.58, 0.62); var dark := Color(0.12, 0.13, 0.15)
	var body := CapsuleMesh.new(); body.radius = 0.07; body.height = 0.4; body.radial_segments = 6; body.rings = 2
	_part(_colored(body, white), root, Vector3.ZERO, Vector3(PI * 0.5, 0, 0))
	var head := SphereMesh.new(); head.radius = 0.06; head.height = 0.11; head.radial_segments = 6; head.rings = 3
	_part(_colored(head, white), root, Vector3(0, 0.04, -0.21))
	var beak := CylinderMesh.new(); beak.top_radius = 0.0; beak.bottom_radius = 0.014; beak.height = 0.07; beak.radial_segments = 4; beak.rings = 1
	_part(_colored(beak, Color(0.75, 0.66, 0.35)), root, Vector3(0, 0.03, -0.28), Vector3(-PI * 0.5, 0, 0))
	var tail := BoxMesh.new(); tail.size = Vector3(0.09, 0.01, 0.1)
	_part(_colored(tail, grey), root, Vector3(0, 0.0, 0.22))
	var wings := []
	for side in [-1.0, 1.0]:
		var inner := Node3D.new(); inner.position = Vector3(0.05 * side, 0.02, -0.03); root.add_child(inner)
		if side < 0: inner.rotation.y = PI    # mirror: the left wing points along -X
		_part(_wing_mesh(0.3, 0.17, 0.14, grey, grey), inner, Vector3.ZERO)
		var outer := Node3D.new(); outer.position = Vector3(0.3, 0, 0.02); inner.add_child(outer)
		_part(_wing_mesh(0.3, 0.14, 0.05, grey, dark), outer, Vector3.ZERO)
		wings.append(inner); wings.append(outer)
	return {"node": root, "wings": wings, "phase": randf() * TAU, "flap_t": randf_range(1.0, 3.0), "gliding": randf() < 0.4,
		"offset": Vector3.ZERO, "rate": randf_range(3.2, 4.2)}


# ---------------------------------------------------------------- flocks

## Start a pass now. `near` is the point the flock passes close to (default: the target); `side` picks the direction.
func spawn_flock(near := Vector3.INF, count := -1, side := 0.0, alt := -1.0, spread := 14.0, speed := -1.0) -> void:
	_clear()
	var c := near
	if c == Vector3.INF:
		c = target.global_position if target else Vector3.ZERO
	if count < 0:
		count = [1, 1, 2, 3, 3, 4, 5].pick_random()
	var ang := randf() * TAU if side == 0.0 else side
	_dir = Vector3(cos(ang), 0, sin(ang))
	var lateral := Vector3(-_dir.z, 0, _dir.x) * randf_range(-spread, spread) * 0.6
	_speed = randf_range(6.5, 9.5) if speed < 0.0 else speed
	_flock_root = Node3D.new()
	add_child(_flock_root)
	_flock_root.global_position = c + lateral - _dir * 70.0 + Vector3(0, randf_range(4.5, 10.0) if alt < 0.0 else alt, 0)
	_flock_root.look_at(_flock_root.global_position + _dir, Vector3.UP)
	for i in count:
		var g := _make_gull(randf_range(1.35, 1.6))      # round 3: bigger (a herring gull is ~1.4 m across)
		g["offset"] = Vector3(randf_range(-3.0, 3.0) * min(i, 1), randf_range(-1.2, 1.2) * min(i, 1), i * randf_range(1.5, 3.0))
		_flock_root.add_child(g["node"])
		(g["node"] as Node3D).position = g["offset"]
		_flock.append(g)
	_flock_cries = 0
	_t = 0.0


func _clear() -> void:
	if _flock_root:
		_flock_root.queue_free()
	_flock_root = null
	_flock.clear()


func _cry_from(n: Node3D, vol := 0.0) -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = CRIES.pick_random()
	p.pitch_scale = randf_range(0.9, 1.12)
	p.volume_db = cry_volume_db + vol
	p.unit_size = 10.0
	p.max_distance = 120.0
	n.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _process(delta: float) -> void:
	if not enabled:
		return
	# schedule
	if _flock_root == null:
		_next -= delta
		if _next <= 0.0:
			spawn_flock()
			_next = randf_range(interval_min, interval_max)
	# distant cries: HarbourAudio's ambience bed already plays an occasional far-off gull, so this only fills in
	# when that bed is absent (round 3: the two were stacking up as duplicate cries)
	if not _ambience_has_gulls():
		_next_cry -= delta
	if _next_cry <= 0.0:
		_next_cry = randf_range(distant_cry_min, distant_cry_max)
		if target and (_flock_root == null):
			var a := randf() * TAU
			_distant.global_position = target.global_position + Vector3(cos(a), 0.3, sin(a)) * randf_range(35.0, 60.0)
			_distant.stream = CRIES.pick_random()
			_distant.pitch_scale = randf_range(0.85, 1.05)
			_distant.play()
	if _flock_root == null:
		return
	# fly
	_t += delta
	_flock_root.global_position += _dir * _speed * delta + Vector3(0, sin(_t * 0.7) * 0.25 * delta, 0)
	_flock_root.rotation.z = sin(_t * 0.5) * 0.12   # gentle bank
	for g in _flock:
		var n: Node3D = g["node"]
		g["flap_t"] -= delta
		if g["flap_t"] <= 0.0:
			g["gliding"] = not g["gliding"]
			g["flap_t"] = randf_range(2.0, 5.0) if g["gliding"] else randf_range(1.2, 3.0)
		var w: Array = g["wings"]
		var up: float
		var tip: float
		if g["gliding"]:
			up = 0.12 + sin(_t * 1.3 + g["phase"]) * 0.03         # held a little raised, tips flexed down
			tip = -0.16
		else:
			g["phase"] += delta * g["rate"] * TAU
			up = sin(g["phase"]) * 0.75 + 0.1
			tip = sin(g["phase"] - 0.9) * 0.45
		for i in 2:
			var inner: Node3D = w[i * 2]; var outer: Node3D = w[i * 2 + 1]
			inner.rotation.z = up
			outer.rotation.z = tip
		n.position = g["offset"] + Vector3(0, (0.0 if g["gliding"] else sin(g["phase"] + PI) * 0.05), 0)
		n.rotation.x = -0.05 if g["gliding"] else 0.0
	# cries: up to two per pass, around the closest approach
	if target and _flock_cries < 2 and _flock.size() > 0 and _t > 3.0 and randf() < delta * 0.35:
		_flock_cries += 1
		_cry_from(_flock[randi() % _flock.size()]["node"])
	if _t * _speed > 150.0:
		_clear()


var _amb_checked := false
var _amb_gulls := false
func _ambience_has_gulls() -> bool:
	if not _amb_checked:
		_amb_checked = true
		var ha := get_node_or_null("/root/HarbourAudio")
		_amb_gulls = ha != null and ha.get("_gull") != null
		print("[gulls] distant cries: %s" % ("HarbourAudio ambience" if _amb_gulls else "gulls.gd"))
	return _amb_gulls


func is_flying() -> bool:
	return _flock_root != null
