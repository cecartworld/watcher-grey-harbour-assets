class_name GHWorldDetail
extends Node3D
## CEC 23 Oct: world detail pass 1, layered onto the built town. NON-DESTRUCTIVE: new nodes only, primitive meshes,
## no colliders, no hotspots, nothing in the world GLB or anyone's layer moved. Phone-light: one MultiMesh per
## (mesh, colour), NO shadows, visibility range, hard instance cap. Palette: COLOR_THEORY_GUIDE murky grey/brown/blue.
##  * rooftops: chimneys + pots, weathervanes, gutters + downpipes, rook nests + roosting rooks, plank rook-bridges
##    joining neighbour roofs (Bible I: "rook-nest-like ... high ledges and joined rooftops")
##  * pier: bollards, piling caps, rope coils, lobster-pot stacks, net piles, unlit iron lamp posts
##  * simple structures: lean-to shed, picket fences, crate stacks, step-bridge railings
##  * Woods edge at the Alley's west end: undergrowth, fallen logs, a few tall pines (Arthur's alley_mood untouched)
##  * easter egg (Archive index, Telephone Booth "Roots In Its Crown"): a sapling growing out of the Times' chimney pot
## Ground pieces are validated at build: floor ray, GHPropDressing keep-outs, clear of NPC routes, hotspots,
## existing colliders and props, and the Troupe camp / Vane screen (x > 33 is never touched). Rejects -> `skipped`.
## Off: GH_WORLD_DETAIL=0.
const MAX_INSTANCES := 900
const VIS_RANGE := 75.0
const ROUTE_CLEAR := 1.0
const HOTSPOT_CLEAR := 1.4
const PROP_CLEAR := 0.6
const SCREEN_X := 33.0                       # camp / Vane forest screen and beyond: hands off
const ROUTES := "res://assets/townsfolk_v5/routes_v5.json"

const WOOD := Color("#4a3b2e"); const WOOD_DARK := Color("#3a2f26"); const IRON := Color("#2e3236")
const BRICK := Color("#5a4a42"); const POT := Color("#6a5548"); const SLATE := Color("#3c4248")
const ROPE := Color("#6b5d48"); const NET := Color("#4f5a5e"); const ROOK := Color("#1d1f22")
const TWIG := Color("#3b3128"); const MOSS := Color("#2c3226"); const MOSS_B := Color("#33362a")
const PINE := Color("#26302b"); const BARK := Color("#2b241e"); const GLASS := Color("#3d4a52"); const STONE := Color("#4a4d50")

## roofs: building collider, chimney (0 none, 1 one end, 2 both), vane, nest, gutter
const ROOFS := {
	"GH_COL_WarehouseNo3": [2, true, true, true], "GH_COL_Tavern": [1, true, false, true],
	"GH_COL_Chandlery": [1, true, true, true], "GH_COL_GreyHarbourTimes": [1, true, false, true],
	"GH_COL_BackWarehouse": [2, false, true, false], "GH_COL_NetShed_A": [1, false, false, true],
	"GH_COL_NetShed_B": [1, false, true, true], "GH_COL_Cottage_Back": [1, false, false, true],
	"GH_COL_BaitShed_A": [1, false, false, false], "GH_COL_V61_PierShack_Body": [1, false, true, false],
}
const EGG_ROOF := "GH_COL_GreyHarbourTimes"
const BRIDGES := [["GH_COL_WarehouseNo3", "GH_COL_Tavern"], ["GH_COL_Tavern", "GH_COL_Chandlery"]]

var world: Node3D
var placed: Array = []      # [{kind, area, pos}]
var skipped: Array = []     # [{kind, pos, why}]
var instances := 0
var mm_count := 0
var _groups := {}           # key -> [mesh, color, [xf]]
var _route_segs: Array = []
var _hp: Array = []
var _props: Array = []
var _rng := RandomNumberGenerator.new()

static func enabled() -> bool: return OS.get_environment("GH_WORLD_DETAIL") != "0"

static func attach(w: Node3D) -> GHWorldDetail:
	var m: Node3D = w.main
	if m.has_node("WorldDetail"): return m.get_node("WorldDetail")
	var d := GHWorldDetail.new(); d.name = "WorldDetail"; d.world = w
	m.add_child(d)
	d._build()
	return d

func _sp() -> PhysicsDirectSpaceState3D: return world.get_world_3d().direct_space_state

