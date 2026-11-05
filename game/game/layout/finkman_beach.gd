class_name GHFinkmanBeach
extends Node3D
## Beach R1.01 home for The Marvelous Finkman (CEC 2026-11-05 pt344u yes: start with Finkman).
## Tourist-day pitch on the shingle near the beach telephone booth. Market / pier roam is OUT OF SCOPE
## for this pass (W_FINKMAN_n day routing later). Accordion stays out (CEC removed). Assets: arthur-rig-v1
## finkman_rig_v8 on main (2613e4c). Branch cornelius-place-finkman — no merge/push without further CEC yes.

const RIG := "res://scenes/characters_rig_v1/finkman_rig_v8.tscn"
## Tourist pitch on the sand, a few paces seaward of the beach booth (booth = 39.5, 0, 25.5).
const PITCH := Vector3(37.4, 0.0, 23.6)
## Face roughly toward the open beach / approaching visitors (local +Z = front after yaw).
const YAW_DEG := 25.0
const LOOK := "The Marvelous Finkman, showman of Grey Harbour: tall banded cap with a white gull perched on top, flowing cape, high-collared tunic, freckled round face open in a barker's smile. He pitches wonders to the tourists on the beach. No accordion today."
const OVERHEARD := [
	"Ladies, gentlemen and the recently deceased! Wonders for the salt air!",
	"Step right up, step right in — Laughter in a Bottle, scurvy oranges, spectacles that see what the fog won't!",
	"A free smile with every purchase! The smile is free; the bottle is not.",
]
const ACT3 := [
	"Watcher! Just the man. Fog got your tongue? I've a tonic for that — well, a bottle of laughter, near enough.",
	"Don't mind the gull. He works for tips.",
]

var main: Node3D
var world: Node3D
var body: Node3D
var hook: GHHotspot

static func attach(w: Node3D) -> GHFinkmanBeach:
	var m: Node3D = w.main
	if m.has_node("FinkmanBeach"): return m.get_node("FinkmanBeach")
	var n := GHFinkmanBeach.new()
	n.name = "FinkmanBeach"
	n.main = m
	n.world = w
	m.add_child(n)
	n._build()
	return n

func _ray(p: Vector3) -> float:
	if world == null or world.get_world_3d() == null: return p.y
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 8, 0), p + Vector3(0, -20, 0))
	q.collision_mask = 1
	var hit := world.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if not hit.is_empty() else p.y

func ground(p: Vector3) -> Vector3:
	return Vector3(p.x, _ray(p), p.z)

func _build() -> void:
	var ps: PackedScene = load(RIG)
	if ps == null:
		push_error("GHFinkmanBeach: missing %s" % RIG)
		return
	body = ps.instantiate()
	body.name = "Finkman"
	add_child(body)
	global_position = ground(PITCH)
	rotation_degrees.y = YAW_DEG
	_hook()

func _hook() -> void:
	hook = GHHotspot.new()
	hook.setup("The Marvelous Finkman", Vector3.ZERO, Vector3(0.9, 1.95, 0.9), LOOK, "", false)
	hook.name = "Hook_Finkman"
	hook.collision_layer = 1 << (world.HOTSPOT_LAYER - 1)
	hook.collision_mask = 0
	hook.monitoring = false
	hook.look_only = false
	add_child(hook)
	hook.position = Vector3(0, 0.95, 0)
	var front: Vector3 = global_transform.basis.z
	hook.walk_to = global_position + front * 1.8
	hook.set_meta("npc_id", "Finkman")
	hook.set_meta("npc_kind", "showman")
	hook.set_meta("talkable", true)
	hook.set_meta("handler", self)

## GHNpcHooks generic handler path (kind, verb) -> lines for the player to say / overhear.
func interact(kind: String, verb: String) -> Array:
	if kind != "showman" and kind != "Finkman": return []
	if verb == "look": return [LOOK]
	if verb != "talk": return []
	var act3 := world != null and bool(world.get("act3"))
	var pool: Array = ACT3 if act3 else OVERHEARD
	if pool.is_empty(): return []
	var line := String(pool[randi() % pool.size()])
	if act3:
		return ["The Marvelous Finkman: \"%s\"" % line]
	return [
		"(The Marvelous Finkman, to the tourists) \"%s\"" % line,
		"They talk past me, as if I weren't here.",
	]

func look_line(_kind := "") -> String:
	return LOOK
