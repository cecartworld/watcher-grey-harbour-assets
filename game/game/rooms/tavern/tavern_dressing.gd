class_name GHTavernDressing
extends RefCounted
## CEC 16 Oct: exactly 5 patrons drinking and telling stories + a bartender behind the bar, and an old Victrola
## on a stand in a corner with a stack of records beside it. Runtime only (Ops' INT_TAVERN v4 GLB untouched).
## Stairs (x 3.97..4.9, z 38.15..41.84) and the stranger spot (step 3) stay clear: the Victrola is in the
## north-west corner.

const BARTENDER := "Peg"                                  # behind the bar (Wipe/Talk clips)
const PATRONS := ["Hook", "OldJory", "Silas", "Ned", "Barnaby"]   # Laugh/Talk, Drink/Talk, Cards/Talk, Talk/Laugh, Toast/Drink
const LEFT_OUT := ["DozyDan"]                             # asleep, not drinking or telling stories
const VICTROLA_POS := Vector3(-4.5, 0.0, 40.75)          # room coords, west wall by the NW corner (clear of the back door)
const RECORDS_POS := Vector3(-4.55, 0.0, 40.2)

static func apply(interior: Node3D) -> Node3D:
	for k in LEFT_OUT:
		if interior.patrons.has(k): interior.patrons[k]["node"].visible = false
	var v := _victrola()
	interior.add_child(v)
	v.position = VICTROLA_POS
	v.rotation_degrees.y = 90.0           # horn toward the room (east)
	var r := _records()
	interior.add_child(r)
	r.position = RECORDS_POS
	return v

static func _mat(c: Color, rough := 0.85, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rough; m.metallic = metal
	return m

static func _mi(mesh: Mesh, m: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; mi.position = pos
	mi.rotation_degrees = rot
	return mi

static func _victrola() -> Node3D:
	var root := Node3D.new(); root.name = "Victrola"
	var wood := _mat(Color("#5a4030")); var dark := _mat(Color("#1d1814")); var brass := _mat(Color("#b0945a"), 0.45, 0.5)
	var b := BoxMesh.new(); b.size = Vector3(0.55, 0.62, 0.45)          # stand (cabinet on legs)
	root.add_child(_mi(b, wood, Vector3(0, 0.45, 0)))
	for x in [-0.24, 0.24]:
		for z in [-0.19, 0.19]:
			var leg := CylinderMesh.new(); leg.top_radius = 0.025; leg.bottom_radius = 0.02; leg.height = 0.14
			root.add_child(_mi(leg, dark, Vector3(x, 0.07, z)))
	var box := BoxMesh.new(); box.size = Vector3(0.42, 0.16, 0.38)     # the gramophone case
	root.add_child(_mi(box, wood, Vector3(0, 0.84, 0)))
	var plat := CylinderMesh.new(); plat.top_radius = 0.15; plat.bottom_radius = 0.15; plat.height = 0.015
	root.add_child(_mi(plat, dark, Vector3(0, 0.93, 0)))                 # turntable + record
	var arm := BoxMesh.new(); arm.size = Vector3(0.02, 0.02, 0.2)     # tone arm resting on the record
	root.add_child(_mi(arm, brass, Vector3(0.12, 0.95, 0.02), Vector3(0, 25, 0)))
	# CEC 16 Oct cleanup: the neck now rises from the back of the case and the horn joins it, flaring out over the
	# record toward the room (it used to float, opening upward, detached from a neck that leant into the wall)
	var neck := CylinderMesh.new(); neck.top_radius = 0.028; neck.bottom_radius = 0.035; neck.height = 0.3
	root.add_child(_mi(neck, brass, Vector3(0.0, 1.07, -0.15)))
	var elbow := SphereMesh.new(); elbow.radius = 0.045; elbow.height = 0.09
	root.add_child(_mi(elbow, brass, Vector3(0.0, 1.22, -0.15)))
	var horn := CylinderMesh.new(); horn.top_radius = 0.26; horn.bottom_radius = 0.035; horn.height = 0.5
	horn.radial_segments = 16; horn.cap_top = false; horn.cap_bottom = false
	var hm := _mat(Color("#9a7f4e"), 0.5, 0.45); hm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var hp := Vector3(0.0, 1.22, -0.15) + Vector3(0, cos(deg_to_rad(70.0)), sin(deg_to_rad(70.0))) * 0.25
	root.add_child(_mi(horn, hm, hp, Vector3(70, 0, 0)))   # bell toward local +Z (the room)
	return root

static func _records() -> Node3D:
	var root := Node3D.new(); root.name = "RecordStack"
	# cleanup: the sleeves sat loose on the floorboards (read as a stray slab); they now stack on a low record crate
	var crate := BoxMesh.new(); crate.size = Vector3(0.36, 0.3, 0.36)
	root.add_child(_mi(crate, _mat(Color("#4a3628")), Vector3(0, 0.15, 0)))
	var sleeve := [Color("#4b3f33"), Color("#2f3438"), Color("#5a4a3a"), Color("#3a3029")]
	for i in 9:
		var b := BoxMesh.new(); b.size = Vector3(0.31, 0.012, 0.31)
		root.add_child(_mi(b, _mat(sleeve[i % 4]), Vector3(0.004 * ((i * 7) % 3 - 1), 0.306 + i * 0.013, 0), Vector3(0, float((i * 37) % 13) - 6.0, 0)))
	return root
