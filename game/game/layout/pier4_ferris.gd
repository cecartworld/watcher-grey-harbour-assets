class_name GHPier4Ferris
extends Node3D
## Wheel-only 18 m copper Ferris on the Pier 4 T-head (Brautigan).
## CEC 19 Nov 2026, 5:47 AM PT: "Instead of the idea of carnival games over there,
## we could just have the ferris wheel by itself, to cut down on code."
## 5:54 AM PT: "Yes please draw it."
## Same look as carnival_pier.gd (iron A-frame, 12 spokes, double rim, 8 wooden
## gondolas, rim bulbs, slow turn), scaled 18 / 10.8. No booths, no game stalls,
## no slots, no puzzle code. The hidden Act 3 wheel on MiddlePier is not moved
## or changed. Toggle lives on GHPierShells (off: GH_PIER4_FERRIS=0).

const HUB := Vector3(15.5, 11.0, -16.0)
const RADIUS := 9.0
const S := 18.0 / 10.8
const SPOKES := 12
const GONDOLAS := 8
const ROT_SPEED := 0.06
const VIS_RANGE := 180.0
const IRON := Color("#2e3236")
const WOOD := Color("#4a3b2e")
const WOOD_DARK := Color("#3a2f26")
const CANVAS_A := Color("#6b3f3a")
const PAINT := Color("#3f4f52")
const BULB := Color("#ffcf7a")

var wheel: Node3D
var gondolas: Array = []
var angle := 0.0
var _mats := {}
var _main: Node3D


func build(main: Node3D) -> void:
	_main = main
	_frame()
	_wheel()
	var cam := Marker3D.new()
	cam.name = "Pier4_FerrisTop_Camera"
	add_child(cam)
	cam.global_position = HUB + Vector3(0.0, RADIUS, 0.0)
	cam.set_meta("note", "Top of the Pier 4 wheel. View-puzzle hook only; no puzzle code.")


func _process(dt: float) -> void:
	angle = fposmod(angle + ROT_SPEED * dt, TAU)
	_pose()


func _mat(c: Color) -> StandardMaterial3D:
	if _mats.has(c):
		return _mats[c]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	_mats[c] = m
	return m


