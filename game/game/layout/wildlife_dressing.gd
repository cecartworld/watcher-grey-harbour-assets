class_name GHWildlifeDressing
extends Node3D
## CEC 2026-11-10: "We can merge Arthur's wildlife batch into Godot".
## Polyfork wildlife batch 1 as a background / ambient / prop layer only.
## New node "WildlifeDressing_v1". Does not move landscape meshes or colliders, does not re-dress the
## locked Eighth Channel stage, and does not add hotspots, dialogue, or walk blockers.
## Interactive NPCs stay Archives. Mobile creatures are individual nodes on a short ping-pong
## (GHWildlifePathFollow: transform plus a bob, no skeleton, no speech). Sessile props stay MultiMesh.
## No shadows. Keep-outs and the stage rectangle are a hard skip. Own script so prop_dressing stays put.
const DIR := "res://assets/props/polyfork_wildlife/"
const STAGE_MIN := Vector2(39.0, 26.5)
const STAGE_MAX := Vector2(51.0, 37.0)
const WATER_Y := -1.85
## id, file, longest-axis metres, area, spots. band: ground | cliff | water.
## water uses WATER_Y and skips the overlap test (open harbour, no walk body).
const CREATURES := [
	{"id": "shore_crab", "file": "shore-crab-base.glb", "size": 0.32, "area": "bureau_beach", "spots": [
		{"x": 29.8, "z": 25.0, "yaw": 30.0, "tag": "crawl_w", "band": "ground"},
		{"x": 33.8, "z": 24.2, "yaw": 150.0, "tag": "crawl_n", "band": "ground"},
	]},
	{"id": "reef_crab", "file": "reef-crab-base.glb", "size": 0.26, "area": "beach_market", "spots": [
		{"x": 13.4, "z": 4.2, "yaw": 15.0, "tag": "market_south", "band": "ground"},
	]},
	{"id": "hermit_crab", "file": "hermit-crab-base.glb", "size": 0.22, "area": "rock_pool", "spots": [
		{"x": 24.4, "z": 17.4, "yaw": 40.0, "tag": "pool_mid", "band": "ground"},
		{"x": 21.4, "z": 13.3, "yaw": 100.0, "tag": "pool_lower", "band": "ground"},
	]},
	# CDN etag matches hermit-crab-base (same GLB). Still a separate pool prop; no recolour pass.
	{"id": "blue_leg_hermit", "file": "blue-leg-hermit-crab-ce7b41.glb", "size": 0.20, "area": "rock_pool", "spots": [
		{"x": 27.4, "z": 21.2, "yaw": -20.0, "tag": "pool_upper", "band": "ground"},
	]},
	{"id": "crow", "file": "crow-base.glb", "size": 0.42, "area": "lookout", "spots": [
		{"x": 1.4, "z": 50.6, "yaw": 170.0, "tag": "corvid", "band": "cliff"},
	]},
	{"id": "pigeon", "file": "pigeon-base.glb", "size": 0.34, "area": "stork_queue", "spots": [
		{"x": 36.8, "z": 29.6, "yaw": 8.0, "tag": "queue_w", "band": "ground"},
		{"x": 37.65, "z": 29.3, "yaw": -12.0, "tag": "queue_e", "band": "ground"},
	]},
	{"id": "earthworm", "file": "earthworm-base.glb", "size": 0.42, "area": "worm_diggers", "spots": [
		{"x": 30.6, "z": 23.0, "yaw": 70.0, "tag": "sand_w", "band": "ground"},
		{"x": 34.4, "z": 25.0, "yaw": 20.0, "tag": "sand_s", "band": "ground"},
	]},
	{"id": "frog", "file": "frog-base.glb", "size": 0.16, "area": "frog_rain", "spots": [
		{"x": 31.2, "z": 24.4, "yaw": 35.0, "tag": "rain_a", "band": "ground"},
		{"x": 32.4, "z": 23.2, "yaw": 120.0, "tag": "rain_b", "band": "ground"},
		{"x": 30.4, "z": 22.8, "yaw": -40.0, "tag": "rain_c", "band": "ground"},
	]},
	# Harbour fog echo of the Jelly Joys. No label, no rig, nothing that explains the sea lab.
	{"id": "moon_jellyfish", "file": "moon-jellyfish-0fa43c.glb", "size": 0.55, "area": "jelly_fog", "spots": [
		{"x": 4.2, "z": -15.5, "yaw": 20.0, "tag": "fog_east", "band": "water"},
		{"x": -5.5, "z": -14.0, "yaw": 70.0, "tag": "fog_west", "band": "water"},
		{"x": 16.5, "z": -18.0, "yaw": -25.0, "tag": "fog_off_beach", "band": "water"},
	]},
	{"id": "octopus", "file": "octopus-base.glb", "size": 0.48, "area": "librarian_scale", "spots": [
		{"x": 15.4, "z": 9.6, "yaw": 200.0, "tag": "scale_ref", "band": "ground"},
	]},
	{"id": "feather", "file": "fallen-bird-feather-ffbc11.glb", "size": 0.26, "area": "lookout_pier", "spots": [
		{"x": 2.8, "z": 51.15, "yaw": 50.0, "tag": "lookout", "band": "cliff"},
		{"x": 4.2, "z": -0.6, "yaw": 80.0, "tag": "pier", "band": "ground"},
	]},
	{"id": "duck", "file": "duck-base.glb", "size": 0.46, "area": "waterline", "spots": [
		{"x": 25.2, "z": 16.6, "yaw": 140.0, "tag": "waterline", "band": "ground"},
	]},
	{"id": "giant_clam", "file": "giant-clam-base.glb", "size": 0.40, "area": "rock_pool", "spots": [
		{"x": 22.8, "z": 15.6, "yaw": 10.0, "tag": "pool_clam", "band": "ground"},
	]},
	{"id": "sea_anemone", "file": "sea-anemone-base.glb", "size": 0.28, "area": "rock_pool", "spots": [
		{"x": 19.2, "z": 11.6, "yaw": 0.0, "tag": "pool_anemone", "band": "ground"},
	]},
	{"id": "sea_urchin", "file": "sea-urchin-base.glb", "size": 0.18, "area": "rock_pool", "spots": [
		{"x": 18.2, "z": 9.6, "yaw": 0.0, "tag": "pool_urchin", "band": "ground"},
		{"x": 26.6, "z": 19.6, "yaw": 30.0, "tag": "pool_urchin_upper", "band": "ground"},
	]},
]
## Clam, anemone, urchin, and fallen feathers stay where they were staged.
const STILL := ["feather", "giant_clam", "sea_anemone", "sea_urchin"]
## Offsets are metres from the staged spot, which is always the first path point.
## Loops are short and biased away from keep-outs, the stage, Vane, and the buoys.
const MOTION := {
	"shore_crab": {"motion": "scuttle", "speed": 0.34, "amp": 0.028, "loop": [[0.42, 0.16], [-0.30, 0.20], [-0.16, -0.34]]},
	"reef_crab": {"motion": "scuttle", "speed": 0.28, "amp": 0.024, "loop": [[-0.28, 0.14], [-0.10, 0.34]]},
	"hermit_crab": {"motion": "scuttle", "speed": 0.24, "amp": 0.022, "loop": [[0.34, 0.12], [-0.26, 0.16], [0.04, -0.30]]},
	"blue_leg_hermit": {"motion": "scuttle", "speed": 0.22, "amp": 0.020, "loop": [[0.30, 0.18], [0.06, 0.38], [-0.14, 0.16]]},
	"frog": {"motion": "hop", "speed": 0.28, "amp": 0.13, "loop": [[0.36, 0.18], [-0.24, 0.26], [-0.06, -0.28]]},
	"earthworm": {"motion": "wriggle", "speed": 0.12, "amp": 0.045, "loop": [[0.24, 0.05], [0.48, -0.03], [0.70, 0.06]]},
	"moon_jellyfish": {"motion": "drift", "speed": 0.12, "amp": 0.16, "loop": [[0.95, 0.40], [-0.75, 0.90], [-0.20, 1.25]]},
	"duck": {"motion": "waddle", "speed": 0.18, "amp": 0.035, "loop": [[0.50, 0.30], [0.95, 0.55], [0.42, 0.18]]},
	"octopus": {"motion": "drift", "speed": 0.08, "amp": 0.05, "loop": [[0.40, 0.24], [0.10, 0.50], [-0.20, 0.20]]},
	"pigeon": {"motion": "hop", "speed": 0.18, "amp": 0.055, "loop": [[-0.28, -0.12], [-0.08, -0.32]]},
	"crow": {"motion": "glide", "speed": 0.32, "amp": 0.26, "loop": [[0.72, -0.30], [0.42, -0.88], [-0.10, -0.45]]},
}
const VANE_CLEAR := 2.5
const PAGES_CLEAR := 2.5
const TOBIAS_CLEAR := 2.0
const INGRID_CLEAR := 1.6
const BUOY_CLEAR := 4.0
const PAGES_XZ := Vector2(3.0, 6.0)

