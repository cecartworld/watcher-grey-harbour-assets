class_name GHPeninsulaExtension
extends Node3D
## Lighthouse peninsula extension + SilverSliver saucer hollow.
## New land only: does not move or edit NorthPeninsula, the lighthouse, the spit, or any baked terrain.
## One continuous headland west/seaward of the lighthouse (CEC t315u / t34u / t319u, t298u clearances).
## Off: GH_PENINSULA_EXT=0.

const LH4 := Vector3(-150.0, 0.0, -170.0)
const RIG4 := Vector3(-10.0, -1.85, -470.0)
## Existing NorthPeninsula mesh AABB (measured, origin/main). Not modified.
const OLD_X := Vector2(-166.48, -134.29)
const OLD_Z := Vector2(-186.49, -152.51)
const FAR_SIDE_MIN := 144.9
## Centre of the new lobe / clearing, along the Lookout-to-lighthouse ray, past the tower.
const PAD_C := Vector3(-176.0, -1.0, -210.4)
const PAD_R := 26.0
const CLEARING_D := 15.0
## Hollow floor, well above layout_v4 water (WATER_Y = -1.85). Not a raised pedestal.
const WATER_Y := -1.85
const FLOOR_Y := 1.55
const PLATEAU_Y := 5.20
const RIDGE_TOP := 8.20
## Ferris-facing saddle: high enough to hide the ground, low enough for the wheel-top sightline.
const SADDLE_TOP := 3.70
const SADDLE_HALF_DEG := 10.0
const FERRIS_CAM := Vector3(15.5, 20.0, -16.0)
const LOOKOUT := Vector3(-9.0, 13.8, 48.75)
const APRON := Vector3(-7.2, 13.5, 50.2)
const TELESCOPE := Vector3(-9.0, 14.8, 48.2)
const GAP_HALF_DEG := 12.0
const BERM_TOP := RIDGE_TOP
const SAUCER_H := 3.50
const SAUCER_R := 6.00

## Pier / slip ends used for the t298u clearance table (Pier 4 T-head is on draft PR #16, not this branch).
const PIER_ENDS := [
	["FarSidePier", Vector3(-108.0, 0.0, -10.0)],
	["BuildingPier", Vector3(-50.0, 0.0, -33.0)],
	["CavePier", Vector3(-76.0, 0.0, 0.8)],
	["MiddlePier", Vector3(-12.0, 0.0, -26.0)],
	["MainPier", Vector3(0.0, 0.0, -46.0)],
	["Pier4_Thead_SW", Vector3(6.5, 0.0, -16.03)],
	["Pier4_Thead_SE", Vector3(24.5, 0.0, -16.03)],
	["Pier4_Thead_NW", Vector3(6.5, 0.0, -4.03)],
	["Pier5_Slipway", Vector3(-42.0, 0.0, 13.59)],
	["Pier5_zone_SW", Vector3(-46.1, 0.0, 3.0)],
	["Pier5_BoatSlot_A", Vector3(-45.6, 0.0, 10.23)],
]

## Walkable descent from the lighthouse-side join, clockwise around the seaward flank (off the Lookout / Ferris bearings).
const PATH_POINTS := [
	Vector3(-168.5, 5.20, -187.5),
	Vector3(-174.0, 5.00, -192.0),
	Vector3(-182.0, 4.40, -198.0),
	Vector3(-188.0, 3.60, -208.0),
	Vector3(-188.0, 2.80, -216.0),
	Vector3(-182.0, 2.10, -219.5),
	Vector3(-176.5, 1.55, -218.0),
]

var body: StaticBody3D
var trees: Array = []   # [Vector3 base, scale]
var bushes: Array = []
var _mat: Material
var _grass: Material
var _lobes: Array = []  # [Vector3 pos, Vector3 scale] of solid land spheres
var _ferris_yaw: float = 0.0
var _look_yaw: float = 0.0


static func enabled() -> bool:
	return OS.get_environment("GH_PENINSULA_EXT") != "0"


