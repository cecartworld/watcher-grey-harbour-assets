class_name GHSeaScorpionsFisherman
extends Node3D
## CEC 20 Nov (via Dali, t83u): the Sea Scorpions fisherman stands on the MiddlePier barrel
## ship. Visual only. Act 1 is binocular look-only, so this adds no hotspot, flag, or puzzle.
## The popcorn jump belongs to Inspira later; the forty lobsters stay separate nodes for that.
##
## The ship lives in GHPropDressing as small_ship (q_small_ship_sailed.glb). Its MultiMesh
## instance is scaled to a 3.95 m height (about 2.5x on the imported hull, historically
## described as 5x). This node is parented to the world, not to that MultiMesh, and its
## basis scale stays 1 so the 1.80 m man does not inherit the hull scale.
##
## Lobster spots: res://assets/characters/sea_scorpions_fisherman/lobsters40_on_v4.json.
## NOTES.md and the JSON note: already glTF, Y-up, +Z = his front, column-major matrices,
## feet at the origin, lobster scale baked to 1. Blender Z-up was converted at export
## (the 1.80 m height is in Y; Z only spans the body depth). Godot 4 uses that same Y-up
## basis, so the matrices are applied directly. A second Z-up swap would tip them over.

const FISHERMAN := "res://assets/characters/sea_scorpions_fisherman/fisherman_v4_game.glb"
const LOBSTER := "res://assets/characters/sea_scorpions_fisherman/lobster_game.glb"
const SPOTS := "res://assets/characters/sea_scorpions_fisherman/lobsters40_on_v4.json"
## Midships on the open deck, a little to the pier side of the centreline (local +Z of the
## hull points east-of-north after the ship's 60° yaw, toward MiddlePier). Clear of the
## mast (local x ~ 1.5) and the raised stern cabin (local x < -1.2).
const DECK_XZ := Vector2(-0.15, 0.22)
const SOLE_LIFT := 0.012          # metres: boot soles sit on the planks, not in them
const VIS_RANGE := 70.0           # matches GHPropDressing pier props
## MiddlePier centreline (GHLayoutV4.PIERS). He faces the pier, where the Watcher looks from.
const PIER_X := -12.0
const PIER_Z := Vector2(-26.0, -0.6)

var world: Node3D
var fisherman: Node3D
var swarm: Node3D
var deck_local := Vector3.ZERO
var feet := Vector3.ZERO
var yaw_deg := 0.0
var ship_scale := 1.0

static func attach(w: Node3D) -> GHSeaScorpionsFisherman:
	var m: Node3D = w.main
	var marker := _existing_marker(m)
	if marker is GHSeaScorpionsFisherman:
		return marker
	if m.has_node("SeaScorpionsFisherman"):
		return m.get_node("SeaScorpionsFisherman")
	var n := GHSeaScorpionsFisherman.new()
	n.name = "SeaScorpionsFisherman"
	n.world = w
	if marker:
		# A dedicated marker already reserved for him: keep it, hang the visual on it,
		# and cancel whatever scale that parent happens to carry.
		marker.add_child(n)
		n.global_transform = Transform3D(Basis.IDENTITY, marker.global_position)
	else:
		m.add_child(n)
	n._build()
	return n


## Only a marker that names him. Pier2/Pier4 "Fishermen" are generic deck slots, not this man,
## and the polyfork boardwalk walkers are other people. Pier shells keep the barrel ship at
## the small_ship anchor and put their boat slots on the far side of MiddlePier.
static func _existing_marker(main: Node3D) -> Node3D:
	if main == null: return null
	for node in main.find_children("*", "Node3D", true, false):
		if node is GHSeaScorpionsFisherman: return node
		var nm := String(node.name).to_lower().replace(" ", "").replace("-", "_")
		if nm.contains("sea_scorp") or nm.contains("seascorp"):
			return node
	return null


func _build() -> void:
	var placed := _ship_deck_world()
	deck_local = placed.local
	feet = placed.world + Vector3(0, SOLE_LIFT, 0)
	ship_scale = placed.scale
	var pier := Vector3(PIER_X, feet.y, clampf(feet.z, PIER_Z.x, PIER_Z.y))
	var to := pier - feet
	to.y = 0.0
	# Imported glTF keeps +Z as his front (same convention as the Watcher mesh).
	yaw_deg = rad_to_deg(atan2(to.x, to.z)) if to.length_squared() > 0.001 else 90.0
	global_position = feet
	rotation = Vector3(0, deg_to_rad(yaw_deg), 0)
	scale = Vector3.ONE
	_add_fisherman()
	_add_lobsters()
	print("[sea_scorpions] feet %s yaw %.1f° deck_local %s ship_scale %.3f facing %s" % [
		feet, yaw_deg, deck_local, ship_scale, global_transform.basis.z])


func _add_fisherman() -> void:
	var ps := load(FISHERMAN) as PackedScene
	if ps == null:
		push_error("GHSeaScorpionsFisherman: missing %s" % FISHERMAN)
		return
	fisherman = ps.instantiate()
	fisherman.name = "Fisherman"
	add_child(fisherman)
	_flat_shadows(fisherman)


func _add_lobsters() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SPOTS))
	if data == null or not data is Dictionary or not (data as Dictionary).has("lobsters"):
		push_error("GHSeaScorpionsFisherman: bad spots %s" % SPOTS)
		return
	var ps := load(LOBSTER) as PackedScene
	if ps == null:
		push_error("GHSeaScorpionsFisherman: missing %s" % LOBSTER)
		return
	swarm = Node3D.new()
	swarm.name = "SeaScorpions"
	add_child(swarm)
	var spots: Array = (data as Dictionary).lobsters
	for i in spots.size():
		var spot: Dictionary = spots[i]
		var inst := ps.instantiate() as Node3D
		# JSON slots are SS_Lobster_01..40. Puzzle code addresses SS_Lobster_00..39.
		inst.name = "SS_Lobster_%02d" % i
		inst.set_meta("source_name", String(spot.get("name", "")))
		inst.set_meta("region", String(spot.get("region", "")))
		swarm.add_child(inst)
		inst.transform = _gltf_matrix(spot.get("matrix", []))
		_flat_shadows(inst)


