class_name GHPeninsulaExtension
extends Node3D
## Lighthouse peninsula extension + SilverSliver saucer clearing.
## New land only: does not move or edit NorthPeninsula, the lighthouse, the spit, or any baked terrain.
## Grows west and seaward of the existing mound, away from the town and piers (CEC t315u / t298u).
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
const FLOOR_Y := 4.2
const FERRIS_CAM := Vector3(15.5, 20.0, -16.0)
const LOOKOUT := Vector3(-9.0, 13.8, 48.75)
const APRON := Vector3(-7.2, 13.5, 50.2)
## Half-angle used only as a coarse pre-filter. Tall pines that actually intersect the
## Pier 4 Ferris-top frustum to the 16 m disk are skipped; a low berm on the town-facing
## lip blocks the same azimuth from the ground without covering the wheel-top sightline.
const GAP_HALF_DEG := 12.0
const BERM_TOP := 5.20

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

var body: StaticBody3D
var trees: Array = []   # [Vector3 base, scale]
var bushes: Array = []
var _mat: Material
var _lobes: Array = []  # [Vector3 pos, Vector3 scale] of solid land spheres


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


static func xz_dist_to_old(p: Vector3) -> float:
	var cx := clampf(p.x, OLD_X.x, OLD_X.y)
	var cz := clampf(p.z, OLD_Z.x, OLD_Z.y)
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
	body = StaticBody3D.new()
	body.name = "PeninsulaExtBody"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	_land()
	_woods()
	_marker()


func _peninsula_mat(main: Node3D) -> Material:
	var pen: Node3D = main.get_node_or_null("NorthPeninsula") as Node3D
	if pen:
		for c in pen.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).material_override is ShaderMaterial:
				return (c as MeshInstance3D).material_override
	# Fallback if the baked peninsula is missing; same shader the spit copies.
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = load("res://game/look/peninsula.gdshader")
	return sm


func _land() -> void:
	# Overlapping squashed spheres, same language as the v4 spit, tops high enough for the grass cap (y > 2).
	# Main plateau + seam lobes that overlap the existing west / seaward visual AABB. Nothing is placed
	# east of OLD_X.y or inland of OLD_Z.y.
	var lobes := [
		[PAD_C, Vector3(PAD_R, 5.2, PAD_R)],
		[Vector3(-188.0, -1.2, -214.0), Vector3(14.0, 4.8, 14.0)],
		[Vector3(-168.0, -1.1, -220.0), Vector3(13.0, 4.6, 13.0)],
		[Vector3(-190.0, -1.3, -198.0), Vector3(12.0, 4.4, 12.0)],
		[Vector3(-164.0, -1.2, -198.0), Vector3(11.0, 4.6, 12.0)],
		# Seam: overlap the existing west / seaward lip (x ~-166, z ~-186).
		[Vector3(-168.0, -1.4, -188.0), Vector3(12.0, 4.4, 11.0)],
		[Vector3(-176.0, -1.5, -190.0), Vector3(11.0, 4.2, 10.0)],
		[Vector3(-160.0, -1.5, -192.0), Vector3(10.0, 4.4, 10.0)],
		[Vector3(-184.0, -1.4, -186.0), Vector3(10.0, 4.0, 9.0)],
	]
	for L in lobes:
		var pos: Vector3 = L[0]
		var sc: Vector3 = L[1]
		# Never grow east of the existing east lip or inland of the existing south lip.
		if pos.x - sc.x > OLD_X.y - 0.5:
			continue
		if pos.z + sc.z < OLD_Z.y + 0.5 and pos.x > OLD_X.x:
			# inland-only lobe with no seaward reach — skip
			if pos.z > OLD_Z.y:
				continue
		_lobe(pos, sc)
	# Flat walkable clearing disk (grass-cap height).
	_clearing_floor()


func _lobe(pos: Vector3, sc: Vector3) -> void:
	_lobes.append([pos, sc])
	var sp := SphereMesh.new()
	sp.radius = 1.0
	sp.height = 2.0
	sp.radial_segments = 24
	sp.rings = 12
	var mi := MeshInstance3D.new()
	mi.mesh = sp
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = pos
	mi.scale = sc
	# Cylinder collider (Jolt rejects non-uniform sphere scale). Top sits at FLOOR_Y so the
	# clearing and the woods around it are walkable; the visual pancake still caps over it.
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	var top: float = FLOOR_Y
	var bot: float = pos.y - sc.y
	sh.radius = maxf(sc.x, sc.z) * 0.96
	sh.height = maxf(0.4, top - bot)
	cs.shape = sh
	body.add_child(cs)
	cs.position = Vector3(pos.x, (top + bot) * 0.5, pos.z)


func _clearing_floor() -> void:
	var r: float = CLEARING_D * 0.5 + 1.0
	var h: float = 0.6
	var pos: Vector3 = Vector3(PAD_C.x, FLOOR_Y - h * 0.5, PAD_C.z)
	var cyl := CylinderMesh.new()
	cyl.top_radius = r
	cyl.bottom_radius = r + 0.4
	cyl.height = h
	cyl.radial_segments = 24
	var mi := MeshInstance3D.new()
	mi.name = "SaucerClearingFloor"
	mi.mesh = cyl
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = pos
	var cs := CollisionShape3D.new()
	cs.name = "SaucerClearingCol"
	var sh := CylinderShape3D.new()
	sh.radius = r
	sh.height = h
	cs.shape = sh
	body.add_child(cs)
	cs.position = pos