# ---------------------------------------------------------------- meshes
## shared unit meshes, sized per instance -> one MultiMesh per (shape, colour)
var _mesh_cache := {}
func _unit(k: String) -> Mesh:
	if _mesh_cache.has(k): return _mesh_cache[k]
	var m: Mesh
	match k:
		"box": m = BoxMesh.new()
		"sphere":
			var sm := SphereMesh.new(); sm.radius = 0.5; sm.height = 1.0; sm.radial_segments = 7; sm.rings = 4; m = sm
		_:
			if k.begins_with("cyl"):
				var c := CylinderMesh.new(); c.bottom_radius = 0.5; c.top_radius = 0.5 * float(k.substr(3)); c.height = 1.0
				c.radial_segments = 7; c.rings = 1; m = c
			else:
				var t := TorusMesh.new(); t.outer_radius = 0.5; t.inner_radius = 0.5 * float(k.substr(3)); t.rings = 10; t.ring_segments = 6; m = t
	_mesh_cache[k] = m
	return m
func _box(s: Vector3) -> Array: return [_unit("box"), s]
func _cyl(r_top: float, r_bot: float, h: float, _seg := 8) -> Array:
	var ratio := snappedf(r_top / maxf(r_bot, 0.001), 0.25)
	return [_unit("cyl%.2f" % ratio), Vector3(r_bot * 2.0, h, r_bot * 2.0)]
func _torus(ri: float, ro: float) -> Array:
	return [_unit("tor%.2f" % snappedf(ri / ro, 0.25)), Vector3(ro * 2.0, ro * 2.0, ro * 2.0)]
func _blob(r: float, h: float) -> Array: return [_unit("sphere"), Vector3(r * 2.0, h, r * 2.0)]

func _add(shape: Array, col: Color, xf: Transform3D) -> void:
	var mesh: Mesh = shape[0]
	var k := "%d_%s" % [mesh.get_instance_id(), col.to_html()]
	if not _groups.has(k): _groups[k] = [mesh, col, []]
	xf.basis = xf.basis * Basis.from_scale(shape[1])
	_groups[k][2].append(xf)
	instances += 1

static func _at(p: Vector3, yaw_deg := 0.0, tilt := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(yaw_deg), 0)) * Basis.from_euler(tilt * PI / 180.0), p)

# ---------------------------------------------------------------- validation
func floor_y(x: float, z: float) -> float:
	var h := _sp().intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 40, z), Vector3(x, -8, z), 0xFFFFFFFF & ~PROBE_LAYER))
	return h.position.y if h else NAN

static func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
	return p.distance_to(a + ab * t)

static func route_segments() -> Array:
	var out := []
	var d = JSON.parse_string(FileAccess.get_file_as_string(ROUTES))
	if d == null: return out
	for r in d.routes:
		var pts: Array = r.points
		for i in pts.size() - 1:
			out.append([Vector2(pts[i][0], pts[i][2]), Vector2(pts[i + 1][0], pts[i + 1][2])])
	return out

func route_dist(x: float, z: float) -> float:
	var best := INF
	for s in _route_segs: best = minf(best, seg_dist(Vector2(x, z), s[0], s[1]))
	return best

## "" when a ground spot of radius r is free; else the reason.
func ground_check(x: float, z: float, r: float, check_routes := true) -> String:
	if x > SCREEN_X: return "camp/Vane screen"
	var ko := GHPropDressing.in_keep_out(x, z)
	if ko != "": return ko
	if check_routes and route_dist(x, z) < ROUTE_CLEAR + r: return "npc route"
	for h in _hp:
		if Vector2(x - h.x, z - h.z).length() < HOTSPOT_CLEAR + r: return "hotspot"
	for p in _props:
		if Vector2(x - p.x, z - p.z).length() < PROP_CLEAR + r: return "existing prop"
	var y := floor_y(x, z)
	if is_nan(y): return "no floor"
	var sh := SphereShape3D.new(); sh.radius = r
	var q := PhysicsShapeQueryParameters3D.new(); q.shape = sh; q.collide_with_areas = false; q.collision_mask = 0xFFFFFFFF & ~PROBE_LAYER
	q.transform = Transform3D(Basis(), Vector3(x, y + r + 0.12, z))
	for c in _sp().intersect_shape(q, 8):
		var n := String(c.collider.name) if c.collider else ""
		if n in ["GH_COL_Land", "GH_COL_Plaza", "GH_COL_QuayStreet", "GH_COL_V5_PierMain_Deck"]: continue
		if c.collider is Node3D:
			var bb := GHCliffWindows.body_aabb(c.collider)
			if bb.size.x > 15.0 or bb.size.z > 15.0: continue
		return "overlaps " + n
	return ""

