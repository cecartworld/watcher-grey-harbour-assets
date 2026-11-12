class_name GHWildlifeDressing
extends Node3D
## CEC 2026-11-10: "We can merge Arthur's wildlife batch into Godot".
## Polyfork wildlife batch 1 as a background / ambient / prop layer only.
## New node "WildlifeDressing_v1". Does not move landscape meshes or colliders, does not re-dress the
## locked Eighth Channel stage, and does not add hotspots, dialogue, or walk blockers.
## Interactive NPCs stay Archives. Same idea as GHPolyforkExtras static props: one MultiMesh per mesh,
## no shadows, keep-outs, stage rectangle is a hard skip. Own script so prop_dressing / cloth / shops stay put.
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
		# Was (16.5, -18), which sat in Pier 4's east water and read as a stray pink float.
		{"x": 4.0, "z": -42.0, "yaw": -25.0, "tag": "fog_off_beach", "band": "water"},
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

var world: Node3D
var placed: Array = []
var skipped: Array = []
var mm_count := 0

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
	print("WILDLIFE placed=", placed.size(), " mm=", mm_count)
	print("WILDLIFE skipped=", skipped)

func _blocked(x: float, z: float) -> String:
	if x > STAGE_MIN.x and x < STAGE_MAX.x and z > STAGE_MIN.y and z < STAGE_MAX.y:
		return "stage lock"
	return GHPropDressing.in_keep_out(x, z)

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
	var xfs: Array = []
	for spot in spec.spots:
		var x := float(spot.x)
		var z := float(spot.z)
		var band := String(spot.band)
		var tag := String(spot.tag)
		var why := _blocked(x, z)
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
		xfs.append(xf)
		placed.append({"name": id, "tag": tag, "area": spec.area, "pos": Vector3(x, y, z), "kind": "prop", "band": band})
	if xfs.is_empty():
		return
	var holder := Node3D.new()
	holder.name = "Prop_" + id
	add_child(holder)
	for p in parts:
		GHPropDressing._vc_albedo(p[0])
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
