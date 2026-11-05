class_name GHOldTobiasBench
extends Node3D
## Old Tobias @ Pier 3 end bench R1.02 (CEC 2026-11-05 2:49 PM yes).
## Deaf-ish pier elder; ear trumpets + pail (prop already on old_tobias_rig_v1).
## Do NOT confuse with Tobias Wren (young Pier 1 fisherman, v34 townsfolk).
## Bench: feet on pier deck / bench collider via GHNpcPlacement; rest pose if T-pose (no idle clips).
## Branch cornelius-place-tobias — no merge/push without further CEC yes.

const RIG := "res://scenes/characters_rig_v1/old_tobias_rig_v1.tscn"
## Pier 3 end (R1.02): near Watcher post (-0.35, 0, -43.6) but clear; seaward of mid-pier reading bench (1.15,0,-20).
const BENCH_HINT := Vector3(1.6, 0.0, -40.5)
const YAW_DEG := 180.0  # face back toward harbour / approaching pier traffic
const LOOK := "Old Tobias: only his head and ear trumpets poke from a water-filled pail on the Pier 3 end bench — the rest of him is the herring-aid bath. Not Tobias Wren of Pier 1. He watches the tide the way other men watch a clock."
const OVERHEARD := [
	"Mmm. Tide's late. Or I am.",
	"(A wet cough into an ear trumpet.) Fish don't write, lad.",
	"Pail's for herring-aid. Or regrets. Same weight.",
]
const ACT3 := [
	"Watcher. Bring the book back under the pier when you're done. Rowena keeps a shell for returns.",
	"Sea's the same. Men aren't. Sit if you like — the bench holds two regrets.",
]

var main: Node3D
var world: Node3D
var body: Node3D
var hook: GHHotspot
var placed: Dictionary = {}

static func attach(w: Node3D) -> GHOldTobiasBench:
	var m: Node3D = w.main
	if m.has_node("OldTobiasBench"): return m.get_node("OldTobiasBench")
	var n := GHOldTobiasBench.new()
	n.name = "OldTobiasBench"
	n.main = m
	n.world = w
	m.add_child(n)
	n._build()
	return n

func _build() -> void:
	var ps: PackedScene = load(RIG)
	if ps == null:
		push_error("GHOldTobiasBench: missing %s" % RIG)
		return
	body = ps.instantiate()
	body.name = "OldTobias"
	add_child(body)
	# CEC 2026-11-05: giant pail with water; Tobias sits inside, only head popping out.
	_seat_in_pail()
	var watcher := Vector3(-0.35, 0.0, -43.6)
	var pier_bench := Vector3(1.15, 0.0, -20.0)  # GHLibraryLoop mid-pier reading bench — not his seat
	var lantern := Vector3(1.0, 0.0, -42.6)
	placed = GHNpcPlacement.place_on_ground(world, BENCH_HINT, {
		"radius": 0.65,
		"height": 1.55,
		"prefer_y_max": 1.2,
		"keep_out": [[watcher, 2.4], [lantern, 1.4], [pier_bench, 2.0]],
	})
	if placed.is_empty():
		push_error("GHOldTobiasBench: no clear pier deck near %s" % BENCH_HINT)
		global_position = BENCH_HINT
	else:
		global_position = placed.position
		print("[old_tobias_bench] at %s floor=%s nudged=%s (hint %s)" % [
			placed.position, placed.floor, placed.nudged, BENCH_HINT])
	rotation_degrees.y = YAW_DEG
	_hook()
	call_deferred("_pose")


func _seat_in_pail() -> void:
	var pail: Node3D = body.get_node_or_null("Pail")
	var model: Node3D = body.get_node_or_null("Model")
	if pail == null:
		push_warning("GHOldTobiasBench: no Pail on rig")
		return
	# Pail mesh is ~0.49m tall / ~0.32m wide at rest. Scale up so Tobias fits inside;
	# keep rim near chest height so a vertical coil only shows the head + ear trumpets.
	pail.position = Vector3(0.0, 0.0, 0.0)
	pail.scale = Vector3(3.7, 2.55, 3.7)
	pail.rotation_degrees = Vector3(0, 12.0, 0)
	_fill_pail_water(pail)
	if model:
		# Model AABB is ~1.0m along X and only ~0.22m tall; stand him on end in the pail.
		# Rim ≈ 0.486 * 2.6 ≈ 1.26m. Half-length ≈ 0.45 → head peeks ~0.2m above rim.
		model.position = Vector3(0.0, 1.04, 0.0)
		model.rotation_degrees = Vector3(5.0, 50.0, 88.0)
		model.scale = Vector3(0.95, 0.95, 0.95)

func _fill_pail_water(pail: Node3D) -> void:
	if pail.has_node("PailWater"): return
	var water := MeshInstance3D.new()
	water.name = "PailWater"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.44
	cyl.bottom_radius = 0.44
	cyl.height = 0.1
	cyl.radial_segments = 16
	water.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.45, 0.55, 0.62)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.15
	mat.metallic = 0.05
	water.material_override = mat
	# Local to unscaled pail root: sit just under the rim after pail scale.
	water.position = Vector3(0.0, 0.39, 0.0)
	pail.add_child(water)

func _pose() -> void:
	if body:
		GHRigRestPose.apply(body)

func _hook() -> void:
	hook = GHHotspot.new()
	hook.setup("Old Tobias", Vector3.ZERO, Vector3(0.9, 1.7, 0.9), LOOK, "", false)
	hook.name = "Hook_OldTobias"
	hook.collision_layer = 1 << (world.HOTSPOT_LAYER - 1)
	hook.collision_mask = 0
	hook.monitoring = false
	hook.look_only = false
	add_child(hook)
	hook.position = Vector3(0, 1.55, 0)
	hook.walk_to = global_position + global_transform.basis.z * 1.7
	hook.set_meta("npc_id", "OldTobias")
	hook.set_meta("npc_kind", "pier_elder")
	hook.set_meta("talkable", true)
	hook.set_meta("handler", self)
	# Explicitly not Tobias Wren
	hook.set_meta("not_id", "TobiasWren")

func interact(kind: String, verb: String) -> Array:
	if kind != "pier_elder" and kind != "OldTobias": return []
	if verb == "look": return [LOOK]
	if verb != "talk": return []
	var act3 := world != null and bool(world.get("act3"))
	var pool: Array = ACT3 if act3 else OVERHEARD
	var line := String(pool[randi() % pool.size()])
	if act3:
		return ["Old Tobias: \"%s\"" % line]
	return [
		"(Old Tobias, half to the pail) \"%s\"" % line,
		"They talk past me, as if I weren't here.",
	]

func look_line(_kind := "") -> String:
	return LOOK
