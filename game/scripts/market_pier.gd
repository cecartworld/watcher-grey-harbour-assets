extends Node3D
## Round 3: the Market pier. A plank branch off the east side of the main pier (x 1.39 -> 13.7, z 2.7..9.3, deck
## top y = 0 like the pier), on piles, with a timber hand-rail. Seven merchant booths line a 3.6 m aisle: plank
## counters, back shelves and striped canvas canopies with scalloped valances (1880s-1910s market style), each with
## a dark plank name board lettered in gold (Crimson Text Bold, SIL OFL 1.1) and a hanging iron lantern.
## Goods are strange Grey Harbour things: specimen jars, odd shells, lanterns, Groten coins, the Pier Market
## witches' charms (herbs, candles, bones; v6, CEC: Salvoltar and his crystal ball belong to the Grey Harbour Arcade
## only, so he has no booth here), Selkie and Sirena curios, and bottled fog.
## Time of day (scripts/day_night.gd): goods are out in the morning and at noon; at twilight they are half packed
## away and the lanterns are lit; after dark the counters are bare and only the lanterns burn.
## All geometry is boxes, cylinders and spheres merged into a few meshes (one draw per colour), so it is cheap on mobile.
## main.gd calls build(harbour) and splits the pier's east rail collider at the junction.

const X0 := 1.39            # main pier east deck edge
const X1 := 13.7            # far end (v5: was 14.2; now 0.41 m clear of Ops' PIER_SLOT_E1, x 14.11..16.89)
const Z0 := 2.7
const Z1 := 9.3
const ZC := 6.0
const GAP_Z0 := 2.75        # rope rail removed between these z on the pier's east side
const GAP_Z1 := 9.25
const FONT_PATH := "res://assets/fonts/CrimsonText-Bold.ttf"

## Godot coordinates [cx, cy, cz, sx, sy, sz] for the music zone (see NOTES.md; sent to Cornelius)
const ZONE_BOUNDS := [7.55, 2.0, 6.0, 12.3, 6.0, 6.6]   # v5 (was [7.8, 2.0, 6.0, 12.8, 6.0, 6.6])

var _groups := {}           # group -> {mat_key -> SurfaceTool}
var _mats := {}
var _lamps: Array[OmniLight3D] = []
var _glass_mat: StandardMaterial3D
var _nodes := {}
var _font: Font
var _booth_n := 0


func _m(key: String, c: Color, rough := 0.9, metal := 0.0, alpha := 1.0, emit := Color.BLACK, emit_e := 0.0) -> String:
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c.r, c.g, c.b, alpha)
		m.roughness = rough
		m.metallic = metal
		if alpha < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if emit_e > 0.0:
			m.emission_enabled = true
			m.emission = emit
			m.emission_energy_multiplier = emit_e
		_mats[key] = m
	return key


func _add(group: String, key: String, mesh: PrimitiveMesh, xf: Transform3D) -> void:
	if not _groups.has(group):
		_groups[group] = {}
	var g: Dictionary = _groups[group]
	if not g.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		g[key] = st
	(g[key] as SurfaceTool).append_from(mesh, 0, xf)


func _bx(group: String, key: String, size: Vector3, pos: Vector3, rot := Vector3.ZERO) -> void:
	var b := BoxMesh.new()
	b.size = size
	_add(group, key, b, Transform3D(Basis.from_euler(rot), pos))


func _cyl(group: String, key: String, r_top: float, r_bot: float, h: float, pos: Vector3, rot := Vector3.ZERO, seg := 10) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	_add(group, key, c, Transform3D(Basis.from_euler(rot), pos))


func _sph(group: String, key: String, r: float, pos: Vector3, scale := Vector3.ONE) -> void:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 10
	s.rings = 5
	_add(group, key, s, Transform3D(Basis.from_scale(scale), pos))


