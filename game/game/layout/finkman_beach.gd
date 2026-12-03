class_name GHFinkmanBeach
extends Node3D
## Beach R1.01 home for The Marvelous Finkman (CEC 2026-11-05 pt344u yes: start with Finkman).
## Tourist-day pitch on the shingle near the beach telephone booth. Market / pier roam is OUT OF SCOPE
## for this pass (W_FINKMAN_n day routing later). Accordion stays out (CEC removed). Assets: arthur-rig-v1
## finkman_rig_v8 on main (2613e4c). Branch cornelius-place-finkman — no merge/push without further CEC yes.
##
## Placement uses GHNpcPlacement (CEC pt345u): feet on walkable Land, body clear of trees/props/racks.

const RIG := "res://scenes/characters_rig_v1/finkman_rig_v8.tscn"
## Preferred tourist pitch: sand beside the beach booth (booth = 39.5, 0, 25.5).
## Old hint (37.4, 0, 23.6) snapped onto GH_COL_BeachNetRack_1 — looked like standing in a tree.
const PITCH_HINT := Vector3(34.0, 0.0, 21.0)  # open seaward sand (clear of booth tree, Bureau, PeriodDressing poles)
## Face roughly toward the open beach / approaching visitors (local +Z = front after yaw).
const YAW_DEG := 200.0  # face back toward booth / tourist approach from shore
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
var placed: Dictionary = {}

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

func _build() -> void:
	var ps: PackedScene = load(RIG)
	if ps == null:
		push_error("GHFinkmanBeach: missing %s" % RIG)
		return
	body = ps.instantiate()
	body.name = "Finkman"
	add_child(body)
	# Beach booth has a baked tree with no dedicated trunk collider — keep feet out of its visual volume.
	var booth := GHBoothHelpline.BEACH_BOOTH
	var bureau := Vector3(39.26, 0.0, 30.6)  # Bureau of Sand sandcastle
	var rack := Vector3(37.4, 0.0, 23.6)  # BeachNetRack that ate the first pitch
	placed = GHNpcPlacement.place_on_ground(world, PITCH_HINT, {
		"radius": 1.2,  # clear thin poles / trunks without named colliders
		"height": 1.75,
		"prefer_y_max": 1.0,
		"keep_out": [[booth, 3.5], [bureau, 3.0], [rack, 2.5]],
	})
	if placed.is_empty():
		push_error("GHFinkmanBeach: no clear ground near %s" % PITCH_HINT)
		global_position = PITCH_HINT
	else:
		global_position = placed.position
		print("[finkman_beach] placed at %s floor=%s nudged=%s (hint %s)" % [
			placed.position, placed.floor, placed.nudged, PITCH_HINT])
	rotation_degrees.y = YAW_DEG
	_hook()
	_apply_cast()

func _process(_dt: float) -> void:
	_apply_cast()

## A1-PE8: not on the Act 1 beach. The rig stays attached so Act 2 can show him; the hotspot can't be clicked until then.
func _apply_cast() -> void:
	var on := GHAreaGate.cast_visible("Finkman", world)
	visible = on
	if hook == null:
		return
	if not hook.has_meta("_cast_layer"):
		hook.set_meta("_cast_layer", hook.collision_layer)
	hook.collision_layer = int(hook.get_meta("_cast_layer")) if on else 0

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
