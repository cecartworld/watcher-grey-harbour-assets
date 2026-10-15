## Point-and-click hotspot (Popochiu-style verbs: look / use).
class_name GHHotspot
extends Area3D

@export var display_name := ""
@export_multiline var look_text := ""
@export_multiline var use_text := ""
@export var look_only := true
@export var walk_to := Vector3.ZERO
## false = look-only scenery the player can't walk out to (e.g. piers 2 and 4).
@export var reachable := true

signal picked(hotspot)

func setup(n: String, pos: Vector3, size: Vector3, look: String, use := "", only_look := true, walk := Vector3.INF) -> GHHotspot:
	name = n.replace(" ", "_").replace("'", "")
	display_name = n
	position = pos
	look_text = look
	use_text = use
	look_only = only_look
	walk_to = pos if walk == Vector3.INF else walk
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	add_child(cs)
	input_ray_pickable = true
	collision_layer = 2
	return self
