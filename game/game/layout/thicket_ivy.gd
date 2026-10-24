class_name GHThicketIvy
extends Node3D
## CEC 22 Oct (CEC_dense_trees_area.jpg): a dense little wood in the back area between the cliff wall, the three
## tall rock spires (GH_COL_CliffSpire_3/4/5) and the red stilt house (GH_COL_CoalShed), plus ivy / climbers run
## high up the cliff face along the whole wall. Phone-light: one MultiMesh per shape, per-instance colour,
## no shadows, NO colliders. Murky desaturated greens only. New nodes only; no existing geometry touched.
## Clear of stairs / buildings / props (collider clearance), hotspots + walk-to spots, the stilt house's yard
## and ladder, and the Selkie cave (nothing within CAVE_CLEAR of the mouth, so the gating stays GHCaveFoliage's).
const AREA := Rect2(17.0, 34.5, 29.0, 15.0)      # x 17..46, z 34.5..49.5 (clipped to the wall face below)
const YARD := Vector3(18.5, 0.0, 35.0)            # stilt-house yard / ladder / fire patch kept open
const YARD_CLEAR := 4.2
const STEP := 1.05
const CAVE_CLEAR := 7.0
const HOTSPOT_CLEAR := 1.6
const PROP_CLEAR := 0.45
const IVY_SPAN := Vector2(-70.0, 50.0)
const IVY_TOP := 13.0
const COLS := [Color("#2c3225"), Color("#33372a"), Color("#283029"), Color("#3a3a2c"), Color("#2f3529"), Color("#25291f")]
const IVY_COLS := [Color("#273024"), Color("#2e3528"), Color("#343829"), Color("#22291f"), Color("#303427")]
const CROWN_COLS := [Color("#252b1e"), Color("#2c3023"), Color("#222721"), Color("#303125")]

var world: Node3D
var bush_mm: MultiMeshInstance3D
var crown_mm: MultiMeshInstance3D
var cone_mm: MultiMeshInstance3D
var trunk_mm: MultiMeshInstance3D
var ivy_mm: MultiMeshInstance3D
var thicket: Array = []      # [{pos, kind}]
var ivy: Array = []          # [{pos, normal, anchor}]
var build_ms := 0

static func attach(w: Node3D) -> GHThicketIvy:
	var m: Node3D = w.main
	if m.has_node("ThicketIvy"): return m.get_node("ThicketIvy")
	var f := GHThicketIvy.new(); f.name = "ThicketIvy"; f.world = w
	m.add_child(f)
	f._build()
	return f

func _sp() -> PhysicsDirectSpaceState3D: return world.get_world_3d().direct_space_state

static func is_wall(c: Object) -> bool:
	var n := String(c.name)
	return n == "GH_COL_Land" or n.begins_with("GH_COL_CliffWall") or (c is Node and (c as Node).is_in_group("gh_foliage_col"))   # troupe screen: solid planting

func _hotspot_points() -> Array:
	var pts := []
	for hs in world.main.find_children("*", "Area3D", true, false):
		pts.append((hs as Node3D).global_position)
		var wt = hs.get("walk_to")
		if wt is Vector3 and wt != Vector3.INF: pts.append(wt)
	return pts

static func near_cave(p: Vector3) -> bool:
	return Vector2(p.x - GHCaveFoliage.CAVE_POS.x, p.z - GHCaveFoliage.CAVE_POS.z).length() < CAVE_CLEAR

## z of the wall face at x (first wall hit along +z from the beach side), INF if none.
func wall_z(x: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 1.5, 30), Vector3(x, 1.5, 70))
	var ex := []
	for k in 10:
		q.exclude = ex
		var h := _sp().intersect_ray(q)
		if h.is_empty(): return INF
		if is_wall(h.collider): return h.position.z
		ex.append(h.rid)
	return INF