func _try(kind: String, area: String, x: float, z: float, r: float, check_routes := true) -> float:
	var why := ground_check(x, z, r, check_routes)
	if why != "":
		skipped.append({"kind": kind, "pos": Vector3(x, 0, z), "why": why}); return NAN
	var y := floor_y(x, z)
	placed.append({"kind": kind, "area": area, "pos": Vector3(x, y, z)})
	_props.append(Vector3(x, y, z))
	return y

# ---------------------------------------------------------------- build
func _build() -> void:
	_rng.seed = 2310
	_route_segs = route_segments()
	var fol = world.main.get_node_or_null("CliffFoliage")
	_hp = fol._hotspot_points() if fol else []
	var pd = world.main.get_node_or_null("PropDressing")
	if pd: for p in pd.placed: _props.append(p.pos)
	_rooftops(); _pier(); _structures(); _woods_edge(fol)
	for k in _groups:
		var g: Array = _groups[k]
		var mat := StandardMaterial3D.new(); mat.albedo_color = g[1]; mat.roughness = 0.92
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = g[0]
		mm.instance_count = g[2].size()
		for i in g[2].size(): mm.set_instance_transform(i, g[2][i])
		var mmi := MultiMeshInstance3D.new(); mmi.multimesh = mm; mmi.material_override = mat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = VIS_RANGE
		# CEC likes the ink: GHCrosshatch only walks MeshInstance3D, so share its (world-space triplanar) overlay here
		if world.main.has_meta("crosshatch"): mmi.material_overlay = world.main.get_meta("crosshatch")[0]
		mmi.name = "WD_%d" % mm_count
		add_child(mmi); mm_count += 1

# ---- rooftops
## CEC 23 Oct feedback ("some roofs look rough"): pass 1 sat pieces on the COLLIDER box top, but the visual roofs are
## gabled / lower than the box, so chimneys floated or sank and gutters hung in mid-air. Pass 1b probes the VISUAL
## roof: a temporary trimesh body (own layer, freed after build) of the town meshes over each building; every rooftop
## piece is seated on the real roof surface (chimneys sunk into the slope, vanes/rooks on the ridge line, gutters
## under the real eave). A spot with no roof under it is skipped, never floated.
const PROBE_LAYER := 1 << 19
var _probe_bodies: Array = []
func _make_probe(ab: AABB) -> void:
	_free_probe()
	_probe_bodies.clear()
	for mi in world.main.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or is_ancestor_of(m) or String(m.name).begins_with("INT_") or String(m.name).begins_with("EVENT_"): continue
		var a: AABB = m.global_transform * m.get_aabb()
		if not a.intersects(ab.grow(0.6)) or a.size.length() > 60.0: continue
		var faces := m.mesh.get_faces()
		if faces.is_empty(): continue
		var sh := ConcavePolygonShape3D.new(); sh.set_faces(faces); sh.backface_collision = true
		var body := StaticBody3D.new(); body.collision_layer = PROBE_LAYER; body.collision_mask = 0
		var cs := CollisionShape3D.new(); cs.shape = sh; body.add_child(cs)
		add_child(body); body.global_transform = m.global_transform
		_probe_bodies.append(body)
func _free_probe() -> void:
	for b in _probe_bodies:
		remove_child(b); b.free()
	_probe_bodies.clear()
## y of the visual roof surface under (x, z) inside building box ab, NAN if none.
func roof_y(x: float, z: float, ab: AABB) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, ab.end.y + 4.0, z), Vector3(x, ab.position.y + 1.5, z), PROBE_LAYER)
	var h := _sp().intersect_ray(q)
	return h.position.y if h else NAN

func _roof_box(nm: String) -> AABB:
	var b := world.main.find_child(nm, true, false) as Node3D
	if b == null: return AABB()
	var ab := GHCliffWindows.body_aabb(b)
	var cw = world.main.get_node_or_null("CliffWindows")
	return cw.visual_aabb(ab) if cw else ab

var roof_fit: Array = []   # [{roof, piece, surface_y, base_y}] for test_world_detail
var _eaves := {}

func _ridge(ab: AABB, along_x: bool, t: float) -> Vector3:
	## highest roof point across the short axis at fraction t along the long axis (NAN y if no roof)
	var c := ab.get_center(); var half := (ab.size.x if along_x else ab.size.z) * 0.5
	var short := ab.size.z if along_x else ab.size.x
	var best := Vector3(NAN, NAN, NAN)
	for k in 9:
		var s := (k / 8.0 - 0.5) * short * 0.9
		var x := c.x + (half * t if along_x else s); var z := c.z + (s if along_x else half * t)
		var y := roof_y(x, z, ab)
		if not is_nan(y) and (is_nan(best.y) or y > best.y + 0.01): best = Vector3(x, y, z)
	return best

