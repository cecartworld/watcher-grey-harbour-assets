class_name GHEmporiumDressing
extends Node3D
## Placeholder dressing for Great Gordo's Sweet Emporium and Flabberghast's candy lab.
## Godot primitives only (shared materials, one MultiMesh for the jars). No colliders:
## the shell owns the floor, walls and counter. Nodes live under Emporium_RoomOrigin.
## Off with the shell (GH_GORDO_EMPORIUM=0). Does not touch shell geometry or anchors.
##
## Walk clearance (local metres, player capsule radius 0.28):
##   lane x 1.00-1.48, z 0-3.35 stays empty
##   squeeze beside the counter (x 1.42-2.04, z 3.15-4.08) stays empty so the capsule
##   can pass the counter's east end (x 1.40) to the lab door (opening eased to x 2.04)
##   GordoSpot (0.30, 2.85) keeps a 0.32 m floor disc clear

const CANDY: Array[Color] = [
	Color("#c45a4a"), Color("#d4a24a"), Color("#6f8f55"), Color("#c46a86"),
	Color("#7a6a9a"), Color("#d4c07a"), Color("#8a5a3a"), Color("#c47a4a"),
]
const AMBER := Color("#ffb066")
const BREW := Color("#6aaf72")

var _mats := {}
var _jars: Array[Transform3D] = []
var _jar_cols: Array[Color] = []


static func attach(w: Node3D) -> GHEmporiumDressing:
	if w == null:
		return null
	var main = w.get("main")
	if not (main is Node3D):
		return null
	var shell := (main as Node3D).get_node_or_null("GordoEmporium") as GHGordoEmporium
	if shell == null:
		return null
	var origin := shell.get_node_or_null("Emporium_RoomOrigin") as Node3D
	if origin == null:
		return null
	var existing := origin.get_node_or_null("EmporiumDressing") as GHEmporiumDressing
	if existing:
		return existing
	var d := GHEmporiumDressing.new()
	d.name = "EmporiumDressing"
	origin.add_child(d)
	d._build(origin)
	return d


func _build(origin: Node3D) -> void:
	_rug()
	_counter(origin)
	_back_shelf()
	_cabinet(origin)
	_west_shelves()
	_cart(origin)
	_chalkboard(origin)
	_side_counter(origin)
	_shop_lights()
	_posters(origin)
	_lab(origin)
	_flush_jars()


func _anchor(origin: Node3D, path: String) -> Vector3:
	var n := origin.get_node_or_null(path) as Node3D
	return n.position if n else Vector3.ZERO


