class_name GHIngridPlaza
extends Node3D
## Ingrid the Florist @ Old Quay / Plaza R2.04 by the Arcade (CEC 2026-11-05 2:49 PM yes).
## CANON wander: under/along the piers and inside businesses placing flowers/plants.
## This pass: body at Plaza primary spawn + light waypoint wander (under/along pier + business doorways).
## Do NOT build Act 3 planting (P2.200). Cart prop deferred.
## PROPOSED only (not canon): hidden garden off Grey Harbour Alley — empty marker, no gameplay.
## Branch cornelius-place-ingrid — no merge/push without further CEC yes.

const RIG := "res://scenes/characters_rig_v1/ingrid_rig_v1.tscn"
## Primary: plaza in front of Arcade door (main.gd arcade_door at -15.215, 0, 26.40).
const SPAWN_HINT := Vector3(-15.2, 0.0, 22.5)
const YAW_DEG := 0.0  # face south toward quay street / visitors
## Light wander: Plaza → along quay businesses → under/along Market pier mouth. Not full Act 3 planting.
const WAYPOINTS := [
	Vector3(-15.2, 0.0, 22.5),   # Arcade front (primary)
	Vector3(-0.1, 0.0, 30.0),    # Tavern doorway approach
	Vector3(15.2, 0.0, 22.5),    # Times doorway approach
	Vector3(3.0, 0.0, 10.0),     # along Market pier deck (near Lief stand stretch)
	Vector3(0.5, 0.0, -8.0),     # under/along Pier 3 toward pier mouth
]
const WANDER_DWELL_S := 9.0
const WANDER_SPEED := 1.05
const LOOK := "Ingrid the Florist: Swedish braids pinned in a crown, apron, sleeves rolled, a handful of marigolds. Newly arrived by ferry. She plants where the cold walks — Plaza, piers, doorways. \"Vibrant!\""
const OVERHEARD := [
	"Vibrant! The Plaza needs colour, ja?",
	"Marigolds for the Arcade. Forget-me-nots for the pier. So.",
	"Ach. A ghost I can plant around.",
]
const ACT3 := [
	"Watcher! Where the cold walked, now something grows. So.",
	"Eins, zwei, drei beds. The town is learning to bloom again.",
]

var main: Node3D
var world: Node3D
var body: Node3D
var hook: GHHotspot
var placed: Dictionary = {}
var waypoints_world: Array = []  # snapped Vector3
var wp_i := 0
var dwell := 0.0
var moving := false
var proposed_garden: Node3D  # PROPOSED marker only

static func attach(w: Node3D) -> GHIngridPlaza:
	var m: Node3D = w.main
	if m.has_node("IngridPlaza"): return m.get_node("IngridPlaza")
	var n := GHIngridPlaza.new()
	n.name = "IngridPlaza"
	n.main = m
	n.world = w
	m.add_child(n)
	n._build()
	return n

func _build() -> void:
	var ps: PackedScene = load(RIG)
	if ps == null:
		push_error("GHIngridPlaza: missing %s" % RIG)
		return
	body = ps.instantiate()
	body.name = "Ingrid"
	add_child(body)
	var arcade := Vector3(-15.215, 0.0, 26.40)
	var tavern := Vector3(-0.065, 0.0, 34.1)
	var times := Vector3(15.18, 0.0, 26.31)
	placed = GHNpcPlacement.place_on_ground(world, SPAWN_HINT, {
		"radius": 0.55,
		"height": 1.7,
		"prefer_y_max": 1.5,
		"keep_out": [[arcade, 2.2], [tavern, 2.5], [times, 2.2]],
	})
	if placed.is_empty():
		push_error("GHIngridPlaza: no clear plaza ground near %s" % SPAWN_HINT)
		global_position = SPAWN_HINT
	else:
		global_position = placed.position
		print("[ingrid_plaza] at %s floor=%s nudged=%s (hint %s)" % [
			placed.position, placed.floor, placed.nudged, SPAWN_HINT])
	rotation_degrees.y = YAW_DEG
	_snap_waypoints()
	_proposed_garden_stub()
	_hook()
	call_deferred("_pose")

