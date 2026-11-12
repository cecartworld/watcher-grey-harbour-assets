class_name GHLookoutSeedDressing
extends Node3D
## Art only, parented to ArthurSeedDressingAnchor. A shallow weathered tin seed
## dish, a light birdseed scatter, a short wooden perch beside the lookout
## crow's rest, and a few fallen feathers. No feeding, kinship, inventory, or
## hotspot changes. Does not edit wildlife_dressing.gd, the crow, the landscape,
## water, the piers, or the Eighth Channel stage.
##
## The anchor already sits on the Lookout floor at yaw 170 (seaward). Local +Z
## points toward the crow rest (PR #12 home, about 0.62 m from the anchor).
## The dish and scatter stay >= 0.50 m off that glide. The perch is the landing
## stub just beside the rest: the placement note treats P0 as the perch stop.

const FEATHER_SCENE := "res://assets/props/polyfork_wildlife/fallen-bird-feather-ffbc11.glb"
const FEATHER_FILE := "fallen-bird-feather-ffbc11.glb"
const FEATHER_LEN := 0.14
## Local metres added to the crow rest: aside, and a little back toward the dish.
const REST_NUDGE := Vector2(-0.16, -0.05)
## Noon ambient is bright and the player looks down on the top faces, so these
## albedos are pulled down until the still reads in the archive range:
## driftwood about #5b5348–#6b6257, dull tin about #6e6a62. Specular stays off.
const TIN := Color("#333232")
const TIN_RIM := Color("#2e2d2b")
const BED := Color("#1a1816")
const RUST := Color("#5c341c")
const WOOD := Color("#2e2a25")
const WOOD_CAP := Color("#201c18")
const GUANO := Color("#4a4842")
const SEED := Color("#6a5634")
const HUSK := Color("#4a3e30")
const INK := Color("#121110")

## In the tin (y above the bed) then on the boards around it. Local +Z is seaward;
## none of these step far enough that way to enter the 0.50 m glide keep-out.
const SEED_AT := [
	Vector3(0.020, 0.022, 0.010),
	Vector3(-0.025, 0.021, 0.015),
	Vector3(0.010, 0.023, -0.020),
	Vector3(-0.015, 0.022, -0.018),
	Vector3(0.125, 0.007, 0.020),
	Vector3(-0.120, 0.007, 0.040),
	Vector3(0.115, 0.007, 0.055),
	Vector3(-0.125, 0.007, 0.020),
	Vector3(0.080, 0.007, -0.110),
	Vector3(-0.040, 0.007, -0.125),
]
const HUSK_AT := [
	Vector3(0.145, 0.005, -0.020),
	Vector3(-0.135, 0.005, -0.040),
	Vector3(0.050, 0.005, -0.140),
	Vector3(0.100, 0.005, -0.090),
	Vector3(-0.020, 0.005, -0.145),
]
const FEATHER_AT := [
	Vector2(0.12, -0.05),
	Vector2(-0.11, -0.07),
	Vector2(0.02, -0.13),
]

var pieces: Array = []

static func attach(w: Node3D) -> GHLookoutSeedDressing:
	var feed: Node = w.main.get_node_or_null("LookoutCrowFeeding")
	if feed == null:
		feed = GHLookoutCrowFeeding.attach(w)
	var anchor: Node3D = feed.get_node(GHLookoutCrowFeeding.ANCHOR_NAME)
	var existing := anchor.get_node_or_null("SeedDressing")
	if existing is GHLookoutSeedDressing:
		return existing
	var n := GHLookoutSeedDressing.new()
	n.name = "SeedDressing"
	anchor.add_child(n)
	n._build()
	return n

func _build() -> void:
	_dish()
	_scatter()
	_perch()
	_feathers()

func _mat(c: Color, rough := 0.94) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.0
	m.metallic_specular = 0.02
	m.roughness = rough
	return m