## Open dry ground, clear of every non-land collider, hotspots, the yard and the cave.
func ground_ok(p: Vector3, r: float, hp: Array) -> bool:
	if near_cave(p): return false
	if Vector2(p.x - YARD.x, p.z - YARD.z).length() < YARD_CLEAR + r: return false
	for h in hp:
		if Vector2(p.x - h.x, p.z - h.z).length() < HOTSPOT_CLEAR + r: return false
	var sp := _sp()
	var fol: Array[RID] = []
	for n in get_tree().get_nodes_in_group("gh_foliage_col"): fol.append((n as CollisionObject3D).get_rid())   # solid planting (troupe screen) is not a prop
	var g := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 8, 0), p + Vector3(0, -3, 0), 0xFFFFFFFF, fol))
	if g.is_empty() or String(g.collider.name) != "GH_COL_Land" or absf(g.position.y) > 0.4: return false
	var sh := SphereShape3D.new(); sh.radius = r + PROP_CLEAR
	var qs := PhysicsShapeQueryParameters3D.new(); qs.shape = sh; qs.collide_with_areas = false
	qs.transform = Transform3D(Basis(), Vector3(p.x, g.position.y + r + PROP_CLEAR + 0.25, p.z))
	for c in sp.intersect_shape(qs, 16):
		if String(c.collider.name) != "GH_COL_Land" and not (c.collider as Node).is_in_group("gh_foliage_col"): return false
	return true

func _build() -> void:
	var t0 := Time.get_ticks_msec()
	var rng := RandomNumberGenerator.new(); rng.seed = 5150
	var noise := FastNoiseLite.new(); noise.seed = 31; noise.frequency = 0.16
	var hp := _hotspot_points()
	var bushes := []; var crowns := []; var cones := []; var trunks := []
	# --- thicket: jittered grid over the back area, up to the wall face ---
	var x := AREA.position.x
	while x <= AREA.end.x:
		var wz := wall_z(x)
		var z := AREA.position.y
		while z <= AREA.end.y:
			var p := Vector3(x + rng.randf_range(-0.4, 0.4), 0.0, z + rng.randf_range(-0.4, 0.4))
			var n := noise.get_noise_2d(p.x, p.z) * 0.5 + 0.5
			if wz != INF and p.z < wz - 0.35:
				var roll := rng.randf()
				if roll < 0.34 + 0.2 * n and ground_ok(p, 0.6, hp):
					var s := rng.randf_range(0.85, 1.45) * (0.9 + 0.35 * n)
					var tr := [p, s]
					trunks.append(tr)
					if rng.randf() < 0.55:
						crowns.append([p + Vector3(0, 1.85 * s, 0), Vector3(1.05, 0.95, 1.0) * s, rng.randi() % CROWN_COLS.size()])
						crowns.append([p + Vector3(rng.randf_range(-0.3, 0.3), 2.55 * s, rng.randf_range(-0.3, 0.3)), Vector3(0.75, 0.7, 0.72) * s, rng.randi() % CROWN_COLS.size()])
					else:
						for k in 3: cones.append([p + Vector3(0, (1.5 + k * 0.72) * s, 0), s * (1.15 - k * 0.3), rng.randi() % CROWN_COLS.size()])
					thicket.append({"pos": p, "kind": "tree"})
				elif ground_ok(p, 0.5, hp):
					for k in 1 + int(n > 0.5):
						var o := Vector3(rng.randf_range(-0.35, 0.35), 0, rng.randf_range(-0.35, 0.35)) * k
						var r := rng.randf_range(0.5, 0.95); var hh := rng.randf_range(0.5, 0.95)
						bushes.append([p + o, r, hh, rng.randi() % COLS.size()])
					thicket.append({"pos": p, "kind": "bush"})
			z += STEP
		x += STEP
	# --- ivy: climbing strands up the wall face, the whole wall, thickest behind the wood ---
	var leaves := []
	var ix := IVY_SPAN.x
	while ix <= IVY_SPAN.y:
		var in_wood := ix > AREA.position.x - 2.0 and ix < AREA.end.x
		var dn := noise.get_noise_1d(ix * 0.6) * 0.5 + 0.5
		if in_wood or dn > 0.42:
			_strand(ix + rng.randf_range(-0.3, 0.3), rng, lerpf(4.5, IVY_TOP, rng.randf() * 0.5 + (0.5 if in_wood else 0.25 * dn)), hp, leaves)
		ix += 0.55 if in_wood else lerpf(2.2, 0.9, dn)
	# --- MultiMeshes ---
	bush_mm = _mm("ThicketBushesMM", _sphere(7, 3), bushes.size())
	for i in bushes.size():
		var b: Array = bushes[i]
		bush_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(b[1], b[2], b[1] * 0.85)).rotated(Vector3.UP, i * 1.3), b[0] + Vector3(0, b[2] * 0.75, 0)))
		bush_mm.multimesh.set_instance_color(i, COLS[b[3]])
	crown_mm = _mm("ThicketCrownsMM", _sphere(7, 4), crowns.size())
	for i in crowns.size():
		var c: Array = crowns[i]
		crown_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(c[1]).rotated(Vector3.UP, i * 0.9), c[0]))
		crown_mm.multimesh.set_instance_color(i, CROWN_COLS[c[2]])
	var cone := CylinderMesh.new(); cone.top_radius = 0.0; cone.bottom_radius = 0.9; cone.height = 1.5; cone.radial_segments = 6; cone.rings = 1
	cone_mm = _mm("ThicketConesMM", cone, cones.size())
	for i in cones.size():
		var c: Array = cones[i]
		cone_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * c[1]).rotated(Vector3.UP, i * 0.7), c[0]))
		cone_mm.multimesh.set_instance_color(i, CROWN_COLS[c[2]])
	var tm := CylinderMesh.new(); tm.top_radius = 0.07; tm.bottom_radius = 0.12; tm.height = 2.0; tm.radial_segments = 5; tm.rings = 1
	trunk_mm = _mm("ThicketTrunksMM", tm, trunks.size())
	for i in trunks.size():
		var p: Vector3 = trunks[i][0]; var s: float = trunks[i][1]
		trunk_mm.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * s), p + Vector3(0, s, 0)))
		trunk_mm.multimesh.set_instance_color(i, Color("#2a231d"))
	ivy_mm = _mm("IvyMM", _sphere(5, 2), leaves.size())
	for i in leaves.size():
		var l: Array = leaves[i]
		var nrm: Vector3 = l[1]
		var b := Basis.looking_at(-nrm, Vector3.UP if absf(nrm.y) < 0.9 else Vector3.FORWARD)
		b = b.rotated(nrm, rng.randf_range(-0.6, 0.6)) * Basis().scaled(Vector3(l[2], l[2] * 0.85, 0.07))
		ivy_mm.multimesh.set_instance_transform(i, Transform3D(b, l[0] + nrm * 0.06))
		ivy_mm.multimesh.set_instance_color(i, IVY_COLS[l[3]])
		ivy.append({"pos": l[0], "normal": nrm, "anchor": l[4]})   # anchor = the strand's wall hit
	build_ms = Time.get_ticks_msec() - t0

