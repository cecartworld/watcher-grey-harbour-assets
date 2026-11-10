class_name GHGreatGordo
extends Node3D
## GREAT GORDO'S SWEET EMPORIUM (CEC resume 2026-11-10, draft only).
## A new node, GreatGordo_v1. It only adds children. It does not move, reparent, or edit landscape
## meshes or colliders, the locked Eighth Channel stage, Arcade/Klaw, walk-cloth characters, or q_small_ship.
## Counters stay empty of people. Gordo and Flabberghast are Klaw prizes, not shop NPCs.
## Shell: free Polyfork General Store (6 x 8 m false front, ~1,395 tris), retinted to the archive
## grey/brown/blue. Interior is a kitbash of the free bar counter, back-bar shelves, and potion
## bottles scaled up as jars. No colliders, so a walk route cannot be blocked by this layer.
const DIR := "res://assets/props/great_gordo/"
const FONT := preload("res://assets/fonts/CrimsonText-Bold.ttf")
const STAGE_MIN := Vector2(39.0, 26.5)
const STAGE_MAX := Vector2(51.0, 37.0)
## On the quay, in front of Warehouse No.3, false front toward the sea.
## The boardwalk deck (z ~ -0.6..2.2) has open water on its landward side, so an 8 m
## shell cannot stand on that deck without covering the walk. The first try, x -42.5,
## sat behind the boathouse wall. This one is the open quay (y 0) west of the walker
## pair, with the back just short of the warehouse front (roof begins ~z 27) and the
## front just inland of the sea wall (~z 17).
## Model is centred, front is local +Z, rot 180 turns the false front to world -Z.
const PLACE_XZ := Vector2(-30.0, 21.6)
const ROT_DEG := 180.0
const HALF := Vector2(3.0, 4.0)
const JAR_SCALE := 2.45
const SWEETS: Array[Color] = [
	Color(0.07, 0.20, 0.15),
	Color(0.30, 0.045, 0.05),
	Color(0.34, 0.16, 0.04),
	Color(0.15, 0.07, 0.22),
	Color(0.28, 0.09, 0.10),
]
const POSTERS := [
	["PEPPERMINT\nMETEORS", "They fall without a sky."],
	["CHERRY\nCOMETS", "Red, and then gone."],
	["CURIOUS\nCOMETS", "They look back."],
	["VICIOUS\nRAINBOW", "Every colour, none of them kind."],
	["LIGHTNING\nSTRAWBERRIES", "Sweet, and a little electric."],
]

var world: Node3D
var placed: Array = []
var skipped: Array = []
var shell: Node3D
var jar_count := 0
var floor_y := NAN
var sign_text := ""

static func attach(w: Node3D) -> GHGreatGordo:
	var m: Node3D = w.main
	if m.has_node("GreatGordo_v1"):
		return m.get_node("GreatGordo_v1")
	var n := GHGreatGordo.new()
	n.name = "GreatGordo_v1"
	n.world = w
	m.add_child(n)
	n._build()
	return n

func _build() -> void:
	var x := PLACE_XZ.x
	var z := PLACE_XZ.y
	var why := _blocked(x, z)
	floor_y = _floor(x, z)
	if why == "" and not _floor_ok(floor_y):
		why = "floor %.2f" % floor_y
	if why == "":
		why = _flat_enough(x, z, floor_y)
	if why != "":
		skipped.append({"name": "shell", "pos": Vector3(x, floor_y, z), "why": why})
		print("GORDO skipped ", skipped)
		return
	var ps := load(DIR + "general-store-a2187a.glb") as PackedScene
	if ps == null:
		skipped.append({"name": "shell", "pos": Vector3(x, floor_y, z), "why": "missing general store"})
		return
	shell = ps.instantiate() as Node3D
	shell.name = "Shell"
	shell.position = Vector3(x, floor_y, z)
	shell.rotation.y = deg_to_rad(ROT_DEG)
	add_child(shell)
	_archive(shell)
	_open_doors(shell)
	_no_shadow(shell)
	_fascia(shell)
	_chalkboard(shell)
	_counters(shell)
	_shelves(shell)
	_jars(shell)
	_posters(shell)
	_lamp(shell)
	_ink(shell)
	placed.append({"name": "shell", "pos": Vector3(x, floor_y, z), "rot": ROT_DEG, "jars": jar_count})
	print("GORDO placed ", placed, " sign=", sign_text)

