extends Node3D
## Round 3 period dressing that the town GLB doesn't carry:
##  1. The lore telephone line, restored in a 1900s-1920s form: creosoted wooden poles with two crossarms, braces,
##     glass insulators on pins and iron step pegs, carrying sagging wires from the cliff top down past the plaza to
##     the pier head, out along the pier's west side to the pier telephone booth, and east along the sea wall and
##     the beach to the drowned beach booth. (The v3 poles were removed in round 2 as modern street clutter.)
##  2. (retired in v6) A canvas awning for the quay building with the TAVERN sign, which is becoming the
##     GREY HARBOUR ARCADE (CEC, 2 Oct 2026). Ops' v6 world carries a timber plank canopy over that door
##     (V6_TavernCanopy, baked into town.glb), so the runtime awning is off by default (`arcade_awning`) and the two
##     never overlap. The plaza building stays the GREY HARBOUR TAVERN.
## Boxes and cylinders merged into one mesh per colour; pole bases are found by raycast on the town colliders.
## main.gd calls build() a couple of physics frames after the colliders exist.

const FONT_PATH := "res://assets/fonts/CrimsonText-Bold.ttf"
const WATER_Y := -1.75

## v5 look only: the runtime canvas awning over the Arcade door (v6 has Ops' timber canopy instead)
var arcade_awning := false
var _st := {}
var _mats := {}


func _m(key: String, c: Color, rough := 0.85, metal := 0.0, alpha := 1.0) -> String:
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c.r, c.g, c.b, alpha)
		m.roughness = rough
		m.metallic = metal
		if alpha < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mats[key] = m
	return key


func _add(key: String, mesh: PrimitiveMesh, xf: Transform3D) -> void:
	if not _st.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st[key] = st
	(_st[key] as SurfaceTool).append_from(mesh, 0, xf)


func _bx(key: String, size: Vector3, xf: Transform3D) -> void:
	var b := BoxMesh.new()
	b.size = size
	_add(key, b, xf)


func _cyl(key: String, r_top: float, r_bot: float, h: float, xf: Transform3D, seg := 8) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	_add(key, c, xf)


func _col(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	body.add_child(cs)
	add_child(body)
	body.position = center


func _ground(x: float, z: float, fallback: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 40, z), Vector3(x, -6, z))
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	return float(r.position.y) if r else fallback


func build() -> void:
	_m("pole", Color(0.24, 0.19, 0.15))
	_m("arm", Color(0.3, 0.24, 0.18))
	_m("glass", Color(0.45, 0.66, 0.62), 0.15, 0.0, 0.85)
	_m("iron", Color(0.07, 0.07, 0.075), 0.5, 0.6)
	_m("wire", Color(0.06, 0.06, 0.065), 0.6, 0.4)
	_phone_line()
	if arcade_awning:
		_arcade_awning()
	var mesh := ArrayMesh.new()
	var i := 0
	for key in _st:
		var st: SurfaceTool = _st[key]
		st.generate_normals()
		st.commit(mesh)
		mesh.surface_set_material(i, _mats[key])
		i += 1
	var mi := MeshInstance3D.new()
	mi.name = "PeriodDressing"
	mi.mesh = mesh
	add_child(mi)
	_st.clear()


# ------------------------------------------------------------------ telephone line

## A pole: base point, height; returns the world positions of its insulators (outer pair of each arm).
func _pole(base: Vector3, height: float, facing: Vector3, collide: bool) -> Array:
	var lean := Vector3(randf_range(-0.025, 0.025), 1.0, randf_range(-0.025, 0.025)).normalized()
	var top := base + lean * height
	var mid := (base + top) * 0.5
	var b := Basis(Quaternion(Vector3.UP, lean))
	_cyl("pole", 0.1, 0.14, height, Transform3D(b, mid), 9)
	_cyl("iron", 0.11, 0.11, 0.03, Transform3D(b, top + Vector3(0, 0.01, 0)), 9)        # cap
	# crossarms run across the line (perpendicular to `facing`)
	var across := Vector3.UP.cross(facing).normalized()
	var ab := Basis(across, Vector3.UP, across.cross(Vector3.UP)).orthonormalized()
	var ins: Array = []
	for k in 2:
		var ay := top.y - 0.32 - k * 0.55
		var ac := Vector3(top.x, ay, top.z)
		var half := 0.85 - k * 0.2
		_bx("arm", Vector3(half * 2.0, 0.1, 0.09), Transform3D(ab, ac))
		for sgn in [-1.0, 1.0]:
			# diagonal brace from the arm out to the pole
			var p0: Vector3 = ac + across * sgn * half * 0.55
			var p1 := Vector3(top.x, ay - 0.42, top.z)
			var d := p1 - p0
			_bx("iron", Vector3(0.025, d.length(), 0.025), Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())), (p0 + p1) * 0.5))
			for j in [0.42, 0.92]:
				var pin: Vector3 = ac + across * sgn * half * j + Vector3(0, 0.05, 0)
				_cyl("arm", 0.015, 0.015, 0.1, Transform3D(Basis.IDENTITY, pin + Vector3(0, 0.05, 0)), 6)
				_cyl("glass", 0.028, 0.042, 0.09, Transform3D(Basis.IDENTITY, pin + Vector3(0, 0.13, 0)), 8)
				if j > 0.5:
					ins.append(pin + Vector3(0, 0.16, 0))
	# iron step pegs, alternating sides, from 2.2 m up
	var y := 2.2
	var s := 1.0
	while y < height - 1.2:
		var at := base + lean * y
		_bx("iron", Vector3(0.24, 0.025, 0.025), Transform3D(ab, at + across * s * 0.12))
		y += 0.45
		s = -s
	if collide:
		_col(base + Vector3(0, 1.2, 0), Vector3(0.3, 2.4, 0.3))
	return ins


