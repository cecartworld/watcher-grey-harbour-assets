class_name GHLookoutCrowFeeding
extends Node3D
## Lookout crow-feeding hotspot (Brautigan + Arthur). Layer only: no landscape
## edits, no wildlife_dressing.gd edits, no crow mesh move. Art dressing (seed
## dish, scatter, perch) belongs on child ArthurSeedDressingAnchor — Arthur adds
## it. Feeding rules belong to Inspira.
##
## CEC 2026-11-11 11:53 PM PT, own words (CANON): the Lookout is an ADDITIONAL
## feeding spot. Stage 1 teaching stays the Plaza fountain (P2.197). Feeding
## here works exactly like the Plaza: I.birdseed, counts toward crows_taught,
## then the once-a-Day corvid_kin +1 (P2.228). No new rule or reward.
## Design: lore/corvid-kinship-system-v42.md, also PR #11 (do not amend that PR).
##
## Crow lookup (Arthur draft PR #12, branch cursor/wildlife-path-loops-57a7 — do
## not edit it): node LookoutCrow, group lookout_crow, glide ping-pong whose
## first point is the staged home (1.4, 50.6). The crow is optional: this PR
## may land first, and find_lookout_crow() must not crash if it is missing.

const LS := preload("res://game/library/library_state.gd")

## Inland of the crow's home perch, clear of PR #12's glide loop (home 1.4, 50.6
## then seaward to about 1.82, 49.72). Yaw 170 matches the staged crow rest.
const POS := Vector3(1.35, 0.0, 51.22)
const YAW := 170.0
const PLAYER_STAND := Vector3(1.15, 0.0, 51.75)
const HOTSPOT_SIZE := Vector3(0.9, 1.3, 0.9)
const ANCHOR_NAME := "ArthurSeedDressingAnchor"
const KIND := "lookout_crow_feeding"
const LOOK := "A worn patch of the Lookout boards, just inland of where a crow keeps its watch. Seed would sit well here."
const CLOSED_LINE := "The Lookout is chained shut. The crows will have to wait."
const STUB_NO_ITEM := "I'd feed the crows if I had birdseed. Cookie, Mrs. Crumb, or the prize shelf (P2.197 / P2.227 / P2.240)."
const STUB_NO_PATH := "The boards are ready for seed, but the kinship system is not wired yet. Same rules as the Plaza fountain (P2.197 / P2.228)."
## PR #12 planned loop (xz offsets from home 1.4, 50.6). Used only to stay clear;
## this script never moves the crow. Points may shrink if the path fitter nudges.
const LOOP_HOME := Vector2(1.4, 50.6)
const LOOP_OFFSETS := [Vector2(0.72, -0.30), Vector2(0.42, -0.88), Vector2(-0.10, -0.45)]
const LOOP_CLEAR := 0.50

var main: Node3D
var world: Node3D
var hotspot: GHHotspot
var anchor: Node3D
var _layer := 0

static func attach(w: Node3D) -> GHLookoutCrowFeeding:
	var m: Node3D = w.main
	if m.has_node("LookoutCrowFeeding"):
		return m.get_node("LookoutCrowFeeding")
	var n := GHLookoutCrowFeeding.new()
	n.name = "LookoutCrowFeeding"
	n.main = m
	n.world = w
	m.add_child(n)
	n._build()
	return n

func _floor_y(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 30, z), Vector3(x, -5, z))
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		return float(hit.position.y)
	return 13.0

func _build() -> void:
	var y := _floor_y(POS.x, POS.z)
	global_position = Vector3(POS.x, y, POS.z)
	rotation_degrees.y = YAW
	anchor = Node3D.new()
	anchor.name = ANCHOR_NAME
	add_child(anchor)
	# Invisible marker only. No seed dish, perch, or other art meshes — Arthur
	# parents those to ArthurSeedDressingAnchor.
	var mark := Marker3D.new()
	mark.name = "DebugMarker"
	anchor.add_child(mark)
	hotspot = GHHotspot.new()
	var stand := Vector3(PLAYER_STAND.x, _floor_y(PLAYER_STAND.x, PLAYER_STAND.z), PLAYER_STAND.z)
	hotspot.setup("Lookout crow feeding", Vector3.ZERO, HOTSPOT_SIZE, LOOK, "", false, stand)
	hotspot.name = "Hook_lookout_crow_feeding"
	hotspot.look_only = false
	_layer = 1 << (world.HOTSPOT_LAYER - 1)
	hotspot.collision_mask = 0
	hotspot.monitoring = false
	add_child(hotspot)
	hotspot.position = Vector3(0, 0.65, 0)
	hotspot.set_meta("npc_id", KIND)
	hotspot.set_meta("npc_kind", KIND)
	hotspot.set_meta("talkable", false)
	hotspot.set_meta("scope", self)
	_sync()

func lookout() -> Node:
	return main.get_node_or_null("Lookout") if main else null

