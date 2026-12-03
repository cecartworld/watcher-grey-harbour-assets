class_name GHPier4Ferris
extends Node3D
## Wheel-only 18 m copper Ferris on the Pier 4 T-head (Brautigan).
## CEC 19 Nov 2026, 5:47 AM PT: "Instead of the idea of carnival games over there,
## we could just have the ferris wheel by itself, to cut down on code."
## 5:54 AM PT: "Yes please draw it."
## Copper look: iron A-frame, 12 spokes, double rim, 8 wooden gondolas, rim
## bulbs, slow turn, scaled 18 / 10.8. No booths, no game stalls, no slots, no
## puzzle code. Pier 4 is the only wheel (CEC 2 Dec 2026, 7:54 AM PT). Toggle
## lives on GHPierShells (off: GH_PIER4_FERRIS=0).

## Centre of the 18×12 m T-head (x 6.5–24.5, z −16.03–−4.03). Keep equal to
## GHPierShells.PIER4_WHEEL_C. Feet sit on the deck top (y 0), not over the water.
const HUB := Vector3(15.5, 11.0, -10.03)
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


static func feet() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for dz_i in [-1.0, 1.0]:
		for dx_i in [-1.0, 1.0]:
			out.append(Vector3(HUB.x + float(dx_i) * 3.2 * S, 0.0, HUB.z + float(dz_i) * 1.3 * S))
	return out


func build(main: Node3D) -> void:
	_main = main
	_frame()
	_wheel()
	_clear_thead_posts(main)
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
	# All four feet rest on the T-head deck top. No water stilts.
	var body := StaticBody3D.new()
	body.name = "Pier4FerrisColliders"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var c := HUB
	for foot in feet():
		var dz := signf(foot.z - c.z)
		_beam(self, foot, Vector3(c.x, c.y, c.z + dz * 0.55 * S), 0.16 * S, IRON)
		_solid(body, Vector3(foot.x, 0.6, foot.z), Vector3(0.6 * S, 1.2, 0.6 * S))
	for dz_i in [-1.0, 1.0]:
		var dz := float(dz_i)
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


## Lateral gap so a gondola does not graze a post top. The wheel plane is XY, so
## gondolas only sweep a narrow band of z around the hub.
const POST_CLEAR := 0.20


## Drop T-head GH_PierPosts clones whose columns meet a leg, the loading step,
## or the gondola sweep. The deck mesh and every other pier stay as they are.
## Each clone shares the harbour mesh until a post on that strip is removed.
func _clear_thead_posts(main: Node3D) -> void:
	var hidden: PackedStringArray = PackedStringArray()
	var deck := main.get_node_or_null("Pier4FerrisDeck") as Node3D
	if deck != null:
		for child in deck.get_children():
			if child is MeshInstance3D and String(child.name).ends_with("PierPosts"):
				hidden.append_array(_filter_post_mesh(child as MeshInstance3D))
	hidden.sort()
	set_meta("hidden_posts", hidden)


static func remaining_conflicts(deck: Node3D) -> int:
	if deck == null:
		return 0
	var n := 0
	for child in deck.get_children():
		if child is MeshInstance3D and String(child.name).ends_with("PierPosts"):
			for box in _post_boxes(child as MeshInstance3D):
				if post_conflict(box) != "":
					n += 1
	return n


static func post_conflict(box: AABB) -> String:
	var why: PackedStringArray = PackedStringArray()
	if _hits_gondolas(box):
		why.append("gondola")
	if _hits_legs(box):
		why.append("foot")
	if _hits_step(box):
		why.append("step")
	return "+".join(why)


func _filter_post_mesh(mi: MeshInstance3D) -> PackedStringArray:
	var dropped := PackedStringArray()
	var groups := _post_groups(mi)
	if groups.is_empty():
		return dropped
	var mesh := mi.mesh
	var arrays: Array = mesh.surface_get_arrays(0)
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var indexed := not idx.is_empty()
	var keep := PackedInt32Array()
	var any := false
	for g in groups:
		var box: AABB = g["box"]
		var why := post_conflict(box)
		var starts: Array = g["starts"]
		if why == "":
			for s in starts:
				for k in 3:
					keep.append(idx[s + k] if indexed else int(s + k))
		else:
			any = true
			var c := box.get_center()
			dropped.append("%s (%.2f, %.2f) %s" % [mi.name, c.x, c.z, why])
	if not any:
		return dropped
	if keep.is_empty():
		mi.visible = false
		return dropped
	arrays[Mesh.ARRAY_INDEX] = keep
	var rebuilt := ArrayMesh.new()
	rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := mesh.surface_get_material(0)
	if mat:
		rebuilt.surface_set_material(0, mat)
	mi.mesh = rebuilt
	return dropped


static func _post_boxes(mi: MeshInstance3D) -> Array:
	var boxes: Array = []
	for g in _post_groups(mi):
		boxes.append(g["box"])
	return boxes