func _fit(nm: String, piece: String, surf: float, base: float) -> void:
	roof_fit.append({"roof": nm, "piece": piece, "surface_y": surf, "base_y": base})

func _rooftops() -> void:
	var boxes := {}
	for nm in ROOFS:
		var ab := _roof_box(nm)
		if ab.size == Vector3.ZERO:
			skipped.append({"kind": "roof", "pos": Vector3.ZERO, "why": "missing " + nm}); continue
		_make_probe(ab)
		boxes[nm] = ab
		var o: Array = ROOFS[nm]
		var along_x := ab.size.x >= ab.size.z
		var cx := ab.get_center().x; var cz := ab.get_center().z
		var half := (ab.size.x if along_x else ab.size.z) * 0.5
		var ends := [0.62] if o[0] == 1 else ([0.62, -0.62] if o[0] == 2 else [])
		var first := true
		for e in ends:
			# chimney stack on the back slope, sunk 0.35 m into the roof so no gap shows on the downhill side
			var r := _ridge(ab, along_x, e)
			if is_nan(r.y):
				skipped.append({"kind": "chimney", "pos": Vector3(cx, 0, cz), "why": "no roof surface " + nm}); continue
			var back := Vector3(0, 0, 0.45) if along_x else Vector3(0.45, 0, 0)
			var bp := r + back
			var sy := roof_y(bp.x, bp.z, ab)
			if is_nan(sy): bp = r; sy = r.y
			var h := clampf(ab.size.y * 0.16, 0.8, 1.3)
			var base := sy - 0.35
			var top := r.y + h
			_add(_box(Vector3(0.62, top - base, 0.5)), BRICK, _at(Vector3(bp.x, (top + base) * 0.5, bp.z)))
			_add(_box(Vector3(0.72, 0.1, 0.6)), STONE, _at(Vector3(bp.x, top + 0.05, bp.z)))
			var ptop := Vector3(bp.x, top + 0.1, bp.z)
			for i in 2:
				_add(_cyl(0.08, 0.1, 0.3), POT, _at(ptop + Vector3(-0.14 + 0.28 * i, 0.15, 0)))
			placed.append({"kind": "chimney", "area": "roof", "pos": ptop})
			_fit(nm, "chimney", sy, base)
			if o[2] and first:
				_nest(ptop + Vector3(-0.14, 0.3, 0))
			if nm == EGG_ROOF and first:   # Roots In Its Crown
				var s := ptop + Vector3(0.14, 0.3, 0)
				_add(_cyl(0.015, 0.03, 0.5, 5), BARK, _at(s + Vector3(0, 0.25, 0), 0, Vector3(0, 0, 8)))
				_add(_blob(0.22, 0.36), MOSS_B, _at(s + Vector3(0.03, 0.55, 0)))
				placed.append({"kind": "egg_roots_in_its_crown", "area": "roof", "pos": s})
			first = false
		var ridge_c := _ridge(ab, along_x, 0.0)
		if o[1] and not is_nan(ridge_c.y):   # weathervane on the real ridge: rod, cross, rook-shaped arrow
			var v := ridge_c + Vector3(0, -0.1, 0)
			_add(_cyl(0.025, 0.035, 1.3, 6), IRON, _at(v + Vector3(0, 0.65, 0)))
			_add(_box(Vector3(0.6, 0.025, 0.025)), IRON, _at(v + Vector3(0, 1.05, 0)))
			_add(_box(Vector3(0.025, 0.025, 0.6)), IRON, _at(v + Vector3(0, 1.05, 0)))
			var yaw := _rng.randf_range(0, 360)
			_add(_box(Vector3(0.75, 0.04, 0.03)), IRON, _at(v + Vector3(0, 1.32, 0), yaw))
			_add(_box(Vector3(0.22, 0.16, 0.02)), ROOK, _at(v + Vector3(0, 1.4, 0), yaw))
			placed.append({"kind": "weathervane", "area": "roof", "pos": v})
			_fit(nm, "weathervane", ridge_c.y, v.y)
		# front (sea, -z) eave: first roof hit stepping in from the front face
		var eave := NAN; var gz := ab.position.z
		var min_eave := ab.position.y + ((ridge_c.y if not is_nan(ridge_c.y) else ab.end.y) - ab.position.y) * 0.55
		for k in 16:   # skip awnings / signboards low on the front: the eave is the first hit high on the wall
			var zz := ab.position.z - 0.4 + k * 0.15
			var y := roof_y(cx, zz, ab)
			if not is_nan(y) and y > min_eave: eave = y; gz = zz; break
		if not is_nan(eave): _eaves[nm] = eave
		if o[3] and not is_nan(eave) and eave > ab.position.y + 1.8:   # gutter tucked just under the real eave + downpipes
			var gy := eave - 0.1
			# only the LEVEL run of eave either side of centre (gable fronts have none -> no gutter, never floated)
			var x0 := cx; var x1 := cx
			while x0 - 0.25 > ab.position.x + 0.2:
				var yy := roof_y(x0 - 0.25, gz + 0.05, ab)
				if is_nan(yy) or absf(yy - eave) > 0.12: break
				x0 -= 0.25
			while x1 + 0.25 < ab.end.x - 0.2:
				var yy := roof_y(x1 + 0.25, gz + 0.05, ab)
				if is_nan(yy) or absf(yy - eave) > 0.12: break
				x1 += 0.25
			var lx := eave if x1 - x0 >= 2.5 else NAN; var rx := lx
			cx = (x0 + x1) * 0.5
			if not is_nan(lx) and not is_nan(rx) and absf(lx - eave) < 0.3 and absf(rx - eave) < 0.3:
				_add(_box(Vector3(x1 - x0, 0.09, 0.12)), IRON, _at(Vector3(cx, gy, gz - 0.02)))
				for sx in [x0, x1]:
					var fy := floor_y(sx, gz - 0.1)
					if is_nan(fy): fy = ab.position.y
					_add(_cyl(0.04, 0.04, gy - fy, 6), IRON, _at(Vector3(sx, (gy + fy) * 0.5, gz - 0.06)))
				placed.append({"kind": "gutter", "area": "roof", "pos": Vector3(cx, gy, gz)})
				_fit(nm, "gutter", eave, gy + 0.045)
			else:
				skipped.append({"kind": "gutter", "pos": Vector3(cx, eave, gz), "why": "eave not level " + nm})
		for i in 2 if o[0] > 0 else 1:   # roosting rooks along the real ridge
			var t := _rng.randf_range(-0.5, 0.3)
			var rp := _ridge(ab, along_x, t)
			if not is_nan(rp.y):
				_rook(rp + Vector3(0, -0.03, 0)); _fit(nm, "rook", rp.y, rp.y - 0.03)
	_free_probe()
	for b in BRIDGES:
		if boxes.has(b[0]) and boxes.has(b[1]): _bridge(boxes[b[0]], boxes[b[1]], b)