func _floor(x: float, z: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 40.0, z), Vector3(x, -8.0, z))
	var h := world.get_world_3d().direct_space_state.intersect_ray(q)
	return h.position.y if h else NAN

func _floor_ok(y: float) -> bool:
	return not is_nan(y) and y > -0.35 and y < 1.6

func _blocked(x: float, z: float) -> String:
	if x > STAGE_MIN.x and x < STAGE_MAX.x and z > STAGE_MIN.y and z < STAGE_MAX.y:
		return "stage lock"
	# Footprint, not just the centre: pier mouths and the stage stay clear.
	for c in _corners(x, z):
		if c.x > STAGE_MIN.x and c.x < STAGE_MAX.x and c.y > STAGE_MIN.y and c.y < STAGE_MAX.y:
			return "stage lock"
		var k := GHPropDressing.in_keep_out(c.x, c.y)
		if k != "":
			return k
		if c.y < 16.0 and c.y > -46.0 and absf(c.x) < GHPropDressing.PIER_WALK:
			return "pier walk line"
		if absf(c.x + 12.0) < 1.6 and c.y < 4.5:
			return "middle pier"
		if absf(c.x + 35.0) < 2.6 and c.y < 4.5:
			return "building pier"
	return ""

func _corners(x: float, z: float) -> Array[Vector2]:
	# Rot 180: local ±x stays ±x, local ±z flips. Half extents are symmetric, so the
	# world footprint is still x±3, z±4 around the centre.
	return [
		Vector2(x - HALF.x, z - HALF.y), Vector2(x + HALF.x, z - HALF.y),
		Vector2(x - HALF.x, z + HALF.y), Vector2(x + HALF.x, z + HALF.y),
	]

func _flat_enough(x: float, z: float, y: float) -> String:
	for c in _corners(x, z):
		var fy := _floor(c.x, c.y)
		if not _floor_ok(fy):
			return "corner floor %.2f at (%.1f, %.1f)" % [fy, c.x, c.y]
		if absf(fy - y) > 0.55:
			return "slope %.2f at (%.1f, %.1f)" % [fy - y, c.x, c.y]
	return ""

func _open_doors(root: Node) -> void:
	var dl := root.find_child("door-l", true, false) as Node3D
	var dr := root.find_child("door-r", true, false) as Node3D
	if dl:
		dl.rotation.y = deg_to_rad(-58.0)
	if dr:
		dr.rotation.y = deg_to_rad(58.0)

func _no_shadow(root: Node) -> void:
	for gi in root.find_children("*", "GeometryInstance3D", true, false):
		(gi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _archive(root: Node) -> void:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
		if mesh == null:
			continue
		var baked := ArrayMesh.new()
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			if cols.size() > 0:
				var out := PackedColorArray()
				out.resize(cols.size())
				for i in cols.size():
					out[i] = _archive_color(cols[i])
				arrays[Mesh.ARRAY_COLOR] = out
			baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, mesh.surface_get_format(s))
			baked.surface_set_material(s, mesh.surface_get_material(s))
		GHPropDressing._vc_albedo(baked)
		(mi as MeshInstance3D).mesh = baked

static func _archive_color(c: Color) -> Color:
	if c.r > 0.18 and c.g < 0.08 and c.b < 0.08:
		return c.lerp(Color(0.16, 0.12, 0.11), 0.55)
	if c.r > 0.72 and c.g > 0.68:
		return c.lerp(Color(0.50, 0.48, 0.46), 0.48)
	if c.g > c.r + 0.04 and c.b > c.r:
		return c.lerp(Color(0.18, 0.24, 0.27), 0.45)
	return c.lerp(Color(0.28, 0.26, 0.25), 0.22)

func _fascia(root: Node3D) -> void:
	var board := _card("FasciaSign", Vector2(4.72, 0.64), Color(0.10, 0.12, 0.15))
	board.position = Vector3(0.0, 4.18, 2.07)
	root.add_child(board)
	_line(board, "GREAT GORDO'S", 0.18, 0.0032, 40, Color(0.78, 0.70, 0.52))
	_line(board, "SWEET EMPORIUM", 0.00, 0.0046, 58, Color(0.90, 0.82, 0.62))
	_line(board, "EST. 1889", -0.20, 0.0028, 32, Color(0.72, 0.68, 0.58))
	sign_text = "GREAT GORDO'S SWEET EMPORIUM EST. 1889"

