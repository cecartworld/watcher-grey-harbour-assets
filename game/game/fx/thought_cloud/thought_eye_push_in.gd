class_name GHThoughtEyePushIn
extends CanvasLayer
## Optional, short (~2.6 s), skippable moment: camera pushes into the cloud, the drawing breaks into
## halftone dots that form a staring, pulsing eye, then the camera snaps back and control returns.
## play(camera, cloud) -> false if disabled. skip() or ui_cancel/ui_accept/click ends it at once.
## Signals: started, finished(skipped). The caller blocks/unblocks player input around these
## (Popochiu: e.g. await finished inside a cutscene/queue) - this node never owns game state.

signal started()
signal finished(skipped: bool)

@export var enabled := true
@export var duration := 2.6
@export var push_time := 0.8
@export var push_distance := 0.35  # metres from the cloud surface at full push
@export var pulse_fps := 8.0
@export var manual_step := false

var playing := false
var t := 0.0
var overlay: ColorRect
var _cam: Camera3D
var _target: Node3D
var _from: Transform3D
var _fov := 75.0

func _init() -> void:
	layer = 90
	overlay = ColorRect.new()
	overlay.name = "HalftoneEye"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://game/fx/thought_cloud/halftone_eye.gdshader")
	overlay.material = m
	overlay.visible = false
	add_child(overlay)

func play(cam: Camera3D, target: Node3D) -> bool:
	if not enabled or playing or cam == null or target == null: return false
	_cam = cam; _target = target
	_from = cam.global_transform; _fov = cam.fov
	t = 0.0; playing = true
	overlay.visible = true
	var vs := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(1280, 720)
	(overlay.material as ShaderMaterial).set_shader_parameter("screen_px", vs)
	_apply()
	started.emit()
	return true

func skip() -> void:
	if playing: _end(true)

func _unhandled_input(e: InputEvent) -> void:
	if not playing: return
	if e.is_action_pressed("ui_cancel") or e.is_action_pressed("ui_accept") or (e is InputEventMouseButton and e.pressed):
		get_viewport().set_input_as_handled(); skip()

func _process(dt: float) -> void:
	if not manual_step: advance(dt)

func advance(dt: float) -> void:
	if not playing: return
	t += dt
	if t >= duration: _end(false)
	else: _apply()

func _apply() -> void:
	var k := smoothstep(0.0, 1.0, clampf(t / push_time, 0.0, 1.0))
	var c := _target.global_position
	var r: float = _target.get("radius") if _target.get("radius") != null else 0.5
	var dir := (_from.origin - c).normalized()
	var to := Transform3D(Basis.looking_at(-dir), c + dir * (r + push_distance))
	_cam.global_transform = _from.interpolate_with(to, k)
	_cam.fov = lerpf(_fov, _fov * 0.7, k)
	var a := smoothstep(push_time * 0.6, push_time * 1.2, t) * (1.0 - smoothstep(duration - 0.35, duration, t))
	var pulse := 0.5 + 0.5 * sin(floorf(t * pulse_fps) / pulse_fps * TAU * 1.2)  # stepped pulse
	var m := overlay.material as ShaderMaterial
	m.set_shader_parameter("amount", a)
	m.set_shader_parameter("pulse", pulse)

func _end(skipped: bool) -> void:
	playing = false
	overlay.visible = false
	(overlay.material as ShaderMaterial).set_shader_parameter("amount", 0.0)
	if is_instance_valid(_cam):
		_cam.global_transform = _from; _cam.fov = _fov
	finished.emit(skipped)
