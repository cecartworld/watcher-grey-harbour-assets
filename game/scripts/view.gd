extends Node3D
## Orbiting follow camera. Adapted from Kenney's Starter Kit 3D Platformer view.gd (MIT, (c) 2026 Kenney):
## added mouse-drag orbit and a "focus" shot used while talking to the Watcher.

@export var target: Node3D
@export var rotation_speed := 90.0
@export var zoom := 4.2

var camera_rotation := Vector3(-12, 0, 0)
var focus_from: Node3D = null      # player (over-the-shoulder)
var focus_to: Node3D = null        # the Watcher
var _dragging := false
## indoors (scripts/interior_door.gd): zoom capped at indoor_zoom and the camera pulled in front of any wall
## between the player's head and the camera (one ray per physics frame), so it never ends up outside the room
var indoor := false
var indoor_zoom := 2.6

@onready var camera: Camera3D = $Camera


func _ready() -> void:
	rotation_degrees = camera_rotation
	if target:
		position = target.position + Vector3(0, 1.45, 0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_LEFT):
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging and focus_to == null:
		camera_rotation.y -= event.relative.x * 0.25
		camera_rotation.x = clamp(camera_rotation.x - event.relative.y * 0.2, -45, 10)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		zoom = clamp(zoom - 0.3, 2.0, 8.0)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		zoom = clamp(zoom + 0.3, 2.0, 8.0)


func _physics_process(delta: float) -> void:
	if focus_to and focus_from:
		_focus_shot(delta)
		return
	position = position.lerp(target.position + Vector3(0, 1.45, 0), delta * 4.0)
	var input := Input.get_axis("camera_left", "camera_right")
	camera_rotation.y -= input * rotation_speed * delta
	rotation_degrees = rotation_degrees.lerp(camera_rotation, delta * 6.0)
	var want := Vector3(0.55, 0.15, zoom)
	if indoor:
		want.z = minf(zoom, indoor_zoom)
		var from := global_position
		var to := global_transform * want
		var q := PhysicsRayQueryParameters3D.create(from, to)
		if target is CollisionObject3D:
			q.exclude = [(target as CollisionObject3D).get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			var k := clampf((from.distance_to(hit["position"]) - 0.25) / maxf(from.distance_to(to), 0.01), 0.12, 1.0)
			want *= k
			want.y += (1.0 - k) * 0.45   # pulled in close: lift over the shoulder so the player doesn't fill the frame
			camera.position = want if camera.position.z > want.z else camera.position.lerp(want, 8.0 * delta)
		else:
			camera.position = camera.position.lerp(want, 8.0 * delta)
	else:
		camera.position = camera.position.lerp(want, 8.0 * delta)   # over the right shoulder
	camera.rotation = camera.rotation.lerp(Vector3.ZERO, delta * 6.0)


func _focus_shot(delta: float) -> void:
	# over the player's right shoulder, looking at the Watcher's face
	var a := focus_from.global_position
	var b := focus_to.global_position
	var dir := (b - a)
	dir.y = 0
	dir = dir.normalized()
	var right := dir.cross(Vector3.UP).normalized()
	var want := a - dir * 1.4 + right * 0.95 + Vector3.UP * 1.85
	var look := b + Vector3.UP * 1.25 - right * 0.1   # aim at the chest so his face sits above the dialogue box
	var cur := camera.global_position.lerp(want, delta * 3.0)
	camera.global_position = cur
	var t := camera.global_transform.looking_at(look, Vector3.UP)
	camera.global_basis = camera.global_basis.slerp(t.basis, delta * 4.0)


func start_focus(from: Node3D, to: Node3D) -> void:
	focus_from = from
	focus_to = to


func end_focus() -> void:
	focus_from = null
	focus_to = null
	# carry on from where the player now faces
	camera_rotation.y = rad_to_deg(target.rotation.y) + 180.0
	camera_rotation.y = rad_to_deg(wrapf(deg_to_rad(camera_rotation.y), -PI, PI))
	rotation_degrees.y = camera_rotation.y