var world: Node3D
var placed: Array = []
var skipped: Array = []
var mm_count := 0
var movers: Array[GHWildlifePathFollow] = []

static func attach(w: Node3D) -> GHWildlifeDressing:
	var m: Node3D = w.main
	if m.has_node("WildlifeDressing_v1"):
		return m.get_node("WildlifeDressing_v1")
	var n := GHWildlifeDressing.new()
	n.name = "WildlifeDressing_v1"
	n.world = w
	m.add_child(n)
	n._build()
	return n

func _build() -> void:
	for spec in CREATURES:
		_place(spec)
	print("WILDLIFE placed=", placed.size(), " movers=", movers.size(), " mm=", mm_count)
	print("WILDLIFE skipped=", skipped)

func scrub(seconds: float, dt := 1.0 / 30.0) -> void:
	var n := int(round(seconds / dt))
	for _i in n:
		for w in movers:
			w.advance(dt)

## Stage, prop keep-outs, and the placed townsfolk. Id adds buoy / nook / librarian / forest rules.
static func xz_why(id: String, x: float, z: float) -> String:
	if x > STAGE_MIN.x and x < STAGE_MAX.x and z > STAGE_MIN.y and z < STAGE_MAX.y:
		return "stage lock"
	var ko := GHPropDressing.in_keep_out(x, z)
	if ko != "":
		return ko
	var p := Vector2(x, z)
	if p.distance_to(Vector2(GHLookout.NEAR_SCOPE.x, GHLookout.NEAR_SCOPE.z)) <= VANE_CLEAR:
		return "vane"
	if p.distance_to(Vector2(GHLookout.KEEPER_POS.x, GHLookout.KEEPER_POS.z)) <= VANE_CLEAR:
		return "vane"
	if p.distance_to(PAGES_XZ) <= PAGES_CLEAR:
		return "pages"
	if p.distance_to(Vector2(GHOldTobiasBench.BENCH_HINT.x, GHOldTobiasBench.BENCH_HINT.z)) <= TOBIAS_CLEAR:
		return "tobias"
	if _near_ingrid(p):
		return "ingrid"
	if id == "moon_jellyfish":
		for b in _buoys():
			if p.distance_to(b) < BUOY_CLEAR:
				return "buoy"
	if id == "pigeon":
		var bench := Vector2(GHLayoutV3.BENCH.x, GHLayoutV3.BENCH.z)
		if x >= STAGE_MIN.x or z >= GHLayoutV3.BENCH.z or p.distance_to(bench) >= 3.2:
			return "pigeon nook"
	if id == "octopus":
		var lib := Vector2(GHLayoutV4.LIBRARY.x, GHLayoutV4.LIBRARY.z)
		if p.distance_to(lib) <= 2.2:
			return "librarian"
	if id == "crow" and z >= 53.5:
		return "lookout forest"
	return ""