func reachable() -> bool:
	var lk = lookout()
	return lk != null and (bool(lk.get("gate_open")) or lk.unlocked())

func clickable() -> bool:
	return hotspot != null and hotspot.collision_layer != 0 and hotspot.monitorable

func _sync() -> void:
	if hotspot:
		hotspot.collision_layer = _layer if reachable() else 0

func _process(_d: float) -> void:
	_sync()

## Optional. Returns the PR #12 mover if that branch (or a later merge) is in
## the tree; otherwise null. Never errors. Never moves or reparents the crow.
func find_lookout_crow() -> Node3D:
	var roots: Array = []
	if world:
		roots.append(world)
	if main and main != world:
		roots.append(main)
	var tree := get_tree()
	if tree and tree.root and tree.root not in roots:
		roots.append(tree.root)
	for r in roots:
		if r == null:
			continue
		var n = r.find_child("LookoutCrow", true, false)
		if n is Node3D:
			return n
	if tree:
		for n in tree.get_nodes_in_group("lookout_crow"):
			if n is Node3D:
				return n
	return null

## Designed loop xz (home + offsets). For keep-out checks and placement notes.
static func designed_loop_xz() -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.append(LOOP_HOME)
	for o in LOOP_OFFSETS:
		pts.append(LOOP_HOME + o)
	return pts

static func loop_clearance(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var pts := designed_loop_xz()
	var best := 1000.0
	for i in pts.size() - 1:
		best = minf(best, _seg(p, pts[i], pts[i + 1]))
	return best

static func _seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var den := ab.length_squared()
	if den < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / den, 0.0, 1.0)
	return p.distance_to(a + ab * t)

## I.birdseed is designed (3 feeds, never popcorn) but is not a Popochiu item yet.
## Dorcas' prize shelf lists birdseed at 8 tickets with item: "".
static func has_birdseed(inv: Node = null) -> bool:
	# TODO(P2.197): hook I.birdseed / inventory id "Birdseed" once Inspira adds it.
	if inv == null:
		var ml := Engine.get_main_loop()
		if ml is SceneTree:
			var g: Node = (ml as SceneTree).root.get_node_or_null("Globals")
			if g and g.get("I"):
				inv = g.I
	if inv and inv.has_method("is_item_in_inventory"):
		for id in ["Birdseed", "birdseed", "I.birdseed"]:
			if inv.is_item_in_inventory(id):
				return true
	return false

## Reuse the Plaza fountain feeding function if Inspira has landed one.
## Searched on origin/main (a84fde73, after PR #11 lore): no plaza/corvid feed
## helper exists in *.gd yet (no crows_taught / corvid_kin state writes).
static func _shared_feed() -> Callable:
	for path in [
		"res://game/layout/plaza_fountain.gd",
		"res://game/layout/corvid_kin.gd",
		"res://game/layout/crow_feeding.gd",
	]:
		if not ResourceLoader.exists(path):
			continue
		var sc = load(path)
		if sc is GDScript and sc.has_method("try_feed"):
			return Callable(sc, "try_feed")
	if ClassDB.class_exists("GHCorvidKin"):
		var inst = ClassDB.instantiate("GHCorvidKin")
		if inst and inst.has_method("try_feed"):
			return inst.try_feed
	if ClassDB.class_exists("GHPlazaFountain"):
		var inst2 = ClassDB.instantiate("GHPlazaFountain")
		if inst2 and inst2.has_method("try_feed"):
			return inst2.try_feed
	return Callable()

## Shared entry so the Plaza fountain can call the same path later.
## spot is "lookout" or "plaza" — both use the same rules, no extra reward.
static func try_feed(spot := "lookout") -> Dictionary:
	var shared := _shared_feed()
	if shared.is_valid():
		return shared.call(spot)
	# Stub only. Do not invent state writes here.
	# TODO(P2.197): consume one I.birdseed feed (3 feeds per sack). Never popcorn
	#   (popcorn is Selkie / Sea Scorpions).
	# TODO(P2.197): on 3 different Days at any feeding spot (Plaza fountain or
	#   this Lookout spot), set crows_taught. LS.day() and LS.flags() exist and
	#   can hook cleanly once Inspira owns the writes.
	# TODO(P2.228): after crows_taught, corvid_kin 0-5, +1 max once per Day
	#   (feeding / fledgling / twine). Two named extra-kin exceptions stay in
	#   the design doc. Daily cap must be shared with the Plaza path.
	# Design is in https://github.com/cecartworld/watcher-grey-harbour-assets/pull/11
	# (merged lore; do not amend that PR).
	if not has_birdseed():
		return {"ok": false, "stub": true, "lines": [STUB_NO_ITEM]}
	return {"ok": false, "stub": true, "lines": [STUB_NO_PATH]}

func use() -> Dictionary:
	if not reachable():
		return {"ok": false, "stub": true, "lines": [CLOSED_LINE]}
	return try_feed("lookout")
