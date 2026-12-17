extends Node3D
## A1-TH5 Jelly Joy sky event, art-only. 3 drops per Day; the event cannot fail.
## Attach this to a Node3D in the beach scene. Call start_drop() / stop_drop().
## Lives at res://assets/fx/jelly_joy/. Do not hook a puzzle flag until Watcher / Inspira wire it.

@export var overlay_layer: int = 40
@export var duration: float = 18.0
@export var density: float = 1.0

var _overlay: CanvasLayer
var _rect: ColorRect
var _left: float = 0.0
var _running := false

func _ready() -> void:
	set_process(false)

func start_drop(seconds: float = -1.0) -> void:
	if _overlay == null:
		_overlay = CanvasLayer.new()
		_overlay.layer = overlay_layer
		_overlay.name = "JellyJoySky"
		add_child(_overlay)
		_rect = ColorRect.new()
		_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://assets/fx/jelly_joy/jelly_joy_sky.gdshader")
		_rect.material = sm
		_overlay.add_child(_rect)
	_rect.visible = true
	var sm := _rect.material as ShaderMaterial
	if sm:
		var vs := get_viewport().get_visible_rect().size
		sm.set_shader_parameter("aspect", vs.x / maxf(vs.y, 1.0))
		sm.set_shader_parameter("density", density)
	_left = duration if seconds < 0.0 else seconds
	_running = true
	set_process(true)

func stop_drop() -> void:
	_running = false
	set_process(false)
	if _rect:
		_rect.visible = false

func _process(delta: float) -> void:
	if not _running:
		return
	_left -= delta
	if _left <= 0.0:
		stop_drop()