static func _near_ingrid(p: Vector2) -> bool:
	var w: Array = GHIngridPlaza.WAYPOINTS
	if w.size() < 2:
		return false
	for i in w.size():
		var a: Vector3 = w[i]
		var b: Vector3 = w[(i + 1) % w.size()]
		if _seg_dist(p, Vector2(a.x, a.z), Vector2(b.x, b.z)) <= INGRID_CLEAR:
			return true
	return false

static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var den := ab.length_squared()
	if den < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / den, 0.0, 1.0)
	return p.distance_to(a + ab * t)

static func _buoys() -> Array:
	var out: Array = []
	for at in GHPropDressing.PROPS["ocean_buoy"][1]:
		out.append(Vector2(float(at[0]), float(at[1])))
	out.append(Vector2(GHLayoutV4.BUOY4.x, GHLayoutV4.BUOY4.z))
	return out

func _blocked(id: String, x: float, z: float) -> String:
	return xz_why(id, x, z)

func _floor(x: float, z: float) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 40.0, z), Vector3(x, -8.0, z))
	var h := world.get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty():
		return {}
	return {"y": h.position.y, "hit": String(h.collider.name)}

func _y_ok(y: float, band: String, hit: String) -> bool:
	if band == "water":
		return y > -2.2 and y < -1.2
	if is_nan(y):
		return false
	var low := hit.to_lower()
	if low.contains("water") or low.contains("sea"):
		return false
	if band == "cliff":
		return y > 10.0 and y < 16.5
	# Above ~1.5 is awnings and shed roofs (the market awning reads at 2.75). Deck and sand stay under that.
	return y > -1.95 and y < 1.55