## Same placement as GHPropDressing._build for small_ship: yaw, scale-to-height, bottom-centre
## on the anchor. Returns the deck point in that mesh space and in the world. The fisherman
## uses only the world point; the scale stays on the hull.
func _ship_deck_world() -> Dictionary:
	var e: Array = GHPropDressing.PROPS["small_ship"]
	var ps := load(GHPropDressing.DIR + String(e[0])) as PackedScene
	var scn := ps.instantiate()
	var parts: Array = []
	var ab := AABB()
	var got := false
	for mi in scn.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		if mesh == null: continue
		var rel := _rel(scn, mi)
		var a: AABB = rel * mesh.get_aabb()
		ab = a if not got else ab.merge(a)
		got = true
		if "sail" in String(mi.name).to_lower(): continue
		parts.append({"mesh": mesh, "rel": rel})
	scn.free()
	var at: Array = e[1][0]
	var opts: Dictionary = e[4]
	var s: float = float(e[2]) / maxf(ab.size.y, 0.001)
	var b := Basis.from_euler(Vector3(0, deg_to_rad(at[2]), 0)).scaled(Vector3.ONE * s)
	var anchor := Vector3(float(at[0]), float(opts.get("y", GHPropDressing.WATER - 0.15)), float(at[1]))
	var xf := Transform3D(b, anchor - b * Vector3(ab.get_center().x, ab.position.y, ab.get_center().z))
	var local := _deck_point(parts)
	return {"local": local, "world": xf * local, "scale": s, "xf": xf}


## Highest upward hull face under DECK_XZ, ignoring mast and cabin tops (local y > 1.12).
## Falls outward across the deck if that exact spot is a gap between planks.
static func _deck_point(parts: Array) -> Vector3:
	var rings: Array[Vector2] = [DECK_XZ]
	for rad in [0.2, 0.4, 0.7, 1.1]:
		for k in 8:
			var ang := k * TAU / 8.0
			rings.append(DECK_XZ + Vector2(cos(ang), sin(ang)) * rad)
	for xz in rings:
		var hit: Variant = _deck_hit(parts, xz.x, xz.y)
		if hit is Vector3:
			return hit
	push_warning("GHSeaScorpionsFisherman: deck ray missed; using the authored plank height")
	return Vector3(DECK_XZ.x, 0.85, DECK_XZ.y)


static func _deck_hit(parts: Array, x: float, z: float) -> Variant:
	var from := Vector3(x, 3.5, z)
	var dir := Vector3.DOWN
	var best_y := -1e9
	var best: Variant = null
	for p in parts:
		var mesh: Mesh = p.mesh
		var rel: Transform3D = p.rel
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			if idx.is_empty() or verts.is_empty(): continue
			var i := 0
			while i + 2 < idx.size():
				var hit: Variant = _ray_up(from, dir, rel * verts[idx[i]], rel * verts[idx[i + 1]], rel * verts[idx[i + 2]])
				i += 3
				if hit == null: continue
				var y: float = (hit as Vector3).y
				if y > 1.12 or y < 0.72: continue
				if y > best_y:
					best_y = y
					best = hit
	return best


## Horizontal faces only (deck, not walls). Godot's glTF import reverses hull winding, so the
## deck's geometric normal points down; either sign is a floor if the face is level.
static func _ray_up(from: Vector3, dir: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Variant:
	var ab := b - a
	var ac := c - a
	var n := ab.cross(ac)
	var nl := n.length()
	if nl < 1e-8: return null
	if absf(n.y / nl) < 0.55: return null
	var denom := n.dot(dir)
	if absf(denom) < 1e-8: return null
	var t := n.dot(a - from) / denom
	if t < 0.0: return null
	var p := from + dir * t
	var bp := p - a
	var d00 := ab.dot(ab)
	var d01 := ab.dot(ac)
	var d11 := ac.dot(ac)
	var d20 := bp.dot(ab)
	var d21 := bp.dot(ac)
	var den := d00 * d11 - d01 * d01
	if absf(den) < 1e-12: return null
	var v := (d11 * d20 - d01 * d21) / den
	var w := (d00 * d21 - d01 * d20) / den
	var u := 1.0 - v - w
	if u < -0.002 or v < -0.002 or w < -0.002: return null
	return p


static func _rel(root: Node, n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var c: Node = n
	while c and c != root:
		t = (c as Node3D).transform * t
		c = c.get_parent()
	return t


## glTF column-major node matrix. Translation is column 3; basis columns are the axes.
static func _gltf_matrix(m: Array) -> Transform3D:
	if m.size() < 16: return Transform3D.IDENTITY
	return Transform3D(
		Basis(
			Vector3(float(m[0]), float(m[1]), float(m[2])),
			Vector3(float(m[4]), float(m[5]), float(m[6])),
			Vector3(float(m[8]), float(m[9]), float(m[10]))
		),
		Vector3(float(m[12]), float(m[13]), float(m[14]))
	)


static func _flat_shadows(n: Node) -> void:
	var geos: Array = []
	if n is GeometryInstance3D: geos.append(n)
	geos.append_array(n.find_children("*", "GeometryInstance3D", true, false))
	for g in geos:
		var gi := g as GeometryInstance3D
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.visibility_range_end = VIS_RANGE