func _nest(p: Vector3) -> void:
	_add(_torus(0.1, 0.26), TWIG, _at(p + Vector3(0, 0.05, 0)))
	for i in 5:
		var a := i * 72.0
		_add(_box(Vector3(0.5, 0.025, 0.025)), TWIG, _at(p + Vector3(0, 0.08, 0), a, Vector3(0, 0, _rng.randf_range(-15, 15))))
	_rook(p + Vector3(0.08, 0.1, 0))
	placed.append({"kind": "rook_nest", "area": "roof", "pos": p})

func _rook(p: Vector3) -> void:
	var yaw := _rng.randf_range(0, 360)
	_add(_blob(0.1, 0.16), ROOK, _at(p + Vector3(0, 0.1, 0), yaw))
	_add(_blob(0.06, 0.1), ROOK, _at(p + Vector3(0, 0.2, 0) + Basis.from_euler(Vector3(0, deg_to_rad(yaw), 0)) * Vector3(0, 0, 0.09)))
	_add(_box(Vector3(0.04, 0.02, 0.14)), ROOK, _at(p + Vector3(0, 0.12, 0) + Basis.from_euler(Vector3(0, deg_to_rad(yaw), 0)) * Vector3(0, 0, -0.14), yaw))
	placed.append({"kind": "rook", "area": "roof", "pos": p})

## plank rook-bridge between two neighbour roofs, at the lower eave, high above the street (no collider)
func _bridge(a: AABB, b: AABB, names: Array = []) -> void:
	var left := a if a.get_center().x < b.get_center().x else b
	var right := b if left == a else a
	var x0 := left.end.x - 0.4; var x1 := right.position.x + 0.4
	if x1 - x0 < 0.8 or x1 - x0 > 7.0: return
	var y := minf(left.position.y + left.size.y * 0.62, right.position.y + right.size.y * 0.62) + 0.1
	if names.size() == 2 and _eaves.has(names[0]) and _eaves.has(names[1]):   # rest on the lower real eave
		y = minf(_eaves[names[0]], _eaves[names[1]]) - 0.25
	var z := maxf(left.get_center().z, right.get_center().z) + 0.6
	var mid := Vector3((x0 + x1) * 0.5, y, z)
	_add(_box(Vector3(x1 - x0, 0.06, 0.55)), WOOD_DARK, _at(mid))
	for sx in [-1.0, 1.0]:
		_add(_box(Vector3(x1 - x0, 0.04, 0.04)), WOOD, _at(mid + Vector3(0, 0.8, 0.27 * sx)))
		for i in 3:
			_add(_box(Vector3(0.05, 0.8, 0.05)), WOOD, _at(Vector3(lerpf(x0, x1, i / 2.0), y + 0.4, z + 0.27 * sx)))
	placed.append({"kind": "rook_bridge", "area": "roof", "pos": mid})