static func apply(main: Node3D) -> Node3D:
	if main == null:
		return null
	var existing: GHPeninsulaExtension = main.get_node_or_null("PeninsulaExtension") as GHPeninsulaExtension
	if existing:
		return existing
	if not enabled():
		main.set_meta("peninsula_extension", false)
		return null
	var layer: GHPeninsulaExtension = GHPeninsulaExtension.new()
	layer.name = "PeninsulaExtension"
	main.add_child(layer)
	layer._build(main)
	main.set_meta("peninsula_extension", true)
	return layer


static func attach(world: Node3D) -> Node3D:
	if world == null or world.get("main") == null:
		return null
	return apply(world.main as Node3D)


static func saucer_spot() -> Vector3:
	return Vector3(PAD_C.x, FLOOR_Y, PAD_C.z)


static func lighthouse_apron_eye() -> Vector3:
	# Standing on the lighthouse mound, looking toward the hollow (eye height).
	var d: Vector2 = Vector2(PAD_C.x - LH4.x, PAD_C.z - LH4.z)
	var u: Vector2 = d.normalized()
	return Vector3(LH4.x + u.x * 9.0, 7.20, LH4.z + u.y * 9.0)


static func xz_dist_to_old(p: Vector3) -> float:
	var cx: float = clampf(p.x, OLD_X.x, OLD_X.y)
	var cz: float = clampf(p.z, OLD_Z.x, OLD_Z.y)
	return Vector2(p.x - cx, p.z - cz).length()


static func xz_dist_to_pad(p: Vector3) -> float:
	return maxf(0.0, Vector2(p.x - PAD_C.x, p.z - PAD_C.z).length() - PAD_R)


static func xz_dist_to_grown(p: Vector3) -> float:
	return minf(xz_dist_to_old(p), xz_dist_to_pad(p))


static func lh_to_rig() -> float:
	return Vector2(LH4.x - RIG4.x, LH4.z - RIG4.z).length()


static func grown_to_rig() -> float:
	return xz_dist_to_grown(RIG4)


func _build(main: Node3D) -> void:
	_mat = _peninsula_mat(main)
	_grass = _grass_mat()
	_ferris_yaw = atan2(FERRIS_CAM.x - PAD_C.x, FERRIS_CAM.z - PAD_C.z)
	_look_yaw = atan2(LOOKOUT.x - PAD_C.x, LOOKOUT.z - PAD_C.z)
	body = StaticBody3D.new()
	body.name = "PeninsulaExtBody"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	_land()
	_bowl()
	_ridge()
	_path()
	_woods()
	_marker()


func _peninsula_mat(main: Node3D) -> Material:
	var pen: Node3D = main.get_node_or_null("NorthPeninsula") as Node3D
	if pen:
		for c in pen.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).material_override is ShaderMaterial:
				return (c as MeshInstance3D).material_override
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = load("res://game/look/peninsula.gdshader")
	return sm


func _grass_mat() -> Material:
	# Hollow floor sits below the peninsula shader's grass cap (y 2..4.5), so give it its own turf.
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = Color("#5a6a48")
	m.roughness = 0.95
	m.disable_fog = true
	return m


