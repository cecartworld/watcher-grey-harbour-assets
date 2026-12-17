class_name GHWaterloggedJournal
extends Node3D
## P1.01 waterlogged journal. Replaces the brown beach BoxMesh. The caller owns the
## world position (Brautigan moves it to the Library ladder); this only builds the prop.

const COVER := Color(0.28, 0.18, 0.12)
const COVER_DARK := Color(0.13, 0.09, 0.07)
const PAGE := Color(0.46, 0.42, 0.34)
const PAGE_WET := Color(0.30, 0.32, 0.27)
const KELP := Color(0.14, 0.24, 0.15)
const SAND := Color(0.50, 0.42, 0.28)

static func place(parent: Node, at: Vector3, rot_deg: Vector3) -> GHWaterloggedJournal:
	var n := GHWaterloggedJournal.new()
	n.name = "WaterloggedJournal"
	parent.add_child(n)
	n.position = at
	n.rotation_degrees = rot_deg
	n._build()
	return n

func _mat(c: Color, rough := 0.94) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = 0.0
	return m

func _add(mesh: Mesh, pos: Vector3, rot: Vector3, c: Color, rough := 0.94) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(c, rough)
	mi.position = pos
	mi.rotation_degrees = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _box(size: Vector3, pos: Vector3, rot: Vector3, c: Color, rough := 0.94) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _add(b, pos, rot, c, rough)

func _build() -> void:
	# Swollen cover, same footprint as the old lump (0.22 x 0.05 x 0.30), tilted by the caller.
	_box(Vector3(0.22, 0.012, 0.30), Vector3(0, 0.006, 0), Vector3.ZERO, COVER_DARK, 0.97)
	_box(Vector3(0.018, 0.058, 0.30), Vector3(-0.108, 0.03, 0), Vector3.ZERO, COVER_DARK, 0.98)
	var lid := _box(Vector3(0.216, 0.01, 0.292), Vector3(0.01, 0.062, 0.012), Vector3(-26, 3, 2), COVER, 0.9)
	lid.name = "Cover"
	# Salt-scoured patch and a darker tide stain on the leather.
	_box(Vector3(0.07, 0.004, 0.09), Vector3(0.04, 0.07, 0.06), Vector3(-26, 8, 4), Color(0.40, 0.34, 0.26), 1.0)
	_box(Vector3(0.09, 0.004, 0.11), Vector3(-0.02, 0.012, 0.08), Vector3(4, -6, 0), Color(0.18, 0.13, 0.10), 1.0)
	# Soggy pages, fanned off the spine and cockled.
	for i in 8:
		var t := float(i)
		var ang := -4.0 + t * 3.4
		var y := 0.016 + t * 0.0055
		var stain := PAGE.lerp(PAGE_WET, 0.15 * float(i % 4))
		if i == 3 or i == 6:
			stain = stain.lerp(Color(0.30, 0.33, 0.30), 0.35)
		var page := _box(Vector3(0.196, 0.0035, 0.268), Vector3(0.012, y, 0.006 * t - 0.01), Vector3(ang, (t - 3.5) * 1.4, sin(t) * 1.6), stain, 0.72)
		page.name = "Page%d" % i
	# Kelp fronds and a sand crust along the edge that sits in the shingle.
	_box(Vector3(0.022, 0.008, 0.22), Vector3(0.05, 0.045, 0.1), Vector3(22, 48, 58), KELP, 0.88)
	_box(Vector3(0.016, 0.006, 0.16), Vector3(-0.03, 0.03, 0.11), Vector3(-20, -16, 44), KELP.darkened(0.12), 0.9)
	_box(Vector3(0.024, 0.006, 0.12), Vector3(0.06, 0.02, 0.02), Vector3(36, 18, -28), KELP.lightened(0.05), 0.86)
	for i in 6:
		var sp := SphereMesh.new()
		sp.radius = 0.016 + float(i % 3) * 0.006
		sp.height = sp.radius * 1.35
		sp.radial_segments = 6
		sp.rings = 3
		var px := -0.06 + float(i) * 0.028
		_add(sp, Vector3(px, 0.012, 0.1 + float(i % 2) * 0.02), Vector3(20, float(i) * 15.0, 0), SAND.lerp(Color(0.34, 0.30, 0.24), float(i) / 6.0), 1.0)