# ---- pier (main deck: x -1.4..1.4, z -46..16, top ~0)
func _pier() -> void:
	var z := 12.0
	var side := 1.0
	while z > -44.0:
		for sx in [-1.0, 1.0]:   # piling caps just outside the deck edge, shaft down to the water
			var p := Vector3(1.5 * sx, 0.0, z)
			if GHPropDressing.in_keep_out(p.x, p.z) == "":
				_add(_cyl(0.16, 0.17, 2.0), WOOD_DARK, _at(p + Vector3(0, -0.95, 0)))
				_add(_cyl(0.02, 0.19, 0.12), IRON, _at(p + Vector3(0, 0.1, 0)))
				placed.append({"kind": "piling_cap", "area": "pier", "pos": p})
		for bs in ([-1.0, 1.0] if int(absf(z - 12.0)) % 8 == 0 else []):
			var y := _try("bollard", "pier", 1.12 * bs, z, 0.17, false)
			if not is_nan(y):
				var b := Vector3(1.12 * bs, y, z)
				_add(_cyl(0.13, 0.16, 0.5), IRON, _at(b + Vector3(0, 0.25, 0)))
				_add(_cyl(0.18, 0.15, 0.08), IRON, _at(b + Vector3(0, 0.52, 0)))
				_add(_torus(0.15, 0.22), ROPE, _at(b + Vector3(0, 0.3, 0)))
		if int(absf(z - 12.0)) % 12 == 4:
			var ls := -side
			var y2 := _try("lamp_post", "pier", 1.18 * ls, z, 0.12, false)
			if is_nan(y2):
				ls = side; y2 = _try("lamp_post", "pier", 1.18 * ls, z + 1.0, 0.12, false)
			if not is_nan(y2):
				var l := Vector3(1.18 * ls, y2, z + (0.0 if ls == -side else 1.0))
				_add(_cyl(0.04, 0.07, 3.0, 6), IRON, _at(l + Vector3(0, 1.5, 0)))
				_add(_box(Vector3(0.26, 0.34, 0.26)), GLASS, _at(l + Vector3(0, 3.15, 0)))
				_add(_cyl(0.0, 0.22, 0.18, 6), IRON, _at(l + Vector3(0, 3.41, 0)))
		if int(absf(z - 12.0)) % 12 == 8:
			var y3 := _try("rope_coil", "pier", -1.1 * side, z + 1.3, 0.25, false)
			if not is_nan(y3):
				for i in 3: _add(_torus(0.1, 0.24 - i * 0.03), ROPE, _at(Vector3(-1.1 * side, y3 + 0.04 + i * 0.05, z + 1.3)))
			var y4 := _try("lobster_pots", "pier", 1.05 * side, z - 2.0, 0.3, false)
			if not is_nan(y4): _pots(Vector3(1.05 * side, y4, z - 2.0), 3)
			var y5 := _try("net_pile", "pier", -1.05 * side, z - 3.5, 0.3, false)
			if not is_nan(y5): _netpile(Vector3(-1.05 * side, y5, z - 3.5))
		side = -side
		z -= 4.0
	# quay edge: coils + nets beside the bollards (seaward of every route)
	for q in [[-34.9, 17.3], [-20.4, 17.2], [-13.1, 17.2], [9.2, 17.4], [-52.3, 17.4]]:
		var y := _try("rope_coil", "quay", q[0] + 0.7, q[1], 0.25)
		if not is_nan(y):
			for i in 3: _add(_torus(0.1, 0.24 - i * 0.03), ROPE, _at(Vector3(q[0] + 0.7, y + 0.04 + i * 0.05, q[1])))
	for q in [[-27.3, 17.2], [-44.8, 17.4], [15.7, 17.4]]:
		var y := _try("lobster_pots", "quay", q[0] - 0.8, q[1], 0.35)
		if not is_nan(y): _pots(Vector3(q[0] - 0.8, y, q[1]), 2)
	for q in [[-31.5, 18.5], [-42.0, 18.0]]:
		var y := _try("net_pile", "quay", q[0] + 1.4, q[1], 0.3)
		if not is_nan(y): _netpile(Vector3(q[0] + 1.4, y, q[1]))