func _land() -> void:
	# No single cake-like pancake. Overlapping irregular lobes form one continuous headland
	# from the lighthouse mound's back skirts out to the west / seaward woods (CEC t34u).
	# Join lobes fill the pinched waist; rim lobes make the shoreline. Nothing is placed
	# east of OLD_X.y or inland of OLD_Z.y.
	# High join lobes sit to either side of the narrow Ferris swale so the
	# headland stays continuous (CEC t34u) without a 5–6 m wall in the wheel LOS.
	var lobes: Array = [
		# Lookout / west-inland side of the waist (high grassy cap, off the Ferris line).
		[Vector3(-168.47, 0.70, -189.72), Vector3(9.0, 5.40, 9.0)],
		[Vector3(-165.01, 0.60, -186.84), Vector3(8.5, 5.50, 8.5)],
		[Vector3(-171.06, 0.55, -195.18), Vector3(7.0, 5.20, 7.0)],
		[Vector3(-172.53, 0.50, -190.70), Vector3(11.0, 5.20, 11.0)],
		[Vector3(-169.00, 0.50, -186.50), Vector3(10.0, 5.20, 10.0)],
		[Vector3(-172.10, 0.45, -184.80), Vector3(10.0, 5.10, 10.0)],
		[Vector3(-163.00, 0.70, -190.20), Vector3(4.8, 5.40, 4.8)],
		# Seaward / south-east side of the waist (high, off the Ferris line).
		[Vector3(-157.21, 0.50, -203.56), Vector3(8.5, 5.20, 8.5)],
		[Vector3(-154.33, 0.45, -206.58), Vector3(11.5, 5.10, 11.5)],
		[Vector3(-160.41, 0.50, -201.40), Vector3(4.6, 5.20, 4.6)],
		[Vector3(-152.80, 0.40, -200.40), Vector3(9.0, 5.00, 9.0)],
		[Vector3(-158.00, 0.50, -184.00), Vector3(8.0, 5.50, 8.0)],
		# Seaward shoreline fill so the waist does not indent as a cove (t34u).
		[Vector3(-150.80, 0.25, -191.20), Vector3(8.5, 4.80, 8.5)],
		[Vector3(-148.20, 0.15, -196.00), Vector3(9.0, 4.70, 9.0)],
		[Vector3(-147.00, 0.10, -202.50), Vector3(9.5, 4.60, 9.5)],
		# Pad rim / shoreline, tops at the plateau, leaving the hollow unfilled.
		[Vector3(-188.0, 0.20, -214.0), Vector3(13.5, 5.00, 13.5)],
		[Vector3(-190.0, 0.10, -200.0), Vector3(12.0, 5.00, 12.0)],
		[Vector3(-186.0, 0.15, -224.0), Vector3(12.0, 4.90, 12.0)],
		[Vector3(-168.0, 0.20, -222.0), Vector3(13.0, 5.00, 13.0)],
		[Vector3(-160.0, 0.15, -208.0), Vector3(11.5, 5.00, 11.5)],
		[Vector3(-194.0, 0.00, -210.0), Vector3(11.0, 4.90, 11.0)],
		[Vector3(-178.0, 0.10, -228.0), Vector3(11.0, 4.80, 11.0)],
		[Vector3(-164.0, 0.10, -216.0), Vector3(11.0, 5.00, 11.0)],
		[Vector3(-184.0, 0.20, -198.0), Vector3(11.5, 5.00, 11.0)],
	]
	for L in lobes:
		var pos: Vector3 = L[0]
		var sc: Vector3 = L[1]
		if pos.x - sc.x > OLD_X.y - 0.5:
			continue
		if pos.z + sc.z < OLD_Z.y + 0.5 and pos.x > OLD_X.x:
			if pos.z > OLD_Z.y:
				continue
		_lobe(pos, sc)
	# Shallow swale along the Ferris bearing: continuous land, same peninsula material
	# as the mound (not a pale grass canal or a dark-rock trench).
	var sw: Array = [10.0, 13.5, 17.0, 21.0, 25.0, 29.0]
	var si: int = 0
	for sr0 in sw:
		var sr: float = sr0
		# Slight sideways jitter so the dip is not a ruler-straight cut.
		var off: float = (1.0 if si % 2 == 0 else -1.0) * 0.85
		var sx: float = PAD_C.x + sin(_ferris_yaw) * sr + cos(_ferris_yaw) * off
		var sz: float = PAD_C.z + cos(_ferris_yaw) * sr - sin(_ferris_yaw) * off
		si += 1
		if _on_lighthouse_mound(sx, sz) or _on_old_peninsula(sx, sz):
			continue
		var cap: float = _saddle_cap(sr)
		_lobe_m(Vector3(sx, 0.35, sz), Vector3(5.4, maxf(2.6, cap - 0.35), 5.4), _mat)

	# Extra rim fillers around the pad, jittered so the shoreline is not a circle.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 31920
	var a: float = 0.0
	while a < TAU:
		var rad: float = 17.0 + rng.randf_range(-2.0, 3.5)
		var px: float = PAD_C.x + sin(a) * rad
		var pz: float = PAD_C.z + cos(a) * rad
		if _on_lighthouse_mound(px, pz):
			a += 0.45
			continue
		var rs: float = rng.randf_range(7.5, 11.5)
		# Keep jittered rim spheres from heaping a high wall across the Ferris swale.
		var farj: Vector3 = Vector3(
			PAD_C.x + sin(_ferris_yaw) * (PAD_R + 10.0),
			0.0,
			PAD_C.z + cos(_ferris_yaw) * (PAD_R + 10.0))
		var dsegj: float = _dist_xz_seg(Vector2(px, pz), Vector2(PAD_C.x, PAD_C.z), Vector2(farj.x, farj.z))
		if dsegj < rs:
			rs = maxf(4.0, dsegj - 1.2)
		_lobe(Vector3(px, 0.15, pz), Vector3(rs, 5.05, rs * rng.randf_range(0.85, 1.15)))
		a += 0.40 + rng.randf_range(-0.08, 0.12)


