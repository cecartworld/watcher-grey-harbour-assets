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
var pail: Node3D
var model: Node3D
var pail_base := Transform3D.IDENTITY
var model_base := Transform3D.IDENTITY
## 0..1 rattle strength; eases in when the player walks within NEAR_R, out when they leave.
var vibe := 0.0
var player_near := false
var _t := 0.0

const PAIL_SCALE := Vector3(3.7, 2.55, 3.7)
## Zinc body rim of prop_tobias_pail_polish (pail-local y; the 0.486 AABB top is the handle arc).
const PAIL_RIM_LOCAL := 0.35
## CEC 2026-11-10 3:54 PM PT: water a tiny bit below the rim (visible inner wall band), not flush.
const WATER_LOCAL := 0.32
## Face peeks a little above the zinc rim (rim ≈ 0.35 * 2.55 ≈ 0.89m); neck/body below.
const MODEL_POS := Vector3(0.0, 0.82, -0.10)
## Mesh face looks along model -X (crown +Y). Yaw -90 turns the face to body -Z (Godot forward:
## landward, toward walkers coming up the pier); nose-up tilt dips the eel body/tail into the pail.
const MODEL_YAW_DEG := -90.0
const MODEL_TILT_DEG := 55.0
const HEAD_NOD_DEG := 30.0   # head bone nods back down so the face looks at walkers, not the sky
const MODEL_SCALE := 0.95
const NEAR_R := 3.5      # m (xz) — walk-past radius for the rattle
const SHAKE_M := 0.012   # m peak offset — subtle
const SHAKE_DEG := 1.4   # deg peak tilt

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
	# CEC 2026-11-10 3:32 PM PT: face peeks from the TOP of the pail; pail rattles when you walk past.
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
	_apply_cast()
	call_deferred("_pose")

## A1-PE8: the pail is an Act 2 figure. Hidden in Act 1, including as a silent extra. Placement is unchanged.
func _apply_cast() -> void:
	var on := GHAreaGate.cast_visible("OldTobias", world)
	visible = on
	if hook == null:
		return
	if not hook.has_meta("_cast_layer"):
		hook.set_meta("_cast_layer", hook.collision_layer)
	hook.collision_layer = int(hook.get_meta("_cast_layer")) if on else 0


func _seat_in_pail() -> void:
	pail = body.get_node_or_null("Pail")
	model = body.get_node_or_null("Model")
	if pail == null:
		push_warning("GHOldTobiasBench: no Pail on rig")
		return
	# Pail body is ~0.35m tall (handle arc to 0.486) / ~0.31m wide at rest. Scale up so Tobias fits.
	# Zinc rim ≈ PAIL_RIM_LOCAL * PAIL_SCALE.y ≈ 0.89m; water surface ≈ 0.82m.
	pail.position = Vector3.ZERO
	pail.scale = PAIL_SCALE
	pail.rotation_degrees = Vector3(0, 12.0, 0)
	_fill_pail_water(pail)
	if model:
		# Humanfish mesh lies along X (~1.0m long, ~0.22m tall); HEAD/FACE is the -X end
		# (head bone ≈ x -0.28, snout ≈ x -0.50; tail toward +X). Face points along -X.
		# Face forward + tilted up out of the water; body/tail angled down under the surface.
		var bas := Basis(Vector3.RIGHT, deg_to_rad(MODEL_TILT_DEG)) * Basis(Vector3.UP, deg_to_rad(MODEL_YAW_DEG))
		model.transform = Transform3D(bas.scaled(Vector3.ONE * MODEL_SCALE), MODEL_POS)
	pail_base = pail.transform
	if model: model_base = model.transform