## One entry per upright: world AABB plus the triangle-start indices in the
## source surface. Posts sit on a 3 m grid in the unscaled pier mesh.
static func _post_groups(mi: MeshInstance3D) -> Array:
	var mesh := mi.mesh
	if mesh == null or mesh.get_surface_count() == 0:
		return []
	var arrays: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if verts.is_empty():
		return []
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var indexed := not idx.is_empty()
	var n := idx.size() if indexed else verts.size()
	var groups := {}
	var t := 0
	while t + 2 < n:
		var ia := idx[t] if indexed else t
		var ib := idx[t + 1] if indexed else t + 1
		var ic := idx[t + 2] if indexed else t + 2
		var cen: Vector3 = (verts[ia] + verts[ib] + verts[ic]) / 3.0
		var key := Vector2i(1 if cen.x >= 0.0 else -1, int(round(cen.z / 3.0)))
		if not groups.has(key):
			groups[key] = []
		var bucket: Array = groups[key]
		bucket.append(t)
		t += 3
	var out: Array = []
	for key in groups:
		var starts: Array = groups[key]
		var local := AABB()
		var first := true
		for s in starts:
			for k in 3:
				var vi: int = idx[s + k] if indexed else int(s + k)
				var v: Vector3 = verts[vi]
				if first:
					local = AABB(v, Vector3.ZERO)
					first = false
				else:
					local = local.expand(v)
		out.append({"box": _world_aabb(mi.global_transform, local), "starts": starts})
	return out


static func _world_aabb(xf: Transform3D, local: AABB) -> AABB:
	var p := local.position
	var s := local.size
	var out := AABB()
	var first := true
	for i in 8:
		var corner := p + Vector3(s.x if (i & 1) != 0 else 0.0, s.y if (i & 2) != 0 else 0.0, s.z if (i & 4) != 0 else 0.0)
		var w: Vector3 = xf * corner
		if first:
			out = AABB(w, Vector3.ZERO)
			first = false
		else:
			out = out.expand(w)
	return out


static func _hits_gondolas(box: AABB) -> bool:
	var rad := RADIUS * 0.93
	var post_top := box.position.y + box.size.y
	# body, sill, roof: half extents, then the part centre's y offset from the pivot
	var parts: Array = [
		[Vector3(0.45, 0.275, 0.375) * S, -0.95 * S],
		[Vector3(0.475, 0.04, 0.40) * S, -0.66 * S],
		[Vector3(0.50, 0.15, 0.425) * S, -0.05 * S],
	]
	for part in parts:
		var half: Vector3 = part[0]
		var oy: float = part[1]
		var sin_max := (post_top - HUB.y - oy + half.y) / rad
		if sin_max <= -1.0:
			continue
		var s_cl := clampf(sin_max, -1.0, 1.0)
		var cmax := sqrt(maxf(0.0, 1.0 - s_cl * s_cl))
		var reach := cmax * rad + half.x + POST_CLEAR
		var x0 := HUB.x - reach
		var x1 := HUB.x + reach
		var z0 := HUB.z - half.z - POST_CLEAR
		var z1 := HUB.z + half.z + POST_CLEAR
		var p0 := box.position
		var p1 := box.end
		if p1.x < x0 or p0.x > x1 or p1.z < z0 or p0.z > z1:
			continue
		return true
	return false


static func _hits_legs(box: AABB) -> bool:
	var grow := 0.08 * S
	var grown := AABB(box.position - Vector3.ONE * grow, box.size + Vector3.ONE * grow * 2.0)
	var c := HUB
	for foot in feet():
		var dz := signf(foot.z - c.z)
		var top := Vector3(c.x, c.y, c.z + dz * 0.55 * S)
		if _segment_hits_aabb(foot, top, grown):
			return true
	return false


static func _step_aabb() -> AABB:
	var size := Vector3(2.0 * S, 0.3, 1.2 * S)
	return AABB(Vector3(HUB.x, 0.15, HUB.z + 1.9 * S) - size * 0.5, size)


static func _hits_step(box: AABB) -> bool:
	return box.intersects(_step_aabb())


static func _segment_hits_aabb(a: Vector3, b: Vector3, box: AABB) -> bool:
	var d := b - a
	var tmin := 0.0
	var tmax := 1.0
	var mn := box.position
	var mx := box.end
	for axis in 3:
		var origin := a[axis]
		var delta := d[axis]
		if absf(delta) < 1e-8:
			if origin < mn[axis] or origin > mx[axis]:
				return false
			continue
		var t1 := (mn[axis] - origin) / delta
		var t2 := (mx[axis] - origin) / delta
		if t1 > t2:
			var swap := t1
			t1 = t2
			t2 = swap
		tmin = maxf(tmin, t1)
		tmax = minf(tmax, t2)
		if tmin > tmax:
			return false
	return true