func _chalkboard(root: Node3D) -> void:
	var board := _card("ChalkBoard", Vector2(0.72, 0.96), Color(0.09, 0.11, 0.11))
	board.position = Vector3(2.15, 0.95, 3.25)
	root.add_child(board)
	var post := MeshInstance3D.new()
	post.name = "ChalkPost"
	var box := BoxMesh.new()
	box.size = Vector3(0.06, 0.95, 0.06)
	post.mesh = box
	post.position = Vector3(0.0, -0.55, -0.02)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.22, 0.16, 0.11)
	wood.roughness = 0.9
	post.material_override = wood
	board.add_child(post)
	_line(board, "Observational Sweets", 0.32, 0.0023, 40, Color(0.80, 0.78, 0.70))
	_line(board, "Eat nothing you\ncannot name.", 0.02, 0.0021, 32, Color(0.74, 0.76, 0.70))
	_line(board, "They notice\nthe unnamed.", -0.30, 0.0021, 32, Color(0.70, 0.74, 0.72))

func _posters(root: Node3D) -> void:
	for i in POSTERS.size():
		var row: Array = POSTERS[i]
		var card := _card("Poster_%d" % i, Vector2(0.70, 0.92), Color(0.14, 0.11, 0.10))
		card.position = Vector3(-1.76 + i * 0.88, 2.05, -3.02)
		root.add_child(card)
		_line(card, String(row[0]), 0.12, 0.0024, 36, Color(0.82, 0.74, 0.58))
		_line(card, String(row[1]), -0.28, 0.0016, 28, Color(0.70, 0.66, 0.58))

func _counters(root: Node3D) -> void:
	var ps := load(DIR + "bar-counter-run-ab3b08.glb") as PackedScene
	if ps == null:
		skipped.append({"name": "counter", "why": "missing bar counter"})
		return
	for i in 2:
		var c := ps.instantiate() as Node3D
		c.name = "Counter_%d" % i
		c.position = Vector3(-1.02 + i * 2.04, 0.0, 0.12)
		var glasses := c.find_child("dressing", true, false) as Node3D
		if glasses:
			glasses.visible = false
		root.add_child(c)
		_archive(c)
		_no_shadow(c)

func _shelves(root: Node3D) -> void:
	var ps := load(DIR + "back-bar-shelf-and-f5f279.glb") as PackedScene
	if ps == null:
		skipped.append({"name": "shelf", "why": "missing back bar"})
		return
	for i in 2:
		var s := ps.instantiate() as Node3D
		s.name = "Shelf_%d" % i
		s.position = Vector3(-1.02 + i * 2.04, 0.0, -3.52)
		root.add_child(s)
		_archive(s)
		_paint_stock(s)
		_no_shadow(s)

func _paint_stock(root: Node) -> void:
	var stock := root.find_child("stock", true, false)
	if stock == null:
		return
	for mi in stock.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh as ArrayMesh
		if mesh == null:
			continue
		var baked := ArrayMesh.new()
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if cols.size() == verts.size():
				var out := PackedColorArray()
				out.resize(cols.size())
				for i in cols.size():
					var p: Vector3 = verts[i]
					var pick := SWEETS[abs(int(p.x * 7.0 + p.y * 3.0)) % SWEETS.size()]
					out[i] = cols[i].lerp(pick, 0.72)
				arrays[Mesh.ARRAY_COLOR] = out
			baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, mesh.surface_get_format(s))
			baked.surface_set_material(s, mesh.surface_get_material(s))
		GHPropDressing._vc_albedo(baked)
		(mi as MeshInstance3D).mesh = baked

