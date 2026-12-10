class_name GHOldTobiasBench
extends Node3D
## Old Tobias @ Pier 3 end bench R1.02 (CEC 2026-11-05 2:49 PM yes).
## Deaf-ish pier elder; ear trumpets + pail (prop already on old_tobias_rig_v1).
## Do NOT confuse with Tobias Wren (young Pier 1 fisherman, v34 townsfolk).
## Bench: feet on pier deck / bench collider via GHNpcPlacement; rest pose if T-pose (no idle clips).
## Branch cornelius-place-tobias — no merge/push without further CEC yes.
## Brautigan sets Round 1 (CEC t356u / t357u / t359u via Inspira's 3 Dec packet, A2-PE26 / A1-PE8):
##  * the ONE silver pail now stands on the deck BESIDE the Pier 3 end bench spot, landward of it (z > -40.5),
##    toward the east rail, leaving a ~1.3 m walkway on the west side; clear of the lantern and the Watcher's post.
##  * the pail is widened 1.17 -> 1.26 m outer (PAIL_SCALE x/z 3.7 -> 4.0); height (2.55) unchanged so his peek,
##    the rim (~0.89 m) and the water (~0.82 m) stay where they were. Old Tobias himself is unchanged.
##  * hidden until act >= 2 (t333u: neither he nor Finkman is in Act 1 space). Off switch for the move: GH_TOBIAS_PAIL_MOVE=0
##    (old on-the-bench hint + 1.17 m pail; the act gate stays).
##  * the player bends down to talk to him (canon): a short lean of the Revenant figure / the Act 3 Watcher crouch.

const RIG := "res://scenes/characters_rig_v1/old_tobias_rig_v1.tscn"
## Pier 3 end (R1.02): near Watcher post (-0.35, 0, -43.6) but clear; seaward of mid-pier reading bench (1.15,0,-20).
const BENCH_HINT := Vector3(1.6, 0.0, -40.5)
## Round 1: pail centre landward of the bench spot (bench end ~z -39.6), toward the east rail (deck x +-1.39).
## Rails: thin colliders at x +-1.42 (inner faces +-1.36). Pail half-width 0.63 m -> east edge x ~1.27, west walkway
## x -1.36 .. ~0.01 (~1.37 m clear).
const PAIL_HINT := Vector3(0.64, 0.0, -38.80)
const PAIL_OUTER_M := 1.26
const PLACE_RADIUS := 0.70        # 0.63 m half-width + a little (was 0.65 for the figure on the bench)
const BEND_LEAN := 0.45           # rad: the player bends down to Old Tobias in his pail
const BEND_DROP := 0.22           # m
const BEND_S := 2.4               # s held while he answers
const SHOW_FROM_ACT := 2
## There is no bench mesh at the Pier 3 end on origin/main (only the BENCH_HINT spot in this script). Inspira's Round 1
## ruling (3 Dec 2026): bench ON. The repo's own wooden-bench-02e2c8.glb (the Pier 3 mid-pier reading bench,
## GHLibraryLoop; no new model) sits on the east rail at the bench spot, the pail landward of it and toward the east
## rail, the walk on the west. GH_PIER3_END_BENCH=0 leaves the end bare (the pre-ruling state).
const END_BENCH_SPOT := Vector3(1.12, 0.0, -40.5)   # spans z -41.4 .. -39.6, x ~0.86 .. 1.38 (east rail)
var end_bench: Node3D

static func end_bench_on() -> bool:
	return OS.get_environment("GH_PIER3_END_BENCH") != "0"
const YAW_DEG := 180.0  # face back toward harbour / approaching pier traffic
const LOOK := "Old Tobias: only his head and ear trumpets poke from a water-filled silver pail beside the Pier 3 end bench — the rest of him is the herring-aid bath. Not Tobias Wren of Pier 1. He watches the tide the way other men watch a clock."
## Pre-Round-1 line (the pail stood on the bench). Kept for GH_TOBIAS_PAIL_MOVE=0.
const LOOK_ON_BENCH := "Old Tobias: only his head and ear trumpets poke from a water-filled pail on the Pier 3 end bench — the rest of him is the herring-aid bath. Not Tobias Wren of Pier 1. He watches the tide the way other men watch a clock."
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

## Round 1 widen (t359u): 1.26 m outer / 1.18 m inner / 0.82 m water. Width only; y stays 2.55.
const PAIL_SCALE := Vector3(4.0, 2.55, 4.0)
const PAIL_SCALE_OLD := Vector3(3.7, 2.55, 3.7)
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

static func moved() -> bool:
	return OS.get_environment("GH_TOBIAS_PAIL_MOVE") != "0"

func pail_scale() -> Vector3:
	return PAIL_SCALE if moved() else PAIL_SCALE_OLD

func hint() -> Vector3:
	return PAIL_HINT if moved() else BENCH_HINT

func look_text() -> String:
	return LOOK if moved() else LOOK_ON_BENCH