func _lobe(pos: Vector3, sc: Vector3) -> void:
	_lobe_m(pos, sc, _mat)


func _lobe_m(pos: Vector3, sc: Vector3, mat: Material) -> void:
	_lobes.append([pos, sc])
	var sp := SphereMesh.new()
	sp.radius = 1.0
	sp.height = 2.0
	sp.radial_segments = 22
	sp.rings = 12
	var mi := MeshInstance3D.new()
	mi.mesh = sp
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = pos
	mi.scale = sc
	# Cylinder collider (Jolt rejects non-uniform sphere scale). Top at the plateau, but
	# never fill the hollow — the bowl and path own that volume.
	var d: float = Vector2(pos.x - PAD_C.x, pos.z - PAD_C.z).length()
	var hollow_r: float = CLEARING_D * 0.5 + 6.5
	var col_r: float = maxf(sc.x, sc.z) * 0.96
	if d + 0.4 < hollow_r:
		return
	if d - col_r < hollow_r:
		col_r = d - hollow_r
		if col_r < 1.2:
			return
	var top: float = PLATEAU_Y
	# Centres in the Ferris notch settle to the saddle cap. Off-axis lobes stay high;
	# only their collider is pulled back so it does not fill the swale.
	if _in_saddle(pos.x, pos.z):
		top = minf(top, _saddle_cap(d))
		if pos.y + sc.y > top + 0.15:
			var new_sc: Vector3 = sc
			new_sc.y = maxf(2.4, top - pos.y)
			mi.scale = new_sc
	elif _overlaps_saddle(pos, sc):
		var far: Vector3 = Vector3(
			PAD_C.x + sin(_ferris_yaw) * (PAD_R + 10.0),
			0.0,
			PAD_C.z + cos(_ferris_yaw) * (PAD_R + 10.0))
		var dseg: float = _dist_xz_seg(Vector2(pos.x, pos.z), Vector2(PAD_C.x, PAD_C.z), Vector2(far.x, far.z))
		col_r = minf(col_r, maxf(0.0, dseg - 2.2))
		if col_r < 1.2:
			return
	var bot: float = pos.y - sc.y
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = col_r
	sh.height = maxf(0.4, top - bot)
	cs.shape = sh
	body.add_child(cs)
	cs.position = Vector3(pos.x, (top + bot) * 0.5, pos.z)