func _jars(root: Node3D) -> void:
	var meshes: Array[ArrayMesh] = []
	for sweet in SWEETS:
		meshes.append(_jar_mesh(sweet))
	var holders: Array[MultiMeshInstance3D] = []
	for i in meshes.size():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[i]
		mm.instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Jars_%d" % i
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mmi)
		holders.append(mmi)
	var spots: Array[Transform3D] = []
	var yaw := [8.0, -22.0, 36.0, -8.0, 18.0, -40.0, 4.0, 28.0, -14.0]
	for row_z in [0.30, 0.02]:
		for k in 9:
			var px := -1.68 + k * 0.42
			spots.append(_jar_xf(Vector3(px, 1.16, row_z), yaw[k % yaw.size()]))
	for k in 8:
		spots.append(_jar_xf(Vector3(-1.55 + k * 0.44, 1.40, -2.85), yaw[(k + 2) % yaw.size()]))
	for side in [-1.0, 1.0]:
		for k in 3:
			spots.append(_jar_xf(Vector3(side * (1.15 + k * 0.42), 0.98, 1.58), yaw[(k + 4) % yaw.size()]))
	for i in SWEETS.size():
		var mine: Array[Transform3D] = []
		for s in spots.size():
			if s % SWEETS.size() == i:
				mine.append(spots[s])
		var mm := holders[i].multimesh
		mm.instance_count = mine.size()
		for j in mine.size():
			mm.set_instance_transform(j, mine[j])
		jar_count += mine.size()
	_plinth(root, Vector3(-1.7, 0.90, 1.58), Vector3(1.35, 0.08, 0.32))
	_plinth(root, Vector3(1.7, 0.90, 1.58), Vector3(1.35, 0.08, 0.32))
	_plinth(root, Vector3(0.0, 1.32, -2.85), Vector3(3.7, 0.05, 0.30))

func _jar_xf(pos: Vector3, yaw_deg: float) -> Transform3D:
	var b := Basis.from_euler(Vector3(0.0, deg_to_rad(yaw_deg), 0.0)).scaled(Vector3.ONE * JAR_SCALE)
	return Transform3D(b, pos)

func _jar_mesh(sweet: Color) -> ArrayMesh:
	var ps := load(DIR + "potion-bottle-099ad7.glb") as PackedScene
	var root := ps.instantiate()
	var baked := ArrayMesh.new()
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var src := (mi as MeshInstance3D).mesh as ArrayMesh
		if src == null:
			continue
		var xf := GHPropDressing._rel(root, mi)
		var tint := String(mi.name) in ["glass-vessel", "liquid"]
		for s in src.get_surface_count():
			var arrays: Array = src.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var moved := PackedVector3Array()
			moved.resize(verts.size())
			for i in verts.size():
				moved[i] = xf * verts[i]
			arrays[Mesh.ARRAY_VERTEX] = moved
			if arrays[Mesh.ARRAY_NORMAL] != null:
				var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
				var nn := PackedVector3Array()
				nn.resize(norms.size())
				for i in norms.size():
					nn[i] = (xf.basis * norms[i]).normalized()
				arrays[Mesh.ARRAY_NORMAL] = nn
			var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			if tint and cols.size() == verts.size():
				var out := PackedColorArray()
				out.resize(cols.size())
				for i in cols.size():
					out[i] = cols[i].lerp(sweet, 0.84)
				arrays[Mesh.ARRAY_COLOR] = out
			baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, src.surface_get_format(s))
			baked.surface_set_material(baked.get_surface_count() - 1, src.surface_get_material(s))
	root.free()
	GHPropDressing._vc_albedo(baked)
	return baked

func _plinth(root: Node3D, pos: Vector3, size: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Plinth"
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.18, 0.13)
	mat.roughness = 0.92
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)

func _lamp(root: Node3D) -> void:
	var lamp := OmniLight3D.new()
	lamp.name = "InteriorHoney"
	lamp.position = Vector3(0.0, 2.35, -0.4)
	lamp.light_color = Color(0.93, 0.62, 0.36)
	lamp.light_energy = 0.55
	lamp.omni_range = 6.2
	lamp.shadow_enabled = false
	root.add_child(lamp)

func _card(node_name: String, size: Vector2, albedo: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = 0.94
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _line(parent: Node3D, text: String, y: float, pixel: float, size: int, color: Color) -> void:
	var label := Label3D.new()
	label.name = "Letter"
	label.text = text
	label.font = FONT
	label.font_size = size
	label.pixel_size = pixel
	label.modulate = color
	label.outline_size = 6
	label.outline_modulate = Color(0.05, 0.04, 0.04, 0.9)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector3(0.0, y, 0.012)
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(label)

func _ink(root: Node) -> void:
	var sample: ShaderMaterial = null
	for mi in world.main.find_children("*", "MeshInstance3D", true, false):
		var ov := (mi as MeshInstance3D).material_overlay
		if ov is ShaderMaterial and String((ov as ShaderMaterial).resource_name) == "GH_Crosshatch":
			sample = ov
			break
	if sample == null:
		return
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var n := String(mi.name)
		if n.contains("Sign") or n.contains("Poster") or n.contains("Chalk") or n.contains("Letter") or n.contains("Jar"):
			continue
		(mi as MeshInstance3D).material_overlay = sample