func _overlaps(center: Vector3, size: Vector3) -> String:
	var sh := BoxShape3D.new()
	sh.size = size.max(Vector3(0.2, 0.2, 0.2))
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sh
	q.transform = Transform3D(Basis(), center)
	for h in world.get_world_3d().direct_space_state.intersect_shape(q, 8):
		if not (h.collider is Node3D):
			continue
		var n := String(h.collider.name)
		if n in ["GH_COL_Land", "GH_COL_Plaza", "GH_COL_QuayStreet", "GH_COL_V5_PierMain_Deck"]:
			continue
		if n.contains("Walk") or n.contains("Ramp") or n.contains("Deck") or n.contains("Boardwalk") or n.contains("Shore"):
			continue
		var bb := GHCliffWindows.body_aabb(h.collider)
		if bb.size.x > 15.0 or bb.size.z > 15.0 or bb.end.y < center.y - size.y * 0.5 + 0.2:
			continue
		return n
	return ""

func _place(spec: Dictionary) -> void:
	var id := String(spec.id)
	var ps := load(DIR + String(spec.file)) as PackedScene
	if ps == null:
		skipped.append({"name": id, "pos": Vector3.ZERO, "why": "missing " + String(spec.file)})
		return
	var scn := ps.instantiate()
	var parts: Array = []
	var ab := AABB()
	var got := false
	for mi in scn.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var rel := GHPropDressing._rel(scn, mi)
		var a: AABB = rel * (mi as MeshInstance3D).mesh.get_aabb()
		ab = a if not got else ab.merge(a)
		got = true
		parts.append([mi.mesh, rel])
	scn.free()
	if not got:
		skipped.append({"name": id, "pos": Vector3.ZERO, "why": "no mesh"})
		return
	var span := maxf(ab.size.x, maxf(ab.size.y, ab.size.z))
	var s: float = float(spec.size) / maxf(span, 0.001)
	for p in parts:
		GHPropDressing._vc_albedo(p[0])
	var mobile: bool = MOTION.has(id)
	var xfs: Array = []
	for spot in spec.spots:
		var x := float(spot.x)
		var z := float(spot.z)
		var band := String(spot.band)
		var tag := String(spot.tag)
		var why := _blocked(id, x, z)
		var y := WATER_Y
		var hit := ""
		if band != "water":
			var fl := _floor(x, z)
			if fl.is_empty():
				y = NAN
				if why == "":
					why = "no floor"
			else:
				y = float(fl.y)
				hit = String(fl.hit)
		if why == "" and not _y_ok(y, band, hit):
			why = "floor %s band %s hit %s" % [y, band, hit]
		var b := Basis.from_euler(Vector3(0.0, deg_to_rad(float(spot.yaw)), 0.0)).scaled(Vector3.ONE * s)
		var origin := Vector3(x, y, z) - b * Vector3(ab.get_center().x, ab.position.y, ab.get_center().z)
		var xf := Transform3D(b, origin)
		if why == "" and band != "water":
			var center := Vector3(x, y + ab.size.y * s * 0.5, z)
			var ov := _overlaps(center, ab.size * s * 0.72)
			if ov != "":
				why = "overlaps " + ov
		if why != "":
			skipped.append({"name": id, "tag": tag, "pos": Vector3(x, y, z), "why": why})
			continue
		if mobile:
			var pts := _loop_points(id, x, z, y, band)
			if pts.size() < 2:
				skipped.append({"name": id, "tag": tag, "pos": Vector3(x, y, z), "why": "path"})
				continue
			_add_mover(spec, spot, parts, ab, s, pts)
			placed.append({"name": id, "tag": tag, "area": spec.area, "pos": Vector3(x, y, z), "kind": "mover", "band": band, "motion": String(MOTION[id].motion)})
		else:
			xfs.append(xf)
			placed.append({"name": id, "tag": tag, "area": spec.area, "pos": Vector3(x, y, z), "kind": "prop", "band": band})
	if xfs.is_empty():
		return
	var holder := Node3D.new()
	holder.name = "Prop_" + id
	add_child(holder)
	for p in parts:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = p[0]
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i] * p[1])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 70.0
		holder.add_child(mmi)
		mm_count += 1