## One climbing strand: walk up the face, wandering sideways; leaves only where the wall is the first thing hit.
func _strand(x: float, rng: RandomNumberGenerator, top: float, hp: Array, out: Array) -> void:
	var sp := _sp()
	var y := 0.25
	var cx := x
	while y < top:
		var q := PhysicsRayQueryParameters3D.create(Vector3(cx, y, 20), Vector3(cx, y, 80))
		var h := sp.intersect_ray(q)
		if h.is_empty() or not is_wall(h.collider): return          # stairs / buildings / spires in front: stop
		var p: Vector3 = h.position
		if near_cave(p) and y < 5.0: return
		for hh in hp:
			if Vector2(p.x - hh.x, p.z - hh.z).length() < HOTSPOT_CLEAR and absf(p.y - hh.y) < 2.5: return
		var nrm: Vector3 = h.normal
		if nrm.dot(Vector3(0, 0, -1)) < 0.15: return                 # ledge top / back side: the strand ends
		for k in 3 + int(rng.randf() < 0.5):
			var o := Vector3(rng.randf_range(-0.42, 0.42), rng.randf_range(-0.15, 0.15), 0)
			out.append([p + o, nrm, rng.randf_range(0.26, 0.42), rng.randi() % IVY_COLS.size(), p])
		y += rng.randf_range(0.32, 0.48)
		cx += rng.randf_range(-0.22, 0.22)

func _sphere(seg: int, rings: int) -> SphereMesh:
	var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = seg; sm.rings = rings
	return sm

func _mm(nm: String, mesh: Mesh, count: int) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new(); mmi.name = nm
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = mesh
	mm.instance_count = count; mmi.multimesh = mm
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.roughness = 1.0; mat.metallic_specular = 0.1
	mmi.material_override = mat; mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi

func counts() -> Dictionary:
	var d := {}
	for m in [bush_mm, crown_mm, cone_mm, trunk_mm, ivy_mm]: d[String(m.name)] = m.multimesh.instance_count
	return d

func instance_count() -> int:
	var t := 0
	for v in counts().values(): t += v
	return t