func _pots(p: Vector3, n: int) -> void:
	for i in n:
		var c := p + Vector3(0, 0.17 + 0.34 * (i / 2), 0) + Vector3((i % 2) * 0.0, 0, 0)
		if i == 1: c = p + Vector3(0, 0.51, 0)
		if i == 2: c = p + Vector3(0, 0.17, 0.0) + Vector3(0, 0, 0.45 if p.x < 0 else -0.45)
		_add(_box(Vector3(0.55, 0.32, 0.38)), WOOD, _at(c, 90))
		_add(_box(Vector3(0.5, 0.26, 0.34)), NET, _at(c + Vector3(0, 0.02, 0), 90))
	placed.append({"kind": "lobster_pots", "area": "pot", "pos": p})

func _netpile(p: Vector3) -> void:
	_add(_blob(0.38, 0.22), NET, _at(p + Vector3(0, 0.08, 0), _rng.randf_range(0, 180)))
	_add(_blob(0.22, 0.16), NET, _at(p + Vector3(0.12, 0.18, 0.05)))
	_add(_cyl(0.035, 0.035, 0.08, 6), Color("#8a7a5a"), _at(p + Vector3(-0.25, 0.14, 0.1)))   # cork float

# ---- simple structures
func _structures() -> void:
	# lean-to shed by the bait sheds
	for s in [[-41.0, 23.0, 90.0], [-36.2, 31.0, 0.0]]:
		var y := _try("shed", "structure", s[0], s[1], 1.2)
		if is_nan(y): continue
		var p := Vector3(s[0], y, s[1])
		_add(_box(Vector3(2.0, 1.9, 1.6)), WOOD_DARK, _at(p + Vector3(0, 0.95, 0), s[2]))
		_add(_box(Vector3(2.3, 0.08, 2.0)), SLATE, _at(p + Vector3(0, 2.0, 0), s[2], Vector3(12, 0, 0)))
		_add(_box(Vector3(0.7, 1.4, 0.04)), WOOD, _at(p + Basis.from_euler(Vector3(0, deg_to_rad(s[2]), 0)) * Vector3(0.3, 0.7, -0.81), s[2]))
	# picket fences (runs: from, to)
	for f in [[Vector2(-26.5, 34.0), Vector2(-23.5, 34.0)], [Vector2(12.2, 32.6), Vector2(14.4, 32.6)], [Vector2(-45.0, 26.5), Vector2(-42.0, 27.5)], [Vector2(-15.0, 37.4), Vector2(-12.6, 37.4)]]:
		_fence(f[0], f[1])
	# crate stacks
	for c in [[-36.6, 27.8], [-27.6, 33.6], [-12.0, 32.0], [12.6, 31.0], [-40.6, 20.6], [-24.0, 36.0]]:
		var y := _try("crate_stack", "structure", c[0], c[1], 0.7)
		if is_nan(y): continue
		var p := Vector3(c[0], y, c[1]); var yaw := _rng.randf_range(-20, 20)
		_add(_box(Vector3(0.7, 0.6, 0.7)), WOOD, _at(p + Vector3(-0.38, 0.3, 0), yaw))
		_add(_box(Vector3(0.7, 0.6, 0.7)), WOOD_DARK, _at(p + Vector3(0.38, 0.3, 0.05), yaw + 8))
		_add(_box(Vector3(0.62, 0.52, 0.62)), WOOD, _at(p + Vector3(0, 0.86, 0), yaw - 12))
	# step-bridge railings (beach step bridge, x 18.3..23.0 at z 32.2 / 33.8): along its sides, never across the walk
	var bab := _roof_box("GH_COL_BeachStepBridge")
	if bab.size != Vector3.ZERO:
		for zz in [bab.position.z + 0.05, bab.end.z - 0.05]:
			var y := bab.end.y
			_add(_box(Vector3(bab.size.x, 0.05, 0.05)), WOOD, _at(Vector3(bab.get_center().x, y + 0.9, zz)))
			for i in 4:
				_add(_box(Vector3(0.07, 0.9, 0.07)), WOOD_DARK, _at(Vector3(lerpf(bab.position.x + 0.1, bab.end.x - 0.1, i / 3.0), y + 0.45, zz)))
			placed.append({"kind": "railing", "area": "structure", "pos": Vector3(bab.get_center().x, y, zz), "free": true})