func _bowl() -> void:
	# Natural depression: grassy floor plus sloped earthen terraces up to the plateau.
	var r0: float = CLEARING_D * 0.5 + 0.8
	_disk("HollowFloor", r0, 0.55, FLOOR_Y, _grass, true)
	# Terraces: each ring is a ring of overlapping boxes, walkable, not a sheer wall.
	var rings: Array = [
		[8.4, 9.6, 2.25],
		[9.5, 11.0, 3.05],
		[10.9, 12.6, 3.90],
		[12.4, 14.4, 4.70],
	]
	var i: int = 0
	for R in rings:
		var rin: float = R[0]
		var rout: float = R[1]
		var top: float = R[2]
		var mid_r: float = (rin + rout) * 0.5
		var w: float = rout - rin + 0.35
		var n: int = 18
		for k in n:
			var yaw: float = TAU * float(k) / float(n)
			var px: float = PAD_C.x + sin(yaw) * mid_r
			var pz: float = PAD_C.z + cos(yaw) * mid_r
			if _on_lighthouse_mound(px, pz):
				continue
			var use_top: float = top
			if _in_saddle(px, pz):
				use_top = minf(top, _saddle_cap(mid_r))
			var mat: Material = _grass if use_top < 3.6 else _mat
			_box("HollowTerrace_%d_%d" % [i, k], Vector3(w + 0.6, 0.55, 2.55), Vector3(px, use_top - 0.22, pz), yaw, mat, true)
		i += 1


func _ridge() -> void:
	# High wooded ridge on the Lookout / town / lighthouse-apron arc. A lower saddle
	# on the exact Pier 4 Ferris-top bearing lets the wheel see into the hollow.
	var rad: float = 18.5
	var i: int = 0
	var a: float = 0.0
	while a < TAU:
		var yaw: float = a
		var d_f: float = absf(_ang_wrap(yaw - _ferris_yaw))
		var d_l: float = absf(_ang_wrap(yaw - _look_yaw))
		var is_saddle: bool = d_f < deg_to_rad(SADDLE_HALF_DEG)
		# Keep the high ridge out of the Ferris corridor (spheres are wide; leave a full half-gap).
		if d_f < deg_to_rad(SADDLE_HALF_DEG + 4.0):
			a += 0.16
			i += 1
			continue
		var top: float = RIDGE_TOP
		# Extra height on the Lookout / lighthouse-apron bearing.
		if (not is_saddle) and d_l < deg_to_rad(26.0):
			top = RIDGE_TOP + 0.35
		var px: float = PAD_C.x + sin(yaw) * rad
		var pz: float = PAD_C.z + cos(yaw) * rad
		if _on_lighthouse_mound(px, pz) or _on_old_peninsula(px, pz):
			a += 0.16
			i += 1
			continue
		var scy: float = top - 1.8
		var pos: Vector3 = Vector3(px, 1.8, pz)
		var sp := SphereMesh.new()
		sp.radius = 1.0
		sp.height = 2.0
		sp.radial_segments = 14
		sp.rings = 9
		var mi := MeshInstance3D.new()
		mi.name = ("FerrisSaddle_%d" if is_saddle else "Ridge_%d") % i
		mi.mesh = sp
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.position = pos
		mi.scale = Vector3(4.0 if is_saddle else 4.6, scy, 4.2)
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(5.0 if is_saddle else 5.6, maxf(0.8, top - PLATEAU_Y + 0.4), 3.6)
		cs.shape = sh
		body.add_child(cs)
		cs.position = Vector3(px, (top + PLATEAU_Y) * 0.5, pz)
		cs.rotation.y = yaw
		a += 0.16
		i += 1
	# Explicit low saddle pads on the Ferris bearing (outer lip), under the wheel-top LOS.
	for k in range(-2, 3):
		var yaw2: float = _ferris_yaw + deg_to_rad(float(k) * 3.2)
		var px2: float = PAD_C.x + sin(yaw2) * (PAD_R - 4.0)
		var pz2: float = PAD_C.z + cos(yaw2) * (PAD_R - 4.0)
		if _on_old_peninsula(px2, pz2) or _on_lighthouse_mound(px2, pz2):
			continue
		_box("FerrisSaddleLip_%d" % (k + 2), Vector3(4.2, 0.55, 3.4), Vector3(px2, _saddle_cap(PAD_R - 4.0) - 0.22, pz2), yaw2, _mat, true)