func _add_mesh(parent: Node, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, node_name := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if node_name != "":
		mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi

func _cyl(top_r: float, bot_r: float, h: float, seg: int) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return m

func _mark(id: String, kind: String, at: Vector3) -> void:
	pieces.append({"id": id, "kind": kind, "pos": at})

func _floor_delta(local_xz: Vector2) -> float:
	var w := to_global(Vector3(local_xz.x, 0.0, local_xz.y))
	var q := PhysicsRayQueryParameters3D.create(Vector3(w.x, w.y + 3.0, w.z), Vector3(w.x, w.y - 3.0, w.z))
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return 0.0
	return float(hit.position.y) - global_position.y

func _dish() -> void:
	var g := Node3D.new()
	g.name = "SeedTin"
	# Beaten oval, not a fresh round pan.
	g.scale = Vector3(1.08, 1.0, 0.9)
	g.rotation_degrees.y = 16.0
	add_child(g)
	var tin := _mat(TIN, 0.9)
	var rim_m := _mat(TIN_RIM, 0.92)
	var bed_m := _mat(BED, 0.96)
	var base := _cyl(0.096, 0.090, 0.012, 8)
	_add_mesh(g, base, tin, Vector3(0, 0.006, 0), Vector3.ZERO, "SeedDish")
	var bed := _cyl(0.078, 0.078, 0.004, 8)
	_add_mesh(g, bed, bed_m, Vector3(0, 0.014, 0), Vector3.ZERO, "SeedDishBed")
	var rim := TorusMesh.new()
	rim.outer_radius = 0.102
	rim.inner_radius = 0.009
	rim.rings = 8
	rim.ring_segments = 5
	_add_mesh(g, rim, rim_m, Vector3(0, 0.016, 0), Vector3.ZERO, "SeedDishRim")
	var rust := _mat(RUST, 0.93)
	var speck := BoxMesh.new()
	speck.size = Vector3(0.016, 0.005, 0.011)
	var angles := [28.0, 126.0, 214.0, 308.0]
	for i in angles.size():
		var a := deg_to_rad(angles[i])
		var p := Vector3(cos(a) * 0.098, 0.02, sin(a) * 0.09)
		_add_mesh(g, speck, rust, p, Vector3(0, angles[i], 0), "SeedDishRust%d" % i)
	_mark("dish", "dish", global_position)

func _scatter() -> void:
	_bits("SeedScatter", SEED_AT, Vector3(0.012, 0.004, 0.007), _mat(SEED, 0.94))
	_bits("SeedHusks", HUSK_AT, Vector3(0.016, 0.003, 0.009), _mat(HUSK, 0.96))

func _bits(node_name: String, at: Array, size: Vector3, mat: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = box
	mm.instance_count = at.size()
	for i in at.size():
		var p: Vector3 = at[i]
		var yaw := deg_to_rad(float(i * 47 + 13))
		var tilt := deg_to_rad(float((i % 5) - 2) * 8.0)
		var b := Basis.from_euler(Vector3(tilt, yaw, tilt * 0.35))
		mm.set_instance_transform(i, Transform3D(b, p))
		_mark(node_name + "_%d" % i, "scatter", to_global(p))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)

func _perch() -> void:
	var rest := to_local(Vector3(GHLookoutCrowFeeding.LOOP_HOME.x, global_position.y, GHLookoutCrowFeeding.LOOP_HOME.y))
	var xz := Vector2(rest.x, rest.z) + REST_NUDGE
	var y := _floor_delta(xz)
	var holder := Node3D.new()
	holder.name = "CrowPerch"
	holder.position = Vector3(xz.x, y, xz.y)
	add_child(holder)
	var post := _cyl(0.024, 0.034, 0.32, 6)
	var mi := _add_mesh(holder, post, _mat(WOOD, 0.98), Vector3(0, 0.16, 0), Vector3(3.5, 8.0, -2.0), "PerchPost")
	var cap := BoxMesh.new()
	cap.size = Vector3(0.086, 0.016, 0.042)
	var cap_mi := _add_mesh(mi, cap, _mat(WOOD_CAP, 0.98), Vector3(0.0, 0.168, 0.012), Vector3(0, 18, 0), "PerchCap")
	var streak := BoxMesh.new()
	streak.size = Vector3(0.032, 0.003, 0.009)
	_add_mesh(cap_mi, streak, _mat(GUANO, 0.97), Vector3(0.012, 0.009, 0.002), Vector3(0, 22, 0), "PerchGuano")
	var splinter := BoxMesh.new()
	splinter.size = Vector3(0.09, 0.012, 0.016)
	_add_mesh(holder, splinter, _mat(WOOD, 0.98), Vector3(0.05, 0.008, -0.04), Vector3(0, 36, 78), "PerchSplinter")
	_mark("perch", "perch", holder.global_position)

func _feathers() -> void:
	var kit := _feather_kit()
	var root := Node3D.new()
	root.name = "FallenFeathers"
	add_child(root)
	var use_mesh: bool = not kit.is_empty()
	set_meta("feather_source", FEATHER_FILE if use_mesh else "primitive")
	var ink := _mat(INK, 0.94)
	for i in FEATHER_AT.size():
		var spot: Vector2 = FEATHER_AT[i]
		var y := _floor_delta(spot)
		var holder := Node3D.new()
		holder.name = "Feather_%d" % i
		root.add_child(holder)
		if use_mesh:
			_place_feather_mesh(holder, kit, spot, y, deg_to_rad(-36.0 + float(i) * 74.0), ink)
		else:
			_place_feather_primitive(holder, spot, y, deg_to_rad(-36.0 + float(i) * 74.0), ink)
		_mark(holder.name, "feather", to_global(Vector3(spot.x, y, spot.y)))

func _feather_kit() -> Dictionary:
	if not ResourceLoader.exists(FEATHER_SCENE):
		return {}
	var ps := load(FEATHER_SCENE) as PackedScene
	if ps == null:
		return {}
	var scn := ps.instantiate()
	var parts: Array = []
	var ab := AABB()
	var got := false
	var meshes: Array = []
	if scn is MeshInstance3D and (scn as MeshInstance3D).mesh:
		meshes.append(scn)
	meshes.append_array(scn.find_children("*", "MeshInstance3D", true, false))
	for mi in meshes:
		if (mi as MeshInstance3D).mesh == null:
			continue
		var rel := GHPropDressing._rel(scn, mi)
		var a: AABB = rel * (mi as MeshInstance3D).mesh.get_aabb()
		ab = a if not got else ab.merge(a)
		got = true
		parts.append([(mi as MeshInstance3D).mesh, rel])
	scn.free()
	if not got:
		return {}
	return {"parts": parts, "aabb": ab}

func _lay_basis(size: Vector3, yaw: float) -> Basis:
	var thin := 0
	var axes := [size.x, size.y, size.z]
	if axes[1] < axes[thin]:
		thin = 1
	if axes[2] < axes[thin]:
		thin = 2
	var flat := Basis.IDENTITY
	if thin == 0:
		flat = Basis.from_euler(Vector3(0, 0, PI * 0.5))
	elif thin == 2:
		flat = Basis.from_euler(Vector3(-PI * 0.5, 0, 0))
	var long := 0.001
	for i in 3:
		if i != thin:
			long = maxf(long, axes[i])
	var s := FEATHER_LEN / long
	return Basis.from_euler(Vector3(0, yaw, 0)) * flat.scaled(Vector3.ONE * s)

func _place_feather_mesh(holder: Node3D, kit: Dictionary, spot: Vector2, floor_y: float, yaw: float, mat: Material) -> void:
	var ab: AABB = kit.aabb
	var b := _lay_basis(ab.size, yaw)
	var min_y := INF
	var c := ab.position
	var s := ab.size
	for ix in 2:
		for iy in 2:
			for iz in 2:
				var corner := b * Vector3(c.x + s.x * ix, c.y + s.y * iy, c.z + s.z * iz)
				min_y = minf(min_y, corner.y)
	var center := b * ab.get_center()
	holder.transform = Transform3D(b, Vector3(spot.x - center.x, floor_y + 0.004 - min_y, spot.y - center.z))
	for p in kit.parts:
		var mi := MeshInstance3D.new()
		mi.mesh = p[0]
		mi.transform = p[1]
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mi)

func _place_feather_primitive(holder: Node3D, spot: Vector2, floor_y: float, yaw: float, mat: Material) -> void:
	holder.position = Vector3(spot.x, floor_y, spot.y)
	holder.rotation.y = yaw
	var vane := BoxMesh.new()
	vane.size = Vector3(0.11, 0.004, 0.026)
	_add_mesh(holder, vane, mat, Vector3(0.01, 0.004, 0))
	var quill := BoxMesh.new()
	quill.size = Vector3(0.13, 0.003, 0.008)
	_add_mesh(holder, quill, mat, Vector3(0, 0.005, 0))