func _woods() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 31519
	var to_ferris: Vector2 = Vector2(FERRIS_CAM.x - PAD_C.x, FERRIS_CAM.z - PAD_C.z)
	var ferris_yaw: float = atan2(to_ferris.x, to_ferris.y)
	var look_yaw: float = atan2(LOOKOUT.x - PAD_C.x, LOOKOUT.z - PAD_C.z)
	var farside_yaw: float = atan2(-108.0 - PAD_C.x, -10.0 - PAD_C.z)
	var ring_in: float = CLEARING_D * 0.5 + 1.2
	var ring_out: float = PAD_R - 2.0
	var ang: float = 0.0
	while ang < TAU:
		var step_a: float = 0.14 + rng.randf_range(-0.03, 0.03)
		var rad: float = ring_in
		while rad <= ring_out:
			var yaw: float = ang + rng.randf_range(-0.05, 0.05)
			var px: float = PAD_C.x + sin(yaw) * (rad + rng.randf_range(-0.30, 0.30))
			var pz: float = PAD_C.z + cos(yaw) * (rad + rng.randf_range(-0.30, 0.30))
			var dpad: float = Vector2(px - PAD_C.x, pz - PAD_C.z).length()
			if dpad < ring_in:
				rad += 1.05
				continue
			if _on_old_peninsula(px, pz) or _on_lighthouse_mound(px, pz):
				rad += 1.05
				continue
			var bearing: float = atan2(px - PAD_C.x, pz - PAD_C.z)
			var d_look: float = absf(_ang_wrap(bearing - look_yaw))
			var d_far: float = absf(_ang_wrap(bearing - farside_yaw))
			# Taller, denser screen on the Lookout and FarSide flanks (around the tower / west approach).
			var hide_side: bool = d_look < deg_to_rad(28.0) or d_far < deg_to_rad(22.0)
			var s: float = rng.randf_range(3.4, 4.6) if hide_side else rng.randf_range(2.8, 3.8)
			# Never plant a tall pine that intersects the Ferris-top frustum to the clearing.
			if _blocks_ferris_los(px, pz, s):
				# Low bushes are allowed if they stay under the Ferris sightline.
				if rng.randf() < 0.35:
					bushes.append([Vector3(px, FLOOR_Y, pz), rng.randf_range(0.4, 0.7), rng.randf_range(0.35, 0.55)])
				rad += 1.15
				continue
			var chance: float = 0.98 if (hide_side or rad < ring_in + 5.0) else 0.75
			if rng.randf() < chance:
				trees.append([Vector3(px, FLOOR_Y, pz), s])
			if rng.randf() < (0.75 if hide_side else 0.5):
				bushes.append([Vector3(px + rng.randf_range(-0.4, 0.4), FLOOR_Y, pz + rng.randf_range(-0.4, 0.4)),
					rng.randf_range(0.5, 0.95), rng.randf_range(0.6, 1.05)])
			rad += 1.15 if hide_side else 1.30
		ang += step_a
	_tree_meshes()
	_berm(ferris_yaw)


func _ferris_targets() -> Array:
	# 16 m disk (clearing + a little slack) at floor + 0.4 m, plus a short saucer body.
	var pts: Array = []
	var r: float = 8.0
	pts.append(Vector3(PAD_C.x, FLOOR_Y + 0.40, PAD_C.z))
	pts.append(Vector3(PAD_C.x, FLOOR_Y + 1.50, PAD_C.z))
	for k in 16:
		var a: float = TAU * float(k) / 16.0
		var x: float = PAD_C.x + cos(a) * r
		var z: float = PAD_C.z + sin(a) * r
		pts.append(Vector3(x, FLOOR_Y + 0.40, z))
		pts.append(Vector3(x, FLOOR_Y + 1.50, z))
	return pts


func _blocks_ferris_los(px: float, pz: float, s: float) -> bool:
	var base: Vector3 = Vector3(px, FLOOR_Y, pz)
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


func _berm(ferris_yaw: float) -> void:
	# Low grassy bank on the town-facing outer lip. Top at BERM_TOP (5.20 m): the Ferris
	# sightline passes over (~5.6 m at this radius); boardwalk / FarSide eye-height does not.
	var rad: float = PAD_R - 3.5
	for i in range(-4, 5):
		var yaw: float = ferris_yaw + deg_to_rad(float(i) * 4.0)
		var px: float = PAD_C.x + sin(yaw) * rad
		var pz: float = PAD_C.z + cos(yaw) * rad
		if _on_old_peninsula(px, pz) or _on_lighthouse_mound(px, pz):
			continue
		var pos: Vector3 = Vector3(px, 1.6, pz)
		var sc: Vector3 = Vector3(3.2, BERM_TOP - 1.6, 3.2)  # sphere top = pos.y + sc.y = BERM_TOP
		var sp := SphereMesh.new()
		sp.radius = 1.0
		sp.height = 2.0
		sp.radial_segments = 16
		sp.rings = 10
		var mi := MeshInstance3D.new()
		mi.name = "FerrisBerm_%d" % (i + 4)
		mi.mesh = sp
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.position = pos
		mi.scale = sc
		# Box collider, uniform-enough extents (no non-uniform sphere scale for Jolt).
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(4.4, BERM_TOP - FLOOR_Y + 0.2, 3.4)
		cs.shape = sh
		body.add_child(cs)
		cs.position = Vector3(px, (BERM_TOP + FLOOR_Y) * 0.5, pz)
		# Face the long axis across the sightline.
		cs.rotation.y = ferris_yaw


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
		var xf := Transform3D(Basis.from_scale(Vector3(s * 0.85, s, s * 0.85)), base + Vector3(0, s * 1.05, 0))
		crowns.multimesh.set_instance_transform(i, xf)
		crowns.multimesh.set_instance_color(i, Color(0.85 + (i % 5) * 0.03, 0.9, 0.82, 1))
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
