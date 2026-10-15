extends CharacterBody3D
## Third-person walker. Adapted from Kenney's Starter Kit 3D Platformer player.gd (MIT, (c) 2026 Kenney):
## same camera-relative input and smoothed facing, but no jumping/coins, slower "pier" pace,
## the ghostly revenant (scripts/revenant.gd) instead of Kenney's character, and a hook for scripted (autopilot) input.

@export var view: Node3D
@export var movement_speed := 2.6
@export var turn_speed := 8.0
@export var step_height := 0.42      # low ledges (v4 boardwalk edges ~0.3 m, kerbs, water-step treads) are glided over

var controls_enabled := true
var autopilot_input := Vector2.ZERO   # x = right, y = back (like the input axes); used when not ZERO
var rotation_direction := PI          # face -Z (down the pier) at start
var gravity := 0.0
var _foot_radius := 0.28

@onready var model: Node3D = $Figure
@onready var footsteps: AudioStreamPlayer3D = $Footsteps


func _ready() -> void:
	rotation.y = rotation_direction
	# the cliff-stair ramps are ~40 deg; a little headroom so ramp/landing seams count as floor
	floor_max_angle = deg_to_rad(50.0)
	floor_snap_length = 0.45
	var cs := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if cs and cs.shape is CapsuleShape3D:
		_foot_radius = (cs.shape as CapsuleShape3D).radius


func _physics_process(delta: float) -> void:
	var input := Vector3.ZERO
	if controls_enabled:
		if autopilot_input != Vector2.ZERO:
			input.x = autopilot_input.x
			input.z = autopilot_input.y
		else:
			input.x = Input.get_axis("move_left", "move_right")
			input.z = Input.get_axis("move_forward", "move_back")
	if view:
		input = input.rotated(Vector3.UP, view.rotation.y)
	if input.length() > 1.0:
		input = input.normalized()

	var target := input * movement_speed
	var v := velocity.lerp(target, delta * 8.0)
	gravity = 0.0 if is_on_floor() else gravity + 20.0 * delta
	v.y = -gravity
	velocity = v
	_try_step(Vector3(v.x, 0.0, v.z) * delta * 2.0)
	move_and_slide()

	var flat := Vector2(velocity.z, velocity.x)
	if flat.length() > 0.15:
		rotation_direction = flat.angle()
	rotation.y = lerp_angle(rotation.y, rotation_direction, delta * turn_speed)

	# the revenant hovers, bobs and crossfades walk/float itself (scripts/revenant.gd)
	var speed := Vector2(velocity.x, velocity.z).length()
	if model.has_method("set_motion"):
		model.set_motion(speed, delta)
	# a ghost glides: the footstep player is kept for reuse but stays silent
	if footsteps.playing:
		footsteps.stop()

	if global_position.y < -6.0:   # fell in the harbour: back to the shore end
		global_position = Vector3(0, 0.2, 12)
		velocity = Vector3.ZERO


## Step up a low ledge: if the way ahead is blocked by something wall-like but free `step_height` higher,
## lift onto it (the floor snap brings us back down off the far side). Costs two or three test_move calls
## only while something is in the way.
func _try_step(motion: Vector3) -> void:
	if step_height <= 0.0 or not is_on_floor() or motion.length() < 0.004:
		return
	var hit := KinematicCollision3D.new()
	if not test_move(global_transform, motion, hit):
		return
	if absf(hit.get_normal().y) > 0.7:
		return                                   # a slope or the floor, not a ledge
	var up := Vector3.UP * step_height
	if test_move(global_transform, up):
		return                                   # low ceiling
	# probe far enough ahead that the capsule's round foot (radius ~0.28) is over the ledge (boardwalk edges);
	# if that far probe is blocked (e.g. side-on onto a stair ramp), fall back to the short probe
	var raised := global_transform.translated(up)
	for reach in [motion.normalized() * maxf(motion.length(), _foot_radius + 0.08), motion]:
		if test_move(raised, reach):
			continue                             # a real wall, still blocked higher up
		var down := KinematicCollision3D.new()
		if test_move(raised.translated(reach), -up, down):
			var rise := step_height - down.get_travel().length()
			if rise > 0.03:
				global_position.y += rise + 0.01
				return