func _loop_points(id: String, hx: float, hz: float, hy: float, band: String) -> PackedVector3Array:
	var pts := PackedVector3Array()
	pts.append(Vector3(hx, hy, hz))
	var prev := Vector3(hx, hy, hz)
	var offsets: Array = MOTION[id].loop
	for off in offsets:
		var fitted: Dictionary = _fit_point(id, prev, hx, hz, float(off[0]), float(off[1]), band)
		if fitted.is_empty():
			continue
		var p: Vector3 = fitted.p
		pts.append(p)
		prev = p
	if pts.size() < 2:
		for nudge in [[0.16, 0.0], [-0.16, 0.0], [0.0, 0.16], [0.0, -0.16]]:
			var tiny: Dictionary = _fit_point(id, pts[0], hx, hz, float(nudge[0]), float(nudge[1]), band)
			if tiny.is_empty():
				continue
			pts.append(tiny.p)
			break
	return pts

func _fit_point(id: String, prev: Vector3, hx: float, hz: float, ox: float, oz: float, band: String) -> Dictionary:
	if is_zero_approx(ox) and is_zero_approx(oz):
		return {}
	for sc in [1.0, 0.72, 0.48, 0.3]:
		var scale := float(sc)
		var x := hx + ox * scale
		var z := hz + oz * scale
		if Vector2(x, z).distance_to(Vector2(hx, hz)) < 0.05:
			continue
		if _path_blocked(id, x, z, band) != "":
			continue
		if not _segment_ok(id, Vector2(prev.x, prev.z), Vector2(x, z), band):
			continue
		var y := hy_of(band, x, z, prev.y)
		return {"p": Vector3(x, y, z)}
	return {}

func hy_of(band: String, x: float, z: float, fallback: float) -> float:
	if band == "water":
		return WATER_Y
	var fl := _floor(x, z)
	if fl.is_empty():
		return fallback
	return float(fl.y)

func _path_blocked(id: String, x: float, z: float, band: String) -> String:
	var why := xz_why(id, x, z)
	if why != "":
		return why
	if band == "water":
		return ""
	var fl := _floor(x, z)
	if fl.is_empty():
		return "no floor"
	if not _y_ok(float(fl.y), band, String(fl.hit)):
		return "floor"
	var y := float(fl.y)
	var ov := _overlaps(Vector3(x, y + 0.12, z), Vector3(0.22, 0.2, 0.22))
	if ov != "":
		return "overlaps " + ov
	return ""

func _segment_ok(id: String, a: Vector2, b: Vector2, band: String) -> bool:
	for t in [0.25, 0.5, 0.75]:
		var p := a.lerp(b, float(t))
		if _path_blocked(id, p.x, p.y, band) != "":
			return false
	return true

func _add_mover(spec: Dictionary, spot: Dictionary, parts: Array, ab: AABB, s: float, pts: PackedVector3Array) -> void:
	var id := String(spec.id)
	var tag := String(spot.tag)
	var mot: Dictionary = MOTION[id]
	var follower := GHWildlifePathFollow.new()
	# Stable name for the lookout crow so another branch can find the mover. No feeding here.
	follower.name = "LookoutCrow" if id == "crow" else ("Move_%s_%s" % [id, tag])
	add_child(follower)
	if id == "crow":
		follower.add_to_group("lookout_crow")
	var bob := Node3D.new()
	bob.name = "Bob"
	follower.add_child(bob)
	var model := Node3D.new()
	model.name = "Model"
	model.scale = Vector3.ONE * s
	model.position = Vector3(-ab.get_center().x, -ab.position.y, -ab.get_center().z) * s
	bob.add_child(model)
	for p in parts:
		var mi := MeshInstance3D.new()
		mi.mesh = p[0]
		mi.transform = p[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 70.0
		model.add_child(mi)
	follower.bob = bob
	follower.setup(pts, String(mot.motion), float(mot.speed), float(mot.amp), deg_to_rad(float(spot.yaw)))
	follower.rotation.y = deg_to_rad(float(spot.yaw))
	follower.set_meta("creature", id)
	follower.set_meta("tag", tag)
	follower.set_meta("area", spec.area)
	movers.append(follower)
