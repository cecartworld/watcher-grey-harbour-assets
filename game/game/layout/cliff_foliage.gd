class_name GHCliffFoliage
extends Node3D
## CEC 22 Oct: bushes + a few small trees along the WHOLE cliff wall foot (GH_COL_Land, x ~-70 .. 50 in the build),
## phone-light: one MultiMesh per shape (shared mesh + material, per-instance colour), no shadows, NO colliders.
## Stays clear of stairs, doorways/buildings/props (collider clearance), hotspots + their walk-to spots, and walks.
## The Selkie-cave stretch (GHCaveFoliage, x -20 .. -4) is left to GHCaveFoliage, so the cave gating is untouched:
## nothing new within CAVE_CLEAR of the cave mouth.
const SPAN := Vector2(-70.0, 50.0)          # probed wall extent with its foot on dry ground (y ~0)
const SKIP := Vector2(-20.5, -3.8)          # GHCaveFoliage owns this stretch
const CAVE_CLEAR := 7.0
const HOTSPOT_CLEAR := 1.6
const PROP_CLEAR := 0.55
const BAND := 2.6                            # foliage hugs the wall: never further than this from the face
const COLS := [Color("#2c3226"), Color("#33362a"), Color("#282e29"), Color("#38382c"), Color("#2f342b")]   # retoned 22 Oct: no pale blobs

var world: Node3D
var bush_mm: MultiMeshInstance3D
var tree_mm: MultiMeshInstance3D
var trunk_mm: MultiMeshInstance3D
var spots: Array = []        # [{pos: Vector3, face: Vector3, kind: "bush"/"tree"}]
var _land: RID

static func attach(w: Node3D) -> GHCliffFoliage:
	var m: Node3D = w.main
	if m.has_node("CliffFoliage"): return m.get_node("CliffFoliage")
	var f := GHCliffFoliage.new(); f.name = "CliffFoliage"; f.world = w
	m.add_child(f)
	f._build()
	return f

func _sp() -> PhysicsDirectSpaceState3D: return world.get_world_3d().direct_space_state

## Wall face hit at this x (first GH_COL_Land along +z, skipping buildings in front). {} if none.
func face_at(x: float) -> Dictionary:
	var sp := _sp()
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 1.5, 10), Vector3(x, 1.5, 120))
	var ex := []
	for k in 14:
		q.exclude = ex
		var h := sp.intersect_ray(q)
		if h.is_empty(): return {}
		if String(h.collider.name) == "GH_COL_Land": return h
		ex.append(h.rid)
	return {}

func _hotspot_points() -> Array:
	var pts := []
	for hs in world.main.find_children("*", "Area3D", true, false):
		pts.append((hs as Node3D).global_position)
		var wt = hs.get("walk_to")
		if wt is Vector3 and wt != Vector3.INF: pts.append(wt)
	return pts

## true when the spot is on open dry ground at the wall foot, clear of every non-land collider.
func spot_ok(p: Vector3, r: float, hp: Array) -> bool:
	var sp := _sp()
	if p.x > SKIP.x and p.x < SKIP.y: return false
	if Vector2(p.x - GHCaveFoliage.CAVE_POS.x, p.z - GHCaveFoliage.CAVE_POS.z).length() < CAVE_CLEAR: return false
	for h in hp:
		if Vector2(p.x - h.x, p.z - h.z).length() < HOTSPOT_CLEAR + r: return false
	var g := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 6, 0), p + Vector3(0, -3, 0)))
	if g.is_empty() or String(g.collider.name) != "GH_COL_Land" or absf(g.position.y) > 0.35: return false
	var sh := SphereShape3D.new(); sh.radius = r + PROP_CLEAR
	var qs := PhysicsShapeQueryParameters3D.new(); qs.shape = sh
	qs.transform = Transform3D(Basis(), Vector3(p.x, g.position.y + r + PROP_CLEAR + 0.25, p.z))
	qs.collide_with_areas = false
	for c in sp.intersect_shape(qs, 16):
		if String(c.collider.name) != "GH_COL_Land": return false
	return true

