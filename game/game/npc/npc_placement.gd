class_name GHNpcPlacement
extends RefCounted
## Reusable NPC / character placement that honours real-world physics (CEC 2026-11-05 pt345u).
##
## Use for every harbour NPC drop-in (Finkman done; later Pages / Ingrid / Vane / Old Tobias):
##   var spot := GHNpcPlacement.place_on_ground(world, hint, {"radius": 0.45, "height": 1.75})
##   node.global_position = spot.position
##
## Rules:
##  1. Raycast DOWN and accept only walkable floor colliders (Land / Plaza / Quay / Deck / Walk / Ramp).
##     Props, trees, net racks, booths, boulders are NOT floors — skip through them until floor or give up.
##  2. Cylinder body probe at the snapped pose must not hit non-floor statics (trees, racks, rocks, props).
##  3. If the hint is blocked, spiral-nudge in the XZ plane until a clear floor spot is found (or return {}).
##
## Returns {} on failure. On success: {position: Vector3, floor: String, nudged: bool, attempts: int}.

const FLOOR_EXACT := ["GH_COL_Land", "GH_COL_QuayStreet", "GH_COL_Plaza"]
const FLOOR_SUBSTR := ["Deck", "Walk", "Ramp", "Apron"]
## Not walk-blockers for standing NPCs (screens, probes, talk hooks, invisible helpers).
const IGNORE_EXACT := ["ScreenCol"]
const IGNORE_SUBSTR := ["Screen", "Hook_", "Hotspot", "Probe", "Trigger", "KeepOut"]
## Default human-ish capsule (phone-LOD townsfolk / rig_v1).
const DEFAULT_RADIUS := 0.85  # wide enough to clear thin poles / PeriodDressing props
const DEFAULT_HEIGHT := 1.75
const RAY_UP := 12.0
const RAY_DOWN := 25.0
const MAX_SKIP := 14
const NUDGE_RINGS := 8
const NUDGE_STEP := 0.55
const NUDGE_RAYS := 12

static func is_floor_name(n: String) -> bool:
	if n in FLOOR_EXACT: return true
	for s in FLOOR_SUBSTR:
		if n.contains(s): return true
	return false

static func is_ignored_name(n: String) -> bool:
	if n in IGNORE_EXACT: return true
	for s in IGNORE_SUBSTR:
		if n.contains(s): return true
	return false

static func _space(world: Node3D) -> PhysicsDirectSpaceState3D:
	if world == null or world.get_world_3d() == null: return null
	return world.get_world_3d().direct_space_state

## Down-ray that skips non-floor colliders. {} if no walkable floor under xz.
static func ground_hit(world: Node3D, xz: Vector3, exclude: Array = []) -> Dictionary:
	var sp := _space(world)
	if sp == null: return {}
	var from := Vector3(xz.x, xz.y + RAY_UP, xz.z)
	var to := Vector3(xz.x, xz.y - RAY_DOWN, xz.z)
	var excl: Array = exclude.duplicate()
	for _i in MAX_SKIP:
		var q := PhysicsRayQueryParameters3D.create(from, to)
		q.exclude = excl
		q.collide_with_areas = false
		var h: Dictionary = sp.intersect_ray(q)
		if h.is_empty(): return {}
		var n := String(h.collider.name) if h.collider else ""
		if is_floor_name(n):
			return {"position": h.position, "normal": h.normal, "collider": h.collider, "name": n}
		if h.collider:
			excl.append(h.collider.get_rid())
		from = h.position + Vector3(0, -0.04, 0)
	return {}

static func ground_y(world: Node3D, xz: Vector3, fallback := NAN) -> float:
	var h := ground_hit(world, xz)
	return h.position.y if not h.is_empty() else fallback

## True when a standing body at `at` (feet on floor) is clear of non-floor statics.
static func is_clear(world: Node3D, at: Vector3, radius := DEFAULT_RADIUS, height := DEFAULT_HEIGHT, exclude: Array = []) -> bool:
	return blockers(world, at, radius, height, exclude).is_empty()

## Names of non-floor colliders overlapping the standing cylinder (empty = clear).
static func blockers(world: Node3D, at: Vector3, radius := DEFAULT_RADIUS, height := DEFAULT_HEIGHT, exclude: Array = []) -> Array:
	var sp := _space(world)
	if sp == null: return ["no_space"]
	var sh := CylinderShape3D.new()
	sh.radius = radius
	sh.height = height
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = Transform3D(Basis.IDENTITY, at + Vector3(0, height * 0.5 + 0.02, 0))
	q.collision_mask = 0xFFFFFFFF
	q.collide_with_areas = false
	q.exclude = exclude
	var bad: Array = []
	for c in sp.intersect_shape(q, 24):
		var n := String(c.collider.name) if c.collider else "?"
		if is_floor_name(n) or is_ignored_name(n): continue
		bad.append(n)
	return bad

## Snap `hint` to walkable ground and ensure body clearance; spiral-nudge if needed.
## opts: radius, height, exclude (Array of RIDs), max_rings, step, prefer_y_max (reject floor above this),
## keep_out (Array of [Vector3, radius] XZ circles — e.g. baked trees with no dedicated collider).
static func place_on_ground(world: Node3D, hint: Vector3, opts: Dictionary = {}) -> Dictionary:
	var radius := float(opts.get("radius", DEFAULT_RADIUS))
	var height := float(opts.get("height", DEFAULT_HEIGHT))
	var exclude: Array = opts.get("exclude", [])
	var max_rings := int(opts.get("max_rings", NUDGE_RINGS))
	var step := float(opts.get("step", NUDGE_STEP))
	var prefer_y_max := float(opts.get("prefer_y_max", 1.5))
	## keep_out: Array of [Vector3 centre, float radius] — XZ circles to stay outside (baked trees, booth trunks).
	var keep_out: Array = opts.get("keep_out", [])
	var attempts := 0
	# Ring 0 = hint itself; then expanding spiral.
	for ring in range(max_rings + 1):
		var samples: Array = [Vector2(0, 0)] if ring == 0 else []
		if ring > 0:
			var rays := NUDGE_RAYS + ring * 2
			for i in rays:
				var ang := TAU * float(i) / float(rays)
				samples.append(Vector2(cos(ang), sin(ang)) * (step * float(ring)))
		for s in samples:
			attempts += 1
			var xz := Vector3(hint.x + s.x, hint.y, hint.z + s.y)
			if _in_keep_out(xz, keep_out): continue
			var g := ground_hit(world, xz, exclude)
			if g.is_empty(): continue
			var gy: float = g.position.y
			if gy > prefer_y_max: continue
			var at := Vector3(xz.x, gy, xz.z)
			if not is_clear(world, at, radius, height, exclude): continue
			return {
				"position": at,
				"floor": String(g.name),
				"nudged": ring > 0 or not s.is_zero_approx(),
				"attempts": attempts,
				"hint": hint,
			}
	return {}

static func _in_keep_out(xz: Vector3, keep_out: Array) -> bool:
	for k in keep_out:
		var c: Vector3 = k[0]
		var r: float = float(k[1])
		if Vector2(xz.x - c.x, xz.z - c.z).length() < r:
			return true
	return false
