class_name GHCrouch
extends Node
## CEC 16 Oct: the Watcher (1.905 m) bends down under low clearance (the raised Market deck over the Pier Library has
## ~5-6 ft) and when he is at the Octopus Librarian. Works both for the pier NPC (Acts 1-2) and for the Act 3 player
## body (the Watcher node is reparented onto the player, this node rides along). Simple: lean the Model forward from
## the feet and lower it a little; the idle / walk / head-look bones keep playing on top.

const LEAN := 0.4             # rad forward
const DROP := 0.24            # m down
const HEAD_ROOM := 2.0        # ceiling closer than this above the feet -> crouch
const LIBRARIAN_RADIUS := 2.4
var amount := 0.0             # 0 standing .. 1 crouched
var want := false
var force := 0                # 1 crouch, -1 stand, 0 auto
var _w: Node3D
var _model: Node3D
var _main: Node3D
var _base_pos := Vector3.ZERO
var _base_rot := Vector3.ZERO

static func attach(w: Node3D, main: Node3D) -> GHCrouch:
	if w == null or w.has_node("Crouch"): return null
	var c := GHCrouch.new(); c.name = "Crouch"
	c._w = w; c._main = main
	c._model = w.get_node_or_null("Model") as Node3D
	if c._model:
		c._base_pos = c._model.position; c._base_rot = c._model.rotation
	w.add_child(c)
	return c

func low_ceiling() -> bool:
	var space := _w.get_world_3d().direct_space_state
	var p := _w.global_position
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.4, p + Vector3.UP * HEAD_ROOM)
	q.collision_mask = 1
	var pl := _main.get_node_or_null("Player") as CollisionObject3D
	if pl: q.exclude = [pl.get_rid()]
	return not space.intersect_ray(q).is_empty()

func near_librarian() -> bool:
	var lib := _main.get_node_or_null("PierLibrary") as Node3D
	if lib == null: return false
	var d := lib.global_position - _w.global_position
	return Vector2(d.x, d.z).length() < LIBRARIAN_RADIUS

func _physics_process(dt: float) -> void:
	if _model == null: return
	want = force > 0 or (force == 0 and (low_ceiling() or near_librarian()))
	amount = move_toward(amount, 1.0 if want else 0.0, dt * 2.5)
	_model.rotation = _base_rot + Vector3(LEAN * amount, 0, 0)
	_model.position = _base_pos + Vector3(0, -DROP * amount, 0)