func _mi(parent: Node3D, mesh: Mesh, c: Color, xf: Transform3D, nm := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = VIS_RANGE
	if _main and _main.has_meta("crosshatch"):
		mi.material_overlay = _main.get_meta("crosshatch")[0]
	if nm != "":
		mi.name = nm
	parent.add_child(mi)
	mi.transform = xf
	return mi


func _box(parent: Node3D, s: Vector3, c: Color, p: Vector3, nm := "") -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = s
	return _mi(parent, b, c, Transform3D(Basis.IDENTITY, p), nm)


func _cyl(parent: Node3D, rt: float, rb: float, h: float, c: Color, xf: Transform3D, seg := 8) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = rt
	m.bottom_radius = rb
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return _mi(parent, m, c, xf)


func _beam(parent: Node3D, a: Vector3, b: Vector3, t: float, c: Color) -> MeshInstance3D:
	var d := b - a
	var up := d.normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var fwd := side.cross(up)
	var bs := Basis(side * t, up * d.length(), fwd * t)
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	return _mi(parent, bm, c, Transform3D(bs, (a + b) * 0.5))


func _solid(body: StaticBody3D, p: Vector3, s: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = s
	cs.shape = bx
	cs.position = p
	body.add_child(cs)


func _frame() -> void:
	# A-frame: two splayed leg pairs either side of the wheel plane, hub axle across.
	# South feet sit just past the 12 m T-head, on short stilts over the water.
	var body := StaticBody3D.new()
	body.name = "Pier4FerrisColliders"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var c := HUB
	for dz_i in [-1.0, 1.0]:
		var dz := float(dz_i)
		for dx_i in [-1.0, 1.0]:
			var dx := float(dx_i)
			var foot := Vector3(c.x + dx * 3.2 * S, 0.0, c.z + dz * 1.3 * S)
			_beam(self, foot, Vector3(c.x, c.y, c.z + dz * 0.55 * S), 0.16 * S, IRON)
			if foot.z < -16.03 + 0.05:
				# Short stilt under an overhanging south foot.
				_cyl(self, 0.16 * S, 0.18 * S, 2.6, Color("#3a2f26"), Transform3D(Basis.IDENTITY, Vector3(foot.x, 0.0 - 1.3, foot.z)), 6)
			_solid(body, Vector3(foot.x, 0.0 + 0.6, foot.z), Vector3(0.6 * S, 1.2, 0.6 * S))
		_beam(self, Vector3(c.x - 1.6 * S, c.y * 0.5, c.z + dz * 0.92 * S), Vector3(c.x + 1.6 * S, c.y * 0.5, c.z + dz * 0.92 * S), 0.08 * S, IRON)
	_cyl(self, 0.18 * S, 0.18 * S, 1.3 * S, IRON, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c), 8)
	_box(self, Vector3(2.0 * S, 0.3, 1.2 * S), WOOD, Vector3(c.x, 0.0 + 0.15, c.z + 1.9 * S), "LoadingStep")


func _wheel() -> void:
	var c := HUB
	wheel = Node3D.new()
	wheel.name = "FerrisWheel"
	add_child(wheel)
	wheel.position = c
	var r := RADIUS
	for dz_i in [-0.42 * S, 0.42 * S]:
		var dz := float(dz_i)
		for rr_i in [r, r * 0.86]:
			var rr := float(rr_i)
			var t := TorusMesh.new()
			t.inner_radius = rr - 0.10
			t.outer_radius = rr + 0.10
			t.rings = 32
			t.ring_segments = 4
			_mi(wheel, t, IRON, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, dz)))
		for i in SPOKES:
			var a := float(i) * TAU / float(SPOKES)
			_beam(wheel, Vector3(0, 0, dz * 0.6), Vector3(cos(a), sin(a), 0) * r + Vector3(0, 0, dz), 0.08, IRON)
	var bulbs: Array = []
	for i in SPOKES * 2:
		var ba := float(i) * TAU / float(SPOKES * 2)
		bulbs.append(Vector3(cos(ba), sin(ba), 0) * r * 1.01 + Vector3(0, 0, 0.5 * S))
	_bulb_mm(wheel, bulbs, "RimBulbs")
	var gs := Node3D.new()
	gs.name = "Gondolas"
	add_child(gs)
	gs.position = c
	for i in GONDOLAS:
		var g := Node3D.new()
		g.name = "Gondola_%d" % i
		gs.add_child(g)
		_box(g, Vector3(0.9, 0.55, 0.75) * S, WOOD, Vector3(0, -0.95 * S, 0))
		_box(g, Vector3(0.95, 0.08, 0.8) * S, WOOD_DARK, Vector3(0, -0.66 * S, 0))
		var roof := PrismMesh.new()
		roof.size = Vector3(1.0, 0.3, 0.85) * S
		_mi(g, roof, CANVAS_A if i % 2 == 0 else PAINT, Transform3D(Basis.IDENTITY, Vector3(0, -0.05 * S, 0)))
		_beam(g, Vector3(-0.4 * S, -0.7 * S, 0), Vector3(-0.05 * S, -0.2 * S, 0), 0.04, IRON)
		_beam(g, Vector3(0.4 * S, -0.7 * S, 0), Vector3(0.05 * S, -0.2 * S, 0), 0.04, IRON)
		gondolas.append(g)
	var light := OmniLight3D.new()
	light.name = "WheelGlow"
	light.light_color = BULB
	light.light_energy = 3.0
	light.omni_range = 22.0
	light.shadow_enabled = false
	add_child(light)
	light.position = c + Vector3(0, -1.5 * S, 2.0 * S)
	_pose()


func _bulb_mm(parent: Node3D, pts: Array, nm: String) -> void:
	var sm := SphereMesh.new()
	sm.radius = 0.18
	sm.height = 0.36
	sm.radial_segments = 6
	sm.rings = 3
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = sm
	mm.instance_count = pts.size()
	for i in pts.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pts[i]))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = BULB
	mat.emission_enabled = true
	mat.emission = BULB
	mat.emission_energy_multiplier = 0.7
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = VIS_RANGE
	mmi.add_to_group("gh_no_hatch")
	parent.add_child(mmi)


func _pose() -> void:
	if wheel == null:
		return
	wheel.rotation = Vector3(0, 0, angle)
	for i in gondolas.size():
		var a := angle + float(i) * TAU / float(gondolas.size())
		(gondolas[i] as Node3D).position = Vector3(cos(a), sin(a), 0) * RADIUS * 0.93