func _path() -> void:
	# Winding earthen path from the lighthouse-side join, around the seaward flank, into the hollow.
	var i: int = 0
	while i < PATH_POINTS.size():
		var p: Vector3 = PATH_POINTS[i]
		var nxt: Vector3 = PATH_POINTS[mini(i + 1, PATH_POINTS.size() - 1)]
		var mid: Vector3 = (p + nxt) * 0.5
		if i == PATH_POINTS.size() - 1:
			mid = p
		var yaw: float = atan2(nxt.x - p.x, nxt.z - p.z)
		var span: float = maxf(3.2, Vector2(nxt.x - p.x, nxt.z - p.z).length() + 1.6)
		var top: float = p.y
		if _in_saddle(mid.x, mid.z) or _in_saddle(p.x, p.z):
			top = minf(top, _saddle_cap(Vector2(mid.x - PAD_C.x, mid.z - PAD_C.z).length()))
		_box("HollowPath_%d" % i, Vector3(2.40, 0.50, span), Vector3(mid.x, top - 0.20, mid.z), yaw, _grass if top < 3.6 else _mat, true)
		i += 1


func _disk(nm: String, r: float, h: float, top: float, mat: Material, col: bool) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = r
	cyl.bottom_radius = r + 0.35
	cyl.height = h
	cyl.radial_segments = 28
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = cyl
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = Vector3(PAD_C.x, top - h * 0.5, PAD_C.z)
	if col:
		var cs := CollisionShape3D.new()
		cs.name = nm + "Col"
		var sh := CylinderShape3D.new()
		sh.radius = r
		sh.height = h
		cs.shape = sh
		body.add_child(cs)
		cs.position = mi.position


func _box(nm: String, size: Vector3, pos: Vector3, yaw: float, mat: Material, col: bool) -> void:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = pos
	mi.rotation.y = yaw
	if col:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		cs.position = pos
		cs.rotation.y = yaw


func _woods() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 31519
	var farside_yaw: float = atan2(-108.0 - PAD_C.x, -10.0 - PAD_C.z)
	var ring_in: float = CLEARING_D * 0.5 + 2.0
	var ring_out: float = PAD_R - 1.8
	# Irregular woods, not a picket ring: jittered polar samples, varied scale, cluster skips.
	var ang: float = rng.randf_range(0.0, 0.4)
	while ang < TAU:
		var step_a: float = rng.randf_range(0.11, 0.32)
		var rad: float = ring_in + rng.randf_range(0.0, 1.8)
		while rad <= ring_out:
			var yaw: float = ang + rng.randf_range(-0.12, 0.12)
			var px: float = PAD_C.x + sin(yaw) * (rad + rng.randf_range(-0.7, 0.7))
			var pz: float = PAD_C.z + cos(yaw) * (rad + rng.randf_range(-0.7, 0.7))
			var dpad: float = Vector2(px - PAD_C.x, pz - PAD_C.z).length()
			if dpad < ring_in:
				rad += rng.randf_range(1.1, 1.8)
				continue
			if _on_old_peninsula(px, pz) or _on_lighthouse_mound(px, pz):
				rad += rng.randf_range(1.1, 1.8)
				continue
			# Keep the winding path clear of trunks.
			if _near_path(px, pz, 1.7):
				rad += rng.randf_range(1.0, 1.6)
				continue
			var bearing: float = atan2(px - PAD_C.x, pz - PAD_C.z)
			var d_look: float = absf(_ang_wrap(bearing - _look_yaw))
			var d_far: float = absf(_ang_wrap(bearing - farside_yaw))
			var hide_side: bool = d_look < deg_to_rad(32.0) or d_far < deg_to_rad(24.0)
			var s: float = rng.randf_range(3.2, 5.4) if hide_side else rng.randf_range(2.1, 4.4)
			# Trees sit on the plateau or the ridge, not down in the hollow.
			var base_y: float = PLATEAU_Y
			if hide_side and dpad > 15.0 and dpad < 22.0 and d_look < deg_to_rad(28.0):
				base_y = RIDGE_TOP - 0.15
			if _blocks_ferris_los(px, pz, s, base_y):
				if rng.randf() < 0.40:
					bushes.append([Vector3(px, PLATEAU_Y, pz), rng.randf_range(0.45, 0.85), rng.randf_range(0.35, 0.70)])
				rad += rng.randf_range(1.2, 1.9)
				continue
			# Random gaps so the screen is a wood, not a fence.
			var chance: float = 0.88 if hide_side else 0.62
			if rad < ring_in + 4.0 and hide_side:
				chance = 0.96
			if rng.randf() < chance:
				trees.append([Vector3(px, base_y, pz), s])
			if rng.randf() < (0.80 if hide_side else 0.48):
				bushes.append([Vector3(px + rng.randf_range(-0.6, 0.6), PLATEAU_Y, pz + rng.randf_range(-0.6, 0.6)),
					rng.randf_range(0.45, 1.15), rng.randf_range(0.45, 1.20)])
			rad += rng.randf_range(1.05, 1.85) if hide_side else rng.randf_range(1.35, 2.20)
		ang += step_a
	_tree_meshes()