func _col(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	body.add_child(cs)
	add_child(body)
	body.position = center


func build(harbour: Node3D) -> void:
	_font = load(FONT_PATH) as Font
	_m("plank", Color(0.42, 0.35, 0.27))
	_m("plank2", Color(0.36, 0.3, 0.23))
	_m("timber", Color(0.26, 0.2, 0.15))
	_m("pile", Color(0.17, 0.15, 0.13))
	_m("iron", Color(0.08, 0.08, 0.085), 0.5, 0.6)
	_m("brass", Color(0.62, 0.48, 0.22), 0.45, 0.7)
	_m("cream", Color(0.83, 0.79, 0.68))
	_m("board", Color(0.11, 0.1, 0.09))
	_glass_mat = StandardMaterial3D.new()
	_glass_mat.albedo_color = Color(1.0, 0.62, 0.3)
	_glass_mat.emission_enabled = true
	_glass_mat.emission = Color(1.0, 0.5, 0.16)
	_glass_mat.emission_energy_multiplier = 0.4
	_mats["lampglass"] = _glass_mat
	_cut_rope(harbour)
	_deck()
	var specs := [
		# [x centre, side (+1 = south row facing north, -1 = north row facing south), canopy colour, name, goods]
		[4.0, 1, Color(0.47, 0.16, 0.13), "SPECIMEN JARS", "jars"],
		[7.6, 1, Color(0.18, 0.3, 0.24), "ODD SHELLS", "shells"],
		[11.2, 1, Color(0.17, 0.22, 0.34), "LAMPS & LANTERNS", "lanterns"],
		[4.0, -1, Color(0.55, 0.42, 0.16), "GROTEN EXCHANGE", "coins"],
		[7.6, -1, Color(0.3, 0.27, 0.2), "PIER WITCHES' CHARMS", "witches"],
		[11.2, -1, Color(0.23, 0.33, 0.36), "SELKIE & SIRENA CURIOS", "curios"],
	]
	for s in specs:
		_booth(s[0], s[1], s[2], s[3], s[4])
	_end_booth()
	_finish()
	print("[market_pier] built: %d booths, %d lanterns, zone %s" % [specs.size() + 1, _lamps.size(), str(ZONE_BOUNDS)])


## Remove the pier's east rope between the posts either side of the junction.
func _cut_rope(harbour: Node3D) -> void:
	var rope := harbour.find_child("GH_RopeRail", true, false) as MeshInstance3D
	if rope == null:
		return
	var src := rope.mesh
	var out := ArrayMesh.new()
	var xf := rope.global_transform
	var cut := 0
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			var drop := true
			for k in 3:
				var w: Vector3 = xf * verts[idx[t + k]]
				if not (w.x > 0.0 and w.z > GAP_Z0 and w.z < GAP_Z1):
					drop = false
			if drop:
				cut += 1
			else:
				keep.append_array([idx[t], idx[t + 1], idx[t + 2]])
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		out.surface_set_material(s, rope.get_active_material(s))
	rope.mesh = out
	print("[market_pier] rope triangles cut: ", cut)


func _deck() -> void:
	# planks run across the walk (along z), 0.24 m boards with a hairline gap, alternately a shade darker
	var x := X0 + 0.02
	var i := 0
	while x < X1 - 0.12:
		_bx("static", "plank" if i % 3 != 1 else "plank2", Vector3(0.24, 0.07, Z1 - Z0 - randf_range(0.0, 0.06)), Vector3(x + 0.12, -0.035, ZC + randf_range(-0.02, 0.02)))
		x += 0.27
		i += 1
	# stringers and piles
	for z in [Z0 + 0.1, Z1 - 0.1]:
		_bx("static", "timber", Vector3(X1 - X0, 0.24, 0.18), Vector3((X0 + X1) * 0.5, -0.19, z))
	for px in [2.6, 5.6, 8.6, 11.6, X1 - 0.15]:
		for z in [Z0 + 0.1, ZC, Z1 - 0.1]:
			_bx("static", "pile", Vector3(0.26, 3.4, 0.26), Vector3(px, -1.9, z), Vector3(0, randf_range(-0.2, 0.2), randf_range(-0.03, 0.03)))
		_bx("static", "timber", Vector3(0.18, 0.2, Z1 - Z0), Vector3(px, -0.2, ZC))
	# hand-rail: square posts, a top rail and a mid rail, along both sides and across the far end
	for z in [Z0 + 0.06, Z1 - 0.06]:
		var px := X0 + 0.25
		while px < X1:
			_bx("static", "timber", Vector3(0.1, 1.08, 0.1), Vector3(px, 0.54, z))
			px += 1.6
		_bx("static", "timber", Vector3(X1 - X0 - 0.2, 0.08, 0.11), Vector3((X0 + X1) * 0.5 + 0.1, 1.06, z))
		_bx("static", "timber", Vector3(X1 - X0 - 0.2, 0.06, 0.05), Vector3((X0 + X1) * 0.5 + 0.1, 0.55, z))
	for z in [Z0 + 0.06, ZC - 1.1, ZC + 1.1, Z1 - 0.06]:
		_bx("static", "timber", Vector3(0.1, 1.08, 0.1), Vector3(X1 - 0.06, 0.54, z))
	_bx("static", "timber", Vector3(0.11, 0.08, Z1 - Z0), Vector3(X1 - 0.06, 1.06, ZC))
	# a painted entrance arch board over the junction: GREY HARBOUR MARKET
	for z in [Z0 + 0.25, Z1 - 0.25]:
		_bx("static", "timber", Vector3(0.14, 3.1, 0.14), Vector3(X0 + 0.35, 1.55, z))
	_bx("static", "board", Vector3(0.06, 0.5, Z1 - Z0 - 0.3), Vector3(X0 + 0.35, 2.78, ZC))
	_bx("static", "timber", Vector3(0.12, 0.08, Z1 - Z0 - 0.2), Vector3(X0 + 0.35, 3.07, ZC))
	_label("GREY HARBOUR MARKET", Vector3(X0 + 0.39, 2.78, ZC), Vector3(1, 0, 0), Z1 - Z0 - 0.7, 0.38)
	_label("GREY HARBOUR MARKET", Vector3(X0 + 0.31, 2.78, ZC), Vector3(-1, 0, 0), Z1 - Z0 - 0.7, 0.38)
	# colliders: deck, both rails, far end, arch posts
	_col(Vector3((X0 + X1) * 0.5, -0.15, ZC), Vector3(X1 - X0, 0.3, Z1 - Z0))
	_col(Vector3((X0 + X1) * 0.5 + 0.1, 0.7, Z0 + 0.06), Vector3(X1 - X0 - 0.2, 1.4, 0.14))
	_col(Vector3((X0 + X1) * 0.5 + 0.1, 0.7, Z1 - 0.06), Vector3(X1 - X0 - 0.2, 1.4, 0.14))
	_col(Vector3(X1 - 0.06, 0.7, ZC), Vector3(0.14, 1.4, Z1 - Z0))


## One booth. side +1: south row (back to the rail at Z0, facing +z); -1: north row (facing -z).
func _booth(cx: float, side: int, canvas: Color, title: String, goods: String) -> void:
	var w := 2.8
	var depth := 1.5
	var zb: float = (Z0 + 0.14) if side > 0 else (Z1 - 0.14)       # back edge (at the rail)
	var f := float(side)                                             # +z or -z towards the aisle
	var zf: float = zb + f * depth                                   # front edge
	var ck := "canvas_%s" % title
	_m(ck, canvas)
	# posts: back ones taller, the canopy falls toward the aisle
	for sx in [-1.0, 1.0]:
		_bx("static", "timber", Vector3(0.1, 2.55, 0.1), Vector3(cx + sx * (w * 0.5 - 0.06), 1.275, zb + f * 0.06))
		_bx("static", "timber", Vector3(0.1, 2.2, 0.1), Vector3(cx + sx * (w * 0.5 - 0.06), 1.1, zf - f * 0.06))
	# counter: dark board front, lighter top, a kick plank
	_bx("static", "timber", Vector3(w - 0.2, 0.86, 0.06), Vector3(cx, 0.43, zf - f * 0.12))
	_bx("static", "plank", Vector3(w - 0.1, 0.05, 0.52), Vector3(cx, 0.885, zf - f * 0.34))
	_bx("static", "plank2", Vector3(w - 0.2, 0.86, 0.04), Vector3(cx, 0.43, zf - f * 0.58))
	for sx in [-1.0, 1.0]:
		_bx("static", "timber", Vector3(0.04, 0.86, 0.5), Vector3(cx + sx * (w * 0.5 - 0.12), 0.43, zf - f * 0.34))
	# back shelves on the rear posts
	for sy in [1.15, 1.6]:
		_bx("static", "plank", Vector3(w - 0.16, 0.04, 0.3), Vector3(cx, sy, zb + f * 0.24))
	_bx("static", "plank2", Vector3(w - 0.16, 1.5, 0.03), Vector3(cx, 1.15, zb + f * 0.1))
	# canopy: eight alternating stripes from the back (y 2.55) out past the front posts (y 2.2)
	var run := depth + 0.35
	var drop := 0.4
	var ang := atan2(drop, run)
	var n := 8
	for i in n:
		var sx := cx - w * 0.5 - 0.05 + (i + 0.5) * (w + 0.1) / n
		var mid := Vector3(sx, 2.56 - drop * 0.5, zb + f * run * 0.5)
		_bx("static", ck if i % 2 == 0 else "cream", Vector3((w + 0.1) / n + 0.002, 0.025, sqrt(run * run + drop * drop)), mid, Vector3(f * ang, 0, 0))
	# scalloped valance along the front edge: alternating tongues, every other one longer
	var vz := zb + f * (run + 0.01)
	for i in n * 2:
		var sx := cx - w * 0.5 - 0.05 + (i + 0.5) * (w + 0.1) / (n * 2)
		var hh := 0.24 if i % 2 == 0 else 0.17
		_bx("static", ck if (i >> 1) % 2 == 0 else "cream", Vector3((w + 0.1) / (n * 2) - 0.01, hh, 0.02), Vector3(sx, 2.16 - hh * 0.5, vz))
	# name board on the front fascia, under the valance, gold letters facing the aisle
	_bx("static", "board", Vector3(w - 0.3, 0.3, 0.035), Vector3(cx, 1.78, zf - f * 0.03))
	_bx("static", "brass", Vector3(w - 0.24, 0.02, 0.04), Vector3(cx, 1.94, zf - f * 0.03))
	_bx("static", "brass", Vector3(w - 0.24, 0.02, 0.04), Vector3(cx, 1.62, zf - f * 0.03))
	_label(title, Vector3(cx, 1.78, zf), Vector3(0, 0, f), w - 0.45, 0.3)
	# hanging lantern on an iron arm at the aisle-side corner
	_lantern(Vector3(cx + w * 0.5 - 0.06, 1.95, zf + f * 0.28), Vector3(0, 0, -f), _booth_n % 2 == 0)
	_booth_n += 1
	# colliders: the whole booth footprint (you shop across the counter)
	_col(Vector3(cx, 1.2, (zb + zf) * 0.5), Vector3(w, 2.4, depth))
	_goods(goods, cx, zb, zf, f, w)


## The far booth across the end of the pier: bottled fog.
func _end_booth() -> void:
	var cz := ZC
	var w := 3.0
	var xb := X1 - 0.16
	var xf := xb - 1.35
	_m("canvas_fog", Color(0.42, 0.45, 0.47))
	for sz in [-1.0, 1.0]:
		_bx("static", "timber", Vector3(0.1, 2.55, 0.1), Vector3(xb - 0.06, 1.275, cz + sz * (w * 0.5 - 0.06)))
		_bx("static", "timber", Vector3(0.1, 2.2, 0.1), Vector3(xf + 0.06, 1.1, cz + sz * (w * 0.5 - 0.06)))
	_bx("static", "timber", Vector3(0.06, 0.86, w - 0.2), Vector3(xf + 0.12, 0.43, cz))
	_bx("static", "plank", Vector3(0.52, 0.05, w - 0.1), Vector3(xf + 0.34, 0.885, cz))
	for sy in [1.15, 1.6]:
		_bx("static", "plank", Vector3(0.3, 0.04, w - 0.16), Vector3(xb - 0.24, sy, cz))
	var run := 1.7
	var drop := 0.4
	var ang := atan2(drop, run)
	for i in 8:
		var sz := cz - w * 0.5 - 0.05 + (i + 0.5) * (w + 0.1) / 8.0
		_bx("static", "canvas_fog" if i % 2 == 0 else "cream", Vector3(sqrt(run * run + drop * drop), 0.025, (w + 0.1) / 8.0 + 0.002), Vector3(xb - run * 0.5, 2.36, sz), Vector3(0, 0, ang))
	for i in 16:
		var sz := cz - w * 0.5 - 0.05 + (i + 0.5) * (w + 0.1) / 16.0
		var hh := 0.24 if i % 2 == 0 else 0.17
		_bx("static", "canvas_fog" if (i >> 1) % 2 == 0 else "cream", Vector3(0.02, hh, (w + 0.1) / 16.0 - 0.01), Vector3(xb - run - 0.01, 2.16 - hh * 0.5, sz))
	_bx("static", "board", Vector3(0.035, 0.3, w - 0.3), Vector3(xf + 0.03, 1.78, cz))
	_bx("static", "brass", Vector3(0.04, 0.02, w - 0.24), Vector3(xf + 0.03, 1.94, cz))
	_bx("static", "brass", Vector3(0.04, 0.02, w - 0.24), Vector3(xf + 0.03, 1.62, cz))
	_label("FOG, BOTTLED", Vector3(xf, 1.78, cz), Vector3(-1, 0, 0), w - 0.6, 0.3)
	_lantern(Vector3(xf - 0.28, 1.95, cz + w * 0.5 - 0.06), Vector3(1, 0, 0), true)
	_col(Vector3((xb + xf) * 0.5, 1.2, cz), Vector3(xb - xf + 0.1, 2.4, w))
	# bottled fog: corked bottles of milky, faintly glowing grey, rows on the counter and the shelves
	_m("fogglass", Color(0.86, 0.9, 0.93), 0.2, 0.0, 0.72, Color(0.7, 0.8, 0.9), 0.35)
	_m("cork", Color(0.55, 0.4, 0.26))
	for row in [[xf + 0.3, 0.91, 9], [xb - 0.24, 1.17, 10], [xb - 0.24, 1.62, 10]]:
		for k in int(row[2]):
			var z: float = cz - w * 0.5 + 0.3 + k * (w - 0.6) / float(int(row[2]) - 1)
			var hgt := randf_range(0.18, 0.28)
			var grp := "goods_day" if row[1] < 1.0 else "goods_noon"
			_cyl(grp, "fogglass", 0.05, 0.06, hgt, Vector3(row[0], row[1] + hgt * 0.5, z))
			_cyl(grp, "fogglass", 0.022, 0.03, 0.07, Vector3(row[0], row[1] + hgt + 0.035, z))
			_cyl(grp, "cork", 0.02, 0.02, 0.03, Vector3(row[0], row[1] + hgt + 0.085, z))


func _lantern(at: Vector3, wall_dir: Vector3, with_light: bool) -> void:
	_bx("static", "iron", Vector3(0.02, 0.02, 0.02) + wall_dir.abs() * 0.28, at + Vector3(0, 0.3, 0) + wall_dir * 0.14)
	_bx("static", "iron", Vector3(0.012, 0.12, 0.012), at + Vector3(0, 0.24, 0))
	_bx("static", "iron", Vector3(0.15, 0.03, 0.15), at + Vector3(0, 0.15, 0))
	_bx("static", "iron", Vector3(0.09, 0.04, 0.09), at + Vector3(0, 0.18, 0))
	_bx("static", "iron", Vector3(0.14, 0.03, 0.14), at + Vector3(0, -0.1, 0))
	for cx in [-1.0, 1.0]:
		for cz in [-1.0, 1.0]:
			_bx("static", "iron", Vector3(0.015, 0.25, 0.015), at + Vector3(cx * 0.06, 0.02, cz * 0.06))
	_bx("static", "lampglass", Vector3(0.11, 0.2, 0.11), at + Vector3(0, 0.02, 0))
	if with_light:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.6, 0.28)
		l.light_energy = 0.0
		l.omni_range = 5.0
		l.omni_attenuation = 1.3
		l.shadow_enabled = false
		add_child(l)
		l.position = at + Vector3(0, 0.0, 0)
		_lamps.append(l)