func _fence(a: Vector2, b: Vector2) -> void:
	var n := int(a.distance_to(b) / 0.3) + 1
	var yaw := rad_to_deg(atan2(-(b.y - a.y), b.x - a.x))
	var ok_pts := []
	for i in n:
		var p := a.lerp(b, i / float(max(n - 1, 1)))
		if ground_check(p.x, p.y, 0.1) != "": break
		ok_pts.append(p)
	if ok_pts.size() < 4:
		skipped.append({"kind": "fence", "pos": Vector3(a.x, 0, a.y), "why": "blocked"}); return
	for p in ok_pts:
		var y := floor_y(p.x, p.y)
		_add(_box(Vector3(0.08, 0.85 + _rng.randf_range(-0.08, 0.05), 0.04)), WOOD, _at(Vector3(p.x, y + 0.42, p.y), yaw, Vector3(0, 0, _rng.randf_range(-4, 4))))
	var e: Vector2 = ok_pts[-1]
	var mid := (a + e) * 0.5; var y2 := floor_y(mid.x, mid.y)
	for h in [0.3, 0.65]:
		_add(_box(Vector3(a.distance_to(e), 0.06, 0.03)), WOOD_DARK, _at(Vector3(mid.x, y2 + h, mid.y), yaw))
	for p in ok_pts: _props.append(Vector3(p.x, y2, p.y))
	placed.append({"kind": "fence", "area": "structure", "pos": Vector3(mid.x, y2, mid.y)})

# ---- Woods edge at the Alley's west end (x -70 .. -40) + a few gap fillers
func _woods_edge(fol) -> void:
	if fol == null: return
	var x := -69.0
	while x <= -38.0:
		var h: Dictionary = fol.face_at(x)
		if not h.is_empty():
			var n: Vector3 = h.normal; n.y = 0
			n = n.normalized() if n.length() > 0.1 else Vector3(0, 0, -1)
			var wildness := clampf((-38.0 - x) / 28.0, 0.2, 1.0)   # thicker toward the woods
			for k in int(2 + wildness * 3):
				var p: Vector3 = h.position + n * _rng.randf_range(0.8, 2.6 + wildness * 2.0) + Vector3(_rng.randf_range(-1.2, 1.2), 0, 0)
				if fol.spot_ok(p, 0.4, _hp) and ground_check(p.x, p.z, 0.4) == "":
					var y := floor_y(p.x, p.z)
					var s := _rng.randf_range(0.7, 1.3)
					_add(_blob(0.55 * s, 0.6 * s), MOSS if k % 2 else MOSS_B, _at(Vector3(p.x, y + 0.18 * s, p.z), _rng.randf_range(0, 180)))
					placed.append({"kind": "undergrowth", "area": "woods", "pos": Vector3(p.x, y, p.z)}); _props.append(p)
			for tries in 3:
				var p2: Vector3 = h.position + n * _rng.randf_range(1.2, 3.5) + Vector3(_rng.randf_range(-1.2, 1.2), 0, 0)
				if _rng.randf() < 0.3 + wildness * 0.3 and fol.spot_ok(p2, 0.5, _hp) and ground_check(p2.x, p2.z, 0.5) == "":
					var y2 := floor_y(p2.x, p2.z)
					var yaw := _rng.randf_range(0, 180)
					_add(_cyl(0.18, 0.22, 2.4, 7), BARK, _at(Vector3(p2.x, y2 + 0.2, p2.z), yaw, Vector3(0, 0, 90)))
					_add(_blob(0.35, 0.3), MOSS, _at(Vector3(p2.x, y2 + 0.35, p2.z), yaw))
					placed.append({"kind": "fallen_log", "area": "woods", "pos": Vector3(p2.x, y2, p2.z)}); _props.append(p2)
					break
			for tries in 3:
				var p3: Vector3 = h.position + n * _rng.randf_range(0.9, 2.4) + Vector3(_rng.randf_range(-1.2, 1.2), 0, 0)
				if wildness > 0.3 and _rng.randf() < 0.5 and fol.spot_ok(p3, 0.45, _hp) and ground_check(p3.x, p3.z, 0.45) == "":
					var y3 := floor_y(p3.x, p3.z)
					var tall := _rng.randf_range(6.5, 9.0)
					_add(_cyl(0.12, 0.22, tall * 0.5, 6), BARK, _at(Vector3(p3.x, y3 + tall * 0.25, p3.z)))
					for t in 3:
						var r := 1.5 - t * 0.38
						_add(_cyl(0.0, r, tall * 0.34, 7), PINE, _at(Vector3(p3.x, y3 + tall * (0.35 + t * 0.2), p3.z), _rng.randf_range(0, 60)))
					placed.append({"kind": "tall_tree", "area": "woods", "pos": Vector3(p3.x, y3, p3.z)}); _props.append(p3)
					break
		x += 2.5