## Story act: world.act3 wins, then Globals.act, else 1 (same pattern as GHBureauTax / GHLens).
func story_act() -> int:
	if world != null and bool(world.get("act3")): return 3
	var g := get_tree().root.get_node_or_null("Globals") if is_inside_tree() else null
	return int(g.act) if g and g.get("act") != null else 1

## A1-PE8: not in Act 1 space (t333u). Shown from Act 2.
func shown() -> bool:
	return story_act() >= SHOW_FROM_ACT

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
	placed = GHNpcPlacement.place_on_ground(world, hint(), {
		"radius": PLACE_RADIUS if moved() else 0.65,
		"height": 1.55,
		"prefer_y_max": 1.2,
		"keep_out": [[watcher, 2.4], [lantern, 1.4], [pier_bench, 2.0]],
	})
	if placed.is_empty():
		push_error("GHOldTobiasBench: no clear pier deck near %s" % hint())
		global_position = hint()
	else:
		global_position = placed.position
		print("[old_tobias_bench] at %s floor=%s nudged=%s (hint %s)" % [
			placed.position, placed.floor, placed.nudged, hint()])
	rotation_degrees.y = YAW_DEG
	if end_bench_on() and ResourceLoader.exists(GHLibraryLoop.BENCH_GLB):
		end_bench = (load(GHLibraryLoop.BENCH_GLB) as PackedScene).instantiate() as Node3D
		end_bench.name = "Pier3EndBench"
		main.add_child(end_bench)
		end_bench.global_position = END_BENCH_SPOT
		end_bench.rotation_degrees.y = GHLibraryLoop.PIER_BENCH_YAW
	_hook()
	_apply_cast()
	call_deferred("_pose")
	_sync_shown()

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
	pail.scale = pail_scale()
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

## Act gate (A1-PE8): figure, pail and hotspot all off in Act 1.
var _shown := true
func _sync_shown() -> void:
	var on := shown()
	if on == _shown and body and body.visible == on: return
	_shown = on
	if body: body.visible = on
	if hook: hook.collision_layer = (1 << (world.HOTSPOT_LAYER - 1)) if on and world else 0
	if not on:
		vibe = 0.0
		player_near = false
		if pail and pail.transform != pail_base:
			pail.transform = pail_base
			if model: model.transform = model_base

func _process(dt: float) -> void:
	_apply_cast()
	_sync_shown()
	if not _shown: return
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
	hook.setup("Old Tobias", Vector3.ZERO, Vector3(1.3, 1.7, 1.3) if moved() else Vector3(0.9, 1.7, 0.9), look_text(), "", false)
	hook.name = "Hook_OldTobias"
	hook.collision_layer = 1 << (world.HOTSPOT_LAYER - 1)
	hook.collision_mask = 0
	hook.monitoring = false
	hook.look_only = false
	add_child(hook)
	hook.position = Vector3(0, 1.55, 0)
	# He faces landward (-basis.z); talk from in front of the pail, on the landward side.
	hook.walk_to = global_position - global_transform.basis.z * 1.25 if moved() else global_position + global_transform.basis.z * 1.7
	hook.set_meta("npc_id", "OldTobias")
	hook.set_meta("npc_kind", "pier_elder")
	hook.set_meta("talkable", true)
	hook.set_meta("handler", self)
	# Explicitly not Tobias Wren
	hook.set_meta("not_id", "TobiasWren")

func interact(kind: String, verb: String) -> Array:
	if kind != "pier_elder" and kind != "OldTobias": return []
	if not _shown: return []
	if verb == "look": return [look_text()]
	if verb != "talk": return []
	bend_down()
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
	return look_text()

# ------------------------------------------------------------ the player bends down to him
## Canon: Old Tobias is in a pail, so the player bends down to talk. Acts 1-2: lean the Revenant figure forward a
## little and lower it, then straighten. Act 3: the Watcher's own GHCrouch (force crouch, then auto).
var bending := false
func bend_target() -> Node3D:
	var pl = world.get("player") if world else null
	if not (pl is Node3D) or not is_instance_valid(pl): return null
	var w3 := (pl as Node3D).get_node_or_null("Watcher") as Node3D
	if w3: return w3
	return (pl as Node3D).get_node_or_null("Figure") as Node3D

func bend_down(hold := BEND_S) -> bool:
	var t := bend_target()
	if t == null or bending: return false
	bending = true
	var cr := t.get_node_or_null("Crouch")
	if cr and "force" in cr:
		cr.set("force", 1)
		var tw3 := create_tween()
		tw3.tween_interval(hold)
		tw3.finished.connect(func():
			if is_instance_valid(cr): cr.set("force", 0)
			bending = false)
		return true
	var base_p := t.position
	var base_r := t.rotation
	var tw := create_tween()
	tw.tween_property(t, "position", base_p + Vector3(0, -BEND_DROP, 0), 0.35)
	tw.parallel().tween_property(t, "rotation", base_r + Vector3(BEND_LEAN, 0, 0), 0.35)
	tw.tween_interval(hold)
	tw.tween_property(t, "position", base_p, 0.4)
	tw.parallel().tween_property(t, "rotation", base_r, 0.4)
	tw.finished.connect(func(): bending = false)
	return true