## Gold lettering for a dark board: a Label3D sized to fit `width` (never wider), facing `normal`.
func _label(text: String, pos: Vector3, normal: Vector3, width: float, height: float) -> void:
	var lb := Label3D.new()
	lb.text = text
	if _font:
		lb.font = _font
	lb.font_size = 96
	lb.outline_size = 0
	lb.modulate = Color(0.89, 0.81, 0.56)
	lb.double_sided = false
	lb.shaded = false
	lb.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	var tw := 1.0
	if _font:
		var sz := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 96)
		tw = sz.x
		lb.pixel_size = minf(width / maxf(sz.x, 1.0), height * 0.92 / maxf(float(_font.get_height(96)), 1.0))
	else:
		lb.pixel_size = 0.002
	add_child(lb)
	lb.position = pos + normal * 0.022
	# Label3D faces +Z; turn it so +Z points along `normal`
	lb.rotation = Vector3(0, atan2(normal.x, normal.z), 0)


func _goods(kind: String, cx: float, zb: float, zf: float, f: float, w: float) -> void:
	var counter_y := 0.91
	var cz := zf - f * 0.34                 # counter top centre line
	var s1 := zb + f * 0.24                 # shelf line
	match kind:
		"jars":
			# specimen jars: murky green, amber and brine, something pale inside, wax-sealed lids
			_m("jar_g", Color(0.38, 0.48, 0.32), 0.15, 0.0, 0.78)
			_m("jar_a", Color(0.62, 0.42, 0.16), 0.15, 0.0, 0.78)
			_m("jar_b", Color(0.55, 0.62, 0.6), 0.15, 0.0, 0.7)
			_m("pale", Color(0.86, 0.8, 0.7))
			_m("wax", Color(0.5, 0.12, 0.1))
			var keys := ["jar_g", "jar_a", "jar_b"]
			for row in [[cz, counter_y, 7, "goods_day"], [s1, 1.17, 9, "goods_noon"], [s1, 1.62, 9, "goods_noon"]]:
				for k in int(row[2]):
					var x: float = cx - w * 0.5 + 0.3 + k * (w - 0.6) / float(int(row[2]) - 1)
					var h := randf_range(0.14, 0.3)
					var r := randf_range(0.05, 0.08)
					_cyl(row[3], keys[(k + int(row[1] * 10)) % 3], r, r, h, Vector3(x, row[1] + h * 0.5, row[0]))
					_sph(row[3], "pale", r * 0.5, Vector3(x, row[1] + h * 0.45, row[0]), Vector3(1, 1.4, 1))
					_cyl(row[3], "wax", r + 0.006, r + 0.006, 0.03, Vector3(x, row[1] + h + 0.015, row[0]))
		"shells":
			# odd shells: spiral conchs (stacked cones), fat cowries, a spiny urchin-thing, one too-large whorl
			_m("shell1", Color(0.88, 0.76, 0.66))
			_m("shell2", Color(0.78, 0.56, 0.5))
			_m("shell3", Color(0.72, 0.74, 0.62))
			_m("tray", Color(0.3, 0.24, 0.18))
			for k in 3:
				_bx("goods_day", "tray", Vector3(0.7, 0.04, 0.4), Vector3(cx - 0.85 + k * 0.85, counter_y + 0.02, cz))
			for k in 12:
				var x := cx - 1.15 + (k % 6) * 0.45 + randf_range(-0.05, 0.05)
				var z := cz + (-0.1 if k < 6 else 0.1)
				var key: String = ["shell1", "shell2", "shell3"][k % 3]
				if k % 2 == 0:
					for t in 3:   # a whorl: three shrinking cones
						_cyl("goods_day", key, 0.0, 0.07 - t * 0.018, 0.08, Vector3(x + t * 0.03, counter_y + 0.08 + t * 0.05, z), Vector3(0, 0, 1.2 + t * 0.3))
				else:
					_sph("goods_day", key, 0.06, Vector3(x, counter_y + 0.07, z), Vector3(1.3, 0.7, 0.9))
			for k in 7:
				var x := cx - 1.1 + k * 0.37
				_sph("goods_noon", ["shell2", "shell1", "shell3"][k % 3], 0.08, Vector3(x, 1.25, s1), Vector3(1.0, 0.9, 0.8))
				_cyl("goods_noon", "shell1", 0.0, 0.09, 0.2, Vector3(x + 0.1, 1.72, s1), Vector3(0, 0, 0.5))
			_cyl("goods_day", "shell2", 0.0, 0.22, 0.42, Vector3(cx + 1.0, counter_y + 0.22, cz), Vector3(0, 0, 1.0))   # the too-large whorl
		"lanterns":
			# lanterns for sale: rows on the shelves and three hung from the canopy rail
			_m("brassglass", Color(0.95, 0.82, 0.5), 0.2, 0.0, 0.85, Color(1.0, 0.6, 0.25), 0.25)
			for row in [[cz, counter_y, 5, "goods_day"], [s1, 1.17, 6, "goods_noon"], [s1, 1.62, 6, "goods_noon"]]:
				for k in int(row[2]):
					var x: float = cx - w * 0.5 + 0.35 + k * (w - 0.7) / float(int(row[2]) - 1)
					var y: float = row[1]
					_bx(row[3], "brass", Vector3(0.14, 0.02, 0.14), Vector3(x, y + 0.01, row[0]))
					_bx(row[3], "brassglass", Vector3(0.1, 0.16, 0.1), Vector3(x, y + 0.1, row[0]))
					_cyl(row[3], "iron", 0.0, 0.08, 0.07, Vector3(x, y + 0.215, row[0]), Vector3.ZERO, 4)
					_cyl(row[3], "iron", 0.025, 0.025, 0.01, Vector3(x, y + 0.27, row[0]), Vector3(PI * 0.5, 0, 0), 8)
			for k in 3:
				var x := cx - 0.8 + k * 0.8
				var y := 1.9 - k % 2 * 0.12
				_bx("goods_noon", "iron", Vector3(0.008, 0.3, 0.008), Vector3(x, y + 0.27, zf - f * 0.2))
				_bx("goods_noon", "brassglass", Vector3(0.11, 0.17, 0.11), Vector3(x, y, zf - f * 0.2))
				_cyl("goods_noon", "iron", 0.0, 0.085, 0.07, Vector3(x, y + 0.12, zf - f * 0.2), Vector3.ZERO, 4)
		"coins":
			# Groten: stacks of gold coins, an open strongbox, a brass balance and a ledger
			_m("gold", Color(0.78, 0.62, 0.24), 0.35, 0.8)
			_m("ledger", Color(0.32, 0.12, 0.1))
			_m("paper", Color(0.85, 0.8, 0.68))
			for k in 9:
				var x := cx - 1.1 + (k % 5) * 0.32
				var z := cz + (0.08 if k < 5 else -0.12)
				var hgt := randf_range(0.03, 0.16)
				_cyl("goods_day", "gold", 0.045, 0.045, hgt, Vector3(x, counter_y + hgt * 0.5, z), Vector3.ZERO, 12)
			_bx("goods_day", "timber", Vector3(0.42, 0.2, 0.3), Vector3(cx + 0.75, counter_y + 0.1, cz))
			_bx("goods_day", "gold", Vector3(0.36, 0.05, 0.24), Vector3(cx + 0.75, counter_y + 0.21, cz))
			_bx("goods_day", "timber", Vector3(0.42, 0.26, 0.03), Vector3(cx + 0.75, counter_y + 0.3, cz - f * 0.16), Vector3(f * -0.5, 0, 0))
			_cyl("goods_day", "brass", 0.012, 0.012, 0.42, Vector3(cx + 1.15, counter_y + 0.21, cz))
			_bx("goods_day", "brass", Vector3(0.4, 0.015, 0.015), Vector3(cx + 1.15, counter_y + 0.42, cz))
			for sx in [-1.0, 1.0]:
				_cyl("goods_day", "brass", 0.07, 0.04, 0.03, Vector3(cx + 1.15 + sx * 0.19, counter_y + 0.3, cz))
			_bx("goods_noon", "ledger", Vector3(0.36, 0.05, 0.26), Vector3(cx - 0.6, 1.2, s1))
			_bx("goods_noon", "paper", Vector3(0.34, 0.012, 0.24), Vector3(cx - 0.6, 1.23, s1))
			for k in 5:
				_cyl("goods_noon", "gold", 0.04, 0.04, 0.12, Vector3(cx + 0.1 + k * 0.22, 1.23, s1), Vector3.ZERO, 12)
				_bx("goods_noon", "ledger", Vector3(0.05, 0.28, 0.2), Vector3(cx - 1.0 + k * 0.08, 1.76, s1))
		"witches":
			# the Pier Market witches' booth (no merchant figure): a bone-and-shell tray, tallow candles on an iron
			# stand, bundles of dried herbs hung from the canopy rail, charms on strings, jars of salt and dried things
			_m("tallow", Color(0.86, 0.8, 0.62))
			_m("flame", Color(1.0, 0.7, 0.32), 0.9, 0.0, 1.0, Color(1.0, 0.55, 0.2), 1.2)
			_m("herb", Color(0.36, 0.4, 0.24))
			_m("herb2", Color(0.46, 0.38, 0.22))
			_m("bone", Color(0.82, 0.78, 0.66))
			_m("twine", Color(0.5, 0.42, 0.3))
			_m("charm1", Color(0.62, 0.55, 0.3), 0.4, 0.7)
			_m("charm2", Color(0.45, 0.5, 0.58), 0.4, 0.6)
			_m("sackcloth", Color(0.42, 0.36, 0.27))
			_m("jar_s", Color(0.7, 0.72, 0.68), 0.15, 0.0, 0.75)
			_m("shell1", Color(0.88, 0.76, 0.66))
			# sackcloth on the counter, a tray of knuckle bones, a bird skull and cockles
			_bx("goods_day", "sackcloth", Vector3(1.5, 0.015, 0.44), Vector3(cx - 0.3, counter_y + 0.008, cz))
			_bx("goods_day", "timber", Vector3(0.6, 0.04, 0.32), Vector3(cx - 0.65, counter_y + 0.035, cz))
			for k in 10:
				var bxp := cx - 0.9 + (k % 5) * 0.12
				var bzp := cz + (0.07 if k < 5 else -0.07)
				if k % 3 == 0:
					_sph("goods_day", "shell1", 0.035, Vector3(bxp, counter_y + 0.07, bzp), Vector3(1.2, 0.6, 1.0))
				else:
					_cyl("goods_day", "bone", 0.012, 0.016, 0.09, Vector3(bxp, counter_y + 0.065, bzp), Vector3(0, k * 0.7, PI * 0.5))
			_sph("goods_day", "bone", 0.06, Vector3(cx - 0.25, counter_y + 0.06, cz), Vector3(0.9, 0.7, 1.4))      # a gull skull
			_cyl("goods_day", "bone", 0.0, 0.018, 0.1, Vector3(cx - 0.25, counter_y + 0.06, cz - f * 0.1), Vector3(f * PI * 0.5, 0, 0), 5)
			# tallow candles on a three-arm iron stand, and a few stubs
			_cyl("goods_day", "iron", 0.08, 0.1, 0.02, Vector3(cx + 0.75, counter_y + 0.01, cz), Vector3.ZERO, 8)
			_cyl("goods_day", "iron", 0.012, 0.012, 0.32, Vector3(cx + 0.75, counter_y + 0.17, cz), Vector3.ZERO, 6)
			for k in 3:
				var ox := (k - 1) * 0.16
				var oy := 0.32 if k == 1 else 0.24
				_bx("goods_day", "iron", Vector3(absf(ox) + 0.02, 0.012, 0.012), Vector3(cx + 0.75 + ox * 0.5, counter_y + oy - 0.02, cz))
				_cyl("goods_day", "tallow", 0.022, 0.022, 0.14, Vector3(cx + 0.75 + ox, counter_y + oy + 0.06, cz), Vector3.ZERO, 8)
				_sph("goods_day", "flame", 0.012, Vector3(cx + 0.75 + ox, counter_y + oy + 0.145, cz), Vector3(1, 1.8, 1))
			for k in 4:
				var hgt := randf_range(0.05, 0.12)
				_cyl("goods_day", "tallow", 0.025, 0.028, hgt, Vector3(cx + 1.15 + (k % 2) * 0.07, counter_y + hgt * 0.5, cz + (k / 2) * 0.09 - 0.05), Vector3.ZERO, 8)
			# bundles of dried herbs hung head-down from the canopy rail, with charms on strings between them
			for k in 9:
				var x := cx - 1.2 + k * 0.3
				var hang := randf_range(0.2, 0.42)
				_bx("goods_noon", "twine", Vector3(0.005, hang, 0.005), Vector3(x, 2.2 - hang * 0.5, zf - f * 0.15))
				if k % 2 == 0:
					_cyl("goods_noon", "herb" if k % 4 == 0 else "herb2", 0.02, 0.07, 0.26, Vector3(x, 2.2 - hang - 0.13, zf - f * 0.15), Vector3.ZERO, 7)
				else:
					_cyl("goods_noon", "charm1" if k % 3 == 0 else "charm2", 0.035, 0.035, 0.01, Vector3(x, 2.2 - hang - 0.04, zf - f * 0.15), Vector3(PI * 0.5, 0, 0), 8)
			# shelf: stoppered jars of salt and dried things, herb bundles laid flat, a row of shells and a few bones
			for k in 6:
				var x := cx - 1.0 + k * 0.4
				_cyl("goods_noon", "jar_s", 0.06, 0.06, 0.16, Vector3(x, 1.25, s1), Vector3.ZERO, 8)
				_cyl("goods_noon", "timber", 0.035, 0.035, 0.03, Vector3(x, 1.345, s1), Vector3.ZERO, 6)
				_cyl("goods_noon", "herb2" if k % 2 else "herb", 0.03, 0.05, 0.3, Vector3(x + 0.1, 1.68, s1), Vector3(0, 0, PI * 0.5), 6)
				_sph("goods_noon", "shell1" if k % 2 == 0 else "bone", 0.04, Vector3(x - 0.12, 1.66, s1), Vector3(1.2, 0.7, 1.0))
		"curios":
			# Selkie & Sirena: a folded grey sealskin, a mermaid's comb and mirror, scale-glass, a net of glass floats
			_m("seal", Color(0.38, 0.4, 0.42))
			_m("sealspot", Color(0.22, 0.24, 0.26))
			_m("scale", Color(0.42, 0.66, 0.62), 0.25, 0.4)
			_m("mirror", Color(0.75, 0.8, 0.82), 0.1, 0.9)
			_m("float", Color(0.36, 0.56, 0.5), 0.1, 0.0, 0.75)
			_bx("goods_day", "seal", Vector3(0.8, 0.12, 0.4), Vector3(cx - 0.7, counter_y + 0.06, cz))
			for k in 6:
				_sph("goods_day", "sealspot", 0.04, Vector3(cx - 1.0 + k * 0.12, counter_y + 0.12, cz + randf_range(-0.12, 0.12)), Vector3(1, 0.25, 1))
			_bx("goods_day", "brass", Vector3(0.22, 0.015, 0.05), Vector3(cx + 0.1, counter_y + 0.01, cz))
			for k in 8:
				_bx("goods_day", "brass", Vector3(0.006, 0.012, 0.05), Vector3(cx + 0.02 + k * 0.022, counter_y + 0.02, cz + 0.04))
			_cyl("goods_day", "mirror", 0.1, 0.1, 0.01, Vector3(cx + 0.55, counter_y + 0.12, cz), Vector3(PI * 0.5 - f * 0.4, 0, 0), 14)
			_bx("goods_day", "brass", Vector3(0.03, 0.14, 0.02), Vector3(cx + 0.55, counter_y + 0.03, cz))
			for k in 10:
				_cyl("goods_day", "scale", 0.03, 0.03, 0.006, Vector3(cx + 0.85 + (k % 5) * 0.08, counter_y + 0.01, cz + (0.05 if k >= 5 else -0.05)), Vector3.ZERO, 6)
			for k in 7:
				_sph("goods_noon", "float", 0.09, Vector3(cx - 1.1 + k * 0.36, 1.26, s1))
				_bx("goods_noon", "seal" if k % 2 == 0 else "scale", Vector3(0.22, 0.24, 0.03), Vector3(cx - 1.1 + k * 0.36, 1.74, s1 - f * 0.05))


func _finish() -> void:
	for g in _groups:
		var mesh := ArrayMesh.new()
		var d: Dictionary = _groups[g]
		var i := 0
		for key in d:
			var st: SurfaceTool = d[key]
			st.generate_normals()
			st.commit(mesh)
			mesh.surface_set_material(i, _mats[key])
			i += 1
		var mi := MeshInstance3D.new()
		mi.name = "Market_" + g
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if g == "static" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_nodes[g] = mi
	_groups.clear()


## Called by main.gd when scripts/day_night.gd changes period (and once at start).
func set_period(p: String) -> void:
	var day := p == "morning" or p == "noon"
	if _nodes.has("goods_day"):
		_nodes["goods_day"].visible = p != "dark"          # counters bare after dark
	if _nodes.has("goods_noon"):
		_nodes["goods_noon"].visible = day                 # shelves packed away from twilight
	var lit := 0.0 if day else (1.0 if p == "twilight" else 1.25)
	_glass_mat.emission_energy_multiplier = 0.35 if day else 3.0
	for l in _lamps:
		l.light_energy = 1.3 * lit
		l.visible = lit > 0.0
