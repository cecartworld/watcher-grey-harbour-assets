class_name GHThoughtCloud
extends Node3D
## Thought Cloud Man head EFFECT (Watcher). One low-poly sphere + thought_cloud.gdshader.
## Look (CEC mix): opaque warm off-white comic cloud shell; its centre thins to grey-blue fog
## while a thought forms (fog_mix leads projection) and settles back to solid white on clear.
## API: show_thought(flipbook_id) -> bool, clear(), is_showing(), current_id, frame.
## Lines boil on stepped time (boil_fps ~10); flipbook frames step at the book's fps (~8).
## Set manual_step = true and call advance(dt) yourself for deterministic tests/captures.

signal thought_formed(id: StringName)
signal thought_cleared()

enum State { IDLE, FORMING, SHOWING, DISSOLVING }

@export var radius := 0.5
@export var boil_fps := 10.0
@export var fade_in_time := 0.9
@export var fade_out_time := 0.7
@export var manual_step := false

var state := State.IDLE
var current_id: StringName = &""
var frame := 0
var boil_step := 0
var projection := 0.0
var fog_mix := 0.0  ## 0 solid shell .. 1 centre fully fog; thickens ahead of projection, settles after
@export var fog_in_time := 0.45
@export var fog_out_time := 1.0
var mesh_instance: MeshInstance3D
var material: ShaderMaterial
var _pending: StringName = &""
var _boil_t := 0.0
var _frame_t := 0.0
var _book := {}

func _init() -> void:
	name = "ThoughtCloud"
	material = ShaderMaterial.new()
	material.shader = preload("res://game/fx/thought_cloud/thought_cloud.gdshader")
	var m := build_cloud_mesh()  # merged lumpy spheres, ~2.4k tris, phone-light
	mesh_instance = MeshInstance3D.new()
	mesh_instance.name = "CloudMesh"
	mesh_instance.mesh = m
	mesh_instance.material_override = material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh_instance)

## Cumulus/cotton-candy head: a core plus a ring of overlapping lobes and a crown, merged into
## one ArrayMesh (one draw call). Built in-engine (no third-party asset); see CREDITS.md.
const LOBES := [
	[Vector3(0, 0, 0), 0.78, 18, 9],
	[Vector3(-0.62, -0.08, 0.05), 0.46, 12, 6], [Vector3(0.62, -0.06, 0.0), 0.48, 12, 6],
	[Vector3(-0.40, 0.42, 0.08), 0.46, 12, 6], [Vector3(0.36, 0.46, 0.02), 0.50, 12, 6],
	[Vector3(0.0, 0.62, -0.05), 0.44, 12, 6], [Vector3(-0.42, -0.42, 0.10), 0.38, 10, 5],
	[Vector3(0.44, -0.40, 0.08), 0.38, 10, 5], [Vector3(0.0, -0.50, 0.12), 0.36, 10, 5],
	[Vector3(-0.30, 0.05, -0.50), 0.44, 10, 5], [Vector3(0.32, 0.10, -0.48), 0.44, 10, 5],
	[Vector3(-0.78, 0.30, -0.05), 0.30, 10, 5], [Vector3(0.80, 0.28, -0.04), 0.30, 10, 5],
]
static func build_cloud_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l in LOBES:
		var sm := SphereMesh.new(); sm.radius = l[1]; sm.height = l[1] * 2.0
		sm.radial_segments = l[2]; sm.rings = l[3]
		st.append_from(sm, 0, Transform3D(Basis(), l[0]))
	return st.commit()

func _ready() -> void:
	mesh_instance.scale = Vector3.ONE * radius
	material.set_shader_parameter("proj_radius", 0.95)
	_push()

func _process(delta: float) -> void:
	if not manual_step: advance(delta)

func show_thought(id: StringName) -> bool:
	if not GHThoughtFlipbooks.has(id): return false
	if state == State.IDLE or state == State.FORMING and id == current_id:
		_start(id)
	elif id != current_id or state == State.DISSOLVING:
		_pending = id
		state = State.DISSOLVING
	return true

func clear() -> void:
	_pending = &""
	if state != State.IDLE: state = State.DISSOLVING

## Instantly drop the projection (e.g. on scene change).
func clear_now() -> void:
	_pending = &""; projection = 0.0; fog_mix = 0.0; _finish_clear()

func is_showing() -> bool:
	return state == State.FORMING or state == State.SHOWING

func frame_count() -> int:
	return int(_book.get("frames", 0))

func advance(dt: float) -> void:
	_boil_t += dt
	var bstep := 1.0 / boil_fps
	while _boil_t >= bstep:
		_boil_t -= bstep; boil_step += 1
	if state != State.IDLE and not _book.is_empty():
		_frame_t += dt
		var fstep: float = 1.0 / float(_book.fps)
		while _frame_t >= fstep:
			_frame_t -= fstep
			if _book.loop: frame = (frame + 1) % frame_count()
			else: frame = mini(frame + 1, frame_count() - 1)
	if state == State.FORMING or state == State.SHOWING:
		fog_mix = minf(1.0, fog_mix + dt / fog_in_time)  # fog thickens ahead of the movie
	elif state == State.DISSOLVING and _pending != &"":
		pass  # switching thoughts: keep the fog open
	else:
		fog_mix = maxf(0.0, fog_mix - dt / fog_out_time)  # settle back to solid shell
	match state:
		State.FORMING:
			projection = minf(1.0, projection + dt / fade_in_time)
			if projection >= 1.0:
				state = State.SHOWING; thought_formed.emit(current_id)
		State.DISSOLVING:
			projection = maxf(0.0, projection - dt / fade_out_time)
			if projection <= 0.0:
				if _pending != &"":
					var p := _pending; _pending = &""; _start(p)
				else: _finish_clear()
	_push()

func _start(id: StringName) -> void:
	_book = GHThoughtFlipbooks.get_book(id)
	current_id = id; frame = 0; _frame_t = 0.0
	state = State.FORMING
	material.set_shader_parameter("flipbook", _book.texture)
	material.set_shader_parameter("grid", Vector2(_book.cols, _book.rows))

func _finish_clear() -> void:
	state = State.IDLE; current_id = &""; frame = 0; _book = {}
	_push(); thought_cleared.emit()

func _push() -> void:
	material.set_shader_parameter("boil_step", float(boil_step % 1000))
	material.set_shader_parameter("frame", float(frame))
	material.set_shader_parameter("projection", projection)
	material.set_shader_parameter("fog_mix", fog_mix)