## Sagging wire between two points: a chain of thin boxes along a parabola.
func _wire(a: Vector3, b: Vector3, sag: float) -> void:
	var n := 10
	var prev := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector3(0, -4.0 * sag * t * (1.0 - t), 0)
		var d := p - prev
		var l := d.length()
		if l > 0.001:
			_bx("wire", Vector3(0.012, l + 0.01, 0.012), Transform3D(Basis(Quaternion(Vector3.UP, d / l)), (p + prev) * 0.5))
		prev = p


func _phone_line() -> void:
	# [x, z, base y (NAN = raycast), height, collide]
	var route_main := [
		[-4.2, 51.6, NAN, 7.5, true],          # cliff top (v5: 1.6 m back from the Sailor's lookout spot)
		[6.2, 35.0, NAN, 9.0, true],           # beside the Grey Harbour Tavern's east wall
		[-2.6, 17.0, NAN, 7.5, true],          # on the sea wall at the pier head
		[-1.75, 8.5, WATER_Y - 0.3, 8.0, false],   # lashed to the pier's west side, standing in the water
		[-1.75, 0.3, WATER_Y - 0.3, 8.0, false],   # beside the pier telephone booth
	]
	var route_east := [
		[-2.6, 17.0],                           # the pier-head pole above (shared)
		[9.0, 17.0, NAN, 7.5, true],
		[20.0, 17.5, NAN, 7.5, true],
		[30.5, 21.0, NAN, 7.0, true],
		[36.6, 23.0, NAN, 6.5, true],          # v5: 1 m clear of the net-shed children's loop
	]
	var poles := {}
	var tops: Array = []
	for i in route_main.size():
		var r: Array = route_main[i]
		var prv: Array = route_main[maxi(i - 1, 0)]
		var nxt: Array = route_main[mini(i + 1, route_main.size() - 1)]
		var facing := Vector3(nxt[0] - prv[0], 0, nxt[1] - prv[1]).normalized()
		var by: float = r[2] if not is_nan(r[2]) else _ground(r[0], r[1], 0.0)
		var ins := _pole(Vector3(r[0], by, r[1]), r[3], facing, r[4])
		tops.append(ins)
		poles["%s,%s" % [r[0], r[1]]] = ins
	for i in range(1, tops.size()):
		_span(tops[i - 1], tops[i])
	var etops: Array = [poles["-2.6,17.0"]]
	for i in range(1, route_east.size()):
		var r: Array = route_east[i]
		var prv: Array = route_east[i - 1]
		var nxt: Array = route_east[mini(i + 1, route_east.size() - 1)]
		var facing := Vector3(nxt[0] - prv[0], 0, nxt[1] - prv[1]).normalized()
		var ins := _pole(Vector3(r[0], _ground(r[0], r[1], 0.0), r[1]), r[3], facing, r[4])
		etops.append(ins)
	for i in range(1, etops.size()):
		_span(etops[i - 1], etops[i], 2)
	# drops: two wires from the last poles down to the booth roofs (the pier booth top ~2.8 m; the drowned beach booth)
	var pier_booth := Vector3(-0.9, 2.82, -1.6)
	var beach_booth := Vector3(39.7, 0.82, 25.3)
	for k in 2:
		_wire(tops[-1][k], pier_booth + Vector3(0, 0, 0.12 * (k * 2 - 1)), 0.25)
		_wire(etops[-1][k], beach_booth + Vector3(0.12 * (k * 2 - 1), 0, 0), 0.35)
	print("[dressing] telephone line: %d poles" % (route_main.size() + route_east.size() - 1))


