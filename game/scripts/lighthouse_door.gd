extends "res://scripts/interior_door.gd"
## Lighthouse door on the shop interior_door path.
## The shared trigger is placed 0.35 m toward -Z, which is how the quay shops face the street.
## This tower is approached from +Z: the interior model's door gap faces Godot +Z, and the spit
## lies on that side of the tower. Outside, the player is put back on that same side.


var approach := Vector3(0, 0, 1)
var exterior_spawn := Vector3.ZERO


func setup(m: Node3D, p: CharacterBody3D, v: Node3D) -> void:
	super.setup(m, p, v)
	_place_trigger()


func _place_trigger() -> void:
	var a := approach
	if a.length() < 0.01:
		a = Vector3(0, 0, 1)
	a = a.normalized()
	enter_area.global_position = DOOR + Vector3(0, 1.0, 0) + a * 0.45


func _get_interior() -> Node3D:
	var room := super._get_interior()
	if room and room.has_method("set_exterior_spawn"):
		var spawn := exterior_spawn
		if spawn == Vector3.ZERO:
			spawn = DOOR + _approach() * 1.45
		room.set_exterior_spawn(spawn)
	return room


func _approach() -> Vector3:
	if approach.length() < 0.01:
		return Vector3(0, 0, 1)
	return approach.normalized()


func _place_player(pos: Vector3, face_plus_z: bool) -> void:
	super._place_player(pos, face_plus_z)
	if player == null or view == null:
		return
	# The door gap is on the model's +Z, so the keeper's room lies toward -Z.
	# Inside, face -Z. Outside, the spawn is on the +Z side of the tower; face away from it.
	if face_plus_z:
		player.rotation_direction = PI
		player.rotation.y = PI
		view.camera_rotation = Vector3(-12, 0, 0)
		view.rotation_degrees = view.camera_rotation
		view.position = player.position + Vector3(0, 1.45, 0)
	else:
		player.rotation_direction = 0.0
		player.rotation.y = 0.0