func _fill_pail_water(p: Node3D) -> void:
	if p.has_node("PailWater"): return
	var water := MeshInstance3D.new()
	water.name = "PailWater"
	var cyl := CylinderMesh.new()
	# Pail-local units: inner wall r ≈ 0.148 near the top, ≈ 0.117 at the base (tapered bucket).
	var bottom := 0.02
	cyl.top_radius = 0.145
	cyl.bottom_radius = 0.115
	cyl.height = WATER_LOCAL - bottom
	cyl.radial_segments = 24
	water.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.26, 0.30, 0.9)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.08
	mat.metallic = 0.1
	water.material_override = mat
	# Surface at WATER_LOCAL, a sliver under the PAIL_RIM_LOCAL zinc rim.
	water.position = Vector3(0.0, bottom + cyl.height * 0.5, 0.0)
	p.add_child(water)

func _pose() -> void:
	if body == null: return
	# Rest pose stops any players and resets bones. Its spine-only branch aims spine_03 toward
	# body-forward, which would bend him back over the rim; clear that so the face stays up.
	GHRigRestPose.apply(body)
	var sk_list: Array = body.find_children("*", "Skeleton3D", true, false)
	for sk in sk_list:
		var skel := sk as Skeleton3D
		if skel.has_method("clear_bones_global_pose_override"):
			skel.clear_bones_global_pose_override()
		skel.reset_bone_poses()
		_nod_head(skel)
		skel.force_update_all_bone_transforms()

## Rotate the head bone about model Z (nose -X toward -Y) so the face tips forward over the rim.
func _nod_head(skel: Skeleton3D) -> void:
	var hi := skel.find_bone("head")
	if hi < 0: return
	skel.force_update_all_bone_transforms()
	var gp := skel.get_bone_global_pose(hi)
	var want := Basis(Vector3.FORWARD * -1.0, deg_to_rad(HEAD_NOD_DEG)) * gp.basis
	var pi := skel.get_bone_parent(hi)
	var parent_b := skel.get_bone_global_pose(pi).basis if pi >= 0 else Basis.IDENTITY
	skel.set_bone_pose_rotation(hi, (parent_b.inverse() * want).orthonormalized().get_rotation_quaternion())

# ------------------------------------------------------------ walk-past pail rattle
## Small shake of the pail (and Tobias inside it) while the player is within NEAR_R.
## Same idea as GHBoothHelpline's ringing shake: offset from a stored base transform.
func player_xz_distance() -> float:
	if world == null: return INF
	var pl = world.get("player")
	if pl == null or not (pl is Node3D) or not is_instance_valid(pl): return INF
	var d: Vector3 = (pl as Node3D).global_position - global_position
	return Vector2(d.x, d.z).length()

func _process(dt: float) -> void:
	_apply_cast()
	if pail == null: return
	var want := 1.0 if player_xz_distance() < NEAR_R else 0.0
	player_near = want > 0.5
	vibe = move_toward(vibe, want, dt * (4.0 if want > vibe else 2.0))
	_t += dt
	_apply_vibe()

func _apply_vibe() -> void:
	if vibe <= 0.001:
		if pail.transform != pail_base:
			pail.transform = pail_base
			if model: model.transform = model_base
		return
	# Two detuned sines = nervous rattle, with brief pauses so it reads as "something's in there".
	var gate := 1.0 if fmod(_t, 1.7) < 1.1 else 0.25
	var a := vibe * gate
	var kx := sin(_t * 61.0) * 0.6 + sin(_t * 37.0) * 0.4
	var kz := sin(_t * 53.0 + 1.3)
	var off := Vector3(kx * SHAKE_M, absf(sin(_t * 45.0)) * SHAKE_M * 0.35, kz * SHAKE_M * 0.7) * a
	var tilt := Basis(Vector3(0, 0, 1), deg_to_rad(SHAKE_DEG) * kx * a) * Basis(Vector3(1, 0, 0), deg_to_rad(SHAKE_DEG) * 0.6 * kz * a)
	pail.transform = Transform3D(tilt * pail_base.basis, pail_base.origin + off)
	if model:
		model.transform = Transform3D(tilt * model_base.basis, tilt * model_base.origin + off)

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