func _snap_waypoints() -> void:
	waypoints_world.clear()
	for h in WAYPOINTS:
		var spot: Dictionary = GHNpcPlacement.place_on_ground(world, h, {
			"radius": 0.5, "height": 1.7, "prefer_y_max": 2.0,
		})
		waypoints_world.append(spot.position if not spot.is_empty() else h)

func _proposed_garden_stub() -> void:
	## PROPOSED (CEC idea 2026-11-05): hidden flower garden off Grey Harbour Alley.
	## Marker only — no gameplay, not invented as canon. Needs separate CEC yes to build.
	proposed_garden = Node3D.new()
	proposed_garden.name = "PROPOSED_HiddenGarden_GreyHarbourAlley"
	proposed_garden.set_meta("status", "PROPOSED")
	proposed_garden.set_meta("note", "CEC idea: Ingrid hidden garden off Grey Harbour Alley. Not built. No gameplay.")
	add_child(proposed_garden)
	# Park marker west/back of plaza toward Alley mouth (art-only AlleyMood strip); not a spawn.
	proposed_garden.position = Vector3(-8.0, 0.05, 38.0)

func _pose() -> void:
	if body:
		GHRigRestPose.apply(body)

func _hook() -> void:
	hook = GHHotspot.new()
	hook.setup("Ingrid the Florist", Vector3.ZERO, Vector3(0.75, 1.85, 0.75), LOOK, "", false)
	hook.name = "Hook_Ingrid"
	hook.collision_layer = 1 << (world.HOTSPOT_LAYER - 1)
	hook.collision_mask = 0
	hook.monitoring = false
	hook.look_only = false
	add_child(hook)
	hook.position = Vector3(0, 0.95, 0)
	hook.walk_to = global_position + global_transform.basis.z * 1.6
	hook.set_meta("npc_id", "Ingrid")
	hook.set_meta("npc_kind", "florist")
	hook.set_meta("talkable", true)
	hook.set_meta("handler", self)

func _process(dt: float) -> void:
	if waypoints_world.size() < 2: return
	if not moving:
		dwell += dt
		if dwell < WANDER_DWELL_S: return
		dwell = 0.0
		wp_i = (wp_i + 1) % waypoints_world.size()
		moving = true
		# re-apply rest at each stop so arms don't T-pose after long move
	var dest: Vector3 = waypoints_world[wp_i]
	var pos := global_position
	var delta := dest - pos
	delta.y = 0.0
	var dist := delta.length()
	if dist < 0.12:
		moving = false
		global_position = Vector3(dest.x, dest.y, dest.z)
		call_deferred("_pose")
		if hook: hook.walk_to = global_position + global_transform.basis.z * 1.6
		return
	var step: Vector3 = delta.normalized() * minf(WANDER_SPEED * dt, dist)
	var nxt := pos + step
	# Keep feet on floor while sliding
	var gy := GHNpcPlacement.ground_y(world, nxt, nxt.y)
	if not is_nan(gy):
		nxt.y = gy
	global_position = nxt
	if delta.length() > 0.05:
		rotation.y = atan2(delta.x, delta.z)

func interact(kind: String, verb: String) -> Array:
	if kind != "florist" and kind != "Ingrid": return []
	if verb == "look": return [LOOK]
	if verb != "talk": return []
	var act3 := world != null and bool(world.get("act3"))
	var pool: Array = ACT3 if act3 else OVERHEARD
	var line := String(pool[randi() % pool.size()])
	if act3:
		return ["Ingrid: \"%s\"" % line]
	return [
		"(Ingrid the Florist, to the Plaza) \"%s\"" % line,
		"They talk past me, as if I weren't here.",
	]

func look_line(_kind := "") -> String:
	return LOOK