func _build() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 2211
	var noise := FastNoiseLite.new(); noise.seed = 77; noise.frequency = 0.09
	var hp := _hotspot_points()
	var bushes := []; var trees := []
	var x := SPAN.x
	while x <= SPAN.y:
		var h := face_at(x)
		if not h.is_empty():
			var n: Vector3 = h.normal; n.y = 0
			n = n.normalized() if n.length() > 0.1 else Vector3(0, 0, -1)
			var dens := noise.get_noise_1d(x) * 0.5 + 0.5          # 0..1: clumps and thin stretches
			var rows := 1 + int(dens > 0.45) + int(dens > 0.72)
			for row in rows:
				var off := 0.55 + row * 0.8 + rng.randf() * 0.25
				var r := rng.randf_range(0.45, 0.85) * (0.8 + 0.4 * dens)
				var p: Vector3 = h.position + n * off + Vector3(rng.randf_range(-0.25, 0.25), 0, 0); p.y = 0.0
				if off > BAND or not spot_ok(p, r, hp): continue
				bushes.append([p, r, rng.randf_range(0.55, 1.0) * (0.85 + 0.3 * dens), rng.randi() % COLS.size()])
				spots.append({"pos": p, "face": h.position, "kind": "bush"})
			if dens > 0.6 and rng.randf() < 0.22:
				var tp: Vector3 = h.position + n * 1.3; tp.y = 0.0
				if spot_ok(tp, 0.8, hp):
					trees.append([tp, rng.randf_range(0.9, 1.3)])
					spots.append({"pos": tp, "face": h.position, "kind": "tree"})
		x += lerpf(1.25, 0.65, noise.get_noise_1d(x + 40.0) * 0.5 + 0.5)
	bush_mm = _mm("BushesMM", _sphere(), bushes.size())
	for i in bushes.size():
		var b: Array = bushes[i]; var r: float = b[1]; var hh: float = b[2]
		var t := Transform3D(Basis().scaled(Vector3(r, hh, r * 0.85)).rotated(Vector3.UP, i * 1.7), b[0] + Vector3(0, hh * 0.8, 0))
		bush_mm.multimesh.set_instance_transform(i, t)
		bush_mm.multimesh.set_instance_color(i, COLS[b[3]])
	var cone := CylinderMesh.new(); cone.top_radius = 0.0; cone.bottom_radius = 0.85; cone.height = 1.5; cone.radial_segments = 6; cone.rings = 1
	tree_mm = _mm("TreesMM", cone, trees.size() * 2)
	var tr := CylinderMesh.new(); tr.top_radius = 0.07; tr.bottom_radius = 0.11; tr.height = 1.6; tr.radial_segments = 5; tr.rings = 1
	trunk_mm = _mm("TrunksMM", tr, trees.size())
	for i in trees.size():
		var p: Vector3 = trees[i][0]; var s: float = trees[i][1]
		trunk_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * s), p + Vector3(0, 0.8 * s, 0)))
		trunk_mm.multimesh.set_instance_color(i, Color("#2b241e"))
		for k in 2:
			var ks := s * (1.0 - k * 0.32)
			tree_mm.multimesh.set_instance_transform(i * 2 + k, Transform3D(Basis().scaled(Vector3.ONE * ks), p + Vector3(0, (1.6 + k * 0.75) * s, 0)))
			tree_mm.multimesh.set_instance_color(i * 2 + k, COLS[(i + k) % COLS.size()])

func _sphere() -> SphereMesh:
	var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 7; sm.rings = 3
	return sm

func _mm(nm: String, mesh: Mesh, count: int) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new(); mmi.name = nm
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = mesh
	mm.instance_count = count; mmi.multimesh = mm
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = 1.0; mat.metallic_specular = 0.1
	mmi.material_override = mat; mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi

func instance_count() -> int:
	return bush_mm.multimesh.instance_count + tree_mm.multimesh.instance_count + trunk_mm.multimesh.instance_count
