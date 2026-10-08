extends Node3D
class_name WhaleController
## OPTIONAL suggestion (Watcher places and times the whale himself): a distant humpback that appears every
## interval_min..interval_max seconds somewhere on the open-sea band in whale_band.json (derived from piers_berths.json:
## >= 30 m beyond every pier, berth and boat lane, clear of the lane mouths, inside the Water plane) and plays one of the
## clip sequences (Surface / Blow -> FlukeDive / ... / the occasional Breach). whale_v6.glb clips carry root motion, so
## the node is moved forward by each clip's end offset before the next clip starts.
## Fog: materials are fog-affected, so a Godot Environment fog fades the whale by itself. With no fog in the scene set
## manual_fog_density (Blender v6 preview look uses ~0.0065) and the controller fades the meshes itself.

signal appeared(whale: Node3D, sequence: Array, at: Vector3)
signal clip_started(whale: Node3D, clip: String)
signal finished(whale: Node3D)

@export var whale_scene: PackedScene              ## res://whale/whale_v6.glb
@export_file("*.json") var band_path := "res://whale/whale_band.json"
@export var interval_min := 150.0           ## seconds between appearances (end of one to start of the next)
@export var interval_max := 360.0
@export var breach_chance := 0.15
@export var first_delay := 40.0
@export var enabled := true
@export var camera_path: NodePath                 ## default: the viewport camera
@export var manual_fog_density := 0.0             ## 0 = rely on the Environment fog
@export var max_visible_distance := 330.0
@export var rng_seed := 0

var band: Dictionary = {}
var whale: Node3D
var anim: AnimationPlayer
var rng := RandomNumberGenerator.new()
var _next := 0.0
var _seq: Array = []
var _seq_i := -1
var _clip_left := 0.0
var _origin := Vector3.ZERO
var _dir := Vector3.FORWARD
var _meshes: Array = []
var clock := 0.0
var appear_log: Array = []          # [{t, seq, pos}] - used by the headless test


func _ready() -> void:
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	var f := FileAccess.open(band_path, FileAccess.READ)
	if f == null:
		push_error("WhaleController: cannot open %s" % band_path)
		enabled = false
		return
	band = JSON.parse_string(f.get_as_text())
	var sch: Dictionary = band.get("schedule", {})
	if sch.has("interval_s") and interval_min <= 0.0:
		interval_min = float(sch.interval_s[0])
		interval_max = float(sch.interval_s[1])
	whale = whale_scene.instantiate() as Node3D
	add_child(whale)
	whale.visible = false
	anim = whale.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for m in whale.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(m)
		(m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_next = first_delay


func is_active() -> bool:
	return _seq_i >= 0


func _clip_len(n: String) -> float:
	return float(band.clips[n].s)


func _travel(seq: Array) -> float:
	var d := 8.0
	for n in seq:
		d += float(band.clips[n].root_end_forward_m)
	return d + 8.0


func _inside(seg: Dictionary, p: Vector3) -> bool:
	return p.x >= float(seg.x[0]) and p.x <= float(seg.x[1]) and p.z >= float(seg.z[0]) and p.z <= float(seg.z[1])


## Start a sequence now (also callable by game code). Returns false if no room on the band.
func appear(seq: Array = []) -> bool:
	if seq.is_empty():
		var seqs: Array = band.sequences
		var plain: Array = seqs.filter(func(s): return not ("Breach" in s))
		var with_b: Array = seqs.filter(func(s): return "Breach" in s)
		var pool: Array = with_b if (rng.randf() < breach_chance and not with_b.is_empty()) else plain
		seq = pool[rng.randi() % pool.size()]
	var segs: Array = band.segments
	var D := _travel(seq)
	for attempt in 40:
		# weight segments by area
		var tot := 0.0
		for s in segs: tot += (float(s.x[1]) - float(s.x[0])) * (float(s.z[1]) - float(s.z[0]))
		var x := rng.randf() * tot
		var seg: Dictionary = segs[0]
		for s in segs:
			x -= (float(s.x[1]) - float(s.x[0])) * (float(s.z[1]) - float(s.z[0]))
			if x <= 0.0:
				seg = s
				break
		var start := Vector3(rng.randf_range(float(seg.x[0]), float(seg.x[1])), float(band.water_y), rng.randf_range(float(seg.z[0]), float(seg.z[1])))
		var yaw: float
		if attempt < 25:
			var base: Array = band.heading_deg.base
			yaw = deg_to_rad(float(base[rng.randi() % base.size()]) + rng.randf_range(-float(band.heading_deg.jitter), float(band.heading_deg.jitter)))
		else:
			yaw = rng.randf() * TAU
		var dir := Vector3(-sin(yaw), 0.0, -cos(yaw))     # yaw 0 = -Z (the GLB's forward)
		var tail := start - dir * 8.0
		var end := start + dir * (D - 8.0)
		if _inside(seg, tail) and _inside(seg, end):
			_origin = start
			_dir = dir
			_seq = seq
			_seq_i = -1
			whale.global_position = start
			whale.rotation = Vector3(0.0, yaw, 0.0)
			whale.visible = true
			appear_log.append({"t": snappedf(clock, 0.01), "seq": seq, "pos": [snappedf(start.x, 0.1), snappedf(start.z, 0.1)],
				"end": [snappedf(end.x, 0.1), snappedf(end.z, 0.1)], "yaw_deg": snappedf(rad_to_deg(yaw), 0.1)})
			appeared.emit(self, seq, start)
			_next_clip()
			return true
	return false


func _next_clip() -> void:
	if _seq_i >= 0:
		whale.global_position += _dir * float(band.clips[_seq[_seq_i]].root_end_forward_m)
	_seq_i += 1
	if _seq_i >= _seq.size():
		_seq_i = -1
		whale.visible = false
		finished.emit(self)
		return
	var n: String = _seq[_seq_i]
	if anim and anim.has_animation(n):
		anim.play(n, 0.0)
		anim.seek(0.0, true)
	_clip_left = _clip_len(n)
	clip_started.emit(self, n)


func _process(delta: float) -> void:
	clock += delta
	if _seq_i >= 0:
		_clip_left -= delta
		if _clip_left <= 0.0:
			_next_clip()
		_fade()
		return
	if not enabled:
		return
	_next -= delta
	if _next <= 0.0:
		appear()
		_next = rng.randf_range(interval_min, interval_max)


func _fade() -> void:
	var cam: Camera3D = get_node_or_null(camera_path) as Camera3D if camera_path != NodePath() else get_viewport().get_camera_3d()
	if cam == null:
		return
	var d := cam.global_position.distance_to(whale.global_position)
	whale.visible = d < max_visible_distance
	if manual_fog_density > 0.0:
		var a := clampf(exp(-manual_fog_density * d), 0.0, 1.0)     # same falloff as the v6 Blender depth fog
		for m in _meshes:
			(m as GeometryInstance3D).transparency = 1.0 - a