## Wire up two poles: insulators are matched by side (nearest-pair order), `count` wires.
func _span(a: Array, b: Array, count := 4) -> void:
	var used := {}
	for i in mini(count, a.size()):
		var best := -1
		var bd := INF
		for j in b.size():
			if used.has(j):
				continue
			var d: float = (a[i] as Vector3).distance_to(b[j])
			if d < bd:
				bd = d
				best = j
		if best < 0:
			continue
		used[best] = true
		var len := (a[i] as Vector3).distance_to(b[best])
		_wire(a[i], b[best], clampf(len * 0.018, 0.08, 0.5))


# ------------------------------------------------------------------ the Arcade's (ex-quay Tavern's) v5 awning (quay, x -18.1..-9.6, wall z 26.38)

func _arcade_awning() -> void:
	var x0 := -18.05
	var x1 := -9.65
	var zw := 26.36            # front wall face
	var out := 1.35            # projection
	var y_wall := 3.0
	var y_edge := 2.62
	_m("green", Color(0.16, 0.27, 0.21))
	_m("cream", Color(0.8, 0.76, 0.64))
	_m("timber", Color(0.22, 0.17, 0.13))
	_m("board", Color(0.13, 0.2, 0.16))
	var drop := y_wall - y_edge
	var slope := sqrt(out * out + drop * drop)
	var ang := atan2(drop, out)
	var n := 14
	var sw := (x1 - x0) / n
	for i in n:
		var cx := x0 + (i + 0.5) * sw
		var b := Basis.from_euler(Vector3(-ang, 0, 0))      # falls toward -z (the quay)
		_bx("green" if i % 2 == 0 else "cream", Vector3(sw + 0.003, 0.025, slope), Transform3D(b, Vector3(cx, (y_wall + y_edge) * 0.5, zw - out * 0.5)))
	# timber wall plate and front rail
	_bx("timber", Vector3(x1 - x0 + 0.1, 0.1, 0.08), Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y_wall + 0.03, zw - 0.04)))
	_bx("timber", Vector3(x1 - x0 + 0.1, 0.07, 0.07), Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y_edge - 0.02, zw - out)))
	# cast-iron brackets: a horizontal arm, a diagonal strut and a scroll (small ring) at each of five bays
	for k in 5:
		var bx := x0 + 0.1 + k * (x1 - x0 - 0.2) / 4.0
		_bx("iron", Vector3(0.04, 0.04, out), Transform3D(Basis.IDENTITY, Vector3(bx, y_edge - 0.06, zw - out * 0.5)))
		var p0 := Vector3(bx, y_edge - 0.75, zw - 0.02)
		var p1 := Vector3(bx, y_edge - 0.06, zw - out * 0.8)
		var d := p1 - p0
		_bx("iron", Vector3(0.035, d.length(), 0.035), Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())), (p0 + p1) * 0.5))
		var ring := TorusMesh.new()
		ring.inner_radius = 0.07
		ring.outer_radius = 0.1
		ring.rings = 10
		ring.ring_segments = 4
		_add("iron", ring, Transform3D(Basis.from_euler(Vector3(0, PI * 0.5, PI * 0.5)), Vector3(bx, y_edge - 0.32, zw - 0.4)))
	# valance band (lettered) and scalloped tongues below it
	var vz := zw - out - 0.04
	_bx("board", Vector3(x1 - x0, 0.24, 0.02), Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y_edge - 0.13, vz)))
	var m := 28
	for i in m:
		var cx := x0 + (i + 0.5) * (x1 - x0) / m
		var hh := 0.12 if i % 2 == 0 else 0.07
		_bx("green" if i % 2 == 0 else "cream", Vector3((x1 - x0) / m - 0.01, hh, 0.02), Transform3D(Basis.IDENTITY, Vector3(cx, y_edge - 0.25 - hh * 0.5, vz)))
	var font := load(FONT_PATH) as Font
	var lb := Label3D.new()
	lb.text = "ALES  ·  WINES  ·  SPIRITS"
	if font:
		lb.font = font
	lb.font_size = 96
	lb.outline_size = 0
	lb.modulate = Color(0.89, 0.81, 0.56)
	lb.double_sided = false
	lb.shaded = false
	lb.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	lb.pixel_size = 0.0021
	add_child(lb)
	lb.position = Vector3((x0 + x1) * 0.5, y_edge - 0.13, vz - 0.015)
	lb.rotation = Vector3(0, PI, 0)                         # face -z, toward the quay