func _near_path(x: float, z: float, rad: float) -> bool:
	for p in PATH_POINTS:
		if Vector2(x - p.x, z - p.z).length() < rad:
			return true
	return false


func _ferris_targets() -> Array:
	# 12 m x 3.5 m envelope (plus slack) so woods stay out of the wheel-top sightline.
	var pts: Array = []
	var heights: Array = [0.40, 1.40, 2.40, 3.50]
	var radii: Array = [0.0, 3.2, 6.2]
	for h in heights:
		var y: float = FLOOR_Y + float(h)
		for r in radii:
			var rr: float = float(r)
			if rr <= 0.001:
				pts.append(Vector3(PAD_C.x, y, PAD_C.z))
				continue
			for k in 12:
				var a: float = TAU * float(k) / 12.0
				pts.append(Vector3(PAD_C.x + cos(a) * rr, y, PAD_C.z + sin(a) * rr))
	return pts


func _blocks_ferris_los(px: float, pz: float, s: float, base_y: float) -> bool:
	var base: Vector3 = Vector3(px, base_y, pz)
	var cr: float = 0.55 * s * 0.85 + 0.5
	for tgt in _ferris_targets():
		var t3: Vector3 = tgt
		if _dist_xz_seg(Vector2(px, pz), Vector2(FERRIS_CAM.x, FERRIS_CAM.z), Vector2(t3.x, t3.z)) > cr:
			continue
		if _crown_hits_segment(FERRIS_CAM, t3, base, s):
			return true
	return false


func _crown_hits_segment(from: Vector3, to: Vector3, base: Vector3, s: float) -> bool:
	var dist: float = from.distance_to(to)
	if dist < 0.05:
		return false
	var n: int = clampi(int(ceil(dist / 0.50)), 2, 800)
	for k in range(1, n):
		var p: Vector3 = from.lerp(to, float(k) / float(n))
		if _inside_crown(p, base, s):
			return true
	return false


func _inside_crown(p: Vector3, base: Vector3, s: float) -> bool:
	var c: Vector3 = base + Vector3(0.0, s * 1.05, 0.0)
	var sx: float = s * 0.85
	if sx <= 0.001 or s <= 0.001:
		return false
	var lx: float = (p.x - c.x) / sx
	var ly: float = (p.y - c.y) / s
	var lz: float = (p.z - c.z) / sx
	if ly < -1.1 or ly > 1.1:
		return false
	var tt: float = (ly + 1.1) / 2.2
	var rad: float = lerpf(0.55, 0.02, tt)
	return Vector2(lx, lz).length() <= rad


func _dist_xz_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var l2: float = ab.length_squared()
	if l2 < 1e-8:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _overlaps_saddle(pos: Vector3, sc: Vector3) -> bool:
	# Does this lobe's footprint enter the Ferris-facing corridor from the hollow out past the join?
	var far: Vector3 = Vector3(
		PAD_C.x + sin(_ferris_yaw) * (PAD_R + 10.0),
		0.0,
		PAD_C.z + cos(_ferris_yaw) * (PAD_R + 10.0))
	var dseg: float = _dist_xz_seg(Vector2(pos.x, pos.z), Vector2(PAD_C.x, PAD_C.z), Vector2(far.x, far.z))
	return dseg < maxf(sc.x, sc.z) + 1.5