func _mat(key: String, c: Color, rough := 0.9, metal := 0.0, alpha := 1.0, emit := Color(0, 0, 0), emit_e := 0.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.roughness = rough
	m.metallic = metal
	m.disable_fog = true
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	_mats[key] = m
	return m


func _mi(nm: String, mesh: Mesh, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	mi.rotation_degrees = rot
	add_child(mi)
	return mi


func _box(nm: String, size: Vector3, pos: Vector3, key: String, c: Color, rough := 0.9, metal := 0.0, rot := Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	return _mi(nm, bm, pos, _mat(key, c, rough, metal), rot)


func _cyl(nm: String, r: float, h: float, pos: Vector3, key: String, c: Color, rough := 0.9, metal := 0.0, rot := Vector3.ZERO, segs := 10) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = segs
	return _mi(nm, cm, pos, _mat(key, c, rough, metal), rot)


func _jar(pos: Vector3, radius: float, h: float, idx: int) -> void:
	_jars.append(Transform3D(Basis.IDENTITY.scaled(Vector3(radius, h, radius)), pos))
	var col := CANDY[posmod(idx, CANDY.size())]
	_jar_cols.append(Color(col.r, col.g, col.b, 1.0))


func _flush_jars() -> void:
	if _jars.is_empty():
		return
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 0.92
	mesh.height = 1.0
	mesh.radial_segments = 8
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = _jars.size()
	for i in _jars.size():
		mm.set_instance_transform(i, _jars[i])
		mm.set_instance_color(i, _jar_cols[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Jars"
	mi.multimesh = mm
	var mat := _mat("glass", Color(0.9, 0.95, 0.93), 0.08, 0.05, 0.55)
	mat.vertex_color_use_as_albedo = true
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _rug() -> void:
	# West of the walk strip (lane starts at x 1.0).
	_box("Rug", Vector3(2.05, 0.015, 2.35), Vector3(-0.45, 0.01, 1.65), "rug", Color("#6e403c"), 0.95)


func _counter(origin: Node3D) -> void:
	var top := _anchor(origin, "Gordo_Anchors/Counter")
	# Brass register on the west end of the counter. Bell at (0.85, 3.42) stays clear.
	_box("Register", Vector3(0.26, 0.16, 0.22), Vector3(-1.32, top.y + 0.09, 3.58), "brass", Color("#c4a15a"), 0.42, 0.72)
	_box("RegisterDrawer", Vector3(0.22, 0.04, 0.16), Vector3(-1.32, top.y + 0.02, 3.50), "brass_dark", Color("#8a7040"), 0.5, 0.6)
	var n := 0
	var x := -1.02
	while x <= 1.22:
		var near_reg := absf(x + 1.32) < 0.22
		var near_bell := absf(x - 0.85) < 0.32
		if not near_reg and not near_bell:
			_jar(Vector3(x, top.y + 0.075, 3.70), 0.042, 0.15, n)
			n += 1
		x += 0.17


func _back_shelf() -> void:
	var holder := Node3D.new()
	holder.name = "BackShelf"
	add_child(holder)
	var wood := _mat("shelf", Color("#5c4636"), 0.88)
	# z 4.58-4.86, west of the lab door (door opens at x 1.10).
	for i in 3:
		var y := 0.48 + float(i) * 0.42
		var bm := BoxMesh.new()
		bm.size = Vector3(2.7, 0.04, 0.26)
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = wood
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(-0.50, y, 4.71)
		holder.add_child(mi)
		var x := -1.72
		var n := i * 20
		while x <= 0.78:
			_jar(Vector3(x, y + 0.09, 4.71), 0.04, 0.13, n)
			n += 1
			x += 0.18
	for sx in [-1.88, 0.88]:
		var post := BoxMesh.new()
		post.size = Vector3(0.06, 1.45, 0.06)
		var mi2 := MeshInstance3D.new()
		mi2.mesh = post
		mi2.material_override = wood
		mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi2.position = Vector3(sx, 0.78, 4.71)
		holder.add_child(mi2)


func _cabinet(origin: Node3D) -> void:
	# Arthur's span is z 3.45-4.45. The south part of that span is the only pass
	# beside the counter (counter east end x 1.40, wall x 2.04, capsule 0.56 m),
	# so the cabinet sits in the back of the corner: z 4.16-4.70, x 1.80-2.02.
	var anchor := _anchor(origin, "Gordo_Anchors/JarCabinet")
	var root := Node3D.new()
	root.name = "JarCabinet"
	add_child(root)
	root.position = Vector3(anchor.x, 0.0, 4.43)
	var wood := _mat("cab", Color("#3e3128"), 0.86)
	var body := BoxMesh.new()
	body.size = Vector3(0.22, 1.82, 0.54)
	var mi := MeshInstance3D.new()
	mi.name = "CabBody"
	mi.mesh = body
	mi.material_override = wood
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(0.0, 0.95, 0.0)
	root.add_child(mi)
	var glass := BoxMesh.new()
	glass.size = Vector3(0.02, 1.55, 0.46)
	var gm := MeshInstance3D.new()
	gm.name = "CabGlass"
	gm.mesh = glass
	gm.material_override = _mat("cab_glass", Color(0.85, 0.92, 0.9), 0.06, 0.02, 0.28)
	gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gm.position = Vector3(-0.11, 1.05, 0.0)
	root.add_child(gm)
	var n := 40
	for i in 4:
		var y := 0.38 + float(i) * 0.36
		var sh := BoxMesh.new()
		sh.size = Vector3(0.16, 0.025, 0.46)
		var sm := MeshInstance3D.new()
		sm.mesh = sh
		sm.material_override = wood
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sm.position = Vector3(0.0, y, 0.0)
		root.add_child(sm)
		for zi in [-0.14, 0.0, 0.14]:
			_jar(root.position + Vector3(0.0, y + 0.07, zi), 0.035, 0.11, n)
			n += 1


func _west_shelves() -> void:
	var holder := Node3D.new()
	holder.name = "WestShelves"
	add_child(holder)
	var wood := _mat("shelf", Color("#5c4636"))
	var runs: Array[Vector2] = [Vector2(0.95, 1.15), Vector2(3.55, 0.85)]
	var n := 80
	for run in runs:
		var span: Vector2 = run
		for i in 3:
			var y := 0.55 + float(i) * 0.45
			var bm := BoxMesh.new()
			bm.size = Vector3(0.26, 0.035, span.y)
			var mi := MeshInstance3D.new()
			mi.mesh = bm
			mi.material_override = wood
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.position = Vector3(-1.88, y, span.x)
			holder.add_child(mi)
			var z: float = span.x - span.y * 0.5 + 0.1
			var z1: float = span.x + span.y * 0.5 - 0.1
			while z <= z1:
				_jar(Vector3(-1.88, y + 0.08, z), 0.038, 0.12, n)
				n += 1
				z += 0.16


func _cart(origin: Node3D) -> void:
	var p := _anchor(origin, "Gordo_Anchors/Cart")
	var root := Node3D.new()
	root.name = "Cart"
	root.position = p
	add_child(root)
	var wood := _mat("cart", Color("#5a4030"), 0.88)
	var box := BoxMesh.new()
	box.size = Vector3(0.62, 0.38, 0.48)
	var body := MeshInstance3D.new()
	body.mesh = box
	body.material_override = wood
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.position = Vector3(0, 0.46, 0)
	root.add_child(body)
	var wheel := CylinderMesh.new()
	wheel.top_radius = 0.11
	wheel.bottom_radius = 0.11
	wheel.height = 0.05
	wheel.radial_segments = 8
	var rubber := _mat("wheel", Color("#2a2420"), 0.95)
	for sx in [-0.28, 0.28]:
		for sz in [-0.16, 0.16]:
			var w := MeshInstance3D.new()
			w.mesh = wheel
			w.material_override = rubber
			w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			w.position = Vector3(sx, 0.11, sz)
			w.rotation_degrees = Vector3(0, 0, 90)
			root.add_child(w)
	var stripe_a := _mat("awn_a", Color("#7a3f3a"), 0.8)
	var stripe_b := _mat("awn_b", Color("#f3e6c4"), 0.8)
	for i in 6:
		var s := BoxMesh.new()
		s.size = Vector3(0.1, 0.025, 0.56)
		var sm := MeshInstance3D.new()
		sm.mesh = s
		sm.material_override = stripe_a if i % 2 == 0 else stripe_b
		sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sm.position = Vector3(-0.25 + float(i) * 0.1, 1.12, 0.0)
		sm.rotation_degrees = Vector3(-8, 0, 0)
		root.add_child(sm)
	for sx2 in [-0.30, 0.30]:
		var pole := CylinderMesh.new()
		pole.top_radius = 0.02
		pole.bottom_radius = 0.02
		pole.height = 0.55
		pole.radial_segments = 6
		var pm := MeshInstance3D.new()
		pm.mesh = pole
		pm.material_override = wood
		pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pm.position = Vector3(sx2, 0.9, -0.22)
		root.add_child(pm)


func _chalkboard(origin: Node3D) -> void:
	var p := _anchor(origin, "Gordo_Anchors/Chalkboard")
	var root := Node3D.new()
	root.name = "Chalkboard"
	root.position = p
	add_child(root)
	var prism := PrismMesh.new()
	prism.size = Vector3(0.56, 0.92, 0.34)
	var frame := MeshInstance3D.new()
	frame.mesh = prism
	frame.material_override = _mat("chalk_frame", Color("#4a3b2e"), 0.9)
	frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	frame.position = Vector3(0, 0.46, 0)
	root.add_child(frame)
	var board := BoxMesh.new()
	board.size = Vector3(0.42, 0.48, 0.02)
	var bm := MeshInstance3D.new()
	bm.name = "ChalkFace"
	bm.mesh = board
	bm.material_override = _mat("chalk", Color("#243028"), 0.92)
	bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bm.position = Vector3(0, 0.58, -0.12)
	root.add_child(bm)
	var label := Label3D.new()
	label.text = "Salt taffy\n2 a groat"
	label.font_size = 36
	label.pixel_size = 0.0032
	label.modulate = Color("#d5e2c8")
	label.outline_size = 6
	label.outline_modulate = Color("#14201a")
	label.shaded = false
	label.position = Vector3(0, 0.58, -0.14)
	label.rotation_degrees = Vector3(0, 180, 0)
	root.add_child(label)


func _side_counter(origin: Node3D) -> void:
	var p := _anchor(origin, "Gordo_Anchors/SideCounter")
	var root := Node3D.new()
	root.name = "SideCounter"
	# Anchor x 1.78. Width 0.40 keeps the body at x 1.58-1.98, east of the lane (x 1.48).
	root.position = Vector3(p.x, 0.0, p.z)
	add_child(root)
	_box_under(root, "SideTop", Vector3(0.40, 0.06, 0.46), Vector3(0, 0.86, 0), "counter", Color("#4a3b2e"))
	_box_under(root, "SideBase", Vector3(0.34, 0.72, 0.40), Vector3(0, 0.42, 0), "counter", Color("#4a3b2e"))
	for i in 4:
		_jar(root.position + Vector3(-0.12 + float(i) * 0.08, 0.96, 0.0), 0.032, 0.11, 120 + i)


func _box_under(root: Node3D, nm: String, size: Vector3, pos: Vector3, key: String, c: Color) -> void:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = _mat(key, c, 0.9)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	root.add_child(mi)


func _shop_lights() -> void:
	var beam := BoxMesh.new()
	beam.size = Vector3(3.4, 0.05, 0.07)
	var bm := MeshInstance3D.new()
	bm.name = "LanternBeam"
	bm.mesh = beam
	bm.material_override = _mat("beam", Color("#4a3b2e"), 0.9)
	bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bm.position = Vector3(0.0, 2.12, 2.25)
	add_child(bm)
	_lantern("HangingLantern", Vector3(0.0, 1.62, 2.25), true)
	# Back-wall pair flanking the sign band. Slate at x -1.40 stays clear.
	_lantern("WallLanternL", Vector3(-0.95, 1.78, 4.80), false)
	_lantern("WallLanternR", Vector3(0.55, 1.78, 4.80), false)
	_box("SignBand", Vector3(1.15, 0.28, 0.035), Vector3(-0.18, 1.78, 4.815), "sign", Color("#f3e6c4"), 0.85)
	var sign := Label3D.new()
	sign.name = "SignBandText"
	sign.text = "GORDO'S SWEETS"
	sign.font_size = 40
	sign.pixel_size = 0.004
	sign.modulate = Color("#3a2a18")
	sign.outline_size = 4
	sign.outline_modulate = Color("#f3e6c4")
	sign.shaded = false
	sign.position = Vector3(-0.18, 1.78, 4.79)
	sign.rotation_degrees = Vector3(0, 180, 0)
	add_child(sign)


func _lantern(nm: String, pos: Vector3, hung: bool) -> void:
	var root := Node3D.new()
	root.name = nm
	root.position = pos
	add_child(root)
	var brass := _mat("brass", Color("#c4a15a"), 0.42, 0.72)
	if hung:
		var chain := CylinderMesh.new()
		chain.top_radius = 0.012
		chain.bottom_radius = 0.012
		chain.height = 0.42
		chain.radial_segments = 6
		var ch := MeshInstance3D.new()
		ch.mesh = chain
		ch.material_override = brass
		ch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ch.position = Vector3(0, 0.28, 0)
		root.add_child(ch)
	var cage := CylinderMesh.new()
	cage.top_radius = 0.07
	cage.bottom_radius = 0.08
	cage.height = 0.16
	cage.radial_segments = 8
	var cg := MeshInstance3D.new()
	cg.mesh = cage
	cg.material_override = brass
	cg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(cg)
	var bulb := SphereMesh.new()
	bulb.radius = 0.04
	bulb.height = 0.08
	bulb.radial_segments = 8
	bulb.rings = 4
	var bl := MeshInstance3D.new()
	bl.mesh = bulb
	bl.material_override = _mat("amber", AMBER, 0.45, 0.0, 1.0, AMBER, 1.3)
	bl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bl)
	var light := OmniLight3D.new()
	light.name = nm + "Light"
	light.light_color = AMBER
	light.light_energy = 1.0
	light.omni_range = 4.0
	light.shadow_enabled = false
	root.add_child(light)


func _posters(origin: Node3D) -> void:
	var p := _anchor(origin, "Gordo_Anchors/Posters")
	var root := Node3D.new()
	root.name = "Posters"
	root.position = Vector3(p.x, 1.12, 4.81)
	add_child(root)
	var cols := [Color("#6a4038"), Color("#3d5a6c"), Color("#7a6538")]
	for i in 3:
		var q := QuadMesh.new()
		q.size = Vector2(0.36, 0.46)
		var mi := MeshInstance3D.new()
		mi.name = "Poster%d" % i
		mi.mesh = q
		var mat := _mat("poster_%d" % i, cols[i], 0.92)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(-0.42 + float(i) * 0.42, 0.0, 0.0)
		mi.rotation_degrees = Vector3(0, 180, 0)
		root.add_child(mi)


func _brew_mat() -> StandardMaterial3D:
	if _mats.has("brew"):
		return _mats["brew"]
	var m := StandardMaterial3D.new()
	m.albedo_color = BREW
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.emission_enabled = true
	m.emission = BREW
	m.emission_energy_multiplier = 0.35
	m.disable_fog = true
	_mats["brew"] = m
	return m


func _lab(origin: Node3D) -> void:
	_bricks()
	_cauldrons(origin)
	_marble(origin)
	_taffy(origin)
	_lab_shelves()
	_lab_lights(origin)
	_lab_posters(origin)
	_sacks()


func _bricks() -> void:
	var xfs: Array[Transform3D] = []
	var courses: Array[float] = [0.22, 0.48, 0.74, 1.00, 1.26, 1.52, 1.78]
	_brick_wall(xfs, courses, Vector3(-2.015, 0, 5.25), Vector3(0, 0, 1), 3.45, false)
	_brick_wall(xfs, courses, Vector3(2.015, 0, 5.25), Vector3(0, 0, 1), 3.45, false)
	_brick_wall(xfs, courses, Vector3(-1.85, 0, 8.815), Vector3(1, 0, 0), 3.7, true)
	_brick_wall(xfs, courses, Vector3(-1.85, 0, 4.985), Vector3(1, 0, 0), 2.75, true)
	if xfs.is_empty():
		return
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Bricks"
	mi.multimesh = mm
	mi.material_override = _mat("brick", Color("#8d4e42"), 0.96)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _brick_wall(xfs: Array[Transform3D], courses: Array[float], origin: Vector3, axis: Vector3, length: float, along_x: bool) -> void:
	var step := 0.34
	var n := int(length / step)
	for ci in courses.size():
		var off := 0.0 if ci % 2 == 0 else step * 0.5
		for i in n:
			var d := off + step * float(i)
			if d > length - 0.05:
				continue
			var p := origin + axis * d + Vector3(0, courses[ci], 0)
			if p.x > 1.05 and p.z < 5.12 and p.z > 4.88:
				continue
			var sc := Vector3(0.30, 0.07, 0.03) if along_x else Vector3(0.03, 0.07, 0.30)
			xfs.append(Transform3D(Basis.IDENTITY.scaled(sc), p))


func _cauldrons(origin: Node3D) -> void:
	var p := _anchor(origin, "Lab_Anchors/CopperCauldrons")
	var root := Node3D.new()
	root.name = "CopperCauldrons"
	root.position = p
	add_child(root)
	var specs := [
		[Vector3(-0.38, 0, -0.18), 0.20, 0.26],
		[Vector3(0.0, 0, 0.22), 0.23, 0.30],
		[Vector3(0.18, 0, -0.32), 0.16, 0.22],
	]
	for i in specs.size():
		var spec: Array = specs[i]
		var offset: Vector3 = spec[0]
		var radius: float = spec[1]
		var height: float = spec[2]
		_one_cauldron(root, offset, radius, height, i == 1)


func _one_cauldron(root: Node3D, pos: Vector3, radius: float, h: float, brew: bool) -> void:
	var copper := _mat("copper", Color("#b87333"), 0.38, 0.82)
	var pot := CylinderMesh.new()
	pot.top_radius = radius
	pot.bottom_radius = radius * 0.72
	pot.height = h
	pot.radial_segments = 10
	pot.cap_top = false
	var mi := MeshInstance3D.new()
	mi.mesh = pot
	mi.material_override = copper
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos + Vector3(0, 0.12 + h * 0.5, 0)
	root.add_child(mi)
	var rim := CylinderMesh.new()
	rim.top_radius = radius * 1.08
	rim.bottom_radius = radius * 1.08
	rim.height = 0.025
	rim.radial_segments = 10
	rim.cap_top = false
	rim.cap_bottom = false
	var rm := MeshInstance3D.new()
	rm.mesh = rim
	rm.material_override = copper
	rm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rm.position = pos + Vector3(0, 0.12 + h, 0)
	root.add_child(rm)
	var leg := CylinderMesh.new()
	leg.top_radius = 0.02
	leg.bottom_radius = 0.025
	leg.height = 0.12
	leg.radial_segments = 6
	for k in 3:
		var a := TAU * float(k) / 3.0
		var lm := MeshInstance3D.new()
		lm.mesh = leg
		lm.material_override = copper
		lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lm.position = pos + Vector3(cos(a) * radius * 0.65, 0.06, sin(a) * radius * 0.65)
		root.add_child(lm)
	if brew:
		var glow := CylinderMesh.new()
		glow.top_radius = radius * 0.82
		glow.bottom_radius = radius * 0.82
		glow.height = 0.06
		glow.radial_segments = 10
		var gm := MeshInstance3D.new()
		gm.name = "CauldronBrew"
		gm.mesh = glow
		gm.material_override = _brew_mat()
		gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gm.position = pos + Vector3(0, 0.10 + h, 0)
		root.add_child(gm)
		var light := OmniLight3D.new()
		light.name = "CauldronGlow"
		light.light_color = BREW
		light.light_energy = 0.35
		light.omni_range = 2.4
		light.shadow_enabled = false
		light.position = pos + Vector3(0, 0.55, 0)
		root.add_child(light)


func _marble(origin: Node3D) -> void:
	var p := _anchor(origin, "Lab_Anchors/MarbleTable")
	var root := Node3D.new()
	root.name = "MarbleTable"
	root.position = Vector3(p.x, 0.0, p.z + 0.12)
	add_child(root)
	var top := BoxMesh.new()
	top.size = Vector3(1.05, 0.06, 0.40)
	var tm := MeshInstance3D.new()
	tm.name = "MarbleTop"
	tm.mesh = top
	tm.material_override = _mat("marble", Color("#d9d4cc"), 0.32, 0.04)
	tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tm.position = Vector3(0, 0.78, 0)
	root.add_child(tm)
	var leg := CylinderMesh.new()
	leg.top_radius = 0.03
	leg.bottom_radius = 0.035
	leg.height = 0.74
	leg.radial_segments = 6
	var stone := _mat("marble_leg", Color("#b7b2aa"), 0.45, 0.08)
	for sx in [-0.42, 0.42]:
		for sz in [-0.12, 0.12]:
			var lm := MeshInstance3D.new()
			lm.mesh = leg
			lm.material_override = stone
			lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lm.position = Vector3(sx, 0.37, sz)
			root.add_child(lm)


func _taffy(origin: Node3D) -> void:
	var p := _anchor(origin, "Lab_Anchors/TaffyPuller")
	var root := Node3D.new()
	root.name = "TaffyPuller"
	root.position = p
	add_child(root)
	var iron := _mat("iron", Color("#5c5648"), 0.45, 0.55)
	var post := CylinderMesh.new()
	post.top_radius = 0.045
	post.bottom_radius = 0.05
	post.height = 1.15
	post.radial_segments = 8
	var pm := MeshInstance3D.new()
	pm.mesh = post
	pm.material_override = iron
	pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pm.position = Vector3(0, 0.58, 0)
	root.add_child(pm)
	var pink := _mat("taffy", Color("#e7b6c8"), 0.55, 0.02)
	for i in 2:
		var arm := BoxMesh.new()
		arm.size = Vector3(0.5, 0.04, 0.04)
		var am := MeshInstance3D.new()
		am.mesh = arm
		am.material_override = iron
		am.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		am.position = Vector3(0.16, 1.02 - float(i) * 0.32, 0)
		root.add_child(am)
	for tx in [0.22, 0.36]:
		var pull := CylinderMesh.new()
		pull.top_radius = 0.045
		pull.bottom_radius = 0.045
		pull.height = 0.34
		pull.radial_segments = 8
		var tm := MeshInstance3D.new()
		tm.mesh = pull
		tm.material_override = pink
		tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tm.position = Vector3(tx, 0.86, 0.0)
		root.add_child(tm)


func _lab_shelves() -> void:
	var holder := Node3D.new()
	holder.name = "LabShelves"
	add_child(holder)
	var wood := _mat("shelf", Color("#5c4636"))
	var n := 160
	for i in 3:
		var y := 0.55 + float(i) * 0.42
		var bm := BoxMesh.new()
		bm.size = Vector3(0.24, 0.035, 1.6)
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		mi.material_override = wood
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(-1.86, y, 6.7)
		holder.add_child(mi)
		var z := 6.05
		while z <= 7.35:
			_jar(Vector3(-1.86, y + 0.08, z), 0.036, 0.11, n)
			n += 1
			z += 0.18
	for i2 in 2:
		var y2 := 0.7 + float(i2) * 0.45
		var bm2 := BoxMesh.new()
		bm2.size = Vector3(1.8, 0.035, 0.22)
		var mi2 := MeshInstance3D.new()
		mi2.mesh = bm2
		mi2.material_override = wood
		mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi2.position = Vector3(-0.2, y2, 8.62)
		holder.add_child(mi2)
		var x := -0.95
		while x <= 0.55:
			_jar(Vector3(x, y2 + 0.08, 8.62), 0.036, 0.11, n)
			n += 1
			x += 0.2


func _lab_lights(origin: Node3D) -> void:
	var p := _anchor(origin, "Lab_Anchors/HangingLantern")
	_lantern("LabLantern", Vector3(p.x, 1.7, p.z), true)
	var table := _anchor(origin, "Lab_Anchors/MarbleTable")
	var warm := OmniLight3D.new()
	warm.name = "MarbleWarm"
	warm.light_color = AMBER
	warm.light_energy = 0.85
	warm.omni_range = 3.4
	warm.shadow_enabled = false
	warm.position = Vector3(table.x, 1.45, table.z)
	add_child(warm)


func _lab_posters(origin: Node3D) -> void:
	var p := _anchor(origin, "Lab_Anchors/Posters")
	var root := Node3D.new()
	root.name = "LabPosters"
	root.position = Vector3(p.x, p.y, p.z - 0.02)
	add_child(root)
	var cols := [Color("#4a2e2a"), Color("#3d5a6c")]
	for i in 2:
		var q := QuadMesh.new()
		q.size = Vector2(0.32, 0.42)
		var mi := MeshInstance3D.new()
		mi.mesh = q
		var mat := _mat("lab_poster_%d" % i, cols[i], 0.92)
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(float(i) * 0.38, 0, 0)
		mi.rotation_degrees = Vector3(0, 180, 0)
		root.add_child(mi)


func _sacks() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.6
	mesh.radial_segments = 8
	mesh.rings = 4
	var spots: Array[Transform3D] = [
		Transform3D(Basis.IDENTITY.scaled(Vector3(0.16, 0.18, 0.16)), Vector3(-1.55, 0.16, 8.35)),
		Transform3D(Basis.IDENTITY.scaled(Vector3(0.14, 0.16, 0.14)), Vector3(-1.28, 0.14, 8.48)),
		Transform3D(Basis.IDENTITY.scaled(Vector3(0.13, 0.14, 0.13)), Vector3(-1.42, 0.34, 8.40)),
		Transform3D(Basis.IDENTITY.scaled(Vector3(0.15, 0.17, 0.15)), Vector3(1.45, 0.15, 8.42)),
	]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var mi := MultiMeshInstance3D.new()
	mi.name = "Sacks"
	mi.multimesh = mm
	mi.material_override = _mat("sack", Color("#8a7a58"), 0.95)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Room-local AABBs of every dressing mesh (jars included). Tests use this for the walk lane.
func room_blocks() -> Array:
	var out: Array = []
	_collect(self, Transform3D.IDENTITY, out)
	return out


func _collect(n: Node, parent_xf: Transform3D, out: Array) -> void:
	var here := parent_xf
	if n != self and n is Node3D:
		here = parent_xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		out.append(here * (n as MeshInstance3D).mesh.get_aabb())
	elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh:
		var mm := (n as MultiMeshInstance3D).multimesh
		if mm.mesh:
			var base: AABB = mm.mesh.get_aabb()
			for i in mm.instance_count:
				out.append(here * mm.get_instance_transform(i) * base)
	for c in n.get_children():
		_collect(c, here, out)