func _in_saddle(x: float, z: float) -> bool:
	var yaw: float = atan2(x - PAD_C.x, z - PAD_C.z)
	return absf(_ang_wrap(yaw - _ferris_yaw)) < deg_to_rad(SADDLE_HALF_DEG)


func _saddle_cap(r: float) -> float:
	# Max land height in the Ferris-facing notch, under the wheel-top LOS into the hollow.
	return lerpf(3.15, 3.85, clampf((r - 8.0) / 16.0, 0.0, 1.0))


func _on_old_peninsula(x: float, z: float) -> bool:
	return x >= OLD_X.x and x <= OLD_X.y and z >= OLD_Z.x and z <= OLD_Z.y


func _on_lighthouse_mound(x: float, z: float) -> bool:
	return Vector2(x - LH4.x, z - LH4.z).length() < 12.0


func _ang_wrap(a: float) -> float:
	while a > PI:
		a -= TAU
	while a < -PI:
		a += TAU
	return a


func _tree_meshes() -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.02
	cone.bottom_radius = 0.55
	cone.height = 2.2
	cone.radial_segments = 7
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.06
	trunk.bottom_radius = 0.1
	trunk.height = 1.1
	trunk.radial_segments = 6
	var bush := SphereMesh.new()
	bush.radius = 0.55
	bush.height = 0.9
	bush.radial_segments = 7
	bush.rings = 4
	var crowns := _mm("PeninsulaPinesMM", cone, maxi(trees.size(), 1), Color("#3d4a40"))
	var trunks := _mm("PeninsulaTrunksMM", trunk, maxi(trees.size(), 1), Color("#2a2218"))
	var bush_mm := _mm("PeninsulaBushMM", bush, maxi(bushes.size(), 1), Color("#334038"))
	var i: int = 0
	for t in trees:
		var base: Vector3 = t[0]
		var s: float = t[1]
		# Slight yaw and scale jitter so the stand is not a picket fence.
		var yaw: float = float(i) * 0.37
		var basis: Basis = Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(s * 0.85, s, s * 0.85))
		var xf := Transform3D(basis, base + Vector3(0, s * 1.05, 0))
		crowns.multimesh.set_instance_transform(i, xf)
		crowns.multimesh.set_instance_color(i, Color(0.82 + (i % 7) * 0.025, 0.88 + (i % 3) * 0.02, 0.78, 1))
		var txf := Transform3D(Basis.from_scale(Vector3(s * 0.7, s * 0.7, s * 0.7)), base + Vector3(0, s * 0.35, 0))
		trunks.multimesh.set_instance_transform(i, txf)
		trunks.multimesh.set_instance_color(i, Color(1, 1, 1, 1))
		i += 1
	if trees.is_empty():
		crowns.multimesh.instance_count = 0
		trunks.multimesh.instance_count = 0
	i = 0
	for b in bushes:
		var base: Vector3 = b[0]
		var r: float = b[1]
		var h: float = b[2]
		var xf := Transform3D(Basis.from_scale(Vector3(r, h, r)), base + Vector3(0, h * 0.35, 0))
		bush_mm.multimesh.set_instance_transform(i, xf)
		bush_mm.multimesh.set_instance_color(i, Color(0.8, 0.88, 0.8, 1))
		i += 1
	if bushes.is_empty():
		bush_mm.multimesh.instance_count = 0


func _mm(nm: String, mesh: Mesh, count: int, c: Color) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = maxi(count, 1)
	mmi.multimesh = mm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = 0.95
	mat.vertex_color_use_as_albedo = true
	mat.disable_fog = true
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi


func _marker() -> void:
	var m := Marker3D.new()
	m.name = "SaucerSpot"
	add_child(m)
	m.position = Vector3(PAD_C.x, FLOOR_Y, PAD_C.z)
